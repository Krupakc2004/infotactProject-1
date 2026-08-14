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