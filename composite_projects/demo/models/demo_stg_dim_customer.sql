-- Sample landing table: everything that has arrived up to var('batch').
select * exclude (demo_batch)
from {{ ref('seed_stg_dim_customer') }}
where demo_batch <= {{ var('batch', 1) }}
