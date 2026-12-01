# GCP Day 1 — Automotive batch ingestion (portfolio lab)

**Preparation mission:** 45-day Data Engineering interview track (study day 1: 2026-11-26; GCP lab completed by 2026-12-01).  
**Scope:** Synthetic, learning-only data. This is not a claim of production deployment.

## Architecture implemented

```text
Synthetic vehicle_orders.csv (12 rows)
           |
           v
Cloud Storage: automotive-de-dev-raw/vehicle_orders/vehicle_orders.csv
           |
           +--> BigQuery external table: raw_automotive.vehicle_orders_external
           |
           +--> BigQuery native table: raw_automotive.vehicle_orders
           |
           +--> Service-account-authenticated LOAD DATA OVERWRITE
                  --> raw_automotive.vehicle_orders_sa_test (12 rows)
```

- GCP project: `automotivedataengineeringdev`; BigQuery dataset: `raw_automotive`.
- Region: `asia-south1` (Mumbai).
- Service account: dedicated ingestion identity; impersonated via temporary token instead of downloading a JSON key.
- Permissions applied: **Storage Object Viewer** on source bucket (read); **BigQuery Job User** on project (run jobs); **BigQuery Data Editor** on dataset (write tables). User impersonation was separately authorized using **Service Account Token Creator** on that identity.
- Validation: queried native and external tables; verified service-account identity and a 12-row test load. Confirmed write to GCS fails without `storage.objects.create` (expected least-privilege denial).
- No automated schedule, orchestrator, Dataform job or production curated/quarantine pipeline has been implemented yet.

## Sample BigQuery SQL

```sql
-- Check the test load.
SELECT COUNT(*) AS total_records
FROM `automotivedataengineeringdev.raw_automotive.vehicle_orders_sa_test`;

-- Review missing statuses.
SELECT COUNTIF(order_status IS NULL) AS missing_status_count
FROM `automotivedataengineeringdev.raw_automotive.vehicle_orders`;

-- Identify duplicate order IDs.
SELECT order_id, COUNT(*) AS record_count
FROM `automotivedataengineeringdev.raw_automotive.vehicle_orders`
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Latest row per order ID; add a stable tie-breaker if timestamps can tie.
SELECT *
FROM `automotivedataengineeringdev.raw_automotive.vehicle_orders`
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY order_id
  ORDER BY updated_at DESC
) = 1;

-- Conditional aggregation: delivered vehicle count.
SELECT COUNTIF(LOWER(order_status) = 'delivered') AS delivered_count
FROM `automotivedataengineeringdev.raw_automotive.vehicle_orders`;
```

## Important interview takeaways

1. **Colossus:** distributed storage; **Capacitor:** BigQuery columnar storage format; **Dremel:** distributed SQL processing; **Jupiter:** high-speed network.
2. **Native vs external:** native tables hold a BigQuery-managed copy; a GCS-backed external table refers to source objects and breaks if those objects are deleted.
3. **Shuffle:** redistribute intermediate records by key; **data skew:** uneven distribution; **broadcast join:** small input copied to workers processing a large input; **hash/shuffle join:** redistributes large inputs by key.
4. **JOIN cardinality:** two rows matching three rows on the same key can generate six joined rows. Deduplicate to the correct business grain before joining when appropriate.
5. **Raw preservation:** supports reprocessing, auditing, reconciliation and incident recovery. Do not conflate repeated VINs (valid status history) with identical duplicate events.
6. **Retention vs lifecycle:** retention protects objects for a minimum duration; lifecycle can transition storage class or delete eligible objects.
7. **Budgets:** alerts do not automatically cap spending or stop jobs.

## Follow-up implementation gaps

- Add raw STRING landing and validated curated/quarantine tables for malformed timestamps, NULL status and negative order amounts.
- Design idempotent repeatable loads, timestamp tie-breaking, and actual incremental updates.
- Add Dataform assertions, orchestrated ingestion, CI/CD, monitoring and cost controls.
- Verify that all examples are synthetic before publishing. Do not commit secrets or access tokens.

## Official documentation

- [Service account impersonation](https://cloud.google.com/iam/docs/service-account-impersonation)
- [Load CSV from Cloud Storage](https://cloud.google.com/bigquery/docs/loading-data-cloud-storage-csv)
- [Query performance practices](https://cloud.google.com/bigquery/docs/best-practices-performance-compute)
- [Cloud Storage retention](https://cloud.google.com/storage/docs/bucket-lock)
