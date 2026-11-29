#import "../style.typ": *
#tbl("EG canonical cases: inputs and unchanged expected outcomes", ([#text("Case / interface")],[#text("Input and operation")],[#text("Expected outcome")],), (
([#text("TC-026\nAPI: POST /tasks")],[#text("{\"title\": null}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-027\nAPI: POST /tasks")],[#text("{\"title\": \"Numeric Deadline Test\", \"deadline\": 12345}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-028\nAPI: POST /tasks")],[#text("{\"title\": \"   \"}")],[#text("HTTP 400. Request rejected; no new task is created.")],),
([#text("TC-029\nAPI: POST, PUT, GET")],[#text("Setup: {\"title\":\"EG TC-029\",\"deadline\":\"2026-12-01\"}; PUT: {\"deadline\":null}")],[#text("HTTP 200 and deadline becomes null. Subsequent GET confirms the saved null deadline.")],),
([#text("TC-030\nAPI: POST, DELETE, GET")],[#text("Setup: {\"title\":\"EG TC-030\"}; two DELETE requests to the same ID")],[#text("First DELETE: HTTP 204. Second DELETE: HTTP 404. Subsequent GET: HTTP 404.")],),
), widths: (23mm,1.1fr,1fr), size: 8.6pt)
