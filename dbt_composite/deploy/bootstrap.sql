-- =============================================================================
-- Script   : bootstrap.sql
-- Purpose  : What an empty Snowflake account needs before the composite dbt models
--            can be set up and built: the dbt role, a warehouse, the role that reads
--            unmasked personal data, and the schema and tables the history
--            materialisation writes its run log and locks to.
-- Author   : Elliott Fairhall
-- Date     : 2026-12-27
-- =============================================================================
-- Run once, by someone who can use the SECURITYADMIN and SYSADMIN roles, with
--     snow sql -c <connection> -f dbt_composite/deploy/bootstrap.sql
-- Every statement is safe to run again. It creates no login: grant DBT_ROLE to the
-- user or service user that will run dbt (see docs/DEPLOYMENT.md).
-- After it, run `python tools/environments.py apply -c <connection>`, which creates
-- the databases, schemas, tags, masking policies and domain roles.

USE ROLE SYSADMIN;

CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    STATEMENT_TIMEOUT_IN_SECONDS = 7200
    COMMENT = 'Builds the composite models. Change the size only if a build needs it.';

CREATE DATABASE IF NOT EXISTS ADMIN_DB
    COMMENT = 'Run logs and locks that the composite dbt models write.';

CREATE SCHEMA IF NOT EXISTS ADMIN_DB.OBSERVABILITY
    COMMENT = 'Run logs and advisory locks of the history materialisation.';

CREATE OR ALTER TABLE ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG (
    RUN_TS               TIMESTAMP_NTZ COMMENT 'Run timestamp when the audit row was recorded',
    INVOCATION_ID        VARCHAR       COMMENT 'dbt invocation_id UUID',
    MODEL                VARCHAR       COMMENT 'dbt model name',
    TARGET_RELATION      VARCHAR       COMMENT 'Fully qualified target SCD2 relation',
    STATUS               VARCHAR       COMMENT 'Run outcome (success or error)',
    HISTORY_MODE         VARCHAR       COMMENT 'SCD2 mode (latest, rebuild, or backfill)',
    STAGE_ROWS           BIGINT        COMMENT 'Total rows in the deduplicated stage',
    NEW_ROWS             BIGINT        COMMENT 'Newly inserted entity keys',
    CHANGED_ROWS         BIGINT        COMMENT 'Existing keys that produced a new version',
    UNCHANGED_ROWS       BIGINT        COMMENT 'Existing keys with matching hash_diff',
    DELETED_ROWS         BIGINT        COMMENT 'Current rows closed by delete_handling=close',
    STALE_ROWS           BIGINT        COMMENT 'Late-arriving rows ignored in latest mode',
    TYPE1_UPDATES        BIGINT        COMMENT 'Rows updated in place for type1_cols',
    DUPLICATES_COLLAPSED BIGINT        COMMENT 'Duplicate stage rows collapsed before merge',
    AMBIGUOUS_KEYS       BIGINT        COMMENT 'Keys with conflicting content at winning timestamp',
    MESSAGE              VARCHAR       COMMENT 'Summary message or error detail (truncated to 2000 chars)'
)
COMMENT = 'Run audit table written by the history materialisation and its end-of-run hooks.';

CREATE OR ALTER TABLE ADMIN_DB.OBSERVABILITY.SCD2_LOCK (
    MODEL         VARCHAR       COMMENT 'Locked dbt model name',
    INVOCATION_ID VARCHAR       COMMENT 'dbt invocation_id holding the claim',
    ACQUIRED_AT   TIMESTAMP_NTZ COMMENT 'UTC timestamp when the lock claim was inserted'
)
COMMENT = 'Claim-and-verify advisory lock table used when history models run with lock=true.';

USE ROLE SECURITYADMIN;

CREATE ROLE IF NOT EXISTS DBT_ROLE
    COMMENT = 'Runs dbt. Each project and environment grants it what it reads and writes.';

GRANT ROLE DBT_ROLE TO ROLE SYSADMIN;

-- The one role the MASK_PII_* masking policies recognise; holders read unmasked values.
CREATE ROLE IF NOT EXISTS PII_ACCESS_ROLE
    COMMENT = 'Holders read unmasked personal data. Grant only to roles that must see real values.';

GRANT ROLE PII_ACCESS_ROLE TO ROLE SYSADMIN;

-- The dbt staging views read unmasked data, so keep reporting roles off them.
GRANT ROLE PII_ACCESS_ROLE TO ROLE DBT_ROLE;

GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE DBT_ROLE;

-- Query pruning, row change and clustering history, read by `dbt run-operation auto_cluster_review`.
GRANT DATABASE ROLE SNOWFLAKE.USAGE_VIEWER TO ROLE DBT_ROLE;

GRANT USAGE ON DATABASE ADMIN_DB TO ROLE DBT_ROLE;
GRANT USAGE ON SCHEMA ADMIN_DB.OBSERVABILITY TO ROLE DBT_ROLE;
GRANT SELECT, INSERT ON TABLE ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG TO ROLE DBT_ROLE;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE ADMIN_DB.OBSERVABILITY.SCD2_LOCK TO ROLE DBT_ROLE;
