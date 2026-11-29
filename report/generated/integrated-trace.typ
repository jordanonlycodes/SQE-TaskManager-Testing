#import "../style.typ": *
#tbl("Complementary integrated coverage without changing the 30 manual cases", ([#text("Requirements")],[#text("Integrated checks")],[#text("Remaining limits")],), (
([#text("FR-01, FR-02; QR-01, QR-05")],[#text("Corrected Selenium TC-001–TC-003 repeat the canonical Enter/Add inputs with UI/API snapshots and refresh assertions")],[#text("Headless Chrome only; the proposed nonblank/consistency policies remain inferred")],),
([#text("FR-02")],[#text("Postman collection and single-task GET, update readback and final list check")],[#text("One small isolated dataset; ordering and large collections absent")],),
([#text("FR-03, FR-05, FR-08")],[#text("Postman PUT changes title, completed=true and a valid deadline; separate GET confirms saved values")],[#text("Normal API deadline replacement is now covered; UI deadline controls remain absent, invalid PUT dates and explicit API completed=false remain gaps")],),
([#text("FR-01, FR-04, FR-09, FR-10, FR-11")],[#text("Postman valid creation/deletion, deleted-ID read, missing-title and invalid-date POST")],[#text("Selected samples only; broader input/error combinations remain gaps")],),
([#text("FR-08 / QR-04")],[#text("Ahmad's separate null-clearing reproduction corroborates BUG-005")],[#text("Same inferred acceptance policy; not a sixth defect or another formal manual case")],),
([#text("FR-02 performance")],[#text("JMeter GET /tasks at 5 and 20 users")],[#text("Empty dataset, two short local runs; no mixed writes, sustained load or capacity conclusion")],),
), widths: (38mm,1fr,1fr), size: 8.5pt)
