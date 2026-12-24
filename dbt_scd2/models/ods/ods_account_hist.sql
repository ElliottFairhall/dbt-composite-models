{# history_mode=rebuild and type1_cols are inherited from stg_account_hist #}
select * from {{ ref('stg_account_hist') }}
