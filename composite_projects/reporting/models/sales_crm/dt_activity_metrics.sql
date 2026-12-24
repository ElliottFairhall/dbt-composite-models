-- From sql_scripts/30_MODELS_DB/SALES_CRM/V033__dynamic_tables_wave1/V01386__DT_ACTIVITY_METRICS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(e.department, 'Unassigned')                                                     AS department,
    f.activity_type,
    f.activity_category,
    COUNT(f.sales_activity_key)                                                              AS total_activities,
    SUM(CASE WHEN f.is_completed = TRUE THEN 1 ELSE 0 END)                                  AS completed_activities,
    SUM(CASE WHEN f.is_overdue = TRUE THEN 1 ELSE 0 END)                                    AS overdue_activities,
    SUM(CASE WHEN f.is_cadence_activity = TRUE THEN 1 ELSE 0 END)                           AS cadence_activities,
    SUM(CASE WHEN f.is_marketing_attributed = TRUE THEN 1 ELSE 0 END)                       AS marketing_attributed_activities,
    AVG(CASE WHEN f.activity_type = 'Call' THEN f.call_duration_seconds END)      AS avg_call_duration_seconds,
    SUM(CASE WHEN f.call_result = 'Connected' THEN 1 ELSE 0 END)                            AS connected_calls,
    AVG(CASE WHEN f.activity_type = 'Meeting' THEN f.meeting_duration_minutes END) AS avg_meeting_duration_minutes,
    SUM(CASE WHEN f.is_email_opened = TRUE THEN 1 ELSE 0 END)                               AS emails_opened,
    SUM(CASE WHEN f.is_email_clicked = TRUE THEN 1 ELSE 0 END)                              AS emails_clicked,
    SUM(CASE WHEN f.is_email_bounced = TRUE THEN 1 ELSE 0 END)                              AS emails_bounced,
    SUM(CASE WHEN f.is_task_completed = TRUE THEN 1 ELSE 0 END)                             AS tasks_completed,
    SUM(CASE WHEN f.is_completed = TRUE THEN 1 ELSE 0 END)::FLOAT
    / NULLIF(COUNT(f.sales_activity_key), 0)                                             AS completion_rate
FROM {{ current_keys('fact_sales_activity') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON f.activity_date_key = d.date_key
-- an activity with no owner we know is still an activity
LEFT JOIN {{ as_now('dim_employee', 'employee_key') }} AS e
    ON
        f.owner_key = e.version_key
        AND e.is_current = TRUE
GROUP BY
    d.year,
    d.month_number,
    d.month_name,
    COALESCE(e.department, 'Unassigned'),
    f.activity_type,
    f.activity_category
