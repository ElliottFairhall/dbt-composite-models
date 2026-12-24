# Definitions

What the figures mean in these models, why, and what holds each rule. These are the definitions decided while testing;
a client deployment may change them, and then the model, its test and this page change together. `D` numbers are
decisions in [testing-plan.md](testing-plan.md). Check scripts are in this folder's parent.

## Every report

| Rule | Definition | Held by |
| --- | --- | --- |
| Deleted rows (D1) | A row deleted at source is kept and flagged `is_deleted`. Totals and current lists leave it out, past periods included; transactions stay for audit. A legal erasure is a separate process | `live()` macro; `run_edge_rows_check.py` |
| Unknown member | A link that finds nothing points at key `-1`. Reports do not list it as a customer, agent or campaign | `has_unknown_member` test; the figure checks |
| History | A record's rows total as one record, whichever version they were filed under. Cost, capacity and budget stay those of the day | `current_keys()`; `run_reports_check.py` |
| Versions kept | The newest version of a record in each load (`history_mode: latest`). `rebuild` keeps every version in the feed, for a client that needs late or in-between changes | `history_matches_stage` test |
| Corrections | A changed description (GL account, product, promotion, campaign, offer, course, audience, marketing ad) overwrites every version and is not a new one. The old and new values go to `ods_<name>_type1_log`. Not used for personal data: the log is not masked | `type1_cols` in the staging model |
| Totals | Money columns on the fact tables add up to the same as their feed, counting a resent row once | `totals_match_feed` test |
| Reconciled | A bank line the feed reports as `matched`. The model does not match lines itself | `run_bank_sales_leave_check.py` |
| Bank amounts | Signed: money in positive, money out negative, in the account's currency | `run_bank_sales_leave_check.py` |
| Quote value | The sum of `line_total_amount`. `quote_total_amount` repeats on every line and is not added up | `run_bank_sales_leave_check.py` |
| Converted lead | A lead the feed links to an account, contact or opportunity | `run_bank_sales_leave_check.py` |
| Leave | Days requested, whatever the status: filter `request_status` for approved leave. The reason is masked, the category is not | `run_bank_sales_leave_check.py` |
| Earned and deferred revenue | From the schedule the source supplies: `is_recognised` splits it. The model does not apply accounting rules | `run_revenue_tax_people_price_check.py` |
| Tax owed | Output tax less input tax in a return period; both arrive as positive amounts | `run_revenue_tax_people_price_check.py` |
| Price in force | The price whose `valid_from_date` to `valid_to_date` holds the day; no end date means still in force | `run_revenue_tax_people_price_check.py` |
| Trend windows | Daily reports keep 400 days and monthly reports 25 months, from the start of a period | `history_start()`; `tests/test_report_history.py` |

## Sales and money

| Term | Definition | Held by |
| --- | --- | --- |
| Sale | An order line that is not cancelled (`Cancelled` status or `is_cancelled`) and not deleted (D12). `dt_fulfillment_performance` still counts cancellations, since it reports them | `not_cancelled()`; `run_trial_check.py` |
| Sales and profit | Before tax (D14). What a customer or member paid includes tax | `sales_lines()`; `run_currency_figures_check.py` |
| Gross sales | Quantity times price; a line counts once however many promotions it has | `run_marketing_figures_check.py` |
| Refund | The line's refund less its share of tax, so returns and sales compare | `run_currency_figures_check.py` |
| Reporting currency (D13) | USD, at the Average rate of the order's day. A line with no currency is taken as USD; a foreign line with no rate has empty amounts, never unconverted ones | `sales_lines()`; `run_currency_figures_check.py` |
| Amounts not converted | Where a report does not convert, it keeps currencies apart and never adds them | the figure checks |

## Payments, billing and ledger

| Term | Definition | Held by |
| --- | --- | --- |
| Payment volume | Successful sales and captures. Attempts are authorisations and sales; refunds are shown apart | `run_payments_check.py` |
| Amount owed | Per invoice or bill, once, not once per line. Void and written-off invoices are not owed | `document_heads()`; `run_finance_analytics_figures_check.py` |
| Days overdue | As at today, not the figure the feed carried when it loaded | `run_ledger_figures_check.py` |
| Profit and loss | Income positive; cost of sales and other income included; ledger base-currency amounts | `run_ledger_figures_check.py` |

## Subscriptions

| Term | Definition | Held by |
| --- | --- | --- |
| Recurring revenue over time | Built from subscription events: an amount holds from its date until the next event. Record versions are not used | `subscription_periods()`; `run_subscriptions_figures_check.py` |
| Monthly amount per customer (SaaS daily report) | The customer's latest payment in the window, so an upgrade or a retry is not counted twice | `run_finance_analytics_figures_check.py` |
| MRR movement | `new`, `expansion`, `contraction`, `churn`, `reactivation`, `other` | accepted-values rule on `fact_subscription_mrr_movement` |

## Sales pipeline, marketing and customers

| Term | Definition | Held by |
| --- | --- | --- |
| Open pipeline | Each deal once per period, never the sum of daily snapshots | `run_sales_figures_check.py` |
| Attribution (D8) | A 7-day window; the last campaign click takes the credit and the first is recorded; attributed plus unattributed equals the total | `run_attribution_check.py` |
| One customer across systems (D7) | Matched automatically by rules that take any source; marketing consent takes the most restrictive answer | `run_identity_check.py` |

## People and service

| Term | Definition | Held by |
| --- | --- | --- |
| Headcount | From hire and leaving dates | `run_reports_check.py` |
| Hire month | The month of the hire, not of the application | `run_hiring_support_figures_check.py` |
| Hiring funnel | A stage is reached if it or any later stage was; a stage nobody reached leaves the next rate empty, not 0% | `run_hiring_support_figures_check.py` |
| Utilisation | Billable hours over hours worked; billable is never more than worked | test on `fact_timesheet_entry`; `run_workforce_figures_check.py` |

## Forecasting (D10)

A forecast loaded from a source wins. Otherwise it is actuals to date, plus what is already committed, plus a run rate;
there is no statistical model. Each forecast is saved as it was made, so it can be scored once its month has finished.
Held by `run_forecast_windows_check.py`, `run_finance_forecast_check.py` and `run_forecast_snapshot_check.py`.

## Finance, operations and compliance additions

| Term | Definition | Held by |
| --- | --- | --- |
| Gateway payout | The net the gateway sends to the bank: gross less fees and refunds | `run_payout_territory_usage_check.py` |
| Balance (lease, loan) | The balance at the end of a period; added across leases or loans, never across months | `run_incident_lease_risk_check.py`; `run_debt_plant_marketing_check.py` |
| Minutes to resolve | Detection to resolution; an open incident is left out of the average | `run_incident_lease_risk_check.py` |
| Data request on time | Completed on or before its due date | `run_incident_lease_risk_check.py` |
| Intercompany not eliminated | Charges between legal entities not yet removed on consolidation | `run_debt_plant_marketing_check.py` |
| Benefit cost | Contributions of enrolments with no end date | `run_people_hospitality_check.py` |
| Covers booked | Party sizes of all reservations, no shows included | `run_people_hospitality_check.py` |
