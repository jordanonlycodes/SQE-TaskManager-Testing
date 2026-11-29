# Task 4: Selenium Web Automation

JavaScript/Selenium automation for the three formal cases TC-001, TC-002, and TC-003. Each case starts a fresh copy of the unchanged Flask application with its working directory in a unique temporary folder. The app's existing relative `sqlite:///tasks.db` URL therefore creates an isolated database for that case; only that generated temporary directory is removed after the case. No application data is touched.

## Prerequisites

- Node.js and npm
- Python 3.11 (or a compatible Python 3 interpreter) and the application's requirements installed in a virtual environment
- Chrome or Chromium compatible with Selenium Manager
- A checkout of the unchanged BinaryNectar `task-manager` application

The application checkout is intentionally kept separate from this team repository. Set `TASK_MANAGER_APP_PATH` to that checkout. By default, the runner uses `.venv/Scripts/python.exe` on Windows or `.venv/bin/python` on POSIX inside the app checkout. Set `TASK_MANAGER_PYTHON` to override it.

## Install and run

From `tests/selenium`:

```powershell
npm ci
$env:TASK_MANAGER_APP_PATH = "C:\path\to\task-manager"
npm test
```

The runner binds the isolated test server to `127.0.0.1:5000`, matching the assignment URL. It checks server readiness through `/tasks`, launches headless Chrome, runs the cases sequentially, saves a screenshot for each case, writes a JSON report and a readable execution log, then shuts down the app and removes only its own temporary database directory. If port 5000 is already occupied, stop the unrelated process or set `TASK_MANAGER_TEST_PORT` to a free port.

## Cases and checks

| Test ID | Input | Type | Main assertions |
| --- | --- | --- | --- |
| TC-001 | `Bilal` | Positive | Exactly one matching `.task-title` appears after Enter; its `chk-{task.id}` checkbox is not selected. |
| TC-002 | Empty string | Negative | Capture the initial count, click Add, and assert the rendered task count stays unchanged during a bounded observation period. No specific browser validation message is required. |
| TC-003 | Exactly three spaces | Negative | Verify the field holds exactly three spaces, click Add, and assert the rendered task count stays unchanged during a bounded observation period. |

The runner uses Selenium's `Builder` to launch Chrome, `By` locators for the requested selectors, `Key.ENTER` for TC-001, `WebDriverWait` through `driver.wait(...)` for page readiness, task appearance, and bounded negative observations, and Node's strict assertions for expected results. A run fails with a non-zero exit code if any case fails.

## Results and known limitations

Execution logs, screenshots, and the JSON report are written to `../../evidence/selenium/`. These are genuine outputs of each local run. Browser version, timestamps, actual observations, and PASS/FAIL outcomes are recorded in the report. The app references Bootstrap assets from jsDelivr; these cases verify task behavior and do not assert external styling or icons. Selenium Manager needs either a compatible browser installed or network access to download Chrome for Testing and its driver. Chrome headless mode was exercised; other browser engines were not covered.
