# Postman execution evidence

Newman 6.2.3 executed the original eight requests against the local application at commit 83d90a8. All eight counted assertions passed. The original `newman-results.json` and `newman-console.txt` are preserved unchanged. The separate `deadline_clear_reproduction.json` corroborates the team's BUG-005; null-clearing is an inferred requirement, so this is not counted as a separate confirmed defect.

The [corrected verification](verification_corrected/README.md) has its own ten-request successful run, an intentional create-failure run proving stale-ID operations are skipped, and a guard-only check. These are separate from the original eight-request evidence.
