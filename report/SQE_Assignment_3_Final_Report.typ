#import "style.typ": *
#set document(title: "Software Quality Evaluation of a Web-Based Task Management Application", author: ("Bilal Malik", "Fatima Khan", "Ahmad Ali Shah"), date: datetime(year:2026,month:11,day:29))
#set page(paper:"a4",margin:(top:21mm,bottom:20mm,left:19mm,right:19mm),
 header:context if counter(page).get().first()>1 {text(size:8pt,fill:navy)[SOFTWARE QUALITY ENGINEERING #h(1fr) ASSIGNMENT 3]},
 footer:context if counter(page).get().first()>1 {align(center,text(size:8pt,fill:graphite)[#counter(page).display("1") / #counter(page).final().first()])}
)
#set text(font:"Noto Sans",size:10pt,fill:graphite,lang:"en")
#set par(justify:true,leading:.62em,spacing:9pt)
#set heading(numbering:none)
#show heading.where(level:1): set text(size:19pt,fill:navy,weight:"bold")
#show heading.where(level:2): set text(size:12pt,fill:navy,weight:"bold")
#show heading.where(level:3): set text(size:10.2pt,fill:accent,weight:"bold")
#show heading: set block(above:12pt,below:7pt)
#show raw: set text(font:"DejaVu Sans Mono",size:8pt)
#show raw.where(block:true): set block(fill:pale,inset:8pt,breakable:true)
#show link: set text(fill:navy)
#set figure(numbering:"1",gap:7pt)
#show figure.caption: set text(size:8.4pt)
#show figure.where(kind:table): set block(breakable:true)
#set table(inset:5pt)
#show table: set par(justify:false)
#show heading: set text(hyphenate:false)

#v(12mm)
#text(size:13pt,weight:"bold",fill:navy)[FAST National University of Computer\ and Emerging Sciences]
#parbreak()
#text(size:11pt)[Peshawar Campus · Department of Software Engineering]
#v(13mm)
#line(length:100%,stroke:1.2pt+navy)
#v(8mm)
#text(size:11pt,fill:accent,weight:"bold")[SOFTWARE QUALITY ENGINEERING · ASSIGNMENT 3]
#v(10mm)
#text(size:27pt,weight:"bold",fill:navy,hyphenate:false)[Software Quality Evaluation\ of a Web-Based Task\ Management Application]
#v(8mm)
#text(size:15pt)[Application: Task Manager]
#v(20mm)
#table(columns:(1fr,1fr),stroke:none,inset:(y:6pt,x:0pt),
 [*Group member*],[*Roll number*],
 [Bilal Malik],[24P-3061],
 [Fatima Khan],[24P-3048],
 [Ahmad Ali Shah],[24P-3075])
#v(1fr)
#text(size:11pt,weight:"bold")[Submission date: 29 November 2026]
#v(4mm)
#text(size:8.5pt)[Evaluated application revision: 83d90a8\
Report baseline: integrated repository b11a776\
#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing")[github.com/jordanonlycodes/SQE-TaskManager-Testing]]

#pagebreak()
#outline(title:[Table of contents],depth:2,indent:12pt)

#section("Executive summary")
Task Manager is a small Flask application that exposes task operations through a browser interface and REST API, with SQLAlchemy and SQLite persistence. This assignment evaluates its observable behavior, selected internal control flow, repeatable UI/API operations and response to two local concurrent read workloads. The application was held at upstream commit `83d90a8`; no defects were fixed during evaluation.

The team designed 30 black-box cases using six required techniques and executed all 30. The final ledger records *26 PASS and 4 FAIL (86.67%)*. All four failures concern proposed validation or optional-field expectations: null title, numeric deadline, whitespace-only API title and clearing an existing deadline. A fifth finding is a documented feature discrepancy: the README describes deadline controls that the frontend does not provide.

Five tests of `TaskService.update_task()` passed. The method achieved 100% measured statement coverage (14/14) and branch-outcome coverage (8/8), while coverage of the entire services module was lower. The selected model has cyclomatic complexity five. This is evidence about one method, not whole-application correctness.

The corrected JavaScript Selenium run passed canonical TC-001–TC-003 with backend/UI checks and refresh verification. The corrected Postman/Newman collection executed ten requests and ten counted assertion blocks without failure. Its successful path checks do not include all error-guessing inputs, so those passes do not contradict the four manual failures. Safety-failure and blocked executions are preserved separately.

JMeter recorded 100 samples at five users and 400 at twenty users, with actual maximum active threads of five and twenty. Mean response times were 21.23 and 22.82 ms; throughputs were 9.5639 and 35.4925 requests/s; both error rates were zero. These are short, local, empty-list GET experiments and do not establish production capacity.

#tbl("Principal outcomes, kept separate by testing scope", ([Scope],[Result]), (([Manual],[30 cases: 26 PASS, 4 FAIL; five documented defects]),([White-box],[Five tests PASS; selected function 100% statements and branches]),([Selenium],[Three canonical cases PASS; no final blocked, screenshot or cleanup failures]),([Postman],[Ten requests / ten assertion blocks / zero failures]),([Performance],[Two comparable local GET workloads; zero errors in 500 samples])), widths:(35mm,1fr))
The application supports the tested basic lifecycle and saved-state behavior, but stronger API validation, explicit deadline semantics and UI/documentation alignment are needed. Evidence limitations include operator-confirmed gestures, incomplete original request capture, retrospective defect images, a single automated browser and a narrow performance scope. The report retains these limits rather than treating passing samples as proof of complete quality.

#section("1. Introduction")
Software quality evaluation examines whether an application behaves as users and documented requirements expect, and whether evidence supports that conclusion. For this assignment, the objectives were to derive representative tests systematically, examine a suitable internal function, execute and document results, automate selected UI/API checks, compare concurrent workloads and preserve the work through GitHub collaboration.

Task Manager was suitable because it is small enough to understand at a pinned revision yet exposes several distinct testable behaviors: required text input, optional dates, state changes, persistent records and missing-ID errors. Its four explicit update decisions also make basis-path analysis manageable. Using UI, HTTP and service-level observations allows disagreements between interfaces to be identified.

This is a testing project. The source was inspected to establish interfaces, expected-behavior provenance and safe data isolation, not changed to make tests pass. Expected outcomes were retained even when actual behavior disagreed. The 30 designed cases remain the common functional baseline; repeated automation of three of them does not create additional unique scenarios.

== 1.1 Assignment organization and evidence policy
Sections 5–7 address Tasks 1–3; Section 8 supplies their detailed defect reports. Sections 9–12 address Tasks 4–7, and Sections 13–15 provide Task 8's overall assessment, limitations and conclusion. Appendix D maps all eight tasks to report content without predicting marks.

The original assignment handout was unavailable in the inspected project files. The report follows the project lead's supplied eight-task requirements and verified compliance matrix. Institution, department, course, date and all three roll numbers were supplied by the lead for this report. Instructor name and section were not verified and are omitted.

Evidence is cited by stable repository-relative path and clickable GitHub link at integrated revision `b11a776`. Saved response bodies, statuses, transport codes and logs are primary execution records. Screenshots provide visual corroboration. New charts are explicitly derived from recorded values; formatted excerpts are not represented as original screenshots.

#note[Report source of truth: #repo("docs/final-integration-audit.md"). That audit was prepared before PR #5 merged. GitHub now records PR #5 as merged at `b11a776`, and the report uses that newer integrated baseline. Earlier documents' statements that teammate roll numbers were unavailable describe their historical information state; the cover uses the newly supplied verified details.]

#section("2. Application under test")
== 2.1 Architecture and source responsibilities
The browser loads `static/index.html` from the Flask application. JavaScript uses fetch to call the same-origin REST endpoints. Route functions parse input and delegate ORM work to TaskService. SQLAlchemy maps the Task model onto a SQLite file. Task fields are integer id, non-null title, nullable date deadline and boolean completed (default false). Successful task responses serialize dates as ISO strings; observed Flask error responses are HTML.

#photo("architecture.svg",[Source-derived architecture at upstream 83d90a8. Arrows show calls and data flow; this is an explanatory diagram, not an execution capture.])
#tbl("Original source files and responsibilities",([File],[Responsibility]),(
([app.py],[Creates Flask application, registers blueprint and serves index.html at /.]),
([routes.py],[GET/POST/PUT/DELETE routes, date parsing, JSON conversion and selected 400/404 handling; initializes tables on import.]),
([services.py],[TaskService retrieval, creation, updates and deletion through ORM sessions; closes sessions in finally.]),
([models.py],[Task schema and to_dict serialization.]),
([database.py],[SQLAlchemy engine, SessionLocal and table initialization; `sqlite:///tasks.db`.]),
([static/index.html],[Bootstrap 5 UI, inline JavaScript, title form, task checkbox, Edit prompt and Delete controls.]),
([requirements.txt / test_routes.py],[Pinned dependencies and upstream API tests; upstream fixtures can drop/recreate tables.])),widths:(38mm,1fr))

== 2.2 Interfaces and documented discrepancy
GET `/tasks` lists records; POST `/tasks` creates; GET, PUT and DELETE `/tasks/{id}` operate on a recorded ID. The frontend is served at `http://127.0.0.1:5000/`. Bootstrap 5.3.0 and Bootstrap Icons 1.10.5 are referenced through jsDelivr. No authentication or multi-user ownership feature is part of the inspected scope.

The README describes optional deadline creation and editing in the UI. The actual frontend provides only title creation/editing, completion and deletion. This difference is BUG-001. The UI trims titles before submission, while the API checks title-field presence without enforcing the same nonblank rule. These observations guided coverage interpretation; actual failures are established by execution evidence.

Source: #link("https://github.com/BinaryNectar/task-manager/tree/83d90a8b6bf970a93028e56f1dbe66926bbbeab0")[BinaryNectar/task-manager, full pinned revision]. The full commit is `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`.

#section("3. Testing scope and environment")
== 3.1 Scope and team environments
In scope are task creation, retrieval, title editing, deletion, completion/reopening, API deadline behavior, selected invalid inputs, saved-state persistence, one service function, three automated UI cases, an ordered API collection and two concurrent GET workloads. Security, accessibility, broad browser compatibility, large datasets, crash durability, mixed-write load and full-application structural coverage were not evaluated.

#tbl("Recorded environments; versions belong to their own runs",([Area],[Recorded environment / tools]),(
([Bilal: manual / WB],[Arch Linux 7.3.4-arch1-2, x86_64; Python 3.11.18; Flask/Werkzeug 2.2.2; SQLAlchemy 2.1.9; SQLite 3.53.1; pytest 7.3.1; coverage.py 7.17.5. Manual browser exact version not retained.]),
([Fatima: Selenium],[Windows execution paths; Python 3.11.9; Node 26.13.1; selenium-webdriver 4.54.0 (lockfile); headless Chrome 158.0.8127.88.]),
([Ahmad: API / JMeter],[Windows build 26200 x64; Intel Core i5-13420H, 12 logical CPUs, approximately 16 GB RAM; Python 3.11.9; Flask/Werkzeug 2.2.2; SQLAlchemy 2.1.9; Newman 6.2.3; JMeter 5.6.3; Java 27.0.1.1.])),widths:(34mm,1fr))
#source("docs/test-environment.md")
#source("TESTING.md")

