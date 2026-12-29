-- Le test echoue si un colis est livre avant d'avoir ete achete
select order_id, delai_reel_j from {{ ref('fct_livraisons') }} where delai_reel_j < 0
