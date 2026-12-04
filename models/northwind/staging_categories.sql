WITH source_data AS (
    SELECT 
    * 
    FROM {{source('northwind','categories')}}
    )
    SELECT 
    categoryid as category_id
    , categoryname as category_name
    --, description
    --, picture
    FROM 
    source_data
    ;
