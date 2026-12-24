{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_email_campaign'),
    feed('email_marketing', 'stg_dim_email_campaign'),
    'campaign_key',
    ['campaign_id', 'source_system'],
    links=[],
    codes=[('campaign_type', 'email_campaign_type')]
) }}
