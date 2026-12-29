select
    etat_client,
    count(*) as nb_commandes,
    round(avg(delai_reel_j)::numeric, 2) as delai_reel_moyen_j,
    round(avg(delai_promis_j)::numeric, 2) as delai_promis_moyen_j,
    round(avg(en_retard::int)::numeric, 4) as taux_retard
from {{ ref('fct_livraisons') }}
group by 1
order by 1
