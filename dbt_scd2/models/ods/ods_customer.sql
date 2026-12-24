{# raw is cumulative, so absence from the stage never means deletion #}
{{ config(meta={'delete_handling': 'ignore'}) }}

select * from {{ ref('stg_customer') }}
