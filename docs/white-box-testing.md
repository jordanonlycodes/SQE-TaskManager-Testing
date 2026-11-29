# White-box testing: TaskService.update_task()

Operator: Bilal Malik (24P-3061). Application revision: `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. Original five-case run: **5 PASS in 0.41 s** in [pytest text](../evidence/whitebox/pytest-results.txt); [JUnit XML](../evidence/whitebox/pytest-results.xml) independently records five cases, zero failures/errors/skips and suite time 0.420 s. These durations use different pytest reporting boundaries; they are not contradictory. XML timestamp is 2026-11-29T19:08:05.933349 without a timezone suffix; local project timezone is Asia/Karachi, not asserted as encoded in XML.

## Selection and original source

The method at services.py lines **40–55** contains four explicit predicates: missing-task detection and three optional-field decisions. It provides manageable basis-path analysis and relates directly to title, deadline and completion updates (FR-03, FR-08, FR-05/FR-06), missing-task handling (FR-11), and deadline-clearing limitation BUG-005. White-box calls bypass Flask/UI validation, so they do not independently validate API status codes or frontend behavior.

The following is the exact original method, starting at line 40, including its class indentation. No application source was changed.

```python
    def update_task(self, task_id: int, title: str = None, deadline: date = None, completed: bool = None):
        session = SessionLocal()
        try:
            task = session.get(Task, task_id)
            if task is None:
                raise TaskNotFoundError(f"No task with id {task_id}")
            if title is not None:
                task.title = title
            if deadline is not None:
                task.deadline = deadline
            if completed is not None:
                task.completed = completed
            session.commit()
            return task
        finally:
            session.close()
