"""Read each feed table's natural key, links and coded columns from the dbt models.

The models declare these as arguments to their macros, so rendering them with
stand-ins for the macros gives the same answer dbt works from.
"""

from __future__ import annotations

import csv
import re
from dataclasses import dataclass, field

import composite_layout as layout
import jinja2

PROJECT = layout.RESIDUAL
MODELS = (
    PROJECT / "models"
)  # the residual project; layout.model_files covers every project
CODES = layout.PROJECTS / "reference_data/seeds/standard_code.csv"
SKIP = {"demo", "reporting", "data_quality", "metadata"}
# column = 'Value' and column IN ('A', 'B') in model SQL
EQUALS = re.compile(r"\b([A-Za-z_]+)\)?\s*(?:=|<>|!=)\s*'([A-Za-z][A-Za-z0-9 _/-]*)'")
AMONG = re.compile(r"\b([A-Za-z_]+)\)?\s+(?:NOT\s+)?IN\s*\(\s*('[^()]*')\s*\)", re.I)
READS = re.compile(r"(?:(?:ref|live)\('|source\('pub_\w+',\s*')(\w+)'\)")


@dataclass
class Contract:
    """What the models expect of one feed table."""

    key: list[str] = field(default_factory=list)
    links: dict[str, str] = field(default_factory=dict)  # column -> target model
    codes: dict[str, str] = field(default_factory=dict)  # column -> code set
    # Links on several columns at once: (columns, target model).
    pairs: list[tuple[list[str], str]] = field(default_factory=list)


class _AnyCall:
    """Stands in for a package namespace such as ``dbt``."""

    def __getattr__(self, name: str) -> object:
        """Every member is a function returning nothing."""
        return lambda *_, **__: ""


class _Recorder:
    """Stand-ins for the model macros that note what they are given."""

    def __init__(self) -> None:
        """Start with nothing seen."""
        self.feed = ""
        self.found: list[tuple[str, list, dict, list]] = []
        self.pairs: list[tuple[str, list[str], str]] = []

    def read_feed(self, domain: str, table: str) -> str:
        """Note which feed table the model reads."""
        self.feed = f"{domain}.{table}"
        return self.feed

    def record(self, source: str, key: list, kwargs: dict) -> str:
        """Note a model's key, links and codes."""
        links = {
            str(link["ids"][0]): str(link["model"]) for link in kwargs.get("links", [])
        }
        self.pairs += [
            (source, [str(i) for i in link["ids"]], str(link["model"]))
            for link in kwargs.get("links", [])
            if len(link["ids"]) > 1
        ]
        # A self link is (key column, id columns) and points back at this feed.
        links |= {str(ids[0]): "" for _, ids in kwargs.get("self_links", [])}
        self.found.append((source, key, links, kwargs.get("codes", [])))
        return ""

    def environment(self) -> jinja2.Environment:
        """A Jinja environment holding the stand-ins."""
        env = jinja2.Environment(extensions=["jinja2.ext.do"])  # noqa: S701 - SQL
        env.globals.update(
            feed=self.read_feed,
            dbt=_AnyCall(),
            ref=lambda *_: "",
            history_dimension=lambda _, source, __, key, *___, **kw: self.record(
                source, key, kw
            ),
            type1_dimension=lambda source, _, key, *__, **kw: self.record(
                source, key, kw
            ),
            fact_model=lambda source, _, key, *__, **kw: self.record(source, key, kw),
        )
        names = "config var env_var grain_key business_key sql_text date_key "
        names += "safe_divide name_of hour_in fx_rate fx_join retail_period "
        names += "reporting_currency label_for_hour iso_day_of_week iso_week "
        names += "date_from_key latest_rows dq_status scd2_stg"
        for name in names.split():
            env.globals.setdefault(name, lambda *_, **__: "")
        return env


def read_contracts() -> tuple[dict[str, Contract], dict[str, str]]:
    """``(contract by feed table, feed table by model name)``."""
    contracts: dict[str, Contract] = {}
    models: dict[str, str] = {}
    paths = sorted(layout.model_files("*.sql"))
    for path in paths:
        if layout.project_of(path) in SKIP:
            continue
        text = path.read_text("utf-8")
        if "feed(" not in text:
            continue
        recorder = _Recorder()
        try:
            recorder.environment().from_string(text).render()
        except jinja2.TemplateError:
            continue
        for feed, key, links, codes in recorder.found:
            models.setdefault(path.stem, feed)
            contract = contracts.setdefault(feed, Contract())
            if not contract.key:
                contract.key = [c for c in key if c != "source_system"]
            contract.links.update(links)
            contract.codes.update(dict(codes))
        for feed, ids, target in recorder.pairs:
            contracts[feed].pairs.append((ids, target))
    return contracts, models


def compared_values(models: dict[str, str]) -> dict[str, dict[str, list[str]]]:
    """The values models compare each feed column with, by feed table.

    A model compares the columns of what it reads, so a value counts for every feed
    behind a model it refers to, and for the feed it reads itself. Sample data drawn
    from these reaches the branches that look for them.

    Args:
        models: feed table by model name, as ``read_contracts`` returns it.
    """
    found: dict[str, dict[str, set[str]]] = {}
    for path in sorted(layout.model_files("*.sql")):
        text = path.read_text("utf-8")
        pairs = [(column, value) for column, value in EQUALS.findall(text)]
        for column, listed in AMONG.findall(text):
            pairs += [(column, value) for value in re.findall(r"'([^']*)'", listed)]
        read = {models.get(name) for name in [*READS.findall(text), path.stem]}
        for feed in read - {None}:
            for column, value in pairs:
                found.setdefault(feed, {}).setdefault(column.lower(), set()).add(value)
    return {
        feed: {column: sorted(values) for column, values in columns.items()}
        for feed, columns in found.items()
    }


def code_values() -> dict[str, list[str]]:
    """The standard values of each code set."""
    values: dict[str, list[str]] = {}
    with CODES.open(encoding="utf-8", newline="") as handle:
        for row in csv.DictReader(handle):
            values.setdefault(row["code_set"], []).append(row["standard_value"])
    return values
