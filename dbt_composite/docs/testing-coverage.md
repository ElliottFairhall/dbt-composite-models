# Test coverage by model

Written by `python generate_test_coverage.py`. Do not edit or tick it by hand.
A box is ticked when a check script compares the model with expected values,
which does not mean every column is compared. What to do next is in
[testing-plan.md](testing-plan.md).

**346 of 378 ticked.** Staging views and history tables are not
listed: they are tested with the dimension they feed. Trial results are from
12 December 2026.

| Element | Models | Compared with expected values | Feeds a compared result | Builds and passes data tests only | Trial account |
| --- | --- | --- | --- | --- | --- |
| Bridge | 3 | 3 | 0 | 0 | 2 |
| Metadata and quality | 8 | 8 | 0 | 0 | 0 |
| Dimension | 78 | 78 | 0 | 0 | 7 |
| Report | 176 | 144 | 0 | 32 | 19 |
| Fact | 113 | 113 | 0 | 0 | 21 |
| History table | 46 | 0 | 46 | 0 | 0 |
| Staging view | 47 | 1 | 46 | 0 | 0 |

## analytics (31 of 31)

- [x] Report `dt_billing_health_daily`: checked by finance_analytics_figures
- [x] Report `dt_customer_loyalty_daily`: checked by product_analytics_figures
- [x] Report `dt_dora_metrics_monthly`: checked by analytics_figures
- [x] Report `dt_ecommerce_sales_daily`: checked by currency_figures
- [x] Report `dt_email_campaign_daily`: checked by analytics_figures
- [x] Report `dt_email_list_health_daily`: checked by analytics_figures
- [x] Report `dt_email_programme_monthly`: checked by analytics_figures
- [x] Report `dt_engineering_velocity_daily`: checked by analytics_figures
- [x] Report `dt_feature_adoption_monthly`: checked by product_analytics_figures
- [x] Report `dt_finance_pl_monthly`: checked by finance_analytics_figures
- [x] Report `dt_hiring_funnel_daily`: checked by hiring_support_figures
- [x] Report `dt_incident_metrics_monthly`: checked by analytics_figures
- [x] Report `dt_inventory_health_daily`: checked by product_analytics_figures
- [x] Report `dt_jira_delivery_daily`: checked by analytics_figures
- [x] Report `dt_location_targets_monthly`: checked by analytics_figures
- [x] Report `dt_marketing_roi_daily`: checked by analytics_figures
- [x] Report `dt_media_mix_monthly`: checked by reports
- [x] Report `dt_paid_media_campaign_daily`: checked by reports, reconciled on the trial
- [x] Report `dt_paid_media_performance_daily`: checked by reports, reconciled on the trial
- [x] Report `dt_product_usage_daily`: checked by product_analytics_figures
- [x] Report `dt_recruiting_source_monthly`: checked by hiring_support_figures
- [x] Report `dt_revenue_cohort_monthly`: checked by reports
- [x] Report `dt_saas_metrics_daily`: checked by finance_analytics_figures
- [x] Report `dt_sales_pipeline_snapshot`: checked by hiring_support_figures
- [x] Report `dt_subscription_churn_daily`: checked by reports
- [x] Report `dt_subscription_metrics_daily`: checked by reports
- [x] Report `dt_support_metrics_daily`: checked by hiring_support_figures
- [x] Report `dt_time_to_hire_monthly`: checked by hiring_support_figures
- [x] Report `dt_user_retention_daily`: checked by product_analytics_figures
- [x] Report `dt_vendor_scorecard_monthly`: checked by finance_analytics_figures
- [x] Report `dt_workforce_metrics_monthly`: checked by reports

## customer_service (9 of 9)

- [x] Dimension `dim_agent`: checked by scenarios, feed_values
- [x] Dimension `dim_ticket_category`: checked by scenarios, feed_values
- [x] Fact `fact_customer_interaction`: checked by scenarios, feed_values
- [x] Fact `fact_support_ticket`: checked by operations, scenarios, feed_values
- [x] Fact `fact_ticket_message`: checked by scenarios, feed_values
- [x] Report `dt_agent_performance`: checked by figures
- [x] Report `dt_agent_performance_weekly`: checked by figures
- [x] Report `dt_ticket_backlog`: checked by figures
- [x] Report `dt_ticket_metrics_daily`: checked by figures

