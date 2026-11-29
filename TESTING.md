# Task Manager API and Performance Testing

**Assignment:** SQE Assignment 3, Tasks 5 and 6.  
**Application:** [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager) at exact commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.  
**Prepared:** 29 November 2026 (Asia/Karachi).  
**Status:** Integrated through merged [PR #1](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/1). Original API and load results are preserved. The corrected Postman collection passed a separate ten-request run; two intentional failure checks verified fail-closed behavior. See the [final integration audit](docs/final-integration-audit.md).

## Scope and source review

The supplied assignment requirements call for at least four API requests, negative testing, assertions, and Postman execution results, plus separate JMeter runs with 5 and 20 virtual users and a comparison of average response time, throughput, and error rate. This contribution covers those requirements with ten ordered API requests in the corrected collection and one parameterized JMeter plan. The original eight-request execution remains a separate historical record.

The pinned source defines GET/POST at `/tasks` and GET/PUT/DELETE at `/tasks/<int:task_id>`. Successful list and task responses are JSON. A task has numeric `id`, string `title`, nullable ISO-date `deadline`, and boolean `completed`. POST requires a title. An invalid deadline triggers HTTP 400. Missing tasks trigger HTTP 404. The live negative requests confirmed that Flask returns HTML error pages.

PUT with `"deadline": null` returned HTTP 200 but retained the existing deadline. The source explains why: `update_task` assigns a deadline only when its value is not `None`. This separately captured API result [corroborates the team's BUG-005](evidence/defects/BUG-005.md); it is **not a sixth defect**. Deadline editing is documented, but the policy that explicit null must clear an optional deadline is inferred and needs team confirmation. See [Ahmad's original reproduction](evidence/postman/deadline_clear_reproduction.json).

## Phase 1: environment and setup

Environment used: Windows build 26200, x64; Intel Core i5-13420H, 12 logical CPUs, about 16 GB RAM; Python 3.11.9 in an isolated virtual environment; Flask 2.2.2; Werkzeug 2.2.2; SQLAlchemy 2.1.9; Java 27.0.1.1; Apache JMeter 5.6.3; Newman 6.2.3; Git 2.52.0.

Both repositories were cloned to separate directories. `git rev-parse HEAD` in the original clone returned the full commit above. Ahmad's correct GitHub username is `ahmadalishah0212`. The team's `main` branch began at `520e32d0cc7ef5a64611d6c9aa7ddfdd08fc0afe`; its later core-testing merge at `4fc4659594491037944241f60e98a2803162863e` was also integrated into `testing/api-performance`. All seven original testing commits remain in history. The core evidence was not edited; the shared README and `.gitattributes` retain the lead's content with scoped additions for Ahmad's work. An authenticated GitHub API check confirmed Ahmad's account has repository push access. The ChatGPT GitHub integration was not used for publication.

Python 3.11.9 and the pinned requirements were installed. The sandbox blocked SQLAlchemy's compiled extension files, so only those extension files were disabled **inside the disposable virtual environment**, allowing SQLAlchemy's included pure-Python modules to load. The original repository files were not edited. `python app.py` started the app and live checks confirmed GET `/tasks` returned JSON and a missing task returned a 404 HTML response.

JMeter needed unrestricted local execution for Java's Windows preferences registry and a local non-GUI Log4j configuration. Initial unpaced runs completed, but their JTL files showed only 1 and 2 active threads at once because the fast requests finished during ramp-up. Those genuine first runs are retained under `evidence/jmeter/exploratory_unpaced/` and excluded from the final comparison. A 350 ms constant timer was then added to the shared plan, and both configurations were rerun. The local Log4j workaround is not part of the test plan and does not change its HTTP workload.

### Windows: start the application with a disposable database

Use **two PowerShell windows**. In window A, change to the *testing repository* root. Set `$appRoot` to the existing original application checkout; keep it separate. Do not run the app or create a virtual environment inside that checkout. The helper [run_isolated_app.py](tests/postman/run_isolated_app.py) creates a unique disposable working directory, changes the server process to it **before importing** the original app by absolute path, and disables bytecode writes to the original checkout. The app's `sqlite:///tasks.db` URL therefore selects the disposable directory, not the original application's database. The helper reads `PRAGMA database_list` and refuses to serve unless the resolved database is exactly the new directory's `tasks.db`.

```powershell
# Window A: from the testing repository root
$teamRoot = (Resolve-Path -LiteralPath .).Path
$appRoot = (Resolve-Path -LiteralPath 'C:\path\to\original-task-manager').Path
if ((git -C $appRoot rev-parse HEAD) -ne '83d90a8b6bf970a93028e56f1dbe66926bbbeab0') { throw 'Wrong original application commit' }
$venv = Join-Path $env:TEMP 'sqe-python311-venv'
py -3.11 -m venv $venv
$python = Join-Path $venv 'Scripts\python.exe'
& $python -m pip install -r (Join-Path $appRoot 'requirements.txt')
New-Item -ItemType Directory -Path (Join-Path $teamRoot 'rerun\postman') -Force | Out-Null
$stopFile = Join-Path $env:TEMP ('sqe-taskmanager-stop-' + [guid]::NewGuid().ToString() + '.signal')
Write-Host "STOP_FILE=$stopFile"
& $python (Join-Path $teamRoot 'tests\postman\run_isolated_app.py') --app-root $appRoot --record (Join-Path $teamRoot 'rerun\postman\isolated_server.json') --stop-file $stopFile
```

Confirm the printed `RESOLVED_SQLITE_DATABASE` is in the printed `ISOLATED_WORK_DIR` and `GET http://127.0.0.1:5000/tasks` returns `[]`. Keep window A open while running Newman in window B. After testing, copy the displayed `STOP_FILE` path into window B and run `Set-Content -LiteralPath 'C:\actual\STOP_FILE.signal' -Value stop`. The server stops first; the helper then disposes its engine and removes **only its verified temporary directory**, printing `DISPOSABLE_WORK_DIR_REMOVED=True` and recording that result. Remove the stop-signal file after confirming shutdown. A normal Ctrl+C may also shut down cleanly, but some terminal hosts terminate the process abruptly; use the stop file when a recorded cleanup result matters. If the process is forcibly killed, do not blindly delete any `tasks.db`: first verify that port 5000 is no longer served by that process and that the recorded resolved database is inside the exact disposable directory. Never delete or reset the original checkout's database.

For the performance test, stop the Postman server first, then start the same helper again with a **new** `--record` path under `rerun\jmeter`. Its newly created database gives the fixed empty dataset. Do not run upstream pytest concurrently: its fixture drops and recreates tables in its own current working directory.

The project lead's [Arch Linux/uv environment](docs/test-environment.md) used Python 3.11.18 and an isolated `/tmp` working directory. The commands above are for Ahmad's Windows/Python 3.11.9 environment; do not substitute the lead's `.venv311` or manual-evidence database path.

## Phase 2: Postman API testing

Import [the collection](tests/postman/TaskManager_API_Testing_Collection.json) into Postman. The collection variable `base_url` defaults to `http://127.0.0.1:5000`. Run the whole collection **in order** against a fresh isolated server. The first request clears any stale `task_id` and records the initial ID list. The create request clears it again, validates a positive integer ID and the response fields, then captures the ID. If creation fails validation, its assertion fails visibly and `pm.execution.setNextRequest` jumps past the task-specific requests. Those requests also have pre-request guards using `pm.execution.skipRequest` if no valid captured ID exists; their guards produce a visible failure rather than a false pass. Before each dependent HTTP request, the validated collection ID is set in the highest-precedence local scope so an older environment variable cannot redirect the URL.

| # | Request | Objective |
|---|---|---|
| 1 | GET /tasks | Check JSON array and structure of any existing tasks. |
| 2 | POST /tasks | Create a valid task, check fields, capture its ID. |
| 3 | GET /tasks/{id} | Read the captured task and check values. |
| 4 | PUT /tasks/{id} | Update title, deadline, and completion state. |
| 4a | GET /tasks/{id} | Independently read back the updated values to confirm persistence. |
| 5 | DELETE /tasks/{id} | Check HTTP 204 and empty body. |
| 6 | GET /tasks/{id} | Confirm the deleted task returns 404. |
| 7 | POST /tasks without title | Check 400 and the missing-title error text. |
| 8 | POST /tasks with bad deadline | Check 400 and the date-format error text. |
| 9 | GET /tasks | Check that rejected creations and cleanup left the initial ID list unchanged. |

Assertions check status, content type, response shape, and selected values. Error checks intentionally inspect HTML text instead of parsing JSON. The **original accepted run** remains [8 requests, 8 counted assertions, 0 failures](evidence/postman/newman-console.txt), with its [original JSON](evidence/postman/newman-results.json) unchanged. The **expanded verification run** executed 10 requests and 10 counted assertions with 0 failures on a fresh disposable database; see [its console](evidence/postman/verification_corrected/newman-console.txt) and [JSON](evidence/postman/verification_corrected/newman-results.json). The extra requests are the independent update readback and final list comparison; do not relabel the original eight-request evidence as a ten-request run.

The [controlled failure harness](tests/postman/verify_fail_closed.py) seeded a protected task, preloaded its ID as stale collection state, and changed only a **copy** of the create request to omit the required title. Newman 6.2.3 exited nonzero with the create assertion failed. Its five HTTP executions were list, failed create, the two original negative POSTs, and final list check; none of the task-specific GET, PUT, or DELETE requests executed. The protected task was unchanged and cleaned up afterward. See [safety check](evidence/postman/verification_corrected/controlled_failure_safety_check.json), [console](evidence/postman/verification_corrected/controlled_failure_console.txt), [JSON](evidence/postman/verification_corrected/controlled_failure_results.json), and the [controlled input copy](evidence/postman/verification_corrected/controlled_failure_collection.json). This expected failure is safety evidence, not a failed normal collection run.

Install the pinned runner with `npm install -g newman@6.2.3` and confirm `newman --version` prints `6.2.3`. After starting the isolated app, run from the testing repository root. Use a fresh `rerun/postman` folder so the saved assignment evidence is not overwritten:

```powershell
New-Item -ItemType Directory -Path .\rerun\postman -Force | Out-Null
newman run tests/postman/TaskManager_API_Testing_Collection.json --reporters cli,json --reporter-json-export rerun/postman/newman-results.json 2>&1 | Tee-Object rerun/postman/newman-console.txt
```

Keep the raw outputs. Review the exit code and failed assertions; investigate each failure before classifying it as an application defect.

To repeat only the controlled fail-closed check against an isolated running server, set `$newmanJs = Join-Path (npm root -g) 'newman\bin\newman.js'` and run `& $python tests/postman/verify_fail_closed.py --collection tests/postman/TaskManager_API_Testing_Collection.json --newman-js $newmanJs --output rerun/postman/fail_closed`. Its nonzero Newman result is required and the Python harness exits successfully only after confirming no dependent HTTP execution and unchanged protected task data. A separate [guard-only result](evidence/postman/verification_corrected/guard_only_safety_check.json) started at DELETE with an empty collection ID and a stale environment ID: Newman sent **zero** HTTP requests, reported one failed pre-request assertion, and exited nonzero.

## Phase 3: JMeter performance testing

The plan `tests/jmeter/TaskManager_Load_Test.jmx` targets only `http://127.0.0.1:5000/tasks` with HTTP GET and a response-code assertion for 200. The thread count is a command-line property. Ramp-up is 5 seconds, loops are 20 per user, and a 350 ms constant timer paces requests in both runs. The actual sample counts were 100 and 400; the JTL `allThreads` field reached 5 and 20 respectively.

After the empty database is established and the stable server is running, do not perform Postman writes or other tests during the load runs. Download/extract Apache JMeter 5.6.3, set `$jmeter` to its `bin\jmeter.bat`, and open the plan in the GUI if you want to inspect it:

```powershell
$jmeter = 'C:\path\to\apache-jmeter-5.6.3\bin\jmeter.bat'
& $jmeter -t tests/jmeter/TaskManager_Load_Test.jmx
```

Close the GUI before measuring. From the testing repository root, run the two configurations separately. Use fresh output paths to preserve the submitted results:

```powershell
New-Item -ItemType Directory -Path .\rerun\jmeter -Force | Out-Null
& $jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=5 -Jloops=20 -l rerun/jmeter/results_5_users.jtl -j rerun/jmeter/jmeter_5_users.log -e -o rerun/jmeter/report_5_users
& $jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=20 -Jloops=20 -l rerun/jmeter/results_20_users.jtl -j rerun/jmeter/jmeter_20_users.log -e -o rerun/jmeter/report_20_users
python tests/jmeter/summarize_jtl.py rerun/jmeter/results_5_users.jtl rerun/jmeter/results_20_users.jtl
```

Each HTML report directory must not exist before its run. The JTL files are raw per-request results. The helper calculates sample count, average/minimum/maximum latency, nearest-rank 95th percentile, throughput over the observed sample window, and error percentage. The generated HTML report opens through `report_5_users/index.html` or `report_20_users/index.html`. For the submitted evidence, extract each `report_*_users.zip` and open its `index.html`. JMeter's dashboard uses an interpolated percentile, so its p95 may differ slightly from the helper's nearest-rank value.

| Metric | 5 users | 20 users |
|---|---:|---:|
| Actual samples | 100 | 400 |
| Average response time | 21.23 ms | 22.82 ms |
| Minimum / maximum | 6 / 248 ms | 9 / 140 ms |
| 95th percentile | 31 ms | 38 ms |
| Throughput | 9.5639 requests/s | 35.4925 requests/s |
| Errors / error rate | 0 / 0.00% | 0 / 0.00% |
| Observed sample window | 10.456 s | 11.270 s |

The 20-user run delivered about 3.7 times the measured throughput while mean latency rose 1.59 ms and p95 rose 7 ms. The 248 ms maximum in the 5-user run occurred on its first sample, consistent with a startup effect. Both runs had zero errors and reached the requested active thread counts. These are two single local runs of a small empty-list response, not a capacity claim.

## Phase 4: evidence and findings

The Newman JSON and console log, both raw JTL files, both JMeter logs, and both generated HTML dashboards (as ZIP archives) are preserved. `evidence/jmeter/performance_comparison.md` records the computed comparison. No screenshots were needed because the raw reports and dashboards show actual execution.

**Verified behavior:** the original eight requests and the corrected ten-request verification matched their respective assertions; all 500 original final JMeter samples returned HTTP 200; the dataset contained `[]` before and after the original load tests. The [integrity check](evidence/postman/verification_corrected/evidence_integrity.json) compared SHA-256 hashes of 16 original evidence files to their previously published Git blobs and recalculated the final JTL metrics without rerunning JMeter.

**BUG-005 corroboration:** PUT with `"deadline": null` returns 200 but retains the previous deadline. Ahmad's separate reproduction supports the team's [BUG-005](evidence/defects/BUG-005.md); it is not a separate report. The observed behavior is established, while the null-clearing expectation is inferred and needs requirement confirmation. The original application was not changed.

## Phase 5: GitHub collaboration

All four contribution PRs are merged into `main`, with Ahmad's original testing commits and corrections preserved. [PR #1](https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/1) merged through `16ecfcf`; the integrated audit baseline is `16e6807`, which also includes core, supplementary defect evidence and Selenium. The earlier authenticated API check of account `ahmadalishah0212` and repository push access is historical publication evidence. [The integration audit](docs/final-integration-audit.md) records current contribution ancestry and merge commits.

## Ahmad's Presentation & Viva Notes

- **API:** an interface used by the UI or tests to send HTTP requests and receive responses. GET reads, POST creates, PUT updates, and DELETE removes.
- **Status codes and assertions:** a code such as 201 or 404 describes the response outcome. An assertion automatically compares the actual result with an expected result.
- **CRUD and negative testing:** the original eight requests cover create, read, update, delete, a deleted ID, missing title and invalid date. The corrected ten-request collection adds independent PUT readback and a final baseline-ID check.
- **Collection variables:** `base_url` avoids repeating the host. `task_id` is captured from POST so tests do not rely on a fixed database ID.
- **Newman:** Postman's command-line runner, used here for ten executed requests and ten counted assertion blocks in the corrected result; the original eight-request report is preserved separately.
- **Virtual users, ramp-up, loops:** JMeter threads emulate users. Ramp-up spreads their start over 5 seconds. Each user sends 20 GET requests, paced 350 ms apart so all configured users overlap.
- **Response time, throughput, percentile, error rate:** latency is time per request; throughput is requests per second; 95th percentile is the time at or below which 95% of samples fall; error rate is failed samples divided by total samples.
- **JTL and Git:** a JTL stores each JMeter sample. A branch isolates work, commits record reviewable changes, and a pull request asks the lead to review before merging.
- **Likely viva question:** “Why are the error assertions HTML?” The pinned Flask app has no custom JSON error handler, and the live negative requests returned HTML.
- **Likely viva question:** “Which run was faster?” The 5-user run had lower mean latency (21.23 ms versus 22.82 ms); the 20-user run handled more requests per second (35.49 versus 9.56). Both had zero errors.
- **Likely viva question:** “Why add a timer?” Without pacing, the 20 fast requests per thread ended before the 5-second ramp-up completed. The corrected JTL files show 5 and 20 active threads, as required.
- **Demonstration order:** show the exact original commit, run the local app, execute the collection, show the captured ID and results, run the two JMeter configurations separately, then show the raw JTL files and calculated comparison.
