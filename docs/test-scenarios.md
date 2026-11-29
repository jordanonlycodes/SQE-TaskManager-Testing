# Test scenarios

The scenario baseline is unchanged. A case can support several scenarios; retrieval is also a checkpoint within creation, transition and lifecycle cases. The 30 cases have audited execution results: 26 PASS and 4 FAIL. Scenario coverage remains partial where noted; see [the execution summary](../tests/manual/execution-summary.md).

| ID | Scenario | Baseline requirements | Formal cases / coverage note |
|---|---|---|---|
| TS-01 | Verify task creation | FR-01, FR-09 | TC-001, TC-002, TC-003, TC-014, TC-015, TC-016, TC-017 |
| TS-02 | Verify task retrieval and display | FR-02 | TC-001, TC-004, TC-007, TC-009–TC-012, TC-014, TC-018, TC-019, TC-022, TC-024, TC-025, TC-029: embedded retrieval/display checkpoints, no standalone retrieval case. |
| TS-03 | Verify task editing | FR-03 | TC-022 |
| TS-04 | Verify task deletion | FR-04 | TC-020, TC-023, TC-030 |
| TS-05 | Verify task completion and reopening | FR-05, FR-06 | TC-018, TC-019 |
| TS-06 | Verify deadline management and validation | FR-07, FR-08, FR-10 | TC-004, TC-005, TC-006, TC-007, TC-008, TC-009, TC-010, TC-011, TC-012, TC-013, TC-014, TC-015, TC-016, TC-017, TC-029 |
| TS-07 | Verify invalid input and error handling | FR-09, FR-10, FR-11 | TC-014, TC-015, TC-016, TC-017, TC-021, TC-026, TC-027, TC-028, TC-030 |
| TS-08 | Verify complete task lifecycle and persistence | FR-01–FR-06, FR-12 | TC-024, TC-025 |

[Formal cases](../tests/blackbox/test-cases.md) give the primary scenario IDs. TS-02 is supported indirectly by their explicit GET/refresh/display checkpoints; this secondary link is recorded in the traceability matrix. Rejected-input cases may link to both creation/deadline scenarios and TS-07. No new formal cases were added to fill gaps.

## Execution and complementary white-box scope

TC-026/027/028 fail proposed expectations under TS-07; TC-029 fails QR-04 under TS-06. TC-001 backend verification is complete. The nested STT retry supplies selected transitions and preliminary attempts are excluded from case counts. WB-001 complements FR-11, WB-003 FR-03, WB-004 normal FR-08 service-level replacement, and WB-005 FR-05; these direct method calls do not fill missing UI/API acceptance coverage. WB-002 checks unchanged values, not reopening. [White-box analysis](white-box-testing.md) records the five paths.

Integrated Selenium automates the unchanged TC-001–TC-003 under TS-01. The corrected Postman collection adds standalone retrieval (TS-02), direct API editing with readback (TS-03/TS-06), creation/deletion and selected negative checks. These complementary executions are indexed in the [matrix](requirement-traceability-matrix.md#integrated-complementary-coverage) and [integration audit](final-integration-audit.md); the eight scenarios and 30 formal manual cases remain unchanged.
