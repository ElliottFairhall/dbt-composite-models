-- Sample landing table: everything that has arrived up to var('batch').
select * exclude (demo_batch)
from {{ ref('seed_stg_fact_ticket_message') }}
where demo_batch <= {{ var('batch', 1) }}
