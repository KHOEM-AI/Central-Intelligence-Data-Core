// CIDC Template Audit Engine
// Safe audit: never installs packages, runs servers, or changes registry status.

import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";

const args = process.argv.slice(2);
const all = args.includes("--all");
const quick = args.includes("--quick");
const deps = args.includes("--deps");
const help = args.includes("--help") || args.includes("-h");
const knownFlags = new Set(["--all", "--quick", "--deps", "--help", "-h"]);
const unknownFlags = args.filter(a => a.startsWith("--") && !knownFlags.has(a));
const only = args.filter(a => !a.startsWith("--"));

if (help || unknownFlags.length) {
  console.log(`
Usage:
  node audit-templates.mjs [--all] [--quick] [--deps] [template-id ...]

Options:
  --all     Include templates already marked verified
  --quick   Skip commands that appear to install packages
  --deps    Show dependency diagnostics; never installs packages
  --help    Show this help
`);
  if (unknownFlags.length) {
    console.error("Unknown option:", unknownFlags.join(", "));
    process.exit(2);
  }
  process.exit(0);
}

const TIMEOUT_MS = 240_000;
const reg = JSON.parse(fs.readFileSync("data/templates.json", "utf8"));
const base = fs.mkdtempSync(path.join(os.tmpdir(), "cidc-audit-"));
const logDir = path.join(os.homedir(), "cidc-audit-logs");

fs.mkdirSync(logDir, { recursive: true });

