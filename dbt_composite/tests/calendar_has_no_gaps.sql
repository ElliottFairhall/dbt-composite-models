{{ config(enabled=var('domains', none) is none or 'reference_data' in var('domains')) }}

-- Every day between the first and last date is present exactly once, and the key is that date.
select full_date, date_key
from {{ source('pub_reference_data', 'dim_date') }}
where date_key <> cast(extract(year from full_date) * 10000 + extract(month from full_date) * 100
                       + extract(day from full_date) as integer)
   or (select count(*) from {{ source('pub_reference_data', 'dim_date') }})
      <> (select cast({{ dbt.datediff('min(full_date)', 'max(full_date)', 'day') }} as integer) + 1
          from {{ source('pub_reference_data', 'dim_date') }})
