# Formal black-box test cases

Design baseline: upstream `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. This is the frozen pre-execution design baseline: its Not Executed/Not Run fields are retained for historical design traceability. Current actual results and verdicts are in the [audited summary](../manual/execution-summary.md) and [results ledger](../manual/execution-results.csv). These 30 cases retain the project lead’s inputs and expected outcomes. Source inspection is not an actual test result.

Use the [execution guide](../manual/execution-guide.md) for isolation, request capture, exact curl commands and cleanup. “Add” means the blue plus (+) submit button; Edit opens a browser prompt, not a modal. Replace `{id}` with a recorded real ID, never a guessed constant. UI refresh reloads saved data; only TC-025 stops and restarts the server.

EP = Equivalence Partitioning; BVA = Boundary Value Analysis; DTT = Decision Table Testing; STT = State Transition Testing; SBT = Scenario-Based Testing; EG = Error Guessing. Requirement links express test intent, not proof of full coverage. [Requirements and provenance](../../docs/functional-requirements.md) distinguish specification from quality expectations. Inferred outcomes must be reported as deviations from proposed expectations unless the lead approves them as requirements.

TC-001–TC-003 are delegated to the Selenium team member, with their original inputs and expectations preserved. No Selenium implementation or formal execution is included here. All evidence paths below are planned names, not existing evidence.

## TC-001 — Create Bilal using Enter

- **Testing technique:** EP
- **Requirement ID:** FR-01, FR-02
- **Quality expectation:** None
- **Scenario ID:** TS-01
- **Interface:** UI
- **Classification:** Positive
- **Preconditions:** Isolated server running at http://127.0.0.1:5000/. Browser ready; record browser/version. No existing task has the specified title; record GET /tasks before starting. TC-001–TC-003 remain delegated to the Selenium team member; these are their unchanged formal designs.
- **Test data:** Title: Bilal; submit using Enter

**Execution steps**

1. Open http://127.0.0.1:5000/.
2. Click the Add a new task... input (#task-title) and type Bilal.
3. Press Enter while the title field has focus.
4. Verify exactly one new Bilal row appears and its checkbox is unchecked.
5. Refresh; verify the Bilal row remains unchecked. Save GET /tasks, record the new id and verify title=Bilal and completed=false.

- **Expected result:** New task appears with checkbox unchecked. Saved task is retrievable after refresh.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-001-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-002 — Reject empty UI title

- **Testing technique:** EP
- **Requirement ID:** FR-01
- **Quality expectation:** QR-01
- **Scenario ID:** TS-01
- **Interface:** UI
- **Classification:** Negative
- **Preconditions:** Isolated server running at http://127.0.0.1:5000/. Browser ready; record browser/version. No existing task has the specified title; record GET /tasks before starting. TC-001–TC-003 remain delegated to the Selenium team member; these are their unchanged formal designs.
- **Test data:** Title: empty string (zero characters); click Add

**Execution steps**

1. Open the application and record the current task rows and GET /tasks.
2. Clear #task-title completely.
3. Click Add: the blue plus (+) submit button beside the input.
4. Record the UI outcome without requiring any particular browser validation message.
5. Refresh and retrieve GET /tasks; compare IDs and count to the before list.

- **Expected result:** No new task created. No specific browser validation message is required.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-002-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-003 — Reject exactly three spaces in UI

- **Testing technique:** EP
- **Requirement ID:** FR-01
- **Quality expectation:** QR-01, QR-05
- **Scenario ID:** TS-01
- **Interface:** UI
- **Classification:** Negative
- **Preconditions:** Isolated server running at http://127.0.0.1:5000/. Browser ready; record browser/version. No existing task has the specified title; record GET /tasks before starting. TC-001–TC-003 remain delegated to the Selenium team member; these are their unchanged formal designs.
- **Test data:** Title: exactly three U+0020 spaces ("   "); click Add

**Execution steps**

1. Open the application and record the current task rows and GET /tasks.
2. Clear #task-title, then enter exactly three ordinary spaces.
3. Click Add: the blue plus (+) submit button beside the input.
4. Record the UI outcome without requiring any particular browser validation message.
5. Refresh and retrieve GET /tasks; compare IDs and count to the before list.

- **Expected result:** No new task created. No specific browser validation message is required.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-003-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-004 — Create with valid calendar deadline

- **Testing technique:** EP
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "EP TC-004", "deadline": "2027-05-15"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "EP TC-004", "deadline": "2027-05-15"}. Use the TC-004 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2027-05-15". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-004-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-005 — Reject incorrect deadline format

- **Testing technique:** EP
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "EP TC-005", "deadline": "01-12-2026"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "EP TC-005", "deadline": "01-12-2026"}. Use the TC-005 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-005-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-006 — Reject impossible calendar deadline

- **Testing technique:** EP
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "EP TC-006", "deadline": "2026-02-30"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "EP TC-006", "deadline": "2026-02-30"}. Use the TC-006 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-006-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-007 — Create with optional null deadline

- **Testing technique:** EP
- **Requirement ID:** FR-01, FR-07
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "EP TC-007", "deadline": null}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "EP TC-007", "deadline": null}. Use the TC-007 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=null. Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-007-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-008 — November day: Minimum − 1

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-008", "deadline": "2026-11-00"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-008", "deadline": "2026-11-00"}. Use the TC-008 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-008-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-009 — November day: Minimum

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-009", "deadline": "2026-11-01"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-009", "deadline": "2026-11-01"}. Use the TC-009 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-01". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-009-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-010 — November day: Minimum + 1

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-010", "deadline": "2026-11-02"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-010", "deadline": "2026-11-02"}. Use the TC-010 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-02". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-010-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-011 — November day: Maximum − 1

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-011", "deadline": "2026-11-29"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-011", "deadline": "2026-11-29"}. Use the TC-011 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-29". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-011-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-012 — November day: Maximum

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-012", "deadline": "2026-11-30"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-012", "deadline": "2026-11-30"}. Use the TC-012 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-30". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-012-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-013 — November day: Maximum + 1

- **Testing technique:** BVA
- **Requirement ID:** FR-01, FR-07, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-06
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "BVA TC-013", "deadline": "2026-11-31"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "BVA TC-013", "deadline": "2026-11-31"}. Use the TC-013 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-013-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-014 — Decision rule R1

- **Testing technique:** DTT
- **Requirement ID:** FR-01, FR-07, FR-09, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-01, TS-06, TS-07
- **Interface:** API: POST /tasks
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "DTT Test 1", "deadline": "2026-12-01"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "DTT Test 1", "deadline": "2026-12-01"}. Use the TC-014 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Record the returned id. Send GET /tasks/{id} using that actual ID; verify the returned title, deadline and incomplete status match the creation response and supplied data. Verify this ID appears in the after-task list.

- **Expected result:** HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-12-01". Subsequent GET returns HTTP 200 with matching saved fields.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-014-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-015 — Decision rule R2

- **Testing technique:** DTT
- **Requirement ID:** FR-01, FR-07, FR-09, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-01, TS-06, TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "DTT Test 2", "deadline": "2026-12-32"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "DTT Test 2", "deadline": "2026-12-32"}. Use the TC-015 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-015-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-016 — Decision rule R3

- **Testing technique:** DTT
- **Requirement ID:** FR-01, FR-07, FR-09, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-01, TS-06, TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"deadline": "2026-12-01"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"deadline": "2026-12-01"}. Use the TC-016 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-016-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-017 — Decision rule R4

- **Testing technique:** DTT
- **Requirement ID:** FR-01, FR-07, FR-09, FR-10
- **Quality expectation:** None
- **Scenario ID:** TS-01, TS-06, TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"deadline": "2026-12-32"}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"deadline": "2026-12-32"}. Use the TC-017 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-017-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-018 — Complete an incomplete task

- **Testing technique:** STT
- **Requirement ID:** FR-02, FR-05
- **Quality expectation:** None
- **Scenario ID:** TS-05
- **Interface:** UI; API verification
- **Classification:** Positive
- **Preconditions:** Isolated server running. Use only the uniquely named task for this case; record its actual ID from GET /tasks. Setup actions establish the stated initial state and are not prior formal case results.
- **Test data:** Initial state: Incomplete; setup title: STT TC-018

**Execution steps**

1. Open the UI; type STT TC-018 in #task-title and press Enter. Verify the new row is unchecked.
2. Retrieve GET /tasks and record this task’s id.
3. Check the row’s checkbox.
4. Verify the checkbox is checked, refresh, and verify it remains checked.
5. Retrieve GET /tasks/{id} using the recorded ID; verify completed=true.

- **Expected result:** Completed; preserved after refresh.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-018-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-019 — Reopen a completed task

- **Testing technique:** STT
- **Requirement ID:** FR-02, FR-06
- **Quality expectation:** None
- **Scenario ID:** TS-05
- **Interface:** UI; API verification
- **Classification:** Positive
- **Preconditions:** Isolated server running. Use only the uniquely named task for this case; record its actual ID from GET /tasks. Setup actions establish the stated initial state and are not prior formal case results.
- **Test data:** Initial state: Completed; setup title: STT TC-019

**Execution steps**

1. Open the UI; type STT TC-019 in #task-title and press Enter. Verify the new row is unchecked.
2. Retrieve GET /tasks and record this task’s id.
3. Check its checkbox and confirm GET /tasks/{id} has completed=true.
4. Uncheck the row’s checkbox.
5. Verify it is unchecked, refresh, and verify it remains unchecked.
6. Retrieve GET /tasks/{id}; verify completed=false.

- **Expected result:** Incomplete; preserved after refresh.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-019-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-020 — Delete a completed task

- **Testing technique:** STT
- **Requirement ID:** FR-04
- **Quality expectation:** None
- **Scenario ID:** TS-04
- **Interface:** UI; API verification
- **Classification:** Positive
- **Preconditions:** Isolated server running. Use only the uniquely named task for this case; record its actual ID from GET /tasks. Setup actions establish the stated initial state and are not prior formal case results.
- **Test data:** Initial state: Completed; setup title: STT TC-020

**Execution steps**

1. Open the UI; type STT TC-020 in #task-title and press Enter. Verify the new row is unchecked.
2. Retrieve GET /tasks and record this task’s id.
3. Check its checkbox and confirm GET /tasks/{id} has completed=true.
4. Click Delete on that task row.
5. Verify the row disappears; refresh and verify it stays absent.
6. Retrieve GET /tasks/{id}; verify HTTP 404.

- **Expected result:** Task disappears.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-020-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-021 — Reject update using deleted task ID

- **Testing technique:** STT
- **Requirement ID:** FR-11
- **Quality expectation:** None
- **Scenario ID:** TS-07
- **Interface:** API: POST, DELETE, PUT, GET
- **Classification:** Negative
- **Preconditions:** Exclusive access to isolated database. No other process/tester may create tasks between deletion and final verification.
- **Test data:** Setup: {"title":"STT TC-021"}; PUT body: {"title":"STT TC-021 Updated"}

**Execution steps**

1. Create a dedicated task with POST /tasks; require HTTP 201, title=STT TC-021, deadline=null and completed=false. Record its returned id; GET /tasks/{id} must return HTTP 200 with matching saved fields.
2. Delete that ID using DELETE /tasks/{id}; require HTTP 204.
3. Without any intervening task creation, send PUT /tasks/{id} with {"title":"STT TC-021 Updated"}.
4. Save and compare status/body; require HTTP 404.
5. Send GET /tasks/{id}; require HTTP 404. Save GET /tasks and verify the ID remains absent.

- **Expected result:** HTTP 404; task remains nonexistent.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-021-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** Keep ID absent. If an unexpected task exists, preserve evidence before deleting that ID.

## TC-022 — Edit an incomplete task title

- **Testing technique:** STT
- **Requirement ID:** FR-02, FR-03
- **Quality expectation:** None
- **Scenario ID:** TS-03
- **Interface:** UI; API verification
- **Classification:** Positive
- **Preconditions:** Isolated server running. Use only the uniquely named task for this case; record its actual ID from GET /tasks. Setup actions establish the stated initial state and are not prior formal case results.
- **Test data:** Initial state: Incomplete; setup title: STT TC-022

**Execution steps**

1. Open the UI; type STT TC-022 in #task-title and press Enter. Verify the new row is unchecked.
2. Retrieve GET /tasks and record this task’s id.
3. Click Edit on that row. In the browser prompt, replace the title with STT TC-022 Updated and click OK.
4. Verify the updated title and unchecked checkbox.
5. Refresh and retrieve GET /tasks/{id}; verify title=STT TC-022 Updated and completed=false.

- **Expected result:** Title updated; remains incomplete.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-022-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-023 — Delete an incomplete task

- **Testing technique:** STT
- **Requirement ID:** FR-04
- **Quality expectation:** None
- **Scenario ID:** TS-04
- **Interface:** UI; API verification
- **Classification:** Positive
- **Preconditions:** Isolated server running. Use only the uniquely named task for this case; record its actual ID from GET /tasks. Setup actions establish the stated initial state and are not prior formal case results.
- **Test data:** Initial state: Incomplete; setup title: STT TC-023

**Execution steps**

1. Open the UI; type STT TC-023 in #task-title and press Enter. Verify the new row is unchecked.
2. Retrieve GET /tasks and record this task’s id.
3. Click Delete on that task row.
4. Verify the row disappears; refresh and verify it stays absent.
5. Retrieve GET /tasks/{id}; verify HTTP 404.

- **Expected result:** Task disappears.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-023-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-024 — Complete task lifecycle

- **Testing technique:** SBT
- **Requirement ID:** FR-01, FR-02, FR-03, FR-04, FR-05, FR-06
- **Quality expectation:** None
- **Scenario ID:** TS-08
- **Interface:** Web UI
- **Classification:** Positive
- **Preconditions:** Isolated server running; neither fixed lifecycle title exists. Save a before-task list; record the created ID from GET /tasks during execution.
- **Test data:** Prepare SQE Presentation → Finalize SQE Presentation

**Execution steps**

1. Open the application at http://127.0.0.1:5000/.
2. Create a task titled Prepare SQE Presentation using #task-title and the plus (+) Add button.
3. Verify the new task is incomplete (unchecked).
4. Edit its title to Finalize SQE Presentation using Edit and the browser prompt; click OK.
5. Verify the updated title.
6. Mark it completed by checking its checkbox.
7. Refresh the browser.
8. Verify the updated title and completed status remain saved.
9. Reopen the task by unchecking its checkbox.
10. Verify the incomplete status.
11. Delete the task using its Delete button.
12. Refresh the browser.
13. Verify that the task remains absent.

- **Expected result:** All mandatory intermediate and final outcomes succeed.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-024-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** Verify task remains absent. If interrupted, capture the failed checkpoint and clean up the recorded ID after evidence is saved.

## TC-025 — Persistence after application restart

- **Testing technique:** SBT
- **Requirement ID:** FR-01, FR-02, FR-05, FR-12
- **Quality expectation:** None
- **Scenario ID:** TS-08
- **Interface:** UI/system
- **Classification:** Positive
- **Preconditions:** Exclusive port 5000 access; dedicated persistent TC-025 directory selected. No existing Persistence Test task. Do not run pytest. Record the absolute database path before and after restart.
- **Test data:** Title: Persistence Test; completed=true; same isolated tasks.db before and after restart

**Execution steps**

1. Start the application using an isolated persistent SQLite database: use the dedicated TC-025 working directory and foreground startup command in the execution guide.
2. Open the UI and create a task titled Persistence Test. Record its actual ID using GET /tasks.
3. Mark the task completed and verify its checkbox is checked; save GET /tasks/{id}.
4. Stop the application server with Ctrl+C in its terminal and wait for it to exit.
5. Restart it from the same working directory with the same database using the identical startup command. Do not delete or recreate tasks.db.
6. Open http://127.0.0.1:5000/ again.
7. Verify the task title and completed status remain saved; GET /tasks/{id} must return HTTP 200 with the same id, title=Persistence Test and completed=true.

- **Expected result:** Data persists across the application restart.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-025-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-026 — Reject null task title

- **Testing technique:** EG
- **Requirement ID:** FR-01
- **Quality expectation:** QR-02
- **Scenario ID:** TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": null}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": null}. Use the TC-026 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-026-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-027 — Reject numeric deadline

- **Testing technique:** EG
- **Requirement ID:** FR-10
- **Quality expectation:** QR-03
- **Scenario ID:** TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "Numeric Deadline Test", "deadline": 12345}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "Numeric Deadline Test", "deadline": 12345}. Use the TC-027 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-027-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-028 — Reject whitespace-only API title

- **Testing technique:** EG
- **Requirement ID:** FR-01
- **Quality expectation:** QR-01, QR-05
- **Scenario ID:** TS-07
- **Interface:** API: POST /tasks
- **Classification:** Negative
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** {"title": "   "}

**Execution steps**

1. Save GET /tasks as the before-task list using the execution guide.
2. Send POST /tasks with Content-Type: application/json and exactly this body: {"title": "   "}. Use the TC-028 command block in the execution guide; save HTTP status, headers and body.
3. Compare the status and response body with the expected result.
4. Save GET /tasks as the after-task list; compare IDs with the before list.
5. Verify no new task ID exists and the collection count is unchanged. A rejected response alone is insufficient; record any unexpected created task before cleanup.

- **Expected result:** HTTP 400. Request rejected; no new task is created.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-028-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-029 — Remove existing deadline

- **Testing technique:** EG
- **Requirement ID:** FR-08
- **Quality expectation:** QR-04
- **Scenario ID:** TS-06
- **Interface:** API: POST, PUT, GET
- **Classification:** Positive
- **Preconditions:** Isolated server is running; no other tester writes to this database. Save the before-task list. No existing task has this case’s setup title.
- **Test data:** Setup: {"title":"EG TC-029","deadline":"2026-12-01"}; PUT: {"deadline":null}

**Execution steps**

1. Create a dedicated task using POST /tasks with the setup body; require HTTP 201 with the supplied title/deadline and completed=false; record its id.
2. Retrieve GET /tasks/{id}; require HTTP 200 and deadline=2026-12-01.
3. Send PUT /tasks/{id} with Content-Type: application/json and {"deadline":null}.
4. Save status/body; require HTTP 200 with deadline=null, unchanged title and completed=false.
5. Retrieve GET /tasks/{id}; require HTTP 200 and deadline=null. Verify the same task ID remains in GET /tasks.

- **Expected result:** HTTP 200 and deadline becomes null. Subsequent GET confirms the saved null deadline.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-029-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** After saving evidence, delete only the task IDs created by this case, including any unexpected creation; verify absence with GET. Preserve the before/after evidence.

## TC-030 — Repeated deletion

- **Testing technique:** EG
- **Requirement ID:** FR-04, FR-11
- **Quality expectation:** None
- **Scenario ID:** TS-04, TS-07
- **Interface:** API: POST, DELETE, GET
- **Classification:** Negative
- **Preconditions:** Exclusive access to isolated database; no other tester/process creates tasks between first deletion and final GET.
- **Test data:** Setup: {"title":"EG TC-030"}; two DELETE requests to the same ID

**Execution steps**

1. Create a task using POST /tasks with the setup body; require HTTP 201, title=EG TC-030, deadline=null and completed=false. Record its actual id; GET /tasks/{id} must return HTTP 200 with matching saved fields.
2. Send the first DELETE /tasks/{id}; require HTTP 204 and an empty response body.
3. Without intervening task creation, send the second DELETE to that identical ID; require HTTP 404.
4. Send GET /tasks/{id}; require HTTP 404. Save GET /tasks and verify that ID is absent.

- **Expected result:** First DELETE: HTTP 204. Second DELETE: HTTP 404. Subsequent GET: HTTP 404.
- **Actual result:** Not Executed
- **Execution status:** Not Run
- **Evidence reference:** Not captured; planned: evidence/manual/<RUN>/TC-030-*
- **Related defect ID:** None linked; candidates are unverified.
- **Cleanup or postconditions:** Keep deleted ID absent; preserve all three responses before any further setup.