```

Line 53 initiates a return but does not yet deliver it to the caller. The `finally` clause at lines 54–55 runs first. N12 also executes before the explicit TaskNotFoundError from line 45 propagates out. The chosen CFG includes that explicit exception path. Implicit exceptions from session creation, lookup, assignment, commit or close are outside this model; do not infer exception-complete coverage.

## Control Flow Graph

![Logical CFG](diagrams/update-task-cfg.svg)

[PNG](diagrams/update-task-cfg.png), [SVG](diagrams/update-task-cfg.svg), [Mermaid source](diagrams/update-task-cfg.mmd), [graph model](diagrams/update-task-cfg.json) and [renderer](diagrams/render_cfg.py). Rebuild from the repository root with `python docs/diagrams/render_cfg.py`; PNG rendering requires the locally available `rsvg-convert`. The renderer validates 13 nodes, 16 edges and True/False labels at all four predicates. Mermaid is provided as an alternate renderable representation of the same model.

### Node table

| Node | Operation | Original line(s) |
|---|---|---|
| N1 | Start | 40 |
| N2 | Open session and retrieve task | 41–43 |
| N3 | Task is None? | 44 |
| N4 | Raise TaskNotFoundError | 45 |
| N5 | Title is not None? | 46 |
| N6 | Update title | 47 |
| N7 | Deadline is not None? | 48 |
| N8 | Update deadline | 49 |
| N9 | Completed is not None? | 50 |
| N10 | Update completion status | 51 |
| N11 | Commit and initiate return | 52–53 |
| N12 | Close session in finally | 54–55 |
| N13 | Exit | Return / propagate |

### Edge table

| Edge | From | To | Condition / flow |
|---|---|---|---|
| E1 | N1 | N2 | Unconditional |
| E2 | N2 | N3 | Unconditional |
| E3 | N3 | N4 | True |
| E4 | N3 | N5 | False |
| E5 | N4 | N12 | Unconditional |
| E6 | N5 | N6 | True |
| E7 | N5 | N7 | False |
| E8 | N6 | N7 | Unconditional |
| E9 | N7 | N8 | True |
| E10 | N7 | N9 | False |
| E11 | N8 | N9 | Unconditional |
| E12 | N9 | N10 | True |
| E13 | N9 | N11 | False |
| E14 | N10 | N11 | Unconditional |
| E15 | N11 | N12 | Unconditional |
| E16 | N12 | N13 | Unconditional |

## Cyclomatic complexity and paths

One connected component, 13 nodes, 16 edges and four predicates (N3, N5, N7, N9):

- Predicate method: V(G) = 4 + 1 = **5**.
- Edge/node method: V(G) = E − N + 2P = 16 − 13 + 2(1) = **5**.
- Region method for the planar logical CFG: four enclosed regions plus the exterior = **5**.

For an existing task, each of three optional predicates can be True or False, producing 2³ = 8 feasible paths. Add the task-not-found path, which bypasses those predicates: **nine feasible explicit decision paths**. Five are the selected independent basis set; basis coverage does not imply execution of all nine combinations.

| Path | Node sequence | Test | Distinguishing edge |
|---|---|---|---|
| P1 | 1 → 2 → 3 → 4 → 12 → 13 | WB-001 | N3 True → N4 |
| P2 | 1 → 2 → 3 → 5 → 7 → 9 → 11 → 12 → 13 | WB-002 | N3 False → N5, no optional updates |
| P3 | 1 → 2 → 3 → 5 → 6 → 7 → 9 → 11 → 12 → 13 | WB-003 | N5 True → N6 |
| P4 | 1 → 2 → 3 → 5 → 7 → 8 → 9 → 11 → 12 → 13 | WB-004 | N7 True → N8 |
| P5 | 1 → 2 → 3 → 5 → 7 → 9 → 10 → 11 → 12 → 13 | WB-005 | N9 True → N10 |

P1 and P2 separate missing/present task behavior; P3–P5 each introduce a new update edge while keeping the other optional predicates False. This set spans five independent paths in the chosen model. Remaining feasible existing-task paths involve two or three simultaneous updates, which were not exercised by the five cases.

## Five-case design and actual results

The [test implementation](../tests/whitebox/test_update_task.py) retains the original five test functions, assertions and input values. An [archived copy](../evidence/whitebox/original-test_update_task.py) preserves the pre-safeguard implementation associated with the original run. Each test starts with an isolated, empty schema. Cases WB-002–WB-005 create Original Task with deadline 2026-12-01 and completed=False directly in the test database.

| ID / path | Input / action | Expected and actual verified assertion | Original verdict |
|---|---|---|---|
| WB-001 / P1 | update_task(99999) in empty database | Raises TaskNotFoundError | PASS |
| WB-002 / P2 | Existing ID; no optional arguments | Stored tuple remains (Original Task, 2026-12-01, False) | PASS |
| WB-003 / P3 | title=Updated Task only | Stored tuple (Updated Task, 2026-12-01, False) | PASS |
| WB-004 / P4 | deadline=date(2026,12,15) only | Stored tuple (Original Task, 2026-12-15, False) | PASS |
| WB-005 / P5 | completed=True only | Stored tuple (Original Task, 2026-12-01, True) | PASS |

Preconditions: exclusive, designated temporary testing directory and test-owned absolute SQLite engine. Steps for each case: initialize empty test schema, establish that row if applicable, call update_task with the indicated arguments, read back saved values (or assert the expected exception), then drop only the guarded test schema. Test IDs and original assertions are unchanged. The tests do not directly assert the returned detached model or instrument finally/session.close behavior; coverage shows line 55 executed, not a separately verified resource-leak contract.

## Measured coverage and reconciliation

Authoritative sources: [coverage JSON](../evidence/whitebox/coverage.json), [function extraction](../evidence/whitebox/function-coverage.txt), [whole-file text](../evidence/whitebox/coverage-summary.txt) and [HTML report](../evidence/whitebox/coverage-html/index.html). Coverage.py version 7.17.5; branch measurement enabled. JSON function key `TaskService.update_task` is used, not a naive line-range count that would include the definition line.

| Scope / measure | Executed | Missing | Total | Coverage |
|---|---:|---:|---:|---:|
| Selected function statements | 14 | 0 | 14 | 100% |
| Selected function branch outcomes | 8 | 0 | 8 | 100% |
| Entire services.py statements | 25 | 27 | 52 | 48.08% |
| Entire services.py branch outcomes | 8 | 4 | 12 | 66.67% |
| Entire services.py combined statements + branches | 33 | 31 | 64 | 51.5625%, displayed 52% |

Executed selected-function statement lines: `[41,42,43,44,45,46,47,48,49,50,51,52,53,55]`. No missing statement lines. Coverage.py counts executable lines in this report; def line 40 belongs to the enclosing scope and finally line 54 is not a separately executable statement.

Executed branch outcomes:

```json
[[44,45],[44,46],[46,47],[46,48],[48,49],[48,50],[50,51],[50,52]]
```

Missing function branches: `[]`. The eight measured outcomes are the four predicates’ True/False arcs, not the CFG’s 16 total edges. Whole-file missing outcomes are `[[23,24],[23,25],[61,62],[61,63]]` in unselected methods. A 52% report is the rounded combined **file** metric, not selected-function statement or branch coverage.

The original pytest XML time and coverage JSON timestamp (19:08:24.322406) differ; do not claim they prove a single identical invocation. Text, XML, JSON, function extraction and HTML agree on five cases and the displayed metrics, with no original coverage command transcript/database-path record. The original run’s database isolation therefore cannot be retrospectively certified.

## Fixture safeguard and separate verification

The original fixture dropped tables using the application’s relative engine. It is archived, **not a recommended executable fixture**. The revised fixture refuses table operations unless SQE_WB_TMPDIR designates an absolute, nonsymlink direct child of the OS temporary directory named sqe-whitebox-*, with the explicit marker `.sqe-whitebox-isolation`. It creates its own absolute SQLite engine and temporarily patches only the service’s SessionLocal reference during testing. It verifies the resolved database path is exactly `<designated root>/tasks.db` before every drop/create, including teardown, rejects symlinks and explicitly excludes the original application database. No app source or persistent environment setting is modified.

The necessary verification run is separate at [safety-verification](../evidence/whitebox/safety-verification/): **5 passed in 0.49 s**, with the same function/file coverage. Six guard checks rejected missing designation, missing marker, original application directory, original database engine, relative database URL and a symlink to the original database. They are safety checks, not six new WB cases. [Integrity hashes](../evidence/whitebox/safety-verification/protected-file-integrity.json) show original tracked files and three original/manual databases unchanged. Original artifacts were not overwritten. See [execution instructions](../tests/whitebox/README.md).

## Limits

The five tests cover all selected explicit predicate outcomes, not every input, all nine paths, implicit database failures, transaction rollback, concurrency, API/UI validation or the rest of TaskService. WB-002 omits deadline; it does not assert that an explicit null clears an existing deadline. Thus 100% selected-function coverage coexists with BUG-005. Completion=False as an explicit update is not independently tested by these five cases. No application defect was fixed. Partner contributions are now integrated separately; the final assignment PDF remains deferred. See the [integration audit](final-integration-audit.md) for complementary API coverage.
