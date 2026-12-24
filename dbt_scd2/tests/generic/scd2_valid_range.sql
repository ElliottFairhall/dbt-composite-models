{#- Every version must have valid_from < valid_to, and is_current must agree with the open end date. -#}
{% test scd2_valid_range(model) %}
select *
from {{ model }}
where valid_from >= valid_to
   or (is_current and valid_to <> cast('9999-12-31 00:00:00' as timestamp))
   or (not is_current and valid_to = cast('9999-12-31 00:00:00' as timestamp))
{% endtest %}
