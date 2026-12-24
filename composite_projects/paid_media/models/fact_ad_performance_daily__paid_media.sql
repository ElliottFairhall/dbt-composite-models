{{ config(materialized='incremental', unique_key='ad_perf_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('paid_media', 'stg_fact_ad_performance_daily'),
    'ad_perf_key',
    ['report_date', 'ad_id', 'platform'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'ad_key', 'model': 'dim_ad__paid_media', 'domain': 'paid_media', 'ids': ['ad_id', 'platform'], 'history': true, 'key': 'ad_key'},
        {'column': 'campaign_key', 'model': 'dim_ad_campaign', 'domain': 'paid_media', 'ids': ['campaign_id', 'platform'], 'history': true, 'key': 'campaign_key'},
        {'column': 'account_key', 'model': 'dim_ad_account__paid_media', 'domain': 'paid_media', 'ids': ['account_id', 'platform'], 'history': true, 'key': 'account_key'},
        {'column': 'platform_key', 'model': 'dim_ad_platform', 'domain': 'paid_media', 'ids': ['platform'], 'history': false, 'key': 'platform_key'},
    ],
    event_ts='f.report_date',
    date_keys=[('date_key', 'report_date')],
    time_keys=[],
    calculated=[
        ('cpa', safe_divide('f.spend', 'f.conversions')),
        ('cpc', safe_divide('f.spend', 'f.clicks')),
        ('cpm', safe_divide('f.spend * 1000', 'f.impressions')),
        ('ctr', safe_divide('f.clicks', 'f.impressions')),
        ('roas', safe_divide('f.conversion_value', 'f.spend')),
        ('video_completion_rate', safe_divide('f.video_completions', 'f.video_views')),
    ]
) }}
