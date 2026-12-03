-- models/mart/mart_route_stats.sql
WITH route_stats AS (
    SELECT
        origin
        ,dest
        ,COUNT(*)                                   AS total_flights
        ,COUNT(DISTINCT tail_number)                AS nunique_airplanes
        ,COUNT(DISTINCT airline)                    AS nunique_airlines
        ,ROUND(AVG(actual_elapsed_time), 1)         AS avg_actual_elapsed_time
        ,ROUND(AVG(arr_delay), 1)                   AS avg_arr_delay
        ,MAX(arr_delay)                             AS max_arr_delay
        ,MIN(arr_delay)                             AS min_arr_delay
        ,SUM(cancelled)                             AS total_cancelled
        ,SUM(diverted)                              AS total_diverted
    FROM {{ ref('prep_flights') }}
    GROUP BY origin, dest
)
SELECT
    o.city      AS origin_city
    ,o.country  AS origin_country
    ,o.name     AS origin_name
    ,r.origin
    ,r.dest
    ,d.city     AS dest_city
    ,d.country  AS dest_country
    ,d.name     AS dest_name
    ,r.total_flights
    ,r.nunique_airplanes
    ,r.nunique_airlines
    ,r.avg_actual_elapsed_time
    ,r.avg_arr_delay
    ,r.max_arr_delay
    ,r.min_arr_delay
    ,r.total_cancelled
    ,r.total_diverted
FROM route_stats AS r
LEFT JOIN {{ ref('prep_airports') }} AS o ON r.origin = o.faa   -- origin airport
LEFT JOIN {{ ref('prep_airports') }} AS d ON r.dest   = d.faa   -- destination airport
ORDER BY r.total_flights DESC