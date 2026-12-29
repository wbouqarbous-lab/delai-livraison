select seller_id, seller_zip_code_prefix as code_postal, seller_state as etat
from {{ source('raw', 'sellers') }}
