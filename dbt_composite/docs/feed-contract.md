# What a feed must supply

The models are tested against sample feeds that follow these rules. A real integration table (or a source system
feeding one) has to follow them too, or the figures will be wrong in the ways listed. Written on 17 December 2026 from
what testing found; the column lists are in `models/sources.yml`.

## Identifiers and links

- **Links are IDs, not keys.** A fact carries `customer_id`, not a customer key; the model looks the key up. Where the
  integration layer has already replaced IDs with keys, the link will not resolve and the row waits as unresolved.
- **One ID means one thing.** `dim_customer` is keyed on `customer_id` alone, because facts from every system link to a
  customer by that ID. If two systems reuse numbers, prefix the ID in the feed (for example `crm:123`) before it lands.
  The warning `customer_id_in_one_system` shows when one ID arrives from more than one system.
- **`source_system` is filled in** wherever it is part of a key (ad accounts by platform, features by event name).
- **Codes match the lists in the models.** Ad platforms are `facebook`, `google`, `linkedin`, `tiktok`, `microsoft`,
  `pinterest`, `reddit` and `apple_search`; a platform called `meta` would not link to `dim_ad_platform`. Standard
  code sets (order status, subscription event, timesheet status and others) are mapped by `seeds/reference/code_map.csv`;
  add the client's own values there.

## Changes, repeats and deletes

- **A record sent again replaces the earlier one.** The row with the later `load_timestamp` wins, then the later
  `record_updated_timestamp`. If two rows tie on both, the same row still wins every time (it is chosen by a hash of the
  row), but that is a safety net, not a rule to rely on.
- **`load_timestamp` moves forward when a record changes.** A history dimension adds a version only when a new batch
  lands, so a feed that never moves its load time never adds a version. The freshness warnings on history dimensions
  mean no batch has landed for 48 hours.
- **Only the newest version in each load is kept** (`history_mode: latest`, the standard). A client that needs every
  version, including ones that arrive late, sets `history_mode: rebuild`; the feed must then keep every row it has
  ever sent, or the run stops rather than lose history.
- **A deleted record is sent with `is_deleted = TRUE` and nothing otherwise.** Sending `FALSE` on every row would give
  every record with history a new version. The row is never removed; deleted rows are left out of totals and current
  lists, and past periods keep them (decision D1).
- **A fact may arrive before its dimension.** The row is kept pointing at the unknown member and shows in
  `warn_unresolved_links` until the record arrives; the link then resolves by itself.

## Money, dates and currency

- **Order lines carry `currency_code`** and are converted to USD at the Average rate of the order's day (D13). Sales are
  before tax (D14). A foreign currency with no rate for the day shows an empty converted amount, never a wrong one.
- **`fact_exchange_rate` supplies a daily rate of each type**: `Average` for income and spend, `Closing` for balances,
  aging and the monthly recurring revenue snapshot.
- **The ledger's `base_currency_*` amounts are in the group's reporting currency**, converted at posting. The profit and
  loss uses them as they come, and the feed has no column to check this, so it is a rule for the feed.
- **Hours are consistent**: `billable_hours` on a timesheet entry is never more than its `hours`. The rule is a test
  (`billable_hours <= hours`, a warning); the monthly utilisation report subtracts one from the other.
- **Dates are real dates and timestamps**, not text. Time keys are worked out from the timestamp; do not send them.
- **Cancelled orders** carry status `Cancelled` or `is_cancelled`; they stay in the fact and out of sales (D12).

## What the tests will tell you

| If the feed breaks this | You will see |
| --- | --- |
| Links sent as keys, or codes not in the list | `warn_unresolved_links` |
| One ID from two systems | `customer_id_in_one_system` |
| A feed that stops | `dbt_utils_recency_*` and `dq_rules_*` on that table |
| A ledger entry that does not balance | `journal_entries_balance` |
| Stock quantities with the wrong sign | `stock_movement_sign_matches_type` |
| A table that loses more than half its rows | `dq_no_volume_drop` |
| Billable hours above hours worked | `dbt_utils_expression_is_true_fact_timesheet_entry_...` |
