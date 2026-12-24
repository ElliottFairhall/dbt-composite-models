-- Sample landing table: everything that has arrived up to var('batch').
select * exclude (demo_batch)
from {{ ref('seed_stg_dim_ticket_category') }}
where demo_batch <= {{ var('batch', 1) }}
