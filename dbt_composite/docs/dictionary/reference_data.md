# Reference data data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_business_unit

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `business_unit_key` | varchar | key | Surrogate key for business unit Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `business_unit_id` | varchar | business key | Natural identifier (e.g., BU001) | must be filled |
| `business_unit_name` | varchar(255) | attribute | Business unit name |  |
| `business_segment` | varchar(100) | attribute | Segment (Corporate, Franchise, Digital, Supply Chain) |  |
| `parent_business_unit_id` | varchar | attribute | Parent business unit identifier |  |
| `domain` | varchar(50) | attribute | Owning domain (F_AND_B, MARKETING, etc.) |  |
| `region` | varchar(100) | attribute | Optional geographic responsibility |  |
| `owner_name` | varchar(100) | attribute | Business owner |  |
| `owner_email` | varchar(255) | attribute | Business owner email |  |
| `start_date` | date | attribute | Effective start date | not after end_date |
| `end_date` | date | attribute | Effective end date | not before start_date |
| `is_active` | boolean | attribute | Active flag |  |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_campaign

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `campaign_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `campaign_durable_key` | varchar | durable key | The same for every version of one campaign. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `owner_employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (campaign manager) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `campaign_id` | varchar | business key | Unique business identifier for campaign | must be filled |
| `campaign_name` | varchar(255) | attribute | Campaign display name |  |
| `campaign_description` | string | attribute | Detailed campaign description |  |
| `campaign_type` | varchar(50) | attribute | Type (Brand Awareness, Lead Generation, Conversion, Retention, Engagement) |  |
| `campaign_category` | varchar(50) | attribute | Category (Social Media, Search, Display, Email, Content, Events) |  |
| `campaign_objective` | varchar(255) | attribute | Primary objective (Traffic, Leads, Sales, App Installs, Video Views) |  |
| `start_date` | date | attribute | Campaign start date | not after end_date |
| `end_date` | date | attribute | Campaign end date | not before start_date |
| `is_active` | boolean | attribute | True if campaign is currently active |  |
| `is_evergreen` | boolean | attribute | True if ongoing/evergreen campaign |  |
| `total_budget` | number(18,2) | attribute | Total campaign budget |  |
| `budget_currency` | varchar(3) | attribute | Budget currency code |  |
| `target_impressions` | number(18,0) | attribute | Target impression goal |  |
| `target_clicks` | number(18,0) | attribute | Target click goal |  |
| `target_conversions` | number(18,0) | attribute | Target conversion goal |  |
| `target_revenue` | number(18,2) | attribute | Target revenue goal |  |
| `utm_campaign` | varchar(255) | attribute | UTM campaign parameter value |  |
| `utm_source` | varchar(255) | attribute | UTM source parameter |  |
| `utm_medium` | varchar(255) | attribute | UTM medium parameter |  |
| `tracking_code` | varchar(255) | attribute | Campaign tracking code |  |
| `target_audience` | varchar(255) | attribute | Target audience description |  |
| `target_geography` | varchar(255) | attribute | JSON array of target countries/regions |  |
| `target_age_range` | varchar(50) | attribute | Target age range |  |
| `owner_employee_id` | varchar | link source | Business identifier of the employee; used to find `owner_employee_key`. |  |
| `department` | varchar(100) | attribute | Responsible department |  |
| `business_unit` | varchar(100) | attribute | Business unit |  |
| `primary_platform` | varchar(100) | attribute | Primary platform (Facebook, Google, LinkedIn, Email, Multi-Channel) |  |
| `platforms` | variant | attribute | JSON array of all platforms used |  |
| `is_high_priority` | boolean | attribute | High priority campaign flag |  |
| `campaign_tags` | variant | attribute | JSON array of campaign tags |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Primary source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_channel

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `channel_key` | varchar | key | Surrogate key for channel Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `channel_code` | varchar(30) | business key | Channel code (IN_STORE, WEB, APP, PHONE, THIRD_PARTY) | must be filled |
| `channel_name` | varchar(100) | attribute | Channel display name |  |
| `channel_group` | varchar(100) | attribute | Grouping (On-Premise, Off-Premise, Digital) |  |
| `description` | string | attribute | Extended description |  |
| `is_active` | boolean | attribute | Flag indicating active channel |  |
| `created_source_system` | varchar(50) | attribute | Source that created the record |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `source_system` | varchar(50) | load metadata | Source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_currency

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `currency_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `currency_durable_key` | varchar | durable key | The same for every version of one currency. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes (exchange rates) |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `currency_code` | varchar(3) | business key | ISO 4217 currency code (USD, EUR, GBP, JPY, etc.) | must be filled |
| `currency_name` | varchar(100) | attribute | Full currency name (US Dollar, Euro, British Pound) |  |
| `currency_symbol` | varchar(10) | attribute | Currency symbol ($, €, £, ¥) |  |
| `decimal_places` | number(1,0) | attribute | Decimal places for amounts (2 for most, 0 for JPY, 3 for KWD) |  |
| `minor_unit_name` | varchar(50) | attribute | Minor unit name (cent, pence, sen) |  |
| `exchange_rate_to_usd` | number(18,10) | attribute | Exchange rate to USD (1 USD = X local currency) |  |
| `exchange_rate_from_usd` | number(18,10) | attribute | Exchange rate from USD (1 local currency = X USD) |  |
| `exchange_rate_source` | varchar(100) | attribute | Exchange rate source (ECB, Federal Reserve, Oanda) |  |
| `exchange_rate_date` | date | attribute | Date of exchange rate |  |
| `primary_country_code` | varchar(3) | attribute | ISO 3166-1 alpha-3 country code |  |
| `primary_country_name` | varchar(100) | attribute | Primary country name |  |
| `region` | varchar(100) | attribute | Geographic region (North America, Europe, Asia Pacific, etc.) |  |
| `countries_used` | variant | attribute | JSON array of all countries using this currency |  |
| `is_active` | boolean | attribute | True if currency is currently in active circulation |  |
| `is_base_currency` | boolean | attribute | True if this is the organisation base currency (typically USD) |  |
| `is_cryptocurrency` | boolean | attribute | True if cryptocurrency (BTC, ETH, etc.) |  |
| `is_freely_convertible` | boolean | attribute | True if freely convertible on forex markets |  |
| `is_pegged` | boolean | attribute | True if pegged to another currency |  |
| `pegged_to_currency_code` | varchar(3) | attribute | Currency code this is pegged to |  |
| `symbol_position` | varchar(10) | attribute | Symbol position (Before, After) |  |
| `thousands_separator` | varchar(5) | attribute | Thousands separator (, or .) |  |
| `decimal_separator` | varchar(5) | attribute | Decimal separator (. or ,) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source system for exchange rates |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_date

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `date_key` | number(8,0) | derived | Surrogate key in YYYYMMDD format | must be filled |
| `day_of_month` | number(2,0) | derived | Day number within month (1-31) |  |
| `day_of_week` | number(1,0) | derived | ISO day of week (1=Mon … 7=Sun) |  |
| `day_name` | varchar(10) | derived | Full day name |  |
| `day_name_short` | varchar(3) | derived | Day abbreviation |  |
| `day_of_year` | number(3,0) | derived | Day number within year (1-366) |  |
| `week_of_year` | integer | derived | ISO week number (1-53) |  |
| `week_start_date` | date | derived | Monday of the ISO week |  |
| `week_end_date` | date | derived | Sunday of the ISO week |  |
| `month_number` | number(2,0) | derived | Month number (1-12) |  |
| `month_name` | varchar(10) | derived | Full month name |  |
| `month_name_short` | varchar(3) | derived | Month abbreviation |  |
| `month_start_date` | date | derived | First day of the month |  |
| `month_end_date` | date | derived | Last day of the month |  |
| `days_in_month` | integer | derived | Number of days in the month |  |
| `quarter_number` | integer | derived | Quarter number (1-4) |  |
| `quarter_name` | varchar | derived | Quarter label (Q1-Q4) |  |
| `quarter_start_date` | date | derived | First day of the quarter |  |
| `quarter_end_date` | date | derived | Last day of the quarter |  |
| `year` | number(4,0) | derived | Calendar year |  |
| `year_month` | number(6,0) | derived | Year and month in YYYYMM format |  |
| `year_quarter` | varchar | derived | Year and quarter label (e.g., 2025-Q4) |  |
| `fiscal_quarter` | integer | derived | Company fiscal quarter |  |
| `fiscal_month` | integer | derived | Company fiscal month |  |
| `fiscal_week` | integer | derived | Company fiscal week |  |
| `retail_quarter` | integer | derived | TODO: describe |  |
| `retail_period` |  | derived | TODO: describe |  |
| `retail_year_start_date` |  | derived | TODO: describe |  |
| `is_weekend` | boolean | derived | True if Saturday or Sunday |  |
| `is_weekday` | boolean | derived | True if Monday-Friday |  |
| `is_holiday` | boolean | derived | True if public holiday (by configured region) |  |
| `is_business_day` | boolean | derived | True if business day (weekday and not holiday) |  |
| `is_current_day` | boolean | derived | True for today |  |
| `is_current_week` | date | derived | True for the current ISO week |  |
| `is_current_month` | date | derived | True for the current calendar month |  |
| `is_current_quarter` | date | derived | True for the current calendar quarter |  |
| `is_current_year` | integer | derived | True for the current calendar year |  |
| `season` | varchar(10) | derived | Season (Spring, Summer, Fall, Winter) |  |

## dim_device

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `device_key` | varchar | key | Surrogate key for device Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `device_id` | varchar | business key | Device identifier or fingerprint | must be filled |
| `device_type` | varchar(50) | attribute | Type (Desktop, Mobile, Tablet, Kiosk, POS) |  |
| `platform` | varchar(50) | attribute | Platform (iOS, Android, Web, Windows, Mac) |  |
| `browser` | varchar(100) | attribute | Browser where applicable |  |
| `app_version` | varchar(50) | attribute | Application version |  |
| `os_version` | varchar(100) | attribute | Operating system version |  |
| `is_shared` | boolean | attribute | True if device is shared (kiosk/POS) |  |
| `first_seen_timestamp` | timestamp_ntz | attribute | First time device was observed |  |
| `last_seen_timestamp` | timestamp_ntz | attribute | Most recent time device was observed |  |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_employee

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `employee_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_durable_key` | varchar | durable key | The same for every version of one employee. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `org_unit_key` | varchar | link | FK to DIM_ORG_UNIT: the team or department; -1 when unknown. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION for base assignment Text hash in the composite models; -1 when unknown. |  |
| `manager_employee_key` | varchar | link | Manager surrogate key (nullable) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business employee identifier | must be filled |
| `first_name` | varchar(100) | attribute | First name |  |
| `last_name` | varchar(100) | attribute | Last name |  |
| `full_name` | varchar(300) | attribute | Full display name |  |
| `email_address` | varchar(255) | attribute | Work email |  |
| `phone_number` | varchar(30) | attribute | Primary phone number |  |
| `hire_date` | date | attribute | Hire date |  |
| `termination_date` | date | attribute | Termination date if applicable |  |
| `employment_status` | varchar(50) | attribute | Status (Active, Leave, Terminated) |  |
| `employee_type` | varchar(50) | attribute | Type (Hourly, Salaried, Contractor) |  |
| `job_title` | varchar(200) | attribute | Current job title |  |
| `job_family` | varchar(100) | attribute | Role family or category |  |
| `department` | varchar(100) | attribute | Department name |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `manager_employee_id` | varchar | attribute | Manager business identifier |  |
| `org_unit_id` | varchar | link source | Business identifier of the org unit; used to find `org_unit_key`. |  |
| `hourly_rate` | number(10,2) | attribute | Hourly rate (if hourly employee) |  |
| `annual_salary` | number(12,2) | attribute | Annual salary (if salaried) |  |
| `is_union_member` | boolean | attribute | Union membership flag |  |
| `certifications` | variant | attribute | Delimited list of certifications |  |
| `shift_preference` | varchar(50) | attribute | Preferred shift |  |
| `gender` | varchar(20) | attribute | Self-identified gender |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Originating HR system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_legal_entity

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `legal_entity_key` | varchar | key | Key of the legal entity: a hash, not a number. | must be filled |
| `legal_entity_durable_key` | varchar | durable key | The same for every version of one legal entity. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True for the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `functional_currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `parent_legal_entity_key` | varchar | link | Durable key of the parent or manager record in this same dimension. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `legal_entity_id` | varchar | business key | Business identifier of the company, subsidiary or branch that keeps its own books. | must be filled |
| `legal_entity_code` | varchar(50) | attribute | Short code of the entity in the ERP (company code). |  |
| `legal_entity_name` | varchar(255) | attribute | Display name of the entity. |  |
| `registered_name` | varchar(255) | attribute | Name as registered with the authorities. |  |
| `entity_type` | varchar(50) | attribute | Company, Subsidiary, Branch, Partnership, Joint Venture or Elimination. |  |
| `parent_legal_entity_id` | varchar | attribute | Entity that owns this one; empty for the top of the group. |  |
| `country_code` | varchar(2) | attribute | Country of registration (ISO 3166-1 alpha-2). |  |
| `functional_currency_code` | varchar(3) | link source | Currency the entity keeps its books in. |  |
| `consolidation_method` | varchar(50) | attribute | Full, Proportional, Equity or None. |  |
| `ownership_pct` | number(7,4) | attribute | Share of the entity the parent owns, 0 to 100. |  |
| `is_elimination_entity` | boolean | attribute | True for an entity that only holds consolidation eliminations. |  |
| `fiscal_year_start_month` | number(2,0) | attribute | Month the entity's fiscal year starts, 1 to 12. |  |
| `tax_registration_number` | varchar(100) | attribute | VAT, GST or other tax registration number. |  |
| `company_registration_number` | varchar(100) | attribute | Company registration number. |  |
| `is_active` | boolean | attribute | True while the entity trades. |  |
| `start_date` | date | attribute | Date the entity started. | not after end_date |
| `end_date` | date | attribute | Date the entity closed or was sold; empty while active. | not before start_date |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_location

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `location_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `location_durable_key` | varchar | durable key | The same for every version of one location. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `location_id` | varchar | business key | Location business identifier | must be filled |
| `location_name` | varchar(255) | attribute | Location name |  |
| `location_type` | varchar(50) | attribute | Type (Restaurant, Cafe, Bar, Food Truck, Ghost Kitchen, Quick Service) |  |
| `capacity` | number(18,2) | attribute | Size of the site in capacity_unit: seats, beds, pallets, square metres or desks. |  |
| `capacity_unit` | varchar(30) | attribute | Unit of capacity, for example Seats, Beds, Pallets, Square Metres or Desks. |  |
| `legal_entity_id` | varchar | link source | Entity that operates the site. |  |
| `cost_center_id` | varchar | attribute | Cost centre the site's costs are charged to. Join dim_cost_center on cost_center_id: dim_cost_center already links to the site, so dim_location does not link back. |  |
| `brand` | varchar(100) | attribute | Brand/concept name |  |
| `address_line_1` | varchar(255) | attribute | Street address line 1 |  |
| `city` | varchar(100) | attribute | City |  |
| `state_province` | varchar(100) | attribute | State or province |  |
| `postal_code` | varchar(20) | attribute | Postal/ZIP code |  |
| `country_code` | varchar(3) | attribute | ISO 3166-1 alpha-3 country code |  |
| `latitude` | number(10,7) | attribute | Latitude |  |
| `longitude` | number(10,7) | attribute | Longitude |  |
| `region` | varchar(100) | attribute | Geographic region |  |
| `district` | varchar(100) | attribute | District/territory |  |
| `market` | varchar(100) | attribute | Market/DMA |  |
| `site_manager` | varchar(200) | attribute | Name of the person who runs the site. |  |
| `opening_date` | date | attribute | Date location opened |  |
| `closing_date` | date | attribute | Date location closed (if applicable) |  |
| `is_active` | boolean | attribute | Operating status |  |
| `square_footage` | number(8,0) | attribute | Total square footage |  |
| `weekday_open_time` | time | attribute | Weekday opening time |  |
| `weekday_close_time` | time | attribute | Weekday closing time |  |
| `weekend_open_time` | time | attribute | Weekend opening time |  |
| `weekend_close_time` | time | attribute | Weekend closing time |  |
| `location_tier` | varchar(50) | attribute | Grade the business gives the site, for example Flagship, Standard or Express. |  |
| `annual_revenue_target` | number(15,2) | attribute | Annual revenue goal |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `attributes` | variant | attribute | Client-specific fields with no standard column, as a JSON object of name and value pairs. Read them with attributes:field_name; promote a field to its own column once reports use it. |  |
| `source_system` | varchar(100) | load metadata | Source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_org_unit

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `org_unit_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `org_unit_durable_key` | varchar | durable key | The same for every version of one organisation unit. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `business_unit_key` | varchar | link | FK to DIM_BUSINESS_UNIT; -1 when unknown. |  |
| `parent_org_unit_key` | varchar | link | Durable key of the unit this one sits in; -1 at the top. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `org_unit_id` | varchar | business key | Business identifier; part of the key of the org unit. | must be filled |
| `parent_org_unit_id` | varchar | attribute | TODO: describe |  |
| `business_unit_id` | varchar | link source | Business identifier of the business unit; used to find `business_unit_key`. |  |
| `org_unit_code` | varchar(50) | attribute | TODO: describe |  |
| `org_unit_name` | varchar(255) | attribute | TODO: describe |  |
| `org_unit_type` | varchar(50) | attribute | TODO: describe |  |
| `cost_center_id` | varchar | attribute | TODO: describe |  |
| `manager_employee_id` | varchar | attribute | TODO: describe |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_payment_method

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `payment_method_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `payment_method_id` | varchar | business key | Business identifier | must be filled |
| `payment_method_name` | varchar(100) | attribute | Display name (Visa Credit Card, PayPal, Apple Pay, Wire Transfer) |  |
| `payment_type` | varchar(50) | attribute | Payment type (Credit Card, Debit Card, Digital Wallet, Bank Transfer, Cash, Check, BNPL) |  |
| `payment_category` | varchar(50) | attribute | Category (Card, Wallet, Direct, Alternative) |  |
| `payment_sub_type` | varchar(100) | attribute | Sub-type for additional classification |  |
| `card_network` | varchar(50) | attribute | Card network (Visa, Mastercard, American Express, Discover, UnionPay, JCB) |  |
| `card_type` | varchar(50) | attribute | Card type (Credit, Debit, Prepaid, Charge) |  |
| `card_issuer_type` | varchar(50) | attribute | Issuer type (Bank, Fintech, Retail) |  |
| `wallet_provider` | varchar(100) | attribute | Wallet provider (Apple, Google, PayPal, Samsung, Alipay, WeChat) |  |
| `wallet_type` | varchar(50) | attribute | Wallet type (Mobile, Online, Crypto) |  |
| `is_digital` | boolean | attribute | True if digital/online payment method |  |
| `is_contactless` | boolean | attribute | True if supports contactless payment |  |
| `is_card_present` | boolean | attribute | True if card-present transaction type |  |
| `requires_3d_secure` | boolean | attribute | True if 3D Secure authentication required |  |
| `is_instant` | boolean | attribute | True if instant/real-time settlement |  |
| `typical_settlement_days` | number(3,0) | attribute | Typical days to settlement | zero or more |
| `supports_refunds` | boolean | attribute | True if refunds supported |  |
| `supports_recurring` | boolean | attribute | True if supports recurring/subscription payments |  |
| `supports_partial_payments` | boolean | attribute | True if partial payments supported |  |
| `typical_merchant_fee_pct` | number(5,2) | attribute | Typical merchant fee percentage |  |
| `typical_fixed_fee_usd` | number(10,2) | attribute | Typical fixed fee in USD |  |
| `interchange_rate_pct` | number(5,2) | attribute | Typical interchange rate |  |
| `fraud_risk_level` | varchar(20) | attribute | Typical fraud risk (Low, Medium, High) |  |
| `chargeback_risk_level` | varchar(20) | attribute | Chargeback risk level |  |
| `requires_cvv` | boolean | attribute | True if CVV required |  |
| `requires_avs` | boolean | attribute | True if Address Verification required |  |
| `supported_regions` | variant | attribute | JSON array of supported country codes (ISO 3166-1 alpha-3) |  |
| `primary_region` | varchar(100) | attribute | Primary region (North America, Europe, Asia Pacific) |  |
| `is_global` | boolean | attribute | True if globally available |  |
| `is_active` | boolean | attribute | True if currently supported |  |
| `is_preferred` | boolean | attribute | True if preferred/promoted method |  |
| `activation_date` | date | attribute | Date method was activated |  |
| `deactivation_date` | date | attribute | Date method was deactivated (if applicable) |  |
| `gateway_provider` | varchar(100) | attribute | Payment gateway provider |  |
| `gateway_method_code` | varchar(100) | attribute | Gateway-specific method code |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_promotion

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `promotion_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `promotion_durable_key` | varchar | durable key | The same for every version of one promotion. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when the row is the current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff (hex) of Type-2 tracked attributes |  |
| `channel_key` | varchar | link | FK to REFERENCE_DATA.DIM_CHANNEL when channel-specific Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `promotion_id` | varchar | business key | Business identifier from source system | must be filled |
| `promotion_name` | varchar(255) | attribute | Promotion display name |  |
| `promotion_description` | string | attribute | Long-form description of the promotion |  |
| `promotion_type` | varchar(50) | attribute | Type (Coupon, BOGO, Bundle, Loyalty, Seasonal) |  |
| `promotion_category` | varchar(50) | attribute | Category for reporting (Acquisition, Retention, Winback) |  |
| `promotion_subtype` | varchar(50) | attribute | Subtype (Percent Off, Dollars Off, Free Item, Combo) |  |
| `start_date` | date | attribute | Start date the promotion is valid | not after end_date |
| `end_date` | date | attribute | End date the promotion is valid | not before start_date |
| `promotion_status` | varchar(20) | attribute | Status (Planned, Active, Paused, Retired) |  |
| `stacking_allowed` | boolean | attribute | Whether the promotion can stack with others |  |
| `max_uses_per_customer` | number(5,0) | attribute | Maximum redemption count per customer |  |
| `max_global_uses` | number(12,0) | attribute | Maximum global redemption count |  |
| `minimum_order_amount` | number(12,2) | attribute | Minimum order total required to apply promotion |  |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `data_quality_score` | number(5,2) | attribute | Optional promotion data quality score |  |
| `created_by` | varchar(100) | attribute | Creating user or process |  |
| `updated_by` | varchar(100) | attribute | Updating user or process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Row creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system at time of load |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_source_id

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `source_id_key` | varchar | key | Key of the source id: a hash, not a number. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `entity` | varchar(100) | business key | Standard record the ID belongs to: customer, product, location, vendor, employee, gl_account or another dimension's name without dim_. | must be filled |
| `source_system` | varchar(100) | business key | System the row came from (for example NetSuite, SAP, Dynamics 365, Xero, QuickBooks, Sage). | must be filled |
| `source_id_type` | varchar(100) | business key | What the ID identifies in that system, for example customer, product or variant; repeat the entity when the system has only one kind. | must be filled |
| `source_id` | varchar | business key | The ID in that system. | must be filled |
| `entity_id` | varchar | attribute | The standard business ID of the record (for example the customer_id the customer feed uses). | must be filled |
| `is_primary` | boolean | attribute | True for the ID the source system treats as the main one for the record. |  |
| `first_seen_timestamp` | timestamp_ntz | attribute | When the ID was first linked to the record. | not in the future |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_time

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `time_key` | number(6,0) | derived | Surrogate key in HHMMSS format | must be filled |
| `full_time` | time | derived | Actual time value | must be filled |
| `hour_24` | number(2,0) | derived | Hour of day (0-23) |  |
| `hour_12` | number(2,0) | derived | Hour on 12-hour clock (1-12) |  |
| `minute` | number(2,0) | derived | Minute (0-59) |  |
| `second` | number(2,0) | derived | Second (0-59) |  |
| `am_pm` | varchar(2) | derived | AM/PM indicator |  |
| `daypart` | varchar(20) | derived | Operational daypart (Breakfast, Lunch, Dinner, Late Night) |  |
| `hour_description` | varchar | derived | Human-readable label (e.g., 2:30 PM) |  |
| `is_peak_hour` | boolean | derived | True if configured peak business hour |  |
| `is_breakfast_hours` | boolean | derived | True if within breakfast window |  |
| `is_lunch_hours` | boolean | derived | True if within lunch window |  |
| `is_dinner_hours` | boolean | derived | True if within dinner window |  |
| `shift` | varchar(20) | derived | Shift designation (Morning, Afternoon, Evening, Night) |  |

