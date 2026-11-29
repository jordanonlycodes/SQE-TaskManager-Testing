"use strict";

const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const fs = require("node:fs/promises");
const os = require("node:os");
const path = require("node:path");
const net = require("node:net");
const { spawn, execFileSync } = require("node:child_process");
const { Builder, By, Key } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

const TEST_DIR = __dirname;
const REPO_DIR = path.resolve(TEST_DIR, "..", "..");
const EVIDENCE_ROOT = process.env.TASK_MANAGER_EVIDENCE_DIR
  ? path.resolve(process.env.TASK_MANAGER_EVIDENCE_DIR)
  : path.join(REPO_DIR, "evidence", "selenium");
const RUNS_DIR = path.join(EVIDENCE_ROOT, "runs");
const APP_DIR = process.env.TASK_MANAGER_APP_PATH
  ? path.resolve(process.env.TASK_MANAGER_APP_PATH)
  : path.resolve(REPO_DIR, "..", "app");
const PYTHON = process.env.TASK_MANAGER_PYTHON
  ? path.resolve(process.env.TASK_MANAGER_PYTHON)
  : path.join(APP_DIR, process.platform === "win32" ? ".venv\\Scripts\\python.exe" : ".venv/bin/python");
const PORT = Number.parseInt(process.env.TASK_MANAGER_TEST_PORT || "5000", 10);
const BASE_URL = `http://127.0.0.1:${PORT}`;
const WAIT_MS = 10_000;
const OBSERVATION_MS = 1_000;
const POLL_MS = 100;

const cases = [
  {
    id: "TC-001", requirement: "FR-01, FR-02", scenario: "TS-01", technique: "Equivalence Partitioning",
    type: "Positive", preconditions: "Isolated app; browser ready and version recorded; no existing Bilal task; record GET /tasks baseline.", input: "Bilal", steps: ["Open the application", "Enter Bilal", "Press Enter", "Verify exactly one new unchecked Bilal row", "Refresh and verify persistence", "Verify backend record fields"],
    expected: "Exactly one new Bilal task is persisted with completed=false.",
    async run({ driver, baseline }) {
      assert.equal(baseline.backend.some((task) => task.title === "Bilal"), false, "Precondition: baseline has no Bilal task");
      const input = await driver.findElement(By.id("task-title"));
      assert.equal(await input.getAttribute("value"), "", "Input starts empty");
      await input.sendKeys("Bilal", Key.ENTER);
      await driver.wait(async () => (await fetchTasks()).length === baseline.backend.length + 1, WAIT_MS, "Backend did not contain exactly one added task");
      const afterCreate = await fetchTasks();
      const newTasks = afterCreate.filter((task) => !baseline.backendIds.includes(task.id));
      assert.equal(newTasks.length, 1, "Exactly one new backend task ID must be created (prevents duplicate creation passing)");
      const created = newTasks[0];
      assert.equal(afterCreate.length, baseline.backend.length + 1, "Backend task count increases by exactly one");
      assert.equal(created.title, "Bilal", "Backend title matches the submitted title");
      assert.equal(created.completed, false, "Backend task is incomplete");
      assert.equal(created.deadline, null, "Backend deadline uses the expected default");
      assert.deepEqual(afterCreate.filter((task) => task.title === "Bilal").map((task) => task.id), [created.id], "There is exactly one Bilal task");
      await waitForUIEqual(driver, afterCreate);
      let rendered = await getRenderedTasks(driver);
      const row = rendered.find((task) => task.id === created.id);
      assert.ok(row, "Created task appears in the UI");
      assert.equal(row.title, "Bilal", "Rendered title matches");
      assert.equal(row.completed, false, "Created checkbox is unchecked");
      assert.equal(row.checkboxId, `chk-${created.id}`, "Checkbox ID maps to the created task ID");

      await driver.navigate().refresh();
      await waitForUIEqual(driver, afterCreate);
      rendered = await getRenderedTasks(driver);
      const persisted = rendered.find((task) => task.id === created.id);
      assert.ok(persisted, "Created task persists after refresh");
      assert.equal(persisted.title, "Bilal", "Persisted rendered title matches");
      assert.equal(persisted.completed, false, "Persisted task remains unchecked");
      assert.equal((await fetchTasks()).filter((task) => task.title === "Bilal").length, 1, "Refresh did not duplicate the task");
      return { baseline: snapshot(baseline.backend), afterCreate: snapshot(afterCreate), createdTask: created, renderedBeforeRefresh: row, renderedAfterRefresh: persisted };
    },
  },
  {
    id: "TC-002", requirement: "FR-01 (inferred UI input-validation requirement)", scenario: "TS-01", technique: "Equivalence Partitioning",
    type: "Negative", preconditions: "Isolated app; browser ready and version recorded; record UI and GET /tasks baselines.", input: "", steps: ["Open app and record task rows and GET /tasks", "Clear title field", "Click Add", "Record UI outcome without requiring a validation message", "Refresh and compare backend IDs/count and UI"], expected: "No task is created; no particular native validation message is required.",
    async run({ driver, baseline }) { return rejectBlankTitle({ driver, baseline, testId: this.id, exactInput: "" }); },
  },
  {
    id: "TC-003", requirement: "FR-01 (inferred UI input-validation requirement)", scenario: "TS-01", technique: "Equivalence Partitioning",
    type: "Negative", preconditions: "Isolated app; browser ready and version recorded; record UI and GET /tasks baselines.", input: "   ", steps: ["Open app and record task rows and GET /tasks", "Enter exactly three U+0020 spaces", "Click Add", "Record UI outcome without requiring a validation message", "Refresh and compare backend IDs/count and UI"], expected: "No task is created; no particular native validation message is required.",
    async run({ driver, baseline }) { return rejectBlankTitle({ driver, baseline, testId: this.id, exactInput: "   " }); },
  },
];

