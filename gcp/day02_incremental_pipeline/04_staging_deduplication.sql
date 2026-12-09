-- Day 02: Staging and Deduplication
-- Retain the latest valid record per business key.
-- Requires validated_batch temporary table.

CREATE TEMP TABLE staging_batch AS

SELECT
    order_id,
    vin,
    model,
    country,
    clean_status AS order_status,
    clean_amount AS order_amount_usd,
    updated_at
FROM validated_batch
WHERE validation_status = 'VALID'

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY updated_at DESC
) = 1;