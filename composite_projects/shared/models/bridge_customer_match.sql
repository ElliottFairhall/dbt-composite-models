{{ config(materialized='table') }}

{#- Pairs of source records that look alike, the rule that says so and what to do about it:
    'auto' links them, 'review' asks a person, 'split' is a person's decision to keep them apart.
    An address on its own never matches: households share it. -#}
{%- set limit = var('shared_contact_limit', 4) %}
with records as (
    select * from {{ ref('stg_identity_customer') }}
    where not is_deleted and not is_test_account
),

{# A mailbox or number many records use says nothing about who someone is. #}
shared_emails as (
    select match_email from records
    group by match_email
    having
        count(*) > {{ limit }}
        or split_part(match_email, '@', 1) in ('info', 'sales', 'admin', 'accounts', 'hello', 'contact', 'noreply')
),

shared_phones as (
    select match_phone from records
    group by match_phone
    having count(*) > {{ limit }}
),

usable as (
    -- joined, not looked up: Snowflake has no subquery inside a CASE
    select
        r.*,
        case when e.match_email is null then r.match_email end as email_key,
        case when p.match_phone is null then r.match_phone end as phone_key
    from records as r
    left join shared_emails as e on e.match_email = r.match_email
    left join shared_phones as p on p.match_phone = r.match_phone
),

{# Only records that share something are compared. #}
candidates as (
    select
        a.record_key as left_key,
        b.record_key as right_key
    from usable as a inner join usable as b on a.email_key = b.email_key and a.record_key < b.record_key
    union distinct
    select
        a.record_key as left_key,
        b.record_key as right_key
    from usable as a inner join usable as b on a.phone_key = b.phone_key and a.record_key < b.record_key
    union distinct
    select
        a.record_key as left_key,
        b.record_key as right_key
    from usable as a inner join usable as b
        on a.match_postcode = b.match_postcode and a.match_address = b.match_address and a.record_key < b.record_key
    union distinct
    select
        a.record_key as left_key,
        b.record_key as right_key
    from usable as a inner join usable as b
        on
            a.match_postcode = b.match_postcode and a.match_business_name = b.match_business_name
            and a.record_key < b.record_key
),

compared as (
    select
        c.left_key,
        c.right_key,
        a.is_business,
        coalesce(a.email_key = b.email_key, false) as same_email,
        coalesce(a.phone_key = b.phone_key, false) as same_phone,
        coalesce(a.match_postcode = b.match_postcode, false) as same_postcode,
        coalesce(a.match_postcode = b.match_postcode and a.match_address = b.match_address, false) as same_address,
        coalesce(
            a.match_email_domain = b.match_email_domain
            and a.match_email_domain not in ('gmail.com', 'outlook.com', 'hotmail.com', 'yahoo.com', 'icloud.com'),
            false
        ) as same_company_domain,
        coalesce(a.date_of_birth = b.date_of_birth, false) as same_birth_date,
        coalesce(a.date_of_birth <> b.date_of_birth, false) as birth_date_differs,
        coalesce(case
            when a.is_business
                then
                    a.match_business_name = b.match_business_name
                    -- "Unit 1" and "Unit 2" are different firms, however close the spelling
                    or (
                        {{ strip_to('a.match_business_name', '0-9') }} = {{ strip_to('b.match_business_name', '0-9') }}
                        and length(a.match_business_name) >= 8
                        and {{ edit_distance('a.match_business_name', 'b.match_business_name') }} <= 2
                    )
            else
                (
                    a.match_last_name = b.match_last_name
                    or (
                        length(a.match_last_name) >= 5
                        and {{ edit_distance('a.match_last_name', 'b.match_last_name') }} <= 1
                    )
                )
                and (
                    a.match_first_name = b.match_first_name
                    or (length(a.match_first_name) = 1 and substr(b.match_first_name, 1, 1) = a.match_first_name)
                    or (length(b.match_first_name) = 1 and substr(a.match_first_name, 1, 1) = b.match_first_name)
                    or (
                        length(a.match_first_name) >= 5
                        and {{ edit_distance('a.match_first_name', 'b.match_first_name') }} <= 1
                    )
                )
        end, false) as similar_name
    from candidates as c
    inner join usable as a on a.record_key = c.left_key
    inner join usable as b on b.record_key = c.right_key
    -- a person and a business are never the same record
    where a.is_business = b.is_business
),

{# The first rule that applies, strongest first. #}
ruled as (
    select
        left_key,
        right_key,
        case
            when birth_date_differs and similar_name and (same_email or same_phone or same_address)
                then 'date_of_birth_differs'
            when same_email and similar_name then 'email_and_name'
            when same_phone and similar_name then 'phone_and_name'
            when not is_business and similar_name and same_address and same_birth_date
                then 'name_address_birth_date'
            when is_business and similar_name and same_postcode then 'business_name_and_postcode'
            when is_business and similar_name and same_company_domain then 'business_name_and_domain'
            when same_email then 'email_other_name'
            when similar_name and same_address then 'name_and_address'
        end as match_rule
    from compared
),

found as (
    select
        left_key,
        right_key,
        match_rule,
        case
            when match_rule in ('date_of_birth_differs', 'email_other_name', 'name_and_address')
                then 'review'
            else 'auto'
        end as match_action
    from ruled
    where match_rule is not null
),

{# A person's decisions beat the rules. #}
overrides as (
    select
        case when l.record_key < r.record_key then l.record_key else r.record_key end as left_key,
        case when l.record_key < r.record_key then r.record_key else l.record_key end as right_key,
        lower(o.action) as action
    from {{ source('pub_reference_data', 'customer_match_override') }} as o
    inner join {{ ref('stg_identity_customer') }} as l
        on l.source_system = o.left_source_system and l.customer_id = o.left_customer_id
    inner join {{ ref('stg_identity_customer') }} as r
        on r.source_system = o.right_source_system and r.customer_id = o.right_customer_id
)

select
    {{ grain_key(['coalesce(o.left_key, f.left_key)', 'coalesce(o.right_key, f.right_key)']) }} as customer_match_key,
    coalesce(o.left_key, f.left_key) as left_record_key,
    coalesce(o.right_key, f.right_key) as right_record_key,
    case when o.action is not null then 'manual_' || o.action else f.match_rule end as match_rule,
    case o.action when 'link' then 'auto' when 'split' then 'split' else f.match_action end as match_action
from found as f
full outer join overrides as o
    on o.left_key = f.left_key and o.right_key = f.right_key
