WITH financials AS (

    SELECT * FROM {{ ref('int_order_financials') }}

),

timing AS (

    SELECT
        order_id,
        total_delivery_mins,
        delay_vs_estimate_mins
    FROM {{ ref('int_order_timing') }}

)

SELECT
    financials.order_id,
    financials.user_id,
    financials.restaurant_id,
    financials.courier_id,
    financials.order_status,
    financials.placed_at,

    -- Revenue
    financials.subtotal_amount,
    financials.delivery_fee,
    financials.discount_amount,
    financials.total_amount,

    -- Costs
    financials.payment_amount,
    financials.refund_amount,
    financials.commission_pct,
    financials.commission_cost,
    financials.courier_cost_estimate,

    -- Net contribution: revenue minus all costs
    financials.subtotal_amount
        - financials.refund_amount
        - financials.commission_cost
        - financials.courier_cost_estimate
        AS net_contribution,

    -- Delivery performance context
    timing.total_delivery_mins,
    timing.delay_vs_estimate_mins

FROM financials
LEFT JOIN timing
    ON financials.order_id = timing.order_id