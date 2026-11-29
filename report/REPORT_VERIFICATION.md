# Final report verification record

Verification date: **29 November 2026**. Disposition: **READY FOR PROJECT-LEAD REVIEW AND SUBMISSION PREPARATION**. This record concerns the report artifact, not a new application test execution or an academic grade.

## Published artifact

- PDF: [SQE_Assignment_3_Final_Report.pdf](SQE_Assignment_3_Final_Report.pdf).
- Editable source: [SQE_Assignment_3_Final_Report.typ](SQE_Assignment_3_Final_Report.typ), with local style, generated includes and assets.
- Integrated source baseline: `b11a776570d5f80af8cd9613484c3a5d5551bb7a`; PR #5 verified MERGED through authenticated GitHub CLI. Local main was synchronized by fast-forward only before creating `docs/final-report`.
- Evaluated application: `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.
- PDF: **48 pages; 6,875,377 bytes** (approximately 6.56 MiB); PDF 1.7, tagged, unencrypted, no JavaScript.
- PDF SHA-256: `eb31951e57bd21c3beb54b58e027ec0f462f0c31c7643b7028e38574ff6451a6`.
- Layout: A4; 46 portrait and two landscape pages; 15 figures; 39 tables; 77 outline entries; 258 clickable link annotations.

## Checks performed and outcomes

| Check | Actual outcome |
|---|---|
| Assignment and academic information | All eight supplied tasks mapped in Appendix D. Cover matches the lead's supplied institution, department, names, roll numbers and date. No instructor or section invented. No original assignment handout was found; that limitation is disclosed. |
| Canonical black-box design | All 30 unique IDs represented in both design and execution sections. EP/BVA/DTT/STT/SBT/EG counts are 7/6/4/6/2/5. All canonical expected outcomes are imported unchanged. |
| Manual execution | CSV reconciled to 26 PASS, 4 FAIL, no pending; 26/30 = 86.67%. Actual-result narratives match the CSV verbatim after PDF layout whitespace and soft-hyphen normalization. TC-026–TC-029 remain failures. |
| Core raw evidence | Read-only `scripts/audit_core_evidence.py` passed: 176 complete HTTP captures, 23 recomputed comparisons, 23 original screenshots; all 770 local manifest entries and 768 committed evidence blobs match. The two excluded local HTML rebuild-control files remain uncommitted. |
| White-box | Original pytest/XML, coverage JSON, source excerpt and CFG agree: five passing cases; 13 nodes, 16 edges, four decisions, complexity five; five independent paths among nine feasible explicit paths. Selected function 14/14 statements and 8/8 outcomes; whole-module 25/52 statements and 8/12 outcomes shown separately. Guarded verification is not counted as five additional unique cases. |
| Defects | Five reports represented, all proposed Medium/P2 and open. BUG-001 is a documented feature discrepancy; four formal failures rely on explicitly identified inferred quality expectations. Five images are authentic, with supplementary/retrospective provenance retained. |
| Selenium | Corrected structured report reconciles to 3 PASS, 0 FAIL, 0 BLOCKED, zero screenshot and cleanup failures. Three final images included. Original, intermediate and blocked runs remain separate. |
| Postman | Corrected collection/results reconcile to ten HTTP requests, ten counted assertion blocks, zero failures; all ten response codes checked. PUT readback and final state verification included. Original eight-request and intentional safety-failure evidence are not relabeled as functional executions. |
| JMeter | Both final JTL files independently recalculated: 100/400 samples; maximum active threads 5/20; means 21.23/22.82 ms; throughput 9.5639/35.4925 requests/s; zero errors; nearest-rank p95 31/38 ms. Archived dashboard percentile differences explained. No load run repeated. |
| Historical partner evidence | All 16 original API/JMeter files match their recorded SHA-256 values and previous Git blobs. All ten original Selenium artifacts plus `.gitkeep` match `b66d11d`. |
| Copied assets | Five defect PNGs, three final Selenium PNGs and original CFG SVG match original bytes and hashes in `asset-provenance.json`. No screenshot was retouched. |
| Dashboard | Existing twenty-user HTML archive opened locally in a disposable headless browser profile. Later-rendered image explicitly labeled; archive and image hashes recorded separately. This generated no Task Manager traffic or JMeter execution. |
| Figures/tables | All 15 figure and 39 table captions occur once in uninterrupted sequence. Analytical charts derive from recorded values. JSON in the API table is whitespace-formatted without changing values. |
| Page-by-page visual review | Every page rendered and inspected in contact sheets; changed pages re-rendered and inspected individually. Checked cover, contents, tables, CFG, screenshot pages, charts and landscape appendix. Corrected an overflowing unbroken API JSON column, lifecycle-label overlap, cover wrapping and final-checklist page flow. Final pages show no clipped text, overlapping content or blank pages. |
| PDF text and navigation | Extracted text checked for all sections and canonical IDs. All 77 outline titles resolve to the correct physical page; page-number footers verified. Text bounding boxes stay inside page margins. All pages decode and render successfully. |
| Evidence links | 258 PDF link annotations checked; 87 distinct external destinations. All pinned repository evidence destinations exist in the baseline Git tree. No local file URI is needed to open or read the PDF. Official tool references were consulted; future external-network availability is not guaranteed. |
| Font/PDF integrity | `pdfinfo`, `pdffonts`, PyMuPDF parsing and page rendering passed. All five font resources are embedded with Unicode mappings. Document opens without repair or encryption. |
| Editorial review | Read rendered prose, captions and tables for terminology, grammar, metric consistency and scope. Preserved qualifications about inferred requirements, operator observations, historical captures and limited coverage. No automated grammar score is claimed. |
| Repository boundaries | Only `report/` added. Original application tracked source remains clean and pinned; preexisting untracked `tasks.db` and `__pycache__/` untouched. No testing suite, source fix, historical-result edit or assignment submission performed. |

## Commands used

```bash
PYTHONDONTWRITEBYTECODE=1 python scripts/audit_core_evidence.py
PYTHONDONTWRITEBYTECODE=1 /tmp/sqe-report-render/bin/python report/verify_report.py
pdfinfo report/SQE_Assignment_3_Final_Report.pdf
pdffonts report/SQE_Assignment_3_Final_Report.pdf
pdftotext -layout report/SQE_Assignment_3_Final_Report.pdf /tmp/sqe-report-text.txt
git diff --check
git diff --cached --check
git -C /home/jordan/Desktop/SQE/task-manager status --short
git -C /home/jordan/Desktop/SQE/task-manager rev-parse HEAD
gh pr view 5 --json number,state,mergedAt,mergeCommit,url
gh pr list --state all --json number,title,state,mergeCommit,url,author
```

PDF pages were rasterized with PyMuPDF in `/tmp/sqe-report-qa`, then inspected visually. Temporary page images, browser profiles and the report-only Python environment are outside the repository and are not submission artifacts. Read-only report checks are reproducible through [verify_report.py](verify_report.py); their saved output is [verification-output.txt](verification-output.txt).

## Remaining limitations and lead actions

The original assignment handout, instructor name and section are unavailable. The report uses the supplied task matrix and omits missing academic fields. All reported testing limitations remain: inferred QR policies, unsynchronized/operator-confirmed manual observations, missing original request details, retrospective defect captures, low-contrast original terminal backgrounds, headless Chrome only, selected-function-only coverage and two short local read workloads. Enlarging the embedded images helps inspect small original text; readable narrative and primary HTTP/log links accompany them.

The PDF is ready for the lead's final review. Review/merge the report PR if accepted and submit the PDF through the university's required channel. No PR was self-merged and no assignment was submitted. See [SUBMISSION_CHECKLIST.md](SUBMISSION_CHECKLIST.md).