const ENV_PREFIX = /^(?:[A-Za-z_][A-Za-z0-9_]*=(?:"[^"]*"|'[^']*'|\S*)\s+)+/;

function toolsOf(cmd) {
  return [
    ...new Set(
      cmd.split("&&")
        .map(s => s.trim().replace(ENV_PREFIX, "").split(/\s+/)[0])
        .filter(Boolean)
    )
  ];
}

const hasTool = tool =>
  spawnSync("sh", ["-c", `command -v ${tool}`], {
    stdio: "ignore"
  }).status === 0;

function missingToolsIn(output) {
  const found = new Set();

  const patterns = [
    /([A-Za-z][\w+-]*): (?:command not found|not found)\b/g,
    /make: ([A-Za-z][\w+-]*): No such file or directory/g
  ];

  for (const re of patterns) {
    for (const match of output.matchAll(re)) {
      if (!hasTool(match[1])) found.add(match[1]);
    }
  }

  if (/cannot reach redis/i.test(output) && !hasTool("redis-server")) {
    found.add("redis-server");
  }

  return [...found];
}

function missingPythonModules(output) {
  const found = new Set();

  const patterns = [
    /ModuleNotFoundError:\s*No module named ['"]([^'"]+)['"]/g,
    /ImportError:\s*No module named ['"]([^'"]+)['"]/g,
    /No module named ['"]?([A-Za-z0-9_.-]+)['"]?/g
  ];

  for (const re of patterns) {
    for (const match of output.matchAll(re)) {
      found.add(match[1].split(".")[0]);
    }
  }

  return [...found];
}

function isTestFile(file) {
  const name = path.basename(file);

  if (name === "conftest.py") return false;

  return (
    /^test_.+\.py$/i.test(name) ||
    /^.+_test\.py$/i.test(name) ||
    /^.+\.(test|spec)\.[cm]?[jt]sx?$/i.test(name) ||
    /^.+_test\.go$/i.test(name) ||
    /^test_.+\.(js|ts|sh)$/i.test(name)
  );
}

function listFiles(dir, prefix = "") {
  const result = [];

  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const rel = path.posix.join(prefix, entry.name);
    const full = path.join(dir, entry.name);

    if (entry.isDirectory()) {
      result.push(...listFiles(full, rel));
    } else if (entry.isFile()) {
      result.push(rel);
    }
  }

  return result;
}

function sh(cmd, cwd, logFile) {
  const r = spawnSync("sh", ["-c", cmd], {
    cwd,
    encoding: "utf8",
    timeout: TIMEOUT_MS,
    killSignal: "SIGKILL",
    maxBuffer: 64 * 1024 * 1024
  });

  const output =
    `$ ${cmd}\n` +
    `${r.stdout ?? ""}${r.stderr ?? ""}\n` +
    `[exit ${r.status}${r.error ? " " + r.error.code : ""}]\n`;

  fs.appendFileSync(logFile, output);
  return r;
}

const results = [];
let n = 0;

try {
  for (const t of reg.items) {
    if (
      only.length
        ? !only.includes(t.template_id)
        : (!all && t.verification_status === "verified")
    ) {
      continue;
    }

    n++;

    const id = t.template_id;
    const logFile = path.join(logDir, id + ".log");
    fs.writeFileSync(logFile, "");

    const done = (status, why = "", extra = {}) => {
      const item = { id, status, why, ...extra };
      results.push(item);

      console.log(
        status.padEnd(20),
        id,
        why ? `(${why})` : ""
      );
    };

    if (t.scaffold) {
      done("SKIP", "needs generator: " + String(t.scaffold).split(" ")[0]);
      continue;
    }

    const steps = [t.build, t.test].filter(Boolean);

    if (!steps.length) {
      done("NO-TESTS", "no build/test command");
      continue;
    }

    if (quick && steps.some(s => /install|npm ci|pip\s+install/i.test(s))) {
      done("SKIP", "package installation command (--quick)");
      continue;
    }

    const missing = [
      ...new Set(steps.flatMap(toolsOf))
    ].filter(tool => !hasTool(tool));

    if (missing.length) {
      done("SKIP", "missing command: " + missing.join(", "));
      continue;
    }

    const dir = path.join(base, "d" + n);

    const sc = spawnSync(
      "node",
      ["scripts/scaffold.js", "new", id, "audit" + n, dir],
      { encoding: "utf8" }
    );

    fs.appendFileSync(
      logFile,
      `$ scaffold\n${sc.stdout ?? ""}${sc.stderr ?? ""}\n`
    );

    if (sc.status !== 0 || !fs.existsSync(dir)) {
      done("SCAFFOLD-FAIL", "could not create template files");
      continue;
    }

    const files = listFiles(dir);
    const testFiles = files.filter(isTestFile);

    if (
      t.test &&
      /^pytest(?:\s|$)/.test(t.test.trim()) &&
      testFiles.length === 0
    ) {
      done("NO-TESTS", "pytest configured but no test files exist", {
        test_files: []
      });
      continue;
    }

    let failedStep = null;
    let failureOutput = "";

    for (const [i, command] of steps.entries()) {
      const result = sh(command, dir, logFile);

      if (result.status !== 0) {
        failedStep =
          (t.build && i === 0 ? "build" : "test") +
          (result.error?.code === "ETIMEDOUT" ? " timed out" : "");

        failureOutput =
          `${result.stdout ?? ""}${result.stderr ?? ""}`;

        break;
      }
    }

    if (failedStep) {
      const fullLog = fs.readFileSync(logFile, "utf8");
      const lackingTools = missingToolsIn(fullLog);
      const lackingModules = missingPythonModules(fullLog);

      if (lackingTools.length) {
        done("SKIP", "missing command: " + lackingTools.join(", "));
        continue;
      }

      if (lackingModules.length) {
        done(
          "DEPENDENCY-MISSING",
          "missing Python module: " + lackingModules.join(", "),
          { missing_modules: lackingModules }
        );
        continue;
      }

      if (
        /\bcollected\s+0\s+items\b/i.test(failureOutput) ||
        /\bno tests ran\b/i.test(failureOutput) ||
        /\bno tests collected\b/i.test(failureOutput)
      ) {
        done("NO-TESTS", "pytest did not collect any tests");
        continue;
      }

      if (
        /\bNo module named ['"]build['"]/i.test(failureOutput)
      ) {
        done("DEPENDENCY-MISSING", "missing Python build module", {
          missing_modules: ["build"]
        });
        continue;
      }

      done("FAIL", failedStep);

      const tail = fullLog.trim().split("\n").slice(-5);
      for (const line of tail) {
        console.log("      | " + line.slice(0, 140));
      }
    } else {
      done(
        t.test ? "PASS" : "BUILD-OK",
        t.test ? "" : "built, but no test command",
        { test_files: testFiles }
      );
    }
  }
} finally {
  fs.rmSync(base, { recursive: true, force: true });
}

const statuses = [
  "PASS",
  "BUILD-OK",
  "NO-TESTS",
  "DEPENDENCY-MISSING",
  "FAIL",
  "SCAFFOLD-FAIL",
  "SKIP"
];

const count = status =>
  results.filter(r => r.status === status).length;

console.log("\n===== AUDIT SUMMARY =====");
console.log(
  statuses.map(s => `${s}=${count(s)}`).join("  ")
);

if (deps) {
  console.log("\n===== DEPENDENCY DIAGNOSTICS =====");

  const dependencyResults = results.filter(
    r => r.status === "DEPENDENCY-MISSING"
  );

  if (!dependencyResults.length) {
    console.log("No missing Python modules detected.");
  }

  for (const item of dependencyResults) {
    console.log(
      item.id + ": " +
      (item.missing_modules ?? []).join(", ")
    );
  }

  console.log("Note: --deps reports missing dependencies; it never installs them.");
}

fs.writeFileSync(
  path.join(os.homedir(), "cidc-audit.json"),
  JSON.stringify(results, null, 2) + "\n"
);

console.log("\nReport: ~/cidc-audit.json");
console.log("Logs:   ~/cidc-audit-logs/");
