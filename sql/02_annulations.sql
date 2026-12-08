-- 02 · Annulations : qu'est-ce qui fait annuler ?
-- a) Par délai de réservation (tranches), pour chaque hôtel
WITH tranches AS (
    SELECT *,
        CASE
            WHEN delai_reservation_j <= 7   THEN '1. 0-7 j'
            WHEN delai_reservation_j <= 30  THEN '2. 8-30 j'
            WHEN delai_reservation_j <= 90  THEN '3. 31-90 j'
            WHEN delai_reservation_j <= 180 THEN '4. 91-180 j'
            ELSE                                 '5. > 180 j'
        END AS tranche_delai
    FROM reservations
)
SELECT
    tranche_delai,
    count(*)                                                            AS reservations,
    round(100.0 * avg(annulee::INT) FILTER (WHERE hotel = 'City Hotel'), 1)   AS annulation_city_pct,
    round(100.0 * avg(annulee::INT) FILTER (WHERE hotel = 'Resort Hotel'), 1) AS annulation_resort_pct
FROM tranches
GROUP BY tranche_delai
ORDER BY tranche_delai;

-- b) Par type d'acompte et par canal de distribution
SELECT
    type_acompte,
    canal,
    count(*)                                                            AS reservations,
    round(100.0 * avg(annulee::INT), 1)                                 AS taux_annulation_pct
FROM reservations
GROUP BY type_acompte, canal
HAVING count(*) >= 500
ORDER BY taux_annulation_pct DESC;
