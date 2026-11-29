#import "../style.typ": *
#tbl("Full original requirement-to-scenario/case traceability", ([#text("Requirement")],[#text("Test scenario")],[#text("Test case IDs")],[#text("Testing technique")],[#text("Interface")],[#text("Coverage and limits")],), (
([#text("FR-01")],[#text("TS-01, TS-08")],[#text("TC-001–TC-017, TC-024, TC-025, TC-026, TC-028")],[#text("EP, BVA, DTT, SBT, EG")],[#text("UI/API")],[#text("Creation covered in both interfaces; many cases are API creation with dates. TC-002/003/026/028 rejection outcomes rely on proposed quality expectations, not a complete validity specification.")],),
([#text("FR-02")],[#text("TS-02, TS-03, TS-05, TS-08")],[#text("TC-001, TC-004, TC-007, TC-009–TC-012, TC-014, TC-018, TC-019, TC-022, TC-024, TC-025, TC-029")],[#text("EP, BVA, DTT, STT, SBT, EG")],[#text("UI/API")],[#text("Indirect/embedded retrieval and display checks. No standalone collection/single retrieval scenario; empty collection, ordering and large collections absent.")],),
([#text("FR-03")],[#text("TS-03, TS-08")],[#text("TC-022, TC-024")],[#text("STT, SBT")],[#text("UI (uses API internally)")],[#text("Explicit title-edit checks through UI. Direct API title editing and invalid edit inputs absent.")],),
([#text("FR-04")],[#text("TS-04, TS-08")],[#text("TC-020, TC-023, TC-024, TC-030")],[#text("STT, SBT, EG")],[#text("UI/API")],[#text("Completed/incomplete UI deletion and direct repeated API deletion covered. No concurrency coverage.")],),
([#text("FR-05")],[#text("TS-05, TS-08")],[#text("TC-018, TC-024, TC-025")],[#text("STT, SBT")],[#text("UI (API verification)")],[#text("Completion and saved status checked. Direct API completed=true operation is not a separate formal case.")],),
([#text("FR-06")],[#text("TS-05, TS-08")],[#text("TC-019, TC-024")],[#text("STT, SBT")],[#text("UI (API verification)")],[#text("Reopening and refresh check in TC-019. Direct API completed=false case absent.")],),
([#text("FR-07")],[#text("TS-06, TS-01")],[#text("TC-004–TC-017")],[#text("EP, BVA, DTT")],[#text("API only")],[#text("Deadline creation and null creation covered; no UI deadline cases or controls in inspected UI. R3/R4 omit title and cannot establish successful deadline creation.")],),
([#text("FR-08")],[#text("TS-06")],[#text("TC-029")],[#text("EG")],[#text("API only")],[#text("Only null-clearing expectation QR-04, not normal editing to another valid date. Normal API date replacement, invalid edits and UI editing remain untested; UI controls absent in source.")],),
([#text("FR-09")],[#text("TS-01, TS-07")],[#text("TC-014–TC-017")],[#text("DTT")],[#text("API")],[#text("TC-016/017 omit title with valid/invalid dates; TC-014/015 supply title as control rules. Null/empty are distinct and do not substitute for omission.")],),
([#text("FR-10")],[#text("TS-06, TS-07")],[#text("TC-004–TC-006, TC-008–TC-017, TC-027")],[#text("EP, BVA, DTT, EG")],[#text("API")],[#text("POST formats/calendar boundaries and one type expectation; PUT validation, leap years, date padding and broader types absent. Missing-title rules do not isolate date validation.")],),
([#text("FR-11")],[#text("TS-07")],[#text("TC-021, TC-030")],[#text("STT, EG")],[#text("API")],[#text("PUT/DELETE/GET on removed IDs. Never-created arbitrary IDs and other malformed IDs not independently tested.")],),
([#text("FR-12")],[#text("TS-08")],[#text("TC-025")],[#text("SBT")],[#text("UI/system; API verification")],[#text("One orderly process restart on same local SQLite file. No crash, power-loss, migration or multi-process durability testing.")],),
), widths: (19mm,27mm,40mm,25mm,30mm,1fr), size: 8.1pt)
#tbl("Quality expectation traceability", ([#text("Expectation")],[#text("Scenario")],[#text("Cases")],[#text("Technique")],[#text("Interface")],), (
([#text("QR-01")],[#text("TS-01, TS-07")],[#text("TC-002, TC-003, TC-028")],[#text("EP, EG")],[#text("UI/API")],),
([#text("QR-02")],[#text("TS-07")],[#text("TC-026")],[#text("EG")],[#text("API")],),
([#text("QR-03")],[#text("TS-07")],[#text("TC-027")],[#text("EG")],[#text("API")],),
([#text("QR-04")],[#text("TS-06")],[#text("TC-029")],[#text("EG")],[#text("API")],),
([#text("QR-05")],[#text("TS-01, TS-07")],[#text("TC-003, TC-028")],[#text("EP, EG")],[#text("UI/API, paired whitespace inputs")],),
), widths: (22mm,30mm,1fr,30mm,1fr), size: 8.5pt)
