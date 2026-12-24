{{ config(materialized='incremental', unique_key='record_key', on_schema_change='append_new_columns') }}

{#- The shared ID of every source record. Records linked directly or through others share it.
    It is the key of the earliest record of the group, so it stays the same as records join,
    and when two groups join the older ID survives. The one it replaces is kept. -#}
{%- set passes = var('identity_passes', 6) %}
with records as (
    select
        record_key,
        source_system,
        customer_id,
        is_deleted,
        row_number() over (order by first_seen_timestamp, source_system, customer_id) as age_rank
    from {{ ref('stg_identity_customer') }}
),

links as (
    select
        left_record_key as record_key,
        right_record_key as other_key
    from {{ ref('bridge_customer_match') }}
    where match_action = 'auto'
    union all
    select
        right_record_key,
        left_record_key
    from {{ ref('bridge_customer_match') }}
    where match_action = 'auto'
),

{# Each pass spreads the oldest rank one link further. #}
pass_0 as (
    select
        record_key,
        age_rank as label
    from records
),
{%- for n in range(1, passes + 1) %}

    pass_{{ n }} as (
        select
            p.record_key,
            least(p.label, coalesce(min(o.label), p.label)) as label
        from pass_{{ n - 1 }} as p
        left join links as l on l.record_key = p.record_key
        left join pass_{{ n - 1 }} as o on o.record_key = l.other_key
        group by p.record_key, p.label
    ),
{%- endfor %}

resolved as (
    select
        r.record_key,
        r.source_system,
        r.customer_id,
        r.is_deleted,
        oldest.record_key as unified_customer_id
    from records as r
    inner join pass_{{ passes }} as p on p.record_key = r.record_key
    inner join records as oldest on oldest.age_rank = p.label
)

select
    n.record_key,
    n.unified_customer_id,
    n.source_system,
    n.customer_id,
    n.is_deleted,
    {%- if is_incremental() %}
        case
            when t.unified_customer_id <> n.unified_customer_id then t.unified_customer_id
            else t.previous_unified_customer_id
        end as previous_unified_customer_id
    {%- else %}
    cast(null as varchar) as previous_unified_customer_id
    {%- endif %}
from
    resolved as n
    {%- if is_incremental() %}
    left join {{ this }} as t on t.record_key = n.record_key
    {%- endif %}
