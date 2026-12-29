"""Charge les fichiers CSV d'Olist dans PostgreSQL, schema "raw", sans les transformer."""
import csv
import os
from pathlib import Path

import psycopg2
from psycopg2 import sql

TABLES = ["orders", "order_items", "customers", "sellers", "products", "geolocation"]
DOSSIER = Path(__file__).parent / "data"

connexion = psycopg2.connect(
    host="localhost", port=int(os.environ.get("PG_PORT", 5433)),
    dbname="olist", user="olist", password="olist_local",
)
with connexion, connexion.cursor() as cur:
    cur.execute("CREATE SCHEMA IF NOT EXISTS raw")
    for table in TABLES:
        fichier = DOSSIER / f"olist_{table}_dataset.csv"
        if not fichier.exists():
            raise SystemExit(f"Fichier introuvable : {fichier}")
        with open(fichier, encoding="utf-8", newline="") as f:
            colonnes = next(csv.reader(f))
            f.seek(0)
            cible = sql.Identifier("raw", table)
            noms = sql.SQL(", ").join(map(sql.Identifier, colonnes))
            definition = sql.SQL(", ").join(sql.SQL("{} text").format(sql.Identifier(c)) for c in colonnes)
            # CASCADE supprime aussi les vues dbt : relancer "dbt build" apres un chargement
            cur.execute(sql.SQL("DROP TABLE IF EXISTS {} CASCADE").format(cible))
            cur.execute(sql.SQL("CREATE TABLE {} ({})").format(cible, definition))
            cur.copy_expert(sql.SQL("COPY {} FROM STDIN WITH (FORMAT csv, HEADER true, FORCE_NULL ({}))").format(cible, noms), f)
        cur.execute(sql.SQL("SELECT count(*) FROM {}").format(cible))
        print(f"{table:12s} {cur.fetchone()[0]:>9} lignes")
connexion.close()
print("Chargement termine.")
