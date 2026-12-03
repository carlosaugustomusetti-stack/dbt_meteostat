-- models/mart/mart_faa_stats.sql
WITH departures AS (
    SELECT
        origin                                      AS faa
        ,COUNT(DISTINCT dest)                       AS nunique_to
        ,COUNT(*)                                   AS dep_planned
        ,SUM(cancelled)                             AS dep_cancelled
        ,SUM(diverted)                              AS dep_diverted
    FROM {{ ref('prep_flights') }}
    GROUP BY origin
),
arrivals AS (
    SELECT
        dest                                        AS faa
        ,COUNT(DISTINCT origin)                     AS nunique_from
        ,COUNT(*)                                   AS arr_planned
        ,SUM(cancelled)                             AS arr_cancelled
        ,SUM(diverted)                              AS arr_diverted
    FROM {{ ref('prep_flights') }}
    GROUP BY dest
),
-- optional: unique airplanes / airlines per airport per day
daily_unique AS (
    SELECT
        faa
        ,flight_date
        ,COUNT(DISTINCT tail_number)                AS n_airplanes
        ,COUNT(DISTINCT airline)                    AS n_airlines
    FROM (
        SELECT origin AS faa, flight_date, tail_number, airline FROM {{ ref('prep_flights') }}
        UNION ALL
        SELECT dest   AS faa, flight_date, tail_number, airline FROM {{ ref('prep_flights') }}
    ) AS all_movements
    GROUP BY faa, flight_date
),
avg_unique AS (
    SELECT
        faa
        ,ROUND(AVG(n_airplanes), 1)                 AS avg_unique_airplanes
        ,ROUND(AVG(n_airlines), 1)                  AS avg_unique_airlines
    FROM daily_unique
    GROUP BY faa
)
SELECT
    a.faa
    ,a.name
    ,a.city
    ,a.country
    ,d.nunique_to
    ,ar.nunique_from
    ,d.dep_planned + ar.arr_planned                 AS total_planned
    ,d.dep_cancelled + ar.arr_cancelled             AS total_cancelled
    ,d.dep_diverted + ar.arr_diverted               AS total_diverted
    ,(d.dep_planned + ar.arr_planned)
     - (d.dep_cancelled + ar.arr_cancelled)
     - (d.dep_diverted + ar.arr_diverted)           AS total_occurred
    ,u.avg_unique_airplanes
    ,u.avg_unique_airlines
FROM {{ ref('prep_airports') }} AS a
JOIN departures AS d  ON a.faa = d.faa
JOIN arrivals   AS ar ON a.faa = ar.faa
LEFT JOIN avg_unique AS u ON a.faa = u.faa
ORDER BY total_planned DESC