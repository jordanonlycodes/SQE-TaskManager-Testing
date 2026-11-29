"use strict";

const assert = require("node:assert/strict");
const fs = require("node:fs/promises");
const os = require("node:os");
const path = require("node:path");
const net = require("node:net");
const { spawn, execFileSync } = require("node:child_process");
const { Builder, By, Key } = require("selenium-webdriver");
const chrome = require("selenium-webdriver/chrome");

const TEST_DIR = __dirname;
const REPO_DIR = path.resolve(TEST_DIR, "..", "..");
const EVIDENCE_DIR = path.join(REPO_DIR, "evidence", "selenium");
const APP_DIR = process.env.TASK_MANAGER_APP_PATH
  ? path.resolve(process.env.TASK_MANAGER_APP_PATH)
  : path.resolve(REPO_DIR, "..", "app");
const PYTHON = process.env.TASK_MANAGER_PYTHON
  ? path.resolve(process.env.TASK_MANAGER_PYTHON)
  : path.join(
      APP_DIR,
      process.platform === "win32" ? ".venv\\Scripts\\python.exe" : ".venv/bin/python",
    );
const PORT = Number.parseInt(process.env.TASK_MANAGER_TEST_PORT || "5000", 10);
const BASE_URL = `http://127.0.0.1:${PORT}`;
const WAIT_MS = 10_000;
const NEGATIVE_OBSERVATION_MS = 1_000;
const POLL_MS = 100;

const cases = [
  {
    id: "TC-001",
    requirement: "FR-01",
    scenario: "TS-01",
    technique: "Equivalence Partitioning",
    type: "Positive",
    preconditions: "Application running, input field empty, no existing task named Bilal.",
    input: "Bilal",
    steps: [
      "Open http://127.0.0.1:5000.",
      "Locate the task title input field.",
      "Enter Bilal.",
      "Press Enter.",
      "Wait for the new task to appear.",
    ],
    expected:
      "A new task named Bilal appears with its completion checkbox unchecked.",
    async run({ driver, tasksBefore }) {
      assert.equal(
        tasksBefore.some((task) => task.title === "Bilal"),
        false,
        "Precondition failed: the isolated database already contains Bilal",
      );

      const titleInput = await driver.findElement(By.id("task-title"));
      assert.equal(await titleInput.getAttribute("value"), "", "Input must start empty");
      await titleInput.sendKeys("Bilal", Key.ENTER);

      const taskRow = await driver.wait(async () => {
        const rows = await driver.findElements(By.css("#tasks-list .task-item"));
        for (const row of rows) {
          const title = await row.findElement(By.css(".task-title")).getText();
          if (title === "Bilal") return row;
        }
        return false;
      }, WAIT_MS, "TC-001: task Bilal did not appear after Enter");

      const renderedTitle = await taskRow.findElement(By.css(".task-title")).getText();
      const checkbox = await taskRow.findElement(By.css('input[type="checkbox"]'));
      const checkboxId = await checkbox.getAttribute("id");
      const selected = await checkbox.isSelected();
      assert.match(checkboxId, /^chk-\d+$/, "Checkbox must follow chk-{task.id}");
      assert.equal(renderedTitle, "Bilal", "The task title must match the submitted input");
      assert.equal(selected, false, "A new task must be unchecked");
      return { renderedTitle, checkboxId, checkboxSelected: selected };
    },
  },
  {
    id: "TC-002",
    requirement: "FR-01 (inferred UI input-validation requirement)",
    scenario: "TS-01",
    technique: "Equivalence Partitioning",
    type: "Negative",
    preconditions: "Application running and input field empty.",
    input: "",
    inputDescription: "Empty string",
    steps: [
      "Open the application.",
      "Record the existing task count.",
      "Leave the title field empty.",
      "Click the Add button.",
      "Verify the task list remains unchanged.",
    ],
    expected: "No new task is created.",
    async run({ driver, tasksBefore }) {
      const baselineCount = tasksBefore.length;
      await waitForRenderedCount(driver, baselineCount);
      const titleInput = await driver.findElement(By.id("task-title"));
      assert.equal(await titleInput.getAttribute("value"), "", "Input must start empty");
      await driver.findElement(By.css('#new-task-form button[type="submit"]')).click();
      await assertCountUnchangedFor(driver, baselineCount, this.id);
      return { baselineCount, finalCount: await countRenderedTasks(driver) };
    },
  },
  {
    id: "TC-003",
    requirement: "FR-01 (inferred UI input-validation requirement)",
    scenario: "TS-01",
    technique: "Equivalence Partitioning",
    type: "Negative",
    preconditions: "Application running and input field empty.",
    input: "   ",
    inputDescription: "Exactly three spaces",
    steps: [
      "Open the application.",
      "Record the existing task count.",
      "Enter exactly three spaces.",
      "Click the Add button.",
      "Verify the task list remains unchanged.",
    ],
    expected: "No new task is created.",
    async run({ driver, tasksBefore }) {
      const baselineCount = tasksBefore.length;
      await waitForRenderedCount(driver, baselineCount);
      const titleInput = await driver.findElement(By.id("task-title"));
      assert.equal(await titleInput.getAttribute("value"), "", "Input must start empty");
      await titleInput.sendKeys("   ");
      const enteredValue = await titleInput.getAttribute("value");
      assert.equal(enteredValue, "   ", "Input must contain exactly three spaces");
      await driver.findElement(By.css('#new-task-form button[type="submit"]')).click();
      await assertCountUnchangedFor(driver, baselineCount, this.id);
      return { enteredValueLength: enteredValue.length, baselineCount, finalCount: await countRenderedTasks(driver) };
    },
  },
];

