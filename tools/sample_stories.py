"""Make the sample rows that have to agree with each other, agree.

Columns are otherwise drawn one at a time, which leaves headcount, quota
attainment, recurring revenue, order amounts and email engagement with nothing
to check them against. Each story below rewrites the columns of one feed. Keys
stay unique and links keep pointing at things that exist.
"""

from __future__ import annotations

import random
import zlib
from collections.abc import Callable
from datetime import date, datetime, timedelta

import sample_attribution
import sample_identity
import sample_payments
import sample_periods
import sample_values

Rows = list[dict[str, object]]
Story = Callable[[Rows, datetime, random.Random], None]
REPS = 10
SUBSCRIPTIONS = 300
TO_USD = {"GBP": 1.3, "USD": 1.0, "EUR": 1.1}
DEPARTMENTS = ["Sales", "Operations", "Finance", "Kitchen", "Marketing", "Support"]
# Rows each story needs: quarterly value and count quotas for every sales rep.
SIZES = {
    "stg_dim_opportunity": 400,
    "stg_fact_sales_quota": REPS * 4 * 2,
    "stg_dim_subscription": SUBSCRIPTIONS,
    "stg_fact_subscription_event": SUBSCRIPTIONS * 5,
}


def rep(number: int) -> str:
    """The employee id of a sales rep."""
    return sample_values.identity("employee_id", number % REPS)


def employees(rows: Rows, now: datetime, rng: random.Random) -> None:
    """A few departments, hires over five years, and about one in five leaving."""
    for number, row in enumerate(rows):
        hired = now - timedelta(days=rng.randrange(90, 5 * 365))
        leaves = number >= REPS and rng.random() < 0.2
        if number < REPS:
            hired = now - timedelta(days=rng.randrange(3 * 365, 5 * 365))
        stayed = rng.randrange(60, max(61, (now - hired).days))
        row["hire_date"] = hired.date()
        row["termination_date"] = (
            (hired + timedelta(days=stayed)).date() if leaves else None
        )
        row["department"] = "Sales" if number < REPS else rng.choice(DEPARTMENTS)


