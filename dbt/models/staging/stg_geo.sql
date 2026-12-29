-- Une seule position moyenne par code postal
select
    geolocation_zip_code_prefix as code_postal,
    avg(geolocation_lat::float) as lat,
    avg(geolocation_lng::float) as lng
from {{ source('raw', 'geolocation') }}
group by 1
