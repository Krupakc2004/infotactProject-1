select
    store_id,
    store_name,
    latitude as store_lat,
    longitude as store_long
from {{ source('geo', 'stores') }}