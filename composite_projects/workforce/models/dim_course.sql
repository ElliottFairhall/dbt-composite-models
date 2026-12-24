{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_course'),
    feed('workforce', 'stg_dim_course'),
    'course_key',
    ['course_id'],
    links=[]
) }}
