"""Reconcile figures in the models built on the trial account. Read only.

Run after ``EXECUTE DBT PROJECT ... ARGS = 'build';``, with the project
environment::

    python run_trial_check.py              # connection "trial"
    python run_trial_check.py -c <name>

Every query returns how many rows it looked at (``checked``) and how many are wrong
(``broken``). A check passes only when it looked at something and nothing is wrong.
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import argparse
import logging
import re
import sys
from pathlib import Path
from typing import Any

sys.path.insert(
    0,
    str(
        next(
            p / "tools"
            for p in Path(__file__).resolve().parents
            if (p / "tools").is_dir()
        )
    ),
)

import composite_layout as layout  # noqa: E402

LOG = logging.getLogger("trial_check")
TOOLS = next(
    p / "tools" for p in Path(__file__).resolve().parents if (p / "tools").is_dir()
)
DATABASE = "DBT_COMPOSITE_DB"
MODEL = re.compile(
    r"\{d\}\.(\w+)"
)  # a model in a query; its schema depends on its domain
FEEDS = "DBT_FEEDS_DB"

# The sample customers that are second records, each with the record it belongs beside
# and both shared IDs. `attributes` records the right answer (tools/sample_identity.py).
PAIRS = """
    WITH known AS (
        SELECT s.customer_id, s.attributes:"case"::VARCHAR AS how,
            s.attributes:"of"::VARCHAR AS of_id, i.record_key, i.unified_customer_id
        FROM {f}.reference_data.stg_dim_customer AS s
        LEFT JOIN {d}.bridge_customer_identity AS i
            ON i.customer_id = s.customer_id
            AND i.source_system = COALESCE(s.source_system, 'unknown')
        WHERE NOT COALESCE(s.is_deleted, FALSE)
            AND NOT COALESCE(s.is_test_account, FALSE))"""
LINKED = "('same_email', 'same_phone', 'typo', 'same_business')"
REVIEW = "('no_birth_date', 'shared_email', 'father_and_son')"

CHECKS: dict[str, str] = {
    "order lines have one row each and matching date and time keys": """
        SELECT COUNT(*) AS checked,
            COUNT(*) - COUNT(DISTINCT order_id, order_line_number)
            + COUNT_IF(date_key IS DISTINCT FROM
                TO_NUMBER(TO_CHAR(order_timestamp, 'YYYYMMDD'))) AS broken
        FROM {d}.fact_order""",
    "order time keys find the right hour": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(t.hour_24 IS DISTINCT FROM HOUR(f.order_timestamp)) AS broken
        FROM {d}.fact_order AS f
        LEFT JOIN {d}.dim_time AS t ON t.time_key = f.time_key""",
    "orders use the customer version of the day": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(c.customer_key IS NULL OR (f.customer_key <> '-1' AND (
                f.customer_id <> c.customer_id
                OR f.order_timestamp < c.effective_from
                OR f.order_timestamp >= c.effective_to))) AS broken
        FROM {d}.fact_order AS f
        LEFT JOIN {d}.dim_customer AS c ON c.customer_key = f.customer_key""",
    "orders use the product version of the day": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(p.product_key IS NULL OR (f.product_key <> '-1' AND (
                f.product_id <> p.product_id
                OR f.order_timestamp < p.effective_from
                OR f.order_timestamp >= p.effective_to))) AS broken
        FROM {d}.fact_order AS f
        LEFT JOIN {d}.dim_product AS p ON p.product_key = f.product_key""",
    "order totals are their lines": """
        SELECT COUNT(*) AS checked, COUNT_IF(ABS(lines - header) > 0.05) AS broken
        FROM (
            SELECT order_id, SUM(line_total_amount) AS lines,
                MAX(order_total_amount) AS header
            FROM {d}.fact_order WHERE NOT COALESCE(is_deleted, FALSE)
            GROUP BY order_id)""",
    "returns find their order line": """
        SELECT COUNT(*) AS checked, COUNT_IF(o.order_line_key IS NULL) AS broken
        FROM {d}.fact_order_return AS r
        LEFT JOIN {d}.fact_order AS o ON o.order_line_key = r.order_line_key""",
    "daily location sales add up to the orders": """
        SELECT r.line_count AS checked,
            ABS(r.line_count - f.line_count) + ABS(r.units - f.units)
            + IFF(ABS(r.sales - f.sales) > 0.05, 1, 0) AS broken
        FROM (
            SELECT SUM(order_line_count) AS line_count, SUM(units_sold) AS units,
                SUM(gross_sales_amount) AS sales
            FROM {d}.dt_daily_location_sales) AS r
        CROSS JOIN (
            SELECT COUNT(*) AS line_count, SUM(quantity) AS units,
                SUM((o.line_total_amount - COALESCE(o.line_tax_amount, 0))
                    * IFF(o.currency_code = 'USD', 1, fx.exchange_rate)) AS sales
            FROM {d}.fact_order AS o
            LEFT JOIN {d}.fact_fx_rate_daily AS fx
                ON fx.from_currency_code = o.currency_code AND fx.to_currency_code = 'USD'
                AND fx.rate_type = 'Average' AND fx.rate_date = o.order_timestamp::DATE
            WHERE NOT COALESCE(o.is_deleted, FALSE)
                AND NOT COALESCE(o.is_cancelled, FALSE)
                AND COALESCE(o.order_status, '') <> 'Cancelled') AS f""",
    "every order in another currency has a rate to convert it": """
        SELECT COUNT(*) AS checked, COUNT_IF(fx.exchange_rate IS NULL) AS broken
        FROM {d}.fact_order AS o
        LEFT JOIN {d}.fact_fx_rate_daily AS fx
            ON fx.from_currency_code = o.currency_code AND fx.to_currency_code = 'USD'
            AND fx.rate_type = 'Average' AND fx.rate_date = o.order_timestamp::DATE
        WHERE o.currency_code <> 'USD' AND NOT COALESCE(o.is_deleted, FALSE)""",
    "order to cash has every order once, dates in order": """
        SELECT COUNT(*) AS checked,
            ABS(COUNT(*) - (SELECT COUNT(DISTINCT order_id) FROM {d}.fact_order
                WHERE NOT COALESCE(is_deleted, FALSE)))
            + COUNT_IF(days_order_to_ship < 0)
            + COUNT_IF(days_invoice_to_cash < 0) AS broken
        FROM {d}.fact_order_to_cash_cycle""",
    "purchase match status agrees with the quantities": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(match_status = 'Received, not billed' AND received_quantity <= 0)
            + COUNT_IF(match_status = 'Rejected' AND received_quantity > 0)
            AS broken
        FROM {d}.fact_purchase_order_match""",
    "stock balance: opening plus movements is closing": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(ABS(closing_quantity - (opening_quantity + quantity_in
                - quantity_out + adjustment_quantity)) > 0.01) AS broken
        FROM {d}.fact_inventory_balance_monthly""",
    "stock balance: each month opens where the last closed": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(ABS(opening_quantity - previous) > 0.01) AS broken
        FROM (
            SELECT opening_quantity, LAG(closing_quantity) OVER (
                PARTITION BY product_key, location_key, legal_entity_key
                ORDER BY month_start_date) AS previous
            FROM {d}.fact_inventory_balance_monthly)""",
    "stock balance agrees with the movements": """
        SELECT b.items AS checked,
            IFF(ABS(b.closing - t.moved) > 0.01, 1, 0) AS broken
        FROM (
            SELECT COUNT(*) AS items, SUM(closing_quantity) AS closing
            FROM (
                SELECT closing_quantity FROM {d}.fact_inventory_balance_monthly
                QUALIFY ROW_NUMBER() OVER (
                    PARTITION BY product_key, location_key, legal_entity_key
                    ORDER BY month_start_date DESC) = 1)) AS b
        CROSS JOIN (
            SELECT SUM(quantity) AS moved FROM {d}.fact_inventory_transaction
            WHERE transaction_timestamp
                < DATEADD('month', 1, DATE_TRUNC('month', CURRENT_DATE()))) AS t""",
    "journals balance": """
        SELECT COUNT(*) AS checked, COUNT_IF(ABS(debits - credits) > 0.01) AS broken
        FROM (
            SELECT journal_entry_id, SUM(debit_amount) AS debits,
                SUM(credit_amount) AS credits
            FROM {d}.fact_general_ledger GROUP BY journal_entry_id)""",
    "ledger net amount is debit less credit": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(net_amount IS NULL OR ABS(net_amount
                - (COALESCE(debit_amount, 0) - COALESCE(credit_amount, 0))) > 0.02)
            AS broken
        FROM {d}.fact_general_ledger""",
    "headcount rows add up": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(opening_headcount + starters + transfers_in - leavers
                - transfers_out <> closing_headcount) AS broken
        FROM {d}.fact_headcount_monthly""",
    "headcount: each month opens where the last closed": """
        SELECT COUNT(*) AS checked, COUNT_IF(opening_headcount <> previous) AS broken
        FROM (
            SELECT opening_headcount, COALESCE(LAG(closing_headcount) OVER (
                PARTITION BY department ORDER BY month_start_date), 0) AS previous
            FROM {d}.fact_headcount_monthly)""",
    "headcount of the latest month is the employees still employed": """
        SELECT h.closing AS checked, ABS(h.closing - e.employed) AS broken
        FROM (
            SELECT SUM(closing_headcount) AS closing FROM {d}.fact_headcount_monthly
            WHERE month_start_date = (
                SELECT MAX(month_start_date) FROM {d}.fact_headcount_monthly)) AS h
        CROSS JOIN (
            SELECT COUNT(*) AS employed FROM {d}.dim_employee
            WHERE is_current AND NOT is_deleted AND employee_key <> '-1'
                AND hire_date IS NOT NULL
                AND (termination_date IS NULL
                    OR termination_date > CURRENT_DATE())) AS e""",
    "quota attainment matches the won deals": """
        WITH direct AS (
            SELECT q.sales_quota_key, COUNT(o.opportunity_id) AS deals,
                COALESCE(SUM(IFF(o.currency_code = q.currency_code, o.amount,
                    o.amount_reporting_currency)), 0) AS won
            FROM {d}.fact_sales_quota AS q
            LEFT JOIN {d}.dim_opportunity AS o
                ON o.is_current AND o.is_won AND o.owner_id = q.owner_id
                AND o.closed_date BETWEEN q.quota_period_start_date
                    AND q.quota_period_end_date
            GROUP BY q.sales_quota_key)
        SELECT COUNT(*) AS checked,
            COUNT_IF(f.sales_quota_key IS NULL OR f.won_deal_count <> d.deals
                OR ABS(f.won_amount - d.won) > 0.01) AS broken
        FROM direct AS d
        LEFT JOIN {d}.fact_quota_attainment AS f
            ON f.sales_quota_key = d.sales_quota_key""",
    "recurring revenue movements have the right sign": """
        SELECT COUNT(*) AS checked,
            COUNT_IF((movement_type IN ('new', 'expansion', 'reactivation')
                    AND mrr_amount < 0)
                OR (movement_type IN ('churn', 'contraction') AND mrr_amount > 0))
            AS broken
        FROM {d}.fact_subscription_mrr_movement""",
    "recurring revenue rows add up": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(ABS(opening_mrr + new_mrr + expansion_mrr + contraction_mrr
                + churned_mrr + reactivation_mrr + other_mrr - closing_mrr) > 0.01)
            AS broken
        FROM {d}.fact_revenue_retention_monthly""",
    "latest recurring revenue is that of the subscriptions": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(s.mrr IS NULL OR ABS(r.closing_mrr - s.mrr) > 0.01) AS broken
        FROM (
            SELECT currency, closing_mrr FROM {d}.fact_revenue_retention_monthly
            QUALIFY ROW_NUMBER() OVER (
                PARTITION BY currency ORDER BY month_start_date DESC) = 1) AS r
        LEFT JOIN (
            SELECT currency, SUM(mrr) AS mrr FROM {d}.dim_subscription
            WHERE is_current AND subscription_key <> '-1' GROUP BY currency) AS s
            ON s.currency = r.currency""",
    "deleted order lines are kept and flagged": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(f.order_line_key IS NULL OR NOT COALESCE(f.is_deleted, FALSE))
            AS broken
        FROM {f}.orders.stg_fact_order AS s
        LEFT JOIN {d}.fact_order AS f
            ON f.order_id = s.order_id AND f.order_line_number = s.order_line_number
        WHERE s.is_deleted""",
    "deleted customers have a flagged current version": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(c.customer_key IS NULL OR NOT c.is_deleted) AS broken
        FROM {f}.reference_data.stg_dim_customer AS s
        LEFT JOIN {d}.dim_customer AS c
            ON c.customer_id = s.customer_id AND c.is_current
        WHERE s.is_deleted""",
    "deleted products have a flagged current version": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(p.product_key IS NULL OR NOT p.is_deleted) AS broken
        FROM {f}.products.stg_dim_product AS s
        LEFT JOIN {d}.dim_product AS p
            ON p.product_id = s.product_id AND p.is_current
        WHERE s.is_deleted""",
    "fulfilment rate is between none and all of the orders": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(fulfilled_within_24h_rate < 0 OR fulfilled_within_24h_rate > 1
                OR cancelled_orders > total_orders) AS broken
        FROM {d}.dt_fulfillment_performance""",
    "records of one customer share an ID": PAIRS
    + f"""
        SELECT COUNT(*) AS checked,
            COUNT_IF(a.unified_customer_id IS DISTINCT FROM b.unified_customer_id)
            AS broken
        FROM known AS a
        INNER JOIN known AS b ON b.customer_id = a.of_id
        WHERE a.how IN {LINKED}""",
    "doubtful records wait for a person": PAIRS
    + f"""
        SELECT COUNT(*) AS checked,
            COUNT_IF(a.unified_customer_id = b.unified_customer_id
                OR m.customer_match_key IS NULL) AS broken
        FROM known AS a
        INNER JOIN known AS b ON b.customer_id = a.of_id
        LEFT JOIN {{d}}.bridge_customer_match AS m
            ON m.match_action = 'review'
            AND m.left_record_key = LEAST(a.record_key, b.record_key)
            AND m.right_record_key = GREATEST(a.record_key, b.record_key)
        WHERE a.how IN {REVIEW}""",
    "no two customers share an ID": PAIRS
    + f"""
        SELECT COUNT(*) AS checked, COUNT_IF(customers > 1) AS broken
        FROM (
            SELECT unified_customer_id,
                COUNT(DISTINCT IFF(how IN {LINKED}, of_id, customer_id)) AS customers
            FROM known GROUP BY unified_customer_id)""",
    "email sends are the messages in the feed": """
        SELECT SUM(sends) AS checked,
            ABS(SUM(sends) - (
                SELECT COUNT(DISTINCT message_id, profile_id, source_system)
                FROM {f}.email_marketing.stg_fact_email_send
                WHERE campaign_id IS NOT NULL))
            + COUNT_IF(opens < unique_opens OR clicks < unique_clicks
                OR unique_opens > deliveries OR deliveries + bounces > sends) AS broken
        FROM {d}.fact_email_campaign_daily""",
    "attributed and unattributed revenue add up to all revenue": """
        SELECT COUNT(*) AS checked,
            IFF(ABS(SUM(attributed_revenue + unattributed_revenue) - (
                SELECT SUM(line_total_amount - COALESCE(line_tax_amount, 0)) FROM {d}.fact_order
                WHERE NOT COALESCE(is_cancelled, FALSE)
                    AND COALESCE(order_status, '') <> 'Cancelled'
                    AND NOT COALESCE(is_deleted, FALSE))) < 0.01, 0, 1) AS broken
        FROM {d}.vw_attribution_by_month""",
    "attributed orders have a click in the window": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(last_clicked_at > ordered_at
                OR last_clicked_at < DATEADD('day', -7, ordered_at)
                OR first_clicked_at > last_clicked_at) AS broken
        FROM {d}.vw_order_attribution WHERE attribution_status = 'campaign_click'""",
    "visits joined before sign-in belong to the browser's customer": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(NOT EXISTS_SIGNED_IN) AS broken
        FROM (
            SELECT j.session_id, COUNT(s.session_id) > 0 AS exists_signed_in
            FROM {d}.vw_session_customer AS j
            LEFT JOIN {d}.vw_session_customer AS s
                ON s.user_pseudo_id = j.user_pseudo_id AND s.link_method = 'signed_in'
                AND s.unified_customer_id = j.unified_customer_id
                AND s.session_start_timestamp > j.session_start_timestamp
            WHERE j.link_method = 'same_browser_with_consent'
            GROUP BY j.session_id, j.web_property_id)""",
    "payments by currency add up to all payments": """
        SELECT COUNT(*) AS checked,
            IFF(ABS(SUM(total_revenue) - (
                SELECT SUM(payment_amount) FROM {d}.fact_payment
                WHERE NOT COALESCE(is_deleted, FALSE))) < 0.01, 0, 1) AS broken
        FROM {d}.dt_revenue_daily""",
    "gateway metrics keep every dispute": """
        SELECT COUNT(*) AS checked,
            ABS(SUM(dispute_count) - (
                SELECT COUNT(*) FROM {d}.fact_payment_dispute
                WHERE NOT COALESCE(is_deleted, FALSE))) AS broken
        FROM {d}.dt_payment_gateway_metrics""",
    "disputes are won by outcome and take time to resolve": """
        SELECT SUM(dispute_count) AS checked,
            ABS(SUM(won_count) - (
                SELECT COUNT(*) FROM {d}.fact_payment_dispute
                WHERE LOWER(dispute_status) = 'won' AND NOT COALESCE(is_deleted, FALSE)))
            + IFF(MAX(avg_days_to_resolve) > 0, 0, 1) AS broken
        FROM {d}.dt_chargeback_summary""",
    "every actual balance is in the finance forecast once": """
        SELECT COUNT(*) AS checked,
            IFF(ABS(SUM(actual_amount) - (
                SELECT SUM(period_net) FROM {d}.fact_gl_period_balance
                WHERE scenario = 'Actual' AND NOT COALESCE(is_deleted, FALSE))) < 0.01, 0, 1)
                AS broken
        FROM {d}.vw_finance_forecast_period""",
    "the year's outturn is actual to date plus the forecast": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(ABS(actual_to_date + forecast_remaining - outturn_amount) >= 0.01) AS broken
        FROM {d}.vw_finance_outturn""",
    "the cash weeks hold every open invoice and bill once": """
        SELECT COUNT(*) AS checked,
            IFF(ABS(SUM(expected_receipts) - (
                SELECT SUM(amount_due) FROM (
                    SELECT amount_due, is_written_off FROM {d}.fact_ar_invoice
                    WHERE NOT COALESCE(is_deleted, FALSE)
                    QUALIFY ROW_NUMBER() OVER (
                        PARTITION BY legal_entity_id, invoice_id ORDER BY line_number) = 1)
                WHERE NOT COALESCE(is_written_off, FALSE))) < 0.01, 0, 1)
            + IFF(ABS(SUM(expected_payments) - (
                SELECT SUM(amount_due) FROM (
                    SELECT amount_due FROM {d}.fact_ap_bill
                    WHERE NOT COALESCE(is_deleted, FALSE)
                    QUALIFY ROW_NUMBER() OVER (
                        PARTITION BY legal_entity_id, bill_id ORDER BY line_number) = 1))) < 0.01, 0, 1) AS broken
        FROM {d}.vw_cash_forecast""",
    "this month's recurring revenue is the live subscriptions'": """
        SELECT SUM(subscriptions) AS checked,
            IFF(ABS(SUM(contracted_recurring_revenue) - (
                SELECT SUM(mrr) FROM {d}.dim_subscription
                WHERE is_current AND NOT COALESCE(is_deleted, FALSE)
                    AND LOWER(status) IN ('active', 'past_due')
                    AND (COALESCE(cancel_at,
                            IFF(cancel_at_period_end, current_period_end, NULL)) IS NULL
                        OR CAST(COALESCE(cancel_at, current_period_end) AS DATE)
                            >= DATE_TRUNC('month', CURRENT_DATE())))) < 0.01, 0, 1) AS broken
        FROM {d}.vw_revenue_forecast
        WHERE month_start = DATE_TRUNC('month', CURRENT_DATE())""",
    "forecast errors are at least as large as the bias": """
        SELECT COUNT(*) AS checked,
            COUNT_IF(absolute_error < ABS(bias) - 0.01 OR forecasts < 1) AS broken
        FROM {d}.vw_finance_forecast_accuracy""",
    "payment volume is successful sales and captures": """
        SELECT SUM(payment_count) AS checked,
            IFF(ABS(SUM(total_volume) - (
                SELECT SUM(transaction_amount) FROM {d}.fact_payment_transaction
                WHERE (is_sale OR is_capture) AND is_success
                    AND NOT COALESCE(is_deleted, FALSE))) < 0.01, 0, 1) AS broken
        FROM {d}.dt_payment_gateway_metrics""",
    "today's saved revenue forecast is the one reported": """
        SELECT COUNT(*) AS checked, COUNT_IF(s.amount IS DISTINCT FROM
            r.contracted_recurring_revenue) AS broken
        FROM {d}.vw_revenue_forecast AS r
        LEFT JOIN {d}.snap_forecast AS s
            ON s.target_month = r.month_start AND s.currency_code = r.currency_code
            AND s.forecast_kind = 'recurring revenue' AND s.forecast_date = CURRENT_DATE()""",
    "paid media spend in each currency is the fact's": """
        WITH direct AS (
            SELECT COALESCE(a.currency, '?') AS currency, SUM(f.spend) AS spend
            FROM {d}.fact_ad_performance_daily__paid_media AS f
            -- the account's currency today, as the reports take it
            LEFT JOIN {d}.dim_ad_account__paid_media AS held
                ON held.account_key = f.account_key
            LEFT JOIN {d}.dim_ad_account__paid_media AS a
                ON a.account_durable_key = held.account_durable_key AND a.is_current
            WHERE NOT COALESCE(f.is_deleted, FALSE)
            GROUP BY 1),
        reported AS (
            SELECT COALESCE(currency, '?') AS currency, SUM(spend) AS spend
            FROM {d}.vw_paid_media_platform_summary GROUP BY 1)
        SELECT COUNT(*) AS checked,
            COUNT_IF(d.spend IS NULL OR r.spend IS NULL
                OR ABS(d.spend - r.spend) > 0.01)
            + IFF(COUNT(*) > 1, 0, 1) AS broken
        FROM direct AS d
        FULL OUTER JOIN reported AS r ON r.currency = d.currency""",
    "the ninety-day paid media reports agree in each currency": """
        WITH spend AS (
            SELECT 'performance' AS report, currency, SUM(spend) AS spend
            FROM {d}.dt_paid_media_performance_daily GROUP BY 1, 2
            UNION ALL
            SELECT 'campaign daily', currency, SUM(spend)
            FROM {d}.dt_paid_media_campaign_daily GROUP BY 1, 2
            UNION ALL
            SELECT 'campaign', currency, SUM(spend)
            FROM {d}.dt_campaign_performance GROUP BY 1, 2
            UNION ALL
            SELECT 'creative', currency, SUM(spend)
            FROM {d}.dt_creative_performance GROUP BY 1, 2),
        compared AS (
            SELECT currency, COUNT(*) AS reports, MAX(spend) - MIN(spend) AS apart
            FROM spend GROUP BY currency)
        SELECT COUNT(*) AS checked,
            COUNT_IF(reports <> 4 OR apart > 0.01) AS broken
        FROM compared""",
}