function normalizeTasks(tasks) {
  return tasks.map((task) => ({ id: Number(task.id), title: task.title, deadline: task.deadline ?? null, completed: Boolean(task.completed) })).sort((a, b) => a.id - b.id);
}
function ids(tasks) { return normalizeTasks(tasks).map((task) => task.id); }
function snapshot(tasks) { const normalized = normalizeTasks(tasks); return { count: normalized.length, ids: normalized.map((task) => task.id), tasks: normalized }; }
async function fetchTasks() {
  const response = await fetch(`${BASE_URL}/tasks`, { signal: AbortSignal.timeout(WAIT_MS) });
  assert.equal(response.status, 200, `GET /tasks returned HTTP ${response.status}`);
  const tasks = await response.json();
  assert.ok(Array.isArray(tasks), "GET /tasks returns a JSON array");
  return normalizeTasks(tasks);
}
async function getRenderedTasks(driver) {
  const rows = await driver.findElements(By.css("#tasks-list .task-item"));
  const tasks = [];
  for (const row of rows) {
    const checkbox = await row.findElement(By.css('input[type="checkbox"]'));
    const checkboxId = await checkbox.getAttribute("id");
    const match = /^chk-(\d+)$/.exec(checkboxId || "");
    assert.ok(match, `Checkbox ID follows chk-{task.id}; got ${checkboxId}`);
    tasks.push({ id: Number(match[1]), title: await row.findElement(By.css(".task-title")).getText(), completed: await checkbox.isSelected(), checkboxId });
  }
  return tasks.sort((a, b) => a.id - b.id);
}
async function waitForUIEqual(driver, backendTasks) {
  const expected = normalizeTasks(backendTasks).map(({ id, title, completed }) => ({ id, title, completed }));
  await driver.wait(async () => {
    try {
      const actual = (await getRenderedTasks(driver)).map(({ id, title, completed }) => ({ id, title, completed }));
      return JSON.stringify(actual) === JSON.stringify(expected);
    } catch { return false; }
  }, WAIT_MS, "Rendered task list did not match backend task IDs, titles and completion values");
}
async function captureBaseline(driver) {
  const backend = await fetchTasks();
  await waitForUIEqual(driver, backend);
  const ui = await getRenderedTasks(driver);
  return { backend, backendIds: ids(backend), backendCount: backend.length, ui, uiIds: ui.map((task) => task.id), uiCount: ui.length };
}
async function assertUnchangedFor(driver, baseline, testId) {
  const deadline = Date.now() + OBSERVATION_MS;
  await driver.wait(async () => {
    const [backend, ui] = await Promise.all([fetchTasks(), getRenderedTasks(driver)]);
    assert.deepEqual(ids(backend), baseline.backendIds, `${testId}: backend IDs unchanged during observation`);
    assert.equal(backend.length, baseline.backendCount, `${testId}: backend count unchanged during observation`);
    assert.deepEqual(ui.map((task) => task.id), baseline.uiIds, `${testId}: UI IDs unchanged during observation`);
    assert.equal(ui.length, baseline.uiCount, `${testId}: UI count unchanged during observation`);
    assert.deepEqual(ui.map(({ id, title, completed }) => ({ id, title, completed })), baseline.ui.map(({ id, title, completed }) => ({ id, title, completed })), `${testId}: rendered rows stay consistent with baseline`);
    return Date.now() >= deadline;
  }, OBSERVATION_MS + WAIT_MS, `${testId}: list changed during bounded observation`, POLL_MS);
}
async function rejectBlankTitle({ driver, baseline, testId, exactInput }) {
  const input = await driver.findElement(By.id("task-title"));
  assert.equal(await input.getAttribute("value"), "", "Input starts empty");
  if (exactInput) await input.sendKeys(exactInput);
  assert.equal(await input.getAttribute("value"), exactInput, "Input preserves the formal test input exactly");
  await driver.findElement(By.css('#new-task-form button[type="submit"]')).click();
  await assertUnchangedFor(driver, baseline, testId);
  const observed = { duringObservation: { uiCount: await (async () => (await getRenderedTasks(driver)).length)(), backend: snapshot(await fetchTasks()) } };
  await driver.navigate().refresh();
  const afterRefresh = await fetchTasks();
  assert.deepEqual(ids(afterRefresh), baseline.backendIds, `${testId}: backend IDs unchanged after refresh`);
  assert.equal(afterRefresh.length, baseline.backendCount, `${testId}: backend count unchanged after refresh`);
  await waitForUIEqual(driver, afterRefresh);
  const uiAfterRefresh = await getRenderedTasks(driver);
  assert.deepEqual(uiAfterRefresh.map((task) => task.id), baseline.uiIds, `${testId}: rendered task IDs unchanged after refresh`);
  assert.deepEqual(uiAfterRefresh.map(({ id, title, completed }) => ({ id, title, completed })), baseline.ui.map(({ id, title, completed }) => ({ id, title, completed })), `${testId}: rendered list remains consistent after refresh`);
  return { exactInput, baseline: { backend: snapshot(baseline.backend), uiCount: baseline.uiCount, uiIds: baseline.uiIds }, ...observed, afterRefresh: { backend: snapshot(afterRefresh), uiCount: uiAfterRefresh.length, uiIds: uiAfterRefresh.map((task) => task.id) } };
}