## customers (13 of 13)

- [x] Dimension `dim_customer_preference`: checked by feed_values
- [x] Dimension `dim_membership`: checked by feed_values
- [x] Fact `fact_customer_score`: checked by feed_values
- [x] Fact `fact_membership_activity`: checked by feed_values
- [x] Report `dt_churn_risk`: checked by customer_figures
- [x] Report `dt_customer_lifetime_value`: checked by customer_figures
- [x] Report `dt_loyalty_summary`: checked by customer_figures
- [x] Report `dt_member_engagement`: checked by customer_figures, currency_figures
- [x] Report `dt_membership_activity_daily`: checked by customer_figures
- [x] Report `dt_membership_status_snapshot`: checked by customer_figures
- [x] Report `vw_membership_engagement_scorecard`: checked by customer_figures
- [x] Report `vw_stg_loyalty_activity`: checked by customer_figures
- [x] Report `vw_stg_membership_status`: checked by customer_figures

## data_quality (2 of 2)

- [x] Metadata and quality `dq_metrics`: checked by quality
- [x] Metadata and quality `dq_scores`: checked by quality

## email_marketing (8 of 8)

- [x] Dimension `dim_email_campaign`: checked by feed_values
- [x] Dimension `dim_email_flow`: checked by feed_values
- [x] Dimension `dim_email_list`: checked by feed_values
- [x] Fact `fact_email_campaign_daily`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_list_snapshot_daily`: checked by feed_values
- [x] Report `dt_email_flow_performance`: checked by figures
- [x] Report `dt_email_list_health`: checked by figures
- [x] Report `vw_email_programme_summary`: checked by figures

## engineering (11 of 13)

- [x] Dimension `dim_engineer`: checked by feed_values
- [x] Dimension `dim_repository`: checked by feed_values
- [x] Dimension `dim_service`: checked by feed_values
- [x] Fact `fact_build_run`: checked by feed_values
- [x] Fact `fact_deployment`: checked by quality, feed_values
- [x] Fact `fact_incident`: checked by feed_values
- [x] Fact `fact_issue`: checked by quality, feed_values
- [x] Fact `fact_pull_request`: checked by quality, feed_values
- [ ] Report `dt_build_health_monthly`
- [x] Report `dt_dora_metrics_weekly`: checked by figures, analytics_figures
- [ ] Report `dt_service_incidents_monthly`
- [x] Report `dt_sprint_velocity`: checked by figures
- [x] Report `vw_engineering_team_scorecard`: checked by figures

## finance (46 of 52)

- [x] Dimension `dim_accounting_period`: checked by feed_values
- [x] Dimension `dim_bank_account`: checked by feed_values
- [x] Dimension `dim_cost_center`: checked by feed_values
- [x] Dimension `dim_fixed_asset`: checked by feed_values
- [x] Dimension `dim_gl_account`: checked by feed_values
- [x] Dimension `dim_lease`: checked by feed_values
- [x] Dimension `dim_loan`: checked by feed_values
- [x] Dimension `dim_tax_code`: checked by feed_values
- [x] Fact `fact_ap_bill`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_ap_payment`: checked by feed_values
- [x] Fact `fact_ar_invoice`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_ar_receipt`: checked by feed_values
- [x] Fact `fact_asset_depreciation`: checked by feed_values
- [x] Fact `fact_bank_transaction`: checked by feed_values
- [x] Fact `fact_corporate_spend`: checked by feed_values
- [x] Fact `fact_general_ledger`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_gl_period_balance`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_intercompany`: checked by feed_values
- [x] Fact `fact_lease_schedule`: checked by feed_values
- [x] Fact `fact_loan_schedule`: checked by feed_values
- [x] Fact `fact_revenue_schedule`: checked by feed_values
- [x] Fact `fact_tax_transaction`: checked by feed_values
- [x] Report `dt_ap_aging_summary`: checked by ledger_figures
- [x] Report `dt_ap_ar_aging`: checked by ledger_figures
- [x] Report `dt_ap_payments_monthly`: checked by accounting
- [x] Report `dt_ar_aging_summary`: checked by ledger_figures
- [x] Report `dt_ar_collections_monthly`: checked by accounting
- [x] Report `dt_balance_sheet_monthly`: checked by accounting
- [ ] Report `dt_bank_reconciliation_monthly`
- [x] Report `dt_cash_flow_monthly`: checked by accounting
- [ ] Report `dt_debt_repayments_monthly`
- [x] Report `dt_finance_pnl_monthly`: checked by ledger_figures
- [x] Report `dt_fixed_asset_rollforward`: checked by accounting
- [x] Report `dt_gl_budget_variance_monthly`: checked by accounting
- [x] Report `dt_gl_trial_balance`: checked by ledger_figures
- [ ] Report `dt_intercompany_monthly`
- [x] Report `dt_intercompany_reconciliation`: checked by accounting
- [x] Report `dt_journal_entry_testing`: checked by accounting
- [ ] Report `dt_lease_commitments_monthly`
- [x] Report `dt_period_close_status`: checked by accounting
- [ ] Report `dt_revenue_recognition_monthly`
- [ ] Report `dt_tax_return_summary`
- [x] Report `dt_working_capital_monthly`: checked by accounting
- [x] Report `snap_forecast`: checked by forecast_snapshot, reconciled on the trial
- [x] Report `vw_cash_forecast`: checked by cash_forecast, reconciled on the trial
- [x] Report `vw_finance_forecast_accuracy`: checked by finance_forecast, reconciled on the trial
- [x] Report `vw_finance_forecast_period`: checked by finance_forecast, reconciled on the trial
- [x] Report `vw_finance_outturn`: checked by finance_forecast, reconciled on the trial
- [x] Report `vw_forecast_period`: checked by forecast_windows
- [x] Report `vw_forecast_snapshot_accuracy`: checked by forecast_snapshot
- [x] Report `vw_forecast_window`: checked by forecast_windows
- [x] Report `vw_revenue_forecast`: checked by revenue_forecast, reconciled on the trial

## locations (4 of 4)

- [x] Fact `fact_location_target`: checked by feed_values
- [x] Fact `fact_weather`: checked by feed_values
- [x] Report `dt_location_performance`: checked by figures
- [x] Report `dt_store_performance_weekly`: checked by figures, currency_figures

## marketing (36 of 38)

- [x] Dimension `dim_ad__marketing`: checked by feed_values
- [x] Dimension `dim_ad_account__marketing`: checked by feed_values
- [x] Dimension `dim_ad_set`: checked by feed_values
- [x] Dimension `dim_audience`: checked by feed_values
- [x] Dimension `dim_creative`: checked by feed_values
- [x] Dimension `dim_marketing_channel`: checked by feed_values
- [x] Dimension `dim_offer`: checked by feed_values
- [x] Dimension `dim_web_event`: checked by feed_values
- [x] Dimension `dim_web_page`: checked by feed_values
- [x] Fact `fact_ad_performance_daily__marketing`: checked by feed_values
- [x] Fact `fact_attribution_touchpoint`: checked by feed_values
- [x] Fact `fact_campaign_performance`: checked by feed_values
- [x] Fact `fact_customer_acquisition_monthly`: checked by operations
- [x] Fact `fact_customer_feedback`: checked by operations, feed_values
- [x] Fact `fact_customer_touchpoint`: checked by feed_values
- [x] Fact `fact_digital_interaction`: checked by feed_values
- [x] Fact `fact_email_send`: checked by feed_values
- [x] Fact `fact_event_registration`: checked by feed_values
- [x] Fact `fact_marketing_spend_daily`: checked by feed_values
- [x] Fact `fact_organic_performance`: checked by feed_values
- [x] Fact `fact_web_event`: checked by quality, feed_values
- [x] Fact `fact_web_session`: checked by feed_values
- [x] Report `dim_campaign__marketing`: checked by marketing_figures
- [x] Report `dt_campaign_engagement_daily`: checked by marketing_figures
- [x] Report `dt_channel_spend_revenue`: checked by marketing_figures
- [x] Report `dt_customer_marketing_360`: checked by marketing_figures, currency_figures
- [ ] Report `dt_event_attendance`
- [ ] Report `dt_organic_performance_monthly`
- [x] Report `dt_promotion_performance`: checked by marketing_figures, currency_figures
- [x] Report `vw_attribution_by_month`: checked by attribution, reconciled on the trial
- [x] Report `vw_customer_marketing_mart`: checked by marketing_figures
- [x] Report `vw_marketing_channel_scorecard`: checked by marketing_figures
- [x] Report `vw_order_attribution`: checked by attribution, currency_figures, reconciled on the trial
- [x] Report `vw_session_customer`: checked by attribution, reconciled on the trial
- [x] Report `vw_stg_customer_campaigns`: checked by marketing_figures
- [x] Report `vw_stg_customer_interactions`: checked by marketing_figures
- [x] Report `vw_stg_customer_membership`: checked by marketing_figures
- [x] Report `vw_stg_customer_orders`: checked by marketing_figures, currency_figures

## metadata (10 of 10)

- [x] Metadata and quality `dbt_run_log`: checked by quality
- [x] Metadata and quality `fact_alert`: checked by quality
- [x] Metadata and quality `fact_pipeline_run`: checked by quality
- [x] Metadata and quality `fact_report_usage`: checked by metadata_figures
- [x] Metadata and quality `normalization_model`: checked by quality
- [x] Metadata and quality `normalization_model_column`: checked by quality
- [x] Report `dt_alert_summary`: checked by metadata_figures
- [x] Report `dt_pipeline_health`: checked by metadata_figures
- [x] Report `vw_normalization_view_sql`: checked by metadata_figures
- [x] Report `vw_reporting_health`: checked by metadata_figures

## orders (11 of 11)

- [x] Bridge `bridge_order_promotion`: checked by feed_values
- [x] Fact `fact_abandoned_cart`: checked by feed_values
- [x] Fact `fact_customer_lifecycle_monthly`: checked by operations
- [x] Fact `fact_order`: checked by operations, quality, attribution, feed_values, reconciled on the trial
- [x] Fact `fact_order_return`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_order_to_cash_cycle`: checked by operations, reconciled on the trial
- [x] Fact `fact_shipment`: checked by operations, feed_values
- [x] Report `dt_daily_location_sales`: checked by operations, reconciled on the trial
- [x] Report `dt_fulfillment_performance`: checked by operations, reconciled on the trial
- [x] Report `vw_daypart_scorecard`: checked by operations
- [x] Report `vw_stg_orders`: checked by operations

