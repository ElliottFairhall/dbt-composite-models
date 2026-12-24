{{ config(materialized='incremental') }}

-- One row per dimension or fact that reads a staging feed: where it reads from, where it writes, how duplicates are
-- picked. Generated from the dbt graph, so it follows the models; only enabled domains appear. With sample data in
-- place of the feeds there is nothing to describe.

{#- Every project writes its own rows into this table (record_normalization), so the model only keeps it in place. #}
{{ normalization_model_select([]) }}
