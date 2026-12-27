# Deployment

Last updated: 2026-12-27

How to test the models without Snowflake, and how to deploy them to an empty Snowflake account. Every command is run
from the root of this repository.

| Route                                         | Needs                           | Status                                                                                      |
| --------------------------------------------- | ------------------------------- | ------------------------------------------------------------------------------------------- |
| [Test on DuckDB](#1-test-on-duckdb)           | Python only                     | Run end to end on 2026-12-27 and on every push by `.github/workflows/check.yml`             |
| [Deploy to Snowflake](#2-deploy-to-snowflake) | A Snowflake account and a login | Steps 2 to 5 run on 2026-12-27; step 1 not yet. See [What has been run](#what-has-been-run) |

## Before you start

- Python 3.12 and a virtual environment:

  ```bash
  python -m venv .venv
  source .venv/bin/activate
  pip install -r dbt_composite/requirements-dbt.txt
  ```

- A clone of this repository, not a download of the files. `deploy` records the commit it deployed, and `check` and
  `deploy` compare against it.

- For Snowflake only: the [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index) (`snow`)
  and a named connection to your account (`snow connection add`). The tools that take `-c <connection>` read it from
  there.

## 1. Test on DuckDB

```bash
python tools/dbt_pipeline.py check --full
```

It needs no Snowflake account and takes about 15 minutes. It runs, in order:

1. The scenarios of the history materialisation (`dbt_scd2/run_scenarios.py`): versions, deletes, backfill, locks and
   data-quality failures.
2. `dbt deps` and `dbt parse` for each of the 31 projects, then the `dbt-bouncer` convention checks.
3. `dbt build` for every project except `reporting`, on DuckDB, reading feed tables created from the `feeds` project's
   `sources.yml`.
4. `dbt_composite/run_reporting_check.py`, which translates the 176 reports from Snowflake SQL to DuckDB, creates them
   over made-up rows and checks that each one returns rows.

Without `--full`, `check` runs only what changed since `--base <commit>` (or `DBT_BASE_REF`).

## 2. Deploy to Snowflake

Five steps. The first needs an account administrator once; the rest need only the role it creates.

### Step 1: prepare the account

Run once by someone who can use the `SECURITYADMIN` and `SYSADMIN` roles:

```bash
snow sql -c <connection> -f dbt_composite/deploy/bootstrap.sql
```

It is safe to run again. It creates the `COMPUTE_WH` warehouse (X-Small, suspends after 60 seconds), `DBT_ROLE`,
`PII_ACCESS_ROLE`, and `ADMIN_DB.OBSERVABILITY` with the two tables the history materialisation writes its run log and
locks to. It creates no login. Give the user that will run dbt the role, and a way to sign in:

```sql
USE ROLE SECURITYADMIN;
GRANT ROLE DBT_ROLE TO USER <your_user>;
```

### Step 2: create the databases, roles, tags and masking policies

```bash
python tools/environments.py list                           # the environments in dbt_composite/environments.yml
python tools/environments.py render --env prod --out folder # write the SQL to a folder and read it first
python tools/environments.py apply -c <connection>          # run it
```

`dbt_composite/environments.yml` is the only file that names a database, a role prefix, a warehouse or a schedule. The
default environment is `prod`. A second environment in the same account, such as `dev`, prefixes its roles so they do
not meet the first one's: `apply --env dev`.

### Step 3: create the feed tables and build

The models read feed tables in `DBT_FEEDS_DB`. The first deployment of the default environment creates them, empty, from
`sources.yml`, then builds every project. Only the default environment creates feed tables: another environment (such as
`dev`) shares the default's feed database and can only read it, so set the default up first.

```bash
export SNOWFLAKE_ACCOUNT=<account>
export SNOWFLAKE_USER=<your_user>
export SNOWFLAKE_PRIVATE_KEY_PATH=<path to a private key>   # or SNOWFLAKE_PASSWORD
python tools/dbt_pipeline.py deploy --full
```

The role, warehouse, database and schema come from `environments.yml`; set `COMPOSITE_ENVIRONMENT=dev` (or pass `--env`
to the other tools) to use another environment. To read real feeds instead of the test ones, set `DBT_FEED_DATABASE` to
the database that holds them.

### Step 4: load made-up data

```bash
python tools/load_sample_data.py build
python tools/load_sample_data.py load -c <connection>
```

`build` writes `data/sample.duckdb`, random but joined up so that totals agree. `load` copies it into the feed tables
and asks before replacing rows. `--missing` fills only the empty tables.

### Step 5: build again

```bash
python tools/dbt_pipeline.py deploy --full
```

Run it again after loading data so the models read the rows. The reports are views, so they show the new rows at once.
The dimensions and facts include dynamic tables, which refresh on their target lag.

### Optional: run inside Snowflake

Each project can be published as a dbt project object and run from a task:

```bash
dbt deps --project-dir dbt_composite
python tools/dbt_snowflake.py orders -c <connection>
python tools/environments.py apply -c <connection> --with-tasks   # the task graph, once the projects are published
```

```sql
EXECUTE DBT PROJECT DBT_COMPOSITE_DB.DBT_COMPOSITE.ORDERS ARGS = 'build';
```

## Cost

Everything runs on one X-Small warehouse. A full build of one environment created 552 tables (139 of them dynamic
tables), 188 views and 20 semantic views, and took about 22 minutes. Dynamic tables keep refreshing for as long as they
exist, so check credit use before leaving an environment running. To remove an environment:

```bash
python tools/teardown_environment.py -c <connection> --env dev           # lists what it would remove
python tools/teardown_environment.py -c <connection> --env dev --apply   # removes it
```

It removes the environment's database and its prefixed roles, and nothing else: the feed database and the other
environments are left alone.

## Other tools

| Command                                                  | What it does                                                                            |
| -------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| `python tools/lint_models.py`                            | SQLFluff over every model, with the macros rendered against DuckDB                      |
| `python tools/run_figure_checks.py`                      | Every `run_*check.py` in `dbt_composite/`, which compare figures with hand-worked cases |
| `python tools/tidy_trial.py -c <connection>`             | Lists objects left behind by earlier layouts (add `--apply` to remove them)             |
| `python tools/move_to_domain_schemas.py -c <connection>` | Moves tables from the old single schema to the schema of each domain                    |

## What has been run

| Step                                           | Where it was run                                       | Result                                                                                                                  |
| ---------------------------------------------- | ------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| `check --full` (all of section 1)              | A copy of this layout, DuckDB, 2026-12-27              | Passed: 30 projects built, 176 of 176 reports return rows, history scenarios passed                                     |
| `check --full` from a clean clone              | GitHub Actions (`Check` workflow), 2026-12-27          | Passed in 17 minutes: installed from `requirements-dbt.txt`, history scenarios passed, 176 of 176 reports return rows   |
| `load_sample_data.py build`                    | A copy of this layout, 2026-12-27                      | Wrote 59 MB in 29 seconds                                                                                               |
| Step 2: `environments.py apply --env dev`      | Snowflake trial account, 2026-12-27                    | Six setup scripts ran without error                                                                                     |
| Step 2 with no feed database present           | Snowflake trial account, a throwaway environment       | Failed on the first script until it was changed to create the feed database first; passes now                           |
| Steps 3 and 5: `dbt_pipeline.py deploy --full` | Snowflake trial account, `dev` environment, 2026-12-27 | 31 projects built: 3,206 models and tests passed, 0 errors, 1 warning; 20 semantic views created; deployment recorded   |
| Step 4: `load_sample_data.py load --missing`   | Snowflake trial account, 2026-12-27                    | Connected and found 175 feed tables already holding rows, so loaded none                                                |
| Removing the `dev` environment                 | Snowflake trial account, 2026-12-27                    | 231 objects removed, 0 failed; the feed database and the default environment were untouched                             |
| Step 1: `bootstrap.sql`                        | Not run                                                | The trial account was set up before this script existed. Checked for style only.                                        |
| The default environment on an empty account    | Not run                                                | Creating the feed tables and loading rows into empty ones was not run: running it needs an account with no environment. |

The Snowflake runs used a git copy of this repository's files, with the account's existing `DBT_ROLE`,
`PII_ACCESS_ROLE`, feed tables and `ADMIN_DB.OBSERVABILITY` tables in place of steps 1 and 3's table creation. To finish
the proof, run steps 1 to 5 on an empty account and report what fails.
