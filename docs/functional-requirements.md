# Functional requirements and provenance

This is a **proposed testing baseline**, not a recovered complete specification. The source of the designs is the project lead’s Task 1 instructions. Upstream documentation and implementation were inspected at `83d90a8b6bf970a93028e56f1dbe66926bbbeab0` without running the cases or changing source. “Documented” below distinguishes README statements from source docstrings; implementation observations establish reproducible instructions, not confirmed results.

Source references: [upstream README](https://github.com/BinaryNectar/task-manager/blob/83d90a8b6bf970a93028e56f1dbe66926bbbeab0/README.md), [routes.py](https://github.com/BinaryNectar/task-manager/blob/83d90a8b6bf970a93028e56f1dbe66926bbbeab0/routes.py), [database.py](https://github.com/BinaryNectar/task-manager/blob/83d90a8b6bf970a93028e56f1dbe66926bbbeab0/database.py), [UI source](https://github.com/BinaryNectar/task-manager/blob/83d90a8b6bf970a93028e56f1dbe66926bbbeab0/static/index.html). These match the inspected local checkout; no remote execution or fetch was required.

| ID | Proposed requirement | Interface | Provenance and limits |
|---|---|---|---|
| FR-01 | Create a task with a valid title | UI/API | README Features, Web UI Usage step 2 and POST endpoint explicitly document creation. A complete definition of valid title is absent. |
| FR-02 | Retrieve and display existing tasks | UI/API | README Features and GET collection/single-task endpoints document retrieval; the built-in UI displays the collection. |
| FR-03 | Edit an existing task title | UI/API | README Web UI Usage step 4 and PUT endpoint explicitly document title editing. Actual UI source uses a prompt rather than the documented modal. |
| FR-04 | Delete an existing task | UI/API | README Web UI Usage step 5 and DELETE endpoint document removal, including HTTP 204. |
| FR-05 | Mark a task as completed | UI/API | README Web UI Usage step 3, PUT completed field and Mark complete curl example. |
| FR-06 | Reopen a completed task | UI/API | README says toggle completion and documents a boolean completed field; reopening follows from toggle/false, rather than a separately stated reopening requirement. |
| FR-07 | Create a task with an optional deadline | UI/API | README Features, Web UI Usage step 2 and POST schema explicitly document this. UI source and saved screenshots show no deadline input; see BUG-001, a separate feature discrepancy. |
| FR-08 | Edit an existing deadline | UI/API | README Web UI Usage step 4, PUT schema and example explicitly document editing. UI source has no deadline editor. Clearing is separately inferred under QR-04. |
| FR-09 | Reject creation when the required title field is missing | API | README POST schema makes title required (no optional marker). HTTP 400 for missing title is explicitly documented in the create_task route docstring, not the README endpoint table. |
| FR-10 | Validate the documented deadline format and calendar date | API | README states YYYY-MM-DD ISO dates. Invalid-format/calendar rejection and HTTP 400 are proposed acceptance interpretations; format_date in routes.py supports this intent, but the README does not explicitly specify all rejection rules. |
| FR-11 | Return HTTP 404 for operations on nonexistent tasks where documented | API | README names GET/PUT/DELETE but omits error codes. HTTP 404 is explicitly documented in their route docstrings. Scope is these three task-ID operations. |
| FR-12 | Preserve saved tasks across application restarts | System | README Features explicitly promises SQLite persistence in tasks.db. Restart survival is the proposed operational acceptance interpretation, not a separately stated restart procedure. |

## Proposed quality expectations

These are **not confirmed application specifications**. Failing one may reveal a quality gap requiring agreement, rather than nonconformance to an explicit README statement. Keep the supplied expected outcomes unchanged and record their provenance when raising an issue.

| ID | Proposed expectation | Relevant formal cases | Basis / limitation |
|---|---|---|---|
| QR-01 | Reject empty and whitespace-only titles | TC-002, TC-003, TC-028 | Nonblank-title quality expectation. UI trimming/required checks are source observations, not a complete API contract. |
| QR-02 | Reject null titles gracefully | TC-026 | Inferred graceful input validation; required field does not itself define null handling. |
| QR-03 | Reject unsupported deadline data types gracefully | TC-027 | Inferred HTTP 400 rather than server error; README describes string dates, without a comprehensive type-error contract. |
| QR-04 | Allow an existing optional deadline to be cleared | TC-029 | Inferred optional-field semantics; README does not explicitly promise clearing by null. |
| QR-05 | Maintain consistent validation between UI and API | TC-003 and TC-028 (paired whitespace inputs) | Inferred cross-interface consistency. TC-002 covers UI empty input only; no API empty-string counterpart is in the 30 cases. |

See the [traceability matrix](requirement-traceability-matrix.md) for partial coverage, [audited manual results](../tests/manual/execution-summary.md), [white-box analysis](white-box-testing.md) and [defect register](../evidence/defects/defect-register.md). TC-026–TC-029 fail the supplied inferred quality expectations; execution does not turn those expectations into explicit upstream specifications. BUG-001 concerns explicitly documented UI features. Passing cases do not establish complete requirement coverage.
