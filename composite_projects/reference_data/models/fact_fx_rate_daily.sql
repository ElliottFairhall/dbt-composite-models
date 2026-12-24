{{ config(materialized='table') }}

-- One exchange rate per day, currency pair and rate type, for converting amounts to the reporting currency. A rate
-- holds until the next one arrives (weekends and holidays carry forward), the last one for two years ahead so that
-- budgets and forecasts convert. A pair loaded one way is also given the other way (1 / rate). It sits in
-- reference_data so that every domain can convert money, not only the reports.

WITH loaded AS (
    SELECT
        r.from_currency_code,
        r.to_currency_code,
        r.rate_type,
        r.rate_date,
        r.exchange_rate,
        1 AS is_loaded
    FROM {{ current_keys('fact_exchange_rate') }} AS r
    WHERE r.exchange_rate > 0
    UNION ALL
    SELECT
        r.to_currency_code,
        r.from_currency_code,
        r.rate_type,
        r.rate_date,
        1 / r.exchange_rate,
        0 AS is_loaded
    FROM {{ current_keys('fact_exchange_rate') }} AS r
    WHERE r.exchange_rate > 0
),

rates AS (
    SELECT
        l.from_currency_code,
        l.to_currency_code,
        l.rate_type,
        l.rate_date,
        l.exchange_rate,
        l.is_loaded
    FROM loaded AS l
    WHERE l.from_currency_code <> l.to_currency_code
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY l.from_currency_code, l.to_currency_code, l.rate_type, l.rate_date
        ORDER BY l.is_loaded DESC
    ) = 1
),

spans AS (
    SELECT
        r.from_currency_code,
        r.to_currency_code,
        r.rate_type,
        r.exchange_rate,
        r.is_loaded,
        r.rate_date AS valid_from,
        COALESCE(
            LEAD(r.rate_date) OVER (
                PARTITION BY r.from_currency_code, r.to_currency_code, r.rate_type ORDER BY r.rate_date
            ),
            {{ dbt.dateadd('year', 2, 'current_date') }}
        ) AS valid_to
    FROM rates AS r
)

SELECT
    {{ grain_key(['d.full_date', 's.from_currency_code', 's.to_currency_code', 's.rate_type']) }} AS fx_rate_key,
    d.full_date                                AS rate_date,
    d.date_key                                 AS rate_date_key,
    s.from_currency_code,
    s.to_currency_code,
    s.rate_type,
    s.exchange_rate,
    s.valid_from                               AS rate_published_date,
    {{ dbt.datediff('s.valid_from', 'd.full_date', 'day') }} AS days_carried_forward,
    s.is_loaded = 0                            AS is_inverted
FROM spans AS s
INNER JOIN {{ ref('dim_date') }} AS d
    ON
        d.full_date >= s.valid_from
        AND d.full_date < s.valid_to
