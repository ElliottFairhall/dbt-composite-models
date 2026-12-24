# Business glossary

Last updated: 2026-12-23 · commit 879f6d199

Terms for the business, taken from the original table comments where they exist. Definitions marked *generated* were not written by the business and need an owner. The technical terms are in [glossary.md](glossary.md).

## Domains

| Domain | Purpose |
| --- | --- |
| contracts | TODO: describe |
| customer service | Customer support and service analytics including tickets, agent performance, and customer satisfaction. Enables support operations optimisation and customer experience improvement. |
| customers | Customer loyalty, membership, and engagement analytics. Extends the core DIM_CUSTOMER from REFERENCE_DATA with loyalty-specific dimensions and facts. |
| data quality | TODO: describe |
| email marketing | Provides a concise cross-campaign-type performance scorecard per source system, enabling comparison of |
| engineering | TODO: describe |
| finance | Financial accounting data including General Ledger, Accounts Receivable, Accounts Payable, and corporate spend. Enables financial reporting, cash flow management, and expense analytics. |
| food service | TODO: describe |
| locations | Location-specific performance, targets, and operational analytics. Extends the core DIM_LOCATION from REFERENCE_DATA with location-specific facts and metrics. |
| manufacturing | TODO: describe |
| marketing | Marketing analytics including campaigns, digital advertising, customer engagement, and attribution. Enables marketing ROI measurement, customer journey analysis, and campaign optimisation. |
| metadata | Data governance, pipeline monitoring, semantic models, and operational metadata. Provides the infrastructure for data quality, ETL monitoring, and self-service documentation. |
| orders | Transactional order data including in-store, online, and delivery orders. The core fact table for sales analysis, revenue reporting, and operational metrics. |
| paid media | Provides a monthly view of spend efficiency, conversion performance, and platform share for each paid |
| payments | Payment processing, tender types, disputes, and gateway metrics. Tracks all payment events associated with orders including refunds and chargebacks. |
| product analytics | TODO: describe |
| products | Product catalogue, menu items, inventory, and budget management. Provides the foundation for sales analysis, inventory optimisation, and product performance tracking. |
| professional services | TODO: describe |
| recruiting | TODO: describe |
| reference data | Contains conformed dimensions shared across all business domains. These are the foundational reference tables that provide consistent dimensional context for all fact tables throughout the data warehouse. |
| risk compliance | TODO: describe |
| sales crm | Sales pipeline, CRM, and business development analytics. Tracks opportunities, accounts, contacts, and sales activities for revenue forecasting and sales performance management. |
| shared | TODO: describe |
| subscriptions | TODO: describe |
| supply chain | Procurement, receiving, and vendor performance analytics. Enables supply chain optimisation, vendor management, and inventory replenishment tracking. |
| sustainability | TODO: describe |
| work management | TODO: describe |
| workforce | Workforce management including time and attendance, payroll, performance, and training. Enables labour cost analysis, scheduling optimisation, and employee engagement tracking. |

## Entities

