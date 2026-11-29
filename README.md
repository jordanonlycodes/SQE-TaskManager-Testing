# SQE Task Manager Testing Project

University Software Quality Engineering testing repository for [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager), pinned commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. Branch: `testing/core`. Project lead: **Bilal Malik (24P-3061)**. Team members: **Fatima Khan** and **Ahmad Ali Shah**; their roll numbers were not supplied.

Core evidence audit is complete. **Black-box: 30 designed cases, 26 PASS, 4 FAIL, 86.67% pass rate. White-box: five PASS**, with 100% measured statement and branch coverage for the selected TaskService.update_task function. Entire services.py coverage is 48.08% statements, 66.67% branches, 52% rounded combined. These scopes are distinct; no whole-application correctness claim is made.

| Area | Design / execution records |
|---|---|
| Requirements | [Functional requirements and provenance](docs/functional-requirements.md), [scenarios](docs/test-scenarios.md), [traceability and gaps](docs/requirement-traceability-matrix.md) |
| Black-box | [Six techniques](docs/black-box-testing.md), [30 formal designs](tests/blackbox/test-cases.md), [design CSV](tests/blackbox/test-cases.csv) |
| Manual results | [Audited case summary](tests/manual/execution-summary.md), [execution CSV](tests/manual/execution-results.csv), [reproduction guide](tests/manual/execution-guide.md) |
| White-box | [CFG, complexity, paths and metrics](docs/white-box-testing.md), [safe test instructions](tests/whitebox/README.md), [five-test implementation](tests/whitebox/test_update_task.py) |
| Evidence | [Audit and limitations](docs/evidence-audit.md), [manual index](evidence/manual/README.md), [white-box index](evidence/whitebox/README.md), [original hashes](evidence/audit/original-artifacts.csv) |
| Defects | [Five-report register](evidence/defects/defect-register.md), [candidate history](evidence/defects/defect-candidates.md) |
| Environment | [Versions, Python workaround and isolation](docs/test-environment.md) |

Technique totals remain EP 7, BVA 6, DTT 4, STT 6, SBT 2, EG 5. Only TC-026–TC-029 fail. BUG-001 is a separate documented UI deadline discrepancy. Expected nonblank/null/type validation and null-clearing policies remain explicitly inferred quality expectations, not falsely attributed upstream specifications.

TC-001’s saved backend evidence is verified. Main-run preliminary STT attempts remain preserved; the nested retry supplies final transition evidence without increasing formal counts. UI gestures and full server stop/restart include operator-confirmed observations; screenshots, request captures and their limits are documented. No raw evidence was replaced and no black-box case was repeated during the audit.

The original white-box run remains **5 passed in 0.41 s**. A separate verification of the guarded fixture passed five cases in **0.49 s**, with six unsafe configurations rejected. Its own temporary database and evidence directory prevent confusion with the original run. The guard refuses destructive schema operations outside an explicitly designated temporary directory. Original application source and manual databases are unchanged.

Use `uv pip show` in the existing Python 3.11.18 environment: it has no pip module. The reported Python 3.14 compatibility issue is an environment setup limitation, not an application defect; its original traceback was not retained.

Known gaps include UI deadline cases/controls, normal API deadline replacement, invalid PUT dates and wider retrieval/type combinations. White-box coverage is limited to one selected method and five of nine feasible explicit decision paths. Partner Selenium, Postman and JMeter files/branches and PRs are untouched. No final assignment PDF or consolidated submission report is generated; partner review/integration remains pending. No handout was found for independent rubric validation.

Recheck artifacts with `python scripts/audit_core_evidence.py`. Do not commit databases, virtual environments, credentials, node_modules or generated caches. Push only testing/core; no force-push or merge.

## Ahmad: API and performance testing

The [API and performance testing guide](TESTING.md) documents Ahmad Ali Shah's Postman and JMeter setup, safe Windows database isolation, final measured results, and limitations. The [Postman evidence index](evidence/postman/README.md) separates the accepted original eight-request run from the expanded safety verification. The [JMeter evidence index](evidence/jmeter/README.md) separates corrected concurrent runs from exploratory unpaced results.