== 3.2 Isolation and reproducibility
The application uses plain SQLAlchemy `sqlite:///tasks.db`. Its location follows the server process working directory, not Flask's instance directory. Manual runs start the pinned app from a separate temporary directory; TC-025 deliberately reuses its own disk database across restart. Existing evidence databases must not be reset.

The guarded WB fixture validates an explicitly designated temporary directory, marker and absolute SQLite path before every destructive schema operation. Selenium creates a fresh working directory per case, removes only new IDs, confirms server termination and then removes that directory. The API helper verifies the actual database using PRAGMA database_list before serving, and its stop-file path supports graceful shutdown. Reproduction commands are in Appendix B and the linked guides.

The original upstream fixture and archived original WB fixture can drop tables. They are preserved for provenance, not recommended against saved data. Original WB database isolation cannot be certified retrospectively because its command/database-path record was not retained; the later guarded verification has separate evidence.

== 3.3 Environment issues
The lead reported compatibility problems in a Python 3.14.10 environment and successfully used uv-created Python 3.11.18 instead. The original failure traceback was not retained, so its exact dependency cause is unknown. It is an environment setup limitation, not one of the five application defects. The uv environment lacks pip; package inspection uses `uv pip show`.

Ahmad recorded sandbox restrictions on SQLAlchemy extension loading and JMeter's Windows preferences/logging setup. Workarounds were confined to disposable execution environments. Fatima's initial Chrome startup was blocked; the saved error supports startup failure, while sandbox attribution is operator-reported. Later corrected evidence records successful execution.

#section("4. Functional requirements and test scenarios")
== 4.1 Requirements and provenance
The baseline is proposed for testing, not a complete recovered specification. README statements, route docstrings and inferred quality expectations are distinguished. A documented field type does not by itself establish every possible rejection code, and “optional” does not necessarily promise clearing by null. The following tables preserve all 12 functional requirements and five proposed quality expectations.
#include "generated/requirements.typ"

#pagebreak(weak:true)
== 4.2 Quality expectations and scenario relationships
#include "generated/quality.typ"
A test can support more than one scenario. Retrieval is often a checkpoint inside creation or lifecycle cases. The core baseline has no standalone retrieval case; the integrated Postman collection adds direct retrieval checks without changing the 30 formal IDs.
#include "generated/scenarios.typ"
The complete requirement-to-scenario-to-case matrix appears in Appendix A, with a separate integrated-coverage table. Setup activity alone does not establish full acceptance coverage. In particular, FR-07/FR-08 cannot be declared fully covered across UI and API while deadline controls are absent.

#section("5. Task 1 — Black-box test design")
Black-box cases compare externally observable UI or HTTP behavior with the agreed expectations. The designs use six complementary techniques so ordinary valid inputs, invalid classes, calendar edges, rule combinations, state changes, user goals and likely mistakes are all represented. The exact IDs and inputs below come from the canonical design CSV. Detailed numbered steps, preconditions and cleanup remain available in the repository's complete case tables.

== 5.1 Equivalence Partitioning (EP)
Inputs are grouped by behavior expected from required title, optional date and documented YYYY-MM-DD representation. One representative is chosen from each class to avoid repeating many ordinary values with the same purpose. This reduces redundant sampling but does not prove uniform behavior across every member of a partition.

#tbl("Derived equivalence classes",([Class],[Partition and representative],[Case]),(
([EP-01],[Valid nonempty title: Bilal, Enter],[TC-001]),([EP-02],[Empty title: zero characters, Add],[TC-002]),([EP-03],[Whitespace-only: exactly three U+0020 spaces, Add],[TC-003]),([EP-04],[Valid calendar date: 2027-05-15],[TC-004]),([EP-05],[Wrong representation: 01-12-2026],[TC-005]),([EP-06],[Correct representation, impossible date: 2026-02-30],[TC-006]),([EP-07],[Optional null deadline],[TC-007])),widths:(20mm,1fr,23mm))
Empty/whitespace rejection derives from QR-01. TC-002/003 do not require a specific browser validation message. Date cases use valid titles to isolate the selected deadline class.
#include "generated/design-EP.typ"

