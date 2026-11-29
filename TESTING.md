# Task Manager API and Performance Testing

**Assignment:** SQE Assignment 3, Tasks 5 and 6.  
**Application:** [BinaryNectar/task-manager](https://github.com/BinaryNectar/task-manager) at exact commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.  
**Prepared:** 29 November 2026 (Asia/Karachi).  
**Status:** API collection and both load configurations executed locally. Raw results are preserved under `evidence/`. GitHub publication remains pending.

## Scope and source review

The official assignment requires at least four API requests, one negative case, assertions, and Postman execution results. It also requires separate JMeter runs with 5 and 20 virtual users and a comparison of average response time, throughput, and error rate. This contribution covers those requirements with eight ordered API requests and one parameterized JMeter plan.

The pinned source defines GET/POST at `/tasks` and GET/PUT/DELETE at `/tasks/<int:task_id>`. Successful list and task responses are JSON. A task has numeric `id`, string `title`, nullable ISO-date `deadline`, and boolean `completed`. POST requires a title. An invalid deadline triggers HTTP 400. Missing tasks trigger HTTP 404. The live negative requests confirmed that Flask returns HTML error pages.

PUT with `"deadline": null` returned HTTP 200 but retained the existing deadline. The source explains why: `update_task` assigns a deadline only when its value is not `None`. This is a reproduced behavior and a **potential defect** if callers are expected to be able to clear an optional deadline; that expectation is not explicit in the API contract. See `evidence/postman/deadline_clear_reproduction.json`.

## Phase 1: environment and setup

Environment used: Windows build 26200, x64; Intel Core i5-13420H, 12 logical CPUs, about 16 GB RAM; Python 3.11.9 in an isolated virtual environment; Flask 2.2.2; Werkzeug 2.2.2; SQLAlchemy 2.1.9; Java 27.0.1.1; Apache JMeter 5.6.3; Newman 6.2.3; Git 2.52.0.

Both repositories were cloned to separate directories. `git rev-parse HEAD` in the original clone returned the full commit above. Ahmad's correct GitHub username is `ahmadalishah0212`. The team's `main` branch was subsequently published at `520e32d0cc7ef5a64611d6c9aa7ddfdd08fc0afe`, fetched as `origin/main`, and integrated into `testing/api-performance` while retaining all seven original testing commits. A push dry run authenticated as Ahmad's account but GitHub denied write access with HTTP 403. The ChatGPT GitHub integration is connected to someone else and was not used to publish.

Python 3.11.9 and the pinned requirements were installed. The sandbox blocked SQLAlchemy's compiled extension files, so only those extension files were disabled **inside the disposable virtual environment**, allowing SQLAlchemy's included pure-Python modules to load. The original repository files were not edited. `python app.py` started the app and live checks confirmed GET `/tasks` returned JSON and a missing task returned a 404 HTML response.

JMeter needed unrestricted local execution for Java's Windows preferences registry and a local non-GUI Log4j configuration. Initial unpaced runs completed, but their JTL files showed only 1 and 2 active threads at once because the fast requests finished during ramp-up. Those genuine first runs are retained under `evidence/jmeter/exploratory_unpaced/` and excluded from the final comparison. A 350 ms constant timer was then added to the shared plan, and both configurations were rerun. The local Log4j workaround is not part of the test plan and does not change its HTTP workload.

### Start the original application on Windows

Use PowerShell in a location with network access and Python 3.11 installed. Keep the application and testing repository in separate folders:

```powershell
git clone https://github.com/BinaryNectar/task-manager.git original-task-manager
cd original-task-manager
git checkout 83d90a8b6bf970a93028e56f1dbe66926bbbeab0
git rev-parse HEAD
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe --version
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe app.py
```

Verify `http://127.0.0.1:5000/tasks` returns a JSON array. Keep this server terminal open during Postman execution. For performance testing, stop it, remove the **local** `tasks.db` while the server is stopped to fix an empty dataset, and restart using the same application without the debug reloader:

```powershell
Remove-Item -LiteralPath .\tasks.db -ErrorAction SilentlyContinue
.\.venv\Scripts\python.exe -c "from app import create_app; create_app().run(host='127.0.0.1', port=5000, debug=False, threaded=True)"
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

Install Newman once with `npm install -g newman`. After starting the app, run from the testing repository root. Use a fresh `rerun/postman` folder so the saved assignment evidence is not overwritten:

```powershell
New-Item -ItemType Directory -Path .\rerun\postman -Force | Out-Null
newman run tests/postman/TaskManager_API_Testing_Collection.json --reporters cli,json --reporter-json-export rerun/postman/newman-results.json 2>&1 | Tee-Object rerun/postman/newman-console.txt
```

Keep the raw outputs. Review the exit code and failed assertions; investigate each failure before classifying it as an application defect.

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
| Throughput | 9.56 requests/s | 35.49 requests/s |
| Errors / error rate | 0 / 0.00% | 0 / 0.00% |
| Observed sample window | 10.456 s | 11.270 s |

The 20-user run delivered about 3.7 times the measured throughput while mean latency rose 1.59 ms and p95 rose 7 ms. The 248 ms maximum in the 5-user run occurred on its first sample, consistent with a startup effect. Both runs had zero errors and reached the requested active thread counts. These are two single local runs of a small empty-list response, not a capacity claim.

## Phase 4: evidence and findings

The Newman JSON and console log, both raw JTL files, both JMeter logs, and both generated HTML dashboards (as ZIP archives) are preserved. `evidence/jmeter/performance_comparison.md` records the computed comparison. No screenshots were needed because the raw reports and dashboards show actual execution.

**Verified behavior:** all eight collection requests matched their assertions; all 500 JMeter samples returned HTTP 200; the database contained `[]` before and after load testing.  
**Potential defect:** PUT with `"deadline": null` returns 200 but retains the previous deadline. The behavior is reproduced and recorded, while the expected ability to clear a deadline needs confirmation from the project team. The record includes create, update, and cleanup responses. The original application was not changed.

## Phase 5: GitHub collaboration

The team remote now has `main` at `520e32d0cc7ef5a64611d6c9aa7ddfdd08fc0afe`. The local `testing/api-performance` branch includes that commit as an ancestor and retains the original seven testing commits. A Git push dry run reached GitHub using `ahmadalishah0212`, but GitHub returned HTTP 403 because this account still lacks write access to the team repository. The owner must invite that username as a collaborator with write access, and Ahmad must accept the invitation. After access is granted, fetch `origin/main` again, review any new teammate changes, push this branch, open a PR targeting `main`, and request Bilal Malik's review if his GitHub login is known. Do not merge your own PR.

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
