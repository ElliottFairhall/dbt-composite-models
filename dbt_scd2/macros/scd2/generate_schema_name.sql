{#-
  Use an explicit custom schema name verbatim (e.g. MODELS_DB.PRODUCTS, INTEGRATED_DB.SALES_CRM)
  so Option B enterprise models target existing Snowflake schemas instead of <target_schema>_<custom>.
  Models without a custom schema (Option A demo) continue using target.schema.
  A project that sets `domain_schemas` (the composite projects) says where a model goes with its own `domain_schema`.
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
  {%- if custom_schema_name is none and target.type == 'snowflake' and var('domain_schemas', false) -%}
    {{ domain_schema(node) }}
  {%- elif custom_schema_name is none -%}
    {{ target.schema }}
  {%- else -%}
    {{ custom_schema_name | trim }}
  {%- endif -%}
{%- endmacro %}
