-- The windows a forecast is read over, as of one date (var forecast_as_of_date, today when unset).
-- Actuals run to the day before; the forecast starts on the as-of date. Weeks start on Monday
-- (ISO 8601); quarters and years are fiscal (var fiscal_year_start_month); a fiscal year is named
-- after the calendar year it ends in. end_date is the last day inside the window.
{{ config(enabled=var('reporting', true), materialized='view') }}

WITH anchor AS (
    {{ forecast_anchor() }}
),

windows AS (
    {%- set next_day = dbt.dateadd('day', 1, 'as_of_date') %}
    {%- for days in [30, 60, 90] %}
        SELECT
            'NEXT_{{ days }}_DAYS' AS window_code,
            'Next {{ days }} days' AS window_name,
            'days' AS window_type,
            as_of_date AS start_date,
            {{ day_of(dbt.dateadd('day', days - 1, 'as_of_date')) }} AS end_date
        FROM anchor
        UNION ALL
    {%- endfor %}
    SELECT
        'ROLLING_13_WEEKS',
        'Rolling 13 weeks (cash)',
        'weeks',
        week_start,
        {{ day_of(dbt.dateadd('day', 90, 'week_start')) }}
    FROM anchor
    {%- for code, name, kind, anchor_date, offset, months in [
        ('CURRENT_MONTH', 'This month', 'month', 'month_start', 0, 1),
        ('NEXT_MONTH', 'Next month', 'month', 'month_start', 1, 1),
        ('CURRENT_QUARTER', 'This fiscal quarter', 'quarter', 'quarter_start', 0, 3),
        ('NEXT_QUARTER', 'Next fiscal quarter', 'quarter', 'quarter_start', 3, 3),
        ('CURRENT_FISCAL_YEAR', 'This fiscal year', 'year', 'year_start', 0, 12),
        ('NEXT_FISCAL_YEAR', 'Next fiscal year', 'year', 'year_start', 12, 12),
        ('ROLLING_12_MONTHS', 'Rolling 12 months', 'months', 'month_start', 0, 12),
        ('ROLLING_18_MONTHS', 'Rolling 18 months', 'months', 'month_start', 0, 18),
        ('TRAILING_3_MONTHS', 'Last 3 full months (run rate)', 'history', 'month_start', -3, 3),
        ('TRAILING_12_MONTHS', 'Last 12 full months', 'history', 'month_start', -12, 12)] %}
        UNION ALL
        SELECT
            '{{ code }}',
            '{{ name }}',
            '{{ kind }}',
            {{ day_of(dbt.dateadd('month', offset, anchor_date)) }},
            {{ day_of(dbt.dateadd('day', -1, dbt.dateadd('month', offset + months, anchor_date))) }}
        FROM anchor
    {%- endfor %}
)

SELECT
    w.window_code,
    w.window_name,
    w.window_type,
    a.as_of_date,
    w.start_date,
    w.end_date,
    w.end_date - w.start_date + 1 AS days,
    -- days already actual, and days still to forecast
    GREATEST(0, LEAST(a.as_of_date - w.start_date, w.end_date - w.start_date + 1)) AS actual_days,
    w.end_date - w.start_date + 1
    - GREATEST(0, LEAST(a.as_of_date - w.start_date, w.end_date - w.start_date + 1)) AS forecast_days,
    YEAR({{ dbt.dateadd('month', 11, 'a.year_start') }}) AS fiscal_year
FROM windows AS w
CROSS JOIN anchor AS a
