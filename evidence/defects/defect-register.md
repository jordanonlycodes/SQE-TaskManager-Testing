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

No new screenshot is necessary to verify the four API outcomes: status/body, state snapshots and tracebacks are saved. The optional exact presentation captures and missing rendered Edit prompt are listed in individual reports. Do not invent or replace screenshots. See [manual results](../../tests/manual/execution-summary.md) and [audit limitations](../../docs/evidence-audit.md).
