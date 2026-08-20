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

## Tests

`schema.yml` in `models/staging/` includes `not_null` and `unique` tests on key columns
(`customer_id`, `store_id`, `store_name`, `ping_timestamp`). Run with:
dbt test


## Setup

Connects to Snowflake, database `RETAIL_PROJECT`, schema `DBT_DHARANI`. Run models with:
dbt run