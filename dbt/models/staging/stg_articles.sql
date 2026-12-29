select
    order_id,
    order_item_id::int as numero_article,
    product_id,
    seller_id,
    price::numeric as prix,
    freight_value::numeric as frais_port
from {{ source('raw', 'order_items') }}
