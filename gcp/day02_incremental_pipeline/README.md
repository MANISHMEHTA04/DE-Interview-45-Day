# Day 02 — Automotive Incremental Data Engineering Pipeline

## Project Overview

A BigQuery-based incremental data processing pipeline developed using synthetic automotive vehicle order data as part of a Data Engineering portfolio project.

The pipeline processes vehicle order records, validates data quality, quarantines invalid records, deduplicates valid records and incrementally maintains a curated target table.

## Architecture

```mermaid
flowchart TD
    A[Source Systems] --> B[Google Cloud Storage]
    B --> C[BigQuery Raw Table]
    C --> D[Incremental Extraction]
    W[Pipeline Control Table] --> D
    D --> E[Data Validation]
    E -->|Invalid Records| F[Quarantine Table]
    E -->|Valid Records| G[Staging and Deduplication]
    G --> H[Curated MERGE]
    F --> I[Watermark Update]
    H --> I
    I --> J[Transaction Commit]
```

The integrated SQL script begins at the BigQuery raw layer. Upstream GCS ingestion was covered separately during Day 1.

## Technologies Used

- Google Cloud Platform
- Google Cloud Storage
- BigQuery
- GoogleSQL
- Git and GitHub

## Key Concepts Implemented

- Incremental data processing
- Watermark-based extraction
- Two-day lookback window
- Late-arriving data handling within the lookback period
- Data cleaning and validation
- SAFE_CAST and COALESCE
- Quarantine processing
- NULL-safe matching
- ROW_NUMBER and QUALIFY
- Incremental MERGE
- Idempotent data processing
- Temporary tables
- Multi-statement transactions
- Atomicity and rollback
- Data quality verification

## Pipeline Workflow

1. Extract incremental records using the stored watermark and lookback window.
2. Validate and normalize incoming records.
3. Insert invalid records into an idempotent quarantine table.
4. Deduplicate valid records using the business key and latest source timestamp.
5. Insert new records and update existing records using MERGE.
6. Advance the watermark based on the extracted batch.
7. Commit all changes within a single transaction.

## Validation Rules

| Rule | Rejection Reason |
|---|---|
| Missing or empty order ID | MISSING_ORDER_ID |
| NULL order amount | MISSING_AMOUNT |
| Non-numeric order amount | INVALID_AMOUNT |
| Negative order amount | NEGATIVE_AMOUNT |
| Valid record | VALID |

## Repository Structure

| File | Purpose |
|---|---|
| 01_incremental_extraction.sql | Watermark-based extraction |
| 02_data_validation.sql | Cleaning and validation |
| 03_quarantine_merge.sql | Rejected record processing |
| 04_staging_deduplication.sql | Latest valid record selection |
| 05_curated_merge.sql | Incremental target processing |
| 06_watermark_update.sql | Pipeline control update |
| 07_integrated_pipeline.sql | Complete transactional pipeline |
| 08_pipeline_verification.sql | Data quality and execution checks |

## Execution Instructions

The integrated pipeline requires the existing BigQuery raw, curated, quarantine and pipeline control tables.

Run `07_integrated_pipeline.sql` as a single BigQuery multi-statement script.

Run `08_pipeline_verification.sql` after execution to validate the results.

Files 01–06 document individual pipeline components. Some depend on temporary tables and are not independently executable.

Replace the project and dataset identifiers when deploying to another environment.

## Verified Test Results

| Metric | Result |
|---|---|
| Raw records | 18 |
| Curated records | 17 |
| Unique curated order IDs | 17 |
| Quarantined records | 4 |
| Pipeline execution status | SUCCESS |
| Final watermark | 2026-12-04 11:00:00 UTC |
| Curated MERGE replay | Zero affected rows |

These counts represent different processing layers and are not directly additive.

## Future Enhancements

- Cloud Composer orchestration
- Automated scheduling and retries
- Pipeline execution audit table
- Failure logging and alerting
- Ingestion timestamp-based extraction
- Partitioning and clustering optimization
- Deterministic deduplication for identical timestamps
- Missing timestamp validation
- Concurrent execution protection
- CI/CD deployment across environments

## Learning Outcome

Implemented and tested an incremental, transactional and idempotent BigQuery data processing pipeline with data quality controls, rejection handling and watermark management.

This is a hands-on portfolio implementation using synthetic data, not a production deployment or a representation of professional project experience.