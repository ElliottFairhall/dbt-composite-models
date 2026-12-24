-- From sql_scripts/30_MODELS_DB/WORKFORCE/V033__dynamic_tables_wave1/V01381__DT_TRAINING_COMPLETION.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'workforce' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Training by month enrolled, course and department. Completed is the status; passed is the result of
-- the assessment, so the pass rate is out of those who completed. A course or person we do not know is
-- still someone trained.
SELECT
    DATE_TRUNC('month', TO_DATE(TO_VARCHAR(f.enrolled_date_key), 'YYYYMMDD'))   AS enrolment_month,
    COALESCE(c.course_key, f.course_key)                                   AS course_key,
    COALESCE(c.course_name, 'Unknown course')                              AS course_name,
    c.course_category,
    c.duration_minutes,
    COALESCE(e.department, 'Unassigned')                                   AS department,
    COUNT(f.training_progress_key)                                         AS enrolment_count,
    SUM(CASE WHEN f.status = 'Completed' THEN 1 ELSE 0 END)                AS completed_count,
    SUM(CASE WHEN f.status = 'Completed' AND f.passed THEN 1 ELSE 0 END)   AS passed_count,
    AVG(f.score)                                                           AS avg_score,
    AVG(f.time_spent_minutes / 60.0)                                       AS avg_time_spent_hours,
    SUM(CASE WHEN f.status = 'Completed' THEN 1 ELSE 0 END)::FLOAT
    / NULLIF(COUNT(f.training_progress_key), 0)                        AS completion_rate,
    SUM(CASE WHEN f.status = 'Completed' AND f.passed THEN 1 ELSE 0 END)::FLOAT
    / NULLIF(SUM(CASE WHEN f.status = 'Completed' THEN 1 ELSE 0 END), 0) AS pass_rate
FROM {{ current_keys('fact_training_progress') }} AS f
LEFT JOIN {{ as_now('dim_course', 'course_key') }} AS c
    ON
        f.course_key = c.version_key
        AND c.is_current = TRUE
LEFT JOIN {{ as_now('dim_employee', 'employee_key') }} AS e
    ON
        f.employee_key = e.version_key
        AND e.is_current = TRUE
GROUP BY
    DATE_TRUNC('month', TO_DATE(TO_VARCHAR(f.enrolled_date_key), 'YYYYMMDD')),
    COALESCE(c.course_key, f.course_key),
    COALESCE(c.course_name, 'Unknown course'),
    c.course_category,
    c.duration_minutes,
    COALESCE(e.department, 'Unassigned')
