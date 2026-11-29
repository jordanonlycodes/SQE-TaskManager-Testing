# Test environment and inspection baseline

| Item | Baseline / provenance |
|---|---|
| Inspection date | 2026-11-29, Asia/Karachi |
| Testing repository | ~/Desktop/SQE/SQE-TaskManager-Testing |
| Testing branch | testing/core (verified) |
| Upstream origin | https://github.com/BinaryNectar/task-manager.git (local origin verified) |
| Application checkout | ~/Desktop/SQE/task-manager |
| Selected revision | 83d90a8b6bf970a93028e56f1dbe66926bbbeab0 (HEAD verified; commit subject Update README.md) |
| Operating system | Arch Linux (provided by lead; record actual version at execution) |
| Python | 3.11.18 (existing .venv311 interpreter version verified without importing application) |
| Flask / Werkzeug | 2.2.2 pinned in upstream requirements.txt; Flask 2.2.2 also provided by lead. Record installed versions when executing. |
| SQLAlchemy / SQLite | SQLAlchemy >=2.0,<3.0 declared; SQLite driver version and installed SQLAlchemy version to be recorded during execution |
| Frontend | HTML/CSS/JavaScript, Bootstrap and icons loaded from jsDelivr; record browser/version and any CDN loading problems |
| URL | http://127.0.0.1:5000/; API /tasks |
| State | Design complete; formal testing pending; all cases Not Run / Not Executed |

Only read-only repository/source inspection and documentation consistency checks were performed. No app imports, startup, HTTP calls, pytest, Selenium, white-box or formal manual tests were executed. The original checkout had untracked tasks.db and __pycache__/ before this task; they were not read for test results, altered or added to this repository.

## Isolation and startup rationale

In database.py the SQLAlchemy engine uses `sqlite:///tasks.db`, relative to the **process working directory**. routes.py calls init_db() during import. Importing app/routes is therefore not a harmless environment check: it can create tables. Start from a fresh directory under /tmp and launch the original app by absolute path; Python still finds its adjacent modules, while tasks.db is created in the isolated working directory. Flask resolves static files against the original app root. No source edit, copied application, environment variable database override or Flask instance-path assumption is needed.

Use the foreground Flask CLI with `--no-reload --no-debugger` and debug disabled, as provided in the [execution guide](../tests/manual/execution-guide.md). It avoids the app.py debug reloader and makes stop/restart reproducible. Restart with the same working directory; starting from another directory would select another database. /tmp persists across a server restart but is not a durable evidence archive across OS cleanup/reboot; retain request/screenshot evidence in the testing repository’s run folder.

The upstream test_routes.py autouse fixture calls drop_all/create_all. **Do not run upstream pytest against any working directory/database containing manual evidence data.** No pytest execution is part of this task. Coordinate exclusive use of port 5000 and one tester per isolated database. Do not stop unrelated processes without checking ownership.

## Handout and team integration

No assignment handout was found among files in the testing repository or the inspected SQE parent/application directories. The supplied Task 1 instructions are the available assignment baseline; external rubric compliance and any additional university deliverables cannot be verified without the handout. No additional deliverable is claimed missing from an unseen rubric.

The inspected team repository initially contained only a one-line root README, .gitignore and directory placeholders. Partner-owned tests/selenium, tests/postman, tests/jmeter, tests/whitebox and corresponding evidence directories remain untouched. This documentation includes all requested Task 1 paths; execution evidence/results, automation by partners, later white-box work and the consolidated submission report remain pending by design.

## Documentation verification (not formal execution)

Verified 30 unique IDs (TC-001–TC-030), technique totals 7/6/4/6/2/5, required case fields, fixed payloads/status expectations, valid requirement/scenario references and the case-level traceability index. The design Markdown, design CSV and results ledger agree; all actual results remain Not Executed and all execution statuses Not Run. Both CSVs parse with 30 complete data records, including correctly quoted multiline steps. All local Markdown links resolve and execution-guide Bash blocks pass syntax parsing only. Source and request commands were not executed by these checks. Git whitespace checks and the documentation-only change review are part of the pre-commit review.
