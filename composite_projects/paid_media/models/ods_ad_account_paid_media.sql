{{ config(materialized='scd2', meta={'protect_history': true}) }}

select * from {{ ref('stg_ad_account_paid_media') }}
