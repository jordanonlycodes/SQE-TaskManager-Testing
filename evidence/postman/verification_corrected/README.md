# Corrected Postman safety verification

All files here are **new verification evidence**. The accepted original eight-request Newman reports remain one level above, unchanged. No JMeter run was repeated.

| File | What it records |
|---|---|
| `newman-results.json`, `newman-console.txt` | Corrected collection on a new disposable SQLite database: 10 HTTP requests, 10 counted assertions, 0 failures. Added independent GET after PUT and final baseline-ID check. |
| `isolated_server.json` | Actual resolved database path for that ten-request run. The terminal host terminated the server on Ctrl+C before the helper could record cleanup; this record establishes isolation but does **not** independently establish cleanup. |
| `controlled_failure_collection.json` | Temporary copy of the corrected collection with a deliberately invalid create body and preloaded stale `task_id`. The canonical collection was not changed for this check. |
| `controlled_failure_results.json`, `controlled_failure_console.txt` | Newman 6.2.3 intentionally failed the create assertion, reported the skip reason, and executed only five HTTP requests. Task-specific GET, PUT and DELETE were absent. |
| `controlled_failure_safety_check.json` | Protected sentinel task was unchanged before/after the failed run and then cleaned up with HTTP 204. |
| `guard_only_collection.json`, `guard_only_results.json`, `guard_only_console.txt`, `guard_only_safety_check.json` | Direct pre-request guard check: an empty collection `task_id` plus stale environment ID led to **zero HTTP requests**, one visible failed assertion, and nonzero Newman exit. |
| `isolated_server_cleanup_check.json` | Separate startup using the final helper and a graceful stop-file shutdown: resolved SQLite database was inside its temporary directory, the server stopped, and the disposable directory was removed afterward. No original-checkout database was used. |
| `evidence_integrity.json` | SHA-256 checks against the previously published commit for 16 original evidence files, recalculated final JTL metrics, and clean original-application checkout/database status. |

The controlled failure and guard-only runs are **expected nonzero** safety checks. They must not be counted as ordinary API test passes. See [the testing guide](../../../TESTING.md) and [the harness source](../../../tests/postman/verify_fail_closed.py) for reproduction.
