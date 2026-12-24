{{ config(enabled=var('domains', none) is none or 'product_analytics' in var('domains')) }}

-- Events find their feature by name, so a name must identify one feature per source system.
select event_name, source_system
from {{ source('pub_product_analytics', 'dim_feature') }}
where feature_key <> '-1'
group by event_name, source_system
having count(*) > 1
