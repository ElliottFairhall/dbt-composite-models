{# type1_cols is inherited from stg_account_t1; every overwrite is logged to ods_account_t1_type1_log #}
{{ config(meta={'type1_change_log': true}) }}
select * from {{ ref('stg_account_t1') }}
