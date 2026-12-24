{# first load starts at 1900-01-01 so as-of joins before the first load resolve to the initial version #}
{{ config(meta={'initial_valid_from': '1900-01-01 00:00:00'}) }}
select * from {{ ref('stg_account_t1') }}
