select
    order_id,
    customer_id,
    order_status as statut,
    order_purchase_timestamp::timestamp as achat,
    order_delivered_customer_date::timestamp as livraison,
    order_estimated_delivery_date::timestamp as promesse
from {{ source('raw', 'orders') }}
