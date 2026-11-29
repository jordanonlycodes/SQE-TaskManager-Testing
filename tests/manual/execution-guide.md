# Manual execution guide

**Audit complete: existing runs are preserved; do not repeat completed tests merely to follow this guide.** The [audited execution summary](execution-summary.md) and [results ledger](execution-results.csv) contain 26 PASS and 4 FAIL. Commands below are for later justified reproduction in a fresh run directory, not a transcript of the existing run. Read the [formal cases](../blackbox/test-cases.md) for required checkpoints and the [environment baseline](../../docs/test-environment.md) before starting. This guide covers manual testing; [white-box reproduction](../whitebox/README.md) uses a separate guarded database. No application fixes are included.

## Batch order and ownership

1. Prepare the isolated server and evidence helpers below.
2. Browser batch A: TC-001–TC-003, delegated unchanged to the Selenium team member; coordinate their run rather than duplicating or claiming their results.
3. API batch B: TC-004–TC-017 (EP, BVA, DTT).
4. Browser batch C: TC-018–TC-020, TC-022–TC-024. Each case has independent setup. Capture IDs as described below. The terminal-only TC-021 is grouped with batch D to reduce switching.
5. API batch D: TC-021, TC-026–TC-030.
6. Browser/system batch E: TC-025 with its dedicated persistent database; stop the previous server before switching working directories.

This execution order changes no IDs, inputs or outcomes. Complete each case’s evidence and cleanup before starting another. If a prerequisite fails, record the observation and BLOCKED status as appropriate instead of guessing later outcomes. Once a case has been executed, record PASS only if every required checkpoint succeeded; record FAIL for an observed mismatch after valid setup. All untouched cases stay Not Run. Preserve fixed user-specified titles; do not append timestamps to Bilal, DTT titles, presentation titles or Persistence Test.

## 1. Prepare Terminal A (server)

The exact first command is:

```bash
source /home/jordan/Desktop/SQE/task-manager/.venv311/bin/activate
```

Then run:

```bash
export APP=/home/jordan/Desktop/SQE/task-manager
export REPO=/home/jordan/Desktop/SQE/SQE-TaskManager-Testing
git -C "$APP" rev-parse HEAD
python --version
uv pip show --python "$VIRTUAL_ENV/bin/python" Flask Werkzeug SQLAlchemy 2>&1
python -c 'import sqlite3; print(sqlite3.sqlite_version)'
WORK=$(mktemp -d /tmp/sqe-task1.XXXXXX)
RUN=${WORK##*/}
export WORK RUN
export EVIDENCE="$REPO/evidence/manual/$RUN"
mkdir -p "$EVIDENCE"
printf 'WORK=%s\nRUN=%s\nEVIDENCE=%s\n' "$WORK" "$RUN" "$EVIDENCE"
cd "$WORK"
{
  date -Is
  uname -a
  python --version
  uv pip show --python "$VIRTUAL_ENV/bin/python" Flask Werkzeug SQLAlchemy 2>&1
  python -c 'import sqlite3; print(sqlite3.sqlite_version)'
  git -C "$APP" rev-parse HEAD
  printf 'database=%s/tasks.db\n' "$PWD"
} > "$EVIDENCE/environment.txt"
set -o pipefail
FLASK_DEBUG=0 python -m flask --app "$APP/app.py" run --host 127.0.0.1 --port 5000 --no-reload --no-debugger 2>&1 | tee "$EVIDENCE/server-main.log"
```

Compare HEAD with `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`; stop and resolve a mismatch before execution. Record browser/version in environment.txt from Terminal B. Check that port 5000 belongs to this server; an “address already in use” error is not test evidence from this checkout. Arrange access with the owner of any existing server. Do not kill unrelated processes.

Leave this foreground process running. Do not launch from the original application directory, which already contains tasks.db. The relative SQLite URL selects `$WORK/tasks.db`; importing the app initializes tables there. Static UI still comes from the original checkout. Do not run upstream pytest: its fixture drops and recreates tables. Do not use a database containing other people’s data.

