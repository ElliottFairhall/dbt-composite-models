# Original table to model mapping

Last updated: 2026-12-23 · commit 879f6d199

Each table in `sql_scripts/30_MODELS_DB` and the dbt model that replaces it. Columns not carried over are listed so nothing disappears unnoticed. Back to the [mapping index](README.md).

Tables shown as *not rebuilt*: the three `MARKETING` customer tables duplicate their `CUSTOMERS` namesakes, which are rebuilt (the report that read `MARKETING.FACT_CUSTOMER_TOUCHPOINT` now reads the `customers` one); `ETL_BATCH_LOG`, `SEMANTIC_MODEL_REGISTRY` and the table governance tables are operational and have no feed. TODO: verify each decision with the owner.

| Original table | New model | Original columns | Carried | Not carried |
| --- | --- | --- | --- | --- |
| `CUSTOMERS.DIM_CUSTOMER_PREFERENCE` | `dim_customer_preference` | 23 | 23 | none |
| `CUSTOMERS.DIM_MEMBERSHIP` | `dim_membership` | 38 | 38 | none |
| `CUSTOMERS.FACT_CUSTOMER_SCORE` | `fact_customer_score` | 20 | 20 | none |
| `CUSTOMERS.FACT_CUSTOMER_TOUCHPOINT` | `fact_customer_touchpoint` | 26 | 26 | none |
| `CUSTOMERS.FACT_MEMBERSHIP_ACTIVITY` | `fact_membership_activity` | 19 | 19 | none |
| `CUSTOMER_SERVICE.DIM_AGENT` | `dim_agent` | 35 | 32 | `zendesk_agent_id`, `intercom_admin_id`, `freshdesk_agent_id` |
| `CUSTOMER_SERVICE.DIM_TICKET_CATEGORY` | `dim_ticket_category` | 16 | 16 | none |
| `CUSTOMER_SERVICE.FACT_CUSTOMER_INTERACTION` | `fact_customer_interaction` | 21 | 21 | none |
| `CUSTOMER_SERVICE.FACT_SUPPORT_TICKET` | `fact_support_ticket` | 69 | 66 | `zendesk_ticket_id`, `intercom_conversation_id`, `freshdesk_ticket_id` |
| `CUSTOMER_SERVICE.FACT_TICKET_MESSAGE` | `fact_ticket_message` | 44 | 41 | `zendesk_comment_id`, `intercom_part_id`, `freshdesk_conversation_id` |
| `EMAIL_MARKETING.DIM_EMAIL_CAMPAIGN` | `dim_email_campaign` | 20 | 20 | none |
| `EMAIL_MARKETING.DIM_EMAIL_FLOW` | `dim_email_flow` | 15 | 15 | none |
| `EMAIL_MARKETING.DIM_EMAIL_LIST` | `dim_email_list` | 11 | 11 | none |
| `EMAIL_MARKETING.FACT_EMAIL_CAMPAIGN_DAILY` | `fact_email_campaign_daily` | 27 | 10 | `campaign_id`, `send_date`, `source_system`, `sends`, `deliveries`, `opens`, `unique_opens`, `clicks`, `unique_clicks`, `unsubscribes`, `bounces`, `hard_bounces`, `spam_complaints`, `conversions`, `revenue_attributed`, `record_updated_timestamp`, `batch_id` |
| `EMAIL_MARKETING.FACT_LIST_SNAPSHOT_DAILY` | `fact_list_snapshot_daily` | 15 | 15 | none |
| `ENGINEERING.DIM_ENGINEER` | `dim_engineer` | 16 | 16 | none |
| `ENGINEERING.DIM_REPOSITORY` | `dim_repository` | 12 | 12 | none |
| `ENGINEERING.FACT_DEPLOYMENT` | `fact_deployment` | 16 | 16 | none |
| `ENGINEERING.FACT_ISSUE` | `fact_issue` | 24 | 24 | none |
| `ENGINEERING.FACT_PULL_REQUEST` | `fact_pull_request` | 21 | 21 | none |
| `FINANCE.DIM_GL_ACCOUNT` | `dim_gl_account` | 39 | 34 | `acumatica_account_id`, `acumatica_subaccount_code`, `quickbooks_account_id`, `xero_account_id`, `netsuite_account_id` |
| `FINANCE.FACT_AP_BILL` | `fact_ap_bill` | 57 | 54 | `quickbooks_txn_id`, `xero_invoice_id`, `netsuite_internal_id` |
| `FINANCE.FACT_AR_INVOICE` | `fact_ar_invoice` | 50 | 47 | `quickbooks_txn_id`, `xero_invoice_id`, `netsuite_internal_id` |
| `FINANCE.FACT_CORPORATE_SPEND` | `fact_corporate_spend` | 27 | 24 | `amount_usd`, `brex_transaction_id`, `brightflag_invoice_id` |
| `FINANCE.FACT_GENERAL_LEDGER` | `fact_general_ledger` | 60 | 55 | `acumatica_batch_number`, `acumatica_transaction_id`, `quickbooks_txn_id`, `xero_journal_line_id`, `netsuite_internal_id` |
| `LOCATIONS.FACT_LOCATION_TARGET` | `fact_location_target` | 17 | 17 | none |
| `LOCATIONS.FACT_WEATHER` | `fact_weather` | 15 | 15 | none |
| `MARKETING.DIM_AD` | `dim_ad__marketing` | 33 | 33 | none |
| `MARKETING.DIM_AD_ACCOUNT` | `dim_ad_account__marketing` | 14 | 14 | none |
| `MARKETING.DIM_AD_SET` | `dim_ad_set` | 32 | 32 | none |
| `MARKETING.DIM_AUDIENCE` | `dim_audience` | 32 | 32 | none |
| `MARKETING.DIM_CREATIVE` | `dim_creative` | 31 | 31 | none |
| `MARKETING.DIM_CUSTOMER_PREFERENCE` | not rebuilt | 27 | 0 | all |
| `MARKETING.DIM_GA4_EVENT` | `dim_web_event` | 23 | 21 | `ga4_event_key`, `ga4_property_id` |
| `MARKETING.DIM_GA4_PAGE` | `dim_web_page` | 30 | 28 | `ga4_page_key`, `ga4_property_id` |
| `MARKETING.DIM_MARKETING_CHANNEL` | `dim_marketing_channel` | 9 | 9 | none |
| `MARKETING.DIM_OFFER` | `dim_offer` | 33 | 33 | none |
| `MARKETING.DIM_PROMOTION` | `dim_promotion` | 27 | 26 | `created_source_system` |
| `MARKETING.FACT_AD_PERFORMANCE_DAILY` | `fact_ad_performance_daily__marketing` | 57 | 56 | `loaded_timestamp` |
| `MARKETING.FACT_ATTRIBUTION_TOUCHPOINT` | `fact_attribution_touchpoint` | 60 | 58 | `ga4_page_key`, `loaded_timestamp` |
| `MARKETING.FACT_CAMPAIGN_PERFORMANCE` | `fact_campaign_performance` | 34 | 33 | `loaded_timestamp` |
| `MARKETING.FACT_CUSTOMER_FEEDBACK` | `fact_customer_feedback` | 26 | 26 | none |
| `MARKETING.FACT_CUSTOMER_SCORE` | not rebuilt | 20 | 0 | all |
| `MARKETING.FACT_CUSTOMER_TOUCHPOINT` | not rebuilt | 26 | 0 | all |
| `MARKETING.FACT_DIGITAL_INTERACTION` | `fact_digital_interaction` | 39 | 39 | none |
| `MARKETING.FACT_EMAIL_SEND` | `fact_email_send` | 60 | 59 | `loaded_timestamp` |
| `MARKETING.FACT_GA4_EVENT` | `fact_web_event` | 74 | 70 | `ga4_event_key`, `ga4_page_key`, `ga4_property_id`, `loaded_timestamp` |
| `MARKETING.FACT_GA4_SESSION` | `fact_web_session` | 60 | 58 | `ga4_property_id`, `loaded_timestamp` |
| `MARKETING.FACT_MARKETING_SPEND_DAILY` | `fact_marketing_spend_daily` | 10 | 9 | `loaded_timestamp` |
| `METADATA.DATA_QUALITY_METRICS` | `dq_metrics` | 16 | 15 | `dq_metric_key` |
| `METADATA.ETL_BATCH_LOG` | not rebuilt | 16 | 0 | all |
| `METADATA.FACT_ALERT` | `fact_alert` | 15 | 15 | none |
| `METADATA.FACT_PIPELINE_RUN` | `fact_pipeline_run` | 17 | 17 | none |
| `METADATA.FACT_REPORT_USAGE` | `fact_report_usage` | 14 | 14 | none |
| `METADATA.NORMALIZATION_MODEL` | `normalization_model` | 16 | 16 | none |
| `METADATA.NORMALIZATION_MODEL_COLUMN` | `normalization_model_column` | 13 | 13 | none |
| `METADATA.SEMANTIC_MODEL_REGISTRY` | not rebuilt | 7 | 0 | all |
| `METADATA.TABLE_GOVERNANCE_CLUSTER` | not rebuilt | 7 | 0 | all |
| `METADATA.TABLE_GOVERNANCE_UNIQUE` | not rebuilt | 6 | 0 | all |
| `ORDERS.BRIDGE_ORDER_PROMOTION` | `bridge_order_promotion` | 12 | 12 | none |
| `ORDERS.FACT_ABANDONED_CART` | `fact_abandoned_cart` | 61 | 59 | `shopify_abandoned_checkout_id`, `shopify_line_item_id` |
| `ORDERS.FACT_ONLINE_ORDER` | not rebuilt | 70 | 0 | all |
| `ORDERS.FACT_ORDER` | `fact_order` | 56 | 52 | `prep_time_minutes`, `wait_time_minutes`, `server_id`, `table_turnover_minutes` |
| `ORDERS.FACT_ORDER_RETURN` | `fact_order_return` | 18 | 18 | none |
| `PAID_MEDIA.DIM_AD` | `dim_ad__paid_media` | 23 | 23 | none |
| `PAID_MEDIA.DIM_AD_ACCOUNT` | `dim_ad_account__paid_media` | 17 | 17 | none |
| `PAID_MEDIA.DIM_AD_CAMPAIGN` | `dim_ad_campaign` | 22 | 22 | none |
| `PAID_MEDIA.DIM_AD_PLATFORM` | `dim_ad_platform` | 7 | 0 | `platform_key`, `platform`, `platform_display_name`, `platform_category`, `is_active`, `record_created_timestamp`, `record_updated_timestamp` |
| `PAID_MEDIA.FACT_AD_PERFORMANCE_DAILY` | `fact_ad_performance_daily__paid_media` | 27 | 27 | none |
| `PAYMENTS.FACT_PAYMENT` | `fact_payment` | 27 | 27 | none |
| `PAYMENTS.FACT_PAYMENT_DISPUTE` | `fact_payment_dispute` | 20 | 20 | none |
| `PAYMENTS.FACT_PAYMENT_TRANSACTION` | `fact_payment_transaction` | 85 | 78 | `amount_usd`, `adyen_psp_reference`, `afterpay_order_id`, `stripe_charge_id`, `stripe_payment_intent_id`, `square_payment_id`, `shopify_transaction_id` |
| `PRODUCTS.DIM_BUDGET` | `dim_budget` | 9 | 9 | none |
| `PRODUCTS.DIM_PRODUCT` | `dim_product` | 96 | 67 | `menu_category`, `menu_subcategory`, `menu`, `cuisine_type`, `preparation_time_minutes`, `serving_size`, `portion_size_ounces`, `calories`, `protein_grams`, `carbs_grams`, `fat_grams`, `sodium_mg`, `sugar_grams`, `is_vegetarian`, `is_vegan`, `is_gluten_free`, `is_dairy_free`, `is_nut_free`, `allergen_info`, `dietary_labels`, `available_dayparts`, `shopify_product_id`, `shopify_variant_id`, `woocommerce_product_id`, `square_catalog_item_id`, `row_key`, `hash_diff`, `valid_from`, `valid_to` |
| `PRODUCTS.FACT_BUDGET_DAILY` | `fact_budget_daily` | 10 | 10 | none |
| `PRODUCTS.FACT_INVENTORY` | `fact_inventory` | 24 | 24 | none |
| `PRODUCT_ANALYTICS.DIM_FEATURE` | `dim_feature` | 8 | 8 | none |
| `PRODUCT_ANALYTICS.DIM_PRODUCT_USER` | `dim_product_user` | 17 | 17 | none |
| `PRODUCT_ANALYTICS.FACT_USER_EVENT` | `fact_user_event` | 14 | 14 | none |
| `PRODUCT_ANALYTICS.FACT_USER_SESSION` | `fact_user_session` | 14 | 13 | `date_key` |
| `RECRUITING.DIM_CANDIDATE` | `dim_candidate` | 11 | 10 | `record_updated_timestamp` |
| `RECRUITING.DIM_JOB_OPENING` | `dim_job_opening` | 20 | 19 | `record_updated_timestamp` |
| `RECRUITING.FACT_APPLICATION` | `fact_application` | 32 | 32 | none |
| `RECRUITING.FACT_INTERVIEW` | `fact_interview` | 22 | 22 | none |
| `REFERENCE_DATA.DIM_BUSINESS_UNIT` | `dim_business_unit` | 17 | 17 | none |
| `REFERENCE_DATA.DIM_CAMPAIGN` | `dim_campaign` | 45 | 39 | `google_ads_campaign_id`, `facebook_campaign_id`, `linkedin_campaign_id`, `salesforce_campaign_id`, `hubspot_campaign_id`, `mailchimp_campaign_id` |
| `REFERENCE_DATA.DIM_CHANNEL` | `dim_channel` | 13 | 13 | none |
| `REFERENCE_DATA.DIM_CURRENCY` | `dim_currency` | 31 | 31 | none |
| `REFERENCE_DATA.DIM_CUSTOMER` | `dim_customer` | 83 | 50 | `source_system_id`, `latitude`, `longitude`, `ccpa_opt_out`, `data_retention_expiry_date`, `pii_masked`, `salesforce_contact_id`, `salesforce_account_id`, `shopify_customer_id`, `hubspot_contact_id`, `zendesk_user_id`, `stripe_customer_id`, `braze_external_id`, `ga4_client_id`, `ga4_user_id`, `unified_customer_id`, `golden_record_source`, `match_confidence_score`, `merged_from_customer_keys`, `is_duplicate`, `is_business_customer`, `company_name`, `source_systems`, `last_synced_from_salesforce`, `last_synced_from_shopify`, `last_synced_from_hubspot`, `created_by`, `updated_by`, `data_quality_score`, `row_key`, `hash_diff`, `valid_from`, `valid_to` |
| `REFERENCE_DATA.DIM_DATE` | `dim_date` | 38 | 35 | `full_date`, `fiscal_year`, `holiday_name` |
| `REFERENCE_DATA.DIM_DEVICE` | `dim_device` | 16 | 16 | none |
| `REFERENCE_DATA.DIM_EMPLOYEE` | `dim_employee` | 33 | 31 | `created_by`, `updated_by` |
| `REFERENCE_DATA.DIM_LOCATION` | `dim_location` | 40 | 32 | `store_manager`, `seating_capacity`, `has_outdoor_seating`, `has_drive_through`, `has_delivery`, `has_takeout`, `has_catering`, `store_tier` |
| `REFERENCE_DATA.DIM_PAYMENT_METHOD` | `dim_payment_method` | 40 | 40 | none |
| `REFERENCE_DATA.DIM_TIME` | `dim_time` | 14 | 14 | none |
| `REFERENCE_DATA.DIM_VENDOR` | `dim_vendor` | 36 | 31 | `acumatica_vendor_id`, `brex_merchant_id`, `brightflag_vendor_id`, `created_by`, `updated_by` |
| `REFERENCE_DATA.DIM_WEATHER` | `dim_weather` | 18 | 18 | none |
| `SALES_CRM.DIM_ACCOUNT` | `dim_account` | 52 | 48 | `row_key`, `hash_diff`, `valid_from`, `valid_to` |
| `SALES_CRM.DIM_ACCOUNT_TYPE1_LOG` | not rebuilt | 6 | 0 | all |
| `SALES_CRM.DIM_CONTACT` | `dim_contact` | 40 | 40 | none |
| `SALES_CRM.DIM_OPPORTUNITY` | `dim_opportunity` | 43 | 42 | `amount_usd` |
| `SALES_CRM.DIM_OPPORTUNITY_STAGE` | `dim_opportunity_stage` | 14 | 14 | none |
| `SALES_CRM.FACT_OPPORTUNITY_STAGE_CHANGE` | `fact_opportunity_stage_change` | 38 | 38 | none |
| `SALES_CRM.FACT_PIPELINE_SNAPSHOT_DAILY` | `fact_pipeline_snapshot_daily` | 49 | 48 | `amount_usd` |
| `SALES_CRM.FACT_SALES_ACTIVITY` | `fact_sales_activity` | 49 | 49 | none |
| `SUBSCRIPTIONS.DIM_SUBSCRIPTION` | `dim_subscription` | 25 | 25 | none |
| `SUBSCRIPTIONS.DIM_SUBSCRIPTION_PLAN` | `dim_subscription_plan` | 16 | 16 | none |
| `SUBSCRIPTIONS.FACT_INVOICE` | `fact_invoice` | 27 | 27 | none |
| `SUBSCRIPTIONS.FACT_SUBSCRIPTION_MRR_MOVEMENT` | `fact_subscription_mrr_movement` | 15 | 14 | `record_created_timestamp` |
| `SUPPLY_CHAIN.FACT_PURCHASE_ORDER` | `fact_purchase_order` | 27 | 27 | none |
| `SUPPLY_CHAIN.FACT_RECEIVING` | `fact_receiving` | 18 | 18 | none |
| `SUPPLY_CHAIN.FACT_VENDOR_PERFORMANCE_MONTHLY` | `fact_vendor_performance_monthly` | 10 | 10 | none |
| `WORKFORCE.DIM_COURSE` | `dim_course` | 22 | 22 | none |
| `WORKFORCE.DIM_GOAL` | `dim_goal` | 21 | 21 | none |
| `WORKFORCE.DIM_SHIFT` | `dim_shift` | 21 | 21 | none |
| `WORKFORCE.DIM_SURVEY` | `dim_survey` | 14 | 14 | none |
| `WORKFORCE.FACT_EMPLOYEE_SENTIMENT` | `fact_employee_sentiment` | 13 | 13 | none |
| `WORKFORCE.FACT_PAYROLL_SUMMARY` | `fact_payroll_summary` | 25 | 25 | none |
| `WORKFORCE.FACT_PERFORMANCE_REVIEW` | `fact_performance_review` | 18 | 18 | none |
| `WORKFORCE.FACT_SHIFT_LABOR` | `fact_shift_labor` | 19 | 19 | none |
| `WORKFORCE.FACT_TIME_PUNCH` | `fact_time_punch` | 21 | 21 | none |
| `WORKFORCE.FACT_TRAINING_PROGRESS` | `fact_training_progress` | 17 | 17 | none |
