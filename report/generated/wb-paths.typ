#import "../style.typ": *
#tbl("Independent basis paths and their tests", ([#text("Path")],[#text("Node sequence")],[#text("Test")],[#text("Distinguishing edge")],), (
([#text("P1")],[#text("1 → 2 → 3 → 4 → 12 → 13")],[#text("WB-001")],[#text("N3 True → N4")],),
([#text("P2")],[#text("1 → 2 → 3 → 5 → 7 → 9 → 11 → 12 → 13")],[#text("WB-002")],[#text("N3 False → N5, no optional updates")],),
([#text("P3")],[#text("1 → 2 → 3 → 5 → 6 → 7 → 9 → 11 → 12 → 13")],[#text("WB-003")],[#text("N5 True → N6")],),
([#text("P4")],[#text("1 → 2 → 3 → 5 → 7 → 8 → 9 → 11 → 12 → 13")],[#text("WB-004")],[#text("N7 True → N8")],),
([#text("P5")],[#text("1 → 2 → 3 → 5 → 7 → 9 → 10 → 11 → 12 → 13")],[#text("WB-005")],[#text("N9 True → N10")],),
), widths: (15mm,1fr,20mm,45mm), size: 8.2pt)
#tbl("White-box case inputs and observed assertions", ([#text("ID / path")],[#text("Input / action")],[#text("Expected and actual verified assertion")],[#text("Original verdict")],), (
([#text("WB-001 / P1")],[#text("update_task(99999) in empty database")],[#text("Raises TaskNotFoundError")],[#text("PASS")],),
([#text("WB-002 / P2")],[#text("Existing ID; no optional arguments")],[#text("Stored tuple remains (Original Task, 2026-12-01, False)")],[#text("PASS")],),
([#text("WB-003 / P3")],[#text("title=Updated Task only")],[#text("Stored tuple (Updated Task, 2026-12-01, False)")],[#text("PASS")],),
([#text("WB-004 / P4")],[#text("deadline=date(2026,12,15) only")],[#text("Stored tuple (Original Task, 2026-12-15, False)")],[#text("PASS")],),
([#text("WB-005 / P5")],[#text("completed=True only")],[#text("Stored tuple (Original Task, 2026-12-01, True)")],[#text("PASS")],),
), widths: (22mm,44mm,1fr,18mm), size: 8.5pt)
