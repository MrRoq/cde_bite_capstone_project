WITH source AS (

    SELECT *
    FROM {{ source('gdrive', 'marketing_campaigns_promos') }}

),

renamed AS (

    SELECT
        campaign_promo_id,
        NULLIF(TRIM(campaign_name), '') AS campaign_name,
        UPPER(NULLIF(TRIM(promo_code), '')) AS promo_code,
        UPPER(NULLIF(TRIM(discount_type), '')) AS discount_type,

        discount_value,
        min_order_subtotal,

        TRY_TO_DATE(start_date) AS start_date,
        TRY_TO_DATE(end_date) AS end_date,
        NULLIF(TRIM(target_city), '') AS target_city,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed