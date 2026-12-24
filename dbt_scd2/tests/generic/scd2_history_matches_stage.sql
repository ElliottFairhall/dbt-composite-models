{#- For history_mode=rebuild: the ODS must hold exactly the versions the stage produces (both directions). -#}
{% test scd2_history_matches_stage(model, stage) %}
select 'missing_in_ods' as issue, row_key, hash_diff, _scd2_valid_from as valid_from, _scd2_valid_to as valid_to
from (
  select row_key, hash_diff, _scd2_valid_from, _scd2_valid_to from {{ stage }}
  except
  select row_key, hash_diff, valid_from, valid_to from {{ model }}
) a
union all
select 'extra_in_ods', row_key, hash_diff, valid_from, valid_to
from (
  select row_key, hash_diff, valid_from, valid_to from {{ model }}
  except
  select row_key, hash_diff, _scd2_valid_from, _scd2_valid_to from {{ stage }}
) b
{% endtest %}
