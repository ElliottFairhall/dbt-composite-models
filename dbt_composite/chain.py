"""Run the project as chained jobs: the domains one after another, in dependency order.

A domain is a folder under ``models/``. Each job builds one folder with ``dbt build --select
path:models/<domain>``; a model that reads another domain finds that domain already built. The
jobs follow the real dependencies, so a failed domain holds up only the domains that read it
(directly or through another), and the rest carry on.

A test belongs to the domain whose yml file defines it, and counts as a read of every domain it
touches. The tests under ``tests/`` that look across the whole project run in a last job.

Used by ``run_chain_check.py`` and by ``generate_tasks.py`` (the Snowflake task graph).
"""

from __future__ import annotations

from collections import defaultdict

CYCLE_MESSAGE = "domains depend on each other in a loop"
LAST_JOBS = ("reporting",)
MODEL_PATH_PARTS = 2  # models, then the domain folder, then the file


def domain_of(path: str) -> str | None:
    """The domain folder of a model file path such as ``models/orders/fact_order.sql``."""
    parts = path.split("/")
    return parts[1] if len(parts) > MODEL_PATH_PARTS and parts[0] == "models" else None


def graph(nodes: dict) -> dict[str, set[str]]:
    """For every domain, the other domains whose models it or its tests read.

    A test belongs to the domain whose yml file defines it, so a test that compares a fact with
    a dimension of another domain makes the fact's domain wait for that dimension's.
    """
    reads: dict[str, set[str]] = defaultdict(set)
    for node in nodes.values():
        if node["resource_type"] not in {"model", "test"}:
            continue
        mine = domain_of(node["original_file_path"])
        if mine is None:
            continue
        reads[mine]
        for parent in node["depends_on"]["nodes"]:
            other = nodes.get(parent)
            if other and other["resource_type"] == "model":
                theirs = domain_of(other["original_file_path"])
                if theirs and theirs != mine:
                    reads[mine].add(theirs)
    return dict(reads)


def order(reads: dict[str, set[str]]) -> list[str]:
    """Domains in an order where each comes after every domain it reads.

    Raises:
        ValueError: when domains read each other in a loop.
    """
    done: list[str] = []
    waiting = {d: set(r) for d, r in reads.items()}
    while waiting:
        ready = sorted(
            d
            for d, needs in waiting.items()
            if needs <= set(done) and d not in LAST_JOBS
        )
        if not ready:
            ready = sorted(
                d for d in waiting if d in LAST_JOBS and waiting[d] <= set(done)
            )
        if not ready:
            raise ValueError(f"{CYCLE_MESSAGE}: {sorted(waiting)}")
        done.append(ready[0])
        del waiting[ready[0]]
    return done


def held_up(reads: dict[str, set[str]], failed: set[str]) -> set[str]:
    """Domains that cannot run because a domain they read, directly or not, failed."""
    blocked = set(failed)
    changed = True
    while changed:
        changed = False
        for domain, needs in reads.items():
            if domain not in blocked and needs & blocked:
                blocked.add(domain)
                changed = True
    return blocked - failed


def command(domain: str) -> str:
    """The dbt command of one domain's job: its models and the tests its yml files define.

    ``cautious`` keeps out the tests of other domains that merely have a model of this one as a
    parent: they run in their own domain's job, once all their parents are built.
    """
    return f"build --select path:models/{domain} --indirect-selection cautious"


def plan(reads: dict[str, set[str]]) -> list[tuple[str, str]]:
    """Every job in order as (name, dbt command): seeds, each domain, the project-wide tests."""
    jobs = [("seeds", "seed")]
    jobs += [(d, command(d)) for d in order(reads)]
    jobs.append(("tests", "test --select test_type:singular"))
    return jobs
