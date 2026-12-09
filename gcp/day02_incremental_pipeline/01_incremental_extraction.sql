-- Day 02: Incremental Data Extraction
-- Extract records using a two-day lookback window.

SELECT *
FROM `automotivedataengineeringdev.raw_automotive.day02_incremental_batch`
WHERE updated_at >= (
    SELECT TIMESTAMP_SUB(last_watermark, INTERVAL 2 DAY)
    FROM `automotivedataengineeringdev.raw_automotive.pipeline_control`
    WHERE pipeline_name = 'vehicle_orders'
);