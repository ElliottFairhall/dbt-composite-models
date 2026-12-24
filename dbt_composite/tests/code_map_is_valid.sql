{{ config(enabled=projects_on('reference_data')) }}

-- Each client code maps to one standard value, and that value is in the standard list for its code set.
select code_set, min(source_value) as source_value, 'mapped more than once' as problem
from {{ source('pub_reference_data', 'code_map') }}
group by code_set, lower(trim(source_value))
having count(*) > 1
union all
select m.code_set, m.source_value, 'not a standard value'
from {{ source('pub_reference_data', 'code_map') }} as m
left join {{ source('pub_reference_data', 'standard_code') }} as s
    on s.code_set = m.code_set
    and s.standard_value = m.standard_value
where s.code_set is null
