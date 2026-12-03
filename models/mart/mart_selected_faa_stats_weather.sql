-- models/mart/mart_selected_faa_stats_weather.sql
WITH departures AS (
    SELECT
        origin                                      AS faa
        ,flight_date
        ,COUNT(DISTINCT dest)                       AS nunique_to
        ,COUNT(*)                                   AS dep_planned
        ,SUM(cancelled)                             AS dep_cancelled
        ,SUM(diverted)                              AS dep_diverted
    FROM {{ ref('prep_flights') }}
    GROUP BY origin, flight_date
),
arrivals AS (
    SELECT
        dest                                        AS faa
        ,flight_date
        ,COUNT(DISTINCT origin)                     AS nunique_from
        ,COUNT(*)                                   AS arr_planned
        ,SUM(cancelled)                             AS arr_cancelled
        ,SUM(diverted)                              AS arr_diverted
    FROM {{ ref('prep_flights') }}
    GROUP BY dest, flight_date
),
daily_unique AS (
    SELECT
        faa
        ,flight_date
        ,COUNT(DISTINCT tail_number)                AS nunique_airplanes
        ,COUNT(DISTINCT airline)                    AS nunique_airlines
    FROM (
        SELECT origin AS faa, flight_date, tail_number, airline FROM {{ ref('prep_flights') }}
        UNION ALL
        SELECT dest   AS faa, flight_date, tail_number, airline FROM {{ ref('prep_flights') }}
    ) AS all_movements
    GROUP BY faa, flight_date
),
weather_daily AS (
    SELECT
        airport_code                                AS faa
        ,timestamp::DATE                            AS flight_date
        ,MIN(temp_c)                                AS min_temp_c
        ,MAX(temp_c)                                AS max_temp_c
        ,SUM(precipitation_mm)                      AS precipitation_mm
        ,MAX(snow_mm)                               AS max_snow_mm
        ,ROUND(AVG(wind_direction), 0)              AS avg_wind_direction
        ,ROUND(AVG(wind_speed_kmh), 1)              AS avg_wind_speed_kmh
        ,MAX(wind_peakgust_kmh)                     AS wind_peakgust_kmh
    FROM {{ ref('prep_weather_hourly') }}
    GROUP BY airport_code, timestamp::DATE
)
SELECT
    w.flight_date                                   AS date
    ,w.faa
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
    ,u.nunique_airplanes
    ,u.nunique_airlines
    ,w.min_temp_c
    ,w.max_temp_c
    ,w.precipitation_mm
    ,w.max_snow_mm
    ,w.avg_wind_direction
    ,w.avg_wind_speed_kmh
    ,w.wind_peakgust_kmh
FROM weather_daily AS w
JOIN departures AS d   ON w.faa = d.faa  AND w.flight_date = d.flight_date
JOIN arrivals   AS ar  ON w.faa = ar.faa AND w.flight_date = ar.flight_date
LEFT JOIN daily_unique AS u ON w.faa = u.faa AND w.flight_date = u.flight_date
LEFT JOIN {{ ref('prep_airports') }} AS a ON w.faa = a.faa
ORDER BY w.faa, date