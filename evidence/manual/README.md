# Manual evidence

No formal evidence has been captured. Use [the execution guide](../../tests/manual/execution-guide.md) to create a unique run directory here and record environment details. Planned references in case designs are naming conventions, not proof of execution.

Use `<RUN>/TC-004-before.body`, `TC-004-post.status`, `TC-004-post.headers`, `TC-004-post.body`, `TC-004-after.body`, `TC-004-get.body`, and `TC-004-cleanup.*` for request evidence. Number UI screenshots by checkpoint, for example `TC-018-01-before.png`, `TC-018-02-completed.png`, `TC-018-03-after-refresh.png`. For TC-024 capture every mandatory checkpoint; for TC-025 retain before/after server logs, database path and GET snapshots as well as screenshots. Record setup failure and unexpected outcomes as observed.

Update [execution-results.csv](../../tests/manual/execution-results.csv) only after actual execution. Keep the design CSV as the original Not Run baseline. Use Pass, Fail or Blocked for future executed/blocked runs with a dated explanation; leave unattempted cases Not Run. If setup or an external dependency prevents reaching the test action, record Blocked rather than inventing an application failure. Copy the results ledger to the run folder before another run would overwrite it.

Do not stage SQLite files, environments, node_modules, credentials or caches. Review evidence for private information before a later evidence commit; this design commit contains no actual screenshots or HTTP captures. Retain failed outcomes, do not replace them with an expected result. UI cases TC-001–TC-003 are assigned to the Selenium member; coordinate before recording execution.
