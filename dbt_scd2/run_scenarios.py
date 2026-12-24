"""Scenario harness: drives dbt through three landing batches and asserts the SCD2 history.

Run from the project directory:  python run_scenarios.py
"""
import os
import subprocess
import sys

import duckdb

HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = sys.argv[sys.argv.index("--target") + 1] if "--target" in sys.argv else "dev"
SNOW = TARGET in ("snowflake", "snowflake_key")
ENV = {**os.environ, "DBT_PROFILES_DIR": HERE, "SCD2_TARGET": TARGET}
DB = os.path.join(HERE, "scd2.duckdb")
ADMIN = os.path.join(HERE, "admin_db.duckdb")
LOCK = "ADMIN_DB.OBSERVABILITY.SCD2_LOCK" if SNOW else "admin_db.observability.scd2_lock"
AUDIT = "ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG" if SNOW else "admin_db.observability.scd2_run_log"
FAILURES = []


def dbt(*args, expect_ok=True):
    proc = subprocess.run(["dbt", *args], cwd=HERE, env=ENV, capture_output=True, text=True)
    out = proc.stdout + proc.stderr
    if expect_ok and proc.returncode != 0:
        print(out)
        sys.exit(f"dbt {' '.join(args)} failed unexpectedly")
    if not expect_ok and proc.returncode == 0:
        print(out)
        FAILURES.append(f"dbt {' '.join(args)} should have failed but passed")
    return proc.returncode, out


def _snow():
    import snowflake.connector
    e = os.environ
    key = e.get("SNOWFLAKE_PRIVATE_KEY_PATH")
    login = ({"authenticator": "SNOWFLAKE_JWT", "private_key_file": key} if key
             else {"password": e["SNOWFLAKE_PASSWORD"]})
    # The same defaults as profiles.yml, so only the login has to be set.
    return snowflake.connector.connect(
        account=e["SNOWFLAKE_ACCOUNT"], user=e["SNOWFLAKE_USER"],
        role=e.get("SNOWFLAKE_ROLE", "DBT_ROLE"), warehouse=e.get("SNOWFLAKE_WAREHOUSE", "COMPUTE_WH"),
        database=e.get("SNOWFLAKE_DATABASE", "DEMO_DB"), schema=e.get("SNOWFLAKE_SCHEMA", "SCD2_DEMO"), **login)


def q(sql, write=False):
    """Run SQL on the active target and return rows (DuckDB file, or Snowflake dev schema)."""
    if SNOW:
        con = _snow()
        try:
            cur = con.cursor()
            cur.execute(sql)
            return cur.fetchall() if cur.description else []
        finally:
            con.close()
    con = duckdb.connect(DB, read_only=not write)
    try:
        if os.path.exists(ADMIN):
            con.execute(f"attach '{ADMIN}' as admin_db" + ("" if write else " (read_only)"))
        return con.execute(sql).fetchall()
    finally:
        con.close()


def ex(sql):
    return q(sql, write=True)


def day(col):
    return f"to_char({col}, 'YYYY-MM-DD')" if SNOW else f"strftime({col}, '%Y-%m-%d')"


def check(name, actual, expected):
    ok = actual == expected
    print(f"  {'PASS' if ok else 'FAIL'}  {name}" + ("" if ok else f"\n        expected {expected!r}\n        actual   {actual!r}"))
    if not ok:
        FAILURES.append(name)


def versions(cid):
    return q(f"select name, email, tier, {day('valid_from')}, {day('valid_to')}, is_current "
             f"from ods_customer where customer_id = '{cid}' order by valid_from")


def counts(table):
    return q(f"select count(*), sum(case when is_current then 1 else 0 end) from {table}")[0]


def build(batch, extra=None):
    vars_ = f"{{batch: {batch}" + (f", {extra}" if extra else "") + "}"
    return dbt("build", "--select", "path:models", "--vars", vars_)


