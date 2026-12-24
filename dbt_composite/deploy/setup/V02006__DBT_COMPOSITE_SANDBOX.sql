-- =============================================================================
-- Script   : V02006__DBT_COMPOSITE_SANDBOX.sql
-- Purpose  : Databases and grants for solutions/dbt_composite to build beside the
--            native tables: its output, and empty copies of the feeds it reads
-- Author   : Elliott Fairhall
-- Date     : 2026-12-12
-- =============================================================================

USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS @DATABASE@
    COMMENT = 'Models built by dbt_composite. Nothing else writes here.';

CREATE DATABASE IF NOT EXISTS @FEED_DATABASE@
    COMMENT = 'Empty feed tables for test builds of dbt_composite, created from models/sources.yml.';

USE ROLE SECURITYADMIN;

-- @DBT_ROLE@ is created by the account bootstrap. It owns the schemas and objects it creates here,
-- and has no new access to MODELS_DB or INTEGRATED_DB.
GRANT USAGE, CREATE SCHEMA ON DATABASE @DATABASE@ TO ROLE @DBT_ROLE@;
GRANT USAGE, CREATE SCHEMA ON DATABASE @FEED_DATABASE@ TO ROLE @DBT_ROLE@;

USE ROLE SYSADMIN;

CREATE SCHEMA IF NOT EXISTS @DATABASE@.DBT_COMPOSITE
    COMMENT = 'The dbt project objects and their tasks.';

CREATE SCHEMA IF NOT EXISTS @DATABASE@.OPS
    COMMENT = 'The run log and the other run tables of the composite models.';

USE ROLE SECURITYADMIN;

GRANT OWNERSHIP ON SCHEMA @DATABASE@.DBT_COMPOSITE TO ROLE @DBT_ROLE@ COPY CURRENT GRANTS;
GRANT OWNERSHIP ON SCHEMA @DATABASE@.OPS TO ROLE @DBT_ROLE@ COPY CURRENT GRANTS;
