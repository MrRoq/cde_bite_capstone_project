WITH source AS (

    SELECT *
    FROM {{ source('postgres', 'order_items') }}

),

renamed AS (

    SELECT
        order_item_id,
        order_id,

        NULLIF(TRIM(item_name), '') AS item_name,
        UPPER(NULLIF(TRIM(item_category), '')) AS item_category,

        quantity,
        CAST(ROUND(unit_price, 2) AS NUMBER(12, 2)) AS unit_price,
        CAST(ROUND(line_total, 2) AS NUMBER(12, 2)) AS line_total,

        created_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed