"""Drive the sample batches on DuckDB and check that facts and dimensions work together.

Run from anywhere with dbt-core and dbt-duckdb installed::

    python run_scenarios.py

Databases, logs and compiled files go to a new temporary directory.
"""

from __future__ import annotations

import json
import logging
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import duckdb
import flatten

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

LOG = logging.getLogger("composite_scenarios")
CUSTOMER_SERVICE = ["customer_service", "customer"]  # the domains with sample data
FAILURES: list[str] = []
CHECKS: list[str] = []


class Run:
    """One empty warehouse that batches are loaded into."""

    def __init__(self, split: bool = False, **variables: object) -> None:
        """Create an empty directory for the databases.

        Args:
            split: run the projects as they are, one dbt run each in build order. By default the projects are
                put back together in a folder of their own and run as one (``flatten.py``), which is much
                faster and gives the same tables; the checks about the split itself ask for ``split=True``.
            variables: the dbt variables.
        """
        self.work = Path(tempfile.mkdtemp(prefix="composite_"))
        self.variables = variables
        self.output = ""
        self.flat = None if split else flatten.flatten(self.work / "flat")
        if not (PROJECT / "dbt_packages" / "dbt_utils").exists():
            self._dbt("deps", 1, PROJECT, "target")

    def dbt(self, command: str, batch: int) -> bool:
        """Run a dbt command for the batches that have arrived; True when every project succeeded.

        The models are split into projects that build into the same database, so a command that builds or
        reads models runs in each project in build order, the project still holding the rest last. Commands
        that belong to one project (``deps``, ``run-operation``, ``source``) run there only.
        """
        word = command.split(maxsplit=1)[0]
        if self.flat is not None:
            return word == "deps" or self._dbt(command, batch, self.flat, "target")
        if word == "deps":
            jobs = [(PROJECT, "target")]
        elif word == "source":
            jobs = [(layout.PROJECTS / layout.FEEDS_PROJECT, "target_feeds")]
        else:
            jobs = [
                (layout.PROJECTS / name, f"target_{name}")
                for name in layout.build_order()
                if (layout.PROJECTS / name / "dbt_project.yml").exists()
            ]
            jobs.append((PROJECT, "target"))
        for _, target in jobs:
            (self.work / target / "run_results.json").unlink(missing_ok=True)
        outputs: list[str] = []
        ok = True
        for project_dir, target in jobs:
            ok &= self._dbt(command, batch, project_dir, target)
            outputs.append(self.output)
        self.output = "".join(outputs)
        return ok

    def _dbt(self, command: str, batch: int, project_dir: Path, target: str) -> bool:
        """Run a dbt command in one project; True on success."""
        executable = shutil.which("dbt", path=str(Path(sys.executable).parent))
        arguments = [
            executable or "dbt",
            *command.split(),
            "--project-dir",
            str(project_dir),
            "--profiles-dir",
            str(PROJECT),
            "--target-path",
            str(self.work / target),
            "--log-path",
            str(self.work / "logs"),
            "--vars",
            json.dumps(
                {
                    "batch": batch,
                    "domains": CUSTOMER_SERVICE,
                    "reporting": False,
                    **self.variables,
                }
            ),
        ]
        env = {
            **os.environ,
            "COMPOSITE_DB_DIR": self.work.as_posix(),
            "DBT_SEND_ANONYMOUS_USAGE_STATS": "false",
        }
        arguments += self.leave_out(command)
        if command.split(maxsplit=1)[0] == "deps":
            # deps takes no target path or variables; passing them is an error, so a fresh clone never got its packages
            arguments = arguments[:2] + [
                "--project-dir",
                str(project_dir),
                "--profiles-dir",
                str(PROJECT),
            ]
        done = subprocess.run(
            arguments, check=False, env=env, capture_output=True, text=True
        )
        self.output = done.stdout
        if done.returncode:
            LOG.info(done.stdout[-3000:])
            LOG.info(done.stderr[-3000:])
        return done.returncode == 0

    def leave_out(self, command: str) -> list[str]:
        """Tests that point into a project that is switched off, which has no tables for them to find.

        A test whose parent model was switched off used to drop out by itself; one that points at another
        project's published table cannot know, so the tests that read a source of a project that is off are
        left out of the command.
        """
        domains = self.variables.get("domains", CUSTOMER_SERVICE)
        if (
            self.flat is not None
            or domains is None
            or command.split(maxsplit=1)[0] not in {"build", "test"}
        ):
            return []
        switched = {"shared": "customer"}
        off = [
            name
            for name in layout.build_order()
            if name not in {"feeds", "data_quality", "demo"}
            and switched.get(name, name) not in domains
        ]
        return [
            argument
            for name in off
            for argument in ("--exclude", f"*source_pub_{name}_*")
        ]

    def test_status(self) -> dict[str, str]:
        """Status of each test in the last command (pass, warn, fail, error), by name.

        Read from run_results.json, which dbt 1.x and dbt v2 both write; their console
        output differs.
        """
        status: dict[str, str] = {}
        for path in sorted(self.work.glob("target*/run_results.json")):
            for r in json.loads(path.read_text("utf-8"))["results"]:
                if r["unique_id"].startswith("test."):
                    status[r["unique_id"].split(".")[2]] = r["status"]
        return status

    def tests_with(self, fragment: str, statuses: set[str]) -> list[str]:
        """Names of the tests in the last command that contain a text and ended so."""
        return sorted(
            name
            for name, status in self.test_status().items()
            if fragment in name and status in statuses
        )

    def query(self, sql: str) -> list[tuple[object, ...]]:
        """Read from the warehouse."""
        with duckdb.connect(str(self.work / "composite.duckdb"), read_only=True) as db:
            rows: list[tuple[object, ...]] = db.execute(sql).fetchall()
        return rows

    def execute(self, sql: str) -> None:
        """Change the warehouse directly, to simulate damage."""
        with duckdb.connect(str(self.work / "composite.duckdb")) as db:
            db.execute(sql)


