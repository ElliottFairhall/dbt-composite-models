-- New report: period close by legal entity and period: status, days from period end to close against
-- the target (close_target_days), reopenings, and the journals posted into the period, manually,
-- in its last five days and after it closed.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH postings AS (
    SELECT
        f.legal_entity_id,
        f.fiscal_year,
        f.fiscal_month                                                 AS fiscal_period,
        f.journal_entry_id,
        MAX(COALESCE(f.posted_timestamp, f.transaction_timestamp))     AS posted_timestamp,
        MAX(CASE WHEN f.is_manual_entry THEN 1 ELSE 0 END)             AS is_manual
    FROM {{ current_keys('fact_general_ledger') }} AS f
    GROUP BY
        f.legal_entity_id,
        f.fiscal_year,
        f.fiscal_month,
        f.journal_entry_id
)

SELECT
    p.accounting_period_key,
    p.legal_entity_key,
    e.legal_entity_name,
    p.fiscal_year,
    p.fiscal_period,
    p.period_name,
    p.period_start_date,
    p.period_end_date,
    p.period_status,
    p.closed_timestamp,
    p.reopen_count,
    DATEDIFF('day', p.period_end_date, p.closed_timestamp)                          AS days_to_close,
    {{ var('close_target_days', 5) }}                                               AS close_target_days,
    DATEDIFF('day', p.period_end_date, p.closed_timestamp) > {{ var('close_target_days', 5) }} AS is_closed_late,
    COUNT(j.journal_entry_id)                                                       AS journal_count,
    SUM(j.is_manual)                                                                AS manual_journal_count,
    SUM(CASE
        WHEN CAST(j.posted_timestamp AS DATE) > DATEADD('day', -5, p.period_end_date)
            THEN 1
        ELSE 0
    END)                                                     AS journals_in_last_five_days,
    SUM(CASE
        WHEN p.closed_timestamp IS NOT NULL AND j.posted_timestamp > p.closed_timestamp
            THEN 1
        ELSE 0
    END)                                                     AS journals_posted_after_close
FROM {{ current_keys('dim_accounting_period') }} AS p
LEFT JOIN postings AS j
    ON
        j.legal_entity_id = p.legal_entity_id
        AND j.fiscal_year = p.fiscal_year
        AND j.fiscal_period = p.fiscal_period
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON p.legal_entity_key = e.legal_entity_key
WHERE p.accounting_period_key <> '-1'
GROUP BY
    p.accounting_period_key,
    p.legal_entity_key,
    e.legal_entity_name,
    p.fiscal_year,
    p.fiscal_period,
    p.period_name,
    p.period_start_date,
    p.period_end_date,
    p.period_status,
    p.closed_timestamp,
    p.reopen_count
