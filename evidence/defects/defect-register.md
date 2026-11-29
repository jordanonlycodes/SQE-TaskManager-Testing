# Consolidated core defect register

Five open findings are documented. **Four** correspond to failed formal cases TC-026–TC-029; BUG-001 is a separate documented UI feature discrepancy. No finding is fixed or retested against a changed application. “Verified behavior” means artifacts/source substantiate the observation, not that inferred acceptance policies have become developer specifications. Severity and priority remain proposed for lead review.

| ID | Finding | Formal cases | Requirements / provenance | Severity / priority | Status |
|---|---|---|---|---|---|
| [BUG-001](BUG-001.md) | Deadline management unavailable in the web UI | Separate documented-feature review; no formal UI deadline case in the 30 | FR-07, FR-08; explicit README feature | Medium / P2 | Verified documented feature discrepancy; open |
| [BUG-002](BUG-002.md) | Null task title causes HTTP 500 | TC-026 | FR-01; QR-02; inferred quality acceptance policy | Medium / P2 | Verified behavior; open, quality expectation inferred |
| [BUG-003](BUG-003.md) | Numeric deadline causes HTTP 500 | TC-027 | FR-10; QR-03; inferred quality acceptance policy | Medium / P2 | Verified behavior; open, graceful type handling inferred |
| [BUG-004](BUG-004.md) | Whitespace-only titles are accepted by API but rejected by UI | TC-028 (failure); TC-003 (UI comparison, PASS) | FR-01; QR-01, QR-05; inferred quality acceptance policy | Medium / P2 | Verified behavior; open, rejection/consistency expectations inferred |
| [BUG-005](BUG-005.md) | Existing deadline remains set after null deadline update | TC-029 | FR-08; QR-04; inferred quality acceptance policy | Medium / P2 | Verified behavior; open, null-clearing semantics inferred |

All five retain Medium severity: each impairs a defined operation or validation path, but no global outage, irreversible loss or demonstrated security exploit is established. P2 denotes normal corrective backlog priority, not a confirmed release decision. API errors recover for later requests and null/type rejection cases insert no row. Reassess if broader impacts are demonstrated.

Original CAND-01–CAND-05 are reconciled to BUG-001–BUG-005. CAND-06 (prompt versus documented modal), CAND-07 (HTML errors despite broad JSON wording), and CAND-08 (date padding) remain separately scoped observations/candidates in [the candidate history](defect-candidates.md); they are not counted as additional confirmed core defects or failures.

## Supplementary screenshots and provenance

| Defect | Supplementary image | Evidence type and scope |
|---|---|---|
| BUG-001 | [Edit controls](screenshots/BUG-001-edit-controls.png) | Later live browser observation: complete title-only Edit prompt, no deadline editor |
| BUG-002 | [Null title](screenshots/BUG-002-null-title.png) | Retrospective display of original TC-026 HTTP 500 and unchanged collection |
| BUG-003 | [Numeric deadline](screenshots/BUG-003-numeric-deadline.png) | Retrospective display of original TC-027 HTTP 500 and unchanged collection |
| BUG-004 | [Whitespace title](screenshots/BUG-004-whitespace-title.png) | Retrospective display of original TC-028 HTTP 201 and inserted task |
| BUG-005 | [Deadline clearing](screenshots/BUG-005-deadline-clear.png) | Retrospective display of original TC-029 update and saved GET retaining the date |

The lead supplied these images after the original executions. BUG-002–BUG-005 are **not screenshots captured during original execution** and do not represent reruns. Raw HTTP status/body files, collection snapshots and server logs remain primary. Input labels are retrospective annotations; the screenshots do not repair missing original request captures. BUG-001 is a later live observation, not an additional formal case. The optional create-controls screenshot is absent; original UI images/source still support that aspect.

Results remain **30 black-box cases, 26 PASS, 4 FAIL, 86.67%; five white-box cases passed, with 100% statement and branch coverage of update_task(); five defects comprising four formal failures and one documented feature discrepancy**. No additional test counts are introduced. See [the screenshot index](screenshots/README.md), [manual results](../../tests/manual/execution-summary.md) and [audit limitations](../../docs/evidence-audit.md).
