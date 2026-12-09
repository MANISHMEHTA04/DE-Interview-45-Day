-- Day 02: Incremental Curated MERGE
-- Insert new orders and update existing orders
-- only when the source record is newer.

MERGE `automotivedataengineeringdev.raw_automotive.day02_curated_vehicle_orders_v2` T

USING staging_batch S

ON T.order_id = S.order_id

WHEN MATCHED
AND S.updated_at > T.updated_at

THEN UPDATE SET
    T.vin = S.vin,
    T.model = S.model,
    T.country = S.country,
    T.order_status = S.order_status,
    T.order_amount_usd = S.order_amount_usd,
    T.updated_at = S.updated_at

WHEN NOT MATCHED THEN

INSERT (
    order_id,
    vin,
    model,
    country,
    order_status,
    order_amount_usd,
    updated_at
)

VALUES (
    S.order_id,
    S.vin,
    S.model,
    S.country,
    S.order_status,
    S.order_amount_usd,
    S.updated_at
);