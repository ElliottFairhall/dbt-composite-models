-- The columns of a rolling forecast: 13 weekly periods for cash, 18 monthly periods for planning
-- (the first 12 are the 12-month view), and this fiscal year's months, so a year reads as actual
-- months plus forecast months (3+9, 6+6). Same dates and conventions as vw_forecast_window.
{{ config(enabled=var('reporting', true), materialized='view') }}

WITH anchor AS (
    {{ forecast_anchor() }}
),

numbers AS (
    {{ dbt_utils.generate_series(18) }}
),

periods AS (
    SELECT
        'CASH_13_WEEKS' AS series_code,
        n.generated_number AS period_number,
        'week' AS period_type,
        {{ day_of(dbt.dateadd('day', '(n.generated_number - 1) * 7', 'a.week_start')) }} AS start_date,
        {{ day_of(dbt.dateadd('day', '(n.generated_number - 1) * 7 + 6', 'a.week_start')) }} AS end_date,
        a.as_of_date
    FROM anchor AS a
    CROSS JOIN numbers AS n
    WHERE n.generated_number <= 13
    {%- for code, anchor_date, count in [('ROLLING_MONTHS', 'month_start', 18), ('FISCAL_YEAR', 'year_start', 12)] %}
        UNION ALL
        SELECT
            '{{ code }}',
            n.generated_number,
            'month',
            {{ day_of(dbt.dateadd('month', 'n.generated_number - 1', 'a.' ~ anchor_date)) }},
            {{ day_of(dbt.dateadd('day', -1, dbt.dateadd('month', 'n.generated_number', 'a.' ~ anchor_date))) }},
            a.as_of_date
        FROM anchor AS a
        CROSS JOIN numbers AS n
        WHERE n.generated_number <= {{ count }}
    {%- endfor %}
)

SELECT
    series_code,
    period_number,
    period_type,
    start_date,
    end_date,
    as_of_date,
    CASE
        WHEN end_date < as_of_date THEN 'actual'
        WHEN start_date >= as_of_date THEN 'forecast'
        ELSE 'part actual'
    END AS period_status
FROM periods