## 2. Prepare Terminal B (requests/evidence)

Copy the **actual WORK path printed by Terminal A** into the assignment below in place of `/tmp/sqe-task1.REPLACE`. Use the same terminal for all following request blocks so functions and IDs remain available. Requires Bash, curl and the existing Python environment; no extra packages are needed.

```bash
source /home/jordan/Desktop/SQE/task-manager/.venv311/bin/activate
export REPO=/home/jordan/Desktop/SQE/SQE-TaskManager-Testing
export WORK=/tmp/sqe-task1.REPLACE
export RUN=${WORK##*/}
export EVIDENCE="$REPO/evidence/manual/$RUN"
export BASE=http://127.0.0.1:5000
test -d "$WORK" && test -d "$EVIDENCE"
```

Do not continue if the directory checks fail. Record browser/version and operator in `$EVIDENCE/environment.txt`. Define these request helpers:

```bash
req() {
  local label="$1" method="$2" path="$3"
  shift 3
  printf '%s %s\n' "$method" "$path" > "$EVIDENCE/$label.request"
  local args=()
  if [ "$#" -gt 0 ]; then
    printf '%s\n' "$1" >> "$EVIDENCE/$label.request"
    args=(-H 'Content-Type: application/json' --data-binary "$1")
  fi
  curl --silent --show-error --request "$method" \
    --dump-header "$EVIDENCE/$label.headers" \
    --output "$EVIDENCE/$label.body" \
    --write-out '%{http_code}\n' \
    "${args[@]}" "$BASE$path" > "$EVIDENCE/$label.status"
  local rc=$?
  printf 'curl_exit=%s\n' "$rc" > "$EVIDENCE/$label.transport"
  printf '%s HTTP ' "$label"
  cat "$EVIDENCE/$label.status"
  cat "$EVIDENCE/$label.body"
  printf '\n'
  return "$rc"
}
created_id() {
  python - "$EVIDENCE/$1.body" "$EVIDENCE/$1.status" <<'IDPY'
import json,sys
from pathlib import Path
if Path(sys.argv[2]).read_text().strip() != '201':
    raise SystemExit('Setup/create did not return 201: record outcome before continuing')
x=json.loads(Path(sys.argv[1]).read_text())['id']
if type(x) is not int or x < 1:
    raise SystemExit('Missing/invalid actual task ID: stop and record outcome')
print(x)
IDPY
}
compare_lists() {
  python - "$EVIDENCE/$1.body" "$EVIDENCE/$2.body" <<'LISTPY'
import json,sys
from pathlib import Path
before=json.loads(Path(sys.argv[1]).read_text())
after=json.loads(Path(sys.argv[2]).read_text())
b={t['id'] for t in before}; a={t['id'] for t in after}
print('Before count:',len(before),'After count:',len(after))
print('Added IDs:',sorted(a-b),'Removed IDs:',sorted(b-a))
LISTPY
}
req baseline GET /tasks
```

The fresh database should have an empty list. If it contains unknown tasks, stop and check process/path ownership. For new runs each req call saves the method/path/payload, raw headers, body, HTTP status and curl exit code. Existing evidence predates the .request capture addition. Transport failure or HTTP 000 means no valid application response; inspect the server before proceeding. HTTP errors may have HTML bodies; do not force JSON parsing for errors. Bodies can be opened with a text editor or `cat`. For successful JSON use, for example:

```bash
python -m json.tool "$EVIDENCE/baseline.body"
```

When a command uses `ID=$(created_id LABEL)`, continue only if it succeeds and ID is nonempty. Do not send later requests with an unset ID. HTTP 201 alone is insufficient: compare the returned title, deadline and completed fields, read the task back and verify collection membership. Rejected creations require an unchanged ID set/count. A server error with no insertion is still a mismatch to an expected HTTP 400.