def models_checked() -> set[str]:
    """Every model that a query reads."""
    return {
        name for sql in CHECKS.values() for name in re.findall(r"\{d\}\.(\w+)", sql)
    }


def verdict(checked: float | None, broken: float | None) -> bool:
    """Pass only when rows were examined and none is wrong."""
    return bool(checked) and broken == 0


def placed(sql: str, schemas: dict[str, str]) -> str:
    """The query with each model given its domain's schema, and the feed database filled in."""
    named = MODEL.sub(
        lambda m: f"{DATABASE}.{schemas[m.group(1).lower()]}.{m.group(1)}", sql
    )
    return named.format(f=FEEDS)


def run(session: Any, query_error: type[Exception]) -> int:  # noqa: ANN401
    """Run every check, report each one and return how many failed."""
    failed = 0
    schemas = layout.schemas()
    for label, sql in CHECKS.items():
        try:
            row = session.query(placed(sql, schemas))[0]
        except query_error as error:
            failed += 1
            LOG.info("  FAIL  %s (%s)", label, " ".join(str(error).split())[:160])
            continue
        found = {key.lower(): value for key, value in row.items()}
        checked, broken = (
            None if found[key] is None else float(found[key])
            for key in ("checked", "broken")
        )
        passed = verdict(checked, broken)
        failed += not passed
        LOG.info(
            "  %-4s  %s (checked %s, wrong %s)",
            "ok" if passed else "FAIL",
            label,
            found["checked"],
            found["broken"],
        )
    LOG.info("%s of %s checks passed", len(CHECKS) - failed, len(CHECKS))
    return failed


def main() -> int:
    """Connect and run the checks."""
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("-c", "--connection", default="trial")
    args = parser.parse_args()
    logging.basicConfig(level=logging.WARNING, format="%(message)s")
    LOG.setLevel(logging.INFO)
    sys.path.insert(0, str(TOOLS))
    import deploy  # noqa: PLC0415 - lives in the repository's tools folder

    session = deploy.open_session(args.connection)
    return 1 if run(session, deploy.DeployError) else 0


if __name__ == "__main__":
    sys.exit(main())
