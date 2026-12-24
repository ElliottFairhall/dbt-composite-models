{#- How far back the reports look. Trends are asked for by day, week, month and quarter, so the history
    starts on the first day of a quarter: every quarter, month and week in a report is then whole, and a
    month or quarter can be built from the days or months of the same report.
    A day report keeps `history_days` (default 400, over a year, for the same day last year) and a month
    report `history_months` (default 25, two years and the current month); set either variable for a
    shorter history where the data is large. -#}
{% macro history_start(grain) -%}
  {%- if grain == 'month' -%}
    DATE_TRUNC('quarter', DATEADD('month', -{{ var('history_months', 25) }}, CURRENT_DATE()))
  {%- elif grain == 'week' -%}
    DATE_TRUNC('week', DATE_TRUNC('quarter', DATEADD('day', -{{ var('history_days', 400) }}, CURRENT_DATE())))
  {%- else -%}
    DATE_TRUNC('quarter', DATEADD('day', -{{ var('history_days', 400) }}, CURRENT_DATE()))
  {%- endif -%}
{%- endmacro %}
