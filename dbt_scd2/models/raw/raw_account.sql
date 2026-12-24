-- Cumulative landing view. Tokens expand into a zero-width space (U+200B) and an em space (U+2003).
select
    account_id,
    replace(replace(name, '<ZWSP>', chr(8203)), '<EMSP>', chr(8195)) as name,
    email,
    tier,
    loaded_at,
    batch
from {{ ref('raw_account_batches') }}
where batch <= {{ var('batch') }}
