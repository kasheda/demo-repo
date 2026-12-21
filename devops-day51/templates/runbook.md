# Day 51 recovery runbook

1. Identify the failing environment, endpoint, and request ID.
2. Record the candidate digest and the known-good digest from the release record.
3. Confirm whether Jenkins reported `recovered_previous` or `rollback_failed`.
4. Verify the running backend image ID and request `/api/release` and `/api/prodlike-safety` through the prodlike gateway.
5. Save the logs and release outcome before retrying the candidate.
