-- 04 · Marchés : quels pays rapportent le plus ?
-- RANK() pour le classement, SUM() OVER () pour la part du total et la part cumulée.
WITH ca_pays AS (
    SELECT
        pays,
        count(*) FILTER (WHERE NOT annulee)                              AS sejours,
        sum(prix_moyen_nuit * nb_nuits) FILTER (WHERE NOT annulee)       AS ca,
        round(100.0 * avg(annulee::INT), 1)                              AS taux_annulation_pct
    FROM reservations
    WHERE pays IS NOT NULL
    GROUP BY pays
)
SELECT
    rank() OVER (ORDER BY ca DESC)                                       AS rang,
    pays,
    sejours,
    round(ca / 1e3, 0)                                                   AS ca_keur,
    round(100.0 * ca / sum(ca) OVER (), 1)                               AS part_ca_pct,
    round(100.0 * sum(ca) OVER (ORDER BY ca DESC) / sum(ca) OVER (), 1)  AS part_cumulee_pct,
    taux_annulation_pct
FROM ca_pays
QUALIFY rang <= 10
ORDER BY rang;
