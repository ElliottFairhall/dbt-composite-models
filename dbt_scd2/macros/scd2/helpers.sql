{#-
  Helpers shared by the SCD2 pattern.
  Adapter-specific behaviour lives in dispatched macros (default__ = Snowflake semantics).
-#}

{# Unicode code points treated as whitespace by trim / collapse_ws:
   tab, LF, CR, NBSP, en/em/thin/hair spaces (U+2000-200A), narrow NBSP, medium math space, ideographic space. #}
{% macro scd2_ws_codepoints() %}
  {{- return([9, 10, 13, 160, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8239, 8287, 12288]) -}}
{% endmacro %}

{# Zero-width / invisible characters removed by strip_invisible:
   soft hyphen, zero-width space/non-joiner/joiner, word joiner, BOM. #}
{% macro scd2_invisible_codepoints() %}
  {{- return([173, 8203, 8204, 8205, 8288, 65279]) -}}
{% endmacro %}

{% macro scd2_ws_chars() %}
  {%- set parts = ["' '"] -%}
  {%- for cp in scd2_ws_codepoints() -%}{%- do parts.append('chr(' ~ cp ~ ')') -%}{%- endfor -%}
  ({{ parts | join(' || ') }})
{%- endmacro %}

{# Replace ALL matches of a POSIX pattern. Snowflake replaces all by default; DuckDB needs the 'g' flag. #}
{% macro scd2_regexp_replace_all(expr, pattern, replacement) %}
  {{ return(adapter.dispatch('scd2_regexp_replace_all')(expr, pattern, replacement)) }}
{% endmacro %}

{% macro default__scd2_regexp_replace_all(expr, pattern, replacement) %}
  regexp_replace({{ expr }}, '{{ pattern }}', '{{ replacement }}')
{% endmacro %}

{% macro duckdb__scd2_regexp_replace_all(expr, pattern, replacement) %}
  regexp_replace({{ expr }}, '{{ pattern }}', '{{ replacement }}', 'g')
{% endmacro %}

{#-
  Stable hash over a set of columns.
  * Columns are sorted by name, so source column order never changes the hash.
  * Each value is labelled with its column name and NULLs are skipped, so
    adding a new column that is NULL for existing rows does NOT change existing hashes
    (no mass re-versioning on schema drift), while (a, NULL) and (NULL, a) still differ.
-#}
{% macro scd2_hash_expr(cols) %}
  {%- if cols | length == 0 -%}
    md5('')
  {%- else -%}
    {%- set parts = [] -%}
    {%- for c in cols | sort(case_sensitive=false) -%}
      {%- do parts.append("'" ~ c | lower ~ "' || chr(29) || cast(" ~ adapter.quote(c) ~ " as varchar)") -%}
    {%- endfor %}
    md5({{ scd2_join_skipping_nulls(parts) }})
  {%- endif -%}
{% endmacro %}

{#- One column's cleaning expression.
    Order: strip_invisible, trim, collapse inner whitespace, case, empty-to-null. -#}
{% macro scd2_clean_expr(col_name, rules) %}
  {#- a namespace is needed: plain {% set %} inside a for loop does not leak out of it -#}
  {%- set ns = namespace(e=adapter.quote(col_name)) -%}
  {%- if 'strip_invisible' in rules -%}
    {%- for cp in scd2_invisible_codepoints() -%}
      {%- set ns.e = 'replace(' ~ ns.e ~ ', chr(' ~ cp ~ "), '')" -%}
    {%- endfor -%}
  {%- endif -%}
  {%- if 'trim' in rules -%}
    {%- set ns.e = 'trim(' ~ ns.e ~ ', ' ~ scd2_ws_chars() ~ ')' -%}
  {%- endif -%}
  {%- if 'collapse_ws' in rules -%}
    {%- for cp in scd2_ws_codepoints() if cp > 127 -%}
      {%- set ns.e = 'replace(' ~ ns.e ~ ', chr(' ~ cp ~ "), ' ')" -%}
    {%- endfor -%}
    {%- set ns.e = scd2_regexp_replace_all(ns.e, '[[:space:]]+', ' ') -%}
  {%- endif -%}
  {%- if 'upper' in rules -%}{%- set ns.e = 'upper(' ~ ns.e ~ ')' -%}{%- endif -%}
  {%- if 'lower' in rules -%}{%- set ns.e = 'lower(' ~ ns.e ~ ')' -%}{%- endif -%}
  {%- if 'empty_to_null' in rules -%}{%- set ns.e = "nullif(" ~ ns.e ~ ", '')" -%}{%- endif -%}
  {{- ns.e -}}
{% endmacro %}

{# SQL predicate: true when `expr` contains any invisible character (used by the DQ test). #}
{% macro scd2_has_invisible(expr) %}
  {%- set parts = [] -%}
  {%- for cp in scd2_invisible_codepoints() -%}
    {%- do parts.append('contains(' ~ expr ~ ', chr(' ~ cp ~ '))') -%}
  {%- endfor -%}
  ({{ parts | join(' or ') }})
{%- endmacro %}

{# Read a config from this model, falling back to the first upstream node's config (so STG-level
   metadata such as type1_cols / history_mode is declared once). #}
{% macro scd2_cfg(name, default=none) %}
  {%- set own = scd2_setting(name, none) -%}
  {%- if own is not none -%}
    {{ return(own) }}
  {%- endif -%}
  {%- if execute and model is defined and model.depends_on is defined -%}
    {%- for uid in model.depends_on.nodes if uid in graph.nodes -%}
      {%- set up = scd2_node_setting(graph.nodes[uid], name, none) -%}
      {%- if up is not none -%}{{ return(up) }}{%- endif -%}
    {%- endfor -%}
  {%- endif -%}
  {{ return(default) }}
{% endmacro %}

{# A setting of this model. dbt v2 accepts custom settings only under meta (config(meta={...}));
   older projects set them as config keys, so both places are read, meta first. #}
{% macro scd2_setting(name, default=none) %}
  {%- set found = config.meta_get(name, none) -%}
  {%- if found is none -%}{%- set found = config.get(name, none) -%}{%- endif -%}
  {{ return(default if found is none else found) }}
{% endmacro %}

{# The same for another node, such as a run result's node in an on-run-end hook. #}
{% macro scd2_node_setting(node, name, default=none) %}
  {%- set found = (node.config.meta or {}).get(name, none) -%}
  {%- if found is none -%}{%- set found = node.config.get(name, none) -%}{%- endif -%}
  {{ return(default if found is none else found) }}
{% endmacro %}

{% macro scd2_fail(message) %}
  {{ exceptions.raise_compiler_error('[scd2] ' ~ message) }}
{% endmacro %}

{#- Join with chr(31), leaving out NULLs. Snowflake's concat_ws returns NULL if any value is NULL. -#}
{% macro scd2_join_skipping_nulls(parts) %}{{ return(adapter.dispatch('scd2_join_skipping_nulls')(parts)) }}{% endmacro %}

{% macro default__scd2_join_skipping_nulls(parts) %}
  {{- return('concat_ws(chr(31), ' ~ parts | join(', ') ~ ')') -}}
{% endmacro %}

{% macro snowflake__scd2_join_skipping_nulls(parts) %}
  {{- return('array_to_string(array_construct_compact(' ~ parts | join(', ') ~ '), chr(31))') -}}
{% endmacro %}