print("== setup ==")
if SNOW:
    # Start from nothing, as DuckDB does: drop this harness's own tables, and only in its own schema.
    if q("select current_schema()")[0][0] != "SCD2_DEMO":
        sys.exit("the scenarios drop their ODS_ tables, so they only run in a schema called SCD2_DEMO")
    for (name,) in q("select table_name from information_schema.tables where table_schema = 'SCD2_DEMO' "
                     "and table_type = 'BASE TABLE' and startswith(table_name, 'ODS_')"):
        ex(f"drop table if exists {name}")
    # the log is shared and permanent, so count only what this run writes
    since = q(f"select coalesce(max(run_ts), '1900-01-01'::timestamp) from {AUDIT}")[0][0]
    AUDIT = f"(select * from {AUDIT} where run_ts > '{since}') as this_run"
    print(f"  target: Snowflake dev schema {os.environ.get('SNOWFLAKE_DATABASE', 'DEMO_DB')}.{os.environ.get('SNOWFLAKE_SCHEMA', 'SCD2_DEMO')}")
else:
    for f in (DB, ADMIN):
        if os.path.exists(f):
            os.remove(f)
dbt("seed", "--full-refresh")
raw_dirty = q("select count(*) from raw_customer_batches where name like '%<TAB>%' or name like '%<NBSP>%' or name like '% '")[0][0]
check("seed contains dirty values", raw_dirty > 0, True)


def acct(table):
    return q(f"select account_id, tier, {day('valid_from')}, is_current from {table} order by account_id, valid_from")


def acct_tiers(table, aid):
    return [r[1] for r in acct(table) if r[0] == aid]


def log_rows():
    return q("select count(*) from ods_account_t1_type1_log")[0][0]

print("== batch 1 ==")
_, out = build(1)
check("customer rows/current", counts("ods_customer"), (4, 4))
check("C1 trailing space trimmed", versions("C1"), [("Alice", "alice@x.com", "gold", "2026-01-01", "9999-12-31", True)])
check("C3 leading tab trimmed, NULL email", versions("C3")[0][:2], ("Carol", None))
check("C4 duplicate collapsed to latest", [(v[2], v[3]) for v in versions("C4")], [("gold", "2026-01-02")])
check("product rows/current (keyless, dup kept)", counts("ods_product"), (4, 4))
check("product gadget duplicate kept as 2 keys", q("select count(*) from ods_product where product='gadget'")[0][0], 2)
check("product ' widget ' cleaned", q("select count(*) from ods_product where product='widget'")[0][0], 1)

check("[account] zero-width space + em space cleaned", q("select name from ods_account_t1 where account_id in ('A1','A3') order by 1"), [("Acme",), ("Gamma",)])
check("[account] t1 and hist rows", (counts("ods_account_t1"), counts("ods_account_hist")), ((3, 3), (3, 3)))
check("[audit] initial loads logged in ADMIN_DB.OBSERVABILITY", q(f"select count(*) from {AUDIT} where status='success' and message='initial load'")[0][0], 5)

check("[initial_valid_from] first load starts at 1900-01-01", q(f"select count(*) from ods_account_epoch where {day('valid_from')} = '1900-01-01'")[0][0], 3)

print("== batch 2 ==")
_, out = build(2)
check("customer rows/current", counts("ods_customer"), (6, 5))
check("C1 NOT re-versioned (cleaned value unchanged)", len(versions("C1")), 1)
check("C2 silver->gold history", [(v[2], v[3], v[4], v[5]) for v in versions("C2")],
      [("silver", "2026-01-01", "2026-02-01", False), ("gold", "2026-02-01", "9999-12-31", True)])
check("C3 key 'C3 ' deduped with C3, unchanged", len(versions("C3")), 1)
check("C5 nbsp/tab cleaned", versions("C5")[0][:2], ("Eve", "eve@x.com"))
check("product rows/current (gizmo 30 closed, 35 added)", counts("ods_product"), (5, 4))
check("product gizmo 30 closed", q("select is_current from ods_product where product='gizmo' and price=30")[0][0], False)

check("[type1] email overwritten in place, no new version", q("select email, count(*) from ods_account_t1 where account_id='A1' group by 1"), [("a.new@x.com", 1)])
check("[latest] intermediate version lost (gold collapsed)", acct_tiers("ods_account_t1", "A2"), ["silver", "platinum"])
check("[rebuild] intermediate version kept", acct_tiers("ods_account_hist", "A2"), ["silver", "gold", "platinum"])
check("[rebuild] rows/current", counts("ods_account_hist"), (5, 3))
check("[type1] change logged once", log_rows(), 1)
check("[initial_valid_from] later versions use real timestamps, first stays at 1900",
      q(f"select tier, {day('valid_from')} from ods_account_epoch where account_id='A2' order by valid_from"),
      [("silver", "1900-01-01"), ("platinum", "2026-02-10")])

