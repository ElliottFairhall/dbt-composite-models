{{ config(materialized='scd2', meta={'protect_history': true}) }}

select * from {{ ref('stg_gl_account') }}
