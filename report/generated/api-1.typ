#import "../style.typ": *
#tbl("Corrected Postman request execution, creation and update", ([#text("Collection item")],[#text("Method, endpoint and payload")],[#text("Expected / actual status")],[#text("Observed response")],), (
([#text("01 List tasks")],[#text("GET /tasks\nNo body")],[#text("200 / 200 · PASS")],[],),
([#text("02 Create valid task")],[#text("POST /tasks\n{\n\"title\": \"SQE API Task\",\n\"deadline\": \"2026-12-01\"\n}")],[#text("201 / 201 · PASS")],[#text("{\n\"completed\": false,\n\"deadline\": \"2026-12-01\",\n\"id\": 1,\n\"title\": \"SQE API Task\"\n}")],),
([#text("03 Retrieve created task")],[#text("GET /tasks/{id}\nNo body")],[#text("200 / 200 · PASS")],[#text("{\n\"completed\": false,\n\"deadline\": \"2026-12-01\",\n\"id\": 1,\n\"title\": \"SQE API Task\"\n}")],),
([#text("04 Update created task")],[#text("PUT /tasks/{id}\n{\n\"title\": \"SQE API Task Updated\",\n\"deadline\": \"2026-12-02\",\n\"completed\": true\n}")],[#text("200 / 200 · PASS")],[#text("{\n\"completed\": true,\n\"deadline\": \"2026-12-02\",\n\"id\": 1,\n\"title\": \"SQE API Task Updated\"\n}")],),
([#text("04a Read back updated task")],[#text("GET /tasks/{id}\nNo body")],[#text("200 / 200 · PASS")],[#text("{\n\"completed\": true,\n\"deadline\": \"2026-12-02\",\n\"id\": 1,\n\"title\": \"SQE API Task Updated\"\n}")],),
), widths: (34mm,54mm,24mm,1fr), size: 8.3pt)