#pagebreak(weak:true)
== 5.2 Boundary Value Analysis (BVA)
The day component of November 2026 has the valid interval 1–30. Holding the year and month constant isolates calendar validation. Three-value testing selects minimum−1, minimum, minimum+1 and maximum−1, maximum, maximum+1. This is appropriate because mistakes often occur at the edges of a valid interval.
#photo("boundary.svg",[November day boundaries and their six canonical cases. Red endpoints are invalid; no title-length boundary was invented.])
October 31 and December 1 are valid dates in different months; they cannot represent invalid values of November's day component. No undocumented future-only or maximum-title-length policy is assumed. For accepted dates, response and saved GET must retain the supplied deadline.
#include "generated/design-BVA.typ"

#pagebreak(weak:true)
== 5.3 Decision Table Testing (DTT)
Two binary conditions create four rules: C1 is valid title supplied versus title field omitted; C2 is valid versus invalid deadline. The proposed action is creation only when both are valid. “No” for title means omission, never an empty or null title. R4 requires rejection without prescribing which invalid field is reported first.
#tbl("Complete two-condition decision table: 2² = 4 rules",([Conditions / actions],[R1],[R2],[R3],[R4]),(
([Valid title supplied],[Yes],[Yes],[No],[No]),([Valid deadline],[Yes],[No],[Yes],[No]),([Create task],[Yes],[No],[No],[No]),([Reject request],[No],[Yes],[Yes],[Yes]),([HTTP status],[201],[400],[400],[400]),([Canonical case],[TC-014],[TC-015],[TC-016],[TC-017])),widths:(1fr,25mm,25mm,25mm,25mm))
#include "generated/design-DTT.typ"
All four rules were designed and executed. This is complete coverage of this decision table, not complete coverage of all possible title/date types or of the application. Rejected creation requests must leave the task ID set and count unchanged.

#pagebreak(weak:true)
== 5.4 State Transition Testing (STT)
The task lifecycle is modeled as Nonexistent, Incomplete, Completed and Deleted. This is a testing abstraction, not a developer-supplied state specification. Nonexistent and Deleted both lack a stored row; Deleted retains the history of the tested ID. The model assumes UI creation produces an incomplete task.
#photo("lifecycle.svg",[Proposed lifecycle model. A deleted-ID update is rejected and does not recreate the task.],width:90%)
Transitions include creation, check/uncheck, deletion from either completion state and title editing without changing incomplete status. Creation is explicit in TC-001/024 and appears as setup for STT. Each case uses independent data where possible. No intervening creation is allowed in TC-021 because SQLite may reuse a removed ID.
#include "generated/design-STT.typ"

#pagebreak(weak:true)
== 5.5 Scenario-Based Testing (SBT)
Scenario tests follow a user's complete goal and require every intermediate outcome, rather than inferring success from a final empty list. TC-024 creates *Prepare SQE Presentation*, checks incomplete status, edits to *Finalize SQE Presentation*, verifies the title, completes, refreshes, verifies title/status, reopens, checks incomplete, deletes, refreshes and verifies absence.

TC-025 starts from an isolated persistent SQLite file, creates *Persistence Test*, completes it, stops the server, restarts from the same directory/database and verifies the same task and completion status. Browser refresh only sends new requests to the running server; server restart ends and starts a process while retaining the disk data.
#include "generated/design-SBT.typ"

== 5.6 Error Guessing (EG)
Experience-based tests complement systematic partitions, boundaries and rules by probing commonly missed nulls, unexpected types, UI/API inconsistency and repeated actions. These cases target plausible weaknesses without claiming exhaustive coverage. Expectations for null/type/nonblank validation and null clearing are inferred QR policies; repeated deletion uses documented/source-documented status behavior.
#include "generated/design-EG.typ"
The complete design set is *7 EP + 6 BVA + 4 DTT + 6 STT + 2 SBT + 5 EG = 30*. Expected results were not revised to fit observed failures. #repo("tests/blackbox/test-cases.md",title:"Full numbered execution steps and preconditions") and #repo("tests/blackbox/test-cases.csv",title:"canonical CSV") remain the detailed design record.

#section("6. Task 2 — White-box testing")
== 6.1 Function selection and original source
TaskService.update_task was selected because it contains four explicit predicates and directly supports title, deadline and completion changes. Its missing-task exception is also relevant to FR-11. It is small enough for a complete explicit CFG and five basis tests, yet exposes the distinction between omitted values and actual updates. Service calls bypass Flask and browser validation.

The following is the exact original method text with source line numbers added for reference. The long signature may wrap visually; the implementation is unchanged.
#include "generated/function.typ"
#source("docs/white-box-testing.md")

The decisions at lines 44, 46, 48 and 50 respectively ask whether the task is absent and whether title, deadline and completed arguments are not None. If no task exists, TaskNotFoundError is raised. Otherwise, selected fields are assigned, committed and returned. The finally clause closes the session before a return reaches the caller or the explicit exception propagates.

== 6.2 Explicit model boundary
The CFG models the four explicit decisions and the task-not-found exception. Implicit exceptions during session creation, lookup, assignment, commit or close are excluded from the selected model. Adding those failure paths would change its scope and complexity. Coverage of this graph does not establish rollback correctness or freedom from resource leaks.

#pagebreak(weak:true)
== 6.3 Control Flow Graph
#photo("update-task-cfg.svg",[Original verified CFG: 13 numbered nodes, 16 edges and labeled True/False branches. N12 runs before the method returns or propagates its explicit exception.],width:91%)

#pagebreak(weak:true)
== 6.4 Node and edge mappings
#include "generated/cfg-tables.typ"

#pagebreak(weak:true)
== 6.5 Complexity and independent basis paths
For one connected component (P=1), 13 nodes (N) and 16 edges (E):

- Edge/node method: *V(G) = E − N + 2P = 16 − 13 + 2 = 5*.
- Predicate method: *V(G) = four decisions + 1 = 5*.
- Region method: *four enclosed regions + the exterior region = 5* for the planar logical model.

An existing task has three independent optional-field decisions, giving 2³ = eight feasible combinations. The missing-task path adds one, for nine feasible explicit paths. Five are chosen as an independent basis: P1/P2 distinguish absent/present tasks; P3–P5 each add one update edge. This does not execute every multi-field combination.
#include "generated/wb-paths.typ"

#pagebreak(weak:true)
== 6.6 Execution and measured coverage
The original pytest text records *5 passed in 0.41 s*. JUnit XML independently records five cases, zero errors/failures/skips and a suite duration of 0.420 s. These time measures have different boundaries. The saved coverage JSON, function extraction and HTML agree on the values below; their timestamps do not establish one identical original command invocation.
#include "generated/coverage.typ"
Coverage.py counts the selected executable lines 41–53 and 55: 14 statements. The definition line belongs to the enclosing scope and finally is not counted as a separate executable statement. Branch coverage measures the eight True/False outcomes of four predicates, not the graph's sixteen total edges. See the official #link("https://coverage.readthedocs.io/en/latest/branch.html")[coverage.py branch-measurement documentation].

#raw("Executed branch outcomes:\n[[44,45],[44,46],[46,47],[46,48],\n [48,49],[48,50],[50,51],[50,52]]\nMissing branch outcomes: []\nOriginal pytest result: 5 passed in 0.41s",block:true)
#text(size:8.5pt)[Formatted excerpts from the original function-coverage and pytest records; not a terminal screenshot.]
#source("evidence/whitebox/function-coverage.txt")
#source("evidence/whitebox/pytest-results.txt")

