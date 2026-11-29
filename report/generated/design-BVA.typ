#import "../style.typ": *
#tbl("BVA canonical cases: inputs and unchanged expected outcomes", ([#text("Case / interface")],[#text("Input and operation")],[#text("Expected outcome")],), (
([#text("TC-008\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-008\", \"deadline\": \"2026-11-00\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-009\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-009\", \"deadline\": \"2026-11-01\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2026-11-01\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-010\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-010\", \"deadline\": \"2026-11-02\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2026-11-02\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-011\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-011\", \"deadline\": \"2026-11-29\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2026-11-29\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-012\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-012\", \"deadline\": \"2026-11-30\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2026-11-30\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-013\nAPI: POST /tasks")],[#text("{\"title\": \"BVA TC-013\", \"deadline\": \"2026-11-31\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
), widths: (23mm,1.1fr,1fr), size: 8.6pt)
