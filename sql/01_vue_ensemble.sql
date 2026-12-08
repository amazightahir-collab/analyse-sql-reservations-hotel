-- 01 · Vue d'ensemble : volume, annulations, prix moyen et chiffre d'affaires par hôtel
-- Le chiffre d'affaires n'est compté que sur les séjours non annulés (prix moyen par nuit x nuits).
SELECT
    hotel,
    count(*)                                                            AS reservations,
    round(100.0 * avg(annulee::INT), 1)                                 AS taux_annulation_pct,
    round(avg(prix_moyen_nuit) FILTER (WHERE NOT annulee), 1)           AS prix_moyen_nuit_eur,
    round(avg(nb_nuits) FILTER (WHERE NOT annulee), 2)                  AS duree_moyenne_nuits,
    round(sum(prix_moyen_nuit * nb_nuits) FILTER (WHERE NOT annulee) / 1e6, 2) AS ca_realise_meur
FROM reservations
GROUP BY hotel
ORDER BY reservations DESC;
