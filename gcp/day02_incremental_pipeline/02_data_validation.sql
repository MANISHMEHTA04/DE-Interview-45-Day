-- Day 02: Data Cleaning and Validation
-- Identify valid and invalid records.

WITH incremental_batch AS (
    SELECT *
    FROM `automotivedataengineeringdev.raw_automotive.day02_incremental_batch`
    WHERE updated_at >= (
        SELECT TIMESTAMP_SUB(last_watermark, INTERVAL 2 DAY)
        FROM `automotivedataengineeringdev.raw_automotive.pipeline_control`
        WHERE pipeline_name = 'vehicle_orders'
    )
)

SELECT *,
    SAFE_CAST(order_amount_usd AS NUMERIC) AS clean_amount,

    COALESCE(
        NULLIF(UPPER(TRIM(order_status)), ''),
        'UNKNOWN'
    ) AS clean_status,

    CASE
        WHEN order_id IS NULL OR TRIM(order_id) = ''
            THEN 'MISSING_ORDER_ID'
        WHEN order_amount_usd IS NULL
            THEN 'MISSING_AMOUNT'
        WHEN SAFE_CAST(order_amount_usd AS NUMERIC) IS NULL
            THEN 'INVALID_AMOUNT'
        WHEN SAFE_CAST(order_amount_usd AS NUMERIC) < 0
            THEN 'NEGATIVE_AMOUNT'
        ELSE 'VALID'
    END AS validation_status

FROM incremental_batch;