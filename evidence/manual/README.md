# Manual evidence index

The [audited summary](../../tests/manual/execution-summary.md) and [results CSV](../../tests/manual/execution-results.csv) record **26 PASS, 4 FAIL of 30** (86.67%). All cases were executed by the lead; the audit inspects saved artifacts and distinguishes operator-confirmed actions. It did not repeat black-box tests.

- [Main run](sqe-task1.wTi4kV/): TC-001–TC-017 primary captures, incomplete preliminary TC-018–TC-020, lifecycle screenshots, environment/server records, restart logs/path/screenshots.
- [Nested retry](sqe-task1.wTi4kV/stt-retry-20261129-174942/): selected TC-018–TC-030 HTTP artifacts, STT screenshots and TC-024 baseline screenshot. TC-024/025 use supplementary main-directory screenshots/logs.
- [Artifact audit](../../docs/evidence-audit.md): chronology, context mismatches, cleanup limitations and restart checkpoint reconciliation.
- [Original SHA-256 manifest](../audit/original-artifacts.csv) and [case index](../audit/manual-case-index.csv): byte preservation and exact selected paths.

Raw files remain unchanged, including the original TC-025-before-retsart.png typo. Status/header/body/transport files are one HTTP capture; all 176 transport results are curl_exit=0. A successful transport does not imply a passing test: HTTP 500, unwanted 201 and unchanged-date HTTP 200 are retained failures. TC-029’s preexisting id=1 remains in later collections; only the formal id=2 cleanup is recorded. Preliminary attempts are not additional formal cases.

For future captures use unique run directories and `<TC-ID>-<checkpoint>.status/.headers/.body/.transport/.request` labels, plus screenshots named for the actual state. .request is a new recommendation, not a claim that old payload captures exist. Save real IDs and compare before/after collections. Never overwrite old artifacts, fabricate images or backdate operator notes. Exact browser version and some gesture/stop transcripts were not recorded; the ledger discloses this.

Do not commit databases, environments, node_modules, secrets or caches. Keep the case-design CSV as a frozen unexecuted design baseline; current results live in the execution ledger. Partner Selenium automation ownership is unchanged; these records are manual evidence, not proof of Selenium execution.
