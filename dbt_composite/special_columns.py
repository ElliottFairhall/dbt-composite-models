"""The columns of the metadata and data quality models, with their meaning.

These models are written by hand, so their columns cannot be read from a feed. Each entry is
``(column, type, description)``. ``generate_mappings.py`` and ``generate_comments.py`` read this
file; the descriptions here take precedence over the original table comments, because the
meaning in these models differs from the original tables.
"""

from __future__ import annotations

SPECIAL_COLUMNS: dict[str, list[tuple[str, str, str]]] = {
    "dbt_run_log": [
        (
            "invocation_id",
            "varchar",
            "Identifier of the dbt invocation that produced the result.",
        ),
        ("node_id", "varchar", "dbt unique id of the model, seed, snapshot or test."),
        ("node_name", "varchar", "Name of the model, seed, snapshot or test."),
        ("resource_type", "varchar", "model, seed, snapshot or test."),
        (
            "status",
            "varchar",
            "dbt result: success, error, skipped, pass, fail or warn.",
        ),
        ("started_at", "timestamp_ntz", "When the node began running."),
        ("completed_at", "timestamp_ntz", "When the node finished."),
        ("execution_seconds", "decimal(12,3)", "How long the node took, in seconds."),
        (
            "rows_affected",
            "bigint",
            "Rows reported by the adapter for the statement; empty where the adapter gives none.",
        ),
        ("message", "varchar", "dbt's message for the result, cut to 400 characters."),
        (
            "trigger_type",
            "varchar",
            "How the run started (the trigger_type variable): manual unless set.",
        ),
        ("target_name", "varchar", "The dbt target the run used."),
    ],
    "fact_pipeline_run": [
        (
            "pipeline_run_key",
            "varchar",
            "Key of the run: a hash of the invocation and the node.",
        ),
        ("pipeline_name", "varchar", "Name of the model, seed or snapshot that ran."),
        ("pipeline_run_id", "varchar", "Invocation id and node name."),
        ("start_timestamp", "timestamp_ntz", "When the node began running."),
        ("end_timestamp", "timestamp_ntz", "When the node finished."),
        ("status", "varchar", "Success, Failed or Skipped."),
        (
            "rows_processed",
            "bigint",
            "Rows reported for the statement. dbt gives one count, so inserted, updated and deleted are not split out.",
        ),
        ("rows_inserted", "bigint", "Not available from dbt; always empty."),
        ("rows_updated", "bigint", "Not available from dbt; always empty."),
        ("rows_deleted", "bigint", "Not available from dbt; always empty."),
        (
            "error_message",
            "varchar",
            "dbt's message for the result, where there is one.",
        ),
        (
            "trigger_type",
            "varchar",
            "How the run started: manual unless the trigger_type variable is set.",
        ),
        ("source_system", "varchar", "Always dbt."),
        ("target_object", "varchar", "The model the run built."),
        ("batch_id", "bigint", "Not used; always empty."),
        ("record_created_timestamp", "timestamp_ntz", "When the node finished."),
        ("record_updated_timestamp", "timestamp_ntz", "When the node finished."),
    ],
    "fact_alert": [
        ("alert_key", "varchar", "Key of the alert: a hash of the alert id."),
        (
            "alert_id",
            "varchar",
            "Invocation and node for a run alert; table and date for a data quality alert.",
        ),
        (
            "alert_type",
            "varchar",
            "Pipeline Failure, Test Failure, Test Warning or Data Quality.",
        ),
        (
            "severity",
            "varchar",
            "Critical, High or Medium. A placeholder scale that needs review.",
        ),
        (
            "alert_message",
            "varchar",
            "What happened: the node and dbt's message, or the table and its score.",
        ),
        (
            "related_pipeline_run_key",
            "varchar",
            "The failed run in fact_pipeline_run; empty for tests and data quality alerts.",
        ),
        (
            "date_key",
            "integer",
            "Date the alert was raised as YYYYMMDD; joins to dim_date.",
        ),
        (
            "time_key",
            "integer",
            "Time the alert was raised as HHMMSS; joins to dim_time.",
        ),
        (
            "owner_team",
            "varchar",
            "Team that owns the fix: the alert_owner_team variable.",
        ),
        ("status", "varchar", "Open, or Resolved when the node passed on a later run."),
        ("resolution_message", "varchar", "Passed on a later run, when resolved."),
        (
            "source_system",
            "varchar",
            "dbt for run alerts, dq_scores for data quality alerts.",
        ),
        ("batch_id", "bigint", "Not used; always empty."),
        ("record_created_timestamp", "timestamp_ntz", "When the alert was raised."),
        ("record_updated_timestamp", "timestamp_ntz", "When the alert was raised."),
    ],
    "fact_report_usage": [
        (
            "report_usage_key",
            "varchar",
            "Key of the use: a hash of the query id and the report.",
        ),
        ("report_name", "varchar", "The report (reporting model) that was read."),
        ("report_type", "varchar", "dynamic_table or view."),
        ("view_name", "varchar", "Same as report_name."),
        ("user_name", "varchar", "Snowflake user who ran the query."),
        ("user_role", "varchar", "Role the query ran under."),
        ("business_unit_id", "varchar", "Not recorded anywhere; always empty."),
        ("execution_timestamp", "timestamp_ntz", "When the query started."),
        ("rows_returned", "bigint", "Rows the query produced."),
        ("duration_ms", "bigint", "Total elapsed time in milliseconds."),
        ("status", "varchar", "Success or Failed."),
        ("error_message", "varchar", "Snowflake's error message for a failed query."),
        ("source_system", "varchar", "snowflake_account_usage."),
        ("record_created_timestamp", "timestamp_ntz", "When the query started."),
    ],
    "normalization_model": [
        ("model_name", "varchar", "The dbt model that reads a feed."),
        ("source_database", "varchar", "Database of the feed."),
        ("source_schema", "varchar", "Schema of the feed."),
        ("source_table", "varchar", "The staging feed table."),
        ("target_database", "varchar", "Database the model is built in."),
        ("target_schema", "varchar", "Schema the model is built in."),
        ("target_table", "varchar", "Table the model is built as."),
        ("source_filter_condition", "varchar", "Not used; always empty."),
        (
            "partition_by_expression",
            "varchar",
            "Business key columns that pick the latest row of each record.",
        ),
        (
            "order_by_expression",
            "varchar",
            "How the latest row is chosen, newest load first.",
        ),
        ("is_active", "boolean", "Always true: only enabled models are listed."),
        ("model_description", "varchar", "Latest row per business key from the feed."),
        ("created_by", "varchar", "Always dbt."),
        ("updated_by", "varchar", "Always dbt."),
        ("record_created_timestamp", "timestamp_ntz", "When dbt built the table."),
        ("record_updated_timestamp", "timestamp_ntz", "When dbt built the table."),
    ],
    "normalization_model_column": [
        ("model_name", "varchar", "The dbt model that reads the feed."),
        ("column_name", "varchar", "A column of the feed."),
        (
            "source_expression",
            "varchar",
            "The feed column as it is read: the column name.",
        ),
        ("target_data_type", "varchar", "The column's type in the feed."),
        ("ordinal_position", "integer", "Position of the column in the feed."),
        (
            "is_business_key",
            "boolean",
            "True when the column is part of the model's business key.",
        ),
        (
            "is_required",
            "boolean",
            "True when the data quality rules require the column to be filled.",
        ),
        ("default_expression", "varchar", "Not used; always empty."),
        ("column_description", "varchar", "Not used; always empty."),
        ("created_by", "varchar", "Always dbt."),
        ("updated_by", "varchar", "Always dbt."),
        ("record_created_timestamp", "timestamp_ntz", "When dbt built the table."),
        ("record_updated_timestamp", "timestamp_ntz", "When dbt built the table."),
    ],
    "dq_metrics": [
        ("run_id", "varchar", "dbt invocation that recorded the row."),
        (
            "metric_date",
            "date",
            "Day the row was recorded; a day's rows are replaced when the operation runs again.",
        ),
        ("table_name", "varchar", "The model measured."),
        (
            "column_name",
            "varchar",
            "The column measured; empty on the row for the whole table.",
        ),
        (
            "total_records",
            "bigint",
            "Rows in the model, leaving out the unknown member.",
        ),
        ("null_count", "bigint", "Rows where the column is empty."),
        (
            "completeness_pct",
            "decimal(7,2)",
            "Share of rows with a value; scored only for required columns.",
        ),
        (
            "invalid_count",
            "bigint",
            "Rows breaking one of the model's rules for the column.",
        ),
        ("validity_pct", "decimal(7,2)", "Share of rows passing the rules."),
        (
            "duplicate_count",
            "bigint",
            "Feed rows that did not become a row of the model.",
        ),
        (
            "uniqueness_pct",
            "decimal(7,2)",
            "Model rows as a share of feed rows, or of distinct keys.",
        ),
        ("orphaned_records", "bigint", "Fact rows still waiting for a linked record."),
        (
            "consistency_pct",
            "decimal(7,2)",
            "Share of fact rows with every link resolved.",
        ),
        ("freshness_hours", "bigint", "Hours since the newest load."),
        (
            "overall_dq_score",
            "decimal(7,2)",
            "Mean of the components that apply; empty when none do.",
        ),
        ("dq_status", "varchar", "PASS, WARN, FAIL, or INFO when nothing is scored."),
        ("load_timestamp", "timestamp_ntz", "When the row was recorded."),
    ],
    "dq_scores": [
        ("table_name", "varchar", "The model."),
        ("metric_date", "date", "Day of the latest recorded run."),
        ("total_records", "bigint", "Rows in the model at that run."),
        ("previous_records", "bigint", "Rows at the run before."),
        ("row_change_pct", "decimal(7,2)", "Change in rows since the run before."),
        (
            "duplicate_count",
            "bigint",
            "Feed rows that did not become a row of the model.",
        ),
        (
            "waiting_for_a_record",
            "bigint",
            "Fact rows still waiting for a linked record.",
        ),
        ("freshness_hours", "bigint", "Hours since the newest load."),
        ("columns_checked", "bigint", "Columns recorded for the model."),
        ("columns_scored", "bigint", "Columns that carry a score."),
        ("invalid_values", "bigint", "Values breaking a rule, across the columns."),
        ("worst_column_score", "decimal(7,2)", "The lowest column score."),
        (
            "table_score",
            "decimal(7,2)",
            "The lower of the table score and the worst column score.",
        ),
        (
            "table_status",
            "varchar",
            "PASS, WARN, FAIL or INFO from table_score and the thresholds.",
        ),
    ],
}

