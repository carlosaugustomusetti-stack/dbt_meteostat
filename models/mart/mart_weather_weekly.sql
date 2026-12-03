-- models/mart/mart_weather_weekly.sql
SELECT
    airport_code
    ,station_id
    ,DATE_TRUNC('week', date)::DATE                        AS week_start
    ,EXTRACT(YEAR FROM DATE_TRUNC('week', date))::INT      AS year
    ,EXTRACT(WEEK FROM date)::INT                          AS calendar_week
    ,MODE() WITHIN GROUP (ORDER BY month_name)             AS month_name
    ,MODE() WITHIN GROUP (ORDER BY season)                 AS season
    ,ROUND(AVG(avg_temp_c), 1)                             AS avg_temp_c
    ,MIN(min_temp_c)                                       AS min_temp_c
    ,MAX(max_temp_c)                                       AS max_temp_c
    ,SUM(precipitation_mm)                                 AS total_precipitation_mm
    ,MAX(max_snow_mm)                                      AS max_snow_mm
    ,ROUND(AVG(avg_wind_direction), 0)                     AS avg_wind_direction
    ,ROUND(AVG(avg_wind_speed_kmh), 1)                     AS avg_wind_speed_kmh
    ,MAX(wind_peakgust_kmh)                                AS max_wind_peakgust_kmh
    ,ROUND(AVG(avg_pressure_hpa), 1)                       AS avg_pressure_hpa
    ,SUM(sun_minutes)                                      AS total_sun_minutes
    ,COUNT(*)                                              AS days_in_week
FROM {{ ref('prep_weather_daily') }}
GROUP BY airport_code, station_id, DATE_TRUNC('week', date), EXTRACT(WEEK FROM date)
ORDER BY airport_code, week_start