-- Day 02: Automotive Incremental Data Pipeline
-- BigQuery transactional ETL pipeline

BEGIN TRANSACTION;

-- STEP 1: Incremental extraction

CREATE TEMP TABLE incremental_batch AS
SELECT *
FROM `automotivedataengineeringdev.raw_automotive.day02_incremental_batch`
WHERE updated_at >= (
    SELECT TIMESTAMP_SUB(last_watermark, INTERVAL 2 DAY)
    FROM `automotivedataengineeringdev.raw_automotive.pipeline_control`
    WHERE pipeline_name = 'vehicle_orders'
);


-- STEP 2: Data cleaning and validation

CREATE TEMP TABLE validated_batch AS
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


-- STEP 3: Quarantine invalid records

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


-- STEP 4: Deduplicate valid records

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


-- STEP 5: Incremental curated MERGE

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


-- STEP 6: Update pipeline watermark

UPDATE `automotivedataengineeringdev.raw_automotive.pipeline_control`

SET
    last_watermark = GREATEST(
        last_watermark,
        COALESCE(
            (SELECT MAX(updated_at) FROM incremental_batch),
            last_watermark
        )
    ),

    last_run_timestamp = CURRENT_TIMESTAMP(),
    last_run_status = 'SUCCESS'

WHERE pipeline_name = 'vehicle_orders';


-- STEP 7: Commit all changes

COMMIT TRANSACTION;