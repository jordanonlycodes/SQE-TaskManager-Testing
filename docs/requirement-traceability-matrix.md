# Requirement traceability matrix

This matrix retains the original 30-case planned-coverage mapping. Its tables describe that core scope; complementary integrated coverage is listed separately below. The [execution summary](../tests/manual/execution-summary.md) records 26 PASS and 4 FAIL; that does not remove the coverage limits below. Ranges are inclusive. Setup actions alone do not establish formal acceptance coverage. Requirements and quality expectations retain their [provenance](functional-requirements.md).

| Requirement | Test scenario | Test case IDs | Testing technique | Interface | Coverage and limits |
|---|---|---|---|---|---|
| FR-01 | TS-01, TS-08 | TC-001–TC-017, TC-024, TC-025, TC-026, TC-028 | EP, BVA, DTT, SBT, EG | UI/API | Creation covered in both interfaces; many cases are API creation with dates. TC-002/003/026/028 rejection outcomes rely on proposed quality expectations, not a complete validity specification. |
| FR-02 | TS-02, TS-03, TS-05, TS-08 | TC-001, TC-004, TC-007, TC-009–TC-012, TC-014, TC-018, TC-019, TC-022, TC-024, TC-025, TC-029 | EP, BVA, DTT, STT, SBT, EG | UI/API | Indirect/embedded retrieval and display checks. No standalone collection/single retrieval scenario; empty collection, ordering and large collections absent. |
| FR-03 | TS-03, TS-08 | TC-022, TC-024 | STT, SBT | UI (uses API internally) | Explicit title-edit checks through UI. Direct API title editing and invalid edit inputs absent. |
| FR-04 | TS-04, TS-08 | TC-020, TC-023, TC-024, TC-030 | STT, SBT, EG | UI/API | Completed/incomplete UI deletion and direct repeated API deletion covered. No concurrency coverage. |
| FR-05 | TS-05, TS-08 | TC-018, TC-024, TC-025 | STT, SBT | UI (API verification) | Completion and saved status checked. Direct API completed=true operation is not a separate formal case. |
| FR-06 | TS-05, TS-08 | TC-019, TC-024 | STT, SBT | UI (API verification) | Reopening and refresh check in TC-019. Direct API completed=false case absent. |
| FR-07 | TS-06, TS-01 | TC-004–TC-017 | EP, BVA, DTT | API only | Deadline creation and null creation covered; no UI deadline cases or controls in inspected UI. R3/R4 omit title and cannot establish successful deadline creation. |
| FR-08 | TS-06 | TC-029 | EG | API only | Only null-clearing expectation QR-04, not normal editing to another valid date. Normal API date replacement, invalid edits and UI editing remain untested; UI controls absent in source. |
| FR-09 | TS-01, TS-07 | TC-014–TC-017 | DTT | API | TC-016/017 omit title with valid/invalid dates; TC-014/015 supply title as control rules. Null/empty are distinct and do not substitute for omission. |
| FR-10 | TS-06, TS-07 | TC-004–TC-006, TC-008–TC-017, TC-027 | EP, BVA, DTT, EG | API | POST formats/calendar boundaries and one type expectation; PUT validation, leap years, date padding and broader types absent. Missing-title rules do not isolate date validation. |
| FR-11 | TS-07 | TC-021, TC-030 | STT, EG | API | PUT/DELETE/GET on removed IDs. Never-created arbitrary IDs and other malformed IDs not independently tested. |
| FR-12 | TS-08 | TC-025 | SBT | UI/system; API verification | One orderly process restart on same local SQLite file. No crash, power-loss, migration or multi-process durability testing. |

## Quality-expectation traceability

| Expectation | Scenario | Cases | Technique | Interface |
|---|---|---|---|---|
| QR-01 | TS-01, TS-07 | TC-002, TC-003, TC-028 | EP, EG | UI/API |
| QR-02 | TS-07 | TC-026 | EG | API |
| QR-03 | TS-07 | TC-027 | EG | API |
| QR-04 | TS-06 | TC-029 | EG | API |
| QR-05 | TS-01, TS-07 | TC-003, TC-028 | EP, EG | UI/API, paired whitespace inputs |

## Case-level index

Each of the 30 unique cases appears below. Primary scenario IDs match the formal cases; TS-02 secondary retrieval support is recorded above and in the scenario document.

