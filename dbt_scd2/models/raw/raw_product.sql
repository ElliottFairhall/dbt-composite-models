-- Simulates a keyless full-snapshot feed: only the current batch is visible.
select
    product,
    price,
    batch
from {{ ref('raw_product_batches') }}
where batch = {{ var('batch') }}
