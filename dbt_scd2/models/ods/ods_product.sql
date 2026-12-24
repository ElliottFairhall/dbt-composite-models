{# full snapshot feed: rows missing from the stage are closed; refuse to close more than half the current rows in one run #}
{{ config(meta={'delete_handling': 'close', 'max_delete_pct': var('max_delete_pct', 50)}) }}

select * from {{ ref('stg_product') }}
