{#- Clustering keys for the large event facts and bridges, on Snowflake only, when the variable `clustering` is on (hardening
    plan H7). Chosen by grain and expected volume: the date they are filtered by, with the legal entity (few values,
    so first) where reports are per entity. Dimensions, small facts and reports are left alone: automatic clustering
    costs credits and gains nothing there. Re-measure on real data with `dbt run-operation auto_cluster_review`,
    which reports these as `manual key`.
-#}
{% macro clustering_keys() %}
  {{- return({
    'fact_ticket_message': ['message_date_key'],
    'fact_list_snapshot_daily': ['date_key'],
    'fact_web_event': ['event_date_key'],
    'fact_web_session': ['session_start_date_key'],
    'fact_digital_interaction': ['date_key'],
    'fact_email_send': ['send_date_key'],
    'fact_attribution_touchpoint': ['touchpoint_date_key'],
    'fact_customer_touchpoint': ['date_key'],
    'fact_ad_performance_daily__marketing': ['date_key'],
    'fact_ad_performance_daily__paid_media': ['date_key'],
    'fact_user_event': ['date_key'],
    'fact_order': ['legal_entity_key', 'date_key'],
    'fact_payment': ['date_key'],
    'fact_payment_transaction': ['transaction_date_key'],
    'fact_general_ledger': ['legal_entity_key', 'transaction_date_key'],
    'fact_inventory_transaction': ['legal_entity_key', 'transaction_date_key'],
    'fact_inventory': ['date_key'],
    'fact_pipeline_snapshot_daily': ['snapshot_date_key'],
    'fact_sales_activity': ['activity_date_key'],
    'fact_time_punch': ['date_key'],
    'fact_shipment': ['legal_entity_key', 'ship_date_key'],
    'fact_order_return': ['date_key'],
    'fact_abandoned_cart': ['abandoned_date_key'],
    'bridge_order_promotion': ['to_date(applied_timestamp)'],
    'fact_user_session': ['to_date(session_start)'],
    'fact_support_ticket': ['created_date_key'],
    'fact_customer_interaction': ['date_key'],
    'fact_shift_labor': ['date_key'],
    'fact_subscription_mrr_movement': ['date_key'],
  }) -}}
{% endmacro %}

{# A post-hook of every model: a replaced table loses its key, so it is set on every run. #}
{% macro apply_clustering() %}
  {%- set keys = clustering_keys().get(this.identifier | lower) -%}
  {%- if target.type == 'snowflake' and var('clustering', false) and keys and config.get('materialized') == 'incremental' -%}
    alter table {{ this }} cluster by ({{ keys | join(', ') }})
  {%- endif -%}
{% endmacro %}
