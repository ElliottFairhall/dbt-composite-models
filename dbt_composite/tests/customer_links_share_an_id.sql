{{ config(enabled=projects_on('customer')) }}

-- Both ends of an automatic link carry one ID. If not, the chain of links is longer than
-- var('identity_passes'): raise it.
select m.left_record_key, m.right_record_key
from {{ source('pub_shared', 'bridge_customer_match') }} as m
inner join {{ source('pub_shared', 'bridge_customer_identity') }} as l on l.record_key = m.left_record_key
inner join {{ source('pub_shared', 'bridge_customer_identity') }} as r on r.record_key = m.right_record_key
where m.match_action = 'auto' and l.unified_customer_id <> r.unified_customer_id