function getPythonSource() {
  const appPath = JSON.stringify(APP_DIR);
  return `import sys; sys.path.insert(0, ${appPath}); from app import create_app; create_app().run(host="127.0.0.1", port=${PORT}, debug=False, use_reloader=False, threaded=True)`;
}
async function assertPortFree() {
  const probe = net.createServer();
  await new Promise((resolve, reject) => { probe.once("error", reject); probe.listen(PORT, "127.0.0.1", resolve); });
  await new Promise((resolve, reject) => probe.close((error) => error ? reject(error) : resolve()));
}
async function waitForServer(proc, getOutput, getSpawnError) {
  const deadline = Date.now() + WAIT_MS;
  let lastError;
  while (Date.now() < deadline) {
    if (getSpawnError()) throw new Error(`Could not start Flask: ${getSpawnError().message}`);
    if (proc.exitCode !== null) throw new Error(`Flask exited before readiness. ${getOutput()}`);
    try {
      const response = await fetch(`${BASE_URL}/tasks`, { signal: AbortSignal.timeout(1_000) });
      if (response.ok && Array.isArray(await response.json())) return true;
      lastError = new Error(`Readiness returned HTTP ${response.status}`);
    } catch (error) { lastError = error; }
    await new Promise((resolve) => setTimeout(resolve, POLL_MS));
  }
  throw new Error(`Flask did not become ready at ${BASE_URL}: ${lastError?.message || "timeout"}\n${getOutput()}`);
}
async function startIsolatedApp(testId) {
  await assertPortFree();
  const runtimeDir = await fs.mkdtemp(path.join(os.tmpdir(), `task-manager-selenium-${testId}-`));
  const proc = spawn(PYTHON, ["-c", getPythonSource()], { cwd: runtimeDir, env: { ...process.env, PYTHONDONTWRITEBYTECODE: "1" }, stdio: ["ignore", "pipe", "pipe"] });
  let appOutput = "";
  let spawnError;
  proc.once("error", (error) => { spawnError = error; appOutput += `${error.stack || error.message}\n`; });
  proc.stdout.setEncoding("utf8").on("data", (chunk) => { appOutput += chunk; });
  proc.stderr.setEncoding("utf8").on("data", (chunk) => { appOutput += chunk; });
  const context = { runtimeDir, proc, get appOutput() { return appOutput; }, get spawnError() { return spawnError; }, closePromise: new Promise((resolve) => proc.once("close", (code, signal) => resolve({ code, signal }))) };
  try { await waitForServer(proc, () => appOutput, () => spawnError); return context; }
  catch (error) { await stopAppAndClean(context).catch(() => {}); error.message += `\nFlask output:\n${appOutput}`; throw error; }
}
async function stopAppAndClean(context) {
  if (!context) return { terminated: true, databaseRemoved: true };
  if (context.proc.exitCode === null && context.proc.signalCode === null) context.proc.kill();
  const closed = await Promise.race([context.closePromise, new Promise((resolve) => setTimeout(() => resolve(null), 5_000))]);
  const terminated = Boolean(closed) || context.proc.exitCode !== null || context.proc.signalCode !== null;
  if (!terminated) return { terminated: false, databaseRemoved: false, runtimeDir: context.runtimeDir };
  await fs.rm(context.runtimeDir, { recursive: true, force: true, maxRetries: 20, retryDelay: 250 });
  return { terminated: true, databaseRemoved: true };
}
function newRunId() {
  const timestamp = new Date().toISOString().replace(/[:.]/g, "-");
  return `${timestamp}-${crypto.randomBytes(4).toString("hex")}`;
}
async function createRunDir() {
  await fs.mkdir(RUNS_DIR, { recursive: true });
  for (let attempt = 0; attempt < 5; attempt++) {
    const runId = newRunId();
    const runDir = path.join(RUNS_DIR, runId);
    try { await fs.mkdir(runDir); return { runId, runDir }; }
    catch (error) { if (error.code !== "EEXIST") throw error; }
  }
  throw new Error("Could not allocate a unique evidence run directory");
}
async function captureScreenshot(driver, runDir, testId, status) {
  const filePath = path.join(runDir, `${testId}-${status.toLowerCase()}.png`);
  await fs.writeFile(filePath, Buffer.from(await driver.takeScreenshot(), "base64"), { flag: "wx" });
  return path.relative(REPO_DIR, filePath).replaceAll(path.sep, "/");
}
async function runCase(testCase, runDir) {
  const record = { id: testCase.id, requirement: testCase.requirement, scenario: testCase.scenario, technique: testCase.technique, type: testCase.type, preconditions: testCase.preconditions, input: testCase.input, steps: testCase.steps, expected: testCase.expected, status: "FAIL", startedAt: new Date().toISOString(), screenshot: { status: "NOT_ATTEMPTED" } };
  let appContext;
  let driver;
  let baseline;
  try {
    appContext = await startIsolatedApp(testCase.id);
    record.serverReady = true;
    baseline = await fetchTasks();
    record.backendBaseline = snapshot(baseline);
    const options = new chrome.Options().addArguments("--headless=new", "--window-size=1365,900");
    driver = await new Builder().forBrowser("chrome").setChromeOptions(options).build();
    const capabilities = await driver.getCapabilities();
    record.browser = { name: capabilities.getBrowserName(), version: capabilities.getBrowserVersion() };
    await driver.get(BASE_URL);
    await driver.wait(async () => (await driver.getTitle()) === "Task Manager", WAIT_MS, "Application title not ready");
    await driver.wait(async () => (await driver.findElements(By.id("new-task-form"))).length === 1, WAIT_MS, "Task form not ready");
    await driver.wait(async () => (await driver.findElements(By.id("tasks-list"))).length === 1, WAIT_MS, "Task list not ready");
    const uiBaseline = await getRenderedTasks(driver);
    assert.deepEqual(uiBaseline.map((task) => task.id), ids(baseline), "Initial UI task IDs match backend baseline");
    assert.deepEqual(uiBaseline.map(({ id, title, completed }) => ({ id, title, completed })), baseline.map(({ id, title, completed }) => ({ id, title, completed })), "Initial UI rows match backend fields");
    const baselineState = { backend: baseline, backendIds: ids(baseline), backendCount: baseline.length, ui: uiBaseline, uiIds: uiBaseline.map((task) => task.id), uiCount: uiBaseline.length };
    record.uiBaseline = { count: uiBaseline.length, ids: baselineState.uiIds, tasks: uiBaseline };
    record.actual = await testCase.run({ driver, baseline: baselineState });
    record.status = "PASS";
  } catch (error) {
    record.error = error.stack || error.message || String(error);
    record.status = /Could not start Flask|did not become ready|exited before readiness|chrome|session not created|driver/i.test(record.error) && !record.browser ? "BLOCKED" : "FAIL";
  } finally {
    if (driver) {
      try { record.screenshot.path = await captureScreenshot(driver, runDir, testCase.id, record.status); record.screenshot.status = "CAPTURED"; }
      catch (error) { record.screenshot.status = "FAILED"; record.screenshot.error = error.stack || error.message; }
      try { await driver.quit(); } catch (error) { record.browserCleanupError = error.message; }
    } else { record.screenshot.status = "FAILED"; record.screenshot.error = "Browser session was not available for screenshot capture"; }
    if (appContext && baseline) {
      try {
        const remaining = await fetchTasks();
        const createdIds = remaining.map((task) => task.id).filter((id) => !ids(baseline).includes(id));
        record.cleanup = { ...(record.cleanup || {}), createdIds };
        for (const id of createdIds) {
          const response = await fetch(`${BASE_URL}/tasks/${id}`, { method: "DELETE", signal: AbortSignal.timeout(WAIT_MS) });
          assert.ok(response.status === 204 || response.status === 404, `Cleanup of created task ${id} returned HTTP ${response.status}`);
        }
        const afterCleanup = await fetchTasks();
        assert.deepEqual(ids(afterCleanup), ids(baseline), "Cleanup leaves only baseline task IDs");
        record.cleanup.createdTasksRemoved = true;
      } catch (error) {
        record.cleanupError = error.stack || error.message;
        record.status = "FAIL";
      }
    }
    try {
      const serverCleanup = await stopAppAndClean(appContext);
      record.cleanup = { ...(record.cleanup || {}), ...serverCleanup };
      if (!serverCleanup.terminated) { record.status = "FAIL"; record.cleanupError = "Flask process termination was not confirmed; database directory retained"; }
      record.appLog = appContext?.appOutput;
    } catch (error) { record.cleanupError = error.stack || error.message; record.status = "FAIL"; }
  }
  record.finishedAt = new Date().toISOString();
  console.log(`${record.id} ${record.status} (screenshot ${record.screenshot.status})`);
  if (record.error) console.error(record.error);
  return record;
}

