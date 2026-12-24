{{ config(materialized='scd2', meta={'protect_history': true},
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'supply_chain' in var('domains')))) }}

select * from {{ ref('stg_equipment') }}