## paid_media (8 of 8)

- [x] Dimension `dim_ad__paid_media`: checked by feed_values
- [x] Dimension `dim_ad_account__paid_media`: checked by feed_values, reconciled on the trial
- [x] Dimension `dim_ad_campaign`: checked by feed_values
- [x] Dimension `dim_ad_platform`: checked by reference_figures
- [x] Fact `fact_ad_performance_daily__paid_media`: checked by quality, feed_values, reconciled on the trial
- [x] Report `dt_campaign_performance`: checked by reports, reconciled on the trial
- [x] Report `dt_creative_performance`: checked by reports, reconciled on the trial
- [x] Report `vw_paid_media_platform_summary`: checked by reports, reconciled on the trial

## payments (8 of 9)

- [x] Fact `fact_payment`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_payment_dispute`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_payment_transaction`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_payout`: checked by feed_values
- [x] Report `dt_chargeback_summary`: checked by payments, reconciled on the trial
- [x] Report `dt_payment_gateway_daily`: checked by payments
- [x] Report `dt_payment_gateway_metrics`: checked by payments, reconciled on the trial
- [ ] Report `dt_payout_reconciliation`
- [x] Report `dt_revenue_daily`: checked by payments, metadata_figures, reconciled on the trial

## product_analytics (10 of 10)

- [x] Dimension `dim_experiment`: checked by feed_values
- [x] Dimension `dim_feature`: checked by feed_values
- [x] Dimension `dim_product_user`: checked by feed_values
- [x] Fact `fact_experiment_assignment`: checked by feed_values
- [x] Fact `fact_experiment_result`: checked by operations
- [x] Fact `fact_user_event`: checked by feed_values
- [x] Fact `fact_user_session`: checked by feed_values
- [x] Report `dt_feature_adoption`: checked by product_activity_figures
- [x] Report `dt_user_activity_daily`: checked by product_activity_figures
- [x] Report `vw_user_retention_cohort`: checked by product_activity_figures

## products (11 of 12)

- [x] Dimension `dim_budget`: checked by feed_values
- [x] Dimension `dim_product`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_budget_daily`: checked by feed_values
- [x] Fact `fact_inventory`: checked by feed_values
- [x] Fact `fact_price`: checked by feed_values
- [x] Report `dt_budget_vs_actual`: checked by product_figures
- [x] Report `dt_inventory_health`: checked by product_figures
- [x] Report `dt_inventory_status`: checked by product_figures
- [ ] Report `dt_price_list_current`
- [x] Report `dt_product_daypart_performance`: checked by product_figures
- [x] Report `dt_product_performance_daily`: checked by reports, currency_figures
- [x] Report `vw_stg_inventory`: checked by product_figures

