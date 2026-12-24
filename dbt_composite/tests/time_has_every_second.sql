{{ config(enabled=var('domains', none) is none or 'reference_data' in var('domains')) }}

-- 86,400 seconds, and the key reads as the time.
select 'wrong count' as problem from {{ source('pub_reference_data', 'dim_time') }} having count(*) <> 86400
union all
select 'wrong key' from {{ source('pub_reference_data', 'dim_time') }}
where time_key <> hour_24 * 10000 + minute * 100 + second
