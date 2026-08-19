-- Day 7 refinement: store-pair level cannibalization breakdown.
-- Extends Day 6's per-store overlap total by showing which specific store
-- pairs share visitors, e.g. "X% of Store A's visitors also visited Store B."
-- Still expected to show 0% with current mock data (see cannibalization_overlap.sql
-- note) — this model is structurally ready for when real overlap data arrives.

with pings as (
    select
        customer_id,
        store_id,
        store_name
    from {{ ref('stg_pings_with_nearest_store') }}
),

customer_store_visits as (
    select distinct
        customer_id,
        store_id,
        store_name
    from pings
),

-- Self-join customers against themselves to find every pair of stores
-- a single customer visited (a != b avoids matching a store to itself,
-- and a.store_id < b.store_id avoids counting each pair twice)
store_pairs as (
    select
        a.store_id as store_a_id,
        a.store_name as store_a_name,
        b.store_id as store_b_id,
        b.store_name as store_b_name,
        a.customer_id
    from customer_store_visits a
    join customer_store_visits b
        on a.customer_id = b.customer_id
        and a.store_id < b.store_id
),

store_a_totals as (
    select
        store_id,
        count(distinct customer_id) as store_a_total_visitors
    from customer_store_visits
    group by store_id
)

select
    sp.store_a_id,
    sp.store_a_name,
    sp.store_b_id,
    sp.store_b_name,
    count(distinct sp.customer_id) as shared_visitors,
    sat.store_a_total_visitors,
    round(
        100.0 * count(distinct sp.customer_id) / nullif(sat.store_a_total_visitors, 0),
        2
    ) as pct_of_store_a_visitors_shared
from store_pairs sp
join store_a_totals sat on sp.store_a_id = sat.store_id
group by sp.store_a_id, sp.store_a_name, sp.store_b_id, sp.store_b_name, sat.store_a_total_visitors
order by pct_of_store_a_visitors_shared desc