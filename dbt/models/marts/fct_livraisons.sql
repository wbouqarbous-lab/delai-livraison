-- Une ligne par commande livree
with articles as (
    select
        a.order_id,
        count(*) as nb_articles,
        count(distinct a.seller_id) as nb_vendeurs,
        sum(a.prix) as prix,
        sum(a.frais_port) as frais_port,
        sum(p.poids_g) as poids_g,
        (array_agg(a.seller_id order by a.numero_article))[1] as seller_id
    from {{ ref('stg_articles') }} a
    left join {{ ref('stg_produits') }} p using (product_id)
    group by 1
)
select
    o.order_id,
    a.seller_id,
    o.achat,
    o.livraison,
    o.promesse,
    date_trunc('month', o.achat)::date as mois_achat,
    v.etat as etat_vendeur,
    c.etat as etat_client,
    (v.etat = c.etat) as meme_etat,
    extract(epoch from o.livraison - o.achat) / 86400.0 as delai_reel_j,
    extract(epoch from o.promesse - o.achat) / 86400.0 as delai_promis_j,
    (o.livraison::date > o.promesse::date) as en_retard,
    a.nb_articles,
    a.nb_vendeurs,
    a.prix,
    a.frais_port,
    a.poids_g,
    gc.lat as lat_client,
    gc.lng as lng_client,
    gv.lat as lat_vendeur,
    gv.lng as lng_vendeur
from {{ ref('stg_commandes') }} o
join articles a using (order_id)
join {{ ref('stg_clients') }} c using (customer_id)
join {{ ref('stg_vendeurs') }} v on v.seller_id = a.seller_id
left join {{ ref('stg_geo') }} gc on gc.code_postal = c.code_postal
left join {{ ref('stg_geo') }} gv on gv.code_postal = v.code_postal
where o.statut = 'delivered' and o.livraison is not null