## recruiting (8 of 8)

- [x] Dimension `dim_candidate`: checked by feed_values
- [x] Dimension `dim_job_opening`: checked by feed_values
- [x] Fact `fact_application`: checked by feed_values
- [x] Fact `fact_interview`: checked by feed_values
- [x] Report `dt_pipeline_health_daily`: checked by recruiting_figures
- [x] Report `dt_source_channel_monthly`: checked by recruiting_figures
- [x] Report `dt_time_to_hire_weekly`: checked by recruiting_figures
- [x] Report `vw_recruiter_scorecard`: checked by recruiting_figures

## reference_data (22 of 23)

- [x] Dimension `dim_business_unit`: checked by edge_rows, feed_values
- [x] Dimension `dim_campaign`: checked by feed_values
- [x] Dimension `dim_channel`: checked by feed_values
- [x] Dimension `dim_currency`: checked by feed_values
- [x] Dimension `dim_date`: checked by operations, forecast_windows
- [x] Dimension `dim_device`: checked by feed_values
- [x] Dimension `dim_employee`: checked by operations, feed_values, reconciled on the trial
- [x] Dimension `dim_legal_entity`: checked by feed_values
- [x] Dimension `dim_location`: checked by feed_values
- [x] Dimension `dim_org_unit`: checked by feed_values
- [x] Dimension `dim_payment_method`: checked by feed_values
- [x] Dimension `dim_promotion`: checked by feed_values
- [x] Dimension `dim_source_id`: checked by feed_values
- [x] Dimension `dim_time`: checked by reference_figures, reconciled on the trial
- [x] Dimension `dim_vendor`: checked by feed_values
- [x] Dimension `dim_weather`: checked by feed_values
- [x] Fact `fact_exchange_rate`: checked by feed_values
- [x] Fact `fact_fx_rate_daily`: checked by accounting, reconciled on the trial
- [x] Fact `fact_target`: checked by feed_values
- [x] Report `dt_customer_value_segments`: checked by reference_figures
- [x] Report `dt_location_capacity_utilization`: checked by currency_figures
- [ ] Report `dt_targets_by_org_unit`
- [x] Report `vw_business_unit_hierarchy`: checked by reference_figures

