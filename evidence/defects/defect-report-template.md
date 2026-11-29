# Defect report template

Copy this template for an observed, reproducible issue. Do not treat source-inspection candidates as confirmed defects. Link real evidence only after execution.

| Field | Value to complete |
|---|---|
| Defect ID | DEF-<sequence>, assigned after verification |
| Title | Concise observed behavior |
| Related test case | TC-___ or explicitly identified later exploration |
| Requirement | FR-__/QR-__ |
| Environment | OS, browser, Python/dependency versions, upstream full commit, run ID, isolated DB path, URL |
| Severity | To assess from observed impact; justify |
| Priority | To agree with lead; justify |
| Preconditions | Exact saved task state, actual IDs and isolation |
| Steps to reproduce | Numbered actions / exact request with actual ID |
| Expected result | Preserve agreed test expectation |
| Actual result | Observed status/body/UI behavior only; initially Not Executed |
| Evidence | Real screenshot/request/log paths; none captured initially |
| Reproducibility | Attempts and observed recurrence; not assessed initially |
| Status | Candidate awaiting verification initially; confirmed only after evidence/review |
| Requirement provenance | Explicit README section, source docstring, or inferred proposed quality expectation; include source revision |

For inferred expectations, describe a proposed quality gap and seek requirement agreement when reporting, rather than asserting violation of an explicit specification. Do not change application code as part of reporting.

## Numbered reproduction steps

1. Establish the documented preconditions.
2. Perform the exact action/request.
3. Record observed outcome and compare saved state.

## Notes and disposition

Record uncertainty, setup failures and review decisions. Link the related candidate entry if any. Do not fill severity, priority, recurrence rates or actual behavior from source inspection alone.
