"""Write one entity relationship diagram per domain in docs/erd/ from the dbt manifest.

Each diagram shows the dimensions and facts of one domain and the dimensions they link to in other
domains. The links are the ``relationships`` tests, so a link that is tested is a link that is drawn::

    dbt parse
    python generate_erd.py

It needs the manifest from ``dbt parse`` (in ``target/``) and the ``dbterd`` package
(``pip install dbterd``). Run it after changing a link, then commit docs/erd/.
"""

from __future__ import annotations

import argparse
import json
import logging
import re
import shutil
import subprocess
import sys
from pathlib import Path

LOG = logging.getLogger("generate_erd")
PROJECT = Path(__file__).resolve().parent
SHAPES = ("dim_", "fact_", "bridge_")
SKIPPED_FOLDERS = {"reporting", "demo"}
MODEL_DEPTH = 3  # models/<domain>/<file>.sql
SECTOR_DEPTH = 4  # models/sectors/<sector>/<file>.sql


def domain_of(path: str) -> str | None:
    """Domain a model belongs to, from its path: the folder under models/, or the sector's name.

    Args:
        path: path of the model file, such as ``models/orders/fact_order.sql``.

    Returns:
        The domain, or None for a model that is not drawn.
    """
    parts = Path(path).parts
    if len(parts) < MODEL_DEPTH or parts[0] != "models" or parts[1] in SKIPPED_FOLDERS:
        return None
    if parts[1] == "sectors":
        return parts[2] if len(parts) >= SECTOR_DEPTH else None
    return parts[1]


def load_manifest(target: Path) -> dict:
    """Read manifest.json from a dbt target folder.

    Args:
        target: folder `dbt parse` wrote to.

    Returns:
        The parsed manifest.

    Raises:
        SystemExit: when there is no manifest to read.
    """
    path = target / "manifest.json"
    if not path.exists():
        LOG.error("No %s: run `dbt parse` first.", path)
        raise SystemExit(1)
    manifest: dict = json.loads(path.read_text("utf-8"))
    return manifest


def read_links(
    manifest: dict,
) -> tuple[dict[str, str], dict[str, str], set[tuple[str, str]]]:
    """Models to draw, and the tested links between them.

    Args:
        manifest: the parsed manifest.

    Returns:
        The domain of each drawn model, the manifest ID of each, and (child, parent) pairs for each
        relationships test.
    """
    domains: dict[str, str] = {}
    ids: dict[str, str] = {}
    names: dict[str, str] = {}
    for node in manifest["nodes"].values():
        if node["resource_type"] != "model" or not node["name"].startswith(SHAPES):
            continue
        domain = domain_of(node["original_file_path"].replace("\\", "/"))
        if domain:
            domains[node["name"]] = domain
            names[node["unique_id"]] = node["name"]
            ids[node["name"]] = node["unique_id"]
    links: set[tuple[str, str]] = set()
    for node in manifest["nodes"].values():
        if (
            node["resource_type"] != "test"
            or node.get("test_metadata", {}).get("name") != "relationships"
        ):
            continue
        child = names.get(node.get("attached_node", ""))
        parents = [
            names[n]
            for n in node["depends_on"]["nodes"]
            if n in names and n != node.get("attached_node")
        ]
        if child and parents and child != parents[0]:
            links.add((child, parents[0]))
    return domains, ids, links


def write_diagram(dbterd: str, target: Path, model_ids: list[str], out: Path) -> str:
    """Draw some models and their links as Mermaid text with dbterd.

    Args:
        dbterd: the dbterd executable.
        target: folder holding manifest.json.
        model_ids: manifest IDs of the models to draw (``model.<package>.<name>``).
        out: scratch file dbterd writes to.

    Returns:
        The Mermaid diagram.
    """
    command = [
        dbterd,
        "run",
        "-t",
        "mermaid",
        "-ad",
        str(target),
        "-o",
        str(out.parent),
        "-ofn",
        out.name,
        "-enf",
        "model",
        "--omit-columns",
    ]
    for model_id in model_ids:
        command += ["-s", f"exact:{model_id}"]
    subprocess.run(command, check=True, capture_output=True, text=True)  # noqa: S603
    return out.read_text("utf-8").strip()


def page(domain: str, models: list[str], extra: list[str], diagram: str) -> str:
    """Markdown for one domain's page.

    Args:
        domain: the domain's name.
        models: its dimensions and facts.
        extra: dimensions of other domains they link to.
        diagram: the Mermaid text.

    Returns:
        The page.
    """
    title = domain.replace("_", " ").capitalize()
    lines = [
        f"# {title}: relationships",
        "",
        f"The {len(models)} dimensions and facts of `{domain}`, and the dimensions in other domains they link to"
        + (f" ({', '.join(f'`{m}`' for m in extra)})." if extra else "."),
        "Each line is a `relationships` test on a key column. Generated by `generate_erd.py`; do not edit.",
        "",
        "```mermaid",
        diagram,
        "```",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    """Write docs/erd/ from the manifest.

    Returns:
        0 when the diagrams are written.
    """
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--target",
        type=Path,
        default=PROJECT / "target",
        help="folder holding manifest.json",
    )
    parser.add_argument(
        "--output", type=Path, default=PROJECT / "docs" / "erd", help="folder to write"
    )
    args = parser.parse_args()
    dbterd = shutil.which(
        "dbterd", path=str(Path(sys.executable).parent)
    ) or shutil.which("dbterd")
    if not dbterd:
        LOG.error("dbterd is not installed: pip install dbterd")
        return 1
    domains, ids, links = read_links(load_manifest(args.target))
    args.output.mkdir(parents=True, exist_ok=True)
    scratch = args.output / ".scratch.md"
    index = [
        "# Relationship diagrams",
        "",
        "One diagram per domain, generated from the tested links.",
        "",
        "| Domain | Dimensions and facts | Links |",
        "| --- | --- | --- |",
    ]
    written = 0
    for domain in sorted(set(domains.values())):
        own = sorted(m for m, d in domains.items() if d == domain)
        extra = sorted({p for c, p in links if c in own and p not in own})
        count = sum(1 for c, p in links if c in own and p in own + extra)
        if not count:
            continue
        diagram = write_diagram(
            dbterd, args.target, [ids[m] for m in own + extra], scratch
        )
        diagram = re.sub(r"\n{2,}", "\n", diagram)
        diagram = re.sub(
            r'^(\s*"[^"]+") \{\s*\}$', r"\1", diagram, flags=re.MULTILINE
        )  # entities drawn without columns
        (args.output / f"{domain}.md").write_bytes(
            page(domain, own, extra, diagram).encode("utf-8")
        )
        index.append(f"| [{domain}]({domain}.md) | {len(own)} | {count} |")
        written += 1
    scratch.unlink(missing_ok=True)
    (args.output / "README.md").write_bytes(("\n".join(index) + "\n").encode("utf-8"))
    LOG.info("%d diagrams written to %s", written, args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
