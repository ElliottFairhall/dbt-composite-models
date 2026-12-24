-- New report: journal entry testing, one row per journal, the risk indicators auditors look for
-- (ISA 240 / AS 2401): unbalanced, self-approved, manual, posted at weekends or out of hours,
-- posted into a closed period, backdated, round amounts and reversals. RISK_SCORE counts the
-- indicators that apply. Thresholds: backdated_days and round_amount in dbt_project.yml.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH journals AS (
    SELECT
        f.journal_entry_id,
        MAX(f.journal_entry_number)                                    AS journal_entry_number,
        MAX(f.legal_entity_key)                                        AS legal_entity_key,
        MAX(f.legal_entity_id)                                         AS legal_entity_id,
        MAX(f.fiscal_year)                                             AS fiscal_year,
        MAX(f.fiscal_month)                                            AS fiscal_period,
        MIN(f.transaction_timestamp)                                   AS entry_timestamp,
        MAX(COALESCE(f.posted_timestamp, f.transaction_timestamp))     AS posted_timestamp,
        MAX(f.transaction_source)                                      AS transaction_source,
        MAX(f.transaction_type)                                        AS transaction_type,
        MAX(f.created_by_id)                                           AS created_by_id,
        MAX(f.approved_by_id)                                          AS approved_by_id,
        MAX(f.created_by_key)                                          AS created_by_key,
        MAX(f.approved_by_key)                                         AS approved_by_key,
        COUNT(*)                                                       AS line_count,
        SUM(COALESCE(f.base_currency_debit, f.debit_amount))           AS total_debit,
        SUM(COALESCE(f.base_currency_credit, f.credit_amount))         AS total_credit,
        MAX(CASE WHEN f.is_manual_entry THEN 1 ELSE 0 END)             AS is_manual,
        MAX(CASE WHEN f.is_reversing THEN 1 ELSE 0 END)                AS is_reversing,
        MAX(CASE WHEN f.is_adjustment THEN 1 ELSE 0 END)               AS is_adjustment,
        MAX(CASE WHEN f.is_closing_entry THEN 1 ELSE 0 END)            AS is_closing_entry
    FROM {{ current_keys('fact_general_ledger') }} AS f
    GROUP BY f.journal_entry_id
),

flagged AS (
    SELECT
        j.journal_entry_id,
        j.journal_entry_number,
        j.legal_entity_key,
        j.fiscal_year,
        j.fiscal_period,
        j.entry_timestamp,
        j.posted_timestamp,
        j.transaction_source,
        j.transaction_type,
        j.created_by_key,
        j.approved_by_key,
        j.line_count,
        j.total_debit,
        j.total_credit,
        ABS(COALESCE(j.total_debit, 0) - COALESCE(j.total_credit, 0)) > 0.01           AS is_unbalanced,
        j.created_by_id IS NOT NULL AND j.created_by_id = j.approved_by_id             AS is_self_approved,
        j.approved_by_id IS NULL                                                       AS is_unapproved,
        j.is_manual = 1                                                                AS is_manual,
        d.day_of_week >= 6                                                             AS is_weekend_entry,
        EXTRACT(HOUR FROM j.posted_timestamp) NOT BETWEEN 6 AND 21                     AS is_out_of_hours,
        p.closed_timestamp IS NOT NULL AND j.posted_timestamp > p.closed_timestamp     AS is_posted_after_close,
        DATEDIFF('day', j.entry_timestamp, j.posted_timestamp) > {{ var('backdated_days', 30) }} AS is_backdated,
        j.total_debit >= {{ var('round_amount', 1000) }}
        AND MOD(j.total_debit, {{ var('round_amount', 1000) }}) = 0                AS is_round_amount,
        j.is_reversing = 1                                                             AS is_reversing,
        j.is_adjustment = 1 OR j.is_closing_entry = 1                                  AS is_adjustment
    FROM journals AS j
    LEFT JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
        ON d.full_date = CAST(j.entry_timestamp AS DATE)
    LEFT JOIN {{ current_keys('dim_accounting_period') }} AS p
        ON
            p.legal_entity_id = j.legal_entity_id
            AND p.fiscal_year = j.fiscal_year
            AND p.fiscal_period = j.fiscal_period
)

SELECT
    g.journal_entry_id,
    g.journal_entry_number,
    g.legal_entity_key,
    g.fiscal_year,
    g.fiscal_period,
    g.entry_timestamp,
    g.posted_timestamp,
    g.transaction_source,
    g.transaction_type,
    g.created_by_key,
    g.approved_by_key,
    g.line_count,
    g.total_debit,
    g.total_credit,
    g.is_unbalanced,
    g.is_self_approved,
    g.is_unapproved,
    g.is_manual,
    g.is_weekend_entry,
    g.is_out_of_hours,
    g.is_posted_after_close,
    g.is_backdated,
    g.is_round_amount,
    g.is_reversing,
    g.is_adjustment,
    CASE WHEN g.is_unbalanced THEN 1 ELSE 0 END
    + CASE WHEN g.is_self_approved THEN 1 ELSE 0 END
    + CASE WHEN g.is_manual THEN 1 ELSE 0 END
    + CASE WHEN g.is_weekend_entry THEN 1 ELSE 0 END
    + CASE WHEN g.is_out_of_hours THEN 1 ELSE 0 END
    + CASE WHEN g.is_posted_after_close THEN 1 ELSE 0 END
    + CASE WHEN g.is_backdated THEN 1 ELSE 0 END
    + CASE WHEN g.is_round_amount THEN 1 ELSE 0 END AS risk_score
FROM flagged AS g