## 3. Browser batch A: TC-001–TC-003

Coordinate with the Selenium member; their formal inputs/expectations are unchanged. Open http://127.0.0.1:5000/. The input is `#task-title`, placeholder “Add a new task...”. Add is the blue plus (+) submit button, not a text-labeled Add button. Do not add deadline controls or change the application.

For each case, replace TC-001 in this capture example with its actual ID:

```bash
req TC-001-before GET /tasks
```

Follow the numbered formal steps: TC-001 type **Bilal** and press **Enter**, expecting a new unchecked row; TC-002 leave the title empty and **click Add**, expecting no new task; TC-003 enter **exactly three U+0020 spaces** and **click Add**, expecting no new task. Do not prescribe a browser validation message for either rejection case. Capture UI before/after, refresh as specified, then:

```bash
req TC-001-after GET /tasks
compare_lists TC-001-before TC-001-after | tee "$EVIDENCE/TC-001-comparison.txt"
```

For UI-created IDs, inspect the saved collection rather than guessing:

```bash
python -m json.tool "$EVIDENCE/TC-001-after.body"
```

Locate the exact title **and newly added ID** relative to the before list; record it in run notes. For TC-001, use that real ID below (example placeholder must be replaced):

```bash
ID=REPLACE_WITH_RECORDED_INTEGER
req TC-001-get GET "/tasks/$ID"
```

Require HTTP 200, title Bilal and completed=false. The row checkbox ID `chk-<id>` can also corroborate the mapping in browser developer tools. For rejected cases, compare counts and ID sets; record any unexpected creation before cleanup.

## 4. API batch B: TC-004–TC-017

Run each case block separately, review the required outcome, then clean up before continuing. Successful creations must add exactly one new ID and return the supplied title, exact supplied deadline (or null), completed=false and generated ID; subsequent GET must return HTTP 200 and the same fields. Rejections must return HTTP 400 and add no IDs or tasks. Save unexpected bodies/IDs before cleanup. These commands use the exact formal inputs.

### TC-004 — Create with valid calendar deadline

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2027-05-15". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-004-before GET /tasks
req TC-004-post POST /tasks '{"title": "EP TC-004", "deadline": "2027-05-15"}'
req TC-004-after GET /tasks
compare_lists TC-004-before TC-004-after | tee "$EVIDENCE/TC-004-comparison.txt"
ID=$(created_id TC-004-post)
req TC-004-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-004-cleanup DELETE "/tasks/$ID"
req TC-004-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-005 — Reject incorrect deadline format

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-005-before GET /tasks
req TC-005-post POST /tasks '{"title": "EP TC-005", "deadline": "01-12-2026"}'
req TC-005-after GET /tasks
compare_lists TC-005-before TC-005-after | tee "$EVIDENCE/TC-005-comparison.txt"
```

### TC-006 — Reject impossible calendar deadline

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-006-before GET /tasks
req TC-006-post POST /tasks '{"title": "EP TC-006", "deadline": "2026-02-30"}'
req TC-006-after GET /tasks
compare_lists TC-006-before TC-006-after | tee "$EVIDENCE/TC-006-comparison.txt"
```

