-- From sql_scripts/30_MODELS_DB/WORKFORCE/V033__dynamic_tables_wave1/V01383__DT_PAYROLL_SUMMARY_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Pay by month and department, in the reporting currency at the average rate of the pay day. Employees
-- is people paid in the month, payslips is pay records. Deductions are benefits and retirement; taxes
-- are apart. Pay for someone we cannot place is kept under 'Unassigned'.
SELECT
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(e.department, 'Unassigned')                AS department,
    COUNT(DISTINCT f.employee_key)                      AS employee_count,
    COUNT(f.payroll_summary_key)                        AS payslip_count,
    SUM(f.gross_pay * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})             AS total_gross_pay,
    SUM(f.net_pay * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})               AS total_net_pay,
    SUM(
        (COALESCE(f.benefits_deduction, 0) + COALESCE(f.retirement_deduction, 0))
        * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}
    )                         AS total_deductions,
    SUM(f.total_taxes * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})           AS total_taxes,
    SUM(f.regular_pay * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})           AS total_regular_pay,
    SUM(f.overtime_pay * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})          AS total_overtime_pay,
    SUM(f.gross_pay * {{ fx_rate('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }})
    / NULLIF(COUNT(f.payroll_summary_key), 0) AS avg_gross_pay
FROM {{ current_keys('fact_payroll_summary') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.pay_date_key = d.date_key
LEFT JOIN {{ as_now('dim_employee', 'employee_key') }} AS e
    ON
        f.employee_key = e.version_key
        AND e.is_current = TRUE
LEFT JOIN {{ source('pub_reference_data', 'dim_currency') }} AS cu
    ON f.currency_key = cu.currency_key
{{ fx_join('FX', "COALESCE(cu.CURRENCY_CODE, " ~ reporting_currency() ~ ")", "TO_DATE(TO_VARCHAR(f.PAY_DATE_KEY), 'YYYYMMDD')", 'Average') }}
GROUP BY
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(e.department, 'Unassigned')
