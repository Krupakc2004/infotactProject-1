with pings as (
    select * from {{ ref('stg_gps_pings') }}
),

stores as (
    select * from {{ ref('stg_stores') }}
),

distances as (
    select
        p.customer_id,
        p.ping_timestamp,
        s.store_id,
        s.store_name,
        2 * 6371 * asin(
            sqrt(
                pow(sin(radians(s.store_lat - p.ping_lat) / 2), 2) +
                cos(radians(p.ping_lat)) * cos(radians(s.store_lat)) *
                pow(sin(radians(s.store_long - p.ping_long) / 2), 2)
            )
        ) as distance_km
    from pings p
    cross join stores s
)

select
    customer_id,
    ping_timestamp,
    store_id,
    store_name,
    distance_km
from distances
qualify row_number() over (
    partition by customer_id, ping_timestamp
    order by distance_km asc
) = 1
