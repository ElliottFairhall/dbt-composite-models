"""Build the made-up sample data and load it into the feed tables on Snowflake.

The sample data is a DuckDB file shaped like the feeds the models read. It is random but
joined up, so the models and reports have rows to show; it is for testing, not analysis.

    python tools/load_sample_data.py build                  # write data/sample.duckdb
    python tools/load_sample_data.py load -c <connection>   # copy it into DBT_FEEDS_DB

The feed tables must exist first: ``python tools/dbt_pipeline.py deploy`` creates them from the
``feeds`` project's ``sources.yml``. ``load`` replaces the rows of tables that already hold
rows, so it asks first; ``--missing`` fills only the empty ones and leaves history alone.
"""

from __future__ import annotations

import argparse
import logging
import sys
from datetime import date
from pathlib import Path

LOG = logging.getLogger("load_sample_data")


def confirm_yes(_question: str) -> bool:
    """Answer yes when ``--yes`` was given.

    Args:
        _question: the question that would be asked.

    Returns:
        True.
    """
    return True


def ask(question: str) -> bool:
    """Ask the person running the command.

    Args:
        question: what will be replaced.

    Returns:
        True when they type ``y``.
    """
    return input(f"{question} [y/N] ").strip().lower() == "y"


def build(path: Path, force: bool) -> int:
    """Write the sample file.

    Args:
        path: where to write it.
        force: replace a file that exists.

    Returns:
        0.
    """
    import sample_data  # noqa: PLC0415 - needs DuckDB and pandas, so imported on use

    for table, rows in sample_data.build(path, date.today(), force).items():
        LOG.info("%7d rows  %s", rows, table)
    LOG.info("Written to %s", path)
    return 0


def load(path: Path, args: argparse.Namespace) -> int:
    """Copy the sample file into the feed tables.

    Args:
        path: the sample file.
        args: the parsed command line.

    Returns:
        0 when loaded, 1 when nothing was changed.
    """
    import sample_transfer  # noqa: PLC0415 - needs the connector, so imported on use

    if not path.exists():
        LOG.error("No %s: run 'build' first.", path)
        return 1
    session = sample_transfer.connect(args.connection)
    try:
        done = sample_transfer.load(
            session,
            path,
            confirm_yes if args.yes else ask,
            args.database,
            only_missing=args.missing,
        )
    finally:
        session.close()
    return 0 if done else 1


def main() -> int:
    """Run the command.

    Returns:
        The exit code.
    """
    parser = argparse.ArgumentParser(
        description="Build the sample data and load it into the feed tables."
    )
    sub = parser.add_subparsers(dest="action", required=True)
    make = sub.add_parser("build", help="write the sample file")
    make.add_argument("--file", type=Path)
    make.add_argument("--force", action="store_true", help="replace an existing file")
    send = sub.add_parser("load", help="copy the sample file into Snowflake")
    send.add_argument("--file", type=Path)
    send.add_argument("-c", "--connection", required=True)
    send.add_argument("--database", default="DBT_FEEDS_DB")
    send.add_argument("--missing", action="store_true", help="fill only empty tables")
    send.add_argument("--yes", action="store_true", help="do not ask before replacing")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    import sample_data  # noqa: PLC0415

    path = args.file or sample_data.DEFAULT_FILE
    return build(path, args.force) if args.action == "build" else load(path, args)


if __name__ == "__main__":
    sys.exit(main())
