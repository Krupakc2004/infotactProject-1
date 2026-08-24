-- Real spatial join from teammate (Jayashree), loaded via seed on 2026-08-24.
-- This is a static snapshot (20 rows) from her Snowflake account, not a live
-- connection — her account and this project's account are separate.
-- Renames her columns to match this project's pipeline naming convention.

select
    USER_ID as customer_id,
    TS as ping_timestamp,
    STORE_ID as store_id,
    STORE_NAME as store_name,
    DISTANCE_KM as distance_km
from {{ ref('jayashree_catchment_pings') }}