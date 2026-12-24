{{ config(enabled=projects_on('metadata')) }}

-- Run, alert and report-usage keys are unique. Returns the repeated keys.
select 'fact_pipeline_run' as model, pipeline_run_key as key_value from {{ source('pub_metadata', 'fact_pipeline_run') }}
group by pipeline_run_key having count(*) > 1
union all
select 'fact_alert', alert_key from {{ source('pub_metadata', 'fact_alert') }} group by alert_key having count(*) > 1
union all
select 'normalization_model', model_name from {{ source('pub_metadata', 'normalization_model') }} group by model_name having count(*) > 1
