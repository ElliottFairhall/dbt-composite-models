{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_goal'),
    feed('workforce', 'stg_dim_goal'),
    'goal_key',
    ['goal_id'],
    links=[]
) }}
