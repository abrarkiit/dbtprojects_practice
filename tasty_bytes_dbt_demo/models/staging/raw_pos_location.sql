SELECT 
    location_id,
    {{ mask_placekey('placekey') }} as placekey,
    location,
    city,
    region,
    country,
    current_timestamp as created_at
FROM {{ source('tb_101', 'LOCATION') }}