== 6.7 Isolation safeguard and interpretation
The revised fixture requires an absolute, nonsymlink temporary directory named `sqe-whitebox-*`, its explicit marker and a test-owned absolute database path. It rejects the original database and checks before every drop/create, including teardown. A separate verification passed five tests in 0.49 s with the same coverage, and six invalid configurations were rejected. Protected source/database hashes remained unchanged. Those six safeguards are not extra WB cases.

The original fixture lacked that safeguard and is archived only for provenance. Its original database isolation cannot be retrospectively certified. No test assertions were changed. WB-002 checks omitted arguments, not an explicit-null clearing contract; therefore full selected-function coverage can coexist with BUG-005. No whole-application coverage was measured.

#section("7. Task 3 — Manual test execution")
== 7.1 Execution process and reconciled totals
Bilal executed the designed cases through the UI and curl against isolated data. Evidence includes status files, response bodies, headers, curl transport codes, collection comparisons, browser screenshots, environment records, server logs and restart/cleanup records. The audit validated 176 complete HTTP captures, 23 recomputed comparisons and 23 original screenshots. These are supporting artifacts, not 176 formal cases.

The selected nested STT retry supplies final transition evidence; incomplete preliminary attempts remain preserved and excluded from formal counts. The ledger contains exactly 30 unique cases, all with final verdicts. The original design CSV intentionally retains its pre-execution defaults; it is not the current results ledger.
#tbl("Manual results by technique",([Technique],[Total],[PASS],[FAIL]),(([EP],[7],[7],[0]),([BVA],[6],[6],[0]),([DTT],[4],[4],[0]),([STT],[6],[6],[0]),([SBT],[2],[2],[0]),([EG],[5],[1],[4]),([Total],[30],[26],[4])),widths:(1fr,25mm,25mm,25mm))
#photo("manual-results.svg",[Chart generated from the verified execution CSV: 26/30 = 86.67% pass rate. Error Guessing contains all four failures.])

== 7.2 Reading the detailed ledger
The next six tables contain every formal case's meaningful input, unchanged expected outcome, verbatim actual-result narrative, verdict, evidence link and related defect. “Primary record” is one supporting artifact; the linked CSV lists the full artifact set and verification limitations. The detailed evidence ledger is #repo("tests/manual/execution-results.csv"). Paths beginning `evidence/manual/sqe-task1.wTi4kV/` identify the original run; the nested `stt-retry-20261129-174942/` identifies the selected retry.

#pagebreak(weak:true)
== 7.3 Detailed results: TC-001–TC-005
#include "generated/manual-1.typ"

#pagebreak(weak:true)
== 7.4 Detailed results: TC-006–TC-010
#include "generated/manual-2.typ"

#pagebreak(weak:true)
== 7.5 Detailed results: TC-011–TC-015
#include "generated/manual-3.typ"

#pagebreak(weak:true)
== 7.6 Detailed results: TC-016–TC-020
#include "generated/manual-4.typ"

#pagebreak(weak:true)
== 7.7 Detailed results: TC-021–TC-025
#include "generated/manual-5.typ"

#pagebreak(weak:true)
== 7.8 Detailed results: TC-026–TC-030
#include "generated/manual-6.typ"

#section("8. Defect reports")
All five findings remain open with *proposed Medium severity and P2 priority*. Each affects a capability or validation path, but no total outage, irreversible loss or demonstrated exploit supports an emergency rating. P2 means normal corrective backlog priority, not a release decision. Only BUG-002–BUG-005 correspond to formal failures; BUG-001 is a separate documented-feature review.

The common reproduction environment is the pinned application on Arch Linux, Python 3.11.18, Flask/Werkzeug 2.2.2, SQLAlchemy 2.1.9 and SQLite 3.53.1 at localhost:5000. For API steps use Content-Type application/json. Always use an exclusive isolated database, save GET /tasks before and after, record returned IDs and preserve evidence before cleanup. These are reproduction instructions, not new executions.

== 8.1 BUG-001 — Missing documented UI deadline controls
*Requirement / case:* FR-07, FR-08; explicitly described README capability. No formal UI deadline case exists among the 30. *Status:* verified documented feature discrepancy, open. *Severity / priority:* Medium / P2.

*Preconditions and reproduction:* Open the isolated application at /. Inspect the task creation form for a deadline input. Create an ordinary task if necessary, select Edit and inspect available fields. Compare with README Features and Web UI Usage steps 2 and 4.

*Expected:* optional deadline creation and editing controls. *Actual:* title-only creation and a title-only Edit prompt; frontend source contains no deadline editor. *Impact:* browser users cannot perform the documented deadline operation; the API is a partial workaround. No loss of existing data is established.

*Cause and suggested remediation:* the frontend omits the documented fields. Add optional date controls and pass their values to the API, or agree and correct the documented scope. No implementation change was made.
#photo("BUG-001-edit-controls.png",[BUG-001: supplementary later live browser observation showing the complete title-only Edit prompt. Not an additional formal test execution.])
#source("evidence/defects/BUG-001.md")
The optional create-controls screenshot was not supplied; original full-page UI images and source support the creation discrepancy. This later screenshot alone does not establish its application commit, database isolation or capture timestamp.

#pagebreak(weak:true)
== 8.2 BUG-002 — Null title produces HTTP 500
*Requirement / case:* FR-01; inferred QR-02; TC-026 FAIL. *Status:* verified behavior, open; acceptance policy remains inferred. *Severity / priority:* Medium / P2.

*Preconditions and reproduction:* With an exclusive isolated server, save GET /tasks, POST `/tasks` with `{"title":null}`, save status/body and server traceback, then GET the collection again and compare IDs/counts.

*Expected:* HTTP 400 and no insertion. *Actual:* HTTP 500 with HTML Internal Server Error; before/after lists are empty. The saved server log contains `NOT NULL constraint failed: tasks.title` and parameters `(None, None, 0)`. *Impact:* malformed input yields an internal error; later requests still work and no row is inserted.

*Cause and suggested remediation:* the route validates field presence, not null value; the service commits None to a non-nullable title. Validate title type/null before persistence, return the agreed client error and preserve transaction/session handling. Required-field documentation alone does not specify null behavior.
#photo("BUG-002-null-title.png",[BUG-002: retrospective terminal display of preserved TC-026 evidence. The original HTTP 500 and unchanged counts are primary; the displayed input label is a later annotation.])
#source("evidence/defects/BUG-002.md")
Primary files: retry `TC-026-post.status`, `TC-026-post.body`, before/after collections and original `server-main.log`. The screenshot shows the response, not the server traceback. No repeated-run rate is claimed.

#pagebreak(weak:true)
== 8.3 BUG-003 — Numeric deadline produces HTTP 500
*Requirement / case:* FR-10; inferred QR-03; TC-027 FAIL. *Status:* verified behavior, open; graceful type handling inferred. *Severity / priority:* Medium / P2.

*Preconditions and reproduction:* Save the isolated collection. POST `/tasks` with `{"title":"Numeric Deadline Test","deadline":12345}`. Capture status/body and traceback; retrieve the collection again and compare IDs/counts.

*Expected:* HTTP 400 and no insertion. *Actual:* HTTP 500 with a generic HTML error; collections remain empty. The log records `TypeError: strptime() argument 1 must be str, not int`. *Impact:* an unsupported JSON type escapes request validation; existing data is intact and a subsequent GET succeeds.