## risk_compliance (3 of 5)

- [x] Dimension `dim_risk`: checked by feed_values
- [x] Fact `fact_control_test`: checked by feed_values
- [x] Fact `fact_data_request`: checked by feed_values
- [ ] Report `dt_data_request_monthly`
- [ ] Report `dt_risk_register`

## sales_crm (19 of 24)

- [x] Dimension `dim_account`: checked by feed_values
- [x] Dimension `dim_contact`: checked by feed_values
- [x] Dimension `dim_lead`: checked by feed_values
- [x] Dimension `dim_opportunity`: checked by feed_values, reconciled on the trial
- [x] Dimension `dim_opportunity_stage`: checked by feed_values
- [x] Dimension `dim_territory`: checked by feed_values
- [x] Fact `fact_commission`: checked by feed_values
- [x] Fact `fact_forecast_submission`: checked by feed_values
- [x] Fact `fact_opportunity_stage_change`: checked by feed_values
- [x] Fact `fact_pipeline_snapshot_daily`: checked by feed_values
- [x] Fact `fact_quota_attainment`: checked by operations, reconciled on the trial
- [x] Fact `fact_quote`: checked by feed_values
- [x] Fact `fact_sales_activity`: checked by feed_values
- [x] Fact `fact_sales_quota`: checked by feed_values, reconciled on the trial
- [x] Report `dt_activity_metrics`: checked by sales_figures
- [ ] Report `dt_commission_monthly`
- [x] Report `dt_forecast_accuracy`: checked by sales_figures
- [ ] Report `dt_forecast_submissions`
- [ ] Report `dt_lead_funnel_monthly`
- [ ] Report `dt_pipeline_by_territory`
- [x] Report `dt_pipeline_summary`: checked by sales_figures
- [ ] Report `dt_quote_conversion_monthly`
- [x] Report `dt_sales_activity_metrics`: checked by sales_figures
- [x] Report `dt_sales_velocity`: checked by sales_figures

