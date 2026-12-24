{{ config(materialized='table') }}

{#- The calendar. Its key is YYYYMMDD, the same number every fact derives from a timestamp.
    Settings (dbt_project.yml vars): calendar_start, calendar_end, fiscal_year_start_month, holidays,
    retail_calendar. -#}
{%- set start_month = var('fiscal_year_start_month', 1) | int %}
{%- set holidays = var('holidays', []) %}
{%- set retail = var('retail_calendar', none) %}
{%- set retail_end_month = (retail.get('year_end_month', 12) if retail else 12) | int %}
{%- set retail_week_end = (retail.get('week_end_day', 7) if retail else 7) | int %}
{%- set retail_nearest = (retail.get('year_end_rule', 'nearest') if retail else 'nearest') == 'nearest' %}

with days as (
    select cast(date_day as date) as full_date
    from (
        {{ dbt.date_spine(
            'day',
            "cast('" ~ var('calendar_start', '2015-01-01') ~ "' as date)",
            dbt.dateadd('day', 1, "cast('" ~ var('calendar_end', '2040-12-31') ~ "' as date)")
        ) }}
    ) as spine
),

parts as (
    select
        full_date,
        cast(extract(year from full_date) as integer) as y,
        cast(extract(month from full_date) as integer) as m,
        cast(extract(day from full_date) as integer) as dom,
        cast({{ iso_day_of_week('full_date') }} as integer) as dow,
        cast(extract(doy from full_date) as integer) as doy
    from days
),

calendar as (
    select
        p.*,
        cast({{ dbt.date_trunc('month', 'full_date') }} as date) as month_start,
        cast({{ dbt.last_day('full_date', 'month') }} as date) as month_end,
        cast({{ dbt.date_trunc('quarter', 'full_date') }} as date) as quarter_start,
        cast({{ dbt.last_day('full_date', 'quarter') }} as date) as quarter_end,
        cast({{ dbt.dateadd('day', '1 - dow', 'full_date') }} as date) as week_start,
        ((p.m - {{ start_month }} + 12) % 12) + 1 as fiscal_month,
        p.y + case when {{ start_month }} > 1 and p.m >= {{ start_month }} then 1 else 0 end as fiscal_year,
        cast(
            cast(case when p.m >= {{ start_month }} then p.y else p.y - 1 end as varchar) || '-'
            || lpad(cast({{ start_month }} as varchar), 2, '0') || '-01' as date
        ) as fiscal_year_start
    from parts as p
),



{#- Retail calendar: years of whole weeks, each ending on the same weekday near the end of a month.
    The year is named after the calendar year holding most of its days. Worked out in SQL, so every
    engine gives the same dates. -#}
retail_month_ends as (  -- noqa: LT08
    {%- if retail %}
    select
        y,
        cast({{ dbt.last_day("cast(cast(y as varchar) || '-' || lpad(cast(" ~ retail_end_month ~ " as varchar), 2, '0') || '-01' as date)", 'month') }} as date) as month_end
    from (select distinct y from parts union all select min(y) - 1 from parts) as years
    {%- else %}
        select
            cast(null as integer) as y,
            cast(null as date) as month_end
        where 1 = 0
    {%- endif %}
),

retail_ends as (
    select
        y,
        cast({{ dbt.dateadd('day', 'case when ' ~ ('back > 3' if retail_nearest else '1 = 0') ~ ' then 7 - back else 0 - back end', 'month_end') }} as date)
            as year_end
    from (
        select
            y,
            month_end,
            ({{ iso_day_of_week('month_end') }} - {{ retail_week_end }} + 7) % 7 as back
        from retail_month_ends
    ) as e
),

retail_years as (
    select
        cast(extract(year from {{ dbt.dateadd('day', 182, 'retail_year_start') }}) as integer) as retail_year,
        retail_year_start,
        retail_year_end
    from (
        select
            cast({{ dbt.dateadd('day', 1, 'lag(year_end) over (order by y)') }} as date) as retail_year_start,
            year_end as retail_year_end
        from retail_ends
    ) as bounds
    where retail_year_start is not null
),

retail as (
    select
        d.full_date,
        r.retail_year,
        r.retail_year_start,
        cast(
            floor({{ dbt.datediff('r.retail_year_start', 'd.full_date', 'day') }} / 7)
            + 1 as integer
        )
            as retail_week
    from days as d
    inner join retail_years as r
        on d.full_date between r.retail_year_start and r.retail_year_end
),

holidays as (
    {%- if holidays %}
    {%- for h in holidays %}
    select cast('{{ h.date }}' as date) as holiday_date, '{{ h.name | replace("'", "''") }}' as holiday_name
    {{ 'union all' if not loop.last }}
    {%- endfor %}
    {%- else %}
        select
            cast(null as date) as holiday_date,
            cast(null as varchar) as holiday_name
        where 1 = 0
    {%- endif %}
)

select
    {{ date_key('c.full_date') }} as date_key,
    c.full_date,
    c.dom as day_of_month,
    c.dow as day_of_week,
    {{ name_of('c.dow', ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']) }} as day_name,
    {{ name_of('c.dow', ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) }} as day_name_short,
    c.doy as day_of_year,
    cast({{ iso_week('c.full_date') }} as integer) as week_of_year,
    c.week_start as week_start_date,
    cast({{ dbt.dateadd('day', 6, 'c.week_start') }} as date) as week_end_date,
    c.m as month_number,
    {{ name_of('c.m', ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']) }}
        as month_name,
    {{ name_of('c.m', ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']) }} as month_name_short,
    c.month_start as month_start_date,
    c.month_end as month_end_date,
    cast(extract(day from c.month_end) as integer) as days_in_month,
    cast(floor((c.m + 2) / 3) as integer) as quarter_number,
    'Q' || cast(floor((c.m + 2) / 3) as varchar) as quarter_name,
    c.quarter_start as quarter_start_date,
    c.quarter_end as quarter_end_date,
    c.y as year,
    c.y * 100 + c.m as year_month,
    cast(c.y as varchar) || '-Q' || cast(floor((c.m + 2) / 3) as varchar) as year_quarter,
    c.fiscal_year,
    cast(floor((c.fiscal_month + 2) / 3) as integer) as fiscal_quarter,
    cast(c.fiscal_month as integer) as fiscal_month,
    cast(
        least(
            53, floor({{ dbt.datediff('c.fiscal_year_start', 'c.full_date', 'day') }} / 7) + 1
        ) as integer
    )
        as fiscal_week,
    rt.retail_year,
    cast(floor(({{ retail_period('rt.retail_week') }} + 2) / 3) as integer) as retail_quarter,
    {{ retail_period('rt.retail_week') }} as retail_period,
    rt.retail_week,
    rt.retail_year_start as retail_year_start_date,
    c.dow >= 6 as is_weekend,
    c.dow <= 5 as is_weekday,
    h.holiday_date is not null as is_holiday,
    h.holiday_name,
    c.dow <= 5 and h.holiday_date is null as is_business_day,
    c.full_date = current_date as is_current_day,
    c.week_start = cast({{ dbt.date_trunc('week', 'current_date') }} as date) as is_current_week,
    c.month_start = cast({{ dbt.date_trunc('month', 'current_date') }} as date) as is_current_month,
    c.quarter_start = cast({{ dbt.date_trunc('quarter', 'current_date') }} as date) as is_current_quarter,
    c.y = cast(extract(year from current_date) as integer) as is_current_year,
    case
        when c.m in (3, 4, 5) then 'Spring'
        when c.m in (6, 7, 8) then 'Summer'
        when c.m in (9, 10, 11) then 'Fall'
        else 'Winter'
    end as season
from calendar as c
left join holidays as h on h.holiday_date = c.full_date
left join retail as rt on rt.full_date = c.full_date