## dim_vendor

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `vendor_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `vendor_durable_key` | varchar | durable key | The same for every version of one vendor. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date (NULL current) |  |
| `md5_hash` | varchar | version | Hashdiff for Type-2 attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `vendor_id` | varchar | business key | Business vendor identifier | must be filled |
| `vendor_name` | varchar(255) | attribute | Vendor or supplier name |  |
| `vendor_type` | varchar(50) | attribute | Type (Food, Beverage, Packaging, Services) |  |
| `status` | varchar(30) | attribute | Status (Active, Inactive, Onboarding, Suspended) |  |
| `tax_id` | varchar | attribute | Tax identifier |  |
| `contact_name` | varchar(200) | attribute | Primary contact name |  |
| `contact_email` | varchar(255) | attribute | Primary contact email |  |
| `contact_phone` | varchar(30) | attribute | Primary contact phone |  |
| `address_line_1` | varchar(255) | attribute | Street address line 1 |  |
| `address_line_2` | varchar(255) | attribute | Street address line 2 |  |
| `city` | varchar(100) | attribute | City |  |
| `state_province` | varchar(100) | attribute | State or province |  |
| `postal_code` | varchar(20) | attribute | Postal code |  |
| `country_code` | varchar(3) | attribute | ISO 3166-1 alpha-3 country code |  |
| `payment_terms` | varchar(50) | attribute | Payment terms (Net30, Net45, etc.) |  |
| `lead_time_days` | number(4,0) | attribute | Standard lead time in days |  |
| `min_order_amount` | number(12,2) | attribute | Minimum order value |  |
| `certifications` | variant | attribute | Compliance and certification list |  |
| `preferred_vendor_flag` | boolean | attribute | Preferred supplier flag |  |
| `risk_rating` | varchar(20) | attribute | Operational risk rating (1-10) |  |
| `vendor_rating` | number(3,2) | attribute | Performance rating (1-5) |  |
| `spend_category` | varchar(100) | attribute | Primary spend category (IT, Marketing, Legal, T and E) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Row creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Row last update timestamp |  |
| `attributes` | variant | attribute | Client-specific fields with no standard column, as a JSON object of name and value pairs. Read them with attributes:field_name; promote a field to its own column once reports use it. |  |
| `source_system` | varchar(100) | load metadata | Originating source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_weather

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `weather_key` | varchar | key | Surrogate key for weather entry Text hash in the composite models; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION for nearest site Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `weather_date` | date | business key | Calendar date of the weather record | must be filled |
| `location_id` | varchar | business key | Business identifier; part of the key of the weather. | must be filled |
| `weather_station_id` | varchar | attribute | Weather station identifier |  |
| `weather_source` | varchar(100) | attribute | Weather data source provider |  |
| `temperature_high_f` | number(5,1) | attribute | Daily high temperature (F) |  |
| `temperature_low_f` | number(5,1) | attribute | Daily low temperature (F) |  |
| `precipitation_in` | number(5,2) | attribute | Total precipitation in inches |  |
| `snowfall_in` | number(5,2) | attribute | Snowfall in inches |  |
| `humidity_avg_pct` | number(5,2) | attribute | Average humidity percent |  |
| `wind_speed_avg_mph` | number(5,2) | attribute | Average wind speed in mph |  |
| `weather_condition` | varchar(100) | attribute | Dominant condition (Sunny, Rain, Snow, Storm) |  |
| `weather_alert_flag` | boolean | attribute | True if severe weather alert present |  |
| `alert_description` | varchar(500) | attribute | Description of severe weather alert |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_exchange_rate

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `exchange_rate_key` | varchar | key | Key of the exchange rate: a hash, not a number. | must be filled |
| `from_currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `to_currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `rate_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `rate_date` | date | business key | Date the rate applies to. | must be filled |
| `from_currency_code` | varchar(3) | business key | Currency converted from (ISO 4217 code). | must be filled |
| `to_currency_code` | varchar(3) | business key | Currency converted to (ISO 4217 code). | must be filled |
| `rate_type` | varchar(50) | business key | Spot, Closing (period end, for balances), Average (period average, for income and expense), Budget or Historical. Send whichever the source has. | must be filled |
| `exchange_rate` | number(18,10) | attribute | Units of the to-currency for one unit of the from-currency. | zero or more |
| `rate_source` | varchar(100) | attribute | Who published the rate: a central bank, the ERP or a market data provider. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_fx_rate_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |

## fact_target

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `target_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `org_unit_key` | varchar | link | FK to DIM_ORG_UNIT; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY for money targets; -1 otherwise. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `period_end_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `target_id` | varchar | business key | Business identifier; part of the key of the target. | must be filled |
| `measure_name` | varchar(255) | attribute | TODO: describe |  |
| `measure_category` | varchar(100) | attribute | TODO: describe |  |
| `org_unit_id` | varchar | link source | Business identifier of the org unit; used to find `org_unit_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `period_type` | varchar(50) | attribute | TODO: describe |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `period_end_date` | date | attribute | TODO: describe |  |
| `target_value` | number(18,4) | attribute | TODO: describe |  |
| `unit_of_measure` | varchar(50) | attribute | TODO: describe |  |
| `target_direction` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
