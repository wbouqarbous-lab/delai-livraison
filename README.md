# Prédiction du délai de livraison e-commerce

Projet de bout en bout : des fichiers bruts à une prédiction du nombre de jours avant livraison.

```
CSV Olist -> PostgreSQL (raw) -> dbt (staging -> marts, testés) -> Power BI
        \-> notebook : DuckDB -> LightGBM -> MLflow
```

## Résultats
96 470 commandes livrées, test sur les 15 % les plus récentes.

| Modèle | MAE validation (jours) | MAE test (jours) |
|---|---|---|
| Date promise | 12,85 | 10,72 |
| Médiane du trajet | 5,77 | 4,31 |
| Régression linéaire | 5,93 | 4,07 |
| **LightGBM** | **5,53** | **3,21** |

LightGBM réduit l'erreur de 26 % sur le test par rapport à la médiane du trajet.

## Limites
- Le gain dépend de la période : 4 % en moyenne en validation croisée temporelle.
- La prédiction des retards reste proche du hasard sur le test (ROC-AUC de 0,53 avec LightGBM).
- La date promise est affichée pour information, pas comme référence de performance.

## Lancer le projet
Prérequis : Docker Desktop et Python 3.10 à 3.13.

1. Télécharger [les données Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) et placer les CSV dans `data/`.
2. Exécuter :

```bash
docker compose up -d
pip install -r requirements.txt
python charger.py
cd dbt
dbt build --profiles-dir .
```

Les identifiants du dépôt servent uniquement à la base locale de démonstration.

## Structure
- `charger.py` : chargement des CSV dans PostgreSQL
- `dbt/` : transformations SQL et tests de qualité
- `notebooks/` : version 1 (retard) et version 2 (délai)

## Prochaines étapes
Tableau de bord Power BI, puis orchestration avec Airflow.
