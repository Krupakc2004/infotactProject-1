-- Day 4 verification (2026-08-16):
-- - Checked ping_timestamp format: consistent YYYY-MM-DD HH:MI:SS, no mixed formats
-- - Checked for duplicate pings (same customer_id, store_id, timestamp): 0 found
-- - Checked for unmatched pings (NULL store_id after join): 0 found
-- No code changes needed — model verified clean.
with pings as (
    select * from {{ ref('stg_pings_with_nearest_store') }}
),

hourly as (
    select
        store_id,
        store_name,
        date_trunc('hour', try_to_timestamp(ping_timestamp)) as visit_hour,
        count(distinct customer_id) as unique_visitors
    from pings
    group by store_id, store_name, date_trunc('hour', try_to_timestamp(ping_timestamp))
)

select
    store_id,
    store_name,
    visit_hour,
    unique_visitors
from hourly
order by visit_hour, store_id