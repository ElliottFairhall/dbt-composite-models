{{ config(materialized='table') }}

{#- Every second of the day. Its key is HHMMSS, the same number every fact derives from a timestamp.
    Settings (dbt_project.yml vars): dayparts, shifts, peak_hours. They are business settings: edit them. -#}
{%- set dayparts = var('dayparts', []) %}
{%- set shifts = var('shifts', []) %}
{%- set peak_hours = var('peak_hours', []) %}
{%- set breakfast = dayparts | selectattr('name', 'equalto', 'Breakfast') | list %}
{%- set lunch = dayparts | selectattr('name', 'equalto', 'Lunch') | list %}
{%- set dinner = dayparts | selectattr('name', 'equalto', 'Dinner') | list %}

with seconds as (
    select cast(date_second as timestamp) as moment
    from (
        {{ dbt.date_spine(
            'second',
            "cast('2000-01-01 00:00:00' as timestamp)",
            "cast('2000-01-02 00:00:00' as timestamp)"
        ) }}
    ) as spine
),

parts as (
    select
        moment,
        cast(extract(hour from moment) as integer) as h,
        cast(extract(minute from moment) as integer) as mi,
        cast(extract(second from moment) as integer) as s
    from seconds
)

select
    h * 10000 + mi * 100 + s as time_key,
    cast(moment as time) as full_time,
    h as hour_24,
    case when h % 12 = 0 then 12 else h % 12 end as hour_12,
    mi as minute,
    s as second,
    case when h < 12 then 'AM' else 'PM' end as am_pm,
    {{ label_for_hour('h', dayparts) }} as daypart,
    cast(case when h % 12 = 0 then 12 else h % 12 end as varchar) || ':' || lpad(cast(mi as varchar), 2, '0')
    || ' ' || case when h < 12 then 'AM' else 'PM' end as hour_description,
    {{ hour_in('h', peak_hours) }} as is_peak_hour,
    {{ hour_in('h', breakfast) }} as is_breakfast_hours,
    {{ hour_in('h', lunch) }} as is_lunch_hours,
    {{ hour_in('h', dinner) }} as is_dinner_hours,
    {{ label_for_hour('h', shifts) }} as shift
from parts
