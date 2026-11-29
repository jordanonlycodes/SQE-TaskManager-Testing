# Black-box design

The [30 formal cases](test-cases.md) and [spreadsheet copy](test-cases.csv) describe the same design. Technique totals: EP 7, BVA 6, DTT 4, STT 6, SBT 2, EG 5. These design artifacts retain their **Not Executed / Not Run** baseline fields. Current [audited results](../manual/execution-summary.md) are **26 PASS, 4 FAIL**; do not treat baseline defaults as current verdicts.

Read the [technique derivations](../../docs/black-box-testing.md), [requirements](../../docs/functional-requirements.md) and [traceability matrix](../../docs/requirement-traceability-matrix.md), then use the [manual execution guide](../manual/execution-guide.md). Record future runs in [execution-results.csv](../manual/execution-results.csv); do not silently change the expected outcomes to fit observations.

TC-001–TC-003 belong to the Selenium team member. The project lead coordinates execution to prevent duplicate results or shared-database interference. Existing Selenium, Postman, JMeter directories are preserved; the selected white-box fixture is maintained separately. The lead’s manual executions are now audited; this does not imply Selenium automation ran. [White-box work](../../docs/white-box-testing.md) is documented separately.