*Cause and suggested remediation:* format_date passes the truthy integer to datetime.strptime and handles ValueError, not TypeError. Validate the supported deadline type before parsing and return controlled client validation errors. The string date format is documented, but exhaustive type-error policy is not.
#photo("BUG-003-numeric-deadline.png",[BUG-003: retrospective display of preserved TC-027 HTTP 500 and unchanged collections. This is not a new request or an original-execution screenshot.])
#source("evidence/defects/BUG-003.md")
Primary files: retry `TC-027-post.status`, `TC-027-post.body`, before/after lists and original `server-main.log`. The exact input is operator-confirmed and the traceback corroborates an integer argument.

#pagebreak(weak:true)
== 8.4 BUG-004 — Whitespace-only API title accepted
*Requirement / cases:* FR-01; inferred QR-01/QR-05; TC-028 FAIL, compared with TC-003 PASS. *Status:* verified behavior, open; rejection/consistency policies inferred. *Severity / priority:* Medium / P2.

*Preconditions and reproduction:* Save the isolated task collection. POST `/tasks` with a title of exactly three U+0020 spaces: `{"title":"   "}`. Record the returned ID, GET that record and compare collections. Compare with TC-003's three-space input submitted through Add in the UI.

*Expected:* API HTTP 400 and no insertion, consistent with UI rejection. *Actual:* HTTP 201 returns `{"completed":false,"deadline":null,"id":1,"title":"   "}`. Before count is 0, after count 1, added IDs [1], removed IDs []. GET confirms storage. UI input is rejected. *Impact:* blank-looking records can be stored through the API despite UI prevention.

*Cause and suggested remediation:* the UI trims text and stops empty submissions, whereas the API checks only field presence. Agree a shared title type/nonblank policy and enforce it at the API boundary, with matching UI assistance. No fix was applied.
#photo("BUG-004-whitespace-title.png",[BUG-004: retrospective display of TC-028's saved HTTP 201 and inserted whitespace title. Exact three-space content is established by JSON, not counting pixels.])
#source("evidence/defects/BUG-004.md")
The historical TC-003 screenshot contains a preexisting Bilal row while API snapshots are empty; those captures are not synchronized. The corrected Selenium run separately checks synchronized UI/API state without replacing the original evidence.

#pagebreak(weak:true)
== 8.5 BUG-005 — Null update retains existing deadline
*Requirement / case:* FR-08; inferred QR-04; TC-029 FAIL. *Status:* verified behavior, open; null-clearing semantics inferred. *Severity / priority:* Medium / P2.

*Preconditions and reproduction:* POST `{"title":"EG TC-029","deadline":"2026-12-01"}` and record its actual ID. GET the record, then PUT `/tasks/{id}` with `{"deadline":null}` and GET it again. In the audited formal attempt the new task was id=2; id=1 already existed and was not this formal task.

*Expected:* HTTP 200 and saved deadline=null. *Actual:* setup POST 201, PUT 200 and subsequent GET 200 all show deadline 2026-12-01 for id=2. *Impact:* this request cannot remove an existing optional date, although creation without a date is possible. No irreversible corruption is shown.

*Cause and suggested remediation:* routes.py maps null to None, and services.py assigns a date only when `deadline is not None`, conflating omission with explicit null. If clearing is accepted, distinguish omission through a sentinel or field-presence handling. This is why branch coverage does not prove the desired null semantics.
#photo("BUG-005-deadline-clear.png",[BUG-005: retrospective display of preserved TC-029 setup, update and saved independent GET. “Independent GET readback” denotes the original record, not a new request.])
#source("evidence/defects/BUG-005.md")
Ahmad's separate #repo("evidence/postman/deadline_clear_reproduction.json",title:"API reproduction") corroborates this same defect; it is not a sixth finding. The original null PUT payload is operator-confirmed rather than retained as a raw request. All retrospective screenshots preserve this limitation.

#section("9. Task 4 — Selenium UI automation")
== 9.1 Runner architecture and assertions
Selenium was selected to exercise browser interactions used in three canonical UI cases. The JavaScript runner starts an isolated Flask process, launches Chrome through Selenium WebDriver, records browser capabilities, performs each case, captures a screenshot and cleans up. The recorded environment is Node 26.13.1, Python 3.11.9, webdriver 4.54.0 and headless Chrome 158.0.8127.88. No other browser engine was tested.

Explicit waits poll for page/form/list readiness and actual state changes, with a ten-second timeout. Negative cases observe unchanged state for one second using 100 ms polling. This checks an outcome over a bounded interval, rather than passing immediately because no row is visible. Selenium's official #link("https://www.selenium.dev/documentation/webdriver/waits/")[waiting-strategies documentation] explains condition-based synchronization; the assertion details here come from the actual runner.

#tbl("Corrected canonical Selenium assertions",([Case / input],[Checks performed]),(
([TC-001: Bilal, Enter],[Capture baseline UI/backend IDs/counts; require no prior Bilal; submit exact title with Enter; assert exactly one new backend ID and count increment; title Bilal, deadline null, completed=false; matching UI row/checkbox ID and unchecked state; refresh and verify persistence/no duplication.]),
([TC-002: empty, Add],[Assert empty input, click the form submit button; bounded comparison of UI/backend IDs/counts/rows with baseline; refresh and compare again; no prescribed validation message.]),
([TC-003: three spaces, Add],[Assert exact three-space input before clicking Add; same bounded and post-refresh checks as TC-002; no creation in either interface.])),widths:(37mm,1fr))

== 9.2 Isolation, cleanup and evidence
Each case gets a new temporary working directory before Flask imports its relative SQLite configuration. The runner checks port availability, records a baseline, and later deletes only IDs absent from that baseline. It verifies remaining IDs, confirms Flask termination and removes the temporary database directory afterward. The measured application commit is recorded, and accumulated server output is read after shutdown. Unique timestamp/random run directories and exclusive file creation prevent overwriting earlier evidence.

Screenshot capture failures are reported separately from functional verdicts. The final run reports no screenshot or server/data cleanup failures. Browser-quit exceptions are separately recorded; a future improvement could explicitly include them in the cleanup summary. Source: #repo("tests/selenium/run.js").

== 9.3 Corrected outcome and historical separation
Final run `2026-11-29T15-56-36-121Z-716d75bb`: *3 PASS, 0 FAIL, 0 BLOCKED; zero screenshot and cleanup failures*. The root-level original run and an intermediate successful run remain preserved. The restricted attempt `2026-11-29T15-52-26-229Z-9c18f48c` records three BLOCKED startup cases and no functional failures; it is excluded from the final pass rate. These are repeated executions of TC-001–TC-003, not additional unique functional scenarios.

#pagebreak(weak:true)
== 9.4 Authentic final screenshots
#photo("selenium-TC-001-pass.png",[TC-001 final corrected execution: one Bilal row with unchecked checkbox after refresh. Authentic unaltered screenshot.],width:70%)
#photo("selenium-TC-002-pass.png",[TC-002 final corrected execution: empty list after rejection and refresh. Input/action assertions are recorded in the runner and report.],width:70%)
#photo("selenium-TC-003-pass.png",[TC-003 final corrected execution: empty list after the three-space Add attempt and refresh. Screenshot alone cannot show invisible input characters.],width:70%)
#source("evidence/selenium/runs/2026-11-29T15-56-36-121Z-716d75bb/test-report.json")

#section("10. Task 5 — Postman API testing")
== 10.1 Collection organization and final execution
The corrected collection executes ten ordered requests against an exclusive disposable database: list, create, retrieve, update, independent update readback, delete, deleted-ID read, two invalid creations and final list comparison. GET/POST/PUT/DELETE are covered. The base URL is a collection variable; the returned task ID is dynamic, although the saved run happened to use id=1.

