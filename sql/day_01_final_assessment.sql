-- Day 1 SQL final assessment — BigQuery Standard SQL
-- Submitted and corrected on 2026-12-02.
-- These are illustrative synthetic datasets; table names presume corresponding lab tables.

-- Q1. Latest status per VIN (2/2)
SELECT vin, status, updated_at
FROM vehicle_status_history
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY vin ORDER BY updated_at DESC
) = 1;

-- Q2. Country-level order counts, delivered counts and delivered revenue (2/2)
SELECT
  country,
  COUNT(*) AS total_orders,
  COUNTIF(status = 'DELIVERED') AS delivered_orders,
  SUM(CASE WHEN status = 'DELIVERED' THEN amount ELSE 0 END) AS delivered_revenue
FROM vehicle_orders
GROUP BY country;

-- Q3. One row per VIN after deduplicating orders and status history (1.75/2 after correction)
-- DISTINCT vin, model works when duplicate order rows are identical.
WITH orders_dedup AS (
  SELECT DISTINCT vin, model FROM vehicle_orders
),
latest_status AS (
  SELECT vin, status
  FROM vehicle_status_history
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY vin ORDER BY updated_at DESC
  ) = 1
)
SELECT o.vin, o.model, s.status
FROM orders_dedup AS o
INNER JOIN latest_status AS s USING (vin);

-- Q3 corrective: when model may change, select latest row by VIN instead of DISTINCT.
SELECT vin, model, updated_at
FROM vehicle_orders
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY vin ORDER BY updated_at DESC
) = 1;

-- Q4. Immediately preceding vehicle status (1.5/2 after correction)
SELECT
  vin,
  status,
  LAG(status) OVER (
    PARTITION BY vin ORDER BY updated_at
  ) AS previous_status
FROM vehicle_status_history;

-- Q5. Days from order to delivery only when delivered (2/2 after correction)
SELECT
  vin,
  status,
  CASE
    WHEN status = 'DELIVERED' THEN DATE_DIFF(delivery_date, order_date, DAY)
    ELSE NULL
  END AS delivery_days
FROM vehicle_orders;

-- Interview learning notes:
-- * DISTINCT applies to the combination of all selected columns.
-- * A JOIN can multiply rows for repeated matching keys.
-- * Deduplicate at business-key grain before joining when appropriate.
-- * BigQuery uses DATE_DIFF(end_date, start_date, DAY).
-- * Add deterministic tie-breakers if updated_at timestamps can tie.
