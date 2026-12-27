"""Read what a report does from its SQL: the grain, the columns and how each one is worked out.

The reports are Jinja over Snowflake SQL. This renders one with stand-ins for the dbt functions (``ref``, ``live``,
``var``; any other macro becomes a one-row subquery named after the macro), parses the outermost ``SELECT`` with
sqlglot and lists its columns. It needs no database and no dbt run, so ``generate_docs.py`` can use it on its own.

    python report_docs.py dt_finance_pl_monthly     # print one report
    python report_docs.py                           # how many reports could be read
"""

from __future__ import annotations

import logging
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

import jinja2
import sqlglot
from sqlglot import expressions as exp

LOG = logging.getLogger("report_docs")
PROJECT = Path(__file__).resolve().parent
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

MACRO_MARK = "macro_"  # a macro call renders as (SELECT 1 AS macro_<name>)
PLACEHOLDER = re.compile(r"\(SELECT 1 AS macro_(\w+)\)", re.IGNORECASE)


class MacroStub(jinja2.ChainableUndefined):
    """Any dbt macro the renderer does not know: calling it leaves a marker with its name."""

    def __call__(self, *_args: object, **_kwargs: object) -> str:  # type: ignore[override]
        """Render as a subquery that names the macro."""
        return f"(SELECT 1 AS {MACRO_MARK}{self._undefined_name})"

    def __str__(self) -> str:
        """Render as nothing when used as a value."""
        return ""


@dataclass
class Column:
    """One column a report returns."""

    name: str
    expression: str  # the SQL that produces it, as written
    measure: bool = False  # an aggregate or a window function
    macros: list[str] = field(default_factory=list)
    passthrough: bool = False  # a bare column of the same name
    meaning: str = (
        ""  # the calculation in plain words, empty when it has an unknown shape
    )


@dataclass
class Report:
    """What can be read about a report from its SQL."""

    name: str
    path: Path
    comment: str  # the comment at the top of the file
    reads: list[str]
    grain: list[str]  # the GROUP BY columns, as written
    columns: list[Column]
    note: str = ""  # why the columns could not be listed, if they could not


def environment() -> jinja2.Environment:
    """A Jinja environment where the dbt functions give back plain names."""
    env = jinja2.Environment(undefined=MacroStub, autoescape=False)  # noqa: S701
    env.globals.update(
        ref=lambda name, *_: name,
        source=lambda _, name: name,
        live=lambda name: name,
        config=lambda *_args, **_kwargs: "",
        var=lambda _, default="": default,
        is_incremental=lambda: False,
    )
    return env


LONE_MACRO = re.compile(
    r"^[ \t]*\{\{-?\s*(\w+)\((?:[^{}]|\{[^{]|\}[^}])*?\)\s*-?\}\}[ \t]*$", re.MULTILINE
)


def clause_macros(text: str) -> str:
    """A macro alone on its line stands for a whole clause, such as a join: leave a comment in its place."""
    keep = {"ref", "live", "source", "config"}
    return LONE_MACRO.sub(
        lambda m: (
            m.group(0) if m.group(1) in keep else f"/* {MACRO_MARK}{m.group(1)} */"
        ),
        text,
    )


def leading_comment(text: str) -> str:
    """The comment lines at the top of a file, joined, without the provenance line."""
    lines: list[str] = []
    for line in text.splitlines():
        if line.startswith("--"):
            lines.append(line[2:].strip())
        elif line.strip() or lines:
            break
    kept = [x for x in lines if not x.startswith("From sql_scripts/")]
    return " ".join(kept).strip()


MODEL_NAME = re.compile(
    r"""['"]((?:fact|dim|stg|ods|vw|dt|snap|bridge)_[a-z0-9_]+)['"]"""
)
SOURCE_NAME = re.compile(r"""source\(\s*['"][^'"]+['"]\s*,\s*['"]([a-z0-9_]+)['"]""")


def reads_of(text: str) -> list[str]:
    """The models a report names: in ``ref``, ``live``, ``source`` or as the argument of a helper macro."""
    found = SOURCE_NAME.findall(text) + MODEL_NAME.findall(text)
    return list(dict.fromkeys(found))


def outer_select(tree: exp.Expression) -> exp.Select | None:
    """The select that shapes the result: the first branch of a union, or the query itself."""
    node = tree
    while isinstance(node, exp.Union):
        node = node.this
    return node if isinstance(node, exp.Select) else None


TIME_WORDS = ("date", "time", "month", "week", "day", "_at", "year", "quarter")
SMALL = {
    "id": "ID",
    "pct": "percentage",
    "qty": "quantity",
    "avg": "average",
    "amt": "amount",
    "num": "number",
}


