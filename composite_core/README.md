# composite_core

The macros every domain project of the composite models shares: `feed`, `grain_key`, `date_key`, `safe_divide`, the
data-quality and run-log macros, the reader grant. It holds no models and no data.

Each project lists it first in `macro-paths`:

```yaml
macro-paths: [../composite_core/macros, ../dbt_scd2/macros, ../dbt_scd2/tests/generic]
```

`tools/dbt_snowflake.py` copies it into the project folder it publishes (a project object has to be self-contained).
It is versioned with the repository: a change here is a change to every project, so the check run covers all of them.
See `../dbt_composite/docs/split-plan.md`.