### TC-007 — Create with optional null deadline

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=null. Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-007-before GET /tasks
req TC-007-post POST /tasks '{"title": "EP TC-007", "deadline": null}'
req TC-007-after GET /tasks
compare_lists TC-007-before TC-007-after | tee "$EVIDENCE/TC-007-comparison.txt"
ID=$(created_id TC-007-post)
req TC-007-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-007-cleanup DELETE "/tasks/$ID"
req TC-007-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-008 — November day: Minimum − 1

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-008-before GET /tasks
req TC-008-post POST /tasks '{"title": "BVA TC-008", "deadline": "2026-11-00"}'
req TC-008-after GET /tasks
compare_lists TC-008-before TC-008-after | tee "$EVIDENCE/TC-008-comparison.txt"
```

### TC-009 — November day: Minimum

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-01". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-009-before GET /tasks
req TC-009-post POST /tasks '{"title": "BVA TC-009", "deadline": "2026-11-01"}'
req TC-009-after GET /tasks
compare_lists TC-009-before TC-009-after | tee "$EVIDENCE/TC-009-comparison.txt"
ID=$(created_id TC-009-post)
req TC-009-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-009-cleanup DELETE "/tasks/$ID"
req TC-009-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-010 — November day: Minimum + 1

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-02". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-010-before GET /tasks
req TC-010-post POST /tasks '{"title": "BVA TC-010", "deadline": "2026-11-02"}'
req TC-010-after GET /tasks
compare_lists TC-010-before TC-010-after | tee "$EVIDENCE/TC-010-comparison.txt"
ID=$(created_id TC-010-post)
req TC-010-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-010-cleanup DELETE "/tasks/$ID"
req TC-010-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-011 — November day: Maximum − 1

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-29". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-011-before GET /tasks
req TC-011-post POST /tasks '{"title": "BVA TC-011", "deadline": "2026-11-29"}'
req TC-011-after GET /tasks
compare_lists TC-011-before TC-011-after | tee "$EVIDENCE/TC-011-comparison.txt"
ID=$(created_id TC-011-post)
req TC-011-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-011-cleanup DELETE "/tasks/$ID"
req TC-011-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-012 — November day: Maximum

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-11-30". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-012-before GET /tasks
req TC-012-post POST /tasks '{"title": "BVA TC-012", "deadline": "2026-11-30"}'
req TC-012-after GET /tasks
compare_lists TC-012-before TC-012-after | tee "$EVIDENCE/TC-012-comparison.txt"
ID=$(created_id TC-012-post)
req TC-012-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-012-cleanup DELETE "/tasks/$ID"
req TC-012-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-013 — November day: Maximum + 1

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-013-before GET /tasks
req TC-013-post POST /tasks '{"title": "BVA TC-013", "deadline": "2026-11-31"}'
req TC-013-after GET /tasks
compare_lists TC-013-before TC-013-after | tee "$EVIDENCE/TC-013-comparison.txt"
```

### TC-014 — Decision rule R1

Expected: HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline="2026-12-01". Subsequent GET returns HTTP 200 with matching saved fields.

```bash
req TC-014-before GET /tasks
req TC-014-post POST /tasks '{"title": "DTT Test 1", "deadline": "2026-12-01"}'
req TC-014-after GET /tasks
compare_lists TC-014-before TC-014-after | tee "$EVIDENCE/TC-014-comparison.txt"
ID=$(created_id TC-014-post)
req TC-014-get GET "/tasks/$ID"
```

After comparison and evidence capture, clean up only that ID:

```bash
req TC-014-cleanup DELETE "/tasks/$ID"
req TC-014-cleanup-get GET "/tasks/$ID"
```

Cleanup should return HTTP 204, then GET HTTP 404.

### TC-015 — Decision rule R2

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-015-before GET /tasks
req TC-015-post POST /tasks '{"title": "DTT Test 2", "deadline": "2026-12-32"}'
req TC-015-after GET /tasks
compare_lists TC-015-before TC-015-after | tee "$EVIDENCE/TC-015-comparison.txt"
```

### TC-016 — Decision rule R3

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-016-before GET /tasks
req TC-016-post POST /tasks '{"deadline": "2026-12-01"}'
req TC-016-after GET /tasks
compare_lists TC-016-before TC-016-after | tee "$EVIDENCE/TC-016-comparison.txt"
```

### TC-017 — Decision rule R4

Expected: HTTP 400. Request rejected; no new task is created.

