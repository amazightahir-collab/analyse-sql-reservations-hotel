-- 05 · Segments de clientèle : volume, prix, annulations et poids dans le chiffre d'affaires
SELECT
    segment,
    count(*)                                                             AS reservations,
    round(100.0 * count(*) / sum(count(*)) OVER (), 1)                   AS part_reservations_pct,
    round(100.0 * avg(annulee::INT), 1)                                  AS taux_annulation_pct,
    round(avg(prix_moyen_nuit) FILTER (WHERE NOT annulee), 1)            AS prix_moyen_nuit,
    round(100.0 * sum(prix_moyen_nuit * nb_nuits) FILTER (WHERE NOT annulee)
          / sum(sum(prix_moyen_nuit * nb_nuits) FILTER (WHERE NOT annulee)) OVER (), 1) AS part_ca_pct
FROM reservations
GROUP BY segment
HAVING count(*) >= 100
ORDER BY part_ca_pct DESC;
