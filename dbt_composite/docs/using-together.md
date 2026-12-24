# Using the models together

Last updated: 2026-12-09 · commit db737284a

Each model is documented on its own in the [model reference](models/index.md). This page shows how they combine. The
schema names below are placeholders for your target schema.

## Which model answers which question

| You want | Start from | Join to |
| --- | --- | --- |
| Sales by customer, product, place | `fact_order` | `dim_customer`, `dim_product`, `dim_location` |
| Anything by day, week, month, fiscal year | any fact with a date | `dim_date` on the `YYYYMMDD` key |
| Anything by time of day, shift, peak hour | any fact with a time | `dim_time` on the `HHMMSS` key |
| Revenue and subscriptions | `fact_invoice`, `fact_subscription_mrr_movement` | `dim_subscription`, `dim_subscription_plan`, `dim_customer` |
| Marketing cost against orders | `fact_attribution_touchpoint`, `fact_order` | `dim_customer`, `dim_campaign` |
| Is this table safe to use today | `dq_scores` | `fact_alert` |
| What failed last night | `fact_pipeline_run`, `fact_alert` | `dbt_run_log` |
| Who uses which report | `fact_report_usage` | the reporting model names |

Use `docs/reports.md` to see which facts each of the 122 reports already reads.

## Recipe 1: a star query

A fact carries one key column per dimension, and every key finds a row, so an inner join is safe.

```sql
SELECT
    d.year_month,
    c.customer_id,
    p.product_id,
    SUM(f.quantity) AS units
FROM fact_order AS f
JOIN dim_customer AS c ON c.customer_key = f.customer_key
JOIN dim_product  AS p ON p.product_key  = f.product_key
JOIN dim_date     AS d ON d.date_key =
    CAST(TO_CHAR(f.order_timestamp, 'YYYYMMDD') AS INTEGER)
GROUP BY d.year_month, c.customer_id, p.product_id;
```

The customer and product are the **versions in force when the order happened**. Orders whose customer never arrived sit
on the unknown member (`customer_id` is null there), so totals still reconcile.

## Recipe 2: the current version instead

To report by what a customer is **now**, go through the durable key to the current version:

```sql
SELECT cur.*, SUM(f.quantity) AS units
FROM fact_order AS f
JOIN dim_customer AS v   ON v.customer_key = f.customer_key
JOIN dim_customer AS cur ON cur.customer_durable_key = v.customer_durable_key
                        AND cur.is_current
GROUP BY ALL;
```

Parent and manager columns (`manager_employee_key`, `parent_account_key`, `master_customer_key`) already hold the durable
key. Join them directly to `<entity>_durable_key` and filter `is_current`.

## Recipe 3: facts that share a dimension

Two facts answer one question when both join a conformed dimension. Aggregate each to the shared grain **first**, then
join, or the rows multiply:

```sql
WITH orders AS (
    SELECT customer_key, SUM(quantity) AS units FROM fact_order GROUP BY customer_key
),
tickets AS (
    SELECT customer_key, COUNT(*) AS tickets FROM fact_support_ticket GROUP BY customer_key
)
SELECT c.customer_id, o.units, t.tickets
FROM dim_customer AS c
LEFT JOIN orders  AS o ON o.customer_key = c.customer_key
LEFT JOIN tickets AS t ON t.customer_key = c.customer_key;
```

The two facts use version keys, so for customers whose record has changed, join on `customer_durable_key` instead (as in
recipe 2) so every version of one customer lines up.

## Recipe 4: fact to fact

Some facts link to another fact, because the target is itself a grain:

- `fact_payment` and `fact_order_return` carry `order_line_key`, which points at `fact_order`.
- `fact_ga4_event`, `fact_user_event` and `fact_attribution_touchpoint` carry `session_key`.
- `bridge_order_promotion` carries `order_line_key` and `promotion_key`: many promotions per order line.

```sql
SELECT o.order_id, SUM(r.quantity) AS returned
FROM fact_order_return AS r
JOIN fact_order AS o ON o.order_line_key = r.order_line_key
GROUP BY o.order_id;
```

## Recipe 5: trust the numbers before using them

Run the build, record the scores, then read the status before a report goes out:

```sql
SELECT table_name, table_score, table_status, waiting_for_a_record, row_change_pct
FROM dq_scores
WHERE table_status <> 'PASS'
ORDER BY table_score;
```

`waiting_for_a_record` counts facts still pointing at the unknown member. They resolve themselves when the dimension
record arrives; a count that does not fall means the dimension feed is missing records. See
[data-quality.md](data-quality.md).

## Recipe 6: what failed, and was it fixed

```sql
SELECT alert_type, severity, alert_message, status, record_created_timestamp
FROM fact_alert
WHERE status = 'Open'
ORDER BY record_created_timestamp DESC;
```

Alerts come from the run log (failed models and tests) and from data quality scores. Pair this with
`fact_pipeline_run` to see duration and row counts for the run that failed:

```sql
SELECT a.alert_message, p.start_timestamp, p.end_timestamp, p.rows_processed
FROM fact_alert AS a
JOIN fact_pipeline_run AS p ON p.pipeline_run_key = a.related_pipeline_run_key;
```

## Recipe 7: how a change flows through

Adding a column to a feed, end to end:

1. Add the column to the feed in `sources.yml` and to the integration that loads it.
2. Staging and history models pick it up: Type 2 dimensions need `dbt run --select stg_x ods_x dim_x` and the SCD2
   materialisation handles the new column. Facts and Type 1 dimensions use `on_schema_change: append_new_columns`.
3. If the column is a key into another dimension, add a link to the model call so the fact carries the key.
4. Add it to `meta.dq` if it must be filled or has a valid range.
5. Run `python generate_docs.py` so the model reference follows, then the check scripts in
   [operations.md](operations.md).

## Recipe 8: build only part of it

```bash
# one domain plus what it links to
dbt build --vars '{domains: [orders, customer, reference_data], reporting: false}'

# one model and everything it feeds
dbt build --select dim_customer+
```

Links into a domain you left out resolve to `-1` and show up as `waiting_for_a_record` in `dq_scores`, which is how you
see what a partial build is missing.

## How the pieces depend on each other

See the [data flow](diagrams/data-flow.png) and [link resolution](diagrams/link-resolution.png) diagrams in
[architecture.md](architecture.md), and the [metadata flow](diagrams/metadata-flow.png) in [metadata.md](metadata.md).

Build order is handled by dbt. Run `dbt build` and then `dbt run-operation record_dq_metrics`; the run log is filled
by the hook, and the metadata facts read it on the following run.
