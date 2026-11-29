# Black-box testing design

The 30 formal cases are the project lead’s designs, organized by six techniques. They exercise externally observable UI and HTTP behavior; inspecting implementation for endpoints, provenance and isolation does not convert this work into white-box testing. The lead’s existing runs have been audited: **26 PASS, 4 FAIL of 30 (86.67%)**. No black-box reruns were performed during finalization; [results and limitations](../tests/manual/execution-summary.md) distinguish saved artifacts from operator-confirmed actions. Read the [formal cases](../tests/blackbox/test-cases.md), [requirements](functional-requirements.md) and [execution guide](../tests/manual/execution-guide.md) together.

## Equivalence Partitioning (EP): 7 cases

Partition inputs into groups expected to behave similarly, then choose one representative per group. This reduces redundant tests of many ordinary titles and dates while retaining distinct valid and invalid classes. It does not prove every value in a class behaves identically. Partitions are derived from required title, optional date, documented date representation, and separately identified nonblank-title expectations.

| Partition | Class | Representative | Case | Expected |
|---|---|---|---|---|
| EP-01 | Valid nonempty title | Bilal, submitted with Enter | TC-001 | Task appears unchecked |
| EP-02 | Empty title | Zero characters; click Add | TC-002 | No creation (QR-01) |
| EP-03 | Whitespace-only title | Exactly three spaces; click Add | TC-003 | No creation (QR-01) |
| EP-04 | Valid calendar date, YYYY-MM-DD | 2027-05-15 | TC-004 | HTTP 201, matching deadline |
| EP-05 | Incorrect date format | 01-12-2026 | TC-005 | HTTP 400 |
| EP-06 | Correct format, impossible date | 2026-02-30 | TC-006 | HTTP 400 |
| EP-07 | Optional null deadline | null | TC-007 | HTTP 201, null deadline |

Date cases hold a valid nonempty title constant in class; each uses its own case-specific title for identification. TC-001–TC-003 preserve the Selenium member’s exact inputs. No browser validation message is prescribed.

## Boundary Value Analysis (BVA): 6 cases

Hold year=2026 and month=11 constant. November’s valid day component is 1 through 30. Three-value boundary testing selects the value below, at and above each boundary; it targets off-by-one validation errors without inventing title-length limits.

```text
November 2026 day component (year and month fixed)
  00       01       02       ...       29       30       31
   |--------|--------|------------------|--------|--------|
 invalid    [========== valid days 1–30 ==========]    invalid
  min−1    min     min+1             max−1     max     max+1
 TC-008  TC-009   TC-010            TC-011   TC-012   TC-013
```

| Case | Deadline | Boundary | Expected POST /tasks |
|---|---|---|---|
| TC-008 | 2026-11-00 | Minimum − 1 | HTTP 400; no creation |
| TC-009 | 2026-11-01 | Minimum | HTTP 201; same deadline |
| TC-010 | 2026-11-02 | Minimum + 1 | HTTP 201; same deadline |
| TC-011 | 2026-11-29 | Maximum − 1 | HTTP 201; same deadline |
| TC-012 | 2026-11-30 | Maximum | HTTP 201; same deadline |
| TC-013 | 2026-11-31 | Maximum + 1 | HTTP 400; no creation |

October 31 and December 1 are valid dates in different months. They change the held-constant month and cannot represent invalid values of the November day component. These tests target calendar validity, not a future-only deadline rule; past dates are not assumed forbidden. Successful responses and subsequent GETs must preserve the exact supplied deadline. No maximum title length is documented or invented.

## Decision Table Testing (DTT): 4 cases

C1 is valid title supplied versus title field omitted. C2 is valid deadline versus invalid deadline. Two binary conditions produce 2² = 4 rules. Title=No means omission only, not empty string or null. The proposed acceptance rule is create only when both conditions are satisfied. All other combinations reject without insertion.

| Conditions and actions | R1 | R2 | R3 | R4 |
|---|---|---|---|---|
| Valid title supplied | Yes | Yes | No | No |
| Valid deadline | Yes | No | Yes | No |
| Create task | Yes | No | No | No |
| Reject request | No | Yes | Yes | Yes |
| HTTP status | 201 | 400 | 400 | 400 |
| Case | TC-014 | TC-015 | TC-016 | TC-017 |

| Case | Exact POST /tasks JSON |
|---|---|
| TC-014 | `{"title":"DTT Test 1","deadline":"2026-12-01"}` |
| TC-015 | `{"title":"DTT Test 2","deadline":"2026-12-32"}` |
| TC-016 | `{"deadline":"2026-12-01"}` |
| TC-017 | `{"deadline":"2026-12-32"}` |

The design covers all four rules; saved TC-014–TC-017 artifacts support PASS for all four, with request inputs operator-confirmed. This rule coverage is distinct from the overall case pass rate. R4 asserts HTTP 400 and no creation, without prescribing which invalid field must be reported first. This table does not cover every title or date type.