The first request clears stale IDs and saves baseline IDs. Creation clears the ID again, validates HTTP 201, a positive integer ID and response fields, then records the ID. If creation fails validation, setNextRequest skips dependent operations. Each dependent request also checks for a validated ID and uses skipRequest when absent, producing a visible guard failure. The captured collection ID is set in local scope before use, preventing a stale environment variable from redirecting an operation.

The following complete request table comes directly from the corrected collection and saved Newman executions. Expected and actual status are shown together; JSON values are preserved with whitespace reformatted for readability, or concise HTML-error text is shown. All ten counted assertion blocks passed; each block can contain several field checks.
#include "generated/api-1.typ"

#pagebreak(weak:true)
== 10.2 Deletion, negative checks and final state
#include "generated/api-2.typ"
The independent GET following PUT confirms persistence, rather than relying only on an echoed update response. The last GET confirms that rejected creation and cleanup leave the original ID set intact. Error assertions inspect actual HTML text instead of assuming JSON. The successful execution has *10 HTTP requests, 10 counted assertion blocks, zero failures*.

== 10.3 Fail-closed verification and isolation
The helper changes to a fresh disposable directory before importing the pinned app, checks PRAGMA database_list against the exact expected temporary tasks.db and refuses to serve an outside database. A stop-file mechanism shuts down the server before disposing the engine and removing that verified directory.

A controlled copy intentionally omitted the creation title while carrying a stale sentinel ID. Newman executed five HTTP requests, reported the expected creation assertion failure and sent no task-specific GET/PUT/DELETE. The sentinel remained unchanged and was then deleted with 204. A guard-only check with an empty collection ID and stale environment ID sent zero HTTP requests and reported one expected pre-request failure. These are safety demonstrations, excluded from normal functional pass rates.

The corrected ten-request run's abrupt Ctrl+C termination prevented an independent cleanup record. A separate final-helper startup/stop-file record proves graceful removal for that check. Do not transfer that proof retrospectively to the earlier terminated process. The original eight-request successful report remains unchanged and is not relabeled as ten requests.

#source("evidence/postman/verification_corrected/README.md")
#source("tests/postman/TaskManager_API_Testing_Collection.json")

#pagebreak(weak:true)
== 10.4 Actual Newman evidence excerpt
#include "generated/newman-excerpt.typ"
#text(size:8.5pt)[Formatted verbatim request/assertion lines from the saved console output. This is an excerpt, not a newly captured terminal screenshot. The full original output includes a Node deprecation warning and execution summary.]
#source("evidence/postman/verification_corrected/newman-console.txt")
Newman 6.2.3 ran the collection and exported machine-readable results. The official #link("https://learning.postman.com/docs/reference/newman-cli/command-line-integration-with-newman/")[Newman CLI documentation] describes collection execution and reporters. Actual metrics above are from this repository's saved JSON, not from tool documentation. The separate deadline-clearing reproduction corroborates BUG-005 and retains its inferred requirement limitation.

#section("11. Task 6 — JMeter performance testing")
== 11.1 Experimental design
The objective was to compare response behavior under five and twenty concurrent readers with otherwise comparable settings. One parameterized JMX uses a thread group, an HTTP GET /tasks sampler, HTTP 200 assertion and constant timer. Both final runs use a five-second ramp-up, twenty loops per user and 350 ms pacing. The dataset is an empty task list on the isolated localhost application, with no simultaneous Postman writes.

JMeter 5.6.3 ran non-interactively on Ahmad's Windows environment with Java 27.0.1.1. The local development server and network path are part of the measured setup. The recorded JTL allThreads maxima reach five and twenty; this verifies overlap was achieved, not sustained peak concurrency over the entire ramp-up. The official #link("https://jmeter.apache.org/usermanual/component_reference.html")[JMeter component reference] describes thread groups, timers and response assertions; these configured values were read from the actual JMX.

#tbl("Final comparable JMeter settings and independently recalculated results",([Metric / setting],[5 users],[20 users]),(
([Endpoint / method],[GET /tasks],[GET /tasks]),([Ramp-up / loops per user],[5 s / 20],[5 s / 20]),([Constant timer / assertion],[350 ms / HTTP 200],[350 ms / HTTP 200]),([Samples],[100],[400]),([Maximum active threads],[5],[20]),([Mean response time],[21.23 ms],[22.82 ms]),([Throughput],[9.5639 requests/s],[35.4925 requests/s]),([Errors / error rate],[0 / 0%],[0 / 0%]),([Nearest-rank p95],[31 ms],[38 ms]),([Minimum / maximum],[6 / 248 ms],[9 / 140 ms]),([Observed sample window],[10.456 s],[11.270 s])),widths:(1fr,44mm,44mm))

== 11.2 Metric definitions
Mean is the arithmetic average of JTL elapsed values. Throughput is sample count divided by the interval from the earliest timestamp to the latest sample completion. Error rate counts unsuccessful samples. Nearest-rank p95 selects sorted elapsed value at rank ceil(0.95 × sample count). The archived dashboard uses interpolation, so its percentile can differ without contradicting the nearest-rank calculation.
#source("tests/jmeter/TaskManager_Load_Test.jmx")
#source("evidence/jmeter/performance_comparison.md")

#pagebreak(weak:true)
== 11.3 Comparison and interpretation
#photo("performance-comparison.svg",[New charts derived from final raw JTLs only. They are analytical visualizations, not original JMeter dashboard screenshots.])
With four times the configured users, observed throughput increased approximately 3.71 times, while mean response time rose 1.59 ms (about 7.49%) and p95 rose 7 ms. Both runs had zero failed samples. The five-user maximum of 248 ms occurred on its first sample, consistent with a startup effect; it is not evidence of a measured root cause.

These results support that the recorded local read-only workload completed without HTTP/assertion failures. They do not establish maximum capacity, long-duration stability, production scaling or statistically reliable performance guarantees. There is one final run per workload, a tiny empty-list payload and no write contention or remote-network variation.

Earlier unpaced experiments reached only one and two active threads because fast iterations finished during ramp-up. Those results remain under `evidence/jmeter/exploratory_unpaced/` and are excluded from the final comparison. Adding the same timer to both final workloads made their concurrency meaningful without changing the endpoint or dataset.

== 11.4 Archived dashboard evidence
The original dashboard archives are preserved at #repo("evidence/jmeter/report_5_users.zip") and #repo("evidence/jmeter/report_20_users.zip"). Their index pages and statistics are retained with their original assets. Appendix C includes a later browser rendering of the preserved dashboard, explicitly labeled as such. It is a view of existing evidence, not a fresh load execution.

The final raw results are #repo("evidence/jmeter/results_5_users.jtl") and #repo("evidence/jmeter/results_20_users.jtl"). Their hashes and the original configuration match the previously published branch. No JMeter run was repeated for this report.

#section("12. Task 7 — GitHub collaboration")
== 12.1 Responsibilities and retained history
The team repository is #link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing")[github.com/jordanonlycodes/SQE-TaskManager-Testing]. Each technical contribution used its own branch, review and corrective commits. Merge commits preserve contributor history. No equal contribution percentages are inferred from commit counts.
#tbl("Verified contributor responsibilities",([Member / roll],[GitHub identity],[Meaningful contributions]),(
([Bilal Malik / 24P-3061],[jordanonlycodes],[Project lead; requirements and 30-case design; manual execution; white-box analysis/testing; defect evidence; integration and final documentation.]),
([Fatima Khan / 24P-3048],[fatimaKhan830],[Selenium JavaScript TC-001–TC-003; assertions/waits; isolated lifecycle; corrected runs and preserved screenshots/logs.]),
([Ahmad Ali Shah / 24P-3075],[ahmadalishah0212],[Postman/Newman collection and safety corrections; JMeter plan, experiments, metrics and execution guides.])),widths:(38mm,35mm,1fr))

