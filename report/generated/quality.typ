#import "../style.typ": *
#tbl("Proposed quality expectations (not confirmed specifications)", ([#text("ID")],[#text("Proposed expectation")],[#text("Relevant formal cases")],[#text("Basis / limitation")],), (
([#text("QR-01")],[#text("Reject empty and whitespace-only titles")],[#text("TC-002, TC-003, TC-028")],[#text("Nonblank-title quality expectation. UI trimming/required checks are source observations, not a complete API contract.")],),
([#text("QR-02")],[#text("Reject null titles gracefully")],[#text("TC-026")],[#text("Inferred graceful input validation; required field does not itself define null handling.")],),
([#text("QR-03")],[#text("Reject unsupported deadline data types gracefully")],[#text("TC-027")],[#text("Inferred HTTP 400 rather than server error; README describes string dates, without a comprehensive type-error contract.")],),
([#text("QR-04")],[#text("Allow an existing optional deadline to be cleared")],[#text("TC-029")],[#text("Inferred optional-field semantics; README does not explicitly promise clearing by null.")],),
([#text("QR-05")],[#text("Maintain consistent validation between UI and API")],[#text("TC-003 and TC-028 (paired whitespace inputs)")],[#text("Inferred cross-interface consistency. TC-002 covers UI empty input only; no API empty-string counterpart is in the 30 cases.")],),
), widths: (14mm,1fr,33mm,1fr), size: 8.3pt)