## State Transition Testing (STT): 6 cases

This lifecycle is a **testing abstraction**, not a developer-supplied state specification. Nonexistent means no task has yet been created in the modeled lifecycle; Deleted retains the history of a removed ID even though both states are absent from storage. New UI tasks are modeled as incomplete; API creation with completed=true is outside this model.

```mermaid
stateDiagram-v2
    [*] --> Nonexistent
    Nonexistent --> Incomplete: Create through UI
    Incomplete --> Completed: Check checkbox
    Completed --> Incomplete: Uncheck checkbox
    Incomplete --> Deleted: Delete
    Completed --> Deleted: Delete
    Incomplete --> Incomplete: Edit title
    Deleted --> Deleted: Attempt PUT / HTTP 404
```

The Deleted self-loop denotes rejection and continued absence, not a valid update.

| Initial state | Action | Next state / outcome | Formal coverage |
|---|---|---|---|
| Nonexistent | Create through UI | Incomplete | Setup in STT cases; TC-001 and TC-024 explicit checkpoints |
| Incomplete | Check checkbox | Completed, persists after refresh | TC-018 |
| Completed | Uncheck checkbox | Incomplete, persists after refresh | TC-019 |
| Completed | Delete | Deleted | TC-020 |
| Deleted | PUT using deleted ID | HTTP 404; remains absent | TC-021 |
| Incomplete | Edit title | Incomplete, new title | TC-022 |
| Incomplete | Delete | Deleted | TC-023 |

Each STT case establishes its own initial task, rather than relying on another case passing. TC-021 prohibits intervening creation after deletion because SQLite may reuse IDs. Planned transition coverage includes the six valid edges (creation appears as setup and other-technique checkpoints) and the supplied rejected operation; it is not exhaustive invalid-transition or sequence coverage.

## Scenario-Based Testing (SBT): 2 cases

TC-024 follows an end-to-end user goal: create Prepare SQE Presentation, verify incomplete, edit to Finalize SQE Presentation, complete, refresh, verify both saved fields, reopen, verify incomplete, delete, refresh and verify absence. Each intermediate check is mandatory; a final absent row alone cannot establish success.

TC-025 uses a dedicated persistent database: create Persistence Test, complete it, stop the server, restart from the same directory and verify the saved title and status. A browser refresh makes another request to the running server; it does not end the process or prove restart persistence. TC-025 explicitly ends and starts the server process while preserving tasks.db.

## Error Guessing (EG): 5 cases

Experience-based choices complement partitions, boundaries, rules and state paths by targeting likely overlooked type, null, consistency and repeated-operation behavior. They do not provide exhaustive coverage. Source observations motivate candidates but do not establish actual failures.

| Case | Input / operation | Expected | Basis |
|---|---|---|---|
| TC-026 | POST {"title":null} | HTTP 400, no creation | QR-02, inferred graceful validation |
| TC-027 | POST {"title":"Numeric Deadline Test","deadline":12345} | HTTP 400, no creation | QR-03, inferred type handling |
| TC-028 | POST {"title":"   "} | HTTP 400, no creation | QR-01/QR-05, inferred nonblank/consistency |
| TC-029 | PUT {"deadline":null} on task with 2026-12-01 | HTTP 200; null saved and confirmed by GET | QR-04, inferred optional-deadline clearing |
| TC-030 | DELETE twice, then GET same recorded ID | HTTP 204, 404, 404 | Documented deletion and source-documented missing-ID handling |

TC-030 also forbids intervening creation after deletion. HTTP 400 bodies need not be JSON: preserve the actual response and compare the required status and state, not an invented error schema.

## Scope and pending work

Totals: EP 7 + BVA 6 + DTT 4 + STT 6 + SBT 2 + EG 5 = **30**. These are design counts, not execution metrics. See the [matrix](requirement-traceability-matrix.md) for API/UI gaps. Within these 30 cases, normal API date editing has no formal case; the integrated Postman PUT/readback now supplies complementary coverage. Missing UI deadline functionality, invalid PUT dates, richer retrieval and type cases remain gaps; no extra formal IDs have been introduced. The final consolidated submission report is deferred. [Separate white-box analysis](white-box-testing.md) covers only the selected update_task method.

## Audited execution disposition

EP 7/7, BVA 6/6, DTT 4/4, STT 6/6 and SBT 2/2 pass; EG 1/5 passes, with TC-026–TC-029 failing the supplied proposed quality expectations. BUG-001 is separate from those four failures. TC-001 backend records are sufficient; gestures/refresh are operator-confirmed. STT preliminary captures and API setup deviations, split lifecycle evidence, and restart instrumentation limits are disclosed in [the audit](evidence-audit.md). The frozen case-design defaults remain Not Run/Not Executed; current actuals are in the execution ledger.