def opportunities(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Deals owned by the reps, in three currencies with their value in US dollars."""
    year_start = datetime(now.year, 1, 1)
    for number, row in enumerate(rows):
        closed_at = year_start + timedelta(days=rng.randrange((now - year_start).days))
        closed = rng.random() < 0.7
        won = closed and rng.random() < 0.55
        amount = rng.randrange(4, 60) * 500
        currency = sample_values.CURRENCIES[number % 3]
        row.update(
            owner_id=rep(number),
            currency_code=currency,
            amount_reporting_currency=round(amount * TO_USD[currency], 2),
            amount=amount,
            is_closed=closed,
            is_won=won,
            probability_pct=100 if won else 0 if closed else 40,
            expected_revenue=amount if won else 0 if closed else amount * 0.4,
            created_date=(closed_at - timedelta(days=rng.randrange(10, 90))).date(),
            # an open deal is expected to close in the months ahead
            close_date=closed_at.date()
            if closed
            else (now + timedelta(days=1 + number % 300)).date(),
            closed_date=closed_at.date() if closed else None,
        )


def quotas(rows: Rows, now: datetime, rng: random.Random) -> None:
    """This year's quarters: a value quota and a deal-count quota per rep."""
    for number, row in enumerate(rows):
        quarter = number // REPS % 4
        by_count = number >= REPS * 4
        start = date(now.year, quarter * 3 + 1, 1)
        after = date(now.year + (quarter == 3), (quarter * 3 + 3) % 12 + 1, 1)
        row.update(
            owner_id=rep(number),
            quota_type="Deals" if by_count else "Revenue",
            currency_code="USD",
            quota_period_start_date=start,
            quota_period_end_date=after - timedelta(days=1),
            quota_period_name=f"{now.year} Q{quarter + 1}",
            quota_amount=None if by_count else rng.randrange(8, 17) * 5000,
            quota_count=rng.randint(3, 6) if by_count else None,
        )


def next_event(mrr: int, last_price: int, rng: random.Random) -> tuple[str, int]:
    """What happens to a subscription paying ``mrr`` a month."""
    if not mrr:
        return "Reactivated", last_price
    draw = rng.random()
    if draw < 0.12:
        return "Cancelled", 0
    if draw < 0.37:
        return "Changed", mrr * 3 // 2
    return "Changed", mrr * 7 // 10 if draw < 0.47 else mrr


def subscription_events(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Each subscription starts, then changes, with each event following the last."""
    state: dict[int, tuple[int, int, datetime]] = {}
    for number, row in enumerate(rows):
        which = number % SUBSCRIPTIONS
        if which not in state:
            kind, new = "Started", rng.choice([20, 50, 100, 200])
            mrr, price = 0, new
            at = now - timedelta(days=rng.randrange(400, 421))
        else:
            mrr, price, at = state[which]
            kind, new = next_event(mrr, price, rng)
            at += timedelta(days=rng.randrange(80, 100))
        state[which] = (new, new or price, at)
        row.update(
            subscription_id=sample_values.identity("subscription_id", which),
            event_type=kind,
            event_timestamp=at,
            previous_mrr=mrr,
            new_mrr=new,
            previous_status="active" if mrr else "canceled",
            new_status="active" if new else "canceled",
            currency=sample_values.CURRENCIES[which % 3],
        )


def final_mrr(as_of: datetime, seed: str) -> dict[int, int]:
    """What each subscription pays after its last event, as the events leave it."""
    rows: Rows = [{} for _ in range(SUBSCRIPTIONS * 5)]
    subscription_events(rows, as_of, random.Random(seed))  # noqa: S311
    return {n % SUBSCRIPTIONS: int(str(row["new_mrr"])) for n, row in enumerate(rows)}


def order_line(row: dict[str, object], rng: random.Random) -> None:
    """Amounts that add up: quantity x price - discount + tax, and cost below."""
    quantity = rng.randint(1, 5)
    # The same product always costs the same.
    price = 2 + zlib.crc32(str(row["product_id"]).encode()) % 5800 / 100
    gross = round(quantity * price, 2)
    discount = round(gross * 0.1, 2) if rng.random() < 0.1 else 0.0
    tax = round((gross - discount) * 0.2, 2)
    total = round(gross - discount + tax, 2)
    cost = round(quantity * round(price * 0.4, 2), 2)
    profit = round(total - cost, 2)
    margin = round(profit / total * 100, 2)
    row.update(
        quantity=quantity,
        unit_price=round(price, 2),
        line_discount_amount=discount,
        line_tax_amount=tax,
        line_total_amount=total,
        unit_cost=round(price * 0.4, 2),
        line_cost_amount=cost,
        line_profit_amount=profit,
        line_profit_margin_pct=margin,
        gross_revenue=gross,
        net_revenue=round(gross - discount, 2),
        contribution_margin=profit,
        contribution_margin_pct=margin,
    )


# Columns that describe the order, so every line of it carries the same value.
HEADER = (
    "customer_id",
    "location_id",
    "legal_entity_id",
    "membership_id",
    "currency_code",
    "order_date",
    "order_timestamp",
    "date_key",
    "time_key",
    "order_channel",
    "order_status",
)
# Most orders complete; some are still open and a few are cancelled.
ORDER_STATUSES = ["Completed"] * 17 + ["Open"] + ["Cancelled"] * 2
# Hours from order to fulfilment: most within a day, some a few days later.
FULFIL_HOURS = [1, 2, 4, 8, 20, 30, 50, 72]


def orders(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Lines that add up, and order totals equal to the sum of their lines."""
    lines: dict[object, Rows] = {}
    for row in rows:
        lines.setdefault(row["order_id"], []).append(row)
    for group in lines.values():
        head = {column: group[0][column] for column in HEADER if column in group[0]}
        head["order_status"] = status = rng.choice(ORDER_STATUSES)
        hours = rng.choice(FULFIL_HOURS)
        for row in group:
            row.update(head)
            order_line(row, rng)
        placed = group[0]["order_timestamp"]
        net = round(sum(float(str(r["net_revenue"])) for r in group), 2)
        tax = round(sum(float(str(r["line_tax_amount"])) for r in group), 2)
        for row in group:
            row.update(
                order_subtotal=net,
                order_tax_amount=tax,
                order_tip_amount=0,
                order_delivery_fee=0,
                order_service_fee=0,
                order_discount_amount=0,
                order_total_amount=round(net + tax, 2),
                ready_timestamp=placed + timedelta(minutes=20),
                pickup_timestamp=placed + timedelta(minutes=30),
                fulfilled_timestamp=(
                    placed + timedelta(hours=hours) if status == "Completed" else None
                ),
                cancelled_timestamp=(
                    placed + timedelta(hours=1) if status == "Cancelled" else None
                ),
            )


# Stock that leaves is negative; a count or adjustment may be either way.
STOCK_IN = {"Receipt", "Production Output", "Transfer In", "Customer Return"}
STOCK_OUT = {
    "Issue",
    "Sale",
    "Production Consumption",
    "Transfer Out",
    "Supplier Return",
    "Write-off",
}


def stock_movements(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Quantities and costs signed the way their movement type says."""
    for row in rows:
        kind = row["transaction_type"]
        if kind not in STOCK_IN | STOCK_OUT:
            continue
        sign = 1 if kind in STOCK_IN else -1
        for column in ("quantity", "extended_cost"):
            if row.get(column) is not None:
                row[column] = sign * abs(row[column])


def current_targets(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Most targets still apply."""
    for number, row in enumerate(rows):
        if number % 5:
            row["effective_end_date"] = (
                now + timedelta(days=rng.randrange(30, 365))
            ).date()


def low_stock(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Some products are about to run out, including on the latest day."""
    latest = sorted(rows, key=lambda r: str(r["snapshot_date"]), reverse=True)
    for number, row in enumerate(latest[:200]):
        if number % 3 == 0:
            row["days_of_supply"] = round(rng.uniform(0, 9), 1)


def email_sends(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Only delivered mail is opened, only opened mail is clicked, and counted."""
    for row in rows:
        delivered = rng.random() < 0.95
        opened = delivered and rng.random() < 0.4
        clicked = opened and rng.random() < 0.25
        clicks = rng.choice([1, 1, 1, 2, 3]) if clicked else 0
        row.update(
            is_delivered=delivered,
            is_bounced=not delivered,
            is_hard_bounce=not delivered and rng.random() < 0.3,
            is_opened=opened,
            is_clicked=clicked,
            open_count=rng.choice([1, 1, 2, 3, 5]) if opened else 0,
            click_count=clicks,
        )


def journals(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Two lines to a journal, one debit and one credit of the same amount."""
    for number, row in enumerate(rows):
        debit = number % 2 == 0
        if debit:
            paired = number + 1 < len(rows)
            amount = rng.randrange(1000, 500000) / 100 if paired else 0.0
        row.update(
            journal_entry_id=sample_values.identity("journal_entry_id", number // 2),
            line_number=1 if debit else 2,
            debit_amount=amount if debit else 0.0,
            credit_amount=0.0 if debit else amount,
            net_amount=amount if debit else -amount,
            base_currency_debit=amount if debit else 0.0,
            base_currency_credit=0.0 if debit else amount,
        )


# Columns that describe the invoice, so every line of it carries the same value.
INVOICE_HEADER = (
    "order_id",
    "invoice_date",
    "due_date",
    "customer_id",
    "location_id",
    "legal_entity_id",
    "currency_code",
    "invoice_total",
    "amount_paid",
    "amount_due",
    "payment_status",
)
# The same for a bill.
BILL_HEADER = (
    "bill_date",
    "due_date",
    "vendor_id",
    "legal_entity_id",
    "currency_code",
    "bill_total",
    "amount_paid",
    "amount_due",
    "payment_status",
)


def bills(rows: Rows, now: datetime, rng: random.Random) -> None:
    """One date and one amount due to a bill, whichever line is read."""
    heads: dict[object, dict[str, object]] = {}
    for row in rows:
        head = heads.setdefault(
            row["bill_id"],
            {column: row[column] for column in BILL_HEADER if column in row},
        )
        row.update(head)


def invoices(rows: Rows, now: datetime, rng: random.Random) -> None:
    """One order and one date to an invoice, whichever line is read."""
    heads: dict[object, dict[str, object]] = {}
    for row in rows:
        head = heads.setdefault(
            row["invoice_id"],
            {column: row[column] for column in INVOICE_HEADER if column in row},
        )
        row.update(head)


def shipments(rows: Rows, orders: Rows, now: datetime, rng: random.Random) -> None:
    """Goods leave after their order was placed, and arrive after they leave."""
    placed = {row["order_id"]: row["order_timestamp"] for row in orders}
    for row in rows:
        ordered = placed.get(row["order_id"])
        if ordered is None:
            continue
        sent = min(ordered + timedelta(hours=rng.randrange(2, 120)), now)
        arrived = sent + timedelta(hours=rng.randrange(12, 168))
        row.update(
            ship_timestamp=sent,
            delivered_timestamp=arrived if arrived <= now else None,
            promised_delivery_date=(sent + timedelta(days=5)).date(),
            requested_delivery_date=(sent + timedelta(days=5)).date(),
        )


def receipts(rows: Rows, invoices: Rows, now: datetime, rng: random.Random) -> None:
    """Money comes in on or after the date of the invoice it pays."""
    raised = {row["invoice_id"]: row["invoice_date"] for row in invoices}
    for row in rows:
        invoiced = raised.get(row["invoice_id"])
        if invoiced is None:
            continue
        paid = min(invoiced + timedelta(days=rng.randrange(0, 60)), now.date())
        paid = max(paid, invoiced)
        row.update(invoice_date=invoiced, receipt_date=paid, value_date=paid)


def exchange_rates(rows: Rows, now: datetime, rng: random.Random) -> None:
    """A dollar rate every other day for the other currencies, average and closing.

    A rate holds until the next, so two years of them cover every order.
    """
    kinds = ("Average", "Closing")
    foreign = [code for code in sample_values.CURRENCIES if code != "USD"]
    for number, row in enumerate(rows):
        day, pair = divmod(number, len(foreign) * len(kinds))
        code = foreign[pair // len(kinds)]
        row.update(
            rate_date=(now - timedelta(days=day * 2)).date(),
            from_currency_code=code,
            to_currency_code="USD",
            rate_type=kinds[pair % len(kinds)],
            exchange_rate=round(TO_USD[code] * rng.uniform(0.98, 1.02), 6),
        )


STORIES: dict[str, Story] = {
    "reference_data.stg_fact_exchange_rate": exchange_rates,
    "reference_data.stg_dim_customer": sample_identity.customers,
    "marketing.stg_fact_web_session": sample_attribution.sessions,
    "payments.stg_fact_payment_dispute": sample_payments.disputes,
    "payments.stg_fact_payment_transaction": sample_payments.transactions,
    "finance.stg_dim_accounting_period": sample_periods.periods,
    "finance.stg_fact_gl_period_balance": sample_periods.balances,
    "marketing.stg_fact_web_event": sample_attribution.events,
    "marketing.stg_fact_attribution_touchpoint": sample_attribution.touchpoints,
    "finance.stg_fact_ar_invoice": invoices,
    "finance.stg_fact_ap_bill": bills,
    "finance.stg_fact_general_ledger": journals,
    "reference_data.stg_dim_employee": employees,
    "sales_crm.stg_dim_opportunity": opportunities,
    "sales_crm.stg_fact_sales_quota": quotas,
    "subscriptions.stg_fact_subscription_event": subscription_events,
    "orders.stg_fact_order": orders,
    "locations.stg_fact_location_target": current_targets,
    "products.stg_fact_inventory": low_stock,
    "supply_chain.stg_fact_inventory_transaction": stock_movements,
    "email_marketing.stg_fact_email_send": email_sends,
}


# Feeds whose rows must agree with another feed's: the other feed, and the story.
FOLLOWS: dict[str, tuple[str, Callable[[Rows, Rows, datetime, random.Random], None]]]


def named_events(rows: Rows, types: Rows, now: datetime, rng: random.Random) -> None:
    """An event carries the name of a catalogued event type, which features match."""
    for row in rows:
        kind = rng.choice(types)
        row.update(event_type=kind["event_name"], source_system=kind["source_system"])
        # a user is not seen before they joined, and users join all through the two years
        joined = now - timedelta(days=zlib.crc32(str(row["user_id"]).encode()) % 700)
        if row["event_timestamp"] < joined:
            span = max(int((now - joined).total_seconds()), 1)
            row["event_timestamp"] = joined + timedelta(seconds=rng.randrange(span))


def flow_messages(rows: Rows, flows: Rows, now: datetime, rng: random.Random) -> None:
    """An automated campaign is a step of a flow, found through its list."""
    for row in rows:
        if row["campaign_type"] == "automated":
            flow = rng.choice(flows)
            row.update(list_id=flow["flow_id"], source_system=flow["source_system"])


FOLLOWS = {
    "orders.stg_fact_shipment": ("orders.stg_fact_order", shipments),
    "finance.stg_fact_ar_receipt": ("finance.stg_fact_ar_invoice", receipts),
    "product_analytics.stg_fact_user_event": (
        "product_analytics.stg_dim_event_type",
        named_events,
    ),
    "email_marketing.stg_dim_email_campaign": (
        "email_marketing.stg_dim_email_flow",
        flow_messages,
    ),
}


def delete_lines(rows: Rows, rng: random.Random) -> None:
    """Remove a line from one order in twenty, as the source would: flag and retotal."""
    lines: dict[object, Rows] = {}
    for row in rows:
        lines.setdefault(row["order_id"], []).append(row)
    several = [group for group in lines.values() if len(group) > 1]
    for group in rng.sample(several, max(1, len(several) // 20)):
        group[-1]["is_deleted"] = True
        live = group[:-1]
        net = round(sum(float(str(r["net_revenue"])) for r in live), 2)
        tax = round(sum(float(str(r["line_tax_amount"])) for r in live), 2)
        for row in group:
            row.update(
                order_subtotal=net,
                order_tax_amount=tax,
                order_total_amount=round(net + tax, 2),
            )


# Records some of which the source has deleted, with how many to flag in each hundred.
DELETED_RECORDS = {
    "reference_data.stg_dim_customer": 3,
    "products.stg_dim_product": 3,
    "reference_data.stg_dim_employee": 3,
}


def delete_some(feed: str, rows: Rows, rng: random.Random) -> None:
    """Flag a few rows of the feeds that have deletions."""
    if feed == "orders.stg_fact_order":
        delete_lines(rows, rng)
        return
    share = DELETED_RECORDS.get(feed)
    if share:
        # The first rows are the sales reps, whom other stories rely on.
        rest = rows[REPS:]
        for row in rng.sample(rest, min(len(rest), max(1, len(rows) * share // 100))):
            row["is_deleted"] = True


def apply(feed: str, rows: Rows, now: datetime, seed: int) -> None:
    """Rewrite the feed's rows if a story covers it.

    Args:
        feed: ``domain.table`` of the rows.
        rows: The generated rows, changed in place.
        now: The end of the year of activity.
        seed: The generator's seed, so a build can be repeated.
    """
    events = "subscriptions.stg_fact_subscription_event"
    if feed == "subscriptions.stg_dim_subscription":
        # The subscription record shows where its events left it.
        finals = final_mrr(now, f"{seed}:story:{events}")
        for number, row in enumerate(rows):
            mrr = finals.get(number, 0)
            row.update(
                mrr=mrr,
                status="active" if mrr else "canceled",
                currency=sample_values.CURRENCIES[number % 3],
            )
    elif feed in STORIES:
        STORIES[feed](rows, now, random.Random(f"{seed}:story:{feed}"))  # noqa: S311
    delete_some(feed, rows, random.Random(f"{seed}:deleted:{feed}"))  # noqa: S311
