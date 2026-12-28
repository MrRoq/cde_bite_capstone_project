WITH source AS (

    SELECT *
    FROM {{ source('gdrive', 'support_refunds_disputes') }}

),

renamed AS (

    SELECT
        ticket_id,
        TRY_TO_UUID(TRIM(REPLACE(order_id, '#', ''))) AS order_id,

        NULLIF(TRIM(reason), '') AS reason,

        CAST(ROUND(refund_amount, 2) AS NUMBER(12, 2)) AS refund_amount,

        UPPER(NULLIF(TRIM(status), '')) AS status,
        TRY_TO_TIMESTAMP(created_at) AS created_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed