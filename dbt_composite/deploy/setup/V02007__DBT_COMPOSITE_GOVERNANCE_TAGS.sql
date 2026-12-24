-- =============================================================================
-- Script   : V02007__DBT_COMPOSITE_GOVERNANCE_TAGS.sql
-- Purpose  : Classification tags for dbt_composite (hardening plan H5), and the right to set them
-- Author   : Elliott Fairhall
-- Date     : 2026-12-20
-- =============================================================================

USE ROLE SYSADMIN;

CREATE SCHEMA IF NOT EXISTS @DATABASE@.GOVERNANCE
    COMMENT = 'Classification tags and masking policies of the composite models.';

CREATE OR ALTER TAG @DATABASE@.GOVERNANCE.PII_CLASS
    COMMENT = 'What kind of personal or sensitive data a column holds; masking policies hang off it.';

CREATE OR ALTER TAG @DATABASE@.GOVERNANCE.DATA_DOMAIN
    COMMENT = 'The domain that owns a schema or table; its managers see it unmasked.';

USE ROLE SECURITYADMIN;

GRANT USAGE ON SCHEMA @DATABASE@.GOVERNANCE TO ROLE @DBT_ROLE@;
GRANT APPLY ON TAG @DATABASE@.GOVERNANCE.PII_CLASS TO ROLE @DBT_ROLE@;
GRANT APPLY ON TAG @DATABASE@.GOVERNANCE.DATA_DOMAIN TO ROLE @DBT_ROLE@;
