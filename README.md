# Infotact Project 1

Data Analytics team project - Dharani's branch

# DAY-8
# GeoPulse dbt Project

Part of the GeoPulse hyper-local retail mobility analytics project (Infotact Solutions internship).
This project builds the data pipeline that turns raw GPS ping data into store-level footfall
and cannibalization metrics.

## Models

### Staging

- **stg_gps_pings** — Cleans and standardizes the raw GPS ping source data.
- **stg_stores** — Cleans and standardizes the raw store reference data.
- **stg_pings_with_nearest_store** — Joins each GPS ping to its nearest store.
  ⚠️ **Note:** This currently uses a temporary mock/placeholder join logic, not a real
  spatial (distance-based) match. It is pending a real catchment-area spatial join from
  a teammate (Jayashree), expected to replace this logic while keeping the same output
  columns (`customer_id`, `store_id`, `store_name`, `ping_timestamp`).

### Marts / Facts

- **fct_footfall_hourly** — Aggregates pings into hourly unique-visitor counts per store.
  Core metric: `unique_visitors` = distinct customers per store per hour.
- **cannibalization_overlap** — Per-store summary of how many visitors also visited
  another store (visitor overlap %).
- **cannibalization_pairs** — Store-pair level breakdown of shared visitors
  (e.g. "X% of Store A's visitors also visited Store B").

## Known limitation: 0% cannibalization overlap

As of this writing, `cannibalization_overlap` and `cannibalization_pairs` both return 0%
overlap across all stores. This has been verified as expected, not a bug: every customer
in the current mock dataset (2,000 total) visits exactly one store, so there is no overlap
to detect yet. This is a limitation of the current mock nearest-store join logic in
`stg_pings_with_nearest_store`, not an error in the aggregation models themselves.
Real overlap is expected to appear once the real spatial join (movement-based, not
single fixed-location) is integrated.

## Real spatial join integration (Day 9)

A teammate (Jayashree) built a real, distance-based spatial join in a separate Snowflake
account, matching each GPS ping to its nearest store using the haversine formula. Since her
account is separate from this project's Snowflake account, her output was exported as a CSV
snapshot (20 sample rows) and loaded here as a dbt seed (`seeds/jayashree_catchment_pings.csv`).

- **`stg_pings_real_spatial_join`** — Renames her raw columns (`USER_ID`, `TS`, `STORE_ID`,
  `STORE_NAME`, `DISTANCE_KM`) to match this project's naming convention (`customer_id`,
  `ping_timestamp`, `store_id`, `store_name`, `distance_km`).

**Note:** This is intentionally kept separate from the existing `stg_pings_with_nearest_store`
model. It is not yet integrated into the main pipeline (`fct_footfall_hourly`,
`cannibalization_overlap`, `cannibalization_pairs`) — those still run on the original mock
join. Full integration is pending, since her sample data currently covers only 3 stores
(vs. 5 in the mock dataset) and is a static 20-row snapshot rather than a live connection.

## Tests

`schema.yml` in `models/staging/` includes `not_null` and `unique` tests on key columns
(`customer_id`, `store_id`, `store_name`, `ping_timestamp`). Run with:
dbt test


## Setup

Connects to Snowflake, database `RETAIL_PROJECT`, schema `DBT_DHARANI`. Run models with:
dbt run