```bash
req TC-017-before GET /tasks
req TC-017-post POST /tasks '{"deadline": "2026-12-32"}'
req TC-017-after GET /tasks
compare_lists TC-017-before TC-017-after | tee "$EVIDENCE/TC-017-comparison.txt"
```

## 5. Browser batch C: TC-018–TC-020, TC-022–TC-024

Use the numbered [formal case steps](../blackbox/test-cases.md) with these actual controls. The setup of each STT case creates a **new independent** task by UI, then records its ID from GET /tasks. Do not reuse another case’s surviving task. A checkbox toggles completion; Edit opens the browser prompt “Edit task title:”; replace text and click OK. Delete removes the corresponding row directly. Observe the row/status after each action and refresh checkpoint.

| Case | Setup title and initial state | Action and mandatory outcome |
|---|---|---|
| TC-018 | STT TC-018, incomplete | Check; checked after refresh; GET completed=true |
| TC-019 | STT TC-019, mark completed in setup | Uncheck; unchecked after refresh; GET completed=false |
| TC-020 | STT TC-020, mark completed in setup | Delete; row absent after refresh; GET HTTP 404 |
| TC-022 | STT TC-022, incomplete | Edit to STT TC-022 Updated; remains unchecked; GET confirms title/status |
| TC-023 | STT TC-023, incomplete | Delete; row absent after refresh; GET HTTP 404 |
| TC-024 | No existing presentation titles | Execute all 13 formal steps in order, including both refreshes and every intermediate outcome |

For each row, substitute the case ID in this capture pattern; set ID from that case’s newly added ID in the saved setup list:

```bash
req TC-018-before GET /tasks
# Perform only this case’s UI setup now.
req TC-018-setup-list GET /tasks
python -m json.tool "$EVIDENCE/TC-018-setup-list.body"
ID=REPLACE_WITH_RECORDED_INTEGER
req TC-018-setup-get GET "/tasks/$ID"
# Perform this case’s action and formal refresh checkpoints now.
req TC-018-get GET "/tasks/$ID"
req TC-018-after GET /tasks
```

Use the same capture pattern for TC-019, TC-020, TC-022, TC-023 and TC-024, replacing all label prefixes. For TC-024 record ID just after creation, capture edited/completed/reopened state via screenshots and optional GET labels `TC-024-edited`, `TC-024-completed`, `TC-024-reopened`, then final GET/collection after deletion. A deleted row must remain absent; save every mandatory intermediate checkpoint, not just the final screen.

Save evidence before deleting surviving TC-018/019/022 tasks with the cleanup pattern below. TC-020/023/024 should already be absent. TC-021 is intentionally scheduled in the next terminal batch; do not depend on any ID deleted here.

## 6. API batch D: TC-021 and TC-026–TC-030

### TC-021 — update using a deleted ID

Expected: valid setup POST HTTP 201, setup DELETE HTTP 204; test PUT HTTP 404, final GET HTTP 404, task remains absent. Use exclusive database access. **No creation operation may intervene after deletion until verification completes**, including creation from another browser/tester. This prevents ID reuse from invalidating the setup.

```bash
req TC-021-before GET /tasks
req TC-021-setup POST /tasks '{"title":"STT TC-021"}'
ID=$(created_id TC-021-setup)
req TC-021-setup-get GET "/tasks/$ID"
req TC-021-delete DELETE "/tasks/$ID"
req TC-021-put PUT "/tasks/$ID" '{"title":"STT TC-021 Updated"}'
req TC-021-get GET "/tasks/$ID"
req TC-021-after GET /tasks
compare_lists TC-021-before TC-021-after | tee "$EVIDENCE/TC-021-comparison.txt"
```

Review setup responses before proceeding to the next request: POST and setup GET must have title STT TC-021, deadline=null and completed=false with the same generated ID. Keep ID absent; no cleanup POST is needed.

### TC-026 — Reject null task title

Expected: HTTP 400. Request rejected; no new task is created. Basis: QR-02, an inferred quality expectation.

