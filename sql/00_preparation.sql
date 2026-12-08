-- 00 · Préparation : chargement et nettoyage
-- Le CSV contient des valeurs manquantes écrites "NA" ou "NULL" : on les déclare comme NULL.
CREATE OR REPLACE TABLE reservations_brutes AS
SELECT *
FROM read_csv('data/hotels.csv.gz', header = true, nullstr = ['NA', 'NULL'], sample_size = -1);

-- Table de travail : une ligne par réservation, avec les champs dérivés utiles à l'analyse
CREATE OR REPLACE TABLE reservations AS
SELECT
    hotel,
    is_canceled = 1                                                     AS annulee,
    lead_time                                                           AS delai_reservation_j,
    make_date(arrival_date_year,
              month(strptime(arrival_date_month, '%B')),
              arrival_date_day_of_month)                                AS date_arrivee,
    stays_in_weekend_nights + stays_in_week_nights                      AS nb_nuits,
    adults + coalesce(children, 0) + babies                             AS nb_personnes,
    country                                                             AS pays,
    market_segment                                                      AS segment,
    distribution_channel                                                AS canal,
    deposit_type                                                        AS type_acompte,
    customer_type                                                       AS type_client,
    is_repeated_guest = 1                                               AS client_fidele,
    adr                                                                 AS prix_moyen_nuit,
    total_of_special_requests                                           AS nb_demandes_speciales
FROM reservations_brutes
-- Exclusions : séjours sans nuit, réservations sans voyageur, prix négatifs ou aberrants
WHERE stays_in_weekend_nights + stays_in_week_nights > 0
  AND adults + coalesce(children, 0) + babies > 0
  AND adr >= 0 AND adr < 5000;

-- Contrôle : combien de lignes ont été écartées ?
SELECT
    (SELECT count(*) FROM reservations_brutes)                          AS lignes_brutes,
    (SELECT count(*) FROM reservations)                                 AS lignes_conservees,
    (SELECT count(*) FROM reservations_brutes)
      - (SELECT count(*) FROM reservations)                             AS lignes_exclues;
