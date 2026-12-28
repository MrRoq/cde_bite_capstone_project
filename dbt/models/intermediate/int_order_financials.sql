WITH orders AS (

    SELECT * FROM {{ ref('stg_postgres__orders') }}

),

latest_successful_payment AS (

    SELECT
        order_id,
        payment_id,
        payment_method,
        amount AS payment_amount
    FROM {{ ref('stg_postgres__payments') }}
    WHERE payment_status = 'SUCCESS'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY attempt_number DESC) = 1

),

refund_totals AS (

    SELECT
        order_id,
        SUM(refund_amount) AS refund_amount
    FROM {{ ref('stg_gdrive__support_refunds_disputes') }}
    GROUP BY order_id

),

commission AS (

    SELECT
        order_id,
        commission_pct
    FROM orders
    LEFT JOIN {{ ref('stg_gdrive__restuarant_commission_contracts') }} AS c
        ON orders.restaurant_id = c.restaurant_id
        AND orders.placed_at::DATE >= c.effective_from
        AND (c.effective_to IS NULL OR orders.placed_at::DATE <= c.effective_to)
    QUALIFY ROW_NUMBER() OVER (PARTITION BY orders.order_id ORDER BY c.effective_from DESC NULLS LAST) = 1

),

courier_shift_cost AS (

    SELECT
        orders.order_id,
        SUM(shifts.base_hourly_rate) * (
            TIMESTAMPDIFF('second', orders.placed_at, COALESCE(orders.delivered_at, orders.placed_at)) / 3600.0
        ) AS courier_cost_estimate
    FROM orders
    LEFT JOIN {{ ref('stg_gdrive__courier_shifts_incentives') }} AS shifts
        ON orders.courier_id = shifts.courier_id
        AND orders.placed_at::DATE >= shifts.shift_start_ts::DATE
        AND orders.placed_at::DATE <= shifts.shift_end_ts::DATE
    GROUP BY orders.order_id, orders.delivered_at, orders.placed_at

)

SELECT
    orders.order_id,
    orders.user_id,
    orders.restaurant_id,
    orders.courier_id,
    orders.promo_code,
    orders.order_status,

    orders.subtotal_amount,
    orders.delivery_fee,
    orders.discount_amount,
    orders.total_amount,

    latest_successful_payment.payment_method,
    latest_successful_payment.payment_amount,
    COALESCE(refund_totals.refund_amount, 0) AS refund_amount,

    commission.commission_pct,
    ROUND(orders.subtotal_amount * commission.commission_pct / 100, 2) AS commission_cost,

    courier_shift_cost.courier_cost_estimate,

    orders.placed_at,
    orders.delivered_at,
    orders.cancelled_at

FROM orders
LEFT JOIN latest_successful_payment
    ON orders.order_id = latest_successful_payment.order_id
LEFT JOIN refund_totals
    ON orders.order_id = refund_totals.order_id
LEFT JOIN commission
    ON orders.order_id = commission.order_id
LEFT JOIN courier_shift_cost
    ON orders.order_id = courier_shift_cost.order_id