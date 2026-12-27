"""The sample data: a DuckDB file shaped like the feeds the dbt models read.

The columns come from ``models/sources.yml`` and the keys, links and codes from
the models themselves, so the file and the models cannot disagree. Values are
random but joined up, and ``sample_stories`` makes the ones that are added
together agree; they are for testing, not for analysis.
"""

from __future__ import annotations

import os
import random
import re
from dataclasses import dataclass
from datetime import date, datetime, timedelta
from pathlib import Path

import duckdb
import pandas as pd
import sample_contract
import sample_stories
import sample_values
import yaml

ROOT = Path(__file__).resolve().parent.parent
SOURCES = sample_contract.layout.feeds_file()
DEFAULT_FILE = ROOT / "data/sample.duckdb"
Rows = list[dict[str, object]]
DIMENSION_ROWS, FACT_ROWS = 50, 1500
SCALE = max(1, int(os.environ.get("SAMPLE_SCALE", "1")))
SIZES = {
    "stg_dim_customer": 800,
    "stg_dim_product": 200,
    "stg_dim_employee": 120,
    "stg_fact_order": 4000,
    "stg_fact_payment": 3000,
    "stg_fact_support_ticket": 3000,
    "stg_fact_general_ledger": 4000,
    "stg_fact_web_event": 4000,
}
# Columns that usually point nowhere, such as the parent of a top-level row.
OPTIONAL = (
    "parent_",
    "merged_into_",
    "original_",
    "previous_",
    "recovered_",
    "source_audience",
)


def feeds() -> dict[str, dict[str, str]]:
    """Column names and types of each feed table, as ``domain.table``."""
    sources = yaml.safe_load(SOURCES.read_text("utf-8"))["sources"]
    return {
        f"{source['name']}.{table['name']}": {
            c["name"]: c["data_type"] for c in table["columns"]
        }
        for source in sources
        for table in source["tables"]
    }


def duck_type(data_type: str) -> str:
    """The DuckDB type for a Snowflake type. Semi-structured values are JSON text."""
    name = data_type.lower().replace("timestamp_ntz", "timestamp")
    name = name.replace("number", "decimal")
    if name in ("variant", "object", "array", "string"):
        return "varchar"
    return name


def table_size(feed: str) -> int:
    """How many rows a feed gets."""
    table = feed.split(".")[1]
    default = DIMENSION_ROWS if "_dim_" in table else FACT_ROWS
    size = (SIZES | sample_stories.SIZES).get(table, default)
    # SAMPLE_SCALE=20 makes every fact table twenty times as long, for a test at realistic volume
    return size if "_dim_" in table else size * SCALE


def ordered_pairs() -> list[tuple[str, str]]:
    """``(earlier, later)`` columns the models test with ``earlier <= later``."""
    pattern = re.compile(r'expression: "(\w+) <= (\w+)"')
    return sorted(
        {
            pair
            for path in sample_contract.layout.model_files("*.yml")
            for pair in pattern.findall(path.read_text("utf-8"))
        }
    )


@dataclass
class Shape:
    """Everything needed to fill one feed table."""

    feed: str
    columns: dict[str, str]
    contract: sample_contract.Contract


# Values no model names, but which have to exist: models look for "not closed".
OTHER_VALUES = {
    ("customer_service.stg_fact_support_ticket", "status"): ["Open", "Pending"],
    ("finance.stg_fact_bank_transaction", "reconciliation_status"): [
        "matched",
        "unmatched",
    ],
    ("finance.stg_fact_revenue_schedule", "recognition_status"): [
        "recognised",
        "scheduled",
    ],
    ("finance.stg_fact_tax_transaction", "tax_direction"): ["output", "input"],
    ("sales_crm.stg_dim_lead", "lead_status"): [
        "new",
        "qualified",
        "converted",
        "disqualified",
    ],
    ("sales_crm.stg_fact_quote", "quote_status"): [
        "sent",
        "accepted",
        "rejected",
        "expired",
    ],
    ("workforce.stg_fact_employee_change", "change_type"): [
        "joiner",
        "leaver",
        "promotion",
        "transfer",
    ],
    ("workforce.stg_fact_leave_request", "leave_category"): [
        "annual",
        "sickness",
        "parental",
        "unpaid",
    ],
    ("workforce.stg_fact_leave_request", "request_status"): [
        "approved",
        "pending",
        "rejected",
    ],
}


