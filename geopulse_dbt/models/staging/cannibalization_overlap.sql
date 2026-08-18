-- Day 6 first draft: cannibalization overlap model.
-- Current result: 0% overlap across all stores — every customer in the mock
-- dataset visits exactly 1 store (verified: all 2000 customers have stores_visited = 1).
-- This is a limitation of the current mock nearest-store join, not a bug in this model.
-- Expected to show real overlap once the real spatial join (pending) reflects
-- customers pinging near multiple stores across different visits.

with pings as (
    select
        customer_id,
        store_id,
        store_name
    from {{ ref('stg_pings_with_nearest_store') }}
),

-- Which stores has each customer visited?
customer_store_visits as (
    select distinct
        customer_id,
        store_id,
        store_name
    from pings
),

-- How many distinct stores did each customer visit?
customer_store_counts as (
    select
        customer_id,
        count(distinct store_id) as stores_visited
    from customer_store_visits
    group by customer_id
),

-- Flag customers who visited more than one store (the "overlap" customers)
overlap_customers as (
    select
        customer_id,
        stores_visited
    from customer_store_counts
    where stores_visited > 1
)

select
    csv.store_id,
    csv.store_name,
    count(distinct csv.customer_id) as total_unique_visitors,
    count(distinct oc.customer_id) as overlapping_visitors,
    round(
        100.0 * count(distinct oc.customer_id) / nullif(count(distinct csv.customer_id), 0),
        2
    ) as pct_visitors_overlapping
from customer_store_visits csv
left join overlap_customers oc on csv.customer_id = oc.customer_id
group by csv.store_id, csv.store_name
order by pct_visitors_overlapping desc