print("== batch 3 ==")
_, out = build(3)
check("customer rows/current", counts("ods_customer"), (9, 7))
check("C2 three versions", [v[2] for v in versions("C2")], ["silver", "gold", "platinum"])
check("C1 late-arriving older row ignored", [(v[0]) for v in versions("C1")], ["Alice"])
check("C7 ambiguous duplicates -> single deterministic row", len(versions("C7")), 1)
check("ambiguity surfaced in STG", q("select count(*) from stg_customer where _scd2_conflict")[0][0], 1)
check("ambiguity warned in run log", "ambiguous_keys=1" in out, True)
check("product rows/current (deletes closed)", counts("ods_product"), (5, 2))
check("product widget + gadget#1 remain current",
      q("select product, count(*) from ods_product where is_current group by 1 order by 1"), [("gadget", 1), ("widget", 1)])
check("no whitespace anywhere in ODS strings",
      q("select count(*) from ods_customer where name <> trim(name, ' ' || chr(9) || chr(10) || chr(13) || chr(160)) or email = ''")[0][0], 0)

check("[type1] email overwritten again; log has old/new", q("select old_value, new_value from ods_account_t1_type1_log order by changed_at"),
      [("a@x.com", "a.new@x.com"), ("a.new@x.com", "a.latest@x.com")])
check("[type1] latest email on the only version", q("select email from ods_account_hist where account_id='A1'"), [("a.latest@x.com",)])
check("[latest] older row (2025-12-15) ignored", acct_tiers("ods_account_t1", "A2"), ["silver", "platinum"])
check("[latest] A3 new version applied", acct_tiers("ods_account_t1", "A3"), ["bronze", "silver"])
check("[rebuild] older row becomes the first version", acct_tiers("ods_account_hist", "A2"), ["bronze", "silver", "gold", "platinum"])
check("[rebuild] first version starts at the late row's timestamp", acct("ods_account_hist")[1][2], "2025-12-15")
check("[rebuild] rows/current", counts("ods_account_hist"), (7, 3))
check("[rebuild] only changed keys rewritten (2 rewritten, 1 untouched)", "stage=7 new=0 changed=2 unchanged=1" in out, True)

print("== idempotency: rerun batch 3 changes nothing ==")
TABLES = ["ods_customer", "ods_product", "ods_account_t1", "ods_account_hist", "ods_account_epoch", "ods_account_t1_type1_log"]
snap = lambda: [q(f"select * from {t} order by 1, 2, 3, 4") for t in TABLES]
before = snap()
before_log = log_rows()
_, out = build(3)
after = snap()
for t, b, a in zip(TABLES, before, after):
    check(f"{t} unchanged", a == b, True)
check("type 1 log unchanged", log_rows(), before_log)
check("log reports 0 new / 0 changed", "new=0 changed=0" in out, True)

print("== changed change definition: an old hash over the same values adds no version ==")
before_rows = counts("ods_account_t1")
ex("update ods_account_t1 set hash_diff = 'old-definition' where is_current")
_, out = build(3)
check("same values: no version added", counts("ods_account_t1"), before_rows)
check("stored hashes refreshed", q("select count(*) from ods_account_t1 where hash_diff = 'old-definition'")[0][0], 0)
check("refresh logged", "stored hash(es) brought up to the current change definition" in out, True)

print("== schema drift: new NULL column appends without re-versioning ==")
before_n = counts("ods_customer")
_, out = build(3, "with_phone: true")
cols = [r[0].lower() for r in q("select column_name from information_schema.columns where lower(table_name)='ods_customer'")]
check("phone column appended to ODS", "phone" in cols, True)
check("no new versions from the new NULL column", counts("ods_customer"), before_n)
_, out = build(3)  # column disappears from STG again: ODS must tolerate it
check("dropped column tolerated", counts("ods_customer"), before_n)