class Generator:
    """Fill the feed tables so that identifiers join across them."""

    def __init__(self, as_of: date, seed: int = 42) -> None:
        """The year of activity ends at ``as_of``."""
        self.now = datetime.combine(as_of, datetime.min.time())
        self.seed = seed
        self.feeds = feeds()
        self.contracts, self.models = sample_contract.read_contracts()
        self.codes = sample_contract.code_values()
        self.compared = sample_contract.compared_values(self.models)
        self.pairs = ordered_pairs()
        self._default_keys()
        self.pools = self._pools()
        self.built: dict[str, Rows] = {}

    def _default_keys(self) -> None:
        """A table no model keys is keyed on its own ``<thing>_id`` column."""
        for feed, columns in self.feeds.items():
            own = re.sub(r"^.*\.stg_(dim|fact|bridge)_", "", feed) + "_id"
            contract = self.contracts.setdefault(feed, sample_contract.Contract())
            if not contract.key and own in columns:
                contract.key = [own]
                self.models.setdefault(feed.split(".")[1][4:], feed)

    def _pools(self) -> dict[str, int]:
        """How many identifiers each key column has, from the table that owns it."""
        owners: dict[str, tuple[int, int]] = {}
        for feed, contract in self.contracts.items():
            if not contract.key or contract.key[0] in contract.links:
                continue
            if not self.is_text(feed, contract.key[0]):
                continue
            column, alone = contract.key[0], len(contract.key) == 1
            rank = 2 if "_dim_" in feed else 1 if alone else 0
            size = table_size(feed) if rank else table_size(feed) // 3
            owners[column] = max(owners.get(column, (0, 0)), (rank, size))
        return {column: size for column, (_, size) in owners.items()}

    def is_text(self, feed: str, column: str) -> bool:
        """Whether a column holds text, as identifiers do."""
        data_type = self.feeds.get(feed, {}).get(column, "")
        return data_type.lower().startswith(("varchar", "string"))

    def pool_for(self, shape: Shape, column: str) -> str | None:
        """The key column whose identifiers ``column`` should use."""
        if not self.is_text(shape.feed, column):
            return None
        feed = self.models.get(shape.contract.links.get(column, ""))
        if feed and self.contracts[feed].key[0] in self.pools:
            return self.contracts[feed].key[0]
        # A name is only a reference where it is part of this table's key.
        refers = column.endswith(("_id", "_code", "_number"))
        if not refers and column not in shape.contract.key:
            return None
        matches = [k for k in self.pools if column == k or column.endswith(f"_{k}")]
        return max(matches, key=len, default=None)

    def owns(self, shape: Shape, column: str) -> bool:
        """Whether each row of this table is one of the things ``column`` names."""
        key = shape.contract.key
        if not key or column != key[0] or column in shape.contract.links:
            return False
        if not self.is_text(shape.feed, column):
            return False
        return len(key) == 1 or "_dim_" in shape.feed

    def choices(self, shape: Shape, column: str) -> list[str]:
        """The known values of a text column: standard codes and compared values."""
        # The first key column is what identifies a row; a type later in the key is not.
        if not self.is_text(shape.feed, column) or column in shape.contract.key[:1]:
            return []
        compared = self.compared.get(shape.feed, {}).get(column, [])
        code_set = shape.contract.codes.get(column)
        standard = self.codes[code_set] if code_set else []
        other = OTHER_VALUES.get((shape.feed, column), [])
        return list(dict.fromkeys([*standard, *compared, *other]))

    def cell(
        self,
        shape: Shape,
        column: str,
        number: int,
        at: datetime,
        rng: random.Random,
    ) -> object:
        """One value: an identifier, a standard code, or a value by type."""
        if column not in shape.contract.links:
            choices = self.choices(shape, column)
            if choices:
                return rng.choice(choices)
        if self.owns(shape, column):
            return sample_values.identity(column, number)
        pool = self.pool_for(shape, column)
        if pool is None:
            key = shape.contract.key
            shared = column.endswith("_id") and self.is_text(shape.feed, column)
            if shared and (not key or column != key[0]):
                # Nothing owns it: a few shared values, so tables still agree.
                return sample_values.identity(column, rng.randrange(5))
            data_type = shape.columns[column]
            return sample_values.value(column, data_type, number, at, rng)
        if column.startswith(OPTIONAL):
            top = max(1, self.pools[pool] // 5)
            if number < top or rng.random() > 0.2:
                return None
            # On a platform-keyed table, point at something on the same platform.
            step = 3 if "platform" in shape.contract.key else 1
            return sample_values.identity(pool, rng.randrange(number % step, top, step))
        return sample_values.identity(pool, rng.randrange(self.pools[pool]))

    def row(self, shape: Shape, number: int, rng: random.Random) -> dict[str, object]:
        """One row, before sequence numbers are set."""
        at = self.now - timedelta(seconds=rng.randrange(1, 365 * 86400))
        row = {
            column: self.cell(shape, column, number, at, rng)
            for column in shape.columns
        }
        stamps = {
            "load_timestamp": self.now,
            "record_created_timestamp": at,
            "record_updated_timestamp": at,
            "source_system": "Sample",
            "batch_id": 1,
        }
        row.update({c: v for c, v in stamps.items() if c in row})
        key = shape.contract.key
        numbered = re.search(r"-(\d{6})$", str(row[key[0]])) if key else None
        if "platform" in key and numbered:
            # The same advert is always on the same platform, so facts find it.
            row["platform"] = sample_values.identity("platform", int(numbered[1]))
        for earlier, later in self.pairs:
            first, last = row.get(earlier), row.get(later)
            if first is not None and last is not None and first > last:
                row[earlier], row[later] = last, first
        return row

    def table(self, feed: str) -> Rows:
        """The rows of one feed table, unique on its natural key."""
        if feed in self.built:
            return self.built[feed]
        contract = self.contracts[feed]
        shape = Shape(feed, self.feeds[feed], contract)
        rng = random.Random(f"{self.seed}:{feed}")  # noqa: S311 - not for secrets
        lines = [c for c in contract.key if c.endswith(("line_number", "sequence"))]
        seen: set[tuple] = set()
        counts: dict[object, int] = {}
        rows: Rows = []
        for number in range(table_size(feed)):
            row = self.row(shape, number, rng)
            for column in lines:
                header = row[contract.key[0]]
                counts[header] = counts.get(header, 0) + 1
                row[column] = counts[header]
            self.copy_pairs(shape, row, rng)
            key = tuple(row[c] for c in contract.key)
            if not key or key not in seen:
                seen.add(key)
                rows.append(row)
        sample_stories.apply(feed, rows, self.now, self.seed)
        if feed in sample_stories.FOLLOWS:
            parent, story = sample_stories.FOLLOWS[feed]
            story(rows, self.table(parent), self.now, rng)
        self.built[feed] = rows
        return rows

    def copy_pairs(
        self, shape: Shape, row: dict[str, object], rng: random.Random
    ) -> None:
        """For a link on several columns, take them all from one target row."""
        # Columns already settled; a later link must agree with them if it can.
        settled = {"platform"}
        for ids, model in shape.contract.pairs:
            target = self.models.get(model)
            if not target or target == shape.feed:
                continue
            key = self.contracts[target].key
            if len(key) != len(ids) or not all(c in row for c in ids):
                continue
            rows = self.table(target)
            for column, k in zip(ids, key, strict=True):
                if column in settled and column in row:
                    rows = [t for t in rows if t[k] == row[column]] or rows
            picked = rng.choice(rows)
            row.update({column: picked[k] for column, k in zip(ids, key, strict=True)})
            settled.update(ids)


def write_table(
    con: duckdb.DuckDBPyConnection, name: str, columns: dict[str, str], rows: Rows
) -> None:
    """Create a typed table and fill it."""
    definition = ", ".join(f'"{c}" {duck_type(t)}' for c, t in columns.items())
    con.execute(f"CREATE OR REPLACE TABLE {name} ({definition})")
    frame = pd.DataFrame(rows, columns=list(columns), dtype=object)
    con.register("incoming", frame)
    casts = ", ".join(f'CAST("{c}" AS {duck_type(t)})' for c, t in columns.items())
    con.execute(f"INSERT INTO {name} SELECT {casts} FROM incoming")  # noqa: S608
    con.unregister("incoming")


def build(path: Path, as_of: date, force: bool = False) -> dict[str, int]:
    """Write the file; return the number of rows in each table."""
    if path.exists() and not force:
        raise FileExistsError(
            f"{path} exists and may hold unloaded changes. Use --force to replace it."
        )
    path.parent.mkdir(parents=True, exist_ok=True)
    partial = path.with_name(path.name + ".partial")
    partial.unlink(missing_ok=True)
    generator = Generator(as_of)
    counts: dict[str, int] = {}
    with duckdb.connect(str(partial)) as con:
        for feed, columns in generator.feeds.items():
            con.execute(f"CREATE SCHEMA IF NOT EXISTS {feed.split('.')[0]}")
            rows = generator.table(feed)
            write_table(con, feed, columns, rows)
            counts[feed] = len(rows)
    # Renamed only when complete, so a failure never leaves half a file.
    partial.replace(path)
    return counts
