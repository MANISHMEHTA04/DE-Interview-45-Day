-- Day 02: Idempotent Quarantine Processing
-- Requires validated_batch from the integrated pipeline.
-- Preserve rejected records without duplicate insertions.

MERGE `automotivedataengineeringdev.raw_automotive.day02_quarantine_vehicle_orders` T

USING (
    SELECT DISTINCT *
    FROM validated_batch
    WHERE validation_status != 'VALID'
) S

ON T.order_id IS NOT DISTINCT FROM S.order_id
AND T.updated_at IS NOT DISTINCT FROM S.updated_at
AND T.order_amount_usd IS NOT DISTINCT FROM S.order_amount_usd
AND T.vin IS NOT DISTINCT FROM S.vin
AND T.model IS NOT DISTINCT FROM S.model
AND T.country IS NOT DISTINCT FROM S.country
AND T.order_status IS NOT DISTINCT FROM S.order_status

WHEN NOT MATCHED THEN
INSERT (
    order_id,
    vin,
    model,
    country,
    order_status,
    order_amount_usd,
    updated_at,
    clean_amount,
    clean_status,
    validation_status,
    rejected_at
)
VALUES (
    S.order_id,
    S.vin,
    S.model,
    S.country,
    S.order_status,
    S.order_amount_usd,
    S.updated_at,
    S.clean_amount,
    S.clean_status,
    S.validation_status,
    CURRENT_TIMESTAMP()
);