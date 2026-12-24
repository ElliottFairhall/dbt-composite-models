{{ config(materialized='scd2', meta={'protect_history': true}) }}

select * from {{ ref('stg_cost_center') }}