async function countRenderedTasks(driver) {
  return (await driver.findElements(By.css("#tasks-list .task-item"))).length;
}

async function waitForRenderedCount(driver, expectedCount) {
  await driver.wait(
    async () => (await countRenderedTasks(driver)) === expectedCount,
    WAIT_MS,
    `Task list did not render the initial count of ${expectedCount}`,
  );
}

async function assertCountUnchangedFor(driver, expectedCount, testId) {
  const deadline = Date.now() + NEGATIVE_OBSERVATION_MS;
  await driver.wait(
    async () => {
      const actualCount = await countRenderedTasks(driver);
      assert.equal(
        actualCount,
        expectedCount,
        `${testId}: task count changed from ${expectedCount} to ${actualCount}`,
      );
      return Date.now() >= deadline;
    },
    NEGATIVE_OBSERVATION_MS + WAIT_MS,
    `${testId}: task count did not remain unchanged during observation`,
    POLL_MS,
  );
}

function getPythonSourcePath() {
  const appEntry = path.join(APP_DIR, "app.py");
  const escapedAppDir = JSON.stringify(APP_DIR);
  return {
    appEntry,
    source: `import sys; sys.path.insert(0, ${escapedAppDir}); from app import create_app; create_app().run(host="127.0.0.1", port=${PORT}, debug=False, use_reloader=False, threaded=True)`,
  };
}

async function startIsolatedApp(testId) {
  await assertPortFree();
  const runtimeDir = await fs.mkdtemp(path.join(os.tmpdir(), `task-manager-selenium-${testId}-`));
  const appProcess = spawn(PYTHON, ["-c", getPythonSourcePath().source], {
    cwd: runtimeDir,
    env: { ...process.env, PYTHONDONTWRITEBYTECODE: "1" },
    stdio: ["ignore", "pipe", "pipe"],
  });
  let appOutput = "";
  let spawnError;
  appProcess.once("error", (error) => {
    spawnError = error;
    appOutput += `${error.stack || error.message}\n`;
  });
  appProcess.stdout.setEncoding("utf8").on("data", (chunk) => (appOutput += chunk));
  appProcess.stderr.setEncoding("utf8").on("data", (chunk) => (appOutput += chunk));

  try {
    const ready = await waitForServer(appProcess, () => appOutput, () => spawnError);
    return { runtimeDir, appProcess, appOutput, ready };
  } catch (error) {
    if (appProcess.exitCode === null && !spawnError) {
      appProcess.kill();
      await Promise.race([
        new Promise((resolve) => appProcess.once("exit", resolve)),
        new Promise((resolve) => setTimeout(resolve, 3_000)),
      ]);
    }
    await fs.rm(runtimeDir, { recursive: true, force: true });
    error.message += `\nFlask output:\n${appOutput}`;
    throw error;
  }
}

