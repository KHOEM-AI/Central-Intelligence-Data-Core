"use strict";
// CIDC scaffold core (no dependencies). Reads templates-src/<template_id>/ and renders placeholders.
// Used by the gateway (POST /api/cidc/scaffold) and the CLI (scripts/scaffold.js).
const fs = require("fs");
const path = require("path");

const SRC = path.join(__dirname, "..", "templates-src");
const ID_RE = /^[a-z0-9-]+$/;
const NAME_RE = /^[a-z][a-z0-9-]{0,40}$/;
const TOKEN_RE = /__(NAME|SNAKE|TITLE|PASCAL)__/g;

function cap(word) {
  return word.charAt(0).toUpperCase() + word.slice(1);
}

function variables(name) {
  const words = name.split("-").filter(Boolean);
  return {
    NAME: name,
    SNAKE: words.join("_"),
    TITLE: words.map(cap).join(" "),
    PASCAL: words.map(cap).join(""),
  };
}

function render(text, vars) {
  return text.replace(TOKEN_RE, (_, key) => vars[key]);
}

function walk(dir, base) {
  const out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) out.push(...walk(full, base));
    else if (entry.isFile()) out.push(path.relative(base, full).split(path.sep).join("/"));
  }
  return out.sort();
}

function templateDir(id) {
  if (typeof id !== "string" || !ID_RE.test(id)) return null;
  const dir = path.join(SRC, id);
  return fs.existsSync(dir) && fs.statSync(dir).isDirectory() ? dir : null;
}

function templateFiles(id) {
  const dir = templateDir(id);
  return dir ? walk(dir, dir) : [];
}

function sourceIds() {
  if (!fs.existsSync(SRC)) return [];
  return fs.readdirSync(SRC, { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name).sort();
}

// Does a descriptor path ("src/", "next.config.*", "package.json") match any real source file?
function matches(files, pattern) {
  if (pattern.endsWith("/")) return files.some((f) => f.startsWith(pattern));
  if (pattern.includes("*")) {
    const re = new RegExp("^" + pattern.split("*").map((s) => s.replace(/[.+?^${}()|[\]\\]/g, "\\$&")).join("[^/]*") + "$");
    return files.some((f) => re.test(f));
  }
  return files.includes(pattern);
}

function scaffold(id, name) {
  const dir = templateDir(id);
  if (!dir) throw Object.assign(new Error("unknown template_id"), { code: "unknown_template" });
  if (typeof name !== "string" || !NAME_RE.test(name)) {
    throw Object.assign(new Error("name must match " + NAME_RE), { code: "bad_name" });
  }
  const vars = variables(name);
  const files = walk(dir, dir).map((rel) => {
    const raw = fs.readFileSync(path.join(dir, rel), "utf8");
    return { path: rel, executable: raw.startsWith("#!"), content: render(raw, vars) };
  });
  return { template_id: id, name, files };
}

module.exports = { variables, render, templateFiles, sourceIds, matches, scaffold, NAME_RE };
