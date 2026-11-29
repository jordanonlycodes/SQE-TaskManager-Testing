# White-box execution and safety

Read the [analysis, CFG and results](../../docs/white-box-testing.md). Five formal cases WB-001–WB-005 target TaskService.update_task. The original run reports **5 passed in 0.41 s**. The separate fixture-safety verification reports **5 passed in 0.49 s**. Do not sum these as ten designed cases. [Original evidence index](../../evidence/whitebox/README.md) preserves their distinction.

## Reproduce in a fresh temporary database

Run in Bash. The uv-created .venv311 has no pip module; use uv for package inspection. Do not run the archived original fixture or upstream test_routes.py against manual data.

```bash
source /home/jordan/Desktop/SQE/task-manager/.venv311/bin/activate
export APP=/home/jordan/Desktop/SQE/task-manager
export REPO=/home/jordan/Desktop/SQE/SQE-TaskManager-Testing
uv pip show --python "$VIRTUAL_ENV/bin/python" pytest coverage Flask Werkzeug SQLAlchemy
git -C "$APP" rev-parse HEAD
export SQE_WB_TMPDIR=$(mktemp -d /tmp/sqe-whitebox-XXXXXX)
printf 'SQE-WB-ISOLATED-DATABASE\n' > "$SQE_WB_TMPDIR/.sqe-whitebox-isolation"
export PYTHONPATH="$APP"
export PYTHONDONTWRITEBYTECODE=1
export COVERAGE_FILE="$SQE_WB_TMPDIR/.coverage"
export WB_EVIDENCE="$REPO/evidence/whitebox/run-$(basename "$SQE_WB_TMPDIR")"
mkdir "$WB_EVIDENCE"
cd "$SQE_WB_TMPDIR"
printf 'database=%s/tasks.db\n' "$SQE_WB_TMPDIR" > "$WB_EVIDENCE/environment.txt"
python --version >> "$WB_EVIDENCE/environment.txt"
git -C "$APP" rev-parse HEAD >> "$WB_EVIDENCE/environment.txt"
set -o pipefail
python -m coverage run --branch --source=services -m pytest -v -p no:cacheprovider \
  "$REPO/tests/whitebox/test_update_task.py" \
  --junitxml="$WB_EVIDENCE/pytest-results.xml" 2>&1 | tee "$WB_EVIDENCE/pytest-results.txt"
```

Require the pinned full commit and pytest exit code 0 before reporting results. Inspect the final five case verdicts. If pytest fails, preserve the output and record the actual failure; do not replace original evidence. Then:

```bash
python -m coverage report -m | tee "$WB_EVIDENCE/coverage-summary.txt"
python -m coverage json -o "$WB_EVIDENCE/coverage.json"
python -m coverage html -d "$WB_EVIDENCE/coverage-html"
python - "$WB_EVIDENCE/coverage.json" <<'PYCODE'
import json,sys
x=next(iter(json.load(open(sys.argv[1]))['files'].values()))
f=x['functions']['TaskService.update_task']
print('Function:', f['summary'])
print('Executed branches:', f['executed_branches'])
print('Missing branches:', f['missing_branches'])
print('Entire file:', x['summary'])
PYCODE
```

Open the generated HTML index manually. Expected selected-function totals are 14/14 statements and 8/8 branch outcomes; file totals are 25/52 statements and 8/12 outcomes, combined 52% rounded. These are comparison values, never prefilled actual results for a new run.

## Guard verification and boundaries

Without SQE_WB_TMPDIR or its marker the fixture must fail at setup before destructive table calls. Directing it to the application directory or an outside/symlinked database must also fail. The audit’s [guard-checks.txt](../../evidence/whitebox/safety-verification/guard-checks.txt) records six actual rejection checks; [the guard check script](check_isolation.py) reruns them after the five-case run:

```bash
export TEST_FILE="$REPO/tests/whitebox/test_update_task.py"
export APP_DIR="$APP"
python "$REPO/tests/whitebox/check_isolation.py" | tee "$WB_EVIDENCE/guard-checks.txt"
```

The script validates the designated directory before manipulating its marker or test-owned tasks.db, removes only a symlink it creates for the negative check, and performs no table operations. Run only against the fresh disposable directory created above. Keep .coverage and tasks.db outside Git; keep the report assets needed to view HTML, but omit coverage’s status.json rebuild cache. Preserve existing evidence directories; new runs get unique names. No original source edits, manual-data reuse or partner files are needed.