async function main() {
  assert.ok(await fs.stat(APP_DIR).then((s) => s.isDirectory()).catch(() => false), `Application checkout not found: ${APP_DIR}`);
  assert.ok(await fs.stat(PYTHON).then((s) => s.isFile()).catch(() => false), `Python interpreter not found: ${PYTHON}`);
  assert.ok(Number.isInteger(PORT) && PORT > 0 && PORT <= 65535, `Invalid test port: ${PORT}`);
  const appCommit = execFileSync("git", ["-C", APP_DIR, "rev-parse", "HEAD"], { encoding: "utf8" }).trim();
  const { runId, runDir } = await createRunDir();
  console.log(`Evidence directory: ${path.relative(REPO_DIR, runDir).replaceAll(path.sep, "/")}`);
  const results = [];
  for (const testCase of cases) results.push(await runCase(testCase, runDir));
  const report = {
    assignment: "SQE Assignment 3 — Task 4: Selenium Web Automation", runId, runDirectory: path.relative(REPO_DIR, runDir).replaceAll(path.sep, "/"), executedAt: new Date().toISOString(),
    application: { repository: "BinaryNectar/task-manager", commit: appCommit, baseUrl: BASE_URL },
    runtime: { node: process.version, pythonVersion: execFileSync(PYTHON, ["--version"], { encoding: "utf8" }).trim() },
    summary: { total: results.length, passed: results.filter((r) => r.status === "PASS").length, failed: results.filter((r) => r.status === "FAIL").length, blocked: results.filter((r) => r.status === "BLOCKED").length, screenshotFailures: results.filter((r) => r.screenshot.status === "FAILED").length, cleanupFailures: results.filter((r) => r.cleanup?.terminated === false || r.cleanupError).length },
    results,
    defects: results.some((r) => r.status === "FAIL") ? results.filter((r) => r.status === "FAIL").map((r) => `${r.id}: ${r.error || r.cleanupError}`) : [],
    executionBlockers: results.filter((r) => r.status === "BLOCKED").map((r) => `${r.id}: ${r.error}`),
    limitations: ["jsDelivr styling and icons are not asserted.", "Each case uses a fresh temporary SQLite database that is removed only after Flask termination is confirmed.", "Chrome headless was exercised; other browser engines were not covered."],
  };
  const reportPath = path.join(runDir, "test-report.json");
  const logPath = path.join(runDir, "execution.log");
  await fs.writeFile(reportPath, `${JSON.stringify(report, null, 2)}\n`, { encoding: "utf8", flag: "wx" });
  const lines = [`SQE Assignment 3 Task 4 Selenium run — ${report.executedAt}`, `Run ID: ${runId}`, `Evidence directory: ${report.runDirectory}`, `Application: ${BASE_URL}`, `Application Git commit: ${appCommit}`, `Node: ${process.version}`, `Python: ${report.runtime.pythonVersion}`, ...results.map((r) => `${r.id} ${r.status}; input=${JSON.stringify(r.input)}; actual=${JSON.stringify(r.actual)}; screenshot=${r.screenshot.status}${r.screenshot.path ? ` (${r.screenshot.path})` : ""}${r.error ? `; error=${r.error.split("\n")[0]}` : ""}`), `Summary: ${report.summary.passed}/${report.summary.total} passed; ${report.summary.failed} failed; ${report.summary.blocked} blocked; ${report.summary.screenshotFailures} screenshot failures; ${report.summary.cleanupFailures} cleanup failures`, `Report: ${path.relative(REPO_DIR, reportPath).replaceAll(path.sep, "/")}`];
  await fs.writeFile(logPath, `${lines.join("\n")}\n`, { encoding: "utf8", flag: "wx" });
  console.log(lines.join("\n"));
  if (report.summary.failed + report.summary.blocked + report.summary.cleanupFailures > 0) process.exitCode = 1;
}
main().catch((error) => { console.error(error.stack || error.message || String(error)); process.exitCode = 1; });
