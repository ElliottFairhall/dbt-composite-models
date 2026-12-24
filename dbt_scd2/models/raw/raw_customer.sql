-- Simulates the RAW landing table: cumulative batches up to var('batch').
-- Tokens in the seed are expanded into real tab / non-breaking-space characters.
select
    customer_id,
    replace(replace(name,  '<TAB>', chr(9)), '<NBSP>', chr(160)) as name,
    replace(replace(email, '<TAB>', chr(9)), '<NBSP>', chr(160)) as email,
    tier,
    loaded_at,
    batch
    {% if var('with_phone', false) %}, cast(null as varchar) as phone{% endif %}
from {{ ref('raw_customer_batches') }}
where batch <= {{ var('batch') }}
