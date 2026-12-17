# Business partner migration

Independent SAP workflow simulation using Python and SQLite. All fixtures are synthetic. No SAP tenant, proprietary APIs or live postings are involved.

## Business requirement

Stage legacy customer identifiers, detect duplicate tax keys and reconcile opening balances. Export ready rows for a mock cutover.

## Run locally

Use Python 3.11+ with SQLite JSON and window functions. No packages to install.

    python -m unittest -v
    python app.py

Open http://127.0.0.1:8080 and stop with Ctrl+C. Run one workspace at a time. On the first launch, use python app.py 100000 for a larger batch. Subsequent runs reuse demo.db. Back it up before changing the schema. This is a single-user local demo without authentication.

## Acceptance walkthrough

1. Inspect the newest case. Expect **Mismatch** and delta = -100.
2. Edit that case and set **target_balance** to **9800**. Expect **Ready**.
3. Filter by the new status, export the results and verify the latest audit entry. Adding a second copy may affect duplicate checks.

## Design

The form validates whole nonnegative numbers. Monetary inputs use whole INR. Each SQLite transaction writes a case and a trigger records its values. The report view in schema.sql computes results on demand. The dashboard and CSV share this view. Large batches can make interactive queries slower. Input order is legacy_id, tax_key, company, source_balance, target_balance.

The generated scenarios intentionally include inconsistent inputs for exception testing. Business rules are simplified assumptions for this exercise. Review them with process owners before any real implementation.
