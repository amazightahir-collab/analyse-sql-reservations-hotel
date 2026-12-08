-- 06 · Clients fidèles vs nouveaux clients : annulent-ils moins ? Paient-ils plus ?
SELECT
    hotel,
    CASE WHEN client_fidele THEN 'Client fidèle' ELSE 'Nouveau client' END AS profil,
    count(*)                                                             AS reservations,
    round(100.0 * avg(annulee::INT), 1)                                  AS taux_annulation_pct,
    round(avg(prix_moyen_nuit) FILTER (WHERE NOT annulee), 1)            AS prix_moyen_nuit,
    round(avg(nb_demandes_speciales), 2)                                 AS demandes_speciales_moy
FROM reservations
GROUP BY ALL
ORDER BY hotel, profil;

-- Effet des demandes spéciales sur les annulations (signal d'engagement du client)
SELECT
    least(nb_demandes_speciales, 3)                                      AS nb_demandes_speciales_3plus,
    count(*)                                                             AS reservations,
    round(100.0 * avg(annulee::INT), 1)                                  AS taux_annulation_pct
FROM reservations
GROUP BY 1
ORDER BY 1;
