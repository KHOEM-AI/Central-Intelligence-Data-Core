#!/usr/bin/env node
"use strict";
// Offline scaffold CLI (no dependencies, no editor needed).
//   node scripts/scaffold.js list [category]
//   node scripts/scaffold.js show <template_id>
//   node scripts/scaffold.js new <template_id> <name> [outdir]
const fs = require("fs");
const path = require("path");
const { scaffold, templateFiles } = require("../src/scaffold");

const registry = JSON.parse(fs.readFileSync(path.join(__dirname, "..", "data", "templates.json"), "utf8")).items;
const [cmd, a, b, c] = process.argv.slice(2);

function fail(message) {
  console.error("error: " + message);
  process.exit(1);
}

function usage() {
  console.log("usage:\n  scaffold list [category]\n  scaffold show <template_id>\n  scaffold new <template_id> <name> [outdir]");
}

if (cmd === "list") {
  for (const t of registry.filter((i) => !a || i.category === a)) {
    console.log(t.template_id.padEnd(30) + t.category.padEnd(12) + t.name);
  }
} else if (cmd === "show") {
  const t = registry.find((i) => i.template_id === a);
  if (!t) fail("unknown template_id: " + a);
  console.log(JSON.stringify({ ...t, source_files: templateFiles(a) }, null, 2));
} else if (cmd === "new") {
  const t = registry.find((i) => i.template_id === a);
  if (!t || !b) {
    usage();
    process.exit(2);
  }
  let result;
  try {
    result = scaffold(a, b);
  } catch (e) {
    fail(e.message);
  }
  const out = path.resolve(c || b);
  if (fs.existsSync(out) && fs.readdirSync(out).length) fail("output folder is not empty: " + out);
  for (const f of result.files) {
    const target = path.join(out, f.path);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, f.content, { mode: f.executable ? 0o755 : 0o644 });
  }
  console.log("created " + result.files.length + " files in " + out);
  for (const step of ["scaffold", "run", "build", "test"]) {
    if (t[step]) console.log("  " + step.padEnd(8) + t[step]);
  }
} else {
  usage();
  process.exit(cmd ? 2 : 0);
}