def humanise(name: str) -> str:
    """A column name as words: ``gross_margin_pct`` becomes ``gross margin percentage``."""
    parts = re.sub(r"^[a-z]\w*\.", "", name.lower()).split("_")
    return " ".join(SMALL.get(part, part) for part in parts if part)


def is_time(name: str) -> bool:
    """Whether a column name reads as a date or a time."""
    return any(word in name.lower() for word in TIME_WORDS)


def say(node: exp.Expression | None) -> str | None:  # noqa: C901, PLR0911, PLR0912
    """A calculation in plain words, or ``None`` when it has a shape this does not know."""
    if node is None:
        return None
    match node:
        case exp.Paren():
            inner = say(node.this)
            simple = isinstance(node.this, exp.Column | exp.Literal)
            return inner if simple or inner is None else f"({inner})"
        case exp.Column():
            return humanise(node.name)
        case exp.Literal():
            return node.name if not node.is_string else f"'{node.name}'"
        case exp.Count():
            inner = node.this
            if isinstance(inner, exp.Star) or inner is None:
                return "number of rows"
            if isinstance(inner, exp.Distinct):
                return f"number of distinct {say(inner.expressions[0]) if inner.expressions else 'values'}"
            return f"number of rows with {say(inner)}"
        case exp.Sum():
            return f"total {say(node.this)}"
        case exp.Avg():
            return f"average {say(node.this)}"
        case exp.Min() | exp.Max():
            low = isinstance(node, exp.Min)
            what = say(node.this) or ""
            time = is_time(what.replace(" ", "_"))
            return (
                f"{'earliest' if low else 'latest'} {what}"
                if time
                else f"{'lowest' if low else 'highest'} {what}"
            )
        case exp.Div():
            denominator = node.expression
            if isinstance(denominator, exp.Nullif):
                return f"{say(node.this)} divided by {say(denominator.this)} (empty when that is zero)"
            return f"{say(node.this)} divided by {say(denominator)}"
        case exp.Sub():
            return f"{say(node.this)} less {say(node.expression)}"
        case exp.Add():
            return f"{say(node.this)} plus {say(node.expression)}"
        case exp.Mul():
            return f"{say(node.this)} multiplied by {say(node.expression)}"
        case exp.Coalesce():
            rest = [say(x) for x in node.expressions]
            return (
                f"{say(node.this)}, or {' / '.join(r or '' for r in rest)} when empty"
            )
        case exp.Cast():
            return say(node.this)
        case exp.Abs():
            return f"size of {say(node.this)}, ignoring sign"
        case exp.Round():
            return f"{say(node.this)}, rounded"
        case exp.DateTrunc():
            unit = node.args.get("unit")
            return f"first day of the {unit.name.lower() if unit else 'period'} of {say(node.this)}"
        case exp.Subquery():
            marks = PLACEHOLDER.findall(node.sql(dialect="snowflake"))
            return f"given by the {marks[0]} macro" if marks else None
        case exp.Case():
            return explain_case(node)
        case exp.If():
            then, other = say(node.args.get("true")), say(node.args.get("false"))
            return f"{then} when {condition(node.this)}, otherwise {other or 'empty'}"
        case exp.CountIf():
            return f"number of rows where {condition(node.this)}"
        case exp.CurrentDate():
            return "today's date"
        case exp.CurrentTimestamp():
            return "the time the report was last refreshed"
        case exp.DateDiff():
            unit = node.args.get("unit")
            return f"number of {unit.name.lower() if unit else 'day'}s from {say(node.expression)} to {say(node.this)}"
        case exp.TimestampTrunc():
            unit = node.args.get("unit")
            return f"first day of the {unit.name.lower() if unit else 'period'} of {say(node.this)}"
        case exp.Greatest():
            return "highest of " + " and ".join(
                say(x) or "" for x in [node.this, *node.expressions]
            )
        case exp.Least():
            return "lowest of " + " and ".join(
                say(x) or "" for x in [node.this, *node.expressions]
            )
        case _:
            return None


def explain_case(node: exp.Case) -> str | None:
    """A CASE as words, for the shapes that read naturally."""
    ifs = node.args.get("ifs") or []
    default = node.args.get("default")
    if len(ifs) == 1:
        when, then = ifs[0].this, say(ifs[0].args.get("true"))
        other = say(default) if default is not None else "empty"
        return f"{then} when {condition(when)}, otherwise {other}"
    return None


