{{ config(enabled=projects_on('customer'), severity='warn') }}

-- dim_customer is keyed on customer_id alone, because facts from every system link to a customer by that id. If two
-- systems send the same id for different people they would merge into one customer. This warns when one id arrives
-- from more than one system, so the feeds can prefix the ids (for example 'crm:123') before that happens.
select customer_id, count(distinct source_system) as systems
from {{ source('pub_shared', 'dim_customer') }}
where customer_key <> '-1' and is_current and not coalesce(is_deleted, false)
group by customer_id
having count(distinct source_system) > 1