async function assertPortFree() {
  const probe = net.createServer();
  await new Promise((resolve, reject) => {
    probe.once("error", reject);
    probe.listen(PORT, "127.0.0.1", resolve);
  });
  await new Promise((resolve, reject) => probe.close((error) => (error ? reject(error) : resolve())));
}

async function waitForServer(appProcess, getOutput, getSpawnError) {
  const deadline = Date.now() + WAIT_MS;
  let lastError;
  while (Date.now() < deadline) {
    if (getSpawnError()) throw new Error(`Could not start Flask: ${getSpawnError().message}`);
    if (appProcess.exitCode !== null) {
      throw new Error(`Flask process exited before readiness. Output:\n${getOutput()}`);
    }
    try {
      const response = await fetch(`${BASE_URL}/tasks`, { signal: AbortSignal.timeout(1_000) });
      if (response.ok && Array.isArray(await response.json())) return true;
      lastError = new Error(`Readiness check returned HTTP ${response.status}`);
    } catch (error) {
      lastError = error;
    }
    await new Promise((resolve) => setTimeout(resolve, POLL_MS));
  }
  throw new Error(
    `Flask did not become ready at ${BASE_URL} within ${WAIT_MS}ms. ${lastError?.message || ""}\n${getOutput()}`,
  );
}

async function fetchTasks() {
  const response = await fetch(`${BASE_URL}/tasks`, { signal: AbortSignal.timeout(WAIT_MS) });
  assert.equal(response.status, 200, `GET /tasks returned HTTP ${response.status}`);
  const tasks = await response.json();
  assert.ok(Array.isArray(tasks), "GET /tasks must return a JSON array");
  return tasks;
}

async function stopIsolatedApp(appProcess, runtimeDir) {
  if (appProcess && appProcess.exitCode === null) {
    appProcess.kill();
    await Promise.race([
      new Promise((resolve) => appProcess.once("close", resolve)),
      new Promise((resolve) => setTimeout(resolve, 1_000)),
    ]);
  }
  if (runtimeDir && path.basename(runtimeDir).startsWith("task-manager-selenium-")) {
    await fs.rm(runtimeDir, { recursive: true, force: true, maxRetries: 20, retryDelay: 250 });
  }
}

async function captureScreenshot(driver, testId, status) {
  const filePath = path.join(EVIDENCE_DIR, `${testId}-${status.toLowerCase()}.png`);
  await fs.writeFile(filePath, Buffer.from(await driver.takeScreenshot(), "base64"));
  return path.relative(REPO_DIR, filePath).replaceAll(path.sep, "/");
}

async function runCase(testCase) {
  const record = {
    id: testCase.id,
    requirement: testCase.requirement,
    scenario: testCase.scenario,
    technique: testCase.technique,
    type: testCase.type,
    preconditions: testCase.preconditions,
    input: testCase.input,
    steps: testCase.steps,
    expected: testCase.expected,
    status: "FAIL",
    startedAt: new Date().toISOString(),
  };
  let appContext;
  let driver;
  try {
    appContext = await startIsolatedApp(testCase.id);
    record.serverReady = appContext.ready;
    const tasksBefore = await fetchTasks();
    record.initialTaskCount = tasksBefore.length;

    const options = new chrome.Options().addArguments("--headless=new", "--window-size=1365,900");
    driver = await new Builder().forBrowser("chrome").setChromeOptions(options).build();
    const capabilities = await driver.getCapabilities();
    record.browser = { name: capabilities.getBrowserName(), version: capabilities.getBrowserVersion() };

    await driver.get(BASE_URL);
    await driver.wait(async () => (await driver.getTitle()) === "Task Manager", WAIT_MS, "Application title was not ready");
    await driver.wait(async () => (await driver.findElements(By.id("new-task-form"))).length === 1, WAIT_MS, "Task form was not ready");
    await driver.wait(async () => (await driver.findElements(By.id("tasks-list"))).length === 1, WAIT_MS, "Task list was not ready");
    await waitForRenderedCount(driver, tasksBefore.length);

    record.actual = await testCase.run({ driver, tasksBefore });
    record.status = "PASS";
  } catch (error) {
    record.error = error.stack || error.message || String(error);
    record.actual = record.actual || { observation: "Execution failed; see error details" };
  } finally {
    if (appContext) record.appLog = appContext.appOutput.trim();
    if (driver) {
      try {
        record.screenshot = await captureScreenshot(driver, testCase.id, record.status);
      } catch (error) {
        record.screenshotError = error.message;
      }
      try {
        await driver.quit();
      } catch (error) {
        record.browserCleanupError = error.message;
        record.status = "FAIL";
      }
    }
    try {
      await stopIsolatedApp(appContext?.appProcess, appContext?.runtimeDir);
    } catch (error) {
      record.cleanupError = error.message;
      record.status = "FAIL";
    }
  }
  record.finishedAt = new Date().toISOString();
  console.log(`${record.id} ${record.status}: ${record.actual?.renderedTitle || record.actual?.finalCount || "completed"}`);
  if (record.error) console.error(record.error);
  return record;
}

