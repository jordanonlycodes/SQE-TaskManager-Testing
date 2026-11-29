# Test environment, execution provenance and isolation

| Item | Verified record / scope |
|---|---|
| Application revision | 83d90a8b6bf970a93028e56f1dbe66926bbbeab0; local HEAD and tracked-source integrity verified |
| Upstream | https://github.com/BinaryNectar/task-manager |
| Integrated branch | main; original core execution originated on testing/core |
| OS | Arch Linux; recorded kernel 7.3.4-arch1-2, x86_64 |
| Python | 3.11.18; /home/jordan/Desktop/SQE/task-manager/.venv311 |
| Environment creator | uv 0.13.9 in .venv311/pyvenv.cfg; pip module absent, verified |
| Flask / Werkzeug | 2.2.2 / 2.2.2 in manual environment record |
| SQLAlchemy / SQLite | 2.1.9 / 3.53.1 in manual environment record |
| White-box tools | pytest 7.3.1, coverage.py 7.17.5; text/JSON records agree |
| Browser | Chromium-style screenshots; exact product/version not recorded |
| URL | http://127.0.0.1:5000/; API /tasks |
| Operator | Bilal Malik (24P-3061) |
| Team | Fatima Khan, Ahmad Ali Shah; roll numbers not supplied |
| Black-box result | 26 PASS, 4 FAIL of 30, 86.67%; see per-case provenance limits |
| White-box result | Original five PASS in 0.41 s; separate guarded-fixture verification five PASS in 0.49 s |

The [manual environment record](../evidence/manual/sqe-task1.wTi4kV/environment.txt), [manual summary](../tests/manual/execution-summary.md) and [white-box index](../evidence/whitebox/README.md) are the evidence sources. Date: 2026-11-29; manual header times are converted to Asia/Karachi when summarized. XML/coverage timestamps have no encoded offset; do not claim one.

## Python 3.14 setup issue (not an application defect)

The original .venv/pyvenv.cfg records Python **3.14.10**. The lead reports a compatibility issue using that environment with the project’s older dependency stack; no retained traceback/installation transcript identifies the precise failing dependency or exception. The successful workaround uses the existing uv-created Python **3.11.18** .venv311. Saved manual and pytest records demonstrate successful execution there. Do not classify the reported setup incompatibility as BUG-001–BUG-005 or assert a root cause unsupported by logs. No need to reproduce the broken environment.

Activate the existing environment, then inspect packages with uv rather than `python -m pip`, because this uv environment has no pip module:

```bash
source /home/jordan/Desktop/SQE/task-manager/.venv311/bin/activate
uv pip show --python "$VIRTUAL_ENV/bin/python" Flask Werkzeug SQLAlchemy pytest coverage
```

No dependency installation or virtual-environment change was needed for this audit. App dependencies remain upstream-owned. Frontend Bootstrap/icons load from jsDelivr; screenshots show styling loaded, but offline/CDN failure behavior is not tested.

## Database isolation

Application database.py uses plain SQLAlchemy `sqlite:///tasks.db`, relative to the **server process working directory**, not Flask’s instance directory. routes.py initializes tables during import. Starting via absolute app path from /tmp isolates manual data while preserving static-file resolution. Main run used `/tmp/sqe-task1.wTi4kV/tasks.db`; restart case used `/tmp/sqe-task1.wTi4kV/TC-025/tasks.db` before and after stop/restart. These files remain local and uncommitted. A server restart preserves disk data; browser refresh only issues new requests.

The upstream pytest autouse fixture drops/recreates tables; never run it from a working directory containing original or manual evidence data. The testing repository’s revised white-box fixture uses a **separate absolute test-owned engine**, explicit SQE_WB_TMPDIR marker and resolved-path checks before every drop/create. [White-box instructions](../tests/whitebox/README.md) require a fresh designated temporary directory. Original unguarded test source is archived for provenance, not reuse.

## Integrity and scope

Original checkout status remains the preexisting untracked tasks.db and __pycache__/; no tracked source changes. Hash checks around the safety verification include original tracked files, the original database and both manual databases. Existing source is pinned, not fixed. [The evidence audit](evidence-audit.md) records 770 original evidence files and all verification limits.

PRs #1–#4 are now merged with original evidence and contributor histories preserved. The core audit and this integration audit did not rerun partner tests. The final PDF remains deferred. No handout was found in inspected SQE/project files; assignment compliance uses the lead's supplied task requirements. No missing student roll numbers are invented.

## Integrated partner environments

The manual/WB environment table above describes Bilal's Arch/Python 3.11.18 run. Fatima's final Selenium report records Python 3.11.9, Node 26.13.1 and headless Chrome 158.0.8127.88; Ahmad's API/JMeter records describe Windows/Python 3.11.9, Newman 6.2.3 and JMeter 5.6.3. These are separate execution environments, not one shared run. Use the override paths in [Selenium setup](../tests/selenium/README.md) and the guarded disposable-database helper in [API/performance setup](../TESTING.md). The [integration audit](final-integration-audit.md) identifies final evidence paths and retained environment/cleanup limitations.