| Term | Kind | Meaning |
| --- | --- | --- |
| abandoned cart (`fact_abandoned_cart`) | Fact | Shopify abandoned cart fact at line item grain. Tracks cart abandonment for recovery campaigns and conversion optimisation. Links to PRODUCTS.DIM_PRODUCT and REFERENCE_DATA.DIM_CUSTOMER. Tracks recovery efforts (email, SMS) and outcomes. Enables cart abandonment rate analysis, recovery ROI, and checkout funnel optimisation. |
| account (`dim_account`) | Type 2 dimension | Salesforce/HubSpot Account dimension (SCD2) for B2B customer accounts, prospects, and partners. Links to REFERENCE_DATA.DIM_CUSTOMER via SALESFORCE_ACCOUNT_ID for unified customer view. Supports account hierarchies and territory management. |
| accounting period (`dim_accounting_period`) | Type 1 dimension | Accounting periods of each legal entity with their dates and close status (open, closed, locked), for period-close tracking and postings after close. dbt composite model: Type 1 dimension; key accounting_period_key is a hash of the business key (legal_entity_id, fiscal_year, fiscal_period); feed INTEGRATED_DB.FINANCE.stg_dim_accounting_period. (generated) |
| ad (`dim_ad__marketing`) | Type 2 dimension | Individual ad dimension (SCD2) tracking creative content, targeting, and performance. Lowest grain in ad hierarchy: Campaign → Ad Set → Ad. Links to FACT_AD_PERFORMANCE_DAILY for daily metrics. |
| ad (`dim_ad__paid_media`) | Type 2 dimension | Ad (creative) dimension (SCD2). Tracks changes to ad name, status, and creative attributes. ADSET_NAME denormalised for reporting convenience. |
| ad account (`dim_ad_account__marketing`) | Type 2 dimension | Advertising account dimension (SCD2) for multi-platform digital marketing (Facebook, Google, LinkedIn). Tracks account status and configuration changes. Links to FACT_AD_PERFORMANCE_DAILY for ad spend and revenue metrics. |
| ad account (`dim_ad_account__paid_media`) | Type 2 dimension | Ad account dimension (SCD2). One current row per account per platform. |
| ad campaign (`dim_ad_campaign`) | Type 2 dimension | Ad campaign dimension (SCD2). Tracks changes to campaign name, status, objective, and budget. |
| ad performance daily (`fact_ad_performance_daily__marketing`) | Fact | Daily ad performance fact at ad grain for multi-platform digital advertising (Facebook, Google, LinkedIn). Tracks impressions, clicks, conversions, spend, and ROAS. Grain: one row per ad per day per platform. |
| ad performance daily (`fact_ad_performance_daily__paid_media`) | Fact | Daily ad performance fact. Mutable — re-stated rows from platforms are upserted on (REPORT_DATE, AD_ID, PLATFORM). Computed efficiency metrics (CTR, CPC, CPM, ROAS) calculated at load time. |
| ad platform (`dim_ad_platform`) | Table | Static platform lookup dimension. One row per paid media platform. Seeded by SP_LOAD_DIM_AD_PLATFORM. No SCD2 — platform metadata changes are overwritten in place. |
| ad set (`dim_ad_set`) | Type 2 dimension | Ad set/ad group dimension (SCD2) tracking targeting criteria, budgets, and bid strategies. Links campaigns to individual ads with hierarchical relationship: Campaign → Ad Set → Ad. |
| agent (`dim_agent`) | Type 2 dimension | Support agent dimension (SCD2) extending REFERENCE_DATA.DIM_EMPLOYEE with customer service attributes. Tracks agent tier, specialties, team assignment, and performance metrics. Links to Zendesk/Intercom/Freshdesk agent records. |
| alert (`fact_alert`) | Table | Alert fact storing operational incidents, severity, ownership, and linkage to pipeline runs. |
| ap bill (`fact_ap_bill`) | Fact | Accounts Payable bill/vendor invoice fact at line item grain from QuickBooks/Xero/NetSuite. Links to SUPPLY_CHAIN.FACT_PURCHASE_ORDER via PURCHASE_ORDER_ID for procurement tracking. Tracks payment status, aging, early payment discounts, and approval workflow for cash flow management and vendor relationship optimisation. |
| ap payment (`fact_ap_payment`) | Fact | Payments made to suppliers and the bills each paid, with early-payment discounts offered and taken. Feeds days-payable, discount capture and procure-to-pay reports. dbt composite model: Fact; key ap_payment_key is a hash of the grain (payment_id, application_line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ap_payment. (generated) |
| application (`fact_application`) | Fact | Accumulating snapshot fact for job applications. Natural key: APPLICATION_ID + SOURCE_SYSTEM. All stage timestamps update as candidate progresses. Pre-computed flags and time metrics for efficient pipeline reporting. Grain: one row per application. |
| ar invoice (`fact_ar_invoice`) | Fact | Accounts Receivable invoice fact at line item grain from QuickBooks/Xero/NetSuite. Links to ORDERS facts via ORDER_ID for revenue recognition and to REFERENCE_DATA.DIM_CUSTOMER for AR aging analytics. Tracks payment status, aging, and collection metrics for cash flow forecasting. |
| ar receipt (`fact_ar_receipt`) | Fact | Customer payments received and how each was applied to invoices (cash application), with discounts, write-offs and reversals. Feeds collections, days-to-pay and cash reports. dbt composite model: Fact; key ar_receipt_key is a hash of the grain (receipt_id, application_line_number); feed INTEGRATED_DB.FINANCE.stg_fact_ar_receipt. (generated) |
| asset depreciation (`fact_asset_depreciation`) | Fact | Depreciation of each fixed asset by period and depreciation book: charge, accumulated depreciation, impairment and net book value. dbt composite model: Fact; key asset_depreciation_key is a hash of the grain (asset_id, depreciation_book, fiscal_year, fiscal_period); feed INTEGRATED_DB.FINANCE.stg_fact_asset_depreciation. (generated) |
| attribution touchpoint (`fact_attribution_touchpoint`) | Fact | Multi-touch attribution fact capturing all customer marketing touchpoints across channels (paid ads, email, website, social). Enables first-touch, last-touch, linear, and data-driven attribution modeling. Links touchpoints to eventual conversions for journey analysis. Grain: one row per customer touchpoint. |
| audience (`dim_audience`) | Type 2 dimension | Audience/targeting list dimension (SCD2) for custom audiences, lookalikes, and retargeting segments across advertising platforms. Tracks audience size and status changes over time. Used in ad set targeting configuration. |
| bank account (`dim_bank_account`) | Type 2 dimension | Bank account dimension: one row per version of each bank account, with an unknown member. (generated) |
| bank transaction (`fact_bank_transaction`) | Fact | One row per line on a bank statement, with whether it has been matched to the ledger or a payment. (generated) |
| benefit enrolment (`fact_benefit_enrolment`) | Fact | One row per employee and benefit they joined. (generated) |
| bill of material (`dim_bill_of_material`) | Type 1 dimension | Bill of materials line: which components, and how much of each, make one unit of a product, with scrap allowance, sourcing and the dates the line applies. One row per bill line. Built when the sectors var is unset or lists manufacturing. dbt composite model: Type 1 dimension; key bom_line_key is a hash of the business key (bom_id, line_number); feed INTEGRATED_DB.PRODUCTS.stg_dim_bill_of_material. (generated) |
| budget (`dim_budget`) | Type 1 dimension | Dimension table for defining budget scenarios and periods. |
| budget daily (`fact_budget_daily`) | Fact | Fact table for daily budget targets by location and category. |
| build run (`fact_build_run`) | Fact | One row per run of a build and test pipeline. (generated) |
| business unit (`dim_business_unit`) | Type 1 dimension | Business unit hierarchy dimension providing ownership context for reporting across domains. |
| campaign (`dim_campaign`) | Type 2 dimension | CONFORMED DIMENSION: Campaign master for marketing attribution across all channels and platforms. Used by Marketing (ads, GA4, email), Sales/CRM (opportunity source), and E-commerce (order attribution). Enables unified campaign ROI analysis and lead-to-cash attribution across domains. |
| campaign performance (`fact_campaign_performance`) | Fact | Event-level marketing performance fact for engagement, attribution, and conversions. |
| candidate (`dim_candidate`) | Type 1 dimension | SCD Type 1 dimension for candidate profiles. Natural key: CANDIDATE_ID + SOURCE_SYSTEM. No history — current state only. PII columns (FIRST_NAME, LAST_NAME, EMAIL) should have masking policies applied for non-HR roles. |
| channel (`dim_channel`) | Type 1 dimension | Conformed channel dimension covering ordering, marketing, and METADATA touchpoints. |
| commission (`fact_commission`) | Fact | One row per commission earned by a seller in a period. (generated) |
| contact (`dim_contact`) | Type 2 dimension | Salesforce/HubSpot Contact dimension (SCD2) for B2B contacts within accounts. Links to REFERENCE_DATA.DIM_CUSTOMER via SALESFORCE_CONTACT_ID for unified customer 360 view. Tracks contact roles, engagement, and reporting relationships. |
| contract (`dim_contract`) | Type 1 dimension | Contract or agreement with a customer, supplier or partner: parties, owner, term, renewal rules, notice period, value and payment terms. One row per contract, latest values; send amendments to the event feed. Built when the sectors var is unset or lists contracts. dbt composite model: Type 1 dimension; key contract_key is a hash of the business key (contract_id); feed INTEGRATED_DB.FINANCE.stg_dim_contract. (generated) |
| contract event (`fact_contract_event`) | Fact | Contract event fact at event grain: signature, amendments, renewals, termination and expiry, with the change in value and the new end date. Built when the sectors var is unset or lists contracts. dbt composite model: Fact; key contract_event_key is a hash of the grain (contract_event_id); feed INTEGRATED_DB.FINANCE.stg_fact_contract_event. (generated) |
| contract obligation (`fact_contract_obligation`) | Fact | Contract obligation fact at obligation grain: deliverables, payments, service levels and key dates with due and completed dates, days late, amounts and penalties. Built when the sectors var is unset or lists contracts. dbt composite model: Fact; key obligation_key is a hash of the grain (obligation_id); feed INTEGRATED_DB.FINANCE.stg_fact_contract_obligation. (generated) |
| control test (`fact_control_test`) | Fact | One row per test of a control. (generated) |
| corporate spend (`fact_corporate_spend`) | Fact | Corporate spend fact table integrating Brex (cards/expenses) and Brightflag (legal spend). Tracks employee expenses, approvals, and GL coding. |
| cost centre (`dim_cost_center`) | Type 2 dimension | Cost centres (departments, teams, sites or budget holders) that costs and revenue are charged to, with their hierarchy, function and owner. dbt composite model: Type 2 dimension; key cost_center_key is a hash of the business key (cost_center_id); feed INTEGRATED_DB.FINANCE.stg_dim_cost_center. (generated) |
| course (`dim_course`) | Type 2 dimension | Learning and Development course dimension from LMS. Tracks training catalog, categories, and skills. |
| creative (`dim_creative`) | Type 2 dimension | SCD2 creative asset dimension: one row per version of each creative. Links campaigns to media metadata for performance analysis. IS_CURRENT/EFFECTIVE_FROM_DATE/EFFECTIVE_TO_DATE/MD5_HASH implement Type 2 history. |
| currency (`dim_currency`) | Type 2 dimension | CONFORMED DIMENSION: Currency master with historical exchange rates (SCD2). Used across Finance (GL, AR, AP), Orders, Payments, Sales/CRM for multi-currency transaction support and accurate revenue reporting. Exchange rates updated daily for financial consolidation and FX gain/loss calculation. |
| customer (`dim_customer`) | Type 2 dimension | Customer master (conformed) SCD2 with MD5 hashdiff to avoid unnecessary versioning. ENHANCED: Unified customer 360 view with System IDs (Salesforce, Shopify, HubSpot, Zendesk, Stripe, GA4) for cross-system customer matching and MDM-style deduplication. Supports B2B/B2C classification and multi-source tracking. |
| customer acquisition monthly (`fact_customer_acquisition_monthly`) | Table | Customer acquisition by month: marketing spend, customers whose first order fell in the month, first-order value, revenue in the 90 days from the first order, blended cost per new customer (CAC) and 90-day revenue over spend. Needs the orders domain. dbt composite model: table built by its own SQL; key customer_acquisition_key is a hash of the grain (month_start_date); reads fact_order, fact_marketing_spend_daily, dim_date. (generated) |
| customer feedback (`fact_customer_feedback`) | Fact | Voice-of-customer fact storing survey, review, and social feedback linked to marketing touchpoints. |
| customer identity (`bridge_customer_identity`) | Table | The shared ID of every customer source record. Records linked directly or through others share it. dbt composite model: table; reads stg_identity_customer and bridge_customer_match. (generated) |
| customer interaction (`fact_customer_interaction`) | Fact | Customer interaction fact covering METADATA, digital, and engagement events across channels. |
| customer lifecycle monthly (`fact_customer_lifecycle_monthly`) | Table | Customer lifecycle by month from orders: active, new, retained, reactivated and churned customers. A customer is the order's customer_id. dbt composite model: table built by its own SQL; key customer_lifecycle_key is a hash of the grain (month_start_date); reads fact_order. (generated) |
| customer match (`bridge_customer_match`) | Table | Pairs of source records that look alike: the rule that says so and what follows. 'auto' links them, 'review' asks a person, 'split' keeps them apart. dbt composite model: table; reads stg_identity_customer. (generated) |
| customer preference (`dim_customer_preference`) | Type 1 dimension | Customer preference & consent dimension for content interests, channels, and blackout windows. |
| customer score (`fact_customer_score`) | Fact | Customer scoring fact storing model outputs for propensity, churn, and affinity use cases. |
| customer touchpoint (`fact_customer_touchpoint`) | Fact | Multi-touch attribution fact capturing sequenced customer exposures and weights across channels. |
| data request (`fact_data_request`) | Fact | One row per data subject request, with its deadline and when it was met. (generated) |
| date (`dim_date`) | Table | Conformed Date dimension with calendar and fiscal attributes for time-series analysis. |
| demand forecast (`fact_demand_forecast`) | Fact | One row per forecast of demand for a product at a site in a period. (generated) |
| deployment (`fact_deployment`) | Fact | Mutable fact for deployments. Natural key: DEPLOYMENT_ID + SOURCE_SYSTEM. IS_PRODUCTION and IS_SUCCESS computed at load time for efficient DORA metric queries. |
| device (`dim_device`) | Type 1 dimension | Device dimension for digital analytics and cross-channel attribution. |
| digital interaction (`fact_digital_interaction`) | Fact | Clickstream-level fact capturing digital engagement events across web and app properties. |
| email campaign (`dim_email_campaign`) | Type 2 dimension | Email campaign dimension with SCD2. Tracks email-platform-specific campaign attributes. Complementary to REFERENCE_DATA.DIM_CAMPAIGN (generic multi-channel). Grain: one row per campaign version per source platform. |
| email campaign daily (`fact_email_campaign_daily`) | Table | Daily campaign-level email performance fact (aggregate from message-recipient events). Grain: one row per campaign per send date per source platform. Avoids duplication with MARKETING.FACT_EMAIL_SEND (per-recipient grain). Mutable — platforms re-state metrics. |
| email flow (`dim_email_flow`) | Type 2 dimension | Email automation flow dimension with SCD2. Tracks flow configuration changes over time. Unique to EMAIL_MARKETING domain — no equivalent in MARKETING schema. |
| email list (`dim_email_list`) | Type 1 dimension | Email list and audience dimension (SCD1 — current state only). Tracks mailing list configuration. Snapshot history is captured in FACT_LIST_SNAPSHOT_DAILY. Unique to EMAIL_MARKETING domain. |
| email send (`fact_email_send`) | Fact | Email marketing fact at message-recipient grain. Tracks email delivery, opens, clicks, conversions, and negative actions (bounces, unsubscribes, spam complaints). Integrates with FACT_ORDER for revenue attribution. Grain: one row per email sent to each recipient. |
| emission (`fact_emission`) | Fact | One row per measured or estimated emission for a site and period. (generated) |
| employee (`dim_employee`) | Type 2 dimension | Employee dimension (SCD2) capturing HR and staffing attributes for labour analytics. |
| employee change (`fact_employee_change`) | Fact | One row per joiner, leaver, promotion or transfer, with what changed. (generated) |
| employee sentiment (`fact_employee_sentiment`) | Fact | Employee sentiment fact table. Tracks survey responses and NLP sentiment analysis from 15Five Pulse surveys. |
| engineer (`dim_engineer`) | Type 2 dimension | SCD Type 2 dimension for engineering team members. Tracks TEAM_NAME, ROLE, and IS_ACTIVE changes over time. Natural key: ENGINEER_ID + SOURCE_SYSTEM. EMPLOYEE_KEY links to REFERENCE_DATA.DIM_EMPLOYEE where HR linkage exists. |
| equipment (`dim_equipment`) | Type 2 dimension | Piece of equipment dimension: one row per version of each piece of equipment, with an unknown member. (generated) |
| event registration (`fact_event_registration`) | Fact | One row per registration for an event or webinar. (generated) |
| exchange rate (`fact_exchange_rate`) | Fact | Exchange rates by day, currency pair and rate type (spot, closing, average, budget). Reports convert amounts to the reporting currency with it; works with one rate type or several. dbt composite model: Fact; key exchange_rate_key is a hash of the grain (rate_date, from_currency_code, to_currency_code, rate_type); feed INTEGRATED_DB.REFERENCE_DATA.stg_fact_exchange_rate. (generated) |
| experiment (`dim_experiment`) | Type 1 dimension | Experiments (A/B and multivariate tests): hypothesis, primary metric, dates, traffic and outcome. dbt composite model: Type 1 dimension; key experiment_key is a hash of the business key (experiment_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_experiment. (generated) |
| experiment assignment (`fact_experiment_assignment`) | Fact | Experiment assignments: which variant each user saw, when, how often, and whether and for how much they converted. Feeds experiment results. dbt composite model: Fact; key experiment_assignment_key is a hash of the grain (experiment_id, user_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_experiment_assignment. (generated) |
| experiment result (`fact_experiment_result`) | Table | Experiment results by experiment and variant: users, conversions, conversion rate, value per user, uplift against the control variant, a two-proportion z-score and significance at 95%. dbt composite model: table built by its own SQL; key experiment_result_key is a hash of the grain (experiment_key, variant_name); reads fact_experiment_assignment. (generated) |
| feature (`dim_feature`) | Type 1 dimension | SCD Type 1 dimension for product event types and feature taxonomy. Natural key: EVENT_TYPE_ID + SOURCE_SYSTEM. No history — current state only. Used by FACT_USER_EVENT for feature adoption analysis. |
| fixed asset (`dim_fixed_asset`) | Type 2 dimension | Fixed asset register: each asset's class, cost, life, depreciation method, accounts, owner, site and status. dbt composite model: Type 2 dimension; key fixed_asset_key is a hash of the business key (asset_id); feed INTEGRATED_DB.FINANCE.stg_dim_fixed_asset. (generated) |
| food safety check (`fact_food_safety_check`) | Fact | One row per temperature, cleaning or hygiene check at a site. (generated) |
| forecast submission (`fact_forecast_submission`) | Fact | One row per forecast a seller submitted for a period and category. (generated) |
| fx rate daily (`fact_fx_rate_daily`) | Table | One exchange rate per day, currency pair and rate type, carried forward over days with no rate and given both ways round. dbt composite model: Fact; key fx_rate_key is a hash of the grain (rate_date, from_currency_code, to_currency_code, rate_type). (generated) |
| general ledger (`fact_general_ledger`) | Fact | General Ledger fact table at journal entry line grain from QuickBooks, Xero, NetSuite. Captures all GL transactions with debit/credit amounts, dimensional attributes (customer, vendor, department, class), and source document references. Enables financial reporting, balance sheet/P and L analysis, and audit trail tracking. |
| gl account (`dim_gl_account`) | Type 2 dimension | General Ledger chart of accounts dimension with hierarchical structure. Defines account types, classifications, and financial statement mapping for GL transaction analysis. Integrates with QuickBooks, Xero, and NetSuite. |
| gl period balance (`fact_gl_period_balance`) | Fact | General ledger balances by entity, account, cost centre and period for actuals, budgets and forecasts (the trial balance an ERP exports). Feeds the balance sheet, budget variance and working capital reports. Debits positive, credits negative. dbt composite model: Fact; key gl_period_balance_key is a hash of the grain (legal_entity_id, gl_account_id, cost_center_id, fiscal_year, fiscal_period, scenario, scenario_version, intercompany_legal_entity_id); feed INTEGRATED_DB.FINANCE.stg_fact_gl_period_balance. (generated) |
| goal (`dim_goal`) | Type 2 dimension | Performance goal dimension from 15Five. Tracks OKRs, KPIs, and personal development goals. |
| headcount monthly (`fact_headcount_monthly`) | Table | Headcount by month and department from the first hire to the current month: opening and closing headcount, starters, leavers, transfers, the month's attrition rate (leavers over average headcount) and average tenure in months. dbt composite model: table built by its own SQL; key headcount_key is a hash of the grain (month_start_date, department); reads dim_employee, dim_date. Each month counts people in the department they were in then. (generated) |
| headcount plan (`fact_headcount_plan`) | Fact | One row per plan, month and unit: the people and cost budgeted. (generated) |
| incident (`fact_incident`) | Fact | One row per operational incident on a service. (generated) |
| intercompany (`fact_intercompany`) | Fact | One row per charge from one legal entity to another. (generated) |
| interview (`fact_interview`) | Fact | Mutable upsert fact for individual interview events. Natural key: INTERVIEW_ID + SOURCE_SYSTEM. COMPLETED_AT, OVERALL_SCORE, SCORECARD_SUBMITTED, and STATUS update as scorecards are submitted. Pre-computed flags for efficient interviewer analysis. Grain: one row per interview. |
| inventory (`fact_inventory`) | Fact | Daily snapshot fact recording stock levels movements and status per product location. |
| inventory balance monthly (`fact_inventory_balance_monthly`) | Table | Stock balance by product, site, legal entity and month from the first movement to the current month, months without movement carrying the balance: opening and closing quantity and value, movements in and out, adjustments, cost of sales, shrinkage and stock turn. dbt composite model: table built by its own SQL; key inventory_balance_key is a hash of the grain (product_key, location_key, legal_entity_key, month_start_date); reads fact_inventory_transaction, dim_date. (generated) |
| inventory transaction (`fact_inventory_transaction`) | Fact | Stock ledger: every movement of stock in or out of a site (receipts, issues, sales, returns, transfers, adjustments, write-offs, production) with quantity and value, signed in for positive and out for negative. Feeds inventory valuation, shrinkage and stock turn. dbt composite model: Fact; key inventory_transaction_key is a hash of the grain (transaction_id, line_number); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_inventory_transaction. (generated) |
| invoice (`fact_invoice`) | Fact | Invoice fact. Mutable — status updates (open → paid) are applied in place via INVOICE_ID. Drives billing health, dunning recovery, and revenue recognition reporting. |
| issue (`fact_issue`) | Fact | Accumulating snapshot fact for engineering work items. Natural key: ISSUE_ID + SOURCE_SYSTEM. Upsert on each ISSUE update — STATUS, RESOLVED_AT, UPDATED_AT, ASSIGNEE_KEY, CYCLE_TIME_DAYS all update. Boolean flags pre-computed for DORA/sprint queries. |
| job opening (`dim_job_opening`) | Type 1 dimension | SCD Type 1 dimension for job requisitions and openings. Natural key: JOB_ID + SOURCE_SYSTEM. No history — current state only. IS_OPEN pre-computed for efficient pipeline dashboards. |
| lead (`dim_lead`) | Type 2 dimension | Lead dimension: one row per version of each lead, with an unknown member. (generated) |
| lease (`dim_lease`) | Type 2 dimension | Lease dimension: one row per version of each lease, with an unknown member. (generated) |
| lease schedule (`fact_lease_schedule`) | Fact | One row per lease and period from the schedule the source supplies. (generated) |
| leave request (`fact_leave_request`) | Fact | One row per request for leave or recorded absence. (generated) |
| legal entity (`dim_legal_entity`) | Type 2 dimension | Legal entities (companies, subsidiaries, branches and elimination entities) that keep their own books, with their functional currency and place in the group for consolidation. dbt composite model: Type 2 dimension; key legal_entity_key is a hash of the business key (legal_entity_id); feed INTEGRATED_DB.FINANCE.stg_dim_legal_entity. (generated) |
| list snapshot daily (`fact_list_snapshot_daily`) | Fact | Daily list health snapshot fact. Grain: one row per list per day per source platform. Tracks list growth, churn, and hygiene over time. Unique to EMAIL_MARKETING domain — no equivalent in MARKETING schema. |
| loan (`dim_loan`) | Type 2 dimension | Loan dimension: one row per version of each loan, with an unknown member. (generated) |
| loan schedule (`fact_loan_schedule`) | Fact | One row per loan and repayment date. (generated) |
| location (`dim_location`) | Type 2 dimension | Conformed Location dimension for address, attributes, operating hours, and tier. |
| location restaurant (`dim_location_restaurant`) | Type 1 dimension | Restaurant detail of a site: service style, seats, drive-through, delivery, takeaway and opening hours. One row per site; location_restaurant_key equals dim_location.location_durable_key. Built when the sectors var is unset or lists food_service. dbt composite model: Type 1 dimension; key location_restaurant_key is a hash of the business key (location_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_location_restaurant. (generated) |
| location target (`fact_location_target`) | Fact | Targets and goals for each location and metric, enabling variance analysis against actuals. |
| maintenance job (`fact_maintenance_job`) | Fact | One row per maintenance job on a piece of equipment. (generated) |
| marketing channel (`dim_marketing_channel`) | Type 1 dimension | Dimension table for marketing channels and platforms. |
| marketing spend daily (`fact_marketing_spend_daily`) | Fact | Fact table for aggregated daily marketing spend and high-level performance metrics. |
| membership (`dim_membership`) | Type 2 dimension | Membership/loyalty dimension (SCD2) using MD5 hashdiff to reduce unnecessary versioning. |
| membership activity (`fact_membership_activity`) | Fact | Membership loyalty activity fact capturing earns, redemptions, adjustments, and tier changes. |
| metrics (`dq_metrics`) | Table | Quality measures recorded by `dbt run-operation record_dq_metrics`, one row per model and per column. (generated) |
| model (`normalization_model`) | Table | Metadata describing how to normalise raw/source objects into canonical target tables using generated views. |
| model column (`normalization_model_column`) | Table | Column-level metadata defining expressions and target types for generated normalisation views. |
| offer (`dim_offer`) | Type 2 dimension | Offer/promotion catalog dimension for analysing incentives, eligibility, and stacking rules. |
| opportunity (`dim_opportunity`) | Type 2 dimension | Salesforce/HubSpot Opportunity dimension (SCD2) tracking B2B sales deals through pipeline. Links to MARKETING.DIM_CAMPAIGN for marketing attribution and PRODUCTS.DIM_PRODUCT for product tracking. Stage changes tracked in FACT_OPPORTUNITY_STAGE_CHANGE for pipeline velocity analysis. |
| opportunity stage (`dim_opportunity_stage`) | Type 1 dimension | Opportunity stage master dimension defining the sales pipeline stages. Used by DIM_OPPORTUNITY and FACT_OPPORTUNITY_STAGE_CHANGE to track deal progression through the sales funnel. |
| opportunity stage change (`fact_opportunity_stage_change`) | Fact | Salesforce/HubSpot opportunity stage movement fact (transaction grain). Tracks deal progression through sales pipeline for velocity analysis, win/loss rates by stage, and stage conversion metrics. One row per stage change event. |
| order (`fact_order`) | Fact | Transaction fact at line-item grain for pricing, costs, loyalty, and fulfilment. |
| order promotion (`bridge_order_promotion`) | Fact | Bridge table linking fact order lines to promotions and discounts applied. |
| order return (`fact_order_return`) | Fact | Order return fact capturing reasons, refund amounts, and operational follow-up. |
| order table service (`fact_order_table_service`) | Fact | Table service detail of an order: server, table, covers, kitchen and wait times and table turnover. One row per order; join order_id to the order lines. Built when the sectors var is unset or lists food_service. dbt composite model: Fact; key table_service_order_key is a hash of the grain (order_id); feed INTEGRATED_DB.ORDERS.stg_fact_order_table_service. (generated) |
| order to cash cycle (`fact_order_to_cash_cycle`) | Table | Order-to-cash cycle by order: order, first shipment, last delivery, first invoice and receipt dates, the days between them and whether the invoiced amount is collected. Needs the finance domain. dbt composite model: table built by its own SQL; key order_to_cash_key is a hash of the grain (order_id); reads fact_order, fact_shipment, fact_ar_invoice, fact_ar_receipt. (generated) |
| org unit (`dim_org_unit`) | Type 2 dimension | Organisation unit dimension: one row per version of each organisation unit, with an unknown member. (generated) |
| organic performance (`fact_organic_performance`) | Fact | One row per day, platform and page or post of unpaid search or social results. (generated) |
| payment (`fact_payment`) | Fact | Payment fact capturing tender activity, refunds, and processor details per order. |
| payment dispute (`fact_payment_dispute`) | Fact | Payment dispute and chargeback fact table. Tracks lifecycle of disputes from Adyen and Stripe, including financial impact and resolution status. |
| payment method (`dim_payment_method`) | Type 1 dimension | CONFORMED DIMENSION: Payment method master for transaction analysis. Used by Payments (FACT_PAYMENT_TRANSACTION) and Orders (FACT_ORDER, FACT_ONLINE_ORDER) for payment method performance, fee optimisation, and fraud analysis. Enables comparison of card networks, digital wallets, and alternative payment methods. |
| payment transaction (`fact_payment_transaction`) | Fact | Payment transaction fact at transaction grain from Stripe, Square, PayPal, Shopify Payments. Tracks authorisations, captures, sales, refunds, and voids with detailed payment method, fee, fraud, and settlement information. Links to ORDERS.FACT_ONLINE_ORDER via ORDER_ID for revenue reconciliation. Enables payment analytics, fraud detection, chargeback analysis, and gateway fee optimisation. |
| payout (`fact_payout`) | Fact | One row per amount a payment gateway paid out to the bank, with the fees it kept. (generated) |
| payroll summary (`fact_payroll_summary`) | Fact | Payroll summary fact table. Tracks gross-to-net pay, taxes, and deductions per employee per pay period. |
| performance review (`fact_performance_review`) | Fact | Performance review fact table. Tracks ratings, goal completion, and review status from 15Five. |
| pipeline run (`fact_pipeline_run`) | Table | Operational fact logging ETL pipeline executions, row counts, and statuses. |
| pipeline snapshot daily (`fact_pipeline_snapshot_daily`) | Fact | Daily snapshot of sales pipeline for trend analysis and forecasting. Tracks opportunity state (amount, stage, owner, dates) on each calendar day. Enables pipeline coverage analysis, win rate trending, and forecast accuracy metrics. Grain: one row per opportunity per day. |
| price (`fact_price`) | Fact | One row per price of a product on a price list, with the dates it applies. (generated) |
| procure to pay cycle (`fact_procure_to_pay_cycle`) | Table | Procure-to-pay cycle by purchase order: order, first receipt, first bill and first payment dates and the days between them. Needs the finance domain. dbt composite model: table built by its own SQL; key procure_to_pay_key is a hash of the grain (purchase_order_id); reads fact_purchase_order, fact_receiving, fact_ap_bill, fact_ap_payment. (generated) |
| product (`dim_product`) | Type 2 dimension | Product/menu item dimension (SCD2) including hierarchy, pricing, nutrition, and availability. ENHANCED: Unified product catalog with e-commerce attributes (Shopify, WooCommerce, Square) for omnichannel management. Supports product variants, SEO, shipping, online/in-store availability, and cross-channel inventory. SCD2 tracks price changes, availability status, and attribute updates. |
| product food (`dim_product_food`) | Type 1 dimension | Food service detail of a product: menu, nutrition, allergens, dietary labels and seasonality. One row per product; product_food_key equals dim_product.product_durable_key. Built when the sectors var is unset or lists food_service. dbt composite model: Type 1 dimension; key product_food_key is a hash of the business key (product_id); feed INTEGRATED_DB.PRODUCTS.stg_dim_product_food. (generated) |
| product user (`dim_product_user`) | Type 2 dimension | SCD Type 2 dimension for product analytics users. Tracks changes to COUNTRY, PLAN_TIER, and IS_PAYING over time. Natural key: USER_ID + SOURCE_SYSTEM. CUSTOMER_KEY links to REFERENCE_DATA.DIM_CUSTOMER where CRM linkage exists. |
| project (`dim_project`) | Type 1 dimension | Project, engagement, matter or board: client, manager, billing type, status, dates and budget in hours, fees and cost. One row per project, shared by work items, timesheets and milestones. dbt composite model: Type 1 dimension; key project_key is a hash of the business key (project_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_project. (generated) |
| project milestone (`fact_project_milestone`) | Fact | Project milestone fact at milestone grain: due and completed dates, days late, progress and the amount billed on completion. Built when the sectors var is unset or lists professional_services. dbt composite model: Fact; key milestone_key is a hash of the grain (milestone_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_project_milestone. (generated) |
| project risk (`dim_project_risk`) | Type 2 dimension | Project risk or issue dimension: one row per version of each project risk or issue, with an unknown member. (generated) |
| promotion (`dim_promotion`) | Type 2 dimension | Promotion dimension with SCD2 tracking for campaigns, coupons, bundles, and sales incentives. |
| pull request (`fact_pull_request`) | Fact | Mutable fact for pull requests. Natural key: PR_ID + SOURCE_SYSTEM. Upsert pattern — lifecycle timestamps and review counts update as PR progresses. CYCLE_TIME_HOURS and TIME_TO_FIRST_REVIEW_HOURS computed at load time. |
| purchase order (`fact_purchase_order`) | Fact | Purchase order fact table tracking procurement orders and quantities across vendors and locations. |
| purchase order match (`fact_purchase_order_match`) | Table | Three-way match by purchase order line: ordered, received (net of rejections) and billed quantities and costs, the quantity and price variances, and a match status (Open, Received not billed, Billed not received, Quantity variance, Price variance, Partly billed, Matched). Needs the finance domain. dbt composite model: table built by its own SQL; key purchase_order_match_key is a hash of the grain (purchase_order_id, purchase_order_line_number); reads fact_purchase_order, fact_receiving, fact_ap_bill. (generated) |
| quality inspection (`fact_quality_inspection`) | Fact | Quality inspection fact at inspection grain: lot and sample sizes, defects found, severity, result and what was done with the lot. Covers incoming goods, in-process and final checks. Built when the sectors var is unset or lists manufacturing. dbt composite model: Fact; key inspection_key is a hash of the grain (inspection_id); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_quality_inspection. (generated) |
| quota attainment (`fact_quota_attainment`) | Table | Quota attainment by quota: won opportunities the owner closed in the quota period, counted for count quotas (a quota type naming logos or deals) and summed otherwise in the quota currency, against the target. dbt composite model: table built by its own SQL; key quota_attainment_key is a hash of the grain (owner_id, quota_period_start_date, quota_type); reads fact_sales_quota, dim_opportunity. (generated) |
| quote (`fact_quote`) | Fact | One row per line of a sales quote, with its status and the order it became. (generated) |
| receiving (`fact_receiving`) | Fact | Receiving fact capturing inbound inventory, rejected quantities, and inspection data. |
| report usage (`fact_report_usage`) | Table | Fact table capturing business report usage patterns for governance and SLA reporting. |
| repository (`dim_repository`) | Type 1 dimension | SCD Type 1 dimension for engineering repositories. Natural key: REPO_ID + SOURCE_SYSTEM. Current state only — history not required for repository metadata. |
| resource booking (`fact_resource_booking`) | Fact | One row per person booked to a project for a period. (generated) |
| revenue retention monthly (`fact_revenue_retention_monthly`) | Table | Recurring revenue retention by currency and month from the first movement to the current month: opening MRR, new, expansion, contraction, churn, reactivation, closing MRR, gross and net revenue retention. Contraction and churn are negative. dbt composite model: table built by its own SQL; key revenue_retention_key is a hash of the grain (currency, month_start_date); reads fact_subscription_mrr_movement, dim_date. (generated) |
| revenue schedule (`fact_revenue_schedule`) | Fact | One row per line of the revenue schedule the source system supplies: what is earned, and when. (generated) |
| risk (`dim_risk`) | Type 2 dimension | Risk dimension: one row per version of each risk, with an unknown member. (generated) |
| run log (`dbt_run_log`) | Table | Every model, seed, snapshot and test result of every dbt invocation, appended by the on-run-end hook log_run_results. This select only gives the table its shape; a full refresh never empties it. Set --vars 'trigger_type: scheduled' to label how a run started. dbt composite model: table built by its own SQL. (generated) |
| safety incident (`fact_safety_incident`) | Fact | One row per health and safety incident or near miss. (generated) |
| sales activity (`fact_sales_activity`) | Fact | Salesforce/HubSpot sales activity fact at transaction grain (one row per activity). Tracks calls, emails, meetings, and tasks for sales productivity analysis, engagement tracking, and activity-based pipeline metrics. Links to opportunities, accounts, contacts, and campaigns for attribution. |
| sales quota (`fact_sales_quota`) | Fact | Sales quotas: the target each seller carries for a period and measure (bookings, revenue, new logos). Feeds quota attainment. dbt composite model: Fact; key sales_quota_key is a hash of the grain (owner_id, quota_period_start_date, quota_type); feed INTEGRATED_DB.SALES_CRM.stg_fact_sales_quota. (generated) |
| scores (`dq_scores`) | Table | The latest score and status for each table, with its freshness and the change in rows since the run before. (generated) |
| service (`dim_service`) | Type 2 dimension | Service dimension: one row per version of each service, with an unknown member. (generated) |
| shift (`dim_shift`) | Type 2 dimension | Workforce shift dimension from 7Shifts. Defines shift characteristics, roles, and stations for scheduling analysis. |
| shift labour (`fact_shift_labor`) | Fact | Labour fact capturing scheduled vs worked hours, overtime, and wage costs per shift. |
| shipment (`fact_shipment`) | Fact | Shipment lines: what left for each order line, when, with which carrier, when it arrived against the promised date, in what quantity and condition, and what the carriage cost. Feeds on-time-in-full and order-to-cash cycle reports. dbt composite model: Fact; key shipment_key is a hash of the grain (shipment_id, shipment_line_number); feed INTEGRATED_DB.ORDERS.stg_fact_shipment. (generated) |
| source id (`dim_source_id`) | Type 1 dimension | Every ID another system uses for a standard record (a web shop customer, a payment customer, a help desk user). Join entity_durable_key to the durable key of the dimension the entity names, in place of a column per vendor. dbt composite model: Type 1 dimension; key source_id_key is a hash of the business key (entity, source_system, source_id_type, source_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_source_id. (generated) |
| sprint (`dim_sprint`) | Type 1 dimension | Sprint, iteration or cycle: project, team, status, dates, points and items committed and completed, and the share of committed points finished. One row per sprint. dbt composite model: Type 1 dimension; key sprint_key is a hash of the business key (sprint_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_sprint. (generated) |
| subscription (`dim_subscription`) | Type 2 dimension | Subscription dimension (SCD2). Each version captures a change in status, plan, or MRR. IS_CURRENT = TRUE gives the current subscription state. |
| subscription mrr movement (`fact_subscription_mrr_movement`) | Fact | MRR movement fact. One row per subscription lifecycle event (create, upgrade, downgrade, cancel, reactivate). Drives MRR waterfall, churn, and net revenue retention reporting. |
| subscription plan (`dim_subscription_plan`) | Type 2 dimension | Subscription plan dimension (SCD2). Tracks changes to pricing and billing interval over time. |
| support ticket (`fact_support_ticket`) | Fact | Support ticket fact (accumulating snapshot) from Zendesk/Intercom/Freshdesk. Tracks customer service requests with milestone timestamps (created, first response, solved, closed), SLA metrics, satisfaction scores, and resolution details. Links to REFERENCE_DATA.DIM_CUSTOMER (via ZENDESK_USER_ID) for customer 360. Supports agent productivity, SLA compliance, and customer satisfaction analytics. |
| survey (`dim_survey`) | Type 1 dimension | Survey dimension for employee sentiment analysis. Tracks pulse surveys, engagement questions, and eNPS configurations. |
| table reservation (`fact_table_reservation`) | Fact | One row per booking of a table. (generated) |
| target (`fact_target`) | Fact | One row per target: a measure, a unit of the organisation and a period. (generated) |
| tax code (`dim_tax_code`) | Type 2 dimension | Tax code dimension: one row per version of each tax code, with an unknown member. (generated) |
| tax transaction (`fact_tax_transaction`) | Fact | One row per tax amount on a sale or purchase, with the return period it belongs to. (generated) |
| territory (`dim_territory`) | Type 2 dimension | Sales territory dimension: one row per version of each sales territory, with an unknown member. (generated) |
| ticket category (`dim_ticket_category`) | Type 1 dimension | Ticket category/classification dimension with hierarchical support. Defines ticket types, priorities, and SLA targets for customer service analytics. Used for ticket routing and performance tracking. |
| ticket message (`fact_ticket_message`) | Fact | Ticket message/comment fact at message grain from Zendesk/Intercom/Freshdesk. Captures all messages, notes, and interactions within support tickets. Includes sentiment analysis, response time tracking, and content analytics. Enables conversation analysis, agent communication patterns, and customer sentiment trending. |
| time (`dim_time`) | Table | Conformed Time-of-day dimension for intraday analysis at minute/second granularity. |
| time punch (`fact_time_punch`) | Fact | Time and attendance fact table. Tracks clock-in/out events, hours worked, overtime, and schedule adherence. |
| timesheet entry (`fact_timesheet_entry`) | Fact | Timesheet fact at entry grain (one person, one project, one day): hours, billable hours, rates, bill and cost amounts, approval and the invoice the time was billed on. Built when the sectors var is unset or lists professional_services. dbt composite model: Fact; key timesheet_entry_key is a hash of the grain (timesheet_entry_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_timesheet_entry. (generated) |
| training progress (`fact_training_progress`) | Fact | Training progress fact table. Tracks course enrolments, progress, completion, and scores. |
| unified customer (`dim_unified_customer`) | Table | One row per person or business: the best value of each field from its source records. Marketing consent takes the most restrictive answer. dbt composite model: table; reads bridge_customer_identity and stg_identity_customer. (generated) |
| usage record (`fact_usage_record`) | Fact | One row per amount of metered usage on a subscription. (generated) |
| user event (`fact_user_event`) | Fact | Immutable append-only fact for individual product events. Natural key: EVENT_ID + SOURCE_SYSTEM. Grain: one row per product event. High-volume table — cluster on event date and user for efficient time-series and per-user queries. |
| user session (`fact_user_session`) | Fact | Mutable upsert fact for product user sessions. Natural key: SESSION_ID + SOURCE_SYSTEM. SESSION_END, DURATION_SECONDS, and EVENT_COUNT may update as late events arrive. Grain: one row per session. |
| utilisation monthly (`fact_utilization_monthly`) | Table | Utilisation by month and employee: hours, billable hours, non-billable hours, the share of logged hours that were billable, and bill and cost amounts, from approved and invoiced time. Utilisation here is billable over logged hours; divide by contracted hours in your own report if you need capacity-based utilisation. Built when the sectors var is unset or lists professional_services. dbt composite model: table built by its own SQL; key utilization_key is a hash of the grain (month_start_date, employee_key); reads fact_timesheet_entry. (generated) |
| vendor (`dim_vendor`) | Type 2 dimension | Vendor/Supplier dimension with SCD2 tracking for procurement analytics. |
| vendor performance monthly (`fact_vendor_performance_monthly`) | Fact | Monthly aggregated vendor performance metrics. |
| weather (`fact_weather`) | Fact | Fine-grained weather fact table for correlating demand and staffing decisions to weather conditions. |
| weather (`dim_weather`) | Type 1 dimension | Weather dimension keyed to location/date for demand forecasting and staffing analytics. |
| web event (`dim_web_event`) | Type 1 dimension | Web analytics event definition dimension. Links to FACT_WEB_EVENT for event-level analytics and conversion tracking. Supports both standard and custom events. dbt composite model: Type 1 dimension; key web_event_key is a hash of the business key (event_name, web_property_id); feed INTEGRATED_DB.MARKETING.stg_dim_web_event. (generated) |
| web event (`fact_web_event`) | Fact | Raw event-level fact from a web analytics export. Highest granularity for web/app analytics with flexible event parameters. WARNING: Very high cardinality - billions of rows. Use FACT_WEB_SESSION for most analytics. Grain: one row per event occurrence. dbt composite model: Fact; key event_key is a hash of the grain (session_id, event_name, event_timestamp); feed INTEGRATED_DB.MARKETING.stg_fact_web_event. (generated) |
| web page (`dim_web_page`) | Type 1 dimension | Website page dimension for web analytics. Provides page hierarchy, categorisation, and historical performance metrics. Links to FACT_WEB_SESSION and FACT_WEB_EVENT for page-level analytics. dbt composite model: Type 1 dimension; key web_page_key is a hash of the business key (page_path, web_property_id); feed INTEGRATED_DB.MARKETING.stg_dim_web_page. (generated) |
| web session (`fact_web_session`) | Fact | Web analytics session-level fact derived from the event export. Sessionizes raw events and provides session-level engagement, conversion, and attribution metrics. Grain: one row per session. dbt composite model: Fact; key session_key is a hash of the grain (session_id, web_property_id); feed INTEGRATED_DB.MARKETING.stg_fact_web_session. (generated) |
| work item (`dim_work_item`) | Type 1 dimension | Work item: a task, subtask, epic, story or bug from a work management tool, with status, priority, project, sprint, assignee, dates, estimate against hours logged, and flags for open, complete and late. One row per item, latest values; status moves are in fact_work_item_status_change. dbt composite model: Type 1 dimension; key work_item_key is a hash of the business key (work_item_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_work_item. (generated) |
| work item monthly (`fact_work_item_monthly`) | Table | Work items by month and project: opened, completed, the open backlog at month end, items completed late, story points completed and average days from creation to completion. Backlog counts items created less items completed, so cancelled items stay in it until they are completed or archived. dbt composite model: table built by its own SQL; key work_item_monthly_key is a hash of the grain (month_start_date, project_key); reads dim_work_item. (generated) |
| work item status change (`fact_work_item_status_change`) | Fact | Work item status change fact at move grain: when an item went from one status to another and who moved it. Use it for time in status, cycle time and where work gets stuck. dbt composite model: Fact; key status_change_key is a hash of the grain (status_change_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_fact_work_item_status_change. (generated) |
| work order (`fact_work_order`) | Fact | Work order fact at order grain: what was planned and made, scrap, hours, downtime, cost against standard, and schedule variance. Yield is good quantity over good plus scrapped. Built when the sectors var is unset or lists manufacturing. dbt composite model: Fact; key work_order_key is a hash of the grain (work_order_id); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_work_order. (generated) |

## Common attributes

Columns used by at least 3 models.

| Column | Meaning | Models |
| --- | --- | --- |
| `batch_id` | ETL batch identifier | 175 |
| `load_timestamp` | Source load timestamp of this version (set by dbt) | 171 |
| `source_system` | Origin platform identifier | 170 |
| `record_updated_timestamp` | Last update timestamp | 150 |
| `record_created_timestamp` | Record creation timestamp | 131 |
| `effective_from_date` | SCD2 start date | 47 |
| `effective_to_date` | SCD2 end date (NULL = current) | 47 |
| `is_current` | True when current row | 46 |
| `md5_hash` | Hashdiff for SCD2 tracked attributes | 46 |
| `customer_id` | Customer business ID (denormalised) | 39 |
| `customer_key` | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. | 38 |
| `currency_key` | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. | 33 |
| `status` | Current status (Available, Busy, Away, Offline) | 33 |
| `currency_code` | ISO 4217 currency code | 32 |
| `is_active` | True if agent is currently active | 32 |
| `location_id` | Location business identifier | 30 |
| `location_key` | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. | 29 |
| `campaign_key` | FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. | 27 |
| `campaign_id` | Natural key from source platform | 26 |
| `date_key` | FK to REFERENCE_DATA.DIM_DATE | 25 |
| `employee_id` | HR system employee ID where linkage exists | 21 |
| `employee_key` | FK to REFERENCE_DATA.DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. | 21 |
| `platform` | Advertising platform (Facebook, Google, LinkedIn) | 18 |
| `product_id` | SKU/Product business identifier | 18 |
| `start_date` | Campaign start date | 18 |
| `product_key` | FK to PRODUCTS.DIM_PRODUCT Text hash in the composite models; -1 when unknown. | 17 |
| `loaded_timestamp` | ETL load timestamp | 16 |
| `end_date` | Campaign end date | 15 |
| `order_id` | Related order identifier when present | 13 |
| `channel_key` | FK to MARKETING.DIM_MARKETING_CHANNEL Text hash in the composite models; -1 when unknown. | 12 |
| `created_by` | Creating user/process | 12 |
| `owner_key` | FK to REFERENCE_DATA.DIM_EMPLOYEE (opportunity owner) Text hash in the composite models; -1 when unknown. | 12 |
| `time_key` | FK to REFERENCE_DATA.DIM_TIME | 12 |
| `vendor_id` | Business vendor identifier | 12 |
| `vendor_key` | FK to REFERENCE_DATA.DIM_VENDOR Text hash in the composite models; -1 when unknown. | 12 |
| `account_id` | Natural key from source platform | 11 |
| `description` | Category description and usage guidelines | 11 |
| `updated_by` | Updating user/process | 11 |
| `account_key` | FK to SALES_CRM.DIM_ACCOUNT Text hash in the composite models; -1 when unknown. | 10 |
| `project_id` | Project/job ID for cost allocation | 10 |
| `created_date` | Opportunity creation date | 9 |
| `due_date` | Payment due date | 9 |
| `gl_account_key` | FK to FINANCE.DIM_GL_ACCOUNT Text hash in the composite models; -1 when unknown. | 9 |
| `session_id` | Session identifier for digital events | 8 |
| `team_name` | Support team name | 8 |
| `device_id` | Device identifier or fingerprint | 7 |
| `device_key` | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. | 7 |
| `quantity` | Quantity | 7 |
| `country_code` | ISO 3166-1 alpha-3 country code | 6 |
| `currency` | ISO 4217 currency code | 6 |
| `exchange_rate` | Exchange rate applied | 6 |
| `first_name` | First name | 6 |
| `invoice_id` | Invoice ID from accounting system | 6 |
| `last_name` | Last name | 6 |
| `line_number` | Line number within bill | 6 |
| `opportunity_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 6 |
| `priority` | Priority (Low, Medium, High, Urgent) | 6 |
| `promotion_id` | Promotion business identifier at time of load | 6 |
| `promotion_key` | Optional FK to MARKETING.DIM_PROMOTION Text hash in the composite models; -1 when unknown. | 6 |
| `repo_id` | Natural key from source platform | 6 |
| `repo_key` | FK → ENGINEERING.DIM_REPOSITORY (-1 = unresolved) Text hash in the composite models; -1 when unknown. | 6 |
| `transaction_date_key` | FK to REFERENCE_DATA.DIM_DATE | 6 |
| `unit_of_measure` | Unit of measure | 6 |
| `unit_price` | Unit price | 6 |
| `ad_account_id` | Business identifier for ad account | 5 |
| `ad_account_key` | FK to MARKETING.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. | 5 |
| `ad_id` | Business identifier for ad | 5 |
| `ad_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 5 |
| `campaign_name` | Campaign display name | 5 |
| `city` | City | 5 |
| `conversion_value` | Value of conversion | 5 |
| `created_timestamp` | Creation timestamp | 5 |
| `creative_id` | Business identifier from ad platform or DAM | 5 |
| `department` | Responsible department | 5 |
| `device_type` | Device type | 5 |
| `discount_amount` | Discount amount | 5 |
| `due_date_key` | FK to REFERENCE_DATA.DIM_DATE | 5 |
| `event_name` | Raw event name (e.g. page_viewed, feature_used) | 5 |
| `event_timestamp` | Event timestamp | 5 |
| `event_type` | Event type (Sent, Delivered, Opened, Clicked, Converted, Bounced, Unsubscribed) | 5 |
| `geo_city` | City | 5 |
| `geo_region` | Region | 5 |
| `is_open` | True if ticket is currently open | 5 |
| `is_paid` | True if fully paid | 5 |
| `order_line_key` | FK to ORDERS.FACT_ORDER.ORDER_LINE_KEY Text hash in the composite models; -1 when unknown. | 5 |
| `order_line_number` | Line number within the order | 5 |
| `payment_method` | Payment method | 5 |
| `payment_status` | Status (Unpaid, Partially Paid, Paid, Overdue, Voided) | 5 |
| `session_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 5 |
| `severity` | Severity (Minor, Major, Critical) | 5 |
| `subscription_id` | Subscription natural key (denormalised) | 5 |
| `tax_amount` | Tax amount for this line | 5 |
| `transaction_type` | Type (Journal Entry, Invoice, Bill, Payment, Adjustment) | 5 |
| `unit_cost` | Unit cost | 5 |
| `user_id` | Source user ID for deduplication and debugging | 5 |
| `utm_campaign` | Parsed UTM campaign parameter | 5 |
| `utm_medium` | Parsed UTM medium parameter | 5 |
| `utm_source` | Parsed UTM source parameter | 5 |
| `account_name` | Account display name | 4 |
| `account_type` | Account type (Asset, Liability, Equity, Revenue, Expense) | 4 |
| `address_line_1` | Street address line 1 | 4 |
| `amount` | Opportunity amount | 4 |
| `approved_by_key` | FK to REFERENCE_DATA.DIM_EMPLOYEE (approver) Text hash in the composite models; -1 when unknown. | 4 |
| `approved_date` | Approval date | 4 |
| `browser` | Browser | 4 |
| `business_unit_id` | Natural identifier (e.g., BU001) | 4 |
| `clicks` | Number of clicks on ad | 4 |
| `creative_key` | FK to MARKETING.DIM_CREATIVE Text hash in the composite models; -1 when unknown. | 4 |
| `days_late` | Actual delivery date minus expected delivery date | 4 |
| `department_name` | Department | 4 |
| `email` | Primary email address | 4 |
| `fiscal_year` | Fiscal year | 4 |
| `forecast_category` | Forecast category (Pipeline, Best Case, Commit, Closed, Omitted) | 4 |
| `full_name` | Full display name | 4 |
| `geo_country` | Country | 4 |
| `impressions` | Number of times ad was displayed | 4 |
| `is_closed` | True if ticket is closed | 4 |
| `is_overdue` | True if past due date and unpaid | 4 |
| `last_activity_date` | Last activity date | 4 |
| `net_amount` | Net amount (debit - credit, can be negative) | 4 |
| `offer_id` | Business identifier from offer management platform | 4 |
| `offer_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 4 |
| `payment_terms` | Payment terms (Net 30, Net 60, 2/10 Net 30) | 4 |
| `platform_key` | FK to PAID_MEDIA.DIM_AD_PLATFORM Text hash in the composite models; -1 when unknown. | 4 |
| `postal_code` | Postal/ZIP code | 4 |
| `purchase_order_id` | Business purchase order identifier | 4 |
| `region` | Optional geographic responsibility | 4 |
| `sentiment_score` | Sentiment score (-1 to 1, negative to positive) | 4 |
| `source_system_id` | Original ad ID from source system | 4 |
| `subscription_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 4 |
| `user_key` | FK → PRODUCT_ANALYTICS.DIM_PRODUCT_USER (-1 = anonymous or unresolved) Text hash in the composite models; -1 when unknown. | 4 |
| `activity_type` | Type (Earn, Redeem, Adjustment, Bonus, Tier Evaluation) | 3 |
| `ad_set_id` | Business identifier for ad set/ad group | 3 |
| `ad_set_key` | FK to MARKETING.DIM_AD_SET Text hash in the composite models; -1 when unknown. | 3 |
| `amount_due` | Amount still outstanding | 3 |
| `amount_paid` | Amount paid to date | 3 |
| `attribution_model` | Attribution model used (First Touch, Last Touch, Linear, Time Decay, Position Based, Data Driven) | 3 |
| `business_unit_key` | Surrogate key for business unit Text hash in the composite models; -1 when unknown. | 3 |
| `campaign_type` | regular \| automated \| ab_test \| rss \| plaintext | 3 |
| `candidate_id` | Natural key from ATS platform | 3 |
| `candidate_key` | FK → RECRUITING.DIM_CANDIDATE (-1 = unresolved) Text hash in the composite models; -1 when unknown. | 3 |
| `certifications` | JSON array of certifications | 3 |
| `closed_date` | Date requisition was closed or cancelled | 3 |
| `completed_at` | UTC timestamp of deployment completion | 3 |
| `completed_date_key` | FK to REFERENCE_DATA.DIM_DATE (Completion) | 3 |
| `contact_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 3 |
| `conversion_timestamp` | Timestamp of conversion | 3 |
| `conversions` | Total conversions (all types) | 3 |
| `created_by_key` | FK to DIM_EMPLOYEE (creator) Text hash in the composite models; -1 when unknown. | 3 |
| `created_date_key` | FK to REFERENCE_DATA.DIM_DATE | 3 |
| `error_message` | Error message if failed | 3 |
| `event_count` | Count of events aggregated in this record | 3 |
| `event_date` | Event date | 3 |
| `event_date_key` | FK to REFERENCE_DATA.DIM_DATE | 3 |
| `event_id` | Event identifier from analytics platform | 3 |
| `experiment_id` | Experiment or feature flag identifier | 3 |
| `fee_amount` | Processing fees charged | 3 |
| `first_seen_timestamp` | First time device was observed | 3 |
| `fiscal_quarter` | Fiscal quarter (1-4) | 3 |
| `frequency` | Average times each person saw ad (impressions/reach) | 3 |
| `gclid` | Google Click ID | 3 |
| `gender` | Gender targeting (All, Male, Female) | 3 |
| `is_approved` | True if bill approved | 3 |
| `is_archived` | TRUE if repository is archived | 3 |
| `is_reconciled` | True if reconciled | 3 |
| `is_recurring` | True if recurring bill | 3 |
| `is_won` | True if opportunity was won | 3 |
| `job_id` | Natural key from ATS platform | 3 |
| `job_key` | FK → RECRUITING.DIM_JOB_OPENING (-1 = unresolved) Text hash in the composite models; -1 when unknown. | 3 |
| `job_title` | Job title as posted | 3 |
| `language` | Language/locale (ISO 639-1/BCP47) | 3 |
| `lead_source` | Original lead source | 3 |
| `lead_time_days` | Standard lead time in days | 3 |
| `line_total` | Line total including tax | 3 |
| `list_id` | Primary list or audience ID | 3 |
| `manager_employee_id` | Manager business identifier | 3 |
| `medium` | Medium (e.g., cpc, cpm, email) | 3 |
| `membership_id` | Unique membership ID | 3 |
| `membership_key` | Surrogate primary key Text hash in the composite models; -1 when unknown. | 3 |
| `notes` | Free-form notes or transcript reference | 3 |
| `opened_date` | Date requisition was approved and opened | 3 |
| `operating_system` | Operating system | 3 |
| `owner_employee_key` | FK to REFERENCE_DATA.DIM_EMPLOYEE (campaign manager) Text hash in the composite models; -1 when unknown. | 3 |
| `owner_name` | Business owner | 3 |
| `paid_date` | Date fully paid | 3 |
| `payment_amount` | Amount paid | 3 |
| `period_name` | Accounting period (e.g., "2025-11", "Q4 2025") | 3 |
| `phone` | Main phone number | 3 |
| `plan_key` | FK to SUBSCRIPTIONS.DIM_SUBSCRIPTION_PLAN (current plan at time of SCD2 version) Text hash in the composite models; -1 when unknown. | 3 |
| `probability_pct` | Win probability percentage (0-100) | 3 |
| `purchase_order_line_number` | Line number within purchase order | 3 |
| `record_created_at` | Record creation timestamp in source platform | 3 |
| `rejection_reason` | Reason for rejection | 3 |
| `risk_level` | Risk level (Low, Medium, High) | 3 |
| `roas` | Return on ad spend (revenue/spend) | 3 |
| `shift_id` | 7Shifts Shift ID | 3 |
| `snapshot_date` | Snapshot date (natural key component) | 3 |
| `sprint_id` | Sprint or iteration identifier | 3 |
| `state_province` | State or province | 3 |
| `title` | Job title | 3 |
| `total_orders` | Orders placed (links to FACT_ORDER) | 3 |
| `transaction_amount` | Amount in original currency | 3 |
| `transaction_date` | Date of transaction | 3 |
| `transaction_id` | Source transaction ID | 3 |
| `transaction_timestamp` | Transaction timestamp | 3 |
| `trigger_type` | Trigger: signup \| purchase \| abandoned_cart \| date \| segment \| custom | 3 |

## Acronyms and measures

Standard industry meanings, listed only where the term appears in a model or column name. TODO: verify each matches your business definition.

| Term | Meaning |
| --- | --- |
| AP | Accounts payable: money the business owes suppliers. |
| AR | Accounts receivable: money customers owe the business. |
| CAC | Customer acquisition cost: spend to win one customer. |
| CPC | Cost per click. |
| CPM | Cost per thousand impressions. |
| CSAT | Customer satisfaction score from a survey. |
| CTR | Click-through rate: clicks divided by impressions. |
| GL | General ledger: the book of accounts. |
| MRR | Monthly recurring revenue. |
| NPS | Net promoter score from a survey. |
| PO | Purchase order. |
| ROAS | Return on ad spend: revenue divided by advertising cost. |
| SKU | Stock-keeping unit: one sellable product variant. |
| SLA | Service level agreement: a promised response or resolution time. |
| UTM | Urchin tracking module: campaign tags on a link (source, medium, campaign). |
