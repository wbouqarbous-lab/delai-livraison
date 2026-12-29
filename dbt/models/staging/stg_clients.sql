select customer_id, customer_zip_code_prefix as code_postal, customer_state as etat
from {{ source('raw', 'customers') }}
