-- Day 02: Pipeline Verification and Data Quality Checks

-- 1. Raw record count

SELECT COUNT(*) AS raw_records
FROM `automotivedataengineeringdev.raw_automotive.day02_incremental_batch`;


-- 2. Curated record count and uniqueness

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    MAX(updated_at) AS latest_updated_at
FROM `automotivedataengineeringdev.raw_automotive.day02_curated_vehicle_orders_v2`;


-- 3. Check duplicate business keys
-- Expected result: zero rows

SELECT
    order_id,
    COUNT(*) AS record_count
FROM `automotivedataengineeringdev.raw_automotive.day02_curated_vehicle_orders_v2`
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 4. Quarantine record count

SELECT COUNT(*) AS quarantined_records
FROM `automotivedataengineeringdev.raw_automotive.day02_quarantine_vehicle_orders`;


-- 5. Rejection reason summary

SELECT
    validation_status,
    COUNT(*) AS rejected_records
FROM `automotivedataengineeringdev.raw_automotive.day02_quarantine_vehicle_orders`
GROUP BY validation_status;


-- 6. Pipeline control verification

SELECT
    pipeline_name,
    last_watermark,
    last_run_timestamp,
    last_run_status
FROM `automotivedataengineeringdev.raw_automotive.pipeline_control`
WHERE pipeline_name = 'vehicle_orders';


-- 7. Check invalid curated amounts
-- Expected result: zero rows

SELECT *
FROM `automotivedataengineeringdev.raw_automotive.day02_curated_vehicle_orders_v2`
WHERE order_amount_usd IS NULL
   OR order_amount_usd < 0;