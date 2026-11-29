# Final assignment report

The submission PDF is [SQE_Assignment_3_Final_Report.pdf](SQE_Assignment_3_Final_Report.pdf): **48 A4 pages**, including two landscape traceability pages, 15 numbered figures and 39 numbered tables. It is self-contained; internet access is needed only to follow external evidence links.

The editable source is [SQE_Assignment_3_Final_Report.typ](SQE_Assignment_3_Final_Report.typ), with [style.typ](style.typ), [generated tables](generated/) and [local assets](assets/). Typst was selected for reliable automatic contents, page numbering, embedded fonts, vector diagrams and repeating table headers. It is plain-text editable source, not a DOCX file. No university logo, signature or unverified instructor/section was added.

See [the verification record](REPORT_VERIFICATION.md), [submission checklist](SUBMISSION_CHECKLIST.md), [unaltered-asset provenance](asset-provenance.json) and [dashboard-render provenance](dashboard-render-provenance.json).

## Source baseline and evidence boundaries

The report uses integrated commit `b11a776570d5f80af8cd9613484c3a5d5551bb7a`, which merged PR #5. PRs #1–#5 were verified merged. The original application is pinned at `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. [The integration audit](../docs/final-integration-audit.md) supplies the artifact handoff; its earlier roll-number and deferred-report statements are historical. The project lead supplied all three roll numbers for this report.

All report-generation changes are confined to `report/`. No application source, canonical test result or original evidence was altered. No testing suite was rerun. The report preserves the distinctions between documented and inferred requirements, original and corrected executions, blocked/safety runs, and selected-function versus whole-file coverage.

The five defect images, three corrected Selenium images and CFG are copied byte-for-byte. Charts and architecture/lifecycle illustrations are newly drawn from recorded values or source. The dashboard image is a later rendering of an existing archived HTML report, explicitly labeled as such. Raw evidence remains in its established directories; it is not bulk-copied here.

## Rebuild the PDF from the editable source

Run from the repository root. Use a report-only temporary environment; do not change the application environment. The tested render environment was Arch Linux and Python 3.11.18, with Noto Sans and DejaVu Sans Mono installed. The Python binding `typst==0.15.2` embeds compiler 0.15.1. Direct dependency versions are pinned in [requirements-report.txt](requirements-report.txt).

```bash
REPORT_ENV="$(mktemp -d /tmp/sqe-report-build.XXXXXX)"
uv venv --python 3.11 "$REPORT_ENV"
uv pip install --python "$REPORT_ENV/bin/python" -r report/requirements-report.txt
fc-match 'Noto Sans'
fc-match 'DejaVu Sans Mono'
"$REPORT_ENV/bin/python" - <<'PY'
from pathlib import Path
import typst
root = Path.cwd()
typst.compile(
    str(root / 'report/SQE_Assignment_3_Final_Report.typ'),
    output=str(root / 'report/SQE_Assignment_3_Final_Report.pdf'),
    root=str(root),
)
PY
PYTHONDONTWRITEBYTECODE=1 "$REPORT_ENV/bin/python" report/verify_report.py
```

This compile-only route needs the committed `report/` source, includes and assets; it does not need a running application or access to the original application's database. The verification script additionally reads canonical artifacts from the repository and historical Git objects. Use a normal clone with the retained history. Font versions and renderer versions can affect pagination; recheck layout after changing them.

For full regeneration of imported tables, source excerpt, unaltered copies and analytical figures:

```bash
"$REPORT_ENV/bin/python" report/build_report.py
```

Full regeneration reads the existing canonical repository artifacts and runs only `git show 83d90a8:services.py` in the sibling `../task-manager` checkout. It does not import or execute application code. Keep that checkout at the recorded upstream source. Edit the main `.typ` for narrative changes; `generated/*.typ` is replaced by this builder. The archived-dashboard PNG is retained as a local asset and is not silently recaptured during a build. Chart metadata or PDF serialization may change a file hash on regeneration; verify content/layout and update the verification record if publishing a regenerated PDF.

## Read-only checks and visual inspection

```bash
PYTHONDONTWRITEBYTECODE=1 python scripts/audit_core_evidence.py
PYTHONDONTWRITEBYTECODE=1 "$REPORT_ENV/bin/python" report/verify_report.py
pdfinfo report/SQE_Assignment_3_Final_Report.pdf
pdffonts report/SQE_Assignment_3_Final_Report.pdf
pdftotext -layout report/SQE_Assignment_3_Final_Report.pdf /tmp/sqe-report-text.txt
QA_DIR="$(mktemp -d /tmp/sqe-report-pages.XXXXXX)"
pdftoppm -scale-to 1600 -png report/SQE_Assignment_3_Final_Report.pdf "$QA_DIR/page"
git diff --check
```

Inspect **every** rendered page, including screenshots at enlarged view, table boundaries, captions, page numbers and contents targets. Automated text-bounds checks cannot replace visual review. The report verifier validates the current 48-page layout; an intentional layout change requires a fresh review and updated expectations.

## Reproduce the optional archived-dashboard view

This opens saved local HTML only. It neither starts Task Manager nor runs JMeter. Keep any new image in the temporary directory until it is deliberately reviewed; do not replace original evidence.

```bash
DASHBOARD_DIR="$(mktemp -d /tmp/sqe-dashboard-view.XXXXXX)"
unzip -q evidence/jmeter/report_20_users.zip -d "$DASHBOARD_DIR"
chromium --headless --disable-gpu --allow-file-access-from-files \
  --hide-scrollbars --user-data-dir="$DASHBOARD_DIR/chrome-profile" \
  --window-size=1600,1300 --virtual-time-budget=4000 \
  --screenshot="$DASHBOARD_DIR/dashboard.png" \
  "file://$DASHBOARD_DIR/report_20_users/index.html"
```

The recorded report-generation capture additionally required `--no-sandbox` in its disposable rendering environment. This is a browser-rendering detail, not an application execution. The exact provenance and hashes are in [dashboard-render-provenance.json](dashboard-render-provenance.json). Archive statistics use an interpolated percentile; the report's main performance comparison uses independently calculated nearest-rank p95.

## Submission files

Submit **SQE_Assignment_3_Final_Report.pdf** as the report. If editable source is requested, provide the complete `report/` directory (main source, style, generated includes, assets, builder and instructions), not the `.typ` file alone. Supply the repository URL/archive only as required by the course. Do not include temporary environments, application databases, browser profiles or rendered QA page images. The project lead must review the PDF, review/merge the report PR, and perform the actual university submission.
