{{ config(materialized='table') }}

{#- One row per person or business: the best value of each field from its source records.
    Systems listed in var('customer_source_priority') win in that order, then the latest
    update. Marketing consent takes the most restrictive answer. -#}
{%- set priority = var('customer_source_priority', []) %}
with members as (
    select
        b.unified_customer_id,
        s.*,
        row_number() over (
            partition by b.unified_customer_id
            order by
                s.is_deleted,
                {%- if priority %}
                case s.source_system
                    {%- for system in priority %} when '{{ system }}' then {{ loop.index }}{% endfor %}
                    else {{ priority | length + 1 }} end,
                {%- endif %}
                s.record_updated_timestamp desc,
                s.record_key
        ) as pref
    from {{ ref('bridge_customer_identity') }} as b
    inner join {{ ref('stg_identity_customer') }} as s on s.record_key = b.record_key
)

select
    unified_customer_id,
    {{ best_value('first_name') }} as first_name,
    {{ best_value('last_name') }} as last_name,
    {{ best_value('full_name') }} as full_name,
    {{ best_value('match_email') }} as primary_email,
    {{ best_value('primary_phone') }} as primary_phone,
    {{ best_value('address_line_1') }} as address_line_1,
    {{ best_value('city') }} as city,
    {{ best_value('postal_code') }} as postal_code,
    {{ best_value('country_code') }} as country_code,
    {{ best_value('customer_type') }} as customer_type,
    cast({{ best_value('date_of_birth') }} as date) as date_of_birth,
    {{ strictest_consent('is_email_opted_in') }} as is_email_opted_in,
    {{ strictest_consent('is_sms_opted_in') }} as is_sms_opted_in,
    {{ strictest_consent('is_mail_opted_in') }} as is_mail_opted_in,
    count(*) as source_record_count,
    count(distinct source_system) as source_system_count,
    min(first_seen_timestamp) as first_seen_timestamp,
    min(case when is_deleted then 1 else 0 end) = 1 as is_deleted
from members
group by unified_customer_id