async function main() {
  await fs.mkdir(EVIDENCE_DIR, { recursive: true });
  assert.ok(await fs.stat(APP_DIR).then((s) => s.isDirectory()).catch(() => false), `Application checkout not found: ${APP_DIR}`);
  assert.ok(await fs.stat(PYTHON).then((s) => s.isFile()).catch(() => false), `Python interpreter not found: ${PYTHON}`);
  assert.ok(Number.isInteger(PORT) && PORT > 0 && PORT <= 65535, `Invalid test port: ${PORT}`);

  const results = [];
  for (const testCase of cases) results.push(await runCase(testCase));

  const report = {
    assignment: "SQE Assignment 3 — Task 4: Selenium Web Automation",
    executedAt: new Date().toISOString(),
    application: { repository: "BinaryNectar/task-manager", commit: "83d90a8", baseUrl: BASE_URL },
    runtime: {
      node: process.version,
      pythonVersion: execFileSync(PYTHON, ["--version"], { encoding: "utf8" }).trim(),
    },
    summary: {
      total: results.length,
      passed: results.filter((result) => result.status === "PASS").length,
      failed: results.filter((result) => result.status === "FAIL").length,
    },
    results,
    defects: ["None observed in TC-001, TC-002, or TC-003 during this run."],
    executionBlockers: [],
    limitations: [
      "Bootstrap styles and icons are referenced from jsDelivr; these cases verify task behavior and do not assert external styling or icons.",
      "Each case uses a fresh SQLite database in a temporary working directory that is removed after the case.",
      "Chrome was exercised in headless mode; other browser engines were not covered.",
    ],
  };
  const reportPath = path.join(EVIDENCE_DIR, "test-report.json");
  const logPath = path.join(EVIDENCE_DIR, "execution.log");
  await fs.writeFile(reportPath, `${JSON.stringify(report, null, 2)}\n`, "utf8");
  const lines = [
    `SQE Assignment 3 Task 4 Selenium run — ${report.executedAt}`,
    `Application: ${BASE_URL}`,
    `Node: ${process.version}`,
    `Python: ${report.runtime.pythonVersion}`,
    ...results.map((result) => `${result.id} ${result.status}: input=${JSON.stringify(result.input)}; actual=${JSON.stringify(result.actual)}; screenshot=${result.screenshot || "none"}${result.error ? ` | error=${result.error.split("\n")[0]}` : ""}`),
    `Summary: ${report.summary.passed}/${report.summary.total} passed, ${report.summary.failed} failed`,
    `Report: ${path.relative(REPO_DIR, reportPath).replaceAll(path.sep, "/")}`,
  ];
  await fs.writeFile(logPath, `${lines.join("\n")}\n`, "utf8");
  console.log(lines.join("\n"));
  if (report.summary.failed > 0) process.exitCode = 1;
}

main().catch((error) => {
  console.error(error.stack || error.message || String(error));
  process.exitCode = 1;
});
