-- A pair a person has split must not end up with one ID through a third record. A warning:
-- split the link that joins them too.
{{ config(enabled=projects_on('customer'), severity='warn') }}
select m.left_record_key, m.right_record_key
from {{ source('pub_shared', 'bridge_customer_match') }} as m
inner join {{ source('pub_shared', 'bridge_customer_identity') }} as l on l.record_key = m.left_record_key
inner join {{ source('pub_shared', 'bridge_customer_identity') }} as r on r.record_key = m.right_record_key
where m.match_action = 'split' and l.unified_customer_id = r.unified_customer_id
