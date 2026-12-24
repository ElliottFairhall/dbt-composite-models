-- Purpose: a role that can read the dbt_composite reports and nothing else (T14 of the testing plan).
-- Run once by an administrator before the first build; the build then grants SELECT on every report
-- (the `reader_role` variable names the role; set it to '' to turn the grants off).
-- Author: data platform team. Date: 2026-12-17.
-- The role is given no access to the feed databases, nor to the dimensions and facts, so a person who
-- can read the reports cannot read the records behind them. Give the role to people or to a group role.

CREATE ROLE IF NOT EXISTS DBT_COMPOSITE_READER
    COMMENT = 'Reads the dbt_composite reports, with no access to feeds, dimensions or facts';

GRANT USAGE ON DATABASE DBT_COMPOSITE_DB TO ROLE DBT_COMPOSITE_READER;
GRANT USAGE ON SCHEMA DBT_COMPOSITE_DB.DBT_COMPOSITE TO ROLE DBT_COMPOSITE_READER;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE DBT_COMPOSITE_READER;
