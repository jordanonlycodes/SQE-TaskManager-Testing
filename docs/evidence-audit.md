# Core evidence audit and reconciliation

Integration update: this document retains the original core audit and its evidence limitations. PRs #1–#4 are now merged; [the final integration audit](final-integration-audit.md) reconciles partner results and submission readiness without changing historical records.

Audit scope: local testing/core repository and original application at `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. Operator: Bilal Malik (24P-3061); teammates Fatima Khan and Ahmad Ali Shah, roll numbers not supplied. This is a core testing audit, not the final consolidated assignment report or PDF.

## Inventory and preservation

Before editing, the repository contained the committed design plus untracked manual evidence, white-box evidence and the original five-test implementation. [Original artifact manifest](../evidence/audit/original-artifacts.csv) records **770 pre-audit evidence files** with SHA-256 hashes: **755 manual** and **15 white-box**. All are retained byte-for-byte. The manifest records an audit-time snapshot, not cryptographic proof of operator creation time. The two generated HTML rebuild-control/cache files remain local and are omitted from commits; eight required offline HTML assets are retained. No databases, .coverage, virtual environments, bytecode or pytest caches are staged.

Manual artifacts comprise **176 HTTP captures**, each with status, headers, body and transport result; **23 screenshots**, **23 comparison files**, an environment record, three server logs and the restart database-path record (755 files). All 176 transport files report curl_exit=0. Every header status agrees with its status file; successful response bodies parse as JSON; all HTTP 204 bodies are empty. Header dates and content types were inspected. Comparisons were recomputed from collection snapshots, not accepted solely as printed claims. Flask HTML error/404 response types do not by themselves violate a specified JSON error contract.

The [case evidence index](../evidence/audit/manual-case-index.csv) maps selected formal captures and supplementary screenshots/logs to IDs. All 30 original IDs and their design inputs remain intact. Original raw request payload captures were not saved; API input attribution uses the operator’s execution confirmation, designed inputs and response/trace consistency. The ledger makes this limit explicit.

## Selecting the formal attempt

| Cases | Selected evidence | Disposition |
|---|---|---|
| TC-001–TC-017 | evidence/manual/sqe-task1.wTi4kV/ | Formal cases with saved collections/status/body; UI actions operator-confirmed |
| TC-018–TC-020 | nested stt-retry-20261129-174942/ | Retry shows completion, reopening and deletion; preliminary main snapshots do not establish the actions |
| TC-021–TC-023 | nested retry | Recorded-ID rejection/edit/deletion evidence |
| TC-024 | retry HTTP checkpoints plus main lifecycle screenshots | Same intended lifecycle reconciled across locations; no extra case counted |
| TC-025 | retry HTTP reads/cleanup plus main restart logs/path/screenshots | Full restart accepted with evidence limits below |
| TC-026–TC-030 | nested retry | Four failures, one repeated-deletion pass |

Main-directory TC-018 after remains incomplete, TC-019 after remains completed, and TC-020 after still exists. They are **incomplete preliminary attempts**, not independently established product failures and not additional formal cases. They remain in the manifest. Retry setup used API POST (including completed=true where needed), rather than the design’s UI setup; formal transition actions and saved UI outcomes are corroborated, with setup deviations disclosed in the ledger. No silent rewriting of the case designs occurred.

TC-001 evidence resolves the provisional pending backend check: before [], after/GET Bilal id=1 incomplete, screenshots and successful cleanup. Enter and refresh actions remain operator-confirmed, not inferred from a screenshot alone. No repeat is necessary. TC-002/003 screenshots show Bilal while their API collections are empty; these are separate capture contexts, not synchronized snapshots. Their no-creation result combines the operator’s confirmation with unchanged API collections. An optional future demonstration could synchronize captures, but does not justify replacing genuine evidence or repeating completed tests during this audit.

TC-029 has a preexisting same-title id=1. The selected setup/update/GET consistently use **id=2**, proving the unchanged deadline for that task. Its cleanup removes id=2 only; id=1 remains through TC-030 before/after lists. Do not claim an empty database or full cleanup for those cases. No live cleanup was performed by the auditor. TC-021/030 chronology and server log show no intervening creation in the deleted-ID intervals; this supports ID continuity without claiming a concurrency lock.

## TC-025 eight checkpoints

| Checkpoint | Evidence / assessment |
|---|---|
| 1. Dedicated isolated persistent database | Main database-path record repeats /tmp/sqe-task1.wTi4kV/TC-025/tasks.db; inspected SQLite configuration is relative to process working directory |
| 2. Create Persistence Test | Server-before log records POST 201; retry setup-list shows id=1 and title; operator confirms UI creation |
| 3. Mark completed | Saved before-get has completed=true; main TC-025-before-retsart.png shows checked row |
| 4. Stop server process | Operator-confirmed full stop; no PID/termination transcript was saved |
| 5. Restart server | Distinct server-before and server-after logs each show startup, with subsequent requests at 18:39–18:40 |
| 6. Reuse same database | Repeated identical path plus operator confirmation; no database file is committed |
| 7. Same ID/title/status and response | Before-get and after-get are byte-identical HTTP 200 JSON, id=1, title=Persistence Test, completed=true, deadline=null |
| 8. Saved UI after restart | TC-025-after-restart.png shows same checked title; operator confirms all checkpoints |

The original typo `before-retsart` is preserved. A browser refresh is not a server restart; the verdict uses distinct startup logs and operator confirmation, not just similarly rendered pages. Missing process instrumentation is a verification limitation, not a reason to invent it.

## White-box reconciliation

Original pytest text: 5 PASS in 0.41 s. XML: five tests, zero failures/errors/skips, suite time 0.420 s. Coverage JSON and HTML: update_task has 14/14 statement lines and 8/8 predicate outcomes; whole services.py has 25/52 statements, 8/12 branch outcomes and combined 51.5625% (52% rounded). Original pytest and coverage timestamps differ by about 18 seconds, so a single identical invocation is not asserted. Original database isolation was not recorded and cannot be retrospectively proven.

The revised fixture is fail-closed and owns an absolute temporary SQLite engine. A **separate necessary verification** in evidence/whitebox/safety-verification/ passed the same five cases in 0.49 s and preserved the same coverage metrics. Six direct guard rejection checks passed without table operations. Protected-file hashes show no source or original/manual database change. The verification is not counted as new formal test designs. [White-box analysis](white-box-testing.md) separates function coverage from file coverage and nine feasible paths from five basis paths.

## Findings, limits and remaining work

**26 PASS / 4 FAIL / 30; 86.67% pass rate**, with operator-confirmed actions distinguished from artifact checks in [manual summary](../tests/manual/execution-summary.md). Five [defect reports](../evidence/defects/defect-register.md) comprise one documented UI discrepancy and four failed proposed quality expectations. No application fix is claimed.

Unrecorded items: exact browser version; raw request bodies; a distinct TC-001 after-refresh screenshot; synchronized TC-002/003 UI/API captures; saved Edit prompt for BUG-001; TC-025 PID/termination transcript; original white-box launch command/database path; and Python 3.14 failure traceback. These are disclosed limitations. Existing HTTP artifacts and operator confirmation suffice for the selected verdicts; no extra test execution is required to obtain the stated totals. The missing original Edit-prompt capture is now supplemented by a later live image, as documented below; it is not retroactively part of the original run. The other original capture limitations remain unchanged. Do not backdate or fabricate missing records.

No assignment handout was located, so rubric-specific completeness remains unverified. Documented UI deadline functionality has no formal case and is unavailable in inspected source/screenshots; normal API deadline replacement and invalid PUT date coverage remain absent. The selected five white-box cases do not establish whole-application correctness. Partner branches testing/selenium and testing/api-performance, Selenium/Postman/JMeter files and PRs are untouched. Final integration and assignment PDF remain the lead’s later work.

Reproduce the static artifact audit with `python scripts/audit_core_evidence.py` from the repository root. It reads evidence only and makes no application requests or table changes.


## Supplementary defect visuals after core integration

After PR #3 was integrated at main merge 4fc4659, the lead supplied five screenshots on testing/defect-evidence. See the [supplementary screenshot index](../evidence/defects/screenshots/README.md) and [defect register](../evidence/defects/defect-register.md).

- [BUG-001 Edit controls](../evidence/defects/screenshots/BUG-001-edit-controls.png) is a **later live browser observation** of the complete title-only Edit prompt. It corroborates missing deadline editing controls; the optional create-controls image was not supplied. Original UI screenshots/source still cover creation controls.
- [BUG-002 null title](../evidence/defects/screenshots/BUG-002-null-title.png), [BUG-003 numeric deadline](../evidence/defects/screenshots/BUG-003-numeric-deadline.png), [BUG-004 whitespace title](../evidence/defects/screenshots/BUG-004-whitespace-title.png) and [BUG-005 deadline clearing](../evidence/defects/screenshots/BUG-005-deadline-clear.png) are **retrospective terminal displays of preserved original HTTP execution evidence**. They were not captured during the original executions and do not represent new requests. BUG-005 displays the original saved subsequent GET.

All five images were visually inspected and are readable at supplied resolution, with terminal-background contrast noted in the index. The displayed API status/body/count/readback values agree with the linked primary records. Retrospective input/expected labels do not replace missing original request payload captures. Exact capture times and live-browser revision/isolation are not established by images alone. Existing browser-version, screenshot-context, process-instrumentation, requirement-provenance and historical execution limitations remain disclosed.

The original 770-file hash manifest, original case index, historical verification output, raw HTTP files, logs, screenshots and execution records are unchanged. The original manual inventory still contains 23 screenshots; the five supplementary images are indexed separately. No formal tests were rerun or added. Established results remain **30 black-box cases, 26 PASS, 4 FAIL, 86.67%; five white-box cases passed; 100% statement and branch coverage of update_task(); five defects, comprising four formal failures and one documented feature discrepancy**.
