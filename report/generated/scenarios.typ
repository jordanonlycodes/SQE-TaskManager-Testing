#import "../style.typ": *
#tbl("Eight canonical test scenarios", ([#text("ID")],[#text("Scenario")],[#text("Baseline requirements")],[#text("Formal cases / coverage note")],), (
([#text("TS-01")],[#text("Verify task creation")],[#text("FR-01, FR-09")],[#text("TC-001, TC-002, TC-003, TC-014, TC-015, TC-016, TC-017")],),
([#text("TS-02")],[#text("Verify task retrieval and display")],[#text("FR-02")],[#text("TC-001, TC-004, TC-007, TC-009–TC-012, TC-014, TC-018, TC-019, TC-022, TC-024, TC-025, TC-029: embedded retrieval/display checkpoints, no standalone retrieval case.")],),
([#text("TS-03")],[#text("Verify task editing")],[#text("FR-03")],[#text("TC-022")],),
([#text("TS-04")],[#text("Verify task deletion")],[#text("FR-04")],[#text("TC-020, TC-023, TC-030")],),
([#text("TS-05")],[#text("Verify task completion and reopening")],[#text("FR-05, FR-06")],[#text("TC-018, TC-019")],),
([#text("TS-06")],[#text("Verify deadline management and validation")],[#text("FR-07, FR-08, FR-10")],[#text("TC-004, TC-005, TC-006, TC-007, TC-008, TC-009, TC-010, TC-011, TC-012, TC-013, TC-014, TC-015, TC-016, TC-017, TC-029")],),
([#text("TS-07")],[#text("Verify invalid input and error handling")],[#text("FR-09, FR-10, FR-11")],[#text("TC-014, TC-015, TC-016, TC-017, TC-021, TC-026, TC-027, TC-028, TC-030")],),
([#text("TS-08")],[#text("Verify complete task lifecycle and persistence")],[#text("FR-01–FR-06, FR-12")],[#text("TC-024, TC-025")],),
), widths: (14mm,40mm,30mm,1fr), size: 8.6pt)