| Case | Requirements | Quality expectations | Primary scenario | Technique | Interface |
|---|---|---|---|---|---|
| TC-001 | FR-01, FR-02 | None | TS-01 | EP | UI |
| TC-002 | FR-01 | QR-01 | TS-01 | EP | UI |
| TC-003 | FR-01 | QR-01, QR-05 | TS-01 | EP | UI |
| TC-004 | FR-01, FR-07, FR-10 | None | TS-06 | EP | API: POST /tasks |
| TC-005 | FR-01, FR-07, FR-10 | None | TS-06 | EP | API: POST /tasks |
| TC-006 | FR-01, FR-07, FR-10 | None | TS-06 | EP | API: POST /tasks |
| TC-007 | FR-01, FR-07 | None | TS-06 | EP | API: POST /tasks |
| TC-008 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-009 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-010 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-011 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-012 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-013 | FR-01, FR-07, FR-10 | None | TS-06 | BVA | API: POST /tasks |
| TC-014 | FR-01, FR-07, FR-09, FR-10 | None | TS-01, TS-06, TS-07 | DTT | API: POST /tasks |
| TC-015 | FR-01, FR-07, FR-09, FR-10 | None | TS-01, TS-06, TS-07 | DTT | API: POST /tasks |
| TC-016 | FR-01, FR-07, FR-09, FR-10 | None | TS-01, TS-06, TS-07 | DTT | API: POST /tasks |
| TC-017 | FR-01, FR-07, FR-09, FR-10 | None | TS-01, TS-06, TS-07 | DTT | API: POST /tasks |
| TC-018 | FR-02, FR-05 | None | TS-05 | STT | UI; API verification |
| TC-019 | FR-02, FR-06 | None | TS-05 | STT | UI; API verification |
| TC-020 | FR-04 | None | TS-04 | STT | UI; API verification |
| TC-021 | FR-11 | None | TS-07 | STT | API: POST, DELETE, PUT, GET |
| TC-022 | FR-02, FR-03 | None | TS-03 | STT | UI; API verification |
| TC-023 | FR-04 | None | TS-04 | STT | UI; API verification |
| TC-024 | FR-01, FR-02, FR-03, FR-04, FR-05, FR-06 | None | TS-08 | SBT | Web UI |
| TC-025 | FR-01, FR-02, FR-05, FR-12 | None | TS-08 | SBT | UI/system |
| TC-026 | FR-01 | QR-02 | TS-07 | EG | API: POST /tasks |
| TC-027 | FR-10 | QR-03 | TS-07 | EG | API: POST /tasks |
| TC-028 | FR-01 | QR-01, QR-05 | TS-07 | EG | API: POST /tasks |
| TC-029 | FR-08 | QR-04 | TS-06 | EG | API: POST, PUT, GET |
| TC-030 | FR-04, FR-11 | None | TS-04, TS-07 | EG | API: POST, DELETE, GET |

## Coverage gaps retained for review

FR-07 and FR-08 cannot be called fully covered across UI/API: the inspected UI lacks deadline controls, and the 30 cases contain no UI deadline operation. TC-029 addresses clearing only; normal API deadline replacement has no formal case. FR-02 is embedded rather than a dedicated retrieval test. Completion/reopening and title editing use UI calls with some API verification, rather than separate direct API behavior cases.

Other gaps include API empty-string titles, invalid/null title edits, invalid PUT dates, leap-year boundaries, broader unsupported types, malformed JSON, wrong content types, direct never-created-ID checks, multi-user concurrency, accessibility and security. They are suggestions for later planning, not extra cases, confirmed defects or changes to the agreed expected outcomes. No title-length maximum or future-date restriction is assumed.

## Execution, findings and service-level white-box complement

| Reference | Audited evidence / result | Coverage implication |
|---|---|---|
| FR-01 / QR-01, QR-02, QR-05 | TC-001–TC-003 PASS; TC-026 and TC-028 FAIL; BUG-002/004 | Valid creation and UI rejection supported; API graceful-null/nonblank expectations fail |
| FR-10 / QR-03 | Date POST cases PASS; TC-027 FAIL / BUG-003 | Format/calendar samples pass; unsupported numeric type produces 500 |
| FR-07/FR-08 | API deadline creation cases PASS; BUG-001 | Documented UI deadline operations unavailable and have no formal UI case |
| FR-08 / QR-04 | TC-029 FAIL / BUG-005 | Clearing fails; normal API replacement remains untested |
| FR-12 | TC-025 PASS | Same-path restart supported; stop action operator-confirmed, no PID transcript |
| FR-11 | TC-021 and TC-030 PASS; WB-001 PASS | API missing/deleted ID and service exception covered at their own interfaces |
| FR-03 | WB-003 PASS | Direct service title replacement; not a direct API acceptance test |
| FR-08 | WB-004 PASS | Direct service valid-date replacement fills a service-level gap only; missing API/UI coverage remains |
| FR-05 | WB-005 PASS | Direct service completed=True; no additional WB reopening test |
| Unchanged fields | WB-002 PASS | Optional omissions preserve values; no explicit-null clearing contract asserted |

Five WB cases are additional designs in a different testing scope, not additional black-box cases. Function statement/branch coverage is 100%, not whole-application coverage. Full [white-box analysis](white-box-testing.md) and [defect register](../evidence/defects/defect-register.md) preserve provenance and limits.

## Integrated complementary coverage

The frozen 30-case IDs, inputs and expected outcomes are unchanged. The following integrated checks resolve some core-scope gaps without claiming full requirement coverage or adding formal manual cases.

| Requirements | Integrated checks | Remaining limits |
|---|---|---|
| FR-01, FR-02; QR-01, QR-05 | Corrected Selenium TC-001–TC-003 repeat the canonical Enter/Add inputs with UI/API snapshots and refresh assertions | Headless Chrome only; the proposed nonblank/consistency policies remain inferred |
| FR-02 | Postman collection and single-task GET, update readback and final list check | One small isolated dataset; ordering and large collections absent |
| FR-03, FR-05, FR-08 | Postman PUT changes title, completed=true and a valid deadline; separate GET confirms saved values | Normal API deadline replacement is now covered; UI deadline controls remain absent, invalid PUT dates and explicit API completed=false remain gaps |
| FR-01, FR-04, FR-09, FR-10, FR-11 | Postman valid creation/deletion, deleted-ID read, missing-title and invalid-date POST | Selected samples only; broader input/error combinations remain gaps |
| FR-08 / QR-04 | Ahmad's separate null-clearing reproduction corroborates BUG-005 | Same inferred acceptance policy; not a sixth defect or another formal manual case |
| FR-02 performance | JMeter GET /tasks at 5 and 20 users | Empty dataset, two short local runs; no mixed writes, sustained load or capacity conclusion |

See [the corrected Postman guide](../TESTING.md), [Selenium results](../evidence/selenium/README.md) and [integration audit](final-integration-audit.md). Counts and pass rates remain separate by testing scope.
