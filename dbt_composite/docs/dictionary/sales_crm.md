# Sales crm data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_account

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `account_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `account_durable_key` | varchar | durable key | The same for every version of one account. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `territory_key` | varchar | link | FK to DIM_TERRITORY; -1 when unknown. |  |
| `account_owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (account owner/sales rep) Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (if account has customer record) Text hash in the composite models; -1 when unknown. |  |
| `parent_account_key` | varchar | link | FK to parent account (for account hierarchies) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | Source load timestamp of this version (set by dbt) |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `account_id` | varchar | business key | Account ID in the CRM | must be filled |
| `account_name` | varchar(500) | attribute | Account name |  |
| `account_type` | varchar(100) | attribute | Account type (Customer, Prospect, Partner, Competitor) |  |
| `parent_account_id` | varchar | attribute | Business identifier of the parent account in the account hierarchy; empty for a top-level account. |  |
| `industry` | varchar(255) | attribute | Industry vertical |  |
| `sub_industry` | varchar(255) | attribute | Industry sub-category |  |
| `account_tier` | varchar(50) | attribute | Account tier (Enterprise, Mid-Market, SMB) |  |
| `account_segment` | varchar(100) | attribute | Business segment |  |
| `company_size_range` | varchar(50) | attribute | Employee count range (1-10, 11-50, 51-200, 201-1000, 1001+) |  |
| `annual_revenue` | number(18,2) | attribute | Annual revenue |  |
| `revenue_currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `number_of_employees` | number(10,0) | attribute | Employee count |  |
| `website` | varchar(500) | attribute | Company website URL |  |
| `phone` | varchar(100) | attribute | Main phone number |  |
| `fax` | varchar(100) | attribute | Fax number |  |
| `billing_street` | varchar(500) | attribute | Billing address street |  |
| `billing_city` | varchar(100) | attribute | Billing city |  |
| `billing_state` | varchar(100) | attribute | Billing state/province |  |
| `billing_postal_code` | varchar(50) | attribute | Billing postal code |  |
| `billing_country` | varchar(100) | attribute | Billing country |  |
| `shipping_street` | varchar(500) | attribute | Shipping address street |  |
| `shipping_city` | varchar(100) | attribute | Shipping city |  |
| `shipping_state` | varchar(100) | attribute | Shipping state/province |  |
| `shipping_postal_code` | varchar(50) | attribute | Shipping postal code |  |
| `shipping_country` | varchar(100) | attribute | Shipping country |  |
| `account_owner_id` | varchar | link source | Business identifier of the employee; used to find `account_owner_key`. |  |
| `account_source` | varchar(100) | attribute | Lead source (Web, Referral, Trade Show, Cold Call) |  |
| `account_rating` | varchar(20) | attribute | Account rating (Hot, Warm, Cold) |  |
| `is_active` | boolean | attribute | True if active account |  |
| `is_customer` | boolean | attribute | True if current customer |  |
| `is_partner` | boolean | attribute | True if partner account |  |
| `customer_since_date` | date | attribute | Date became a customer |  |
| `last_activity_date` | date | attribute | Last activity date |  |
| `total_lifetime_value` | number(18,2) | attribute | Total LTV across all opportunities |  |
| `total_open_opportunities` | number(10,0) | attribute | Count of open opportunities |  |
| `total_open_pipeline_value` | number(18,2) | attribute | Sum of open opportunity amounts |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `territory_id` | varchar | link source | Business identifier of the territory; used to find `territory_key`. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `account_email` | varchar(255) | attribute | Primary account contact email (Type 1: overwritten in place, excluded from SCD2 hash) |  |

## dim_contact

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `contact_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `contact_durable_key` | varchar | durable key | The same for every version of one contact. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `account_key` | varchar | link | FK to SALES_CRM.DIM_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (unified customer master) Text hash in the composite models; -1 when unknown. |  |
| `contact_owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (sales rep) Text hash in the composite models; -1 when unknown. |  |
| `reports_to_contact_key` | varchar | link | FK to manager/reporting contact Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `contact_id` | varchar | business key | Contact ID in the CRM | must be filled |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `reports_to_contact_id` | varchar | attribute | Business identifier of the contact this person reports to; empty when none is recorded. |  |
| `first_name` | varchar(255) | attribute | First name |  |
| `last_name` | varchar(255) | attribute | Last name |  |
| `full_name` | varchar(500) | attribute | Full name |  |
| `salutation` | varchar(20) | attribute | Title (Mr., Mrs., Dr., etc.) |  |
| `title` | varchar(255) | attribute | Job title |  |
| `department` | varchar(255) | attribute | Department |  |
| `email` | varchar(255) | attribute | Email address |  |
| `phone` | varchar(100) | attribute | Phone number |  |
| `mobile_phone` | varchar(100) | attribute | Mobile phone |  |
| `mailing_street` | varchar(500) | attribute | Mailing street address |  |
| `mailing_city` | varchar(100) | attribute | Mailing city |  |
| `mailing_state` | varchar(100) | attribute | Mailing state/province |  |
| `mailing_postal_code` | varchar(50) | attribute | Mailing postal code |  |
| `mailing_country` | varchar(100) | attribute | Mailing country |  |
| `contact_role` | varchar(100) | attribute | Role (Decision Maker, Influencer, End User, Champion, Blocker) |  |
| `seniority_level` | varchar(50) | attribute | Seniority (C-Level, VP, Director, Manager, Individual Contributor) |  |
| `is_primary_contact` | boolean | attribute | True if primary contact for account |  |
| `is_decision_maker` | boolean | attribute | True if decision maker |  |
| `lead_source` | varchar(100) | attribute | Original lead source |  |
| `contact_status` | varchar(50) | attribute | Contact status (Active, Inactive, Do Not Contact) |  |
| `lead_score` | number(5,0) | attribute | Lead scoring (0-100) |  |
| `last_activity_date` | date | attribute | Last activity date |  |
| `last_email_date` | date | attribute | Last email sent date |  |
| `last_call_date` | date | attribute | Last call date |  |
| `last_meeting_date` | date | attribute | Last meeting date |  |
| `email_opt_out` | boolean | attribute | Email opt-out flag |  |
| `contact_owner_id` | varchar | link source | Business identifier of the employee; used to find `contact_owner_key`. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_lead

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `lead_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `lead_durable_key` | varchar | durable key | The same for every version of one lead. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (lead owner); -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN; -1 when unknown. |  |
| `converted_account_key` | varchar | link | FK to DIM_ACCOUNT the lead became; -1 until converted. |  |
| `converted_contact_key` | varchar | link | FK to DIM_CONTACT the lead became; -1 until converted. |  |
| `converted_opportunity_key` | varchar | link | FK to DIM_OPPORTUNITY the lead opened; -1 until converted. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `lead_id` | varchar | business key | Business identifier; part of the key of the lead. | must be filled |
| `first_name` | varchar(100) | attribute | TODO: describe |  |
| `last_name` | varchar(100) | attribute | TODO: describe |  |
| `email` | varchar(255) | attribute | TODO: describe |  |
| `phone` | varchar(50) | attribute | TODO: describe |  |
| `company_name` | varchar(255) | attribute | TODO: describe |  |
| `job_title` | varchar(100) | attribute | TODO: describe |  |
| `industry` | varchar(100) | attribute | TODO: describe |  |
| `country` | varchar(100) | attribute | TODO: describe |  |
| `lead_source` | varchar(100) | attribute | TODO: describe |  |
| `lead_status` | varchar(50) | attribute | TODO: describe |  |
| `lead_score` | number(9,2) | attribute | TODO: describe |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `created_date` | date | attribute | TODO: describe |  |
| `qualified_date` | date | attribute | TODO: describe |  |
| `converted_date` | date | attribute | TODO: describe |  |
| `converted_account_id` | varchar | link source | Business identifier of the account; used to find `converted_account_key`. |  |
| `converted_contact_id` | varchar | link source | Business identifier of the contact; used to find `converted_contact_key`. |  |
| `converted_opportunity_id` | varchar | link source | Business identifier of the opportunity; used to find `converted_opportunity_key`. |  |
| `disqualified_reason_category` | varchar(100) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_opportunity

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `opportunity_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `opportunity_durable_key` | varchar | durable key | The same for every version of one opportunity. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `account_key` | varchar | link | FK to SALES_CRM.DIM_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `primary_contact_key` | varchar | link | FK to SALES_CRM.DIM_CONTACT (primary contact) Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN (source campaign if attributed) Text hash in the composite models; -1 when unknown. |  |
| `opportunity_stage_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY_STAGE (current stage) Text hash in the composite models; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (opportunity owner) Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `primary_product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT (if single product opportunity) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `opportunity_id` | varchar | business key | Opportunity ID in the CRM | must be filled |
| `opportunity_name` | varchar(500) | attribute | Opportunity name/description |  |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `primary_contact_id` | varchar | link source | Business identifier of the contact; used to find `primary_contact_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `opportunity_stage_id` | varchar | link source | Business identifier of the opportunity stage; used to find `opportunity_stage_key`. |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `opportunity_type` | varchar(100) | attribute | Opportunity type (New Business, Existing Customer - Upgrade, Existing Customer - Renewal, Existing Customer - Downgrade) |  |
| `lead_source` | varchar(100) | attribute | Lead source for opportunity |  |
| `forecast_category` | varchar(50) | attribute | Forecast category (Pipeline, Best Case, Commit, Closed, Omitted) |  |
| `amount` | number(18,2) | attribute | Opportunity amount |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `amount_reporting_currency` | number(18,2) | attribute | Opportunity amount in USD (converted) |  |
| `expected_revenue` | number(18,2) | attribute | Expected revenue (amount * probability) |  |
| `current_stage_name` | varchar(255) | attribute | Current stage name (denormalised from DIM_OPPORTUNITY_STAGE) |  |
| `probability_pct` | number(5,2) | attribute | Win probability percentage (0-100) |  |
| `is_closed` | boolean | attribute | True if opportunity is closed (won or lost) |  |
| `is_won` | boolean | attribute | True if opportunity was won |  |
| `created_date` | date | attribute | Opportunity creation date |  |
| `close_date` | date | attribute | Expected/actual close date |  |
| `closed_date` | date | attribute | Actual closed date (if closed) |  |
| `first_meeting_date` | date | attribute | Date of first meeting |  |
| `last_activity_date` | date | attribute | Last activity date |  |
| `stage_duration_days` | number(10,0) | attribute | Days in current stage |  |
| `total_opportunity_age_days` | number(10,0) | attribute | Days since opportunity creation |  |
| `sales_cycle_days` | number(10,0) | attribute | Total days from creation to close (if closed) |  |
| `primary_competitor` | varchar(255) | attribute | Primary competitor name |  |
| `loss_reason` | varchar(255) | attribute | Reason for loss (if closed lost) |  |
| `loss_description` | string | attribute | Detailed loss description |  |
| `primary_product_id` | varchar | link source | Business identifier of the product; used to find `primary_product_key`. |  |
| `product_quantity` | number(18,2) | attribute | Product quantity |  |
| `next_step` | string | attribute | Next step in sales process |  |
| `description` | string | attribute | Opportunity description |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_opportunity_stage

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `opportunity_stage_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `stage_id` | varchar | business key | Business identifier for stage | must be filled |
| `stage_name` | varchar(255) | attribute | Stage display name (Prospecting, Qualification, Proposal, Negotiation, Closed Won, Closed Lost) |  |
| `stage_category` | varchar(50) | attribute | Stage category (Pipeline, Commit, Closed) |  |
| `stage_order` | number(3,0) | attribute | Sequential stage order in sales process (1, 2, 3...) |  |
| `is_closed` | boolean | attribute | True if closed stage (won or lost) |  |
| `is_won` | boolean | attribute | True if closed won |  |
| `is_lost` | boolean | attribute | True if closed lost) |  |
| `default_probability_pct` | number(5,2) | attribute | Default win probability for this stage (0-100) |  |
| `forecast_category` | varchar(50) | attribute | Forecast category (Pipeline, Best Case, Commit, Omitted) |  |
| `is_active` | boolean | attribute | True if stage is currently in use |  |
| `description` | string | attribute | Stage description and criteria |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_territory

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `territory_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `territory_durable_key` | varchar | durable key | The same for every version of one sales territory. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (territory owner); -1 when unknown. |  |
| `parent_territory_key` | varchar | link | Durable key of the territory this one sits in; -1 at the top. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `territory_id` | varchar | business key | Business identifier; part of the key of the territory. | must be filled |
| `parent_territory_id` | varchar | attribute | TODO: describe |  |
| `territory_name` | varchar(255) | attribute | TODO: describe |  |
| `region` | varchar(100) | attribute | TODO: describe |  |
| `territory_country_code` | varchar(2) | attribute | TODO: describe |  |
| `owner_employee_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_commission

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `commission_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `opportunity_key` | varchar | link | FK to DIM_OPPORTUNITY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `paid_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `commission_id` | varchar | business key | Business identifier; part of the key of the commission. | must be filled |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `opportunity_id` | varchar | link source | Business identifier of the opportunity; used to find `opportunity_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `period_end_date` | date | attribute | TODO: describe |  |
| `base_amount` | number(18,2) | attribute | TODO: describe |  |
| `commission_rate` | number(9,6) | attribute | TODO: describe |  |
| `commission_amount` | number(18,2) | attribute | What the seller earns. Pay, so masked for ordinary roles. |  |
| `commission_status` | varchar(50) | attribute | TODO: describe |  |
| `paid_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_forecast_submission

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `forecast_submission_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `owner_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `territory_key` | varchar | link | FK to DIM_TERRITORY; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `submitted_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `submission_id` | varchar | business key | Business identifier; part of the key of the forecast submission. | must be filled |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `territory_id` | varchar | link source | Business identifier of the territory; used to find `territory_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `submitted_date` | date | attribute | TODO: describe |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `forecast_category` | varchar(50) | attribute | TODO: describe |  |
| `forecast_amount` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_opportunity_stage_change

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `stage_change_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `opportunity_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY (current version) Text hash in the composite models; -1 when unknown. |  |
| `account_key` | varchar | link | FK to SALES_CRM.DIM_ACCOUNT (denormalised for easier querying) Text hash in the composite models; -1 when unknown. |  |
| `from_stage_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY_STAGE (previous stage) Text hash in the composite models; -1 when unknown. |  |
| `to_stage_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY_STAGE (new stage) Text hash in the composite models; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (opportunity owner at time of change) Text hash in the composite models; -1 when unknown. |  |
| `changed_by_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (user who made the change) Text hash in the composite models; -1 when unknown. |  |
| `change_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `change_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `change_timestamp` | timestamp_ntz | business key | Stage change event timestamp | must be filled |
| `opportunity_id` | varchar | business key | Business identifier; part of the key of the opportunity stage change. | must be filled |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `from_stage_id` | varchar | link source | Business identifier of the opportunity stage; used to find `from_stage_key`. |  |
| `to_stage_id` | varchar | link source | Business identifier of the opportunity stage; used to find `to_stage_key`. |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `from_stage_name` | varchar(255) | attribute | Previous stage name |  |
| `to_stage_name` | varchar(255) | attribute | New stage name |  |
| `from_stage_order` | number(3,0) | attribute | Previous stage order |  |
| `to_stage_order` | number(3,0) | attribute | New stage order |  |
| `is_forward_movement` | boolean | attribute | True if stage order increased (progression) |  |
| `is_backward_movement` | boolean | attribute | True if stage order decreased (regression) |  |
| `opportunity_amount` | number(18,2) | attribute | Opportunity amount at time of change |  |
| `opportunity_close_date` | date | attribute | Expected close date at time of change |  |
| `probability_pct` | number(5,2) | attribute | Win probability at time of change |  |
| `from_probability_pct` | number(5,2) | attribute | Previous probability percentage |  |
| `to_probability_pct` | number(5,2) | attribute | New probability percentage |  |
| `probability_change` | number(5,2) | attribute | Change in probability (TO - FROM) |  |
| `from_amount` | number(18,2) | attribute | Previous amount (if amount changed simultaneously) |  |
| `to_amount` | number(18,2) | attribute | New amount |  |
| `amount_change` | number(18,2) | attribute | Change in amount |  |
| `days_in_previous_stage` | number(10,0) | attribute | Number of days spent in previous stage |  |
| `business_days_in_previous_stage` | number(10,0) | attribute | Business days in previous stage (excludes weekends) |  |
| `expected_days_in_stage` | number(10,2) | attribute | Historical average days in this stage |  |
| `variance_from_expected_days` | number(10,2) | attribute | Actual - Expected days (negative = faster than average) | zero or more |
| `is_first_stage` | boolean | attribute | True if this is the first stage change (from creation) |  |
| `is_closed_won` | boolean | attribute | True if moved to closed won stage |  |
| `is_closed_lost` | boolean | attribute | True if moved to closed lost stage |  |
| `is_reopened` | boolean | attribute | True if moved from closed back to open |  |
| `change_reason` | varchar(255) | attribute | Reason for stage change |  |
| `changed_by_id` | varchar | link source | Business identifier of the employee; used to find `changed_by_key`. |  |
| `total_opportunity_age_days` | number(10,0) | attribute | Total days since opportunity creation | zero or more |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_pipeline_snapshot_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `snapshot_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `opportunity_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY (version active on snapshot date) Text hash in the composite models; -1 when unknown. |  |
| `account_key` | varchar | link | FK to SALES_CRM.DIM_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `stage_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY_STAGE (current stage on snapshot date) Text hash in the composite models; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (opportunity owner) Text hash in the composite models; -1 when unknown. |  |
| `primary_contact_key` | varchar | link | FK to SALES_CRM.DIM_CONTACT Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN (source campaign) Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (if linked) Text hash in the composite models; -1 when unknown. |  |
| `snapshot_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `snapshot_date` | date | business key | Date of snapshot | must be filled |
| `opportunity_id` | varchar | business key | Opportunity ID in the CRM | must be filled |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `stage_id` | varchar | link source | Business identifier of the opportunity stage; used to find `stage_key`. |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `primary_contact_id` | varchar | link source | Business identifier of the contact; used to find `primary_contact_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `opportunity_name` | varchar(500) | attribute | Opportunity name |  |
| `current_stage_name` | varchar(255) | attribute | Current stage name |  |
| `current_stage_order` | number(3,0) | attribute | Current stage order |  |
| `probability_pct` | number(5,2) | attribute | Win probability percentage on snapshot date |  |
| `amount` | number(18,2) | attribute | Opportunity amount on snapshot date |  |
| `currency_code` | varchar(3) | attribute | Currency code |  |
| `amount_reporting_currency` | number(18,2) | attribute | Opportunity amount in USD |  |
| `weighted_amount` | number(18,2) | attribute | Amount * Probability (forecast amount) |  |
| `created_date` | date | attribute | Opportunity creation date |  |
| `close_date` | date | attribute | Expected close date on snapshot date |  |
| `actual_close_date` | date | attribute | Actual close date (if closed) |  |
| `is_open` | boolean | attribute | True if opportunity is open on snapshot date |  |
| `is_closed` | boolean | attribute | True if opportunity is closed on snapshot date |  |
| `is_won` | boolean | attribute | True if opportunity was won |  |
| `is_lost` | boolean | attribute | True if opportunity was lost |  |
| `age_days` | number(10,0) | attribute | Days since opportunity creation (snapshot_date - created_date) | zero or more |
| `days_in_current_stage` | number(10,0) | attribute | Days in current stage as of snapshot |  |
| `days_to_close` | number(10,0) | attribute | Days from snapshot to expected close (close_date - snapshot_date) |  |
| `days_overdue` | number(10,0) | attribute | Days past expected close date (NULL if not past due) |  |
| `opportunity_type` | varchar(100) | attribute | Opportunity type |  |
| `forecast_category` | varchar(50) | attribute | Forecast category on snapshot date |  |
| `is_new_this_week` | boolean | attribute | True if created in last 7 days from snapshot |  |
| `is_new_this_month` | boolean | attribute | True if created in same month as snapshot |  |
| `is_closing_this_week` | boolean | attribute | True if expected to close within 7 days |  |
| `is_closing_this_month` | boolean | attribute | True if expected to close in same month as snapshot |  |
| `is_closing_this_quarter` | boolean | attribute | True if expected to close in same quarter as snapshot |  |
| `is_stale` | boolean | attribute | True if open for > 90 days with no recent activity |  |
| `stage_changed_flag` | boolean | attribute | True if stage changed since previous day |  |
| `amount_changed_flag` | boolean | attribute | True if amount changed since previous day |  |
| `owner_changed_flag` | boolean | attribute | True if owner changed since previous day |  |
| `close_date_pushed_flag` | boolean | attribute | True if close date was pushed out since previous day |  |
| `amount_change_from_prior_day` | number(18,2) | attribute | Change in amount from previous day |  |
| `close_date_change_days` | number(10,0) | attribute | Days close date moved (positive = pushed out) | zero or more |
| `owner_name` | varchar(500) | attribute | Opportunity owner name (denormalised) |  |
| `owner_territory` | varchar(255) | attribute | Owner sales territory |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source CRM system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_quota_attainment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `quota_attainment_key` |  | derived | Key of the row: one per sales quota. | must be filled |
| `quota_target` |  | derived | TODO: describe |  |
| `achieved` |  | derived | TODO: describe |  |
| `attainment_pct` |  | derived | TODO: describe |  |

## fact_quote

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `quote_line_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `account_key` | varchar | link | FK to DIM_ACCOUNT; -1 when unknown. |  |
| `contact_key` | varchar | link | FK to DIM_CONTACT; -1 when unknown. |  |
| `opportunity_key` | varchar | link | FK to DIM_OPPORTUNITY; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (quote owner); -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `quote_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `expiry_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `accepted_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `quote_id` | varchar | business key | Business identifier; part of the key of the quote. | must be filled |
| `line_number` | number(9,0) | business key | Business identifier; part of the key of the quote. | must be filled |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `contact_id` | varchar | link source | Business identifier of the contact; used to find `contact_key`. |  |
| `opportunity_id` | varchar | link source | Business identifier of the opportunity; used to find `opportunity_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `quote_date` | date | attribute | TODO: describe |  |
| `expiry_date` | date | attribute | TODO: describe |  |
| `quote_status` | varchar(50) | attribute | TODO: describe |  |
| `accepted_date` | date | attribute | TODO: describe |  |
| `quantity` | number(18,4) | attribute | TODO: describe |  |
| `unit_price` | number(18,2) | attribute | TODO: describe |  |
| `discount_amount` | number(18,2) | attribute | TODO: describe |  |
| `line_total_amount` | number(18,2) | attribute | TODO: describe |  |
| `quote_total_amount` | number(18,2) | attribute | The whole quote's total, repeated on each line: do not add it up across lines. |  |
| `converted_order_id` | varchar | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_sales_activity

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `sales_activity_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `opportunity_key` | varchar | link | FK to SALES_CRM.DIM_OPPORTUNITY (nullable - may not be linked to opp) Text hash in the composite models; -1 when unknown. |  |
| `account_key` | varchar | link | FK to SALES_CRM.DIM_ACCOUNT (nullable) Text hash in the composite models; -1 when unknown. |  |
| `contact_key` | varchar | link | FK to SALES_CRM.DIM_CONTACT (nullable) Text hash in the composite models; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (sales rep who performed activity) Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN (if activity part of campaign) Text hash in the composite models; -1 when unknown. |  |
| `created_by_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (user who created activity) Text hash in the composite models; -1 when unknown. |  |
| `activity_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `activity_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `activity_id` | varchar | business key | Source system activity ID | must be filled |
| `activity_timestamp` | timestamp_ntz | attribute | Activity start timestamp |  |
| `completed_timestamp` | timestamp_ntz | attribute | Activity completion timestamp |  |
| `opportunity_id` | varchar | link source | Business identifier of the opportunity; used to find `opportunity_key`. |  |
| `account_id` | varchar | link source | Business identifier of the account; used to find `account_key`. |  |
| `contact_id` | varchar | link source | Business identifier of the contact; used to find `contact_key`. |  |
| `owner_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `activity_type` | varchar(100) | attribute | Activity type (Call, Email, Meeting, Task, LinkedIn Message) |  |
| `activity_subtype` | varchar(100) | attribute | Activity subtype (Outbound Call, Inbound Call, Demo, Follow-up) |  |
| `activity_category` | varchar(50) | attribute | Category (Prospecting, Discovery, Demo, Negotiation, Follow-up) |  |
| `subject` | varchar(500) | attribute | Activity subject/title |  |
| `description` | string | attribute | Activity description/notes |  |
| `status` | varchar(50) | attribute | Activity status (Completed, In Progress, Cancelled, Not Started) |  |
| `priority` | varchar(20) | attribute | Priority (High, Medium, Low) |  |
| `call_duration_seconds` | number(10,0) | attribute | Call duration in seconds (for call activities) | zero or more |
| `call_result` | varchar(100) | attribute | Call result (Connected, Left Message, No Answer, Busy, Wrong Number) |  |
| `call_disposition` | varchar(100) | attribute | Call disposition (Interested, Not Interested, Follow-up Needed) |  |
| `is_inbound_call` | boolean | attribute | True if inbound call |  |
| `meeting_duration_minutes` | number(10,0) | attribute | Meeting duration in minutes | zero or more |
| `attendee_count` | number(5,0) | attribute | Number of attendees | zero or more |
| `is_demo` | boolean | attribute | True if demo/presentation meeting |  |
| `is_onsite` | boolean | attribute | True if onsite meeting (vs remote) |  |
| `is_email_sent` | boolean | attribute | True if email was sent |  |
| `is_email_opened` | boolean | attribute | True if email was opened |  |
| `is_email_clicked` | boolean | attribute | True if email link was clicked |  |
| `is_email_bounced` | boolean | attribute | True if email bounced |  |
| `is_task_completed` | boolean | attribute | True if task was completed |  |
| `days_to_complete` | number(10,0) | attribute | Days from creation to completion |  |
| `is_completed` | boolean | attribute | True if activity was completed |  |
| `is_overdue` | boolean | attribute | True if activity completed past due date |  |
| `due_date` | date | attribute | Activity due date |  |
| `is_logged_call` | boolean | attribute | True if automatically logged (vs manual entry) |  |
| `is_cadence_activity` | boolean | attribute | True if part of automated sales cadence |  |
| `cadence_name` | varchar(255) | attribute | Name of sales cadence if applicable |  |
| `cadence_step` | number(5,0) | attribute | Step in cadence sequence |  |
| `is_marketing_attributed` | boolean | attribute | True if activity attributed to marketing campaign |  |
| `source_campaign_id` | varchar | attribute | Source marketing campaign ID |  |
| `has_notes` | boolean | attribute | True if activity includes notes/description |  |
| `note_length` | number(10,0) | attribute | Length of notes (characters) |  |
| `next_step` | string | attribute | Documented next step from this activity |  |
| `follow_up_date` | date | attribute | Scheduled follow-up date |  |
| `created_by_id` | varchar | link source | Business identifier of the employee; used to find `created_by_key`. |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | business key | Source CRM system | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_sales_quota

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `sales_quota_key` | varchar | key | Key of the sales quota: a hash, not a number. | must be filled |
| `territory_key` | varchar | link | FK to DIM_TERRITORY; -1 when unknown. |  |
| `owner_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `quota_period_start_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `quota_period_end_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `owner_id` | varchar | business key | Employee who carries the quota (matches owner_id on opportunities). | must be filled |
| `quota_period_start_date` | date | business key | First day of the quota period. | must be filled; not after quota_period_end_date |
| `quota_type` | varchar(50) | business key | What the quota counts: Bookings, Revenue, New Logos, Pipeline or another measure. | must be filled |
| `quota_period_end_date` | date | attribute | Last day of the quota period. | not before quota_period_start_date |
| `quota_period_name` | varchar(50) | attribute | Name of the period, for example FY26 Q1. |  |
| `territory_name` | varchar(255) | attribute | Territory the quota covers. |  |
| `team_name` | varchar(255) | attribute | Sales team of the owner. |  |
| `quota_amount` | number(18,2) | attribute | Target value for the period. Leave empty for a count quota. | zero or more |
| `quota_count` | number(9,0) | attribute | Target count for a count quota (new logos, meetings); send it with no quota_amount, and attainment counts won deals. | zero or more |
| `currency_code` | varchar(3) | link source | Currency of the quota amount. |  |
| `territory_id` | varchar | link source | Business identifier of the territory; used to find `territory_key`. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
