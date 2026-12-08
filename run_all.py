"""Exécute toutes les requêtes SQL du dossier sql/ avec DuckDB et enregistre chaque résultat en CSV dans resultats/.

Usage : python run_all.py   (pré-requis : pip install duckdb pandas)
"""
import os
import pathlib
import re

import duckdb

ROOT = pathlib.Path(__file__).resolve().parent
os.chdir(ROOT)
OUT = ROOT / "resultats"
OUT.mkdir(exist_ok=True)

con = duckdb.connect()

for sql_file in sorted((ROOT / "sql").glob("*.sql")):
    statements = [s.strip() for s in sql_file.read_text(encoding="utf-8").split(";") if s.strip()]
    # on retire les lignes de commentaire pour repérer le type de requête
    code = lambda s: "\n".join(l for l in s.splitlines() if not l.strip().startswith("--")).strip()
    selects = [s for s in statements if not code(s).upper().startswith("CREATE")]
    for s in statements:
        if code(s).upper().startswith("CREATE"):
            con.execute(s)
    for i, s in enumerate(selects):
        df = con.sql(s).df()
        suffix = f"_{'abcdefgh'[i]}" if len(selects) > 1 else ""
        name = f"{sql_file.stem}{suffix}.csv"
        df.to_csv(OUT / name, index=False)
        print(f"\n== {name}\n{df.to_string(index=False)}")