#tbl("Merged pull requests verified through GitHub metadata",([PR / branch],[Contribution],[Merge commit]),(
([#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/1")[PR #1] / testing/api-performance],[Postman and JMeter; ID guards and isolated helper corrections],[16ecfcf]),
([#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/2")[PR #2] / testing/selenium],[Selenium automation; complete assertions and unique evidence directories],[16e6807]),
([#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/3")[PR #3] / testing/core],[Black-box, white-box, manual evidence and defect reports],[4fc4659]),
([#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/4")[PR #4] / testing/defect-evidence],[Supplementary authentic defect screenshots and provenance links],[76406e1]),
([#link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/pull/5")[PR #5] / docs/final-integration],[Integrated audit, reconciled results and report handoff],[b11a776])),widths:(56mm,1fr,25mm))

== 12.2 Review and correction workflow
The technical review compared implementations with canonical inputs and checked actual artifacts. Corrections strengthened Selenium baselines/refresh assertions and non-overwriting output, and added guarded API IDs, independent update readback and final-state verification. Safety checks were retained separately from functional results. The final integrated audit reconciled metrics, hashes, relative links and coverage boundaries before report generation.

Meaningful retained commits include Bilal's `2b36131`, `3bedd4b`, `dd0e379` and `fdbc544`; Fatima's `b66d11d` and corrected `f8e45f5`; Ahmad's `f73d573`, `fd945f2` and final `541973c`; and integration documentation `7c6e042`. Git history and PR metadata verify authorship and merging. The project review process described in audit records should not be mistaken for a claim that every review was a published GitHub approval.

Repository organization keeps `docs/`, `tests/`, `evidence/` and `report/` separate. Reproduction guides explain dependencies, actual paths, safe database handling and evidence naming. The report branch is a new documentation contribution after baseline b11a776; its PR is not represented as already merged.

#section("13. Task 8 — Overall quality assessment")
The evidence supports basic task lifecycle functionality for the tested inputs: valid creation, retrieval, title editing, deletion, completion/reopening and same-database restart persistence. Direct API title/date/completion replacement also passes the corrected Postman readback checks. This is bounded evidence, not a complete acceptance verdict for every requirement.

Input validation and error handling are the main weaknesses. Null titles and numeric deadlines reach unhandled internal errors. The API permits whitespace-only titles that the UI rejects. Optional-deadline clearing lacks the inferred behavior, and the documented UI deadline operation is unavailable. A successful API collection using valid replacement dates does not test the same null-clearing contract. Similarly, Selenium's three passing UI cases do not validate backend handling of null, numeric or whitespace-only API payloads.

Separation between routes, service and persistence improves testability: the service can be tested with a guarded replacement session factory, and UI/API behavior can be observed independently. Yet the service's None-as-omission convention obscures explicit-null semantics. Complete branch outcomes for one method establish exercised control flow, not adequacy of its requirements or validation policy.

Local read performance was responsive for the two measured workloads, with no sample errors. Its small scope and single-run design prevent capacity or production-readiness claims. Five open findings, incomplete UI/API coverage and evidence limitations should remain visible to a decision-maker.

#tbl("Recommended corrective sequence (all findings remain proposed Medium/P2)",([Order],[Recommendation],[Basis and verification after an agreed fix]),(
([1],[Agree title/date validation policies and enforce them at the API boundary],[BUG-002/003/004: prevent internal errors and inconsistent blank-title handling; rerun the exact null/numeric/three-space inputs with state checks.]),
([2],[Distinguish omitted deadline from explicit null if clearing is accepted],[BUG-005: assert update and subsequent GET both contain null; preserve omission behavior and normal date replacement.]),
([3],[Align deadline UI capabilities and documentation],[BUG-001: add documented create/edit controls or explicitly agree a reduced scope; add future UI deadline cases.]),
([4],[Expand evidence and coverage where needed],[Retain request payloads, synchronized UI/API checkpoints and restart process records; consider invalid PUTs, completed=false API updates, broader types and sustained mixed load.])),widths:(14mm,60mm,1fr))
These recommendations do not change the recorded severity/priority or add cases to the original 30. Any application changes and regression execution belong to future work.

#section("14. Limitations and threats to validity")
== 14.1 Requirements and manual evidence
The baseline is partly inferred. QR-01–QR-05 are proposed policies, and several operational interpretations extend README statements. Failures against them identify quality concerns without falsely creating a contractual requirement. UI deadline functionality is documented but unavailable; no formal UI deadline case exists in the original 30.

Manual Enter, checkbox and refresh actions are partly operator-confirmed. TC-002/003 screenshots contain a Bilal row while their API collections are empty, so they are not one synchronized checkpoint. TC-024 spans original screenshots and retry HTTP records without a unique correlation token. TC-025 has identical reads, the same database path and two startup logs, but no retained PID/stop transcript; full stop/restart is operator-confirmed. Some original request bodies were not saved, including the null PUT; retrospective annotations cannot restore them.

The five supplementary defect images retain their provenance. BUG-001 is a later live observation; BUG-002–BUG-005 are later displays of saved records. The terminal background lowers contrast and screenshots do not replace text evidence. The optional creation-controls screenshot is absent. Original evidence hashes are audit-time integrity snapshots, not proof of capture-time authenticity.

== 14.2 Structural coverage and automation
Five WB tests cover one function's explicit outcomes and five of nine feasible paths. Implicit database failures, rollback, session-leak contracts, explicit completed=False and broader service/API/UI interactions are not fully tested. Original WB isolation cannot be retrospectively certified; the later guarded verification supplies separate evidence.

Selenium covers headless Chrome only. External CDN failure behavior and other engines were not asserted. The initial startup-blocked run remains separate. Recorded functional PASS does not imply screenshots alone prove input/actions; those come from runner assertions and structured observations. Browser-quit error reporting could be more explicit in future cleanup totals.

== 14.3 Environment, performance and generalization
Team environments differ: Arch/Python 3.11.18 versus Windows/Python 3.11.9. The Python 3.14 issue lacks its original traceback. The ten-request API run was abruptly terminated before cleanup could be independently recorded; a later stop-file check demonstrates cleanup for that separate run only.

JMeter tested a local empty-list GET workload twice, without repeated measurements, confidence intervals, large datasets, mixed writes or remote-network conditions. Peak active threads do not mean the maximum was sustained throughout. Exploratory unpaced runs are excluded. No production capacity, security or whole-application coverage conclusion is justified.

#section("15. Conclusion")
The project applied six black-box techniques, explicit basis-path analysis, manual execution, UI automation, API assertions and concurrent read experiments to a pinned Task Manager revision. All 30 formal cases were executed, with 26 PASS and four failures against the supplied quality expectations. A separate documented UI discrepancy brings the defect register to five findings.

The tested ordinary lifecycle and persistence behaviors are supported, while null/type validation, blank-title consistency, deadline clearing and UI deadline management require attention. Passing Selenium and Postman runs provide complementary evidence within their own scope; they do not erase the error-guessing failures. Likewise, 100% coverage of update_task does not establish whole-application correctness.

The repository preserves authentic raw artifacts, historical attempts, corrective work and contribution history. This report completes the requested synthesis with reproducible references, explicit limitations and prioritized improvements. It does not claim defect-free or production-ready software, and submission remains the project lead's responsibility.

= References
The following primary sources were used. Tool documentation supports terminology and tool behavior; project results are cited from saved repository artifacts. No unavailable handout or unverified academic reference is cited.

1. BinaryNectar. *Task Manager source and README*, commit `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`. #link("https://github.com/BinaryNectar/task-manager/tree/83d90a8b6bf970a93028e56f1dbe66926bbbeab0")[Pinned upstream repository].
2. SQE team. *SQE-TaskManager-Testing*, integrated report baseline `b11a776570d5f80af8cd9613484c3a5d5551bb7a`. #link("https://github.com/jordanonlycodes/SQE-TaskManager-Testing/tree/b11a776570d5f80af8cd9613484c3a5d5551bb7a")[Pinned team repository].
3. SQE team. *Final integration audit and report-generation handoff*. #repo("docs/final-integration-audit.md").
4. Selenium project. *Waiting Strategies*. #link("https://www.selenium.dev/documentation/webdriver/waits/")[Official WebDriver documentation]. Consulted 29 November 2026.
5. Postman. *Newman CLI Overview*. #link("https://learning.postman.com/docs/reference/newman-cli/command-line-integration-with-newman/")[Official Newman documentation]. Consulted 29 November 2026; execution version was Newman 6.2.3.
6. Apache Software Foundation. *Apache JMeter User's Manual: Component Reference*. #link("https://jmeter.apache.org/usermanual/component_reference.html")[Official component reference]. Consulted 29 November 2026; execution version was 5.6.3.
7. Coverage.py project. *Branch coverage measurement*. #link("https://coverage.readthedocs.io/en/latest/branch.html")[Official coverage documentation]. Consulted 29 November 2026; measured version 7.17.5.
8. SQE team. *Formal designs, execution ledger, defect register and evidence indexes*. Exact artifact paths are listed in Appendix D and linked throughout the report.

The original assignment handout was unavailable. The eight-task descriptions and mark allocations used for organization were supplied by the project lead; no grade is assigned or predicted.

#pagebreak()
#set page(paper:"a4",flipped:true,margin:(top:20mm,bottom:18mm,left:17mm,right:17mm))
= Appendix A — Full requirements traceability
The following matrix preserves the original core mapping. Statements about gaps in it describe the 30-case scope. The following integrated table records complementary partner coverage, including normal API deadline replacement; it does not alter canonical IDs or imply full UI/API coverage.
#include "generated/traceability.typ"
#include "generated/integrated-trace.typ"
#pagebreak()
#set page(paper:"a4",flipped:false,margin:(top:21mm,bottom:20mm,left:19mm,right:19mm))
= Appendix B — Safe reproduction and repository use
These commands are supplied for future authorized reproduction; none was executed as a test during report generation. Keep original evidence intact and use fresh output paths. The original application is a separate checkout at the pinned revision. Do not run upstream or archived destructive fixtures against saved databases.

== B.1 Read-only verification and environment inspection
```bash
cd /home/jordan/Desktop/SQE/SQE-TaskManager-Testing
python scripts/audit_core_evidence.py
source /home/jordan/Desktop/SQE/task-manager/.venv311/bin/activate
uv pip show --python "$VIRTUAL_ENV/bin/python" Flask Werkzeug SQLAlchemy pytest coverage
```
The first command validates artifacts without starting the application. Full manual commands, actual ID capture and TC-025 same-database restart instructions are in #repo("tests/manual/execution-guide.md"). Guarded WB setup requires the complete marker/path sequence in #repo("tests/whitebox/README.md"); do not execute the test module directly from an existing database directory.

== B.2 Selenium with fresh per-case databases
```bash
cd /home/jordan/Desktop/SQE/SQE-TaskManager-Testing/tests/selenium
npm ci
TASK_MANAGER_APP_PATH=/home/jordan/Desktop/SQE/task-manager \
TASK_MANAGER_PYTHON=/home/jordan/Desktop/SQE/task-manager/.venv311/bin/python \
npm test
```
Use a supported Node version from the lockfile (`^22.23.4`, `^24.22.1` or `>=26.12.1`) and compatible Chrome. The runner creates unique evidence directories; new results must not be assumed to equal the recorded final run.

== B.3 API and performance
Follow #repo("TESTING.md") to start the guarded helper in one terminal, confirm its resolved temporary database and execute the corrected collection in another. Preserve output under a new directory. The complete guide includes Windows commands and graceful stop-file cleanup; paths must be adapted to the host.
```bash
newman run tests/postman/TaskManager_API_Testing_Collection.json \
  --reporters cli,json --reporter-json-export NEW_RUN/newman-results.json
jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=5 -Jloops=20 \
  -l NEW_RUN/results_5_users.jtl -j NEW_RUN/jmeter_5_users.log
jmeter -n -t tests/jmeter/TaskManager_Load_Test.jmx -Jusers=20 -Jloops=20 \
  -l NEW_RUN/results_20_users.jtl -j NEW_RUN/jmeter_20_users.log
```
NEW_RUN denotes a fresh directory, not a literal existing evidence path. Start a new isolated server with an empty dataset for performance, and stop competing writes. Intentional fail-closed verification has its own directory and expected nonzero Newman outcome.

#section("Appendix C — Supplementary preserved dashboard evidence")
The following image is a later browser rendering of the archived 20-user JMeter HTML report. It is generated only by opening the preserved archive locally; no requests were sent to Task Manager and no load was rerun. The archive's displayed statistics use its own formatting and percentile method. The report's analytical charts and table use the independently recalculated raw-JTL metrics.
#photo("jmeter-20-dashboard.png",[Later rendering of preserved JMeter report_20_users.zip/index.html; authentic archived report content, not an original-run screenshot or a new experiment.])
#source("evidence/jmeter/report_20_users.zip")
A formatted extract of the archive's original statistics is provided below for readable comparison. This remains an excerpt, not a screenshot.
#include "generated/dashboard-stats.typ"

#section("Appendix D — Artifact index and assignment checklist")
== D.1 Stable artifact paths
All paths below are relative to the team repository. Links use the pinned integrated baseline, so they remain meaningful if main changes. The PDF embeds its figures and screenshots and opens without these local files. Full raw evidence remains in the established evidence directories rather than duplicated into this report.
#include "generated/artifact-index.typ"

#pagebreak()
== D.2 Assignment compliance checklist
#tbl("Eight-task mapping for evaluator navigation",([Task / allocation],[Report location],[Included artifact or explanation]),(
([Task 1 / 35],[Sections 4–5; Appendix A],[12 FRs, 8 scenarios, 30 cases, six techniques with derivation, inputs and expected results.]),
([Task 2 / 10],[Section 6],[Original function, CFG, nodes/edges, three complexity methods, five basis paths and tests, measured coverage.]),
([Task 3 / 10],[Sections 7–8],[All 30 actual outcomes/verdicts and evidence links; five reproducible defect reports with authentic images.]),
([Task 4 / 15],[Section 9],[Three canonical JavaScript Selenium cases, waits, assertions, safety, final report/log and three screenshots.]),
([Task 5 / 10],[Section 10],[Ten API requests, dynamic IDs, positive/negative status/field checks, Newman evidence and safety separation.]),
([Task 6 / 10],[Section 11; Appendix C],[Comparable 5/20-user plan, raw metrics, charts, archived dashboard and scoped interpretation.]),
([Task 7 / 5],[Section 12; Appendix B],[Contribution matrix, feature branches, five merged PRs, meaningful commits and safe reproduction guides.]),
([Task 8 / 5],[Executive summary; Sections 13–15],[Integrated quality assessment, limitations, recommendations and conclusion in this final report.])),widths:(30mm,37mm,1fr))
Allocations reproduce the supplied assignment structure; they are not awarded or predicted marks. The project lead must review the final PDF and follow the university's submission process. No assignment submission has been performed by report generation.
