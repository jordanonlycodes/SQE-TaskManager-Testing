# Final integration audit and report-generation handoff

Audit date: **29 November 2026**. Verdict: **READY FOR FINAL REPORT**, subject to review of this documentation-only reconciliation. This is an evidence and integration audit, not the final assignment report, an academic grade, a software release approval or a new test execution.

Integrated baseline: **`16e6807148099905d8ab0eed81c822ee8a98bdb3`** on `main`, synchronized with `origin/main` by fast-forward-only workflow. Application: [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager), pinned at **`83d90a8b6bf970a93028e56f1dbe66926bbbeab0`**. Testing remote: [SQE-TaskManager-Testing](https://github.com/jordanonlycodes/SQE-TaskManager-Testing).

No functional, white-box, Selenium, Postman or JMeter tests were rerun. Validation read existing artifacts, recalculated metrics, checked syntax and hashes, and inspected images. No original application files or databases were modified. No PDF was generated.

## Integration and contribution history

GitHub CLI confirmed PRs #1–#4 MERGED and zero open PRs at the audit baseline. A new reconciliation PR is expected after this audit; it is not an outstanding testing contribution. All four merge commits and the original contributor heads are ancestors of the integrated baseline. The testing working tree was clean on entry; no unresolved index entries or contribution conflicts were found.

| Contributor | Verified contribution | Retained commits | Merged pull request / merge commit |
|---|---|---|---|
| Bilal Malik | Lead; black-box design, manual execution, white-box testing, defect reports and supplementary evidence | `2b36131`, `3bedd4b`, `dd0e379`, `fdbc544` | [#3 core](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/3), `4fc4659594491037944241f60e98a2803162863e`; [#4 screenshots](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/4), `76406e19228dfb2a8598ae250a6833b6a17d80a8` |
| Fatima Khan (`fatimaKhan830`) | JavaScript Selenium automation, corrections and preserved execution evidence | `b66d11d`, `f8e45f5b77ecd89fa3a22ee3e3dac73e25432ac9` | [#2 Selenium](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/2), `16e6807148099905d8ab0eed81c822ee8a98bdb3` |
| Ahmad Ali Shah (`ahmadalishah0212`) | Postman/Newman, JMeter, guarded isolation and failure checks | `f73d573`, `fd945f2`, `541973c3f838b3a9e278b633a39044c191e2ca93` and earlier testing history | [#1 API/performance](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/1), `16ecfcfbeb875c6470cd268ea6438e164eb47b5f` |

Bilal's previously supplied roll number is 24P-3061. No roll numbers are available for Fatima or Ahmad; do not invent them. Git author aliases `Bilal Malik`/`jordanonlycodes` and `Ahmad Ali Shah`/`Ahmad` share their respective recorded email identities. Fatima's commits use `FATIMA KHAN`. Contribution attribution uses both Git history and PR authorship, not commit totals alone.

Reproduce history inspection without changing it:

```bash
git log --graph --oneline --decorate main
git log --format='%h %an <%ae> %s' main
git merge-base --is-ancestor dd0e379 main
git merge-base --is-ancestor fdbc544 main
git merge-base --is-ancestor 541973c3f838b3a9e278b633a39044c191e2ca93 main
git merge-base --is-ancestor f8e45f5b77ecd89fa3a22ee3e3dac73e25432ac9 main
gh pr list --repo jordanonlycodes/SQE-TaskManager-Testing --state all
```

## Assignment compliance

Assessment uses the lead's supplied task requirements. No separate assignment handout was found during the core audit; no academic grade is assigned or predicted.

| Task | Requirement / marks | Integrated evidence and disposition |
|---|---|---|
| 1 | At least 5 scenarios and 12 cases, all six techniques with derivations and expected results / 35 | Present: 8 scenarios, 30 cases, EP/BVA/DTT/STT/SBT/EG explanations, decision/partition/boundary tables and diagrams |
| 2 | Function, CFG, complexity, independent paths and corresponding tests / 10 | Present: update_task, 13 nodes, 16 edges, 4 predicates, V(G)=5, 5 independent basis paths and tests |
| 3 | Manual results and reproducible defects with evidence / 10 | Present: all 30 results, 26 PASS/4 FAIL, five reports, raw HTTP/logs, original UI and supplementary defect images; provenance limits retained |
| 4 | At least 3 canonical Selenium JavaScript cases, assertions, waits, evidence / 15 | Present: corrected TC-001–TC-003, 3 PASS, explicit waits, UI/API assertions, isolated cleanup and three final screenshots |
| 5 | Positive/negative Postman requests, status/field assertions, collection/results / 10 | Present: corrected 10-request collection, 10 counted assertion blocks, zero failures; GET/POST/PUT/DELETE and negative checks |
| 6 | Comparable JMeter runs with 5/20 users and performance comparison / 10 | Present: one parameterized plan, two final JTLs, actual concurrency 5/20, metrics, logs and zipped dashboards |
| 7 | Meaningful collaboration, branches, PRs and reproducible setup / 5 | Present: three contributors, original and corrective commits, four merged PRs, scoped setup/isolation guides |
| 8 | Final testing report and overall quality assessment / 5 | Intentionally deferred: generate and review the consolidated report/PDF in the next phase using this handoff |

Tasks 1–7 have the required repository artifacts with the limitations below. Task 8 is the remaining submission deliverable. No missing evidence was replaced or manufactured to satisfy the rubric.

## Reconciled results

### Black-box and manual execution

The unchanged baseline contains **12 functional requirements**, **5 proposed quality expectations**, **8 scenarios** and **30 distinct formal cases**. The execution ledger contains **26 PASS, 4 FAIL, 0 pending**, giving **26/30 × 100 = 86.67%**.

| Technique | Cases | PASS | FAIL |
|---|---|---:|---:|
| Equivalence Partitioning | TC-001–TC-007 | 7 | 0 |
| Boundary Value Analysis | TC-008–TC-013 | 6 | 0 |
| Decision Table Testing | TC-014–TC-017 | 4 | 0 |
| State Transition Testing | TC-018–TC-023 | 6 | 0 |
| Scenario-Based Testing | TC-024–TC-025 | 2 | 0 |
| Error Guessing | TC-026–TC-030 | 1 | 4 |

The frozen design tables deliberately retain Not Executed/Not Run defaults; current results are in the separate execution ledger. Preliminary STT attempts and the selected nested retry are preserved, not counted as extra cases. TC-001 backend evidence is verified; Enter/refresh gestures in the manual run remain operator-confirmed. Corrected Selenium provides a separate automated execution of those canonical inputs.

### White-box scope

Selected method: **TaskService.update_task(), services.py lines 40–55**. CFG: **13 nodes, 16 edges, 4 explicit decisions, 1 connected component**, hence **16 − 13 + 2 = 4 + 1 = 5**. Five independent basis paths are documented among nine feasible explicit decision paths. The finally node executes before return or exception propagation; implicit database exception paths are outside this model.

Original execution: **5/5 PASS in 0.41 s**. Selected-function coverage: **14/14 statements and 8/8 branch outcomes, both 100%**, no missing statements/outcomes. The separate guarded-fixture verification is also 5 PASS in 0.49 s and is not ten unique tests. Entire services.py coverage is **25/52 statements = 48.08%, 8/12 branch outcomes = 66.67%, 51.5625% combined (displayed 52%)**. No whole-application coverage was measured.

### Selenium and Postman

| Scope | Final result | Historical/safety separation |
|---|---|---|
| Selenium final run `2026-11-29T15-56-36-121Z-716d75bb` | TC-001–TC-003: **3 PASS, 0 FAIL, 0 BLOCKED; 0 screenshot/cleanup failures** | Original run, intermediate 3-PASS run and sandbox-restricted 3-BLOCKED attempt remain separate. Blocked startup is not a functional failure and is excluded from the final run's 100% pass rate. |
| Corrected Newman | **10 HTTP requests, 10 counted assertion blocks, zero failures** | Original 8-request/8-assertion successful report remains unchanged. One counted block can contain several field/status checks; do not call this ten individual field comparisons. |
| Controlled failure / guard-only checks | Failed-create copy: 5 HTTP requests and 1 intentional assertion failure; guard-only: 0 HTTP requests and 1 intentional pre-request assertion failure | Both prove guarded behavior and are excluded from functional pass-rate totals; sentinel is unchanged and dependent operations are absent. |

Selenium uses exact Bilal/Enter, empty/Add and three-U+0020-spaces/Add inputs, baseline UI/API IDs/counts, explicit waits, bounded negative observation and refresh assertions. The final screenshots show one unchecked Bilal task and two empty lists. Newman adds independent GET after PUT and a final baseline-ID comparison. API failures return HTML where recorded; assertions handle that response format.

Do not combine manual verdicts, repeated Selenium executions, Newman blocks, WB coverage or load samples into one overall test pass rate.

### JMeter final measurements

Metrics below were independently recalculated from the two final raw JTLs; no load run was repeated.

| Metric | 5 users | 20 users |
|---|---:|---:|
| Samples | 100 | 400 |
| Maximum observed active threads | 5 | 20 |
| Mean response time | 21.23 ms | 22.82 ms |
| Throughput | 9.5639 requests/s | 35.4925 requests/s |
| Failed samples / error rate | 0 / 0% | 0 / 0% |
| Nearest-rank p95 | 31 ms | 38 ms |
| Observed sample window | 10.456 s | 11.270 s |

Both final runs use GET /tasks, 5-second ramp-up, 20 loops/user, 350 ms constant timer and HTTP 200 assertion, on the local application with the recorded empty dataset. Only user count changes. The JTL allThreads maxima establish that each requested concurrency was reached, not that it was sustained throughout ramp-up. Throughput is sample count divided by `(latest timestamp + elapsed − earliest timestamp)` in seconds; p95 is sorted elapsed value at rank `ceil(0.95 × n)`. Dashboard interpolation can differ from this nearest-rank statistic. Exploratory unpaced runs remain excluded. Two short local empty-list experiments do not establish production capacity, scalability limits or performance under mixed writes.

### Five defects and requirement provenance

| Report | Verified behavior | Formal result / basis | Supplementary screenshot |
|---|---|---|---|
| [BUG-001](../evidence/defects/BUG-001.md) | Documented UI deadline create/edit controls unavailable | Separate documented feature discrepancy under FR-07/FR-08; not a fifth failed case | [Edit controls](../evidence/defects/screenshots/BUG-001-edit-controls.png) |
| [BUG-002](../evidence/defects/BUG-002.md) | Null title returns 500; no insertion | TC-026 FAIL; QR-02 inferred graceful-validation expectation | [Null title](../evidence/defects/screenshots/BUG-002-null-title.png) |
| [BUG-003](../evidence/defects/BUG-003.md) | Numeric deadline returns 500; no insertion | TC-027 FAIL; QR-03 inferred type-handling expectation | [Numeric deadline](../evidence/defects/screenshots/BUG-003-numeric-deadline.png) |
| [BUG-004](../evidence/defects/BUG-004.md) | Three-space API title accepted with 201; UI rejects it | TC-028 FAIL / TC-003 PASS comparison; QR-01/QR-05 inferred | [Whitespace title](../evidence/defects/screenshots/BUG-004-whitespace-title.png) |
| [BUG-005](../evidence/defects/BUG-005.md) | Null PUT returns 200 but retains prior deadline on GET | TC-029 FAIL; QR-04 inferred null-clearing policy; Postman independently corroborates | [Deadline clear](../evidence/defects/screenshots/BUG-005-deadline-clear.png) |

All five remain open; Medium/P2 ratings are proposed, with the individual justifications retained. No fixes or regression runs on changed software exist. BUG-001's image is a supplementary live browser observation. BUG-002–BUG-005 are later terminal displays of preserved original HTTP evidence, explicitly labeled retrospective; they are not original-execution screenshots or new requests. All five images were inspected and remain readable, with the documented terminal-background contrast limitation. Raw responses/statuses/logs remain primary. The optional BUG-001-create-controls.png is absent; original UI images and source support that aspect.

## Evidence integrity and artifact validation

- The existing read-only `scripts/audit_core_evidence.py` passed: 30 unchanged designs and traceability; 176 complete HTTP captures with matching status/headers/transport codes; 23 recalculated before/after comparisons; 23 original manual screenshots; original/retry/restart/failure evidence; XML, coverage/source and CFG consistency.
- Core manifest: all **770 local original files** matched recorded SHA-256 values; all **768 committed evidence blobs** matched. Two generated HTML rebuild/cache files remain local and intentionally uncommitted. The manifest is an audit-time snapshot, not proof of capture time.
- All **16** published original API/JMeter evidence files matched both recorded SHA-256 values and their `f73d57337f47b96a00269eb4d4384cebc8e35f90` Git blobs. JMX and final data are retained; archive CRC checks passed for the four final/exploratory dashboard ZIPs.
- All **10 original Selenium evidence artifacts plus .gitkeep** match `b66d11d` byte-for-byte. Corrected report/log/screenshot files are preserved from `f8e45f5`; only the current index gains documentation links. No separate committed Selenium SHA-256 manifest exists; integrity is independently established against historical blobs and their recalculated digests.
- Core manual and WB evidence matches `dd0e379`; supplementary defect images and their historical index match `fdbc544`. Historical ledgers, request captures, coverage files and hashes are unchanged.
- All tracked **23 JSON, 4 CSV, 2 XML, 1 JMX and 1 SVG** files parsed successfully; CSV row widths agree. Eight Python sources parsed without execution. The Selenium runner and 17 canonical Postman script blocks passed Node syntax checks. Relative documentation destinations and Bash block syntax were checked, without executing the documented commands.
- No committed databases, virtual environments, node_modules, bytecode/pytest caches or .coverage files were found. Common private-key, GitHub-token and AWS access-key patterns were absent from inspected text; this is a bounded hygiene check, not a security assessment.
- Original application HEAD remains pinned and tracked source is unchanged. Protected file/database hashes recorded by the earlier safety verification still match local files. Preexisting untracked `tasks.db` and `__pycache__/` in the original checkout were left untouched. Windows source hashes in Ahmad's historical record belong to his checkout and are not assumed byte-identical to the Arch checkout's line endings.
- Final documentation diff/whitespace, local link checks and repository status are verified before publication. This branch changes documentation only; no raw evidence or executable test code is changed.

## Limits retained for the final report

Manual UI gestures are partly operator-confirmed. TC-002/003 original UI screenshots and empty API snapshots are not synchronized; TC-024 evidence spans original screenshots and retry HTTP records. TC-025 has same-path/identical-response/startup evidence and operator-confirmed full restart, without a PID/stop transcript. Some error/null request payloads were not retained as raw original requests; retrospective annotations do not repair that limitation. See the [core audit](evidence-audit.md) and per-case ledger.

The corrected ten-request API run establishes database isolation but its Ctrl+C record does not independently establish cleanup. The final helper's successful stop-file shutdown/removal is evidenced in a separate startup record. Selenium cleanup is recorded for the final cases; browser-quit errors are logged separately and could be included more explicitly in future cleanup summaries. The observed blocked Chrome startup is evidenced; attribution to sandbox restrictions is operator-reported.

The manual/WB environment is Arch/Python 3.11.18; partner runs used Windows/Python 3.11.9, with headless Chrome only for Selenium. Python 3.14 incompatibility is a reported setup issue without a retained original traceback, not an application defect. Use uv pip show for the lead's uv environment, which lacks pip. No cross-platform repeat was performed in this audit.

UI deadline functionality remains unavailable/untested through controls. Normal API date/title/completion updates now have Postman coverage, but invalid PUT inputs, explicit API completed=false, leap-year and broader type/JSON combinations, large datasets, accessibility, security and sustained/mixed load remain gaps. WB coverage concerns one method and all its explicit predicate outcomes, not every feasible path or application behavior. Proposed QR expectations remain inferred; passing or failing them does not create an upstream specification.

## Exact report-generation artifact paths

Paths below are repository-relative; links resolve from this document. Use final results rather than historical preliminary runs. No search for alternate totals is necessary.

| Report content | Authoritative artifacts |
|---|---|
| Requirement baseline / provenance | [docs/functional-requirements.md](functional-requirements.md) |
| Eight scenarios | [docs/test-scenarios.md](test-scenarios.md) |
| All six black-box techniques and derivations | [docs/black-box-testing.md](black-box-testing.md) |
| Complete formal case tables / export | [tests/blackbox/test-cases.md](../tests/blackbox/test-cases.md), [tests/blackbox/test-cases.csv](../tests/blackbox/test-cases.csv) |
| Actual manual results and limitations | [tests/manual/execution-results.csv](../tests/manual/execution-results.csv), [tests/manual/execution-summary.md](../tests/manual/execution-summary.md) |
| Manual commands / raw evidence / selected retry | [tests/manual/execution-guide.md](../tests/manual/execution-guide.md), [evidence/manual/README.md](../evidence/manual/README.md), [evidence/manual/sqe-task1.wTi4kV/](../evidence/manual/sqe-task1.wTi4kV/), [stt-retry-20261129-174942/](../evidence/manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/) |
| Requirements/scenarios/cases and complementary partner coverage | [docs/requirement-traceability-matrix.md](requirement-traceability-matrix.md) |
| Environment and safe setup | [docs/test-environment.md](test-environment.md), [TESTING.md](../TESTING.md), [tests/selenium/README.md](../tests/selenium/README.md), [tests/whitebox/README.md](../tests/whitebox/README.md) |
| WB source, CFG tables, complexity and basis paths | [docs/white-box-testing.md](white-box-testing.md), [tests/whitebox/test_update_task.py](../tests/whitebox/test_update_task.py) |
| CFG export / reproducible model | [docs/diagrams/update-task-cfg.svg](diagrams/update-task-cfg.svg), [PNG](diagrams/update-task-cfg.png), [Mermaid](diagrams/update-task-cfg.mmd), [JSON](diagrams/update-task-cfg.json) |
| Original WB results and coverage | [evidence/whitebox/pytest-results.txt](../evidence/whitebox/pytest-results.txt), [XML](../evidence/whitebox/pytest-results.xml), [coverage.json](../evidence/whitebox/coverage.json), [function-coverage.txt](../evidence/whitebox/function-coverage.txt), [coverage-summary.txt](../evidence/whitebox/coverage-summary.txt), [coverage-html/index.html](../evidence/whitebox/coverage-html/index.html) |
| Separate fixture safety verification | [evidence/whitebox/safety-verification/](../evidence/whitebox/safety-verification/), [evidence/whitebox/README.md](../evidence/whitebox/README.md) |
| Five defect reports / individual images | [evidence/defects/defect-register.md](../evidence/defects/defect-register.md); each BUG-001–BUG-005 report and screenshot is linked individually in the defect table above; [screenshot provenance index](../evidence/defects/screenshots/README.md) |
| Selenium source / locked install | [tests/selenium/run.js](../tests/selenium/run.js), [package.json](../tests/selenium/package.json), [package-lock.json](../tests/selenium/package-lock.json) |
| Final Selenium report and log | [evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json](../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json), [execution.log](../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/execution.log) |
| Final Selenium screenshots | [TC-001-pass.png](../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/TC-001-pass.png), [TC-002-pass.png](../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/TC-002-pass.png), [TC-003-pass.png](../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/TC-003-pass.png); [all historical run paths](../evidence/selenium/README.md) |
| Corrected Postman collection / Newman results | [tests/postman/TaskManager_API_Testing_Collection.json](../tests/postman/TaskManager_API_Testing_Collection.json), [evidence/postman/verification_corrected/newman-results.json](../evidence/postman/verification_corrected/newman-results.json), [newman-console.txt](../evidence/postman/verification_corrected/newman-console.txt) |
| API isolation, guard source and safety evidence | [tests/postman/run_isolated_app.py](../tests/postman/run_isolated_app.py), [verify_fail_closed.py](../tests/postman/verify_fail_closed.py), [evidence/postman/verification_corrected/README.md](../evidence/postman/verification_corrected/README.md) |
| Original API execution and BUG-005 corroboration | [evidence/postman/newman-results.json](../evidence/postman/newman-results.json), [newman-console.txt](../evidence/postman/newman-console.txt), [deadline_clear_reproduction.json](../evidence/postman/deadline_clear_reproduction.json) |
| JMeter plan / summary implementation | [tests/jmeter/TaskManager_Load_Test.jmx](../tests/jmeter/TaskManager_Load_Test.jmx), [tests/jmeter/summarize_jtl.py](../tests/jmeter/summarize_jtl.py) |
| Final JMeter raw measurements | [evidence/jmeter/results_5_users.jtl](../evidence/jmeter/results_5_users.jtl), [results_20_users.jtl](../evidence/jmeter/results_20_users.jtl) |
| JMeter comparison, logs and dashboards | [evidence/jmeter/performance_comparison.md](../evidence/jmeter/performance_comparison.md), [jmeter_5_users.log](../evidence/jmeter/jmeter_5_users.log), [jmeter_20_users.log](../evidence/jmeter/jmeter_20_users.log), [report_5_users.zip](../evidence/jmeter/report_5_users.zip), [report_20_users.zip](../evidence/jmeter/report_20_users.zip) |
| Exploratory load runs (exclude from final metrics) | [evidence/jmeter/exploratory_unpaced/](../evidence/jmeter/exploratory_unpaced/) |
| Integrity manifests and prior audit | [evidence/audit/original-artifacts.csv](../evidence/audit/original-artifacts.csv), [manual-case-index.csv](../evidence/audit/manual-case-index.csv), [evidence/postman/verification_corrected/evidence_integrity.json](../evidence/postman/verification_corrected/evidence_integrity.json), [docs/evidence-audit.md](evidence-audit.md) |
| GitHub history and PRs | [Integrated commit](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/commit/16e6807148099905d8ab0eed81c822ee8a98bdb3); four PR links, full merge hashes, contributor mapping and read-only Git commands in this document's history section |

## Submission-readiness checklist and next steps

- [x] PRs #1–#4 integrated; three contributor histories preserved; no outstanding testing PRs at baseline.
- [x] Tasks 1–7 artifacts present; manual, WB, Selenium, API and performance results reconciled separately.
- [x] Original evidence/hash records preserved; defect provenance and known limitations retained.
- [x] Safe execution instructions and corrected overview counts reconciled; artifact paths supplied for the report author.
- [ ] Lead reviews and merges the documentation-only `docs/final-integration` PR; do not self-merge.
- [ ] Generate Task 8's final report/PDF from the reviewed repository, retaining all scope/provenance caveats and contributor attribution. Do not invent unavailable roll numbers or screenshots.
- [ ] Review PDF tables, readable CFG/screenshots, captions, relative/printed references and result totals; ensure selected-function coverage is labeled correctly and original/safety runs are distinguished.
- [ ] Confirm required packaging against the actual course handout if available, then have the lead submit through the university's required channel before the deadline.

No genuine blocker to report generation was found. The missing final report/PDF is the intentionally deferred next deliverable. Remaining application defects and evidence limitations must be disclosed in it, rather than hidden or treated as proof that all requirements pass.
