# Environments

A client may run one environment, dev and prod, or dev, test and prod, in one Snowflake account or in several. The
models do not care: they build into whichever database the connection names. Everything else that differs between
environments is written in one file, [`environments.yml`](../environments.yml), and nowhere else.

## What an environment sets

| Setting | What it decides |
| --- | --- |
| `database` | where the models, tags, masking policies, run tables and task graph live |
| `feed_database` | where the feeds are read: `DBT_FEEDS_DB` (empty test feeds) or `INTEGRATED_DB` (the real ones) |
| `role_prefix` | put in front of every role (`DEV_ORDERS_LEAD`, `DEV_DBT_ROLE`), so two environments can share an account |
| `warehouse` | the warehouse for builds, tasks and readers |
| `schedule` | the cron of the daily task graph; `null` leaves it to run by hand |

The account and the login are not here: they come from the Snowflake connection or the `SNOWFLAKE_*` variables.

## The three setups

| Setup | Configure |
| --- | --- |
| One environment | keep one entry in `environments.yml`, whatever you call it |
| Dev and prod, one account | two entries with different `database` and a `role_prefix` on the one that is not prod |
| Dev, test and prod | three entries in the same way |
| Any of these, one account per environment | the same entry in each account (no prefix needed); the connection chooses the account |

## Choosing an environment

`--env <name>` on a command, else the `COMPOSITE_ENVIRONMENT` variable, else `default:` in the file. In the pipeline,
set the repository variable `COMPOSITE_ENVIRONMENT`; unset builds the default.

## Setting one up

```bash
python tools/environments.py list
python tools/environments.py render --env dev --out folder   # read the scripts first; nothing runs
python tools/environments.py apply -c trial --env dev        # database, roles, tags, masking
python tools/dbt_snowflake.py <project> -c trial --env dev   # publish a project into it
python tools/environments.py apply -c trial --env dev --with-tasks   # the task graph, once projects are published
python tools/teardown_environment.py -c trial --env dev      # lists what removing it would drop; --apply to do it
```

The default environment's scripts are also committed under `sql_scripts`, so the pipeline's deploy step sets it up.
`python tools/environments.py sync` rewrites those copies after the file or a template changes; a test fails until you
do. Another environment is set up with `apply`, not by the pipeline.

## What is left to do by hand

- The pipeline builds one environment per repository. To build dev as well, run a second pipeline (or a manual
  `workflow_dispatch`) with its own `COMPOSITE_ENVIRONMENT`, and its own login if it is another account.
- A prefixed dbt role is given read access to the feed database named in `feed_database`. If that is `INTEGRATED_DB`,
  grant it read access to those schemas yourself, as for prod's `DBT_ROLE`.
- Promotion is by git, not by copying data: the same commit is built in each environment. Zero-copy cloning of prod
  into dev is an option when dev needs real volumes.
- Nothing in the models needs to know which environment it runs in. If a model ever must differ (a smaller history
  window in dev, say), add a variable to the environment and pass it with `--vars`; do not test the database name.

## Checked on the trial

20 December 2026, `dev` beside `prod` in the one account: setup applied without error; `feeds`, `reference_data`,
`products`, `shared`, `customers`, `finance` and `orders` built into `DBT_COMPOSITE_DEV_DB` (`PASS` 258, 197, 52, 35, 52,
217, 99; `ERROR` 0), every object owned by `DEV_DBT_ROLE`; 119 personal columns in 16 relations tagged, none missed;
`DEV_CUSTOMERS_LEAD` sees `*****` and `DEV_CUSTOMERS_MANAGER` the address; `DEV_ORDERS_LEAD` reads dev's orders and is
refused prod's; `ORDERS_LEAD` and `DEV_DBT_ROLE` are refused each other's database; prod's regenerated scripts are
byte-for-byte what was committed, except the two schemas the sandbox script now also creates.


## Test feeds in a shared account

The unprefixed environment creates and owns the empty test feed tables. An environment with a role prefix only reads
them, so deploy the unprefixed one first, and again after adding a feed or a column.
