{#- The history table holds what its staging view says it should. `rebuild` keeps every version, so every version
    is compared; `latest` keeps only the newest of each load, so only the current rows can be. -#}
{% test history_matches_stage(model, stage) %}
{%- if var('history_mode', 'latest') == 'rebuild' %}
{{ test_scd2_history_matches_stage(model, stage) }}
{%- else %}
{{ test_scd2_current_matches_stage(model, stage, full_snapshot=false) }}
{%- endif %}
{% endtest %}
