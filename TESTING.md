# Ahmad's API and performance testing contribution

**Assignment:** SQE Assignment 3, Tasks 5 and 6.  
**Application:** [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager) at exact commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.  
**Prepared:** 29 November 2026 (Asia/Karachi).  
**Status:** API collection and both load configurations executed locally. Raw results are preserved under `evidence/`. GitHub publication remains pending.

## Scope and source review

The official assignment requires at least four API requests, one negative case, assertions, and Postman execution results. It also requires separate JMeter runs with 5 and 20 virtual users and a comparison of average response time, throughput, and error rate. This contribution covers those requirements with eight ordered API requests and one parameterized JMeter plan.

The pinned source defines GET/POST at `/tasks` and GET/PUT/DELETE at `/tasks/<int:task_id>`. Successful list and task responses are JSON. A task has numeric `id`, string `title`, nullable ISO-date `deadline`, and boolean `completed`. POST requires a title. An invalid deadline triggers HTTP 400. Missing tasks trigger HTTP 404. The source calls Flask `abort()` without custom error handlers, so default Flask errors should be HTML; this must still be confirmed in a real run.

PUT with `"deadline": null` cannot clear an existing deadline because `update_task` only assigns a deadline when its value is not `None`. This was reproduced against the running app; see `evidence/postman/deadline_clear_reproduction.json`.

## Phase 1: environment and setup

Environment used: Windows build 26200, x64; Intel Core i5-13420H, 12 logical CPUs, about 16 GB RAM; Python 3.11.9 in an isolated virtual environment; Flask 2.2.2; Werkzeug 2.2.2; SQLAlchemy 2.1.9; Java 27.0.1.1; Apache JMeter 5.6.3; Newman 6.2.3; Git 2.52.0.

