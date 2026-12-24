{{ config(materialized='table') }}

-- One row per campaign, send date and platform, totalled from the message feed. Opens and clicks count every
-- time; the unique columns count messages. A feed row with no count falls back to its flag.
with sends as (
    {{ latest_rows(feed('email_marketing', 'stg_fact_email_send'),
                   ['message_id', 'profile_id', 'source_system'],
                   'load_timestamp desc, record_updated_timestamp desc') }}
),

totals as (
    select
        campaign_id,
        send_date,
        source_system,
        count(*) as sends,
        sum(case when is_delivered then 1 else 0 end) as deliveries,
        sum(coalesce(open_count, case when is_opened then 1 else 0 end)) as opens,
        sum(case when is_opened then 1 else 0 end) as unique_opens,
        sum(coalesce(click_count, case when is_clicked then 1 else 0 end)) as clicks,
        sum(case when is_clicked then 1 else 0 end) as unique_clicks,
        sum(case when is_unsubscribed then 1 else 0 end) as unsubscribes,
        sum(case when is_bounced then 1 else 0 end) as bounces,
        sum(case when is_hard_bounce then 1 else 0 end) as hard_bounces,
        sum(case when is_spam then 1 else 0 end) as spam_complaints,
        sum(case when order_id is not null then 1 else 0 end) as conversions,
        sum(coalesce(revenue_attributed, 0)) as revenue_attributed,
        max(load_timestamp) as load_timestamp
    from sends
    -- a send deleted at source stays in the feed for audit and is not counted
    where campaign_id is not null and not coalesce(is_deleted, false)
    group by campaign_id, send_date, source_system
)

select
    {{ grain_key(['t.campaign_id', 't.send_date', 't.source_system']) }} as email_campaign_daily_key,
    coalesce(c.campaign_key, '-1') as campaign_key,
    {{ date_key('t.send_date') }} as date_key,
    {{ safe_divide('t.unique_opens', 't.deliveries') }} as open_rate,
    {{ safe_divide('t.unique_clicks', 't.deliveries') }} as click_rate,
    {{ safe_divide('t.unique_clicks', 't.unique_opens') }} as click_to_open_rate,
    {{ safe_divide('t.unsubscribes', 't.deliveries') }} as unsubscribe_rate,
    {{ safe_divide('t.bounces', 't.sends') }} as bounce_rate,
    {{ safe_divide('t.spam_complaints', 't.deliveries') }} as spam_rate,
    {{ safe_divide('t.revenue_attributed', 't.deliveries') }} as revenue_per_email,
    t.*
from totals as t
left join {{ ref('dim_email_campaign') }} as c
    on
        c.campaign_durable_key = {{ business_key(['t.campaign_id', 't.source_system']) }}
        and c.is_current
        and c.campaign_key <> '-1'
