-- Day 02: Pipeline Control and Watermark Update
-- Advance the watermark using the processed batch.
-- Prevent NULL watermarks and backward movement.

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