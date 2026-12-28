WITH source AS (

    SELECT *
    FROM {{ source('postgres', 'payments') }}

),

renamed AS (

    SELECT
        payment_id,
        order_id,

        UPPER(NULLIF(TRIM(payment_method), '')) AS payment_method,
        UPPER(NULLIF(TRIM(payment_status), '')) AS payment_status,
        CAST(ROUND(amount, 2) AS NUMBER(12, 2)) AS amount,
        UPPER(NULLIF(TRIM(currency), '')) AS currency,
        NULLIF(TRIM(provider_txn_ref), '') AS provider_txn_ref,

        attempt_number,

        created_at,
        updated_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed