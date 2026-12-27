"""Write the roles of the composite models.

Per domain, access roles hold the grants and job roles are built from them::

    <D>_REPORT_READ     reports                          -> <D>_USER
    <D>_READ_MASKED     reports, dimensions and facts    -> <D>_LEAD
    <D>_READ_UNMASKED   the same, personal data in clear -> <D>_MANAGER
    <D>_WRITE_MASKED    insert, update, delete           -> <D>_ADMIN
    <D>_WRITE_UNMASKED  the same, in the clear           -> DATA_PLATFORM_ADMIN

The masking policies show a value in the clear to ``<D>_READ_UNMASKED`` of the domain that owns the table. No
business role reads staging or history. Grants are given on what exists and on what comes later, so a table a
build replaces keeps them. Run this after adding a domain; ``tests/test_roles.py`` fails until you do.
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path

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
import environments  # noqa: E402

LOG = logging.getLogger("generate_roles")
OUT = (
    layout.SOLUTIONS.parent
    / "sql_scripts/90_DEMO_DB/DBT_COMPOSITE/V004__roles/V02009__DBT_COMPOSITE_DOMAIN_ROLES.sql"
)
NOT_DOMAINS = {"DEMO", "OPS", "METADATA"}  # sample data and the run tables
PART_OF = {
    "SHARED": "CUSTOMERS"
}  # conformed customer tables belong to the customer domain
KINDS = ("TABLES", "VIEWS", "DYNAMIC TABLES")


def domains(prefix: str = "") -> dict[str, dict[str, list[str]]]:
    """Each domain with its ``core`` (dimensions and facts) and ``reports`` schemas.

    A domain's name carries the environment's role prefix, because only role names are built from it.
    """
    found: dict[str, dict[str, list[str]]] = {}
    for schema in sorted(set(layout.schemas().values())):
        if schema.endswith("_STG"):
            continue
        name = schema.removesuffix("_RPT")
        if name in NOT_DOMAINS:
            continue
        entry = found.setdefault(
            prefix + PART_OF.get(name, name), {"core": [], "reports": []}
        )
        entry["reports" if schema.endswith("_RPT") else "core"].append(schema)
    return found


def access_roles(domain: str, schemas: dict[str, list[str]]) -> list[str]:
    """The access roles a domain has: only those with something to grant."""
    roles = ["READ_MASKED", "READ_UNMASKED"]
    if schemas["reports"]:
        roles.insert(0, "REPORT_READ")
    if schemas["core"]:
        roles += ["WRITE_MASKED", "WRITE_UNMASKED"]
    return [f"{domain}_{r}" for r in roles]


def job_roles(domain: str, schemas: dict[str, list[str]]) -> dict[str, str]:
    """``job role -> the access role it holds``."""
    jobs = {
        f"{domain}_LEAD": f"{domain}_READ_MASKED",
        f"{domain}_MANAGER": f"{domain}_READ_UNMASKED",
    }
    if schemas["reports"]:
        jobs[f"{domain}_USER"] = f"{domain}_REPORT_READ"
    if schemas["core"]:
        jobs[f"{domain}_ADMIN"] = f"{domain}_WRITE_MASKED"
    return jobs


def inherited(domain: str, schemas: dict[str, list[str]]) -> list[tuple[str, str]]:
    """``(role granted, role that receives it)`` among a domain's access roles."""
    pairs = []
    if schemas["reports"]:
        pairs.append((f"{domain}_REPORT_READ", f"{domain}_READ_MASKED"))
    pairs.append((f"{domain}_READ_MASKED", f"{domain}_READ_UNMASKED"))
    if schemas["core"]:
        pairs += [
            (f"{domain}_READ_MASKED", f"{domain}_WRITE_MASKED"),
            (f"{domain}_WRITE_MASKED", f"{domain}_WRITE_UNMASKED"),
            (f"{domain}_READ_UNMASKED", f"{domain}_WRITE_UNMASKED"),
        ]
    return pairs


