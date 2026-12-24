{{ config(materialized='incremental', unique_key='source_id_key', on_schema_change='append_new_columns') }}

{#- Every ID other systems use for a standard record. entity_durable_key equals the durable key of the
    dimension the entity names (customer_durable_key of dim_customer, and so on). -#}
{{ type1_dimension(
    feed('reference_data', 'stg_dim_source_id'),
    'source_id_key',
    ['entity', 'source_system', 'source_id_type', 'source_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    calculated=[('entity_durable_key', business_key(['c.entity_id']))]
) }}