Both repositories were cloned to separate directories. `git rev-parse HEAD` in the original clone returned the full commit above. The team repository [jordanonlycodes/SQE-TaskManager-Testing](https://github.com/jordanonlycodes/SQE-TaskManager-Testing) was empty on 29 November 2026. The connected account `p240756-prog` has pull but not push permission, so publishing a branch and opening a PR is pending.

Python 3.11.9 and the pinned requirements were installed. The sandbox blocked SQLAlchemy's compiled extension files, so only those extension files were disabled **inside the disposable virtual environment**, allowing SQLAlchemy's included pure-Python modules to load. The original repository files were not edited. `python app.py` started the app and live checks confirmed GET `/tasks` returned JSON and a missing task returned a 404 HTML response.

JMeter needed unrestricted local execution for Java's Windows preferences registry and a local non-GUI Log4j configuration. Initial unpaced runs completed, but their JTL files showed only 1 and 2 active threads at once because the fast requests finished during ramp-up. Those genuine first runs are retained under `evidence/jmeter/exploratory_unpaced/` and excluded from the final comparison. A 350 ms constant timer was then added to the shared plan, and both configurations were rerun. The local Log4j workaround is not part of the test plan and does not change its HTTP workload.

### Reproduce on Ahmad's machine

Use PowerShell in a location with network access and Python 3.11 installed:

```powershell
git clone https://github.com/BinaryNectar/task-manager.git original-task-manager
cd original-task-manager
git checkout 83d90a8b6bf970a93028e56f1dbe66926bbbeab0
git rev-parse HEAD
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python --version
python -m pip install -r requirements.txt
python app.py
```

Verify `http://127.0.0.1:5000/tasks` returns a JSON array. Keep this server terminal open during Postman execution. For performance testing, stop it, remove the **local** `tasks.db` while the server is stopped to fix an empty dataset, and restart using the same application without the debug reloader:

```powershell
Remove-Item -LiteralPath .\tasks.db -ErrorAction SilentlyContinue
python -c "from app import create_app; create_app().run(host='127.0.0.1', port=5000, debug=False, threaded=True)"
```

The expected empty dataset is `[]`. Do not run the repository's pytest suite concurrently: its fixture drops and recreates database tables.

## Phase 2: Postman API testing

Import `tests/postman/TaskManager_API_Testing_Collection.json` into Postman. The collection variable `base_url` defaults to `http://127.0.0.1:5000`; `task_id` is filled from the create response. Run the whole collection **in order**. The create request adds one temporary task; the delete request removes it.

| # | Request | Objective |
|---|---|---|
| 1 | GET /tasks | Check JSON array and structure of any existing tasks. |
| 2 | POST /tasks | Create a valid task, check fields, capture its ID. |
| 3 | GET /tasks/{id} | Read the captured task and check values. |
| 4 | PUT /tasks/{id} | Update title, deadline, and completion state. |
| 5 | DELETE /tasks/{id} | Check HTTP 204 and empty body. |
| 6 | GET /tasks/{id} | Confirm the deleted task returns 404. |
| 7 | POST /tasks without title | Check 400 and the missing-title error text. |
| 8 | POST /tasks with bad deadline | Check 400 and the date-format error text. |

Assertions check status, content type, response shape, and selected values. Error checks intentionally inspect HTML text instead of parsing JSON. Newman executed all eight requests and eight assertions with zero failures; see `evidence/postman/newman-results.json` and `newman-console.txt`.

With Newman installed, run from the team repository root after starting the app:

```powershell
newman run tests/postman/TaskManager_API_Testing_Collection.json --reporters cli,json --reporter-json-export evidence/postman/newman-results.json 2>&1 | Tee-Object evidence/postman/newman-console.txt
```

Keep the raw outputs. Review the exit code and failed assertions; investigate each failure before classifying it as an application defect.

## Phase 3: JMeter performance testing

The plan `tests/jmeter/TaskManager_Load_Test.jmx` targets only `http://127.0.0.1:5000/tasks` with HTTP GET and a response-code assertion for 200. The thread count is a command-line property. Ramp-up is 5 seconds, loops are 20 per user, and a 350 ms constant timer paces requests in both runs. The actual sample counts were 100 and 400; the JTL `allThreads` field reached 5 and 20 respectively.

After the empty database is established and the stable server is running, do not perform Postman writes or other tests during the load runs. In separate commands from the repository root, using the installed JMeter 5.6.3 `bin\jmeter.bat`:

```powershell
& $jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=5 -Jloops=20 -l evidence/jmeter/results_5_users.jtl -j evidence/jmeter/jmeter_5_users.log -e -o evidence/jmeter/report_5_users
& $jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=20 -Jloops=20 -l evidence/jmeter/results_20_users.jtl -j evidence/jmeter/jmeter_20_users.log -e -o evidence/jmeter/report_20_users
python tests/jmeter/summarize_jtl.py evidence/jmeter/results_5_users.jtl evidence/jmeter/results_20_users.jtl
```

Set `$jmeter` to the full path of JMeter's `bin\jmeter.bat`. Each report directory must not exist before its run. The JTL files are raw per-request results. The helper calculates sample count, average/minimum/maximum latency, nearest-rank 95th percentile, throughput over the observed sample window, and error percentage. JMeter's dashboard throughput may differ slightly because of its interval convention.

| Metric | 5 users | 20 users |
|---|---:|---:|
| Actual samples | 100 | 400 |
| Average response time | 21.23 ms | 22.82 ms |
| Minimum / maximum | 6 / 248 ms | 9 / 140 ms |
| 95th percentile | 31 ms | 38 ms |
| Throughput | 9.56 requests/s | 35.49 requests/s |
| Errors / error rate | 0 / 0.00% | 0 / 0.00% |

The 20-user run delivered about 3.7 times the measured throughput while mean latency rose 1.59 ms and p95 rose 7 ms. The 248 ms maximum in the 5-user run occurred on its first sample, consistent with a startup effect. Both runs had zero errors and reached the requested active thread counts. These are two single local runs of a small empty-list response, not a capacity claim.

## Phase 4: evidence and findings

The Newman JSON and console log, both raw JTL files, both JMeter logs, and both generated HTML dashboards (as ZIP archives) are preserved. `evidence/jmeter/performance_comparison.md` records the computed comparison. No screenshots were needed because the raw reports and dashboards show actual execution.

**Verified behavior:** all eight collection requests matched their assertions; all 500 JMeter samples returned HTTP 200; the database contained `[]` before and after load testing.  
**Confirmed defect:** PUT with `"deadline": null` returns 200 but retains the previous deadline. The reproduction record includes create, update, and cleanup responses. The original application was not changed.

## Phase 5: GitHub collaboration

The team remote is currently empty and this connection cannot push. Local commits are prepared on `testing/api-performance`, but a PR needs a remote `main` and write permission. Once Bilal establishes `main` and grants Ahmad write access, transplant these commits or copy the contribution onto a branch based on `main`, push `testing/api-performance`, and open a PR. Request Bilal Malik's review if his GitHub login is known and permissions allow it. Do not merge your own PR.

## Ahmad's Presentation & Viva Notes

- **API:** an interface used by the UI or tests to send HTTP requests and receive responses. GET reads, POST creates, PUT updates, and DELETE removes.
- **Status codes and assertions:** a code such as 201 or 404 describes the response outcome. An assertion automatically compares the actual result with an expected result.
- **CRUD and negative testing:** the first five requests cover create, read, update, and delete. The last three check missing or invalid data and a deleted ID.
- **Collection variables:** `base_url` avoids repeating the host. `task_id` is captured from POST so tests do not rely on a fixed database ID.
- **Newman:** Postman's command-line runner, used here for eight executed requests and a saved machine-readable report.
- **Virtual users, ramp-up, loops:** JMeter threads emulate users. Ramp-up spreads their start over 5 seconds. Each user sends 20 GET requests, paced 350 ms apart so all configured users overlap.
- **Response time, throughput, percentile, error rate:** latency is time per request; throughput is requests per second; 95th percentile is the time at or below which 95% of samples fall; error rate is failed samples divided by total samples.
- **JTL and Git:** a JTL stores each JMeter sample. A branch isolates work, commits record reviewable changes, and a pull request asks the lead to review before merging.
- **Likely viva question:** “Why are the error assertions HTML?” The pinned Flask app has no custom JSON error handler, and the live negative requests returned HTML.
- **Likely viva question:** “Which run was faster?” The 5-user run had lower mean latency (21.23 ms versus 22.82 ms); the 20-user run handled more requests per second (35.49 versus 9.56). Both had zero errors.
- **Likely viva question:** “Why add a timer?” Without pacing, the 20 fast requests per thread ended before the 5-second ramp-up completed. The corrected JTL files show 5 and 20 active threads, as required.
- **Demonstration order:** show the exact original commit, run the local app, execute the collection, show the captured ID and results, run the two JMeter configurations separately, then show the raw JTL files and calculated comparison.
