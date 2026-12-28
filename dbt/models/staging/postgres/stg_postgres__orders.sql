
with source as (

    select *
    from {{ source('postgres', 'orders') }}

),

renamed as (

    select
        order_id,
        user_id,
        restaurant_id,
        courier_id,

        delivery_latitude,
        delivery_longitude,

        nullif(trim(promo_code), '') as promo_code,
        upper(trim(order_status)) as order_status,

        cast(round(subtotal_amount, 2) as number(12, 2)) as subtotal_amount,
        cast(round(delivery_fee, 2) as number(12, 2)) as delivery_fee,
        cast(round(discount_amount, 2) as number(12, 2)) as discount_amount,
        cast(round(total_amount, 2) as number(12, 2)) as total_amount,

        placed_at,
        preparing_at,
        picked_up_at,
        delivered_at,
        cancelled_at,
        updated_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    from source

)

select * from renamed