print("== guards ==")
rc, out = dbt("run", "--select", "ods_customer", "--full-refresh", "--vars", "{batch: 3}", expect_ok=False)
check("--full-refresh refused (protect_history)", "would destroy it" in out, True)
check("history intact after refused refresh", counts("ods_customer"), before_n)

rc, out = dbt("run", "--select", "+ods_product", "--vars", "{batch: 99}", expect_ok=False)
check("empty stage refused for delete_handling=close", "stage is empty" in out, True)
rc, out = dbt("run", "--select", "+ods_product", "--vars", "{batch: 4, max_delete_pct: 25}", expect_ok=False)
check("mass delete refused (max_delete_pct)", "refusing to close 1 of 2 current rows" in out, True)
check("history intact after refused deletes", counts("ods_product"), (5, 2))

rc, out = dbt("run", "--select", "+ods_account_hist", "--vars", "{batch: 1}", expect_ok=False)
check("rebuild refuses to drop history the source no longer holds", "rebuild would drop history" in out, True)
check("history intact after refused rebuild", counts("ods_account_hist"), (7, 3))

print("== run audit + cleanup ==")
check("[audit] refused --full-refresh recorded as error",
      q(f"select count(*) from {AUDIT} where status='error' and model='ods_customer' and message like '%would destroy it%'")[0][0] >= 1, True)
check("[audit] refused delete recorded as error",
      q(f"select count(*) from {AUDIT} where status='error' and model='ods_product' and message like '%stage is empty%'")[0][0] >= 1, True)
check("[audit] type 1 updates totalled", q(f"select sum(type1_updates) from {AUDIT} where model='ods_account_t1'")[0][0], 2)
check("[audit] rebuild runs identified", q(f"select count(*) from {AUDIT} where history_mode='rebuild' and status='success'")[0][0] >= 3, True)
check("[cleanup] no scratch tables left after failed runs",
      q("select count(*) from information_schema.tables where lower(table_name) like '%!_!_scd2!_%' escape '!'")[0][0], 0)
ex("create table ods_customer__scd2_stage_deadbeef as select 1 as x")  # scratch table of some OTHER (crashed) invocation
dbt("run", "--select", "ods_customer", "--vars", "{batch: 3}")
STRAY = "select count(*) from information_schema.tables where lower(table_name)='ods_customer__scd2_stage_deadbeef'"
check("[cleanup] another run's scratch table is NOT touched by this run's hook", q(STRAY)[0][0], 1)
dbt("run-operation", "scd2_cleanup_stages", "--args", "{all: true}")
check("[cleanup] manual sweep (all: true) removes orphans", q(STRAY)[0][0], 0)

dbt("run", "--select", "path:models/raw", "path:models/stg", "--vars", "{batch: 3}")  # guard runs rebuilt the views at other batches

print("== concurrency: lock ==")
LOCKED = "{batch: 3, scd2_lock: true}"
dbt("run", "--select", "ods_customer", "--vars", LOCKED)
check("[lock] released after a successful run", q(f"select count(*) from {LOCK} where model='ods_customer'")[0][0], 0)
NOW = "sysdate()" if SNOW else "cast(current_timestamp as timestamp)"  # the macro writes UTC on Snowflake
ex(f"insert into {LOCK} select 'ods_customer', 'other-run', {NOW}")
rc, out = dbt("run", "--select", "ods_customer", "--vars", LOCKED, expect_ok=False)
check("[lock] overlapping run refused", "is locked by run other-run" in out, True)
check("[lock] refused run removed only its own claim", q(f"select invocation_id from {LOCK} where model='ods_customer'"), [("other-run",)])
ex(f"update {LOCK} set acquired_at = {NOW} - interval '2 days' where model='ods_customer'")
dbt("run", "--select", "ods_customer", "--vars", LOCKED)
check("[lock] abandoned claim (older than timeout) is replaced, then released", q(f"select count(*) from {LOCK} where model='ods_customer'")[0][0], 0)

