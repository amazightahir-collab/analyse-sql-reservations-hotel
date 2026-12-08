-- 03 · Saisonnalité : prix moyen par nuit et nuitées vendues, mois par mois
-- Fonctions de fenêtre : moyenne mobile sur 3 mois et évolution vs même mois de l'année précédente.
WITH mensuel AS (
    SELECT
        hotel,
        date_trunc('month', date_arrivee)::DATE                          AS mois,
        sum(nb_nuits) FILTER (WHERE NOT annulee)                         AS nuitees_vendues,
        round(avg(prix_moyen_nuit) FILTER (WHERE NOT annulee), 1)        AS prix_moyen_nuit
    FROM reservations
    GROUP BY ALL
)
SELECT
    hotel,
    mois,
    nuitees_vendues,
    prix_moyen_nuit,
    round(avg(prix_moyen_nuit) OVER (PARTITION BY hotel ORDER BY mois
                                     ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS prix_moyenne_mobile_3m,
    round(100.0 * (prix_moyen_nuit / lag(prix_moyen_nuit, 12) OVER (PARTITION BY hotel ORDER BY mois) - 1), 1)
                                                                         AS evolution_prix_vs_n1_pct
FROM mensuel
ORDER BY hotel, mois;