def condition(node: exp.Expression) -> str:  # noqa: PLR0911
    """A test in plain words."""
    match node:
        case exp.EQ():
            return f"{say(node.this)} is {say(node.expression)}"
        case exp.NEQ():
            return f"{say(node.this)} is not {say(node.expression)}"
        case exp.GT():
            return f"{say(node.this)} is above {say(node.expression)}"
        case exp.GTE():
            return f"{say(node.this)} is {say(node.expression)} or above"
        case exp.LT():
            return f"{say(node.this)} is below {say(node.expression)}"
        case exp.LTE():
            return f"{say(node.this)} is {say(node.expression)} or below"
        case exp.And():
            return f"{condition(node.this)} and {condition(node.expression)}"
        case exp.Or():
            return f"{condition(node.this)} or {condition(node.expression)}"
        case exp.Not():
            return f"not ({condition(node.this)})"
        case exp.Is():
            return f"{say(node.this)} is {say(node.expression) or 'empty'}"
        case exp.Between():
            return (
                f"{say(node.this)} is between {say(node.args.get('low'))} "
                f"and {say(node.args.get('high'))}"
            )
        case exp.In():
            items = ", ".join(str(say(e)) for e in node.expressions)
            return f"{say(node.this)} is one of {items}"
        case exp.Null():
            return "empty"
        case _:
            return node.sql(dialect="snowflake")


def sentence(text: str) -> str:
    """Start with a capital and end with a full stop."""
    text = text.strip()
    return (text[:1].upper() + text[1:]).rstrip(".") + "."


def describe_column(item: exp.Expression) -> Column:
    """One item of the select list as a column."""
    name = item.alias_or_name or item.sql(dialect="snowflake")
    inner = item.this if isinstance(item, exp.Alias) else item
    text = inner.sql(dialect="snowflake", pretty=False)
    marks = PLACEHOLDER.findall(text)
    measure = bool(inner.find(exp.AggFunc, exp.Window))
    bare = isinstance(inner, exp.Column) and inner.name.lower() == name.lower()
    said = say(inner)
    meaning = sentence(said) if said and not bare else ""
    return Column(name, text, measure, marks, bare, meaning)


def read(path: Path) -> Report:
    """Read one report.

    Args:
        path: the model's ``.sql`` file.

    Returns:
        What could be read; ``note`` says why when the columns could not be listed.
    """
    source = path.read_text("utf-8")
    report = Report(path.stem, path, leading_comment(source), reads_of(source), [], [])
    try:
        rendered = environment().from_string(clause_macros(source)).render()
        try:
            tree = sqlglot.parse_one(rendered, read="snowflake")
        except sqlglot.errors.SqlglotError:
            # a stand-in macro can leave a clause the strict parser rejects; the select list is still readable
            tree = sqlglot.parse_one(
                rendered, read="snowflake", error_level=sqlglot.ErrorLevel.IGNORE
            )
    except (jinja2.TemplateError, sqlglot.errors.SqlglotError) as error:
        report.note = f"not parsed: {str(error)[:80]}"
        return report
    select = outer_select(tree)
    if select is None:
        report.note = "not a select"
        return report
    group = select.args.get("group")
    if group:
        items = select.expressions
        report.grain = [
            items[int(e.name) - 1].alias_or_name
            if isinstance(e, exp.Literal)
            and not e.is_string
            and int(e.name) <= len(items)
            else e.sql(dialect="snowflake")
            for e in group.expressions
        ]
    for item in select.expressions:
        if isinstance(item, exp.Star) or (
            isinstance(item, exp.Column) and isinstance(item.this, exp.Star)
        ):
            report.note = "returns every column of its source"
            continue
        report.columns.append(describe_column(item))
    return report


def reports() -> list[Path]:
    """The report model files, in name order."""
    return sorted(
        p
        for p in layout.project_models("reporting").rglob("*.sql")
        if "target" not in p.parts
    )


def main() -> int:
    """Print one report, or count how many can be read."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    wanted = sys.argv[1:]
    found = [read(p) for p in reports() if not wanted or p.stem in wanted]
    if wanted:
        for report in found:
            LOG.info("%s | grain: %s | %s", report.name, report.grain, report.note)
            for column in report.columns:
                LOG.info(
                    "  %-32s %s %s",
                    column.name,
                    "[measure]" if column.measure else "         ",
                    column.expression[:110],
                )
        return 0
    bad = [r for r in found if r.note.startswith("not")]
    empty = [r for r in found if not r.columns and not r.note.startswith("not")]
    LOG.info(
        "%d reports: %d read, %d not parsed, %d without a column list, %d columns",
        len(found),
        len(found) - len(bad) - len(empty),
        len(bad),
        len(empty),
        sum(len(r.columns) for r in found),
    )
    for report in bad + empty:
        LOG.info("  %-40s %s", report.name, report.note)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
