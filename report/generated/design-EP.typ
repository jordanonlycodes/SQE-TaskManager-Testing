#import "../style.typ": *
#tbl("EP canonical cases: inputs and unchanged expected outcomes", ([#text("Case / interface")],[#text("Input and operation")],[#text("Expected outcome")],), (
([#text("TC-001\nUI")],[#text("Title: Bilal; submit using Enter")],[#text("New task appears with checkbox unchecked. Saved task is retrievable after refresh.")],),
([#text("TC-002\nUI")],[#text("Title: empty string (zero characters); click Add")],[#text("No new task created. No specific browser validation message is required.")],),
([#text("TC-003\nUI")],[#text("Title: exactly three U+0020 spaces (\"   \"); click Add")],[#text("No new task created. No specific browser validation message is required.")],),
([#text("TC-004\nAPI: POST /tasks")],[#text("{\"title\": \"EP TC-004\", \"deadline\": \"2027-05-15\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2027-05-15\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-005\nAPI: POST /tasks")],[#text("{\"title\": \"EP TC-005\", \"deadline\": \"01-12-2026\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-006\nAPI: POST /tasks")],[#text("{\"title\": \"EP TC-006\", \"deadline\": \"2026-02-30\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-007\nAPI: POST /tasks")],[#text("{\"title\": \"EP TC-007\", \"deadline\": null}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=null. Subsequent GET returns HTTP 200 with matching saved fields.")],),
), widths: (23mm,1.1fr,1fr), size: 8.6pt)
