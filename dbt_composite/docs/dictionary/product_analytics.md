# Product analytics data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_experiment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `experiment_key` | varchar | key | Key of the experiment: a hash, not a number. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `experiment_id` | varchar | business key | Business identifier of the experiment (A/B or multivariate test). | must be filled |
| `experiment_name` | varchar(255) | attribute | Name of the experiment. |  |
| `hypothesis` | varchar | attribute | What the experiment is expected to show. |  |
| `primary_metric` | varchar(255) | attribute | Metric the experiment is judged on. |  |
| `experiment_type` | varchar(50) | attribute | A/B, Multivariate, Feature Flag or Holdout. |  |
| `status` | varchar(50) | attribute | Draft, Running, Stopped or Concluded. |  |
| `start_timestamp` | timestamp_ntz | attribute | When users started to be assigned. | not after end_timestamp |
| `end_timestamp` | timestamp_ntz | attribute | When assignment stopped; empty while running. | not before start_timestamp |
| `traffic_allocation_pct` | number(5,2) | attribute | Share of eligible users included, 0 to 100. |  |
| `winning_variant` | varchar(100) | attribute | Variant chosen when the experiment concluded. |  |
| `owner_name` | varchar(255) | attribute | Person responsible for the experiment. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | business key | System the row came from (for example NetSuite, SAP, Dynamics 365, Xero, QuickBooks, Sage). |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_feature

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `feature_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `event_type_id` | varchar(100) | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier (e.g. amplitude, mixpanel, heap) | must be filled |
| `event_name` | varchar(255) | attribute | Raw event name (e.g. page_viewed, feature_used) |  |
| `feature_category` | varchar(100) | attribute | Product area grouping: onboarding \| core \| billing \| admin \| sharing |  |
| `display_name` | varchar(255) | attribute | Friendly label for reporting dashboards |  |
| `is_active` | boolean | attribute | FALSE if event has been deprecated or renamed |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Timestamp this row was last written by SP_LOAD |  |
| `batch_id` | number(38,0) | load metadata | Identifier of the load batch. |  |

## dim_product_user

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `user_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `user_durable_key` | varchar | durable key | The same for every version of one user. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | TRUE if this is the active version of the record |  |
| `effective_from_date` | date | version | Date from which this version of the record is valid |  |
| `effective_to_date` | date | version | Date until which this version is valid (NULL = current) |  |
| `md5_hash` | varchar | version | MD5 of SCD2-tracked attributes: COUNTRY, PLAN_TIER, IS_PAYING |  |
| `customer_key` | varchar | link | FK → REFERENCE_DATA.DIM_CUSTOMER (-1 = not linked) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `user_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier (e.g. amplitude, mixpanel, heap) | must be filled |
| `customer_id` | varchar | link source | CRM/billing customer ID where linkage exists |  |
| `platform` | varchar(30) | attribute | Product platform: web \| ios \| android \| desktop |  |
| `country` | varchar(2) | attribute | ISO 3166-1 alpha-2 country code at time of SCD2 snapshot |  |
| `plan_tier` | varchar(50) | attribute | Subscription plan tier: free \| starter \| professional \| enterprise |  |
| `is_paying` | boolean | attribute | TRUE if user was on a paid plan at time of SCD2 snapshot |  |
| `created_date` | date | attribute | Date user account was created in the product |  |
| `last_seen_date` | date | attribute | Date of most recent product event at time of snapshot |  |
| `user_properties` | variant | attribute | Platform-specific user traits as JSON at time of snapshot |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Timestamp this row was last written by SP_LOAD |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_experiment_assignment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `experiment_assignment_key` | varchar | key | Key of the experiment assignment: a hash, not a number. | must be filled |
| `experiment_key` | varchar | link | Key of the experiment this row refers to; -1 when the record has not arrived. |  |
| `user_key` | varchar | link | Key of the product user this row refers to; -1 when the record has not arrived. |  |
| `assigned_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `experiment_id` | varchar | business key | Experiment the user was assigned in. | must be filled |
| `user_id` | varchar | business key | User assigned (matches user_id in the product user feed). | must be filled |
| `variant_name` | varchar(100) | attribute | Variant the user saw. |  |
| `is_control` | boolean | attribute | True for the control variant. |  |
| `assigned_timestamp` | timestamp_ntz | attribute | When the user was assigned. | not in the future; not after conversion_timestamp |
| `first_exposure_timestamp` | timestamp_ntz | attribute | When the user first saw the variant. |  |
| `exposure_count` | number(9,0) | attribute | Times the user saw the variant. | zero or more |
| `is_converted` | boolean | attribute | True when the user reached the primary metric's goal. |  |
| `conversion_timestamp` | timestamp_ntz | attribute | When the user converted. | not before assigned_timestamp |
| `conversion_value` | number(18,2) | attribute | Value of the conversion, for revenue metrics. | zero or more |
| `platform` | varchar(50) | attribute | Platform the user was assigned on. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | business key | System the row came from (for example NetSuite, SAP, Dynamics 365, Xero, QuickBooks, Sage). |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_experiment_result

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `experiment_result_key` |  | derived | Key of the row: one per experiment and variant. | must be filled |
| `value_per_user` |  | derived | TODO: describe |  |
| `relative_uplift` |  | derived | TODO: describe |  |
| `is_significant_95` |  | derived | TODO: describe |  |

## fact_user_event

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `event_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `user_key` | varchar | link | FK → PRODUCT_ANALYTICS.DIM_PRODUCT_USER (-1 = anonymous or unresolved) Text hash in the composite models; -1 when unknown. |  |
| `session_key` | varchar | link | FK → PRODUCT_ANALYTICS.FACT_USER_SESSION (-1 = server-side event with no session) Text hash in the composite models; -1 when unknown. |  |
| `feature_key` | varchar | link | FK → PRODUCT_ANALYTICS.DIM_FEATURE (-1 = unmapped event type) Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `event_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `user_id` | varchar | link source | Source user ID for deduplication and debugging |  |
| `session_id` | varchar | link source | Business identifier of the user session; used to find `session_key`. |  |
| `event_type` | varchar(100) | link source | Raw event name (e.g. page_viewed, feature_used) |  |
| `event_timestamp` | timestamp_ntz | attribute | UTC timestamp of event occurrence | not in the future |
| `platform` | varchar(30) | attribute | Platform: web \| ios \| android \| desktop |  |
| `app_version` | varchar(20) | attribute | Client application version at time of event |  |
| `event_properties` | variant | attribute | Event-specific payload as JSON |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |

## fact_user_session

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `session_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `user_key` | varchar | link | FK → PRODUCT_ANALYTICS.DIM_PRODUCT_USER (-1 = anonymous or unresolved) Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `session_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `user_id` | varchar | link source | Source user ID for deduplication and debugging |  |
| `session_start` | timestamp_ntz | attribute | UTC timestamp of session start |  |
| `session_end` | timestamp_ntz | attribute | UTC timestamp of session end (NULL if session still open) |  |
| `duration_seconds` | number(10,0) | attribute | Total session duration in seconds | zero or more |
| `event_count` | number(10,0) | attribute | Number of events fired in the session | zero or more |
| `platform` | varchar(30) | attribute | Platform: web \| ios \| android \| desktop |  |
| `entry_screen` | varchar(255) | attribute | First screen or page viewed in the session |  |
| `exit_screen` | varchar(255) | attribute | Last screen or page viewed before session ended |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |
