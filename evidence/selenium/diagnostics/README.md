# Cleanup diagnostic screenshots

These screenshots were captured during an intermediate run when the browser assertions completed but the runner incorrectly marked cases as failed because it relied on the Windows child process exit code during teardown. The issue was corrected by waiting for process stream closure and retrying removal of each unique temporary database folder.

They are retained as diagnostic evidence and are not the final case results. The final run is recorded in `../test-report.json` and `../execution.log`; it passed all three cases.