```bash
req TC-026-before GET /tasks
req TC-026-post POST /tasks '{"title": null}'
req TC-026-after GET /tasks
compare_lists TC-026-before TC-026-after | tee "$EVIDENCE/TC-026-comparison.txt"
```

Save any unexpected created ID, actual status and body before targeted cleanup.

### TC-027 — Reject numeric deadline

Expected: HTTP 400. Request rejected; no new task is created. Basis: QR-03, an inferred quality expectation.

```bash
req TC-027-before GET /tasks
req TC-027-post POST /tasks '{"title": "Numeric Deadline Test", "deadline": 12345}'
req TC-027-after GET /tasks
compare_lists TC-027-before TC-027-after | tee "$EVIDENCE/TC-027-comparison.txt"
```

Save any unexpected created ID, actual status and body before targeted cleanup.

### TC-028 — Reject whitespace-only API title

Expected: HTTP 400. Request rejected; no new task is created. Basis: QR-01, QR-05, an inferred quality expectation.

```bash
req TC-028-before GET /tasks
req TC-028-post POST /tasks '{"title": "   "}'
req TC-028-after GET /tasks
compare_lists TC-028-before TC-028-after | tee "$EVIDENCE/TC-028-comparison.txt"
```

Save any unexpected created ID, actual status and body before targeted cleanup.

### TC-029 — clear an existing deadline

Expected setup: HTTP 201, then GET HTTP 200 with deadline 2026-12-01. Expected test: PUT HTTP 200 with deadline=null; GET HTTP 200 confirms null with the same ID/title/completed=false. This is QR-04, an inferred clearing expectation rather than explicit README behavior.

```bash
req TC-029-before GET /tasks
req TC-029-setup POST /tasks '{"title":"EG TC-029","deadline":"2026-12-01"}'
ID=$(created_id TC-029-setup)
req TC-029-before-get GET "/tasks/$ID"
req TC-029-put PUT "/tasks/$ID" '{"deadline":null}'
req TC-029-get GET "/tasks/$ID"
req TC-029-after GET /tasks
```

Compare all fields and preserve evidence, then:

```bash
req TC-029-cleanup DELETE "/tasks/$ID"
req TC-029-cleanup-get GET "/tasks/$ID"
```

### TC-030 — repeated deletion

Expected: setup POST HTTP 201; first DELETE HTTP 204 with empty body; second DELETE HTTP 404; final GET HTTP 404. Do not allow **any intervening creation** between first DELETE and final GET/collection verification.

```bash
req TC-030-before GET /tasks
req TC-030-setup POST /tasks '{"title":"EG TC-030"}'
ID=$(created_id TC-030-setup)
req TC-030-setup-get GET "/tasks/$ID"
req TC-030-delete-1 DELETE "/tasks/$ID"
req TC-030-delete-2 DELETE "/tasks/$ID"
req TC-030-get GET "/tasks/$ID"
req TC-030-after GET /tasks
compare_lists TC-030-before TC-030-after | tee "$EVIDENCE/TC-030-comparison.txt"
```

Review setup before deletion: POST and setup GET must have title EG TC-030, deadline=null and completed=false with the same generated ID. No further cleanup is needed if ID is absent.

## 7. Browser/system batch E: TC-025 restart persistence

This is a **server process restart**, not merely browser refresh. In Terminal A stop the main server with Ctrl+C and wait until the pipeline exits and port is released. Preserve server-main.log. Select a dedicated persistent directory beneath the existing isolated work area:

```bash
mkdir -p "$WORK/TC-025"
cd "$WORK/TC-025"
printf 'TC-025 database=%s/tasks.db\n' "$PWD" | tee "$EVIDENCE/TC-025-database-path.txt"
FLASK_DEBUG=0 python -m flask --app "$APP/app.py" run --host 127.0.0.1 --port 5000 --no-reload --no-debugger 2>&1 | tee "$EVIDENCE/TC-025-server-before.log"
```

