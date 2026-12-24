{#- A money column on a fact adds up to the same as its feed, counting each record once (its latest row).
    `feed_project` and `feed_table` name the feed, `grain` the columns that identify a record. -#}
{% test totals_match_feed(model, column_name, feed_project, feed_table, grain, order_by='load_timestamp desc') %}
with fact as (
    select sum({{ column_name }}) as total from {{ model }}
),

source_total as (
    select sum({{ column_name }}) as total
    from ({{ latest_rows(feed(feed_project, feed_table), grain, order_by) }}) as latest
)

select fact.total as fact_total, source_total.total as feed_total
from fact
cross join source_total
where abs(coalesce(fact.total, 0) - coalesce(source_total.total, 0)) > 0.01
{% endtest %}