def schema_grants(
    target: str, role: str, privileges: str, kinds: tuple[str, ...]
) -> list[str]:
    """Privileges on a schema's objects (``database.schema``), those there now and those to come."""
    out = [f"GRANT USAGE ON SCHEMA {target} TO ROLE {role};"]
    for kind in kinds:
        out.extend(
            f"GRANT {privileges} ON {scope} {kind} IN SCHEMA {target} TO ROLE {role};"
            for scope in ("ALL", "FUTURE")
        )
    return out


def domain_grants(
    domain: str, schemas: dict[str, list[str]], env: environments.Environment
) -> list[str]:
    """What each access role of one domain is granted directly."""
    base = f"{domain}_REPORT_READ" if schemas["reports"] else f"{domain}_READ_MASKED"
    out = [
        f"GRANT USAGE ON DATABASE {env.database} TO ROLE {base};",
        f"GRANT USAGE ON WAREHOUSE {env.warehouse} TO ROLE {base};",
    ]
    for schema in schemas["reports"]:
        out += schema_grants(
            f"{env.database}.{schema}", f"{domain}_REPORT_READ", "SELECT", KINDS
        )
    for schema in schemas["core"]:
        out += schema_grants(
            f"{env.database}.{schema}", f"{domain}_READ_MASKED", "SELECT", KINDS
        )
        out += schema_grants(
            f"{env.database}.{schema}",
            f"{domain}_WRITE_MASKED",
            "INSERT, UPDATE, DELETE",
            ("TABLES",),
        )
    return out


def script(env: environments.Environment | None = None) -> str:
    """The whole deployment script for one environment (the default when none is given)."""
    env = env or environments.current()
    name = OUT.name if env.is_default_naming else f"{env.name}_{OUT.name}"
    bar = "-- " + "=" * 77
    found = domains(env.role_prefix)
    out = [
        bar,
        f"-- Script   : {name}",
        "-- Purpose  : Access and job roles per domain. Generated by",
        "--            dbt_composite/generate_roles.py; do not edit by hand.",
        "-- Author   : Elliott Fairhall",
        "-- Date     : 2026-12-20",
        bar,
        "",
        "USE ROLE SYSADMIN;",
        "",
    ]
    out.extend(
        f"CREATE SCHEMA IF NOT EXISTS {env.database}.{schema};"
        for schema in sorted(
            s for d in found.values() for s in d["core"] + d["reports"]
        )
    )
    out += ["", "USE ROLE SECURITYADMIN;", ""]
    out.extend(
        f"GRANT OWNERSHIP ON SCHEMA {env.database}.{schema} TO ROLE {env.dbt_role} COPY CURRENT GRANTS;"
        for schema in sorted(
            s for d in found.values() for s in d["core"] + d["reports"]
        )
    )
    out += [
        "",
        f"CREATE ROLE IF NOT EXISTS {env.admin_role};",
        f"GRANT ROLE {env.admin_role} TO ROLE SYSADMIN;",
    ]
    for domain, schemas in found.items():
        jobs = job_roles(domain, schemas)
        out += ["", f"-- {domain}"]
        out += [
            f"CREATE ROLE IF NOT EXISTS {r};"
            for r in [*access_roles(domain, schemas), *jobs]
        ]
        out += [f"GRANT ROLE {a} TO ROLE {b};" for a, b in inherited(domain, schemas)]
        out += [f"GRANT ROLE {access} TO ROLE {job};" for job, access in jobs.items()]
        out += [f"GRANT ROLE {job} TO ROLE SYSADMIN;" for job in jobs]
        if schemas["core"]:
            out.append(f"GRANT ROLE {domain}_WRITE_UNMASKED TO ROLE {env.admin_role};")
        else:
            out.append(f"GRANT ROLE {domain}_READ_UNMASKED TO ROLE {env.admin_role};")
        out += domain_grants(domain, schemas, env)
    return "\n".join(out) + "\n"


def main() -> int:
    """Write the script."""
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    env = environments.default()
    OUT.write_text(script(env), "utf-8")
    LOG.info("wrote %s: %d domains", OUT.name, len(domains()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