print("== concurrency: transaction + integrity check ==")
ex("create table _bk2 as select * from ods_account_t1")
ex("insert into ods_account_t1 select * from ods_account_t1 where account_id='A1' and is_current")  # two current rows for A1
ex("delete from ods_account_t1 where account_id='A3' and is_current")                               # pending insert for A3
rc, out = dbt("run", "--select", "ods_account_t1", "--vars", "{batch: 3}", expect_ok=False)
check("[integrity] two current rows -> run fails", "more than one current row" in out, True)
check("[transaction] failed run rolled back its pending insert", q("select count(*) from ods_account_t1 where account_id='A3' and is_current")[0][0], 0)
ex("delete from ods_account_t1")
ex("insert into ods_account_t1 select * from _bk2")
ex("drop table _bk2")
dbt("run", "--select", "ods_account_t1", "--vars", "{batch: 3}")

print("== backfill ==")
before_bf = acct("ods_account_t1")
check("[backfill] before: A2 starts at silver, A3 at 2026-01-01", (acct_tiers("ods_account_t1", "A2"), [r[2] for r in before_bf if r[0] == "A3"][0]),
      (["silver", "platinum"], "2026-01-01"))
rc, out = dbt("run-operation", "scd2_backfill", "--args", "{model: ods_account_t1, history: stg_account_t1}", expect_ok=False)
check("[backfill] refuses a history model that is not rebuild mode", "history_mode=rebuild" in out, True)
rc, out = dbt("run-operation", "scd2_backfill", "--args", "{model: ods_account_t1, history: stg_account_hist}", "--vars", "{batch: 3}")
check("[backfill] adds 1 older version and extends 1 first version", "versions_added=1 first_versions_extended=1" in out, True)
check("[backfill] A2 gets its older bronze version", acct_tiers("ods_account_t1", "A2"), ["bronze", "silver", "platinum"])
check("[backfill] A3 first version extended back to 2025-11-01", [r[2] for r in acct("ods_account_t1") if r[0] == "A3"][0], "2025-11-01")
check("[backfill] A2 older version closes where the first one began",
      q(f"select {day('valid_from')}, {day('valid_to')} from ods_account_t1 where account_id='A2' order by valid_from")[0:2],
      [("2025-12-15", "2026-01-01"), ("2026-01-01", "2026-02-10")])
snap_bf = acct("ods_account_t1")
rc, out = dbt("run-operation", "scd2_backfill", "--args", "{model: ods_account_t1, history: stg_account_hist}", "--vars", "{batch: 3}")
check("[backfill] second run is a no-op", ("versions_added=0 first_versions_extended=0" in out, acct("ods_account_t1") == snap_bf), (True, True))
check("[backfill] audited", q(f"select new_rows, changed_rows from {AUDIT} where history_mode='backfill' order by run_ts limit 1"), [(1, 1)])
dbt("test", "--select", "ods_account_t1", "ods_account_epoch", "--vars", "{batch: 3}")
print("  PASS  DQ tests green after backfill")

print("== negative: data-quality tests catch corruption ==")
ex("create table _bk as select * from ods_customer")
ex("insert into ods_customer select * from ods_customer where is_current and customer_id='C1'")
dbt("test", "--select", "ods_customer", "--vars", "{batch: 3}", expect_ok=False)
ex("delete from ods_customer")
ex("insert into ods_customer select * from _bk")
ex("drop table _bk")
dbt("test", "--select", "ods_customer", "ods_product", "--vars", "{batch: 3}")
print("  PASS  tests green again after restore")

print("== negative: invisible-character test catches a zero-width space ==")
ex("update ods_account_t1 set name = name || chr(8203) where account_id = 'A1' and is_current")
dbt("test", "--select", "ods_account_t1", "--vars", "{batch: 3}", expect_ok=False)
ex("update ods_account_t1 set name = 'Acme' where account_id = 'A1'")
dbt("test", "--select", "ods_account_t1", "ods_account_hist", "--vars", "{batch: 3}")
print("  PASS  tests green again after restore")

reusable = subprocess.run(
    [sys.executable, os.path.join(HERE, "run_reusable_checks.py"), "--target", TARGET],
    env=ENV, check=False)
if reusable.returncode != 0:
    FAILURES.append("reusable tests and operations (run_reusable_checks.py)")

print()
if FAILURES:
    print(f"{len(FAILURES)} FAILED:", *FAILURES, sep="\n  - ")
    sys.exit(1)
print("ALL SCENARIOS PASSED")
