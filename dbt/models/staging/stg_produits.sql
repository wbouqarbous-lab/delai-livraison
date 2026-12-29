select product_id, product_weight_g::numeric as poids_g
from {{ source('raw', 'products') }}
