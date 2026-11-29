#import "../style.typ": *
#tbl("Corrected Postman request execution, deletion and negative checks", ([#text("Collection item")],[#text("Method, endpoint and payload")],[#text("Expected / actual status")],[#text("Observed response")],), (
([#text("05 Delete created task")],[#text("DELETE /tasks/{id}\nNo body")],[#text("204 / 204 · PASS")],[#text("Empty response body")],),
([#text("06 Retrieve deleted task")],[#text("GET /tasks/{id}\nNo body")],[#text("404 / 404 · PASS")],[#text("The requested URL was not found on the server. If you entered the URL manually please check your spelling and try again.")],),
([#text("07 Create without title")],[#text("POST /tasks\n{\n\"deadline\": \"2026-12-01\"\n}")],[#text("400 / 400 · PASS")],[#text("Missing field: title")],),
([#text("08 Create with invalid deadline")],[#text("POST /tasks\n{\n\"title\": \"Invalid deadline task\",\n\"deadline\": \"not-a-date\"\n}")],[#text("400 / 400 · PASS")],[#text("Invalid date format for deadline; expected YYYY-MM-DD")],),
([#text("09 Verify list unchanged after rejected creations")],[#text("GET /tasks\nNo body")],[#text("200 / 200 · PASS")],[],),
), widths: (34mm,54mm,24mm,1fr), size: 8.3pt)
