# Postman execution evidence

The final corrected collection result is [10 HTTP requests, 10 counted assertion blocks, zero failures](verification_corrected/newman-results.json), with its [console log](verification_corrected/newman-console.txt). The [verification index](verification_corrected/README.md) keeps the intentional safety failures separate from functional results. PR #1 is merged; see the [integrated audit](../../docs/final-integration-audit.md).

Newman 6.2.3 executed the original eight requests against the local application at commit 83d90a8. All eight counted assertions passed. The original `newman-results.json` and `newman-console.txt` are preserved unchanged. The separate `deadline_clear_reproduction.json` corroborates the team's BUG-005; null-clearing is an inferred requirement, so this is not counted as a separate confirmed defect.

The [corrected verification](verification_corrected/README.md) has its own ten-request successful run, an intentional create-failure run proving stale-ID operations are skipped, and a guard-only check. These are separate from the original eight-request evidence.
