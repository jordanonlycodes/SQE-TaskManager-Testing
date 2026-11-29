# Supplementary defect screenshot index

Captured by project lead **Bilal Malik (24P-3061)** and supplied on testing/defect-evidence after the original core audit was integrated through PR #3 (main merge 4fc4659). Images were inspected at their supplied resolution and retained without editing, conversion or regeneration. Exact capture timestamps are not established by these images and are not backdated to the original run.

| Image | Caption / verified visible content | Provenance | Primary report |
|---|---|---|---|
| [BUG-001-edit-controls.png](BUG-001-edit-controls.png) | Complete “Edit task title:” browser prompt for Deadline Demonstration; no deadline editor. | Supplementary live browser observation | [BUG-001](../BUG-001.md) |
| [BUG-002-null-title.png](BUG-002-null-title.png) | TC-026: HTTP 500, HTML error and 0 → 0 collection counts. | Retrospective terminal display of preserved original execution evidence | [BUG-002](../BUG-002.md) |
| [BUG-003-numeric-deadline.png](BUG-003-numeric-deadline.png) | TC-027: numeric deadline annotation, HTTP 500 and 0 → 0 counts. | Retrospective terminal display of preserved original execution evidence | [BUG-003](../BUG-003.md) |
| [BUG-004-whitespace-title.png](BUG-004-whitespace-title.png) | TC-028: HTTP 201, whitespace title at id=1 and 0 → 1 counts. | Retrospective terminal display of preserved original execution evidence | [BUG-004](../BUG-004.md) |
| [BUG-005-deadline-clear.png](BUG-005-deadline-clear.png) | TC-029: id=2 retains 2026-12-01 in update response and saved GET. | Retrospective terminal display of preserved original execution evidence | [BUG-005](../BUG-005.md) |

All five images are readable at native resolution. The terminal background reduces contrast, so use the original text artifacts for precise reading, searching and byte-level comparison. BUG-002/003 show response errors, not server tracebacks; those remain in the linked original log. BUG-004's exact three spaces must be checked in the primary JSON, not counted from pixels. BUG-005's “Independent GET readback” is the saved original readback, not a new request.

**Primary records:** [original run](../../manual/sqe-task1.wTi4kV/), especially its [selected retry](../../manual/sqe-task1.wTi4kV/stt-retry-20261129-174942/), plus original status/body files, before/after snapshots and server logs linked from each defect report. The API screenshots explicitly say “Retrospective display of saved execution evidence”; their input/expected labels are later annotations, not original request payload captures. The optional BUG-001-create-controls.png is absent; existing original full-page UI screenshots remain linked from BUG-001.

These images supplement rather than replace the primary evidence. The historical [original artifact manifest](../../audit/original-artifacts.csv), [case index](../../audit/manual-case-index.csv), execution ledger, original screenshots and coverage reports remain unchanged. The original manual screenshot count remains 23; these five images are a separately indexed supplementary set.

No tests were rerun for documentation finalization. Counts remain 30 black-box cases (26 PASS, 4 FAIL, 86.67%), five passing white-box cases with 100% selected-function statement/branch coverage, and five defects. All existing [audit limitations](../../../docs/evidence-audit.md) and inferred-versus-explicit requirement distinctions remain in force.