def check(label: str, actual: object, expected: object) -> None:
    """Record one assertion."""
    CHECKS.append(label)
    if actual == expected:
        LOG.info("  ok    %s", label)
        return
    FAILURES.append(label)
    LOG.info("  FAIL  %s: expected %r, got %r", label, expected, actual)


TICKET_AGENT = """
select t.ticket_id, a.agent_name, a.team_name
from fact_support_ticket as t
join dim_agent as a on a.agent_key = t.assigned_agent_key
order by t.ticket_id
"""
MESSAGE_TICKET = """
select m.message_id, t.ticket_id
from fact_ticket_message as m
left join fact_support_ticket as t on t.support_ticket_key = m.support_ticket_key
order by m.message_id
"""
WAITING = """
select ticket_id from fact_support_ticket where has_unresolved_link
union all
select message_id from fact_ticket_message where has_unresolved_link
order by 1
"""


def first_batch(run: Run) -> None:
    """Facts load even when something they point to has not arrived."""
    LOG.info("batch 1: first load")
    check("build and tests pass", run.dbt("build", 1), True)
    check(
        "a ticket whose agent is missing points to the unknown agent",
        run.query(TICKET_AGENT),
        [("T1", "Ann Agent", "Tier 1"), ("T2", None, None)],
    )
    check("two records are waiting", run.query(WAITING), [("M2",), ("T2",)])


def second_batch(run: Run) -> None:
    """Changes, new rows and a duplicate."""
    LOG.info("batch 2: changes")
    check("build and tests pass", run.dbt("build", 2), True)
    check(
        "old tickets keep the agent's old team; new tickets get the new one",
        run.query(TICKET_AGENT),
        [
            ("T1", "Ann Agent", "Tier 1"),
            ("T2", None, None),
            ("T4", "Ann Agent", "Escalations"),
        ],
    )
    check(
        "an updated ticket sent twice is one row with the new status",
        run.query(
            "select count(*), max(status) from fact_support_ticket where ticket_id = 'T1'"
        ),
        [(1, "solved")],
    )
    check(
        "a Type 1 rename overwrites the category",
        run.query(
            "select category_name from dim_ticket_category where category_id = 'CAT1'"
        ),
        [("Sign in",)],
    )
    check(
        "each interaction sees the customer's city at the time",
        run.query(
            "select i.interaction_id, c.city from fact_customer_interaction as i "
            "join dim_customer as c on c.customer_key = i.customer_key order by 1"
        ),
        [("I1", "Leeds"), ("I2", "York")],
    )


def third_batch(run: Run) -> None:
    """Records that arrive late are connected to facts loaded earlier."""
    LOG.info("batch 3: late arrivals")
    check("build and tests pass", run.dbt("build", 3), True)
    check(
        "the late agent is connected to the ticket that was waiting",
        run.query(TICKET_AGENT)[1],
        ("T2", "Bob Agent", "Tier 1"),
    )
    check(
        "the late ticket is connected to its message",
        run.query(MESSAGE_TICKET),
        [("M1", "T1"), ("M2", "T3"), ("M3", "T1")],
    )
    check("nothing is waiting", run.query(WAITING), [])


def snapshot(run: Run, tables: list[str]) -> list[list[str]]:
    """Every row of the named tables, in a stable order."""
    return [
        sorted(map(str, run.query(f"select * from {name}")))  # noqa: S608
        for name in tables
    ]


def rerun(run: Run) -> None:
    """The same data a second time changes nothing."""
    LOG.info("batch 3 again: rerun")
    tables = [
        "dim_agent",
        "dim_customer",
        "dim_ticket_category",
        "fact_support_ticket",
        "fact_ticket_message",
        "fact_customer_interaction",
    ]
    before = snapshot(run, tables)
    check("build and tests pass", run.dbt("build", 3), True)
    check(
        "every dimension and fact is identical", snapshot(run, tables) == before, True
    )


def damage_is_caught(run: Run) -> None:
    """The tests are only useful if a broken link fails them."""
    LOG.info("damaged data")
    run.execute(
        "update fact_support_ticket set assigned_agent_key = 'nonsense' where ticket_id = 'T1'"
    )
    check("a fact pointing nowhere fails the tests", run.dbt("test", 3), False)


def without_customers() -> None:
    """A composite model: the customer domain can be left out."""
    LOG.info("customer domain switched off")
    run = Run(split=True, domains=["customer_service"])
    check("build and tests pass", run.dbt("build", 3), True)
    check(
        "customer links are unknown and nothing waits for them",
        run.query(
            "select distinct customer_key, has_unresolved_link from fact_support_ticket"
        ),
        [("-1", False)],
    )
    check(
        "no customer dimension is built",
        run.query(
            "select count(*) from information_schema.tables where table_name = 'dim_customer'"
        ),
        [(0,)],
    )


def main() -> int:
    """Run every scenario and summarise."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(split=True)
    for scenario in (first_batch, second_batch, third_batch, rerun, damage_is_caught):
        scenario(run)
    without_customers()
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
