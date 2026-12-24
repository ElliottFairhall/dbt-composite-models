{{ config(
    database='INTEGRATED_DB',
    schema='REFERENCE_DATA',
    alias='VW_DBT_INT_DIM_CUSTOMER',
    materialized='view'
) }}

{#- Shapes the source into DIM_CUSTOMER column names and types. Keep the derivations
    identical to MODELS_DB.REFERENCE_DATA.SP_LOAD_DIM_CUSTOMER so either loader agrees. -#}
{% set src = source('integrated_reference_data', 'STG_DIM_CUSTOMER')
   if var('enterprise_source_layer', 'raw') == 'integrated'
   else source('raw_reference_data', 'CUSTOMER') %}

select
    load_timestamp,
    customer_id,
    first_name,
    middle_name,
    last_name,
    full_name,
    date_of_birth,
    gender,
    primary_email,
    secondary_email,
    primary_phone,
    secondary_phone,
    address_line_1,
    address_line_2,
    city,
    state_province,
    postal_code,
    country_code,
    coalesce(acquisition_date, first_order_date) as customer_since_date,
    case when is_active then 'Active' when not is_active then 'Inactive' end as customer_status,
    customer_tier,
    customer_segment,
    preferred_language,
    communication_preference as preferred_contact_method,
    is_email_opted_in as email_opt_in,
    is_sms_opted_in as sms_opt_in,
    is_push_opted_in as push_notification_opt_in,
    cast(gdpr_consent_date as timestamp) as gdpr_consent_date,
    total_lifetime_value,
    total_order_count as total_orders,
    last_order_date,
    average_order_value,
    salesforce_contact_id,
    shopify_customer_id,
    hubspot_contact_id,
    cast(zendesk_user_id as varchar) as zendesk_user_id,
    customer_type,
    (customer_type = 'Business') as is_business_customer,
    record_created_timestamp,
    record_updated_timestamp,
    source_system,
    batch_id
from {{ src }}
