#import "../style.typ": *
#tbl("STT canonical cases: inputs and unchanged expected outcomes", ([#text("Case / interface")],[#text("Input and operation")],[#text("Expected outcome")],), (
([#text("TC-018\nUI; API verification")],[#text("Initial state: Incomplete; setup title: STT TC-018 Action: check checkbox.")],[#text("Completed; preserved after refresh.")],),
([#text("TC-019\nUI; API verification")],[#text("Initial state: Completed; setup title: STT TC-019 Action: uncheck checkbox.")],[#text("Incomplete; preserved after refresh.")],),
([#text("TC-020\nUI; API verification")],[#text("Initial state: Completed; setup title: STT TC-020 Action: delete completed task.")],[#text("Task disappears.")],),
([#text("TC-021\nAPI: POST, DELETE, PUT, GET")],[#text("Setup: {\"title\":\"STT TC-021\"}; PUT body: {\"title\":\"STT TC-021 Updated\"} Action: PUT using deleted ID; no intervening creation.")],[#text("HTTP 404; task remains nonexistent.")],),
([#text("TC-022\nUI; API verification")],[#text("Initial state: Incomplete; setup title: STT TC-022 Action: edit title to STT TC-022 Updated.")],[#text("Title updated; remains incomplete.")],),
([#text("TC-023\nUI; API verification")],[#text("Initial state: Incomplete; setup title: STT TC-023 Action: delete incomplete task.")],[#text("Task disappears.")],),
), widths: (23mm,1.1fr,1fr), size: 8.6pt)
