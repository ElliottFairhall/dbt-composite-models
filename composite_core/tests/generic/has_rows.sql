{% test has_rows(model) %}
{#- The model is not empty. Fails with one row when it has none. It counts rather than asking `exists`: DuckDB
    has answered `exists` false for a view that counts three rows. -#}
select 1 as empty_model
where (select count(*) from {{ model }}) = 0
{% endtest %}
