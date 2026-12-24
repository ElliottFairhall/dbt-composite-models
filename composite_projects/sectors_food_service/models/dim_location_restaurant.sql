{{ config(materialized='incremental', unique_key='location_restaurant_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'food_service' in var('sectors'))
                   and (var('domains', none) is none or 'reference_data' in var('domains')))) }}

{#- Restaurant detail of a site. Its key equals dim_location.location_durable_key, so it joins to every version. -#}
{{ type1_dimension(
    feed('reference_data', 'stg_dim_location_restaurant'),
    'location_restaurant_key',
    ['location_id'],
    'load_timestamp desc, record_updated_timestamp desc'
) }}
