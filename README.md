# Réservations d'hôtels : analyse SQL des annulations, de la saisonnalité et des segments

> **En une phrase :** sur 119 390 réservations de deux hôtels portugais, j'utilise SQL (DuckDB) pour comprendre ce qui fait annuler les clients, comment le prix varie dans l'année et quels segments rapportent vraiment, avec des recommandations à la clé.

**Pourquoi ce projet ?** C'est le même type d'analyse que je fais en alternance chez **Dayuse** (réservation d'hôtels en journée) : suivi des réservations, des annulations, de la saisonnalité et des canaux d'acquisition. Ici, les données sont **publiques** : aucune donnée Dayuse n'est utilisée.

**Compétences SQL montrées :** nettoyage à la lecture (`nullstr`), CTE, `CASE WHEN`, agrégats filtrés (`FILTER`), fonctions de fenêtre (`RANK`, `LAG`, moyenne mobile, `SUM() OVER` pour les parts et cumuls), `QUALIFY`, `HAVING`.

## 1. Les données
- **Source :** *Hotel booking demand* (Antonio, Almeida & Nunes, *Data in Brief*, 2019), via TidyTuesday. Licence CC BY 4.0.
- **Périmètre :** un hôtel urbain à Lisbonne (*City Hotel*) et un resort en Algarve (*Resort Hotel*), arrivées de juillet 2015 à août 2017.
- **Nettoyage (`sql/00_preparation.sql`) :** les valeurs « NA » / « NULL » sont lues comme vides, puis j'exclus 827 lignes incohérentes (0 nuit, 0 voyageur, prix négatif ou aberrant). **118 563 réservations conservées.**
- **Chiffre d'affaires :** prix moyen par nuit × nombre de nuits, **uniquement sur les séjours non annulés**.

## 2. Vue d'ensemble (`01_vue_ensemble.sql`)
| Hôtel | Réservations | Taux d'annulation | Prix moyen / nuit | Durée moyenne | CA réalisé |
|---|---:|---:|---:|---:|---:|
| City Hotel (Lisbonne) | 78 898 | **41,9 %** | 106,6 € | 2,9 nuits | 14,4 M€ |
| Resort Hotel (Algarve) | 39 665 | 28,0 % | 92,0 € | 4,2 nuits | 11,6 M€ |

➡️ Plus de 4 réservations sur 10 sont annulées à Lisbonne : c'est le premier sujet à creuser.

## 3. Qu'est-ce qui fait annuler ? (`02_annulations.sql`)
![Taux d'annulation par délai de réservation](images/annulations_delai.png)

- **Le délai de réservation est le premier facteur :** à Lisbonne, on passe de 12 % d'annulation pour une réservation à moins de 7 jours à **64 %** au-delà de 6 mois.
- **Acompte et canal :** les réservations « non remboursables » via agences ou tour-opérateurs sont annulées à **99,6 %** (13 650 réservations). C'est un signal anormal : ces lignes ressemblent à des blocs d'allotement libérés plutôt qu'à de vraies annulations clients. Il faudrait les isoler avant tout calcul de prévision.
- **Les réservations directes annulent 2 fois moins** que celles des agences (15 % contre 32 %, sans acompte).

## 4. Saisonnalité du prix (`03_saisonnalite.sql`)
![Prix moyen par nuit, mois par mois](images/saisonnalite_prix.png)

- **Resort :** le prix moyen passe d'environ 50 € l'hiver à **189 € en août 2016** et **202 € en août 2017**. La demande se concentre sur l'été.
- **Hôtel urbain :** courbe plus plate (75 € à 138 €), avec une hausse régulière d'une année sur l'autre : **+19 à +25 % sur avril-juin 2017** par rapport à 2016 (calcul avec `LAG(…, 12)`).

## 5. Les marchés qui rapportent (`04_pays.sql`)
| Rang | Pays | Séjours | CA (k€) | Part du CA | Part cumulée | Annulation |
|---:|---|---:|---:|---:|---:|---:|
| 1 | Portugal | 20 449 | 5 540 | 21,4 % | 21,4 % | **57,3 %** |
| 2 | Royaume-Uni | 9 643 | 4 111 | 15,9 % | 37,3 % | 20,3 % |
| 3 | France | 8 457 | 3 098 | 12,0 % | 49,2 % | 18,6 % |
| 4 | Espagne | 6 368 | 2 246 | 8,7 % | 57,9 % | 25,5 % |
| 5 | Allemagne | 6 067 | 2 068 | 8,0 % | 65,9 % | 16,7 % |

➡️ **5 pays font 66 % du CA.** Le marché domestique est le premier en valeur mais annule près de 3 fois plus que les marchés britannique, français ou allemand.

## 6. Segments de clientèle (`05_segments.sql`)
![Part des réservations, part du CA et annulation par segment](images/segments.png)

| Segment | Part des réservations | Part du CA | Annulation | Prix moyen / nuit |
|---|---:|---:|---:|---:|
| Agences en ligne (Online TA) | 47,3 % | **52,7 %** | 36,9 % | 114,9 € |
| Agences / TO hors ligne | 20,3 % | 21,8 % | 34,5 % | 84,3 € |
| Direct | 10,5 % | 15,8 % | **15,5 %** | 115,5 € |
| Groupes | 16,7 % | 7,2 % | **61,2 %** | 77,6 € |
| Entreprises | 4,4 % | 2,2 % | 18,9 % | 68,1 € |

## 7. Fidélité et engagement (`06_fidelite.sql`)
- **Les clients fidèles annulent beaucoup moins :** 6,7 % contre 28,9 % pour les nouveaux clients au resort, 23,9 % contre 42,3 % en ville. En contrepartie, ils paient moins cher (environ 70 € la nuit contre 93 à 108 €), sans doute grâce à des tarifs négociés.
- **Les demandes spéciales sont un bon signal d'engagement :** 48 % d'annulation sans demande, 22 % avec une demande, 17 % avec 3 demandes ou plus.

## 8. Recommandations
1. **Réservations lointaines :** demander un acompte ou proposer un tarif non remboursable plus attractif au-delà de 90 jours, là où l'annulation dépasse 40 %.
2. **Canal direct :** il combine le meilleur prix moyen et le plus faible taux d'annulation. Ça justifie d'y orienter de l'acquisition (prix direct, avantages réservés au site).
3. **Groupes :** revoir les conditions des allotements (dates de libération, acompte), car le segment pèse 17 % des réservations, 7 % du CA, et annule à 61 %.
4. **Prévision :** exclure ou traiter à part les blocs « non remboursables » annulés à 99,6 % avant de prévoir l'occupation, sinon le modèle surestime les annulations.
5. **Suivi :** un indicateur simple de risque d'annulation (délai, segment, nombre de demandes spéciales) permettrait de cibler les relances avant l'arrivée.

## 9. Reproduire l'analyse
```bash
pip install duckdb pandas matplotlib
python run_all.py      # exécute sql/*.sql et écrit les résultats dans resultats/
python graphiques.py   # régénère les graphiques dans images/
```

## Structure du dépôt
```
├── data/hotels.csv.gz       # données brutes compressées (CC BY 4.0)
├── sql/                     # 00 à 06 : une requête par question
├── resultats/               # sorties CSV de chaque requête
├── images/                  # graphiques du README
├── run_all.py               # exécute toutes les requêtes avec DuckDB
├── graphiques.py
└── README.md
```

---
Amazigh TAHIR · [Portfolio](https://amazightahir-collab.github.io) · [LinkedIn](https://www.linkedin.com/in/amazigh-tahir)