For a new run this directory must contain no previous tasks.db. If rerunning, create a new run work area instead of deleting evidence data. Terminal B still uses the same BASE and EVIDENCE; its working directory does not select the server’s database.

1. In Terminal B save the initial collection: `req TC-025-before GET /tasks`.
2. Open the UI, create **Persistence Test**, then check its checkbox. Capture creation and completed screenshots.
3. In Terminal B run the following and locate the new ID/title in the list:

```bash
req TC-025-setup-list GET /tasks
python -m json.tool "$EVIDENCE/TC-025-setup-list.body"
ID=REPLACE_WITH_RECORDED_INTEGER
req TC-025-before-get GET "/tasks/$ID"
```

Require title Persistence Test and completed=true before shutdown. Record the actual ID and path. In Terminal A press Ctrl+C, wait for server exit, and restart with **the same current directory and same database**:

```bash
cd "$WORK/TC-025"
printf 'Restart database=%s/tasks.db\n' "$PWD" | tee -a "$EVIDENCE/TC-025-database-path.txt"
FLASK_DEBUG=0 python -m flask --app "$APP/app.py" run --host 127.0.0.1 --port 5000 --no-reload --no-debugger 2>&1 | tee "$EVIDENCE/TC-025-server-after.log"
```

Do not remove tasks.db, change working directory, run pytest or create replacement data between stopping and verification. Open http://127.0.0.1:5000/ again. Verify Persistence Test remains checked, capture a screenshot, and in Terminal B run:

```bash
req TC-025-after-get GET "/tasks/$ID"
req TC-025-after GET /tasks
```

Require HTTP 200, the **same recorded ID**, title Persistence Test and completed=true. Compare before/after-get snapshots, browser outcome, DB path and server logs. Evidence of a successful refresh without stopping the process is insufficient for TC-025. Save evidence, then delete only the recorded task using the cleanup pattern below.

## 8. Evidence, results and safe cleanup

Use [evidence naming rules](../../evidence/manual/README.md). A real evidence reference must point to an existing capture, not the planned path in the design. In execution-results.csv record observed results, HTTP codes, IDs, run ID, operator, timestamp and linked evidence. Assess all intermediate outcomes. Keep unattempted cases Not Run / Not Executed; preserve the design Markdown/CSV as the unexecuted baseline. Do not assign confirmed defects to candidates from source inspection alone. Use [the defect template](../../evidence/defects/defect-report-template.md) after verification, distinguishing proposed quality expectations.

For a surviving task, use the **actual recorded case ID and task ID**. Example for the Bilal case, only after screenshots/GET comparisons:

```bash
# ID must still identify the recorded task from this case.
req TC-001-cleanup DELETE "/tasks/$ID"
req TC-001-cleanup-get GET "/tasks/$ID"
```

Expected cleanup: DELETE HTTP 204 and subsequent GET HTTP 404. Substitute the appropriate label for TC-002/003 unexpected creations, surviving STT tasks or TC-025. For rejected POSTs that inserted unexpectedly, obtain added IDs by comparing before/after collections; capture the failure before targeted deletion. Whitespace-only task titles may be visually blank, so rely on IDs. Never bulk-delete preexisting tasks or use guessed IDs. Do not recreate data between the paired deleted-ID operations in TC-021/030.

If interrupted, preserve the current run ledger and evidence before cleanup. Stop the foreground server with Ctrl+C after testing. Leave the isolated database for local review if needed, but do not stage or commit it; do not delete original application tasks.db. Archive the run’s result ledger next to evidence (after execution):

```bash
cp "$REPO/tests/manual/execution-results.csv" "$EVIDENCE/execution-results.csv"
```

Review only intended files before any later evidence commit. The original source, partner directories, databases, virtual environments, credentials, node_modules and generated caches must remain outside this documentation commit. Do not push or merge from this guide.
