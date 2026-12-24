-- From sql_scripts/30_MODELS_DB/RECRUITING/V039__views_wave1/V01651__VW_RECRUITER_SCORECARD.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized='view'
) }}

-- A recruiter's last 30 days. Applications are those received in the window; hires, rejections and
-- offers are what happened in the window, whenever the application came in; the open pipeline is
-- everything still open. The hire rate is out of the applications that ended in a hire or a rejection
-- in the window. Rates are empty, not zero, when there is nothing to divide.
WITH date_window AS (
    SELECT DATEADD('day', -30, CURRENT_DATE()) AS window_start
),

app_metrics AS (
    SELECT
        fa.recruiter_id,
        fa.source_system,
        SUM(CASE WHEN fa.applied_at >= dw.window_start THEN 1 ELSE 0 END)   AS applications_managed,
        SUM(CASE WHEN fa.hired_at >= dw.window_start THEN 1 ELSE 0 END)     AS hires,
        SUM(CASE WHEN fa.rejected_at >= dw.window_start THEN 1 ELSE 0 END)  AS rejections,
        SUM(CASE WHEN fa.is_active = TRUE THEN 1 ELSE 0 END)                AS active_pipeline,
        AVG(CASE WHEN fa.hired_at >= dw.window_start THEN fa.days_to_hire END)  AS avg_days_to_hire,
        AVG(CASE WHEN fa.offer_at >= dw.window_start THEN fa.days_to_offer END) AS avg_days_to_offer
    FROM {{ live('fact_application') }}  AS fa, date_window AS dw
    WHERE fa.recruiter_id IS NOT NULL
    GROUP BY 1, 2
),

interview_metrics AS (
    SELECT
        fa.recruiter_id,
        fi.source_system,
        COUNT(fi.interview_key)                                 AS interviews_conducted,
        SUM(CASE WHEN fi.scorecard_submitted = TRUE THEN 1 ELSE 0 END) AS scorecards_submitted,
        SUM(CASE
            WHEN fi.scorecard_submitted = TRUE AND fi.is_positive_recommendation = TRUE
                THEN 1
            ELSE 0
        END)                             AS positive_scorecards
    FROM {{ live('fact_interview') }}    AS fi
    INNER JOIN {{ live('fact_application') }}  AS fa
        ON
            fa.application_key = fi.application_key
            AND fa.source_system = fi.source_system, date_window AS dw
    WHERE
        fi.scheduled_at >= dw.window_start
        AND fa.recruiter_id IS NOT NULL
    GROUP BY 1, 2
)

SELECT
    am.recruiter_id,
    am.source_system,
    am.applications_managed,
    am.hires,
    am.rejections,
    am.active_pipeline,
    am.hires / NULLIF(am.hires + am.rejections, 0) * 100    AS hire_rate_pct,
    am.avg_days_to_hire,
    am.avg_days_to_offer,
    COALESCE(im.interviews_conducted, 0)            AS interviews_coordinated,
    COALESCE(im.scorecards_submitted, 0)            AS scorecards_submitted,
    COALESCE(im.scorecards_submitted, 0) / NULLIF(im.interviews_conducted, 0) * 100 AS scorecard_submission_rate_pct,
    im.positive_scorecards / NULLIF(im.scorecards_submitted, 0) * 100               AS positive_recommendation_pct,
    CURRENT_DATE()                                  AS scorecard_as_of_date
FROM app_metrics        AS am
LEFT JOIN interview_metrics AS im
    ON
        am.recruiter_id = im.recruiter_id
        AND am.source_system = im.source_system