## sectors (16 of 16)

- [x] Dimension `dim_bill_of_material`: checked by operations, feed_values
- [x] Dimension `dim_contract`: checked by operations, feed_values
- [x] Dimension `dim_equipment`: checked by feed_values
- [x] Dimension `dim_location_restaurant`: checked by feed_values
- [x] Dimension `dim_product_food`: checked by feed_values
- [x] Fact `fact_contract_event`: checked by operations, feed_values
- [x] Fact `fact_contract_obligation`: checked by operations, feed_values
- [x] Fact `fact_food_safety_check`: checked by feed_values
- [x] Fact `fact_maintenance_job`: checked by feed_values
- [x] Fact `fact_order_table_service`: checked by feed_values
- [x] Fact `fact_project_milestone`: checked by operations, feed_values
- [x] Fact `fact_quality_inspection`: checked by operations, feed_values
- [x] Fact `fact_table_reservation`: checked by feed_values
- [x] Fact `fact_timesheet_entry`: checked by operations, feed_values
- [x] Fact `fact_utilization_monthly`: checked by operations
- [x] Fact `fact_work_order`: checked by operations, feed_values

## sectors_food_service (0 of 2)

- [ ] Report `dt_food_safety_monthly`
- [ ] Report `dt_reservations_monthly`

## sectors_manufacturing (0 of 1)

- [ ] Report `dt_equipment_downtime_monthly`

## shared (4 of 4)

- [x] Bridge `bridge_customer_identity`: checked by identity, reconciled on the trial
- [x] Bridge `bridge_customer_match`: checked by identity, reconciled on the trial
- [x] Dimension `dim_customer`: checked by operations, scenarios, feed_values, reconciled on the trial
- [x] Dimension `dim_unified_customer`: checked by identity

## subscriptions (9 of 10)