# Descriptions written for columns that the original table scripts left without a comment. They are
# drafted from the column name and the model it sits in, so each needs an owner to confirm it.
# Keyed by (model, column).
CURATED_TEXT: dict[tuple[str, str], str] = {
    (
        "dim_ticket_category",
        "parent_category_id",
    ): "Business identifier of the category above this one; empty for a top-level category.",
    (
        "fact_customer_interaction",
        "interaction_timestamp",
    ): "When the interaction took place, in UTC.",
    ("fact_pull_request", "title"): "Title given to the pull request by its author.",
    (
        "dim_ad_account__marketing",
        "business_id",
    ): "Identifier of the business (manager) account that owns the ad account in the ad platform.",
    (
        "dim_audience",
        "source_audience_id",
    ): "Identifier of the audience in the platform it came from.",
    (
        "dim_web_page",
        "parent_page_id",
    ): "Business identifier of the page above this one in the site hierarchy; empty for a top-level page.",
    (
        "fact_attribution_touchpoint",
        "email_send_id",
    ): "Identifier of the email send that produced the touchpoint; empty for other channels.",
    (
        "fact_web_event",
        "web_event_id",
    ): "Identifier of the event as recorded by the web analytics tool.",
    (
        "dim_ad__paid_media",
        "account_id",
    ): "Business identifier of the ad account the ad belongs to; used to find the account's key.",
    (
        "fact_ad_performance_daily__paid_media",
        "adset_id",
    ): "Business identifier of the ad set the performance belongs to.",
    (
        "dim_product",
        "parent_product_id",
    ): "Business identifier of the product this one is a variant of; empty for a top-level product.",
    (
        "dim_candidate",
        "stg_loaded_at",
    ): "When the row reached staging; picks the latest row of each candidate.",
    (
        "dim_job_opening",
        "stg_loaded_at",
    ): "When the row reached staging; picks the latest row of each job opening.",
    (
        "fact_application",
        "stg_loaded_at",
    ): "When the row reached staging; picks the latest row of each application.",
    (
        "fact_interview",
        "stg_loaded_at",
    ): "When the row reached staging; picks the latest row of each interview.",
    (
        "dim_account",
        "parent_account_id",
    ): "Business identifier of the parent account in the account hierarchy; empty for a top-level account.",
    (
        "dim_contact",
        "reports_to_contact_id",
    ): "Business identifier of the contact this person reports to; empty when none is recorded.",
    (
        "dim_subscription_plan",
        "billing_interval_count",
    ): "Number of billing intervals between charges, for example 3 with a monthly interval means every three months.",
    (
        "fact_subscription_mrr_movement",
        "customer_id",
    ): "Business identifier of the customer whose monthly recurring revenue moved.",
    (
        "fact_subscription_mrr_movement",
        "event_type",
    ): "What moved the revenue: for example new, expansion, contraction or churn.",
    (
        "fact_subscription_mrr_movement",
        "previous_plan_id",
    ): "Business identifier of the plan before the movement; empty for a new subscription.",
    (
        "fact_subscription_mrr_movement",
        "previous_status",
    ): "Subscription status before the movement.",
    (
        "fact_subscription_mrr_movement",
        "new_status",
    ): "Subscription status after the movement.",
    ("dim_customer", "nationality"): "Nationality of the customer, where given.",
    (
        "dim_customer",
        "communication_preference",
    ): "Channel the customer prefers to be contacted on.",
    (
        "dim_customer",
        "is_email_opted_in",
    ): "True when the customer has agreed to receive email marketing.",
    (
        "dim_customer",
        "is_sms_opted_in",
    ): "True when the customer has agreed to receive text message marketing.",
    (
        "dim_customer",
        "is_push_opted_in",
    ): "True when the customer has agreed to receive push notifications.",
    (
        "dim_customer",
        "is_mail_opted_in",
    ): "True when the customer has agreed to receive postal marketing.",
    (
        "dim_customer",
        "gdpr_consent_version",
    ): "Version of the consent wording the customer agreed to.",
    ("dim_customer", "first_order_date"): "Date of the customer's first order.",
    ("dim_customer", "total_order_count"): "Number of orders the customer has placed.",
    (
        "dim_customer",
        "rfm_recency_score",
    ): "Recency score from the RFM segmentation: higher means a more recent order.",
    (
        "dim_customer",
        "rfm_frequency_score",
    ): "Frequency score from the RFM segmentation: higher means more frequent orders.",
    (
        "dim_customer",
        "rfm_monetary_score",
    ): "Monetary score from the RFM segmentation: higher means more spend.",
    (
        "dim_customer",
        "acquisition_source",
    ): "Where the customer first came from, for example a channel or referral.",
    (
        "dim_customer",
        "acquisition_campaign_id",
    ): "Business identifier of the campaign that acquired the customer.",
    ("dim_customer", "acquisition_date"): "Date the customer was acquired.",
    ("dim_customer", "is_active"): "True while the customer is treated as active.",
    ("dim_customer", "is_employee"): "True when the customer is also an employee.",
    (
        "dim_customer",
        "is_test_account",
    ): "True for test accounts, which reports normally leave out.",
    (
        "dim_customer",
        "master_customer_id",
    ): "Business identifier of the customer this record was merged into; empty when it is not a duplicate.",
    (
        "fact_email_campaign_daily",
        "campaign_id",
    ): "Business identifier of the email campaign.",
    ("fact_email_campaign_daily", "send_date"): "Date the messages were sent.",
    (
        "fact_email_campaign_daily",
        "sends",
    ): "Messages sent, counting one per message and recipient.",
    ("fact_email_campaign_daily", "deliveries"): "Messages delivered.",
    (
        "fact_email_campaign_daily",
        "opens",
    ): "Messages opened. The feed carries one flag per message, so repeat opens are not counted.",
    (
        "fact_email_campaign_daily",
        "unique_opens",
    ): "Messages opened at least once; the same figure as opens.",
    (
        "fact_email_campaign_daily",
        "clicks",
    ): "Messages clicked. The feed carries one flag per message, so repeat clicks are not counted.",
    (
        "fact_email_campaign_daily",
        "unique_clicks",
    ): "Messages clicked at least once; the same figure as clicks.",
    (
        "fact_email_campaign_daily",
        "unsubscribes",
    ): "Messages whose recipient unsubscribed.",
    ("fact_email_campaign_daily", "bounces"): "Messages that bounced.",
    ("fact_email_campaign_daily", "hard_bounces"): "Messages that bounced permanently.",
    ("fact_email_campaign_daily", "spam_complaints"): "Messages reported as spam.",
    (
        "fact_email_campaign_daily",
        "conversions",
    ): "Messages with an order attributed to them.",
    (
        "fact_customer_acquisition_monthly",
        "customer_acquisition_key",
    ): "Key of the row: one per month.",
    (
        "fact_customer_acquisition_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    (
        "fact_customer_acquisition_monthly",
        "new_customers",
    ): "Customers whose first order falls in the month.",
    (
        "fact_customer_lifecycle_monthly",
        "customer_lifecycle_key",
    ): "Key of the row: one per month.",
    (
        "fact_customer_lifecycle_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    (
        "fact_customer_lifecycle_monthly",
        "active_customers",
    ): "Customers who ordered in the month.",
    (
        "fact_customer_lifecycle_monthly",
        "new_customers",
    ): "Customers whose first month with an order is this one.",
    (
        "fact_customer_lifecycle_monthly",
        "retained_customers",
    ): "Customers who ordered in this month and the month before.",
    (
        "fact_customer_lifecycle_monthly",
        "reactivated_customers",
    ): "Customers who ordered in this month after a gap of at least one month.",
    (
        "fact_customer_lifecycle_monthly",
        "churned_customers",
    ): "Customers who ordered in the month before but not in this one.",
    ("fact_order_to_cash_cycle", "order_to_cash_key"): "Key of the row: one per order.",
    ("fact_order_to_cash_cycle", "customer_key"): "Customer who placed the order.",
    ("fact_order_to_cash_cycle", "location_key"): "Location the order belongs to.",
    ("fact_order_to_cash_cycle", "order_id"): "Business identifier of the order.",
    ("dim_ad_platform", "platform_key"): "Key of the advertising platform.",
    ("dim_ad_platform", "platform"): "Short code of the advertising platform.",
    (
        "dim_ad_platform",
        "platform_category",
    ): "Kind of advertising the platform sells: search or social.",
    (
        "fact_experiment_result",
        "experiment_result_key",
    ): "Key of the row: one per experiment and variant.",
    ("fact_experiment_result", "experiment_key"): "Experiment the variant belongs to.",
    (
        "fact_experiment_result",
        "variant_name",
    ): "Name of the variant; Unknown when the assignments carry none.",
    ("fact_experiment_result", "users"): "Assignments to the variant.",
    (
        "fact_experiment_result",
        "conversions",
    ): "Assignments to the variant that converted.",
    ("dim_date", "full_date"): "The calendar date the row describes.",
    (
        "fact_quota_attainment",
        "quota_attainment_key",
    ): "Key of the row: one per sales quota.",
    ("fact_quota_attainment", "owner_key"): "Employee the quota belongs to.",
    ("fact_quota_attainment", "sales_quota_key"): "Sales quota being measured.",
    (
        "fact_quota_attainment",
        "won_deal_count",
    ): "Opportunities the owner won with a close date inside the quota period.",
    (
        "fact_utilization_monthly",
        "utilization_key",
    ): "Key of the row: one per month and employee.",
    (
        "fact_utilization_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    ("fact_utilization_monthly", "employee_key"): "Employee whose time is summarised.",
    (
        "fact_utilization_monthly",
        "total_hours",
    ): "Hours on approved or invoiced timesheet entries.",
    ("fact_utilization_monthly", "billable_hours"): "Billable part of those hours.",
    (
        "fact_utilization_monthly",
        "non_billable_hours",
    ): "Total hours less billable hours.",
    ("fact_utilization_monthly", "bill_amount"): "Amount chargeable for the entries.",
    ("fact_utilization_monthly", "cost_amount"): "Cost of the entries.",
    (
        "fact_revenue_retention_monthly",
        "revenue_retention_key",
    ): "Key of the row: one per currency and month.",
    (
        "fact_revenue_retention_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    (
        "fact_inventory_balance_monthly",
        "inventory_balance_key",
    ): "Key of the row: one per product, location, legal entity and month.",
    ("fact_inventory_balance_monthly", "product_key"): "Product held.",
    ("fact_inventory_balance_monthly", "location_key"): "Location holding the stock.",
    (
        "fact_inventory_balance_monthly",
        "legal_entity_key",
    ): "Legal entity that owns the stock.",
    (
        "fact_inventory_balance_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    (
        "fact_inventory_balance_monthly",
        "movement_count",
    ): "Inventory transactions in the month; zero when the balance is carried forward.",
    (
        "fact_procure_to_pay_cycle",
        "procure_to_pay_key",
    ): "Key of the row: one per purchase order.",
    (
        "fact_procure_to_pay_cycle",
        "vendor_key",
    ): "Vendor the purchase order was placed with.",
    (
        "fact_procure_to_pay_cycle",
        "purchase_order_id",
    ): "Business identifier of the purchase order.",
    (
        "fact_purchase_order_match",
        "purchase_order_match_key",
    ): "Key of the row: one per purchase order line.",
    (
        "fact_purchase_order_match",
        "vendor_key",
    ): "Vendor the purchase order was placed with.",
    ("fact_purchase_order_match", "product_key"): "Product ordered on the line.",
    (
        "fact_purchase_order_match",
        "location_key",
    ): "Location on the purchase order line.",
    (
        "fact_purchase_order_match",
        "purchase_order_id",
    ): "Business identifier of the purchase order.",
    (
        "fact_purchase_order_match",
        "receipt_count",
    ): "Distinct receipts against the line.",
    (
        "fact_purchase_order_match",
        "bill_count",
    ): "Distinct vendor bills against the line.",
    ("fact_purchase_order_match", "rejected_quantity"): "Quantity rejected on receipt.",
    (
        "fact_headcount_monthly",
        "headcount_key",
    ): "Key of the row: one per month and department.",
    (
        "fact_headcount_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    (
        "fact_headcount_monthly",
        "department",
    ): "Department the employees were in during that month; Unknown when empty.",
    (
        "fact_headcount_monthly",
        "opening_headcount",
    ): "Employees hired before the month who had not left when it began.",
    ("fact_headcount_monthly", "starters"): "Employees hired in the month.",
    (
        "fact_headcount_monthly",
        "transfers_in",
    ): "Employees who moved into the department in the month.",
    (
        "fact_headcount_monthly",
        "transfers_out",
    ): "Employees who moved out of the department in the month.",
    (
        "fact_headcount_monthly",
        "leavers",
    ): "Employees whose termination date falls in the month.",
    (
        "fact_headcount_monthly",
        "closing_headcount",
    ): "Employees hired by the end of the month and still employed after it.",
    (
        "fact_work_item_monthly",
        "work_item_monthly_key",
    ): "Key of the row: one per month and project.",
    (
        "fact_work_item_monthly",
        "month_start_date",
    ): "First day of the calendar month the row summarises.",
    ("fact_work_item_monthly", "project_key"): "Project the work items belong to.",
    ("fact_work_item_monthly", "opened_count"): "Work items created in the month.",
    ("fact_work_item_monthly", "completed_count"): "Work items completed in the month.",
    (
        "fact_work_item_monthly",
        "late_completed_count",
    ): "Work items completed in the month after their due date.",
    (
        "fact_work_item_monthly",
        "completed_story_points",
    ): "Story points of the work items completed in the month.",
}
