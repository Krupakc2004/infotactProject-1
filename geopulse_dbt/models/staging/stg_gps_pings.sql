select
    customer_id,
    latitude as ping_lat,
    longitude as ping_long,
    ping_timestamp
from {{ source('geo', 'gps_pings') }}