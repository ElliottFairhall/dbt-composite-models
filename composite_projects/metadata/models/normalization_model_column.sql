{{ config(materialized='incremental') }}

-- The columns of each normalised feed, in feed order: type, whether it is part of the business key, whether the data
-- quality rules require it. Generated from the dbt graph.

{#- Every project writes its own rows into this table (record_normalization), so the model only keeps it in place. #}
{{ normalization_column_select([]) }}
