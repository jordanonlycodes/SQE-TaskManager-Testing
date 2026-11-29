# SQE Task Manager Testing Project

University Software Quality Engineering testing project for [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager), selected commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. Testing branch: `testing/core`. The original application is a separate checkout at `~/Desktop/SQE/task-manager`; this repository holds testing work, not application fixes.

Task 1 black-box **design and execution preparation are complete**: 30 formal cases across EP (7), BVA (6), DTT (4), STT (6), SBT (2) and EG (5). **Formal execution is pending.** All actual results are Not Executed and all statuses are Not Run; no screenshots, confirmed defects or pass metrics are claimed.

- [Functional requirements and provenance](docs/functional-requirements.md)
- [Test scenarios](docs/test-scenarios.md)
- [Six techniques, derivations and diagrams](docs/black-box-testing.md)
- [Requirement traceability and coverage gaps](docs/requirement-traceability-matrix.md)
- [Environment and verified revision](docs/test-environment.md)
- [Formal cases](tests/blackbox/test-cases.md) and [spreadsheet design](tests/blackbox/test-cases.csv)
- [Manual execution guide](tests/manual/execution-guide.md) and [pending results ledger](tests/manual/execution-results.csv)
- [Manual evidence conventions](evidence/manual/README.md) and [unverified defect candidates](evidence/defects/defect-candidates.md)
- [Defect reporting instructions](evidence/defects/README.md) and [template](evidence/defects/defect-report-template.md)

The project lead will execute the tests. TC-001–TC-003 are delegated unchanged to the Selenium team member; coordinate before execution. The guide groups browser and terminal cases, captures real IDs/status/body evidence, and isolates SQLite data by server working directory. Start with its environment activation command. Never run upstream pytest against manual evidence data: its fixture drops tables.

Deadline creation has API coverage; the inspected UI lacks the documented deadline controls. Deadline editing has only an inferred clearing case, and retrieval is checked within other cases. These and additional gaps are recorded honestly in the matrix. No assignment handout was found in the inspected project directories; rubric-specific completeness remains unverified.

Existing partner directories for Selenium, Postman, JMeter, smoke evidence and white-box work are preserved. No white-box testing or final consolidated submission report is part of Task 1. Do not commit databases, environments, node_modules, credentials or generated caches. Review this documentation before any push or merge; none is performed by this task.
