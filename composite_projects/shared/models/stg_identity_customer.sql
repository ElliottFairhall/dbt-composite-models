{{ config(materialized='table') }}

{#- One row per source record (system and ID together), with the values matching compares,
    cleaned the same way for every system. -#}
{%- set source_feed = feed('reference_data', 'stg_dim_customer') %}
with latest as (
    select
        c.*,
        coalesce(c.source_system, 'unknown') as system_name
    from {{ source_feed }} as c
    where c.customer_id is not null
    qualify row_number() over (
        partition by coalesce(c.source_system, 'unknown'), c.customer_id
        order by c.record_updated_timestamp desc, c.load_timestamp desc
    ) = 1
),

cleaned as (
    select
        l.*,
        lower(trim(l.customer_type)) in ('business', 'company', 'b2b') as is_business,
        nullif(lower(trim(l.primary_email)), '') as match_email,
        {{ strip_to("coalesce(l.primary_phone, '')", '0-9') }} as phone_digits,
        nullif({{ strip_to("lower(coalesce(l.first_name, ''))", 'a-z') }}, '') as match_first_name,
        nullif({{ strip_to("lower(coalesce(l.last_name, ''))", 'a-z') }}, '') as match_last_name,
        nullif({{ strip_to("lower(coalesce(l.full_name, ''))", 'a-z0-9') }}, '') as match_full_name,
        nullif({{ strip_to("upper(coalesce(l.postal_code, ''))", 'A-Z0-9') }}, '') as match_postcode,
        nullif({{ strip_to(
            "replace(replace(replace(lower(coalesce(l.address_line_1, '')), 'street', 'st'), 'road', 'rd'), 'avenue', 'ave')",
            'a-z0-9') }}, '') as match_address
    from latest as l
),

phoned as (
    -- one form for a phone number: country code first, no plus or leading zeros
    select
        c.*,
        case
            when length(c.phone_digits) < 7 then null
            when substr(c.phone_digits, 1, 2) = '00' then substr(c.phone_digits, 3)
            when substr(c.phone_digits, 1, 1) = '0'
                then '{{ var('phone_country_code', '44') }}' || substr(c.phone_digits, 2)
            else c.phone_digits
        end as match_phone
    from cleaned as c
)

select
    {{ grain_key(['p.system_name', 'p.customer_id']) }} as record_key,
    p.system_name as source_system,
    p.customer_id,
    coalesce(p.is_business, false) as is_business,
    p.match_email,
    case when p.match_email like '%@%' then split_part(p.match_email, '@', 2) end as match_email_domain,
    p.match_phone,
    p.match_first_name,
    p.match_last_name,
    -- a business is known by its name without the legal suffix
    case
        when p.is_business then nullif(
            regexp_replace(p.match_full_name, '(limited|ltd|plc|llc|inc)$', ''), ''
        )
    end as match_business_name,
    p.match_postcode,
    p.match_address,
    p.date_of_birth,
    p.first_name,
    p.last_name,
    p.full_name,
    p.primary_email,
    p.primary_phone,
    p.address_line_1,
    p.city,
    p.postal_code,
    p.country_code,
    p.customer_type,
    p.is_email_opted_in,
    p.is_sms_opted_in,
    p.is_mail_opted_in,
    {{ deleted_flag(source_feed, 'p') }},
    coalesce(p.is_test_account, false) as is_test_account,
    coalesce(p.record_created_timestamp, p.record_updated_timestamp, p.load_timestamp) as first_seen_timestamp,
    p.record_updated_timestamp,
    p.load_timestamp
from phoned as p
