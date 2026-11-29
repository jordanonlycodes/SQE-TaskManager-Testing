# Task 4: Selenium Web Automation

JavaScript/Selenium implementation of the formal black-box cases TC-001, TC-002, and TC-003 on the unchanged `BinaryNectar/task-manager` checkout. Each case starts a fresh Flask process with a unique temporary working directory, giving it an isolated SQLite database. The runner removes only IDs created by that case, verifies the original IDs remain, waits for the Flask process to close, and only then removes its temporary database directory.

## Prerequisites

- Node.js `^22.23.4`, `^24.22.1`, or `>=26.12.1` (these are the supported versions declared by Selenium WebDriver 4.54.0); npm is included with Node.js.
- Python 3.11 with the application requirements installed in a virtual environment.
- Chrome or Chromium that Selenium Manager can drive. The runner launches Chrome headlessly. Selenium Manager may need network access if it must download a compatible driver/browser.
- An unchanged checkout of `BinaryNectar/task-manager`, kept separate from this repository and pinned to commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0` for the verified run.

The app path defaults to `../app` relative to this repository. Override it with `TASK_MANAGER_APP_PATH`. The interpreter defaults to `.venv/Scripts/python.exe` on Windows or `.venv/bin/python` on POSIX inside the application checkout. Override with `TASK_MANAGER_PYTHON`; for example, on Arch Linux: `TASK_MANAGER_PYTHON=/path/to/task-manager/.venv311/bin/python npm test` (PowerShell: `$env:TASK_MANAGER_PYTHON = "C:\path\to\task-manager\.venv311\Scripts\python.exe"`). Use the actual interpreter path for the host OS.

## Install and run

From `tests/selenium`:

```powershell
npm ci
$env:TASK_MANAGER_APP_PATH = "C:\path\to\task-manager"
$env:TASK_MANAGER_PYTHON = "C:\path\to\task-manager\.venv\Scripts\python.exe"
npm test
```

The default server is `127.0.0.1:5000`. Set `TASK_MANAGER_TEST_PORT` to another free local port if needed. Every run creates a timestamp-and-random-ID directory under `evidence/selenium/runs/`; files are created exclusively and an existing run is never overwritten. Set `TASK_MANAGER_EVIDENCE_DIR` to choose a different evidence root; the runner still creates a unique `runs/<run-id>` subdirectory. The exact directory is printed at startup and included in the report and log.

## Case checks

| Test ID | Formal input/action | Checks |
| --- | --- | --- |
| TC-001 | `Bilal`, submit with Enter | Baseline UI/backend IDs and counts; no baseline Bilal; exactly one new ID; correct title/default deadline/incomplete backend fields; one matching UI row and unchecked checkbox; refresh persistence and no duplicate. |
| TC-002 | Empty string, click Add | Baseline UI/backend snapshots; bounded one-second polling of UI and API IDs/counts/rows; refresh; unchanged backend IDs/count and matching rendered list. No particular browser validation message is required. |
| TC-003 | Exactly three U+0020 spaces, click Add | Same checks as TC-002, and asserts the field held exactly three spaces before submission. |

The runner uses Selenium `Builder` to launch Chrome, `By` locators for the page elements, `Key.ENTER` for TC-001, and `driver.wait(...)` for readiness, state changes, and bounded observation. Node strict assertions compare the rendered task rows with the API records and formal expected results. Each case uses a separate temporary database. Cleanup deletes only IDs absent from that case's recorded baseline and verifies baseline IDs remain. Screenshots are attempted independently of functional verdicts: capture failures are recorded separately and do not convert a functional PASS into a failure. Test/assertion or server-cleanup failures do affect the overall command result.

## Evidence and results

The final corrected [report](../../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json) and [log](../../evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/execution.log) record **3/3 PASS**, zero blocked cases, and zero screenshot or cleanup failures. The preserved blocked attempt and earlier successful runs are separate historical executions, not extra formal cases.

The pre-correction run artifacts at the root of `evidence/selenium/` are retained byte-for-byte, along with the cleanup diagnostics. Each new execution writes `TC-*.png`, `execution.log`, and `test-report.json` into its unique run directory. See [the evidence index](../../evidence/selenium/README.md). The report measures the original app revision with `git rev-parse HEAD` for every run. It records browser/runtime versions, actual observations, per-case outcomes, screenshot status, server output, and cleanup status.

Chrome headless is the only browser configuration exercised. External jsDelivr styling/icons and other browser engines are not asserted. Native browser validation messages can vary by browser; only the specified no-task-created outcome is checked for TC-002/TC-003.