- [x] Dimension `dim_subscription`: checked by feed_values, reconciled on the trial
- [x] Dimension `dim_subscription_plan`: checked by feed_values
- [x] Fact `fact_invoice`: checked by quality, feed_values
- [x] Fact `fact_revenue_retention_monthly`: checked by operations, reconciled on the trial
- [x] Fact `fact_subscription_mrr_movement`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_usage_record`: checked by feed_values
- [x] Report `dt_mrr_movement_daily`: checked by subscriptions_figures
- [x] Report `dt_subscription_health`: checked by subscriptions_figures
- [ ] Report `dt_usage_monthly`
- [x] Report `vw_subscription_cohort_retention`: checked by subscriptions_figures

## supply_chain (18 of 19)

- [x] Fact `fact_demand_forecast`: checked by feed_values
- [x] Fact `fact_inventory_balance_monthly`: checked by operations, reconciled on the trial
- [x] Fact `fact_inventory_transaction`: checked by feed_values, reconciled on the trial
- [x] Fact `fact_procure_to_pay_cycle`: checked by operations
- [x] Fact `fact_purchase_order`: checked by feed_values
- [x] Fact `fact_purchase_order_match`: checked by operations, reconciled on the trial
- [x] Fact `fact_receiving`: checked by feed_values
- [x] Fact `fact_vendor_performance_monthly`: checked by feed_values
- [ ] Report `dt_demand_forecast_monthly`
- [x] Report `dt_inventory_turnover_weekly`: checked by supply_chain_figures
- [x] Report `dt_inventory_vs_orders`: checked by supply_chain_figures
- [x] Report `dt_po_tracking`: checked by supply_chain_figures
- [x] Report `dt_purchase_order_summary`: checked by supply_chain_figures
- [x] Report `dt_receiving_quality_summary`: checked by supply_chain_figures
- [x] Report `dt_vendor_performance`: checked by supply_chain_figures
- [x] Report `dt_vendor_scorecard`: checked by supply_chain_figures
- [x] Report `view_supply_chain_risk`: checked by supply_chain_figures
- [x] Report `vw_stg_purchase_orders`: checked by supply_chain_figures
- [x] Report `vw_vendor_scorecard`: checked by supply_chain_figures

## sustainability (1 of 2)

- [x] Fact `fact_emission`: checked by feed_values
- [ ] Report `dt_emissions_monthly`

## work_management (7 of 8)

- [x] Dimension `dim_project`: checked by operations, feed_values
- [x] Dimension `dim_project_risk`: checked by feed_values
- [x] Dimension `dim_sprint`: checked by operations, feed_values
- [x] Dimension `dim_work_item`: checked by operations, feed_values
- [x] Fact `fact_resource_booking`: checked by feed_values
- [x] Fact `fact_work_item_monthly`: checked by operations
- [x] Fact `fact_work_item_status_change`: checked by operations, feed_values
- [ ] Report `dt_resource_bookings_monthly`

## workforce (21 of 26)

- [x] Dimension `dim_course`: checked by feed_values
- [x] Dimension `dim_goal`: checked by feed_values
- [x] Dimension `dim_shift`: checked by feed_values
- [x] Dimension `dim_survey`: checked by feed_values
- [x] Fact `fact_benefit_enrolment`: checked by feed_values
- [x] Fact `fact_employee_change`: checked by feed_values
- [x] Fact `fact_employee_sentiment`: checked by feed_values
- [x] Fact `fact_headcount_monthly`: checked by operations, reconciled on the trial
- [x] Fact `fact_headcount_plan`: checked by feed_values
- [x] Fact `fact_leave_request`: checked by feed_values
- [x] Fact `fact_payroll_summary`: checked by feed_values
- [x] Fact `fact_performance_review`: checked by feed_values
- [x] Fact `fact_safety_incident`: checked by feed_values
- [x] Fact `fact_shift_labor`: checked by feed_values
- [x] Fact `fact_time_punch`: checked by feed_values
- [x] Fact `fact_training_progress`: checked by feed_values
- [ ] Report `dt_absence_monthly`
- [ ] Report `dt_benefit_cost`
- [x] Report `dt_employee_engagement_quarterly`: checked by workforce_figures
- [ ] Report `dt_employee_movement_monthly`
- [x] Report `dt_employee_performance`: checked by workforce_figures
- [ ] Report `dt_headcount_plan_monthly`
- [x] Report `dt_labor_cost_daily`: checked by workforce_figures
- [x] Report `dt_payroll_summary_monthly`: checked by workforce_figures
- [ ] Report `dt_safety_incidents_monthly`
- [x] Report `dt_training_completion`: checked by workforce_figures
