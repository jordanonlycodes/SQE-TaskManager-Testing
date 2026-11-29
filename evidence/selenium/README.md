# Selenium evidence index

For final reporting use [the final corrected report](runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json) and [execution log](runs/2026-11-29T15-56-36-121Z-716d75bb/execution.log): **TC-001–TC-003, 3 PASS, 0 FAIL, 0 BLOCKED, zero screenshot or cleanup failures**. This is one execution of three canonical cases. Earlier successful runs are not additional cases, and the blocked attempt is excluded from this pass-rate calculation. PR #2 is merged; coverage remains headless Chrome only.

## Preserved original execution

The files directly in this directory are the original execution evidence from commit `b66d11d`. They are retained byte-for-byte during the mandatory corrections. The original report and log are `test-report.json` and `execution.log`; the original per-case screenshots are `TC-001-pass.png`, `TC-002-pass.png`, and `TC-003-pass.png`. `preparation-browser-navigation-smoke.log` records the preparation smoke check. `diagnostics/` contains retained screenshots from an intermediate teardown diagnostic; see its README for context.

## Corrected executions

Every corrected run is stored in its own unique folder under [`runs/`](runs/). A run contains its own `test-report.json`, `execution.log`, and screenshots. The runner prints the directory and embeds its run ID/path in both the report and log. Existing run folders are never overwritten.

| Run ID | Run directory | Result | Notes |
| --- | --- | --- | --- |
| `2026-11-29T15-52-26-229Z-9c18f48c` | [`runs/2026-11-29T15-52-26-229Z-9c18f48c/`](runs/2026-11-29T15-52-26-229Z-9c18f48c/) | BLOCKED, 0/3 | Genuine first attempt; Chrome failed to start in the restricted process sandbox. `npm ci` also encountered registry DNS denial. No test was reported as PASS. |
| `2026-11-29T15-53-07-898Z-6d2f5013` | [`runs/2026-11-29T15-53-07-898Z-6d2f5013/`](runs/2026-11-29T15-53-07-898Z-6d2f5013/) | PASS, 3/3 | Unsandboxed execution after locked dependency install; all screenshots captured. |
| `2026-11-29T15-56-36-121Z-716d75bb` | [`runs/2026-11-29T15-56-36-121Z-716d75bb/`](runs/2026-11-29T15-56-36-121Z-716d75bb/) | PASS, 3/3 | Final execution after including complete formal definitions in the per-case reports; all screenshots captured. |

The runner can use a different evidence root with `TASK_MANAGER_EVIDENCE_DIR`; when configured, use the run path printed in the console and recorded in the report.
