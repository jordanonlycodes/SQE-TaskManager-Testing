#import "../style.typ": *
#tbl("DTT canonical cases: inputs and unchanged expected outcomes", ([#text("Case / interface")],[#text("Input and operation")],[#text("Expected outcome")],), (
([#text("TC-014\nAPI: POST /tasks")],[#text("{\"title\": \"DTT Test 1\", \"deadline\": \"2026-12-01\"}")],[#text("HTTP 201. One new task with a generated integer id, the supplied title, completed=false, and deadline=\"2026-12-01\". Subsequent GET returns HTTP 200 with matching saved fields.")],),
([#text("TC-015\nAPI: POST /tasks")],[#text("{\"title\": \"DTT Test 2\", \"deadline\": \"2026-12-32\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-016\nAPI: POST /tasks")],[#text("{\"deadline\": \"2026-12-01\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-017\nAPI: POST /tasks")],[#text("{\"deadline\": \"2026-12-32\"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
), widths: (23mm,1.1fr,1fr), size: 8.6pt)
