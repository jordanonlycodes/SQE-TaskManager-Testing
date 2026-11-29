# Audited manual black-box execution summary

Operator: **Bilal Malik (24P-3061)**. Team: Fatima Khan and Ahmad Ali Shah (roll numbers not supplied). Evidence date: 2026-11-29, Asia/Karachi. Pinned application: `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.

**26 PASS, 4 FAIL, 0 pending of 30 designed cases; pass rate = 26 / 30 × 100 = 86.67%.** These are audited verdicts combining the operator’s reported actions with independently inspected artifacts. They are not a claim that every UI gesture or request byte was recorded. No black-box tests were repeated during this audit.

| Technique | Designed | PASS | FAIL |
|---|---:|---:|---:|
| EP | 7 | 7 | 0 |
| BVA | 6 | 6 | 0 |
| DTT | 4 | 4 | 0 |
| STT | 6 | 6 | 0 |
| SBT | 2 | 2 | 0 |
| EG | 5 | 1 | 4 |
| Total | 30 | 26 | 4 |

TC-001 backend verification is complete: the saved collection and GET show Bilal id=1, incomplete; screenshots and log corroborate the operator’s confirmation. No verification commands or recreation are necessary. TC-002/003 screenshots retain Bilal while their API lists are empty: preserve and disclose this capture-context limitation rather than manufacturing replacement images. STT setup was performed through API in the retry; the tested UI actions remain operator-confirmed and corroborated by saved outcomes. These deviations do not create extra cases.

Primary evidence: TC-001–TC-017 in [main run](../../evidence/manual/sqe-task1.wTi4kV/); TC-018–TC-030 in [retry](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/). TC-024 screenshots and TC-025 restart logs/path/screenshots are in the main directory. Preliminary main-run TC-018–TC-020 snapshots do not show the required transitions and are retained but excluded from final verdict selection. TC-029’s leftover id=1 is preserved in snapshots; the formal attempt used id=2. No database cleanup was performed by the auditor.

The [machine-readable ledger](execution-results.csv) includes all artifacts, header-derived time intervals and per-case limitations. The original [case design](../blackbox/test-cases.md) and [design CSV](../blackbox/test-cases.csv) retain their frozen Not Run baseline; they are not the current results ledger. [Audit details](../../docs/evidence-audit.md) document transport, screenshots, restart and integrity checks. BUG-001 is a separate feature discrepancy, not a fifth failed formal test.

## TC-001 — Create Bilal using Enter

**PASS** · EP · TS-01 · FR-01, FR-02 · quality: None.

Input: `Title: Bilal; submit using Enter`

Expected: New task appears with checkbox unchecked. Saved task is retrievable after refresh.

Actual: Collection changed from [] to id=1, title=Bilal, completed=false, deadline=null; single GET HTTP 200 matches. Screenshot shows Bilal unchecked. Cleanup DELETE 204 / GET 404. Enter submission and refresh persistence are operator-confirmed, corroborated by backend reads and server log.

Evidence: [TC-001-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-001-after.body), [TC-001-after.png](../../evidence/manual/sqe-task1.wTi4kV/TC-001-after.png), [TC-001-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-001-after.status), [TC-001-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-001-before.body), [TC-001-before.png](../../evidence/manual/sqe-task1.wTi4kV/TC-001-before.png), [TC-001-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-001-before.status), [TC-001-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-001-cleanup-get.body), [TC-001-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-001-cleanup-get.status), [TC-001-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-001-cleanup.body), [TC-001-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-001-cleanup.status), [TC-001-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-001-comparison.txt), [TC-001-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-001-get.body), [TC-001-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-001-get.status)

Verification limits: UI Enter/refresh actions are operator-confirmed, not replayed; no separate screenshot labeled after-refresh. Backend evidence is sufficient, so no repeat is needed.

Defect: None for this case.

## TC-002 — Reject empty UI title

**PASS** · EP · TS-01 · FR-01 · quality: QR-01.

Input: `Title: empty string (zero characters); click Add`

Expected: No new task created. No specific browser validation message is required.

Actual: Before/after collections are []; no new task IDs. Screenshot shows native required-field validation and an existing Bilal row, so it is not synchronized with the empty API snapshots. Operator confirms the empty-title Add attempt.

Evidence: [TC-002-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-002-after.body), [TC-002-after.png](../../evidence/manual/sqe-task1.wTi4kV/TC-002-after.png), [TC-002-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-002-after.status), [TC-002-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-002-before.body), [TC-002-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-002-before.status), [TC-002-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-002-comparison.txt)

Verification limits: Screenshot contains Bilal while API lists are empty; capture chronology cannot be reconstructed as one atomic UI/API checkpoint. Verdict combines operator confirmation and no-creation artifacts.

Defect: None for this case.

## TC-003 — Reject exactly three spaces in UI

**PASS** · EP · TS-01 · FR-01 · quality: QR-01, QR-05.

Input: `Title: exactly three U+0020 spaces ("   "); click Add`

Expected: No new task created. No specific browser validation message is required.

Actual: Before/after collections are []; no new task IDs. Screenshot shows a visually blank input and an existing Bilal row, not synchronized with empty API snapshots. Operator confirms exactly three spaces and Add; whitespace count is not recoverable from pixels.

Evidence: [TC-003-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-003-after.body), [TC-003-after.png](../../evidence/manual/sqe-task1.wTi4kV/TC-003-after.png), [TC-003-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-003-after.status), [TC-003-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-003-before.body), [TC-003-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-003-before.status), [TC-003-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-003-comparison.txt)

Verification limits: Screenshot contains Bilal while API lists are empty; exactly three spaces is operator-confirmed and cannot be counted visually.

Defect: [BUG-004](../../evidence/defects/BUG-004.md)

## TC-004 — Create with valid calendar deadline

**PASS** · EP · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "EP TC-004", "deadline": "2027-05-15"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2027-05-15". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=EP TC-004, deadline=2027-05-15, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-004-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-after.body), [TC-004-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-after.status), [TC-004-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-before.body), [TC-004-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-before.status), [TC-004-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-cleanup-get.body), [TC-004-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-cleanup-get.status), [TC-004-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-cleanup.body), [TC-004-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-cleanup.status), [TC-004-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-004-comparison.txt), [TC-004-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-get.body), [TC-004-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-get.status), [TC-004-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-004-post.body), [TC-004-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-004-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-005 — Reject incorrect deadline format

**PASS** · EP · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "EP TC-005", "deadline": "01-12-2026"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-005-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-005-after.body), [TC-005-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-005-after.status), [TC-005-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-005-before.body), [TC-005-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-005-before.status), [TC-005-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-005-comparison.txt), [TC-005-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-005-post.body), [TC-005-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-005-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-006 — Reject impossible calendar deadline

**PASS** · EP · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "EP TC-006", "deadline": "2026-02-30"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-006-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-006-after.body), [TC-006-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-006-after.status), [TC-006-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-006-before.body), [TC-006-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-006-before.status), [TC-006-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-006-comparison.txt), [TC-006-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-006-post.body), [TC-006-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-006-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-007 — Create with optional null deadline

**PASS** · EP · TS-06 · FR-01, FR-07 · quality: None.

Input: `{"title": "EP TC-007", "deadline": null}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=null. Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=EP TC-007, deadline=None, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-007-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-after.body), [TC-007-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-after.status), [TC-007-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-before.body), [TC-007-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-before.status), [TC-007-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-cleanup-get.body), [TC-007-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-cleanup-get.status), [TC-007-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-cleanup.body), [TC-007-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-cleanup.status), [TC-007-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-007-comparison.txt), [TC-007-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-get.body), [TC-007-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-get.status), [TC-007-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-007-post.body), [TC-007-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-007-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-008 — November day: Minimum − 1

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-008", "deadline": "2026-11-00"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-008-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-008-after.body), [TC-008-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-008-after.status), [TC-008-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-008-before.body), [TC-008-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-008-before.status), [TC-008-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-008-comparison.txt), [TC-008-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-008-post.body), [TC-008-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-008-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-009 — November day: Minimum

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-009", "deadline": "2026-11-01"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-01". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=BVA TC-009, deadline=2026-11-01, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-009-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-after.body), [TC-009-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-after.status), [TC-009-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-before.body), [TC-009-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-before.status), [TC-009-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-cleanup-get.body), [TC-009-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-cleanup-get.status), [TC-009-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-cleanup.body), [TC-009-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-cleanup.status), [TC-009-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-009-comparison.txt), [TC-009-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-get.body), [TC-009-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-get.status), [TC-009-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-009-post.body), [TC-009-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-009-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-010 — November day: Minimum + 1

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-010", "deadline": "2026-11-02"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-02". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=BVA TC-010, deadline=2026-11-02, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-010-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-after.body), [TC-010-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-after.status), [TC-010-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-before.body), [TC-010-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-before.status), [TC-010-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-cleanup-get.body), [TC-010-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-cleanup-get.status), [TC-010-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-cleanup.body), [TC-010-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-cleanup.status), [TC-010-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-010-comparison.txt), [TC-010-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-get.body), [TC-010-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-get.status), [TC-010-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-010-post.body), [TC-010-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-010-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-011 — November day: Maximum − 1

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-011", "deadline": "2026-11-29"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-29". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=BVA TC-011, deadline=2026-11-29, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-011-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-after.body), [TC-011-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-after.status), [TC-011-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-before.body), [TC-011-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-before.status), [TC-011-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-cleanup-get.body), [TC-011-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-cleanup-get.status), [TC-011-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-cleanup.body), [TC-011-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-cleanup.status), [TC-011-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-011-comparison.txt), [TC-011-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-get.body), [TC-011-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-get.status), [TC-011-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-011-post.body), [TC-011-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-011-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-012 — November day: Maximum

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-012", "deadline": "2026-11-30"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-30". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=BVA TC-012, deadline=2026-11-30, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-012-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-after.body), [TC-012-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-after.status), [TC-012-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-before.body), [TC-012-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-before.status), [TC-012-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-cleanup-get.body), [TC-012-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-cleanup-get.status), [TC-012-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-cleanup.body), [TC-012-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-cleanup.status), [TC-012-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-012-comparison.txt), [TC-012-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-get.body), [TC-012-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-get.status), [TC-012-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-012-post.body), [TC-012-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-012-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-013 — November day: Maximum + 1

**PASS** · BVA · TS-06 · FR-01, FR-07, FR-10 · quality: None.

Input: `{"title": "BVA TC-013", "deadline": "2026-11-31"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-013-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-013-after.body), [TC-013-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-013-after.status), [TC-013-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-013-before.body), [TC-013-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-013-before.status), [TC-013-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-013-comparison.txt), [TC-013-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-013-post.body), [TC-013-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-013-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-014 — Decision rule R1

**PASS** · DTT · TS-01, TS-06, TS-07 · FR-01, FR-07, FR-09, FR-10 · quality: None.

Input: `{"title": "DTT Test 1", "deadline": "2026-12-01"}`

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-12-01". Subsequent GET returns HTTP 200 with matching saved fields.

Actual: POST HTTP 201; returned title=DTT Test 1, deadline=2026-12-01, completed=false, id=1. Single GET 200 and collection confirm identical saved data; added IDs [1]. Cleanup 204/404.

Evidence: [TC-014-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-after.body), [TC-014-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-after.status), [TC-014-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-before.body), [TC-014-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-before.status), [TC-014-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-cleanup-get.body), [TC-014-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-cleanup-get.status), [TC-014-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-cleanup.body), [TC-014-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-cleanup.status), [TC-014-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-014-comparison.txt), [TC-014-get.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-get.body), [TC-014-get.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-get.status), [TC-014-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-014-post.body), [TC-014-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-014-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-015 — Decision rule R2

**PASS** · DTT · TS-01, TS-06, TS-07 · FR-01, FR-07, FR-09, FR-10 · quality: None.

Input: `{"title": "DTT Test 2", "deadline": "2026-12-32"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-015-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-015-after.body), [TC-015-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-015-after.status), [TC-015-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-015-before.body), [TC-015-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-015-before.status), [TC-015-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-015-comparison.txt), [TC-015-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-015-post.body), [TC-015-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-015-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-016 — Decision rule R3

**PASS** · DTT · TS-01, TS-06, TS-07 · FR-01, FR-07, FR-09, FR-10 · quality: None.

Input: `{"deadline": "2026-12-01"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-016-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-016-after.body), [TC-016-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-016-after.status), [TC-016-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-016-before.body), [TC-016-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-016-before.status), [TC-016-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-016-comparison.txt), [TC-016-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-016-post.body), [TC-016-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-016-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-017 — Decision rule R4

**PASS** · DTT · TS-01, TS-06, TS-07 · FR-01, FR-07, FR-09, FR-10 · quality: None.

Input: `{"deadline": "2026-12-32"}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 400; request rejected; before/after collections []; no task created. Error body preserved.

Evidence: [TC-017-after.body](../../evidence/manual/sqe-task1.wTi4kV/TC-017-after.body), [TC-017-after.status](../../evidence/manual/sqe-task1.wTi4kV/TC-017-after.status), [TC-017-before.body](../../evidence/manual/sqe-task1.wTi4kV/TC-017-before.body), [TC-017-before.status](../../evidence/manual/sqe-task1.wTi4kV/TC-017-before.status), [TC-017-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-017-comparison.txt), [TC-017-post.body](../../evidence/manual/sqe-task1.wTi4kV/TC-017-post.body), [TC-017-post.status](../../evidence/manual/sqe-task1.wTi4kV/TC-017-post.status)

Verification limits: Exact request bytes were not separately captured; inputs are operator-confirmed and consistent with response fields or validation error. Artifacts were audited without repeating the test.

Defect: None for this case.

## TC-018 — Complete an incomplete task

**PASS** · STT · TS-05 · FR-02, FR-05 · quality: None.

Input: `Initial state: Incomplete; setup title: STT TC-018`

Expected: Completed; preserved after refresh.

Actual: Retry setup completed=false; after completed=true for id=1, title=STT TC-018. Before/after screenshots show unchecked then checked. Saved GET/collection agree; cleanup 204/404.

Evidence: [TC-018-after-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-after-list.body), [TC-018-after-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-after-list.status), [TC-018-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-after.body), [TC-018-after.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-after.png), [TC-018-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-after.status), [TC-018-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-before.body), [TC-018-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-before.png), [TC-018-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-before.status), [TC-018-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-cleanup-get.body), [TC-018-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-cleanup-get.status), [TC-018-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-cleanup.body), [TC-018-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-cleanup.status), [TC-018-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-setup-get.body), [TC-018-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-setup-get.status), [TC-018-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-setup.body), [TC-018-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-018-setup.status)

Verification limits: Main-directory preliminary capture did not establish the transition; only retry is counted. Retry setup used POST, not UI creation; the formal transition action is corroborated by screenshots and log. Refresh itself is operator-confirmed.

Defect: None for this case.

## TC-019 — Reopen a completed task

**PASS** · STT · TS-05 · FR-02, FR-06 · quality: None.

Input: `Initial state: Completed; setup title: STT TC-019`

Expected: Incomplete; preserved after refresh.

Actual: Retry setup completed=true; after completed=false for id=1, title=STT TC-019. Screenshots show checked then unchecked. Saved GET/collection agree; cleanup 204/404.

Evidence: [TC-019-after-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-after-list.body), [TC-019-after-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-after-list.status), [TC-019-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-after.body), [TC-019-after.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-after.png), [TC-019-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-after.status), [TC-019-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-before.body), [TC-019-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-before.png), [TC-019-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-before.status), [TC-019-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-cleanup-get.body), [TC-019-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-cleanup-get.status), [TC-019-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-cleanup.body), [TC-019-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-cleanup.status), [TC-019-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-setup-get.body), [TC-019-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-setup-get.status), [TC-019-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-setup.body), [TC-019-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-019-setup.status)

Verification limits: Main-directory preliminary capture did not establish the transition; only retry is counted. Retry setup used POST; refresh action is operator-confirmed.

Defect: None for this case.

## TC-020 — Delete a completed task

**PASS** · STT · TS-04 · FR-04 · quality: None.

Input: `Initial state: Completed; setup title: STT TC-020`

Expected: Task disappears.

Actual: Retry setup completed=true for id=1, title=STT TC-020. After GET 404 and collection []; screenshots show completed row then absence.

Evidence: [TC-020-after-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-after-list.body), [TC-020-after-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-after-list.status), [TC-020-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-after.body), [TC-020-after.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-after.png), [TC-020-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-after.status), [TC-020-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-before.body), [TC-020-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-before.png), [TC-020-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-before.status), [TC-020-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-setup-get.body), [TC-020-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-setup-get.status), [TC-020-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-setup.body), [TC-020-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-020-setup.status)

Verification limits: Main-directory preliminary capture retained task and is not counted; retry establishes removal. Setup used POST with completed=true rather than UI creation/toggle.

Defect: None for this case.

## TC-021 — Reject update using deleted task ID

**PASS** · STT · TS-07 · FR-11 · quality: None.

Input: `Setup: {"title":"STT TC-021"}; PUT body: {"title":"STT TC-021 Updated"}`

Expected: HTTP 404; task remains nonexistent.

Actual: Setup POST 201 and GET 200 for id=1; DELETE 204; subsequent PUT 404 and GET 404; before/after collections []. Header chronology and server log show no creation between delete and final GET.

Evidence: [TC-021-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-after.body), [TC-021-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-after.status), [TC-021-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-before.body), [TC-021-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-before.status), [TC-021-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-comparison.txt), [TC-021-delete.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-delete.body), [TC-021-delete.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-delete.status), [TC-021-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-get.body), [TC-021-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-get.status), [TC-021-put.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-put.body), [TC-021-put.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-put.status), [TC-021-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-setup-get.body), [TC-021-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-setup-get.status), [TC-021-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-setup.body), [TC-021-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-021-setup.status)

Verification limits: Absence of intervening creation is supported by saved chronology/log, not an instrumented concurrency lock.

Defect: None for this case.

## TC-022 — Edit an incomplete task title

**PASS** · STT · TS-03 · FR-02, FR-03 · quality: None.

Input: `Initial state: Incomplete; setup title: STT TC-022`

Expected: Title updated; remains incomplete.

Actual: Retry setup title=STT TC-022, completed=false; after title=STT TC-022 Updated, completed=false at id=1. GET and screenshots agree; cleanup 204/404.

Evidence: [TC-022-after-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-after-list.body), [TC-022-after-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-after-list.status), [TC-022-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-after.body), [TC-022-after.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-after.png), [TC-022-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-after.status), [TC-022-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-before.body), [TC-022-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-before.png), [TC-022-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-before.status), [TC-022-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-cleanup-get.body), [TC-022-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-cleanup-get.status), [TC-022-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-cleanup.body), [TC-022-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-cleanup.status), [TC-022-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-setup-get.body), [TC-022-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-setup-get.status), [TC-022-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-setup.body), [TC-022-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-022-setup.status)

Verification limits: Setup used POST rather than UI creation; Edit/refresh actions are operator-confirmed and outcomes corroborated by screenshots/GET.

Defect: None for this case.

## TC-023 — Delete an incomplete task

**PASS** · STT · TS-04 · FR-04 · quality: None.

Input: `Initial state: Incomplete; setup title: STT TC-023`

Expected: Task disappears.

Actual: Retry setup completed=false, title=STT TC-023, id=1; after GET 404 and collection []; screenshots show unchecked row then absence.

Evidence: [TC-023-after-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-after-list.body), [TC-023-after-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-after-list.status), [TC-023-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-after.body), [TC-023-after.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-after.png), [TC-023-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-after.status), [TC-023-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-before.body), [TC-023-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-before.png), [TC-023-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-before.status), [TC-023-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-setup-get.body), [TC-023-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-setup-get.status), [TC-023-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-setup.body), [TC-023-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-023-setup.status)

Verification limits: Setup used POST rather than UI creation; deletion outcomes corroborated by screenshots/GET.

Defect: None for this case.

## TC-024 — Complete task lifecycle

**PASS** · SBT · TS-08 · FR-01, FR-02, FR-03, FR-04, FR-05, FR-06 · quality: None.

Input: `Prepare SQE Presentation → Finalize SQE Presentation`

Expected: All mandatory intermediate and final outcomes succeed.

Actual: Retry API checkpoints show id=1 created incomplete as Prepare SQE Presentation, renamed Finalize SQE Presentation, completed=true before/after refresh, then completed=false on reopen; deleted GET 404 and final collection []. Main-directory screenshots show every lifecycle state.

Evidence: [TC-024-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-after.body), [TC-024-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-after.status), [TC-024-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-before.body), [TC-024-before.png](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-before.png), [TC-024-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-before.status), [TC-024-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-comparison.txt), [TC-024-completed.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-completed.body), [TC-024-completed.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-completed.status), [TC-024-created.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-created.body), [TC-024-created.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-created.status), [TC-024-deleted.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-deleted.body), [TC-024-deleted.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-deleted.status), [TC-024-edited.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-edited.body), [TC-024-edited.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-edited.status), [TC-024-refreshed.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-refreshed.body), [TC-024-refreshed.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-refreshed.status), [TC-024-reopened.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-reopened.body), [TC-024-reopened.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-024-reopened.status), [TC-024-completed.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-completed.png), [TC-024-created.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-created.png), [TC-024-deleted.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-deleted.png), [TC-024-edited.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-edited.png), [TC-024-refreshed.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-refreshed.png), [TC-024-reopened.png](../../evidence/manual/sqe-task1.wTi4kV/TC-024-reopened.png)

Verification limits: Evidence is split across main screenshots and retry HTTP captures. No unique cross-capture correlation token; same fixed titles/id/states and operator confirmation reconcile them.

Defect: None for this case.

## TC-025 — Persistence after application restart

**PASS** · SBT · TS-08 · FR-01, FR-02, FR-05, FR-12 · quality: None.

Input: `Title: Persistence Test; completed=true; same isolated tasks.db before and after restart`

Expected: Data persists across the application restart.

Actual: Before/after restart GET HTTP 200 bodies are byte-identical: id=1, title=Persistence Test, completed=true, deadline=null. Two server startup logs, identical database path records and checked screenshots corroborate restart persistence; cleanup 204/404.

Evidence: [TC-025-after-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-after-get.body), [TC-025-after-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-after-get.status), [TC-025-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-after.body), [TC-025-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-after.status), [TC-025-before-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-before-get.body), [TC-025-before-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-before-get.status), [TC-025-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-before.body), [TC-025-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-before.status), [TC-025-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-cleanup-get.body), [TC-025-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-cleanup-get.status), [TC-025-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-cleanup.body), [TC-025-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-cleanup.status), [TC-025-setup-list.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-setup-list.body), [TC-025-setup-list.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-025-setup-list.status), [TC-025-after-restart.png](../../evidence/manual/sqe-task1.wTi4kV/TC-025-after-restart.png), [TC-025-before-retsart.png](../../evidence/manual/sqe-task1.wTi4kV/TC-025-before-retsart.png), [TC-025-database-path.txt](../../evidence/manual/sqe-task1.wTi4kV/TC-025-database-path.txt), [TC-025-server-after.log](../../evidence/manual/sqe-task1.wTi4kV/TC-025-server-after.log), [TC-025-server-before.log](../../evidence/manual/sqe-task1.wTi4kV/TC-025-server-before.log)

Verification limits: No PID/stop transcript was captured; full stop/restart is operator-confirmed and supported by distinct startup logs, same database path and identical reads. Pre-restart screenshot filename contains original typo retsart.

Defect: None for this case.

## TC-026 — Reject null task title

**FAIL** · EG · TS-07 · FR-01 · quality: QR-02.

Input: `{"title": null}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 500 (HTML error), not 400; before/after collections []; no insertion. Server log contains sqlite3/SQLAlchemy IntegrityError: NOT NULL constraint failed: tasks.title, parameters (None, None, 0).

Evidence: [TC-026-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-after.body), [TC-026-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-after.status), [TC-026-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-before.body), [TC-026-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-before.status), [TC-026-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-comparison.txt), [TC-026-post.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-post.body), [TC-026-post.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-026-post.status), [server-main.log](../../evidence/manual/sqe-task1.wTi4kV/server-main.log)

Verification limits: Exact request payload is operator-confirmed; response and traceback corroborate null. HTTP 400 is QR-02 inferred quality expectation.

Defect: [BUG-002](../../evidence/defects/BUG-002.md)

## TC-027 — Reject numeric deadline

**FAIL** · EG · TS-07 · FR-10 · quality: QR-03.

Input: `{"title": "Numeric Deadline Test", "deadline": 12345}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 500 (HTML error), not 400; before/after collections []; no insertion. Server log contains TypeError: strptime() argument 1 must be str, not int.

Evidence: [TC-027-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-after.body), [TC-027-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-after.status), [TC-027-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-before.body), [TC-027-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-before.status), [TC-027-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-comparison.txt), [TC-027-post.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-post.body), [TC-027-post.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-027-post.status), [server-main.log](../../evidence/manual/sqe-task1.wTi4kV/server-main.log)

Verification limits: Exact request payload is operator-confirmed; traceback corroborates integer input. HTTP 400 is QR-03 inferred quality expectation.

Defect: [BUG-003](../../evidence/defects/BUG-003.md)

## TC-028 — Reject whitespace-only API title

**FAIL** · EG · TS-07 · FR-01 · quality: QR-01, QR-05.

Input: `{"title": "   "}`

Expected: HTTP 400. Request rejected; no new task is created.

Actual: POST HTTP 201 with {"completed":false,"deadline":null,"id":1,"title":"   "}; GET HTTP 200 matches. Before count 0, after count 1, added IDs [1], removed IDs []. Cleanup 204/404.

Evidence: [TC-028-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-after.body), [TC-028-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-after.status), [TC-028-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-before.body), [TC-028-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-before.status), [TC-028-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-cleanup-get.body), [TC-028-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-cleanup-get.status), [TC-028-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-cleanup.body), [TC-028-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-cleanup.status), [TC-028-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-comparison.txt), [TC-028-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-get.body), [TC-028-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-get.status), [TC-028-post.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-post.body), [TC-028-post.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-028-post.status)

Verification limits: Exactly three spaces are preserved in JSON; rejection expectation is inferred QR-01/QR-05.

Defect: [BUG-004](../../evidence/defects/BUG-004.md)

## TC-029 — Remove existing deadline

**FAIL** · EG · TS-06 · FR-08 · quality: QR-04.

Input: `Setup: {"title":"EG TC-029","deadline":"2026-12-01"}; PUT: {"deadline":null}`

Expected: HTTP 200 and deadline becomes null. Subsequent GET confirms the saved null deadline.

Actual: Existing id=1 was already present before this attempt. Setup POST created id=2 with deadline=2026-12-01. PUT HTTP 200 and subsequent GET HTTP 200 both retain 2026-12-01, rather than null. Cleanup removes id=2 (204/404); id=1 remains in subsequent TC-030 collection snapshots.

Evidence: [TC-029-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-after.body), [TC-029-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-after.status), [TC-029-before-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-before-get.body), [TC-029-before-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-before-get.status), [TC-029-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-before.body), [TC-029-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-before.status), [TC-029-cleanup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-cleanup-get.body), [TC-029-cleanup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-cleanup-get.status), [TC-029-cleanup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-cleanup.body), [TC-029-cleanup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-cleanup.status), [TC-029-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-get.body), [TC-029-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-get.status), [TC-029-put.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-put.body), [TC-029-put.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-put.status), [TC-029-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-setup.body), [TC-029-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-029-setup.status)

Verification limits: Null PUT payload is operator-confirmed; no saved raw request body. Preexisting same-title id=1 is not this formal task; real tested id=2 is verified throughout. Clearing is inferred QR-04.

Defect: [BUG-005](../../evidence/defects/BUG-005.md)

## TC-030 — Repeated deletion

**PASS** · EG · TS-04, TS-07 · FR-04, FR-11 · quality: None.

Input: `Setup: {"title":"EG TC-030"}; two DELETE requests to the same ID`

Expected: First DELETE: HTTP 204. Second DELETE: HTTP 404. Subsequent GET: HTTP 404.

Actual: Setup POST 201 / GET 200 create id=2. First DELETE 204 with empty body; second DELETE 404; GET 404. Before/after collections retain only preexisting EG TC-029 id=1. No intervening creation appears in server log.

Evidence: [TC-030-after.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-after.body), [TC-030-after.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-after.status), [TC-030-before.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-before.body), [TC-030-before.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-before.status), [TC-030-comparison.txt](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-comparison.txt), [TC-030-delete1.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-delete1.body), [TC-030-delete1.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-delete1.status), [TC-030-delete2.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-delete2.body), [TC-030-delete2.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-delete2.status), [TC-030-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-get.body), [TC-030-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-get.status), [TC-030-setup-get.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-setup-get.body), [TC-030-setup-get.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-setup-get.status), [TC-030-setup.body](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-setup.body), [TC-030-setup.status](../../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/TC-030-setup.status)

Verification limits: Preexisting EG TC-029 id=1 is preserved; it is not an extra case or creation failure.

Defect: None for this case.
