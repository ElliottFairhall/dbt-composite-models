"""Put the split projects back together as one dbt project, in a folder of their own, to run the figure checks fast.

The models are separate projects. Building them takes one dbt run each, so a check that
runs a handful of commands pays for dozens of dbt start-ups. The figure checks are about what the models
calculate, not about where they live, so they run on this flat copy: every project's models in a folder per
project, the published sources turned back into refs. The checks that are about the split itself (the sample
check, the scenarios, the chain check, the CI rehearsal and the trial) run the projects as they are.

Nothing here is written into the repository: ``flatten(dest)`` fills a folder you give it::

    python flatten.py /tmp/flat
"""

from __future__ import annotations

import logging
import re
import shutil
import sys
from pathlib import Path

import yaml

HERE = Path(__file__).resolve().parent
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
import generate_projects  # noqa: E402

GENERATED = ("_published.yml", "_feeds.yml", "public.yml")
PUBLISHED_READ = re.compile(r"""source\(\s*'pub_\w+'\s*,\s*'(\w+)'\s*\)""")
QUOTED_TO = re.compile(r"""(\bto:\s*)"(ref\('\w+'\))\"""")
LOG = logging.getLogger("flatten")
ARGUMENTS = 2  # the script and the folder
SWITCH_NAME = {"shared": "customer"}
NO_SWITCH = {"feeds", "data_quality", "metadata", "reporting"}


def switch(project: str) -> str:
    """The expression that turns a project on or off."""
    if project == "demo":
        return "{{ var('demo_feeds', true) }}"
    if project.startswith(f"{layout.SECTORS}_"):
        sector = project.removeprefix(f"{layout.SECTORS}_")
        return f"{{{{ var('sectors', none) is none or '{sector}' in var('sectors') }}}}"
    name = SWITCH_NAME.get(project, project)
    return f"{{{{ var('domains', none) is none or '{name}' in var('domains') }}}}"


def copy_models(source: Path, target: Path) -> None:
    """Copy a models folder without the files generated for the split."""
    shutil.copytree(
        source, target, ignore=shutil.ignore_patterns(*GENERATED), dirs_exist_ok=True
    )


def unpublish(root: Path) -> None:
    """Turn every read of another project's published table back into a ref."""
    for path in root.rglob("*"):
        if (
            path.suffix in {".sql", ".yml"}
            and path.is_file()
            and "dbt_packages" not in path.parts
        ):
            text = path.read_text("utf-8")
            new = PUBLISHED_READ.sub(lambda m: f"ref('{m.group(1)}')", text)
            new = QUOTED_TO.sub(lambda m: m.group(1) + m.group(2), new)
            if new != text:
                path.write_text(new, "utf-8")


def project_file(dest: Path) -> None:
    """Write dbt_project.yml: the residual's settings with the switches of the projects put back."""
    config = yaml.safe_load((layout.RESIDUAL / "dbt_project.yml").read_text("utf-8"))
    config["macro-paths"] = [
        "core_macros",
        "core_generic",
        "scd2_macros",
        "scd2_generic",
    ]
    config["vars"].pop("published_by", None)
    config["vars"].update(generate_projects.extra_vars("metadata"))
    models = config["models"][layout.RESIDUAL_NAME]
    for path in layout.split_projects():
        name = path.name
        if name in NO_SWITCH:
            continue
        if name.startswith(f"{layout.SECTORS}_"):
            models.setdefault(layout.SECTORS, {})[
                name.removeprefix(f"{layout.SECTORS}_")
            ] = {"+enabled": switch(name)}
        else:
            models[name] = {"+enabled": switch(name)}
    config["seeds"] = {
        layout.RESIDUAL_NAME: {
            "+enabled": "{{ var('demo_feeds', true) }}",
            "reference": {"+enabled": True},
        }
    }
    (dest / "dbt_project.yml").write_text(
        yaml.safe_dump(config, sort_keys=False, width=200), "utf-8"
    )


def flatten(dest: Path) -> Path:
    """Fill ``dest`` with one dbt project made of all of them; return it.

    Args:
        dest: an empty or missing folder.
    """
    dest.mkdir(parents=True, exist_ok=True)
    models = dest / "models"
    copy_models(layout.RESIDUAL / "models", models)
    for path in layout.split_projects():
        name = path.name
        if name == layout.FEEDS_PROJECT:
            shutil.copy(path / "models" / "sources.yml", models / "sources.yml")
        elif name.startswith(f"{layout.SECTORS}_"):
            copy_models(
                path / "models",
                models / layout.SECTORS / name.removeprefix(f"{layout.SECTORS}_"),
            )
        else:
            copy_models(path / "models", models / name)
    seeds = dest / "seeds"
    if (layout.PROJECTS / "reference_data" / "seeds").is_dir():
        shutil.copytree(
            layout.PROJECTS / "reference_data" / "seeds",
            seeds / "reference",
            dirs_exist_ok=True,
        )
    if (layout.PROJECTS / "demo" / "seeds").is_dir():
        shutil.copytree(layout.PROJECTS / "demo" / "seeds", seeds, dirs_exist_ok=True)
    shutil.copytree(layout.RESIDUAL / "tests", dest / "tests", dirs_exist_ok=True)
    for folder, source in (
        ("core_macros", layout.SOLUTIONS / "composite_core" / "macros"),
        ("core_generic", layout.SOLUTIONS / "composite_core" / "tests" / "generic"),
        ("scd2_macros", layout.SOLUTIONS / "dbt_scd2" / "macros"),
        ("scd2_generic", layout.SOLUTIONS / "dbt_scd2" / "tests" / "generic"),
    ):
        shutil.copytree(source, dest / folder, dirs_exist_ok=True)
    for name in ("packages.yml", "package-lock.yml", "dbt-bouncer.yml"):
        if (layout.RESIDUAL / name).exists():
            shutil.copy(layout.RESIDUAL / name, dest / name)
    (dest / "dbt_packages").symlink_to(layout.RESIDUAL / "dbt_packages")
    unpublish(dest)
    project_file(dest)
    return dest


def main() -> int:
    """Flatten into the folder named on the command line."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    if len(sys.argv) != ARGUMENTS:
        LOG.error("usage: python flatten.py <empty folder>")
        return 2
    LOG.info("one-project copy in %s", flatten(Path(sys.argv[1]).resolve()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
