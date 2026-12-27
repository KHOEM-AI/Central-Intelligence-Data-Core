#!/usr/bin/env node
// CIDC · security/link-protection/check.mjs
// 1) audits how CAI protects its location-request links (throw-away CAI share server, temporary database, nothing real is touched)
// 2) audits the stable-link redirector files (default ~/CAI-go)
// 3) --link "<url>": tells whether one link has the owner's format (no network)
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import crypto from "node:crypto";
import { pathToFileURL } from "node:url";

const argv = process.argv.slice(2);
const opt = (k, d) => { const i = argv.indexOf(k); return i >= 0 && argv[i + 1] ? argv[i + 1] : d; };
const home = os.homedir();
const expand = (p) => String(p).replace(/^~(?=$|\/)/, home);
const CAI = expand(opt("--cai", "~/CAI")), GO = expand(opt("--go", "~/CAI-go"));
const OWNER = opt("--owner", "khoem-ai").toLowerCase();
const TOK = /^[\w-]{32}$/;

const link = opt("--link", "");
if (link) {
  let u;
  try { u = new URL(link); } catch { console.log("✘ not a valid URL · មិនមែនតំណត្រឹមត្រូវ"); process.exit(1); }
  const problems = [];
  if (u.protocol !== "https:") problems.push("not https");
  if (u.username || u.password) problems.push("contains a user name or password part (a common trick)");
  const stable = u.hostname === OWNER + ".github.io" && u.pathname === "/go/r.html" && TOK.test(u.hash.slice(1));
  const tunnel = /^[a-z0-9-]+\.trycloudflare\.com$/.test(u.hostname) && /^\/rq\/[\w-]{32}$/.test(u.pathname) && !u.hash;
  if (!stable && !tunnel) problems.push("address and shape are not the owner's formats");
  if (problems.length) { console.log("✘ DO NOT OPEN · កុំបើក\n  - " + problems.join("\n  - ")); process.exit(1); }
  console.log(stable ? "✔ owner's stable link format (" + u.hostname + ")" : "✔ owner's temporary tunnel format (" + u.hostname + ") · the address changes, the page still asks before anything is sent");
  console.log("  note: the format proves the shape, not who sent it. Ask the sender if unsure.");
  process.exit(0);
}

let fails = 0, warns = 0;
const ok = (m) => console.log("  ✔ " + m);
const bad = (m) => { fails++; console.log("  ✘ " + m); };
const warn = (m) => { warns++; console.log("  ! " + m); };
const check = (c, m, soft) => (c ? ok(m) : soft ? warn(m) : bad(m));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const sha = (s) => crypto.createHash("sha256").update(s).digest("base64");

console.log("1) consent page, live in a throw-away CAI server");
const tmpBase = process.env.TMPDIR || path.join(home, ".cidc-tmp");
fs.mkdirSync(tmpBase, { recursive: true });
const tmp = fs.mkdtempSync(path.join(tmpBase, "cidc-link-"));
let app = null;
try {
  const ssf = ["src/share-server.mjs", "share-server.mjs"].map((x) => path.join(CAI, x)).find((x) => fs.existsSync(x));
  if (!ssf) throw new Error("share-server.mjs not found in " + CAI);
  const mod = await import(pathToFileURL(ssf).href);
  const dbFile = path.join(tmp, "db.json"), pageFile = path.join(tmp, "page.html");
  fs.writeFileSync(pageFile, "<html><head></head><body>x</body></html>");
  app = mod.makeServer({ dbFile, pageFile, clientId: "cid", verify: async (c) => { if (c !== "owner") throw new Error("bad"); return { email: "owner@example.com", name: "Owner" }; } });
  await new Promise((r) => app.server.listen(0, "127.0.0.1", r));
  const base = "http://127.0.0.1:" + app.server.address().port;
  const api = async (p, body, tok) => {
    const r = await fetch(base + p, { method: body === undefined ? "GET" : "POST", headers: { ...(body !== undefined ? { "Content-Type": "application/json" } : {}), ...(tok ? { Authorization: "Bearer " + tok } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: await r.json().catch(() => ({})) };
  };
  const session = (await api("/auth/google", { credential: "owner" })).j.token;
  const made = await api("/request", { label: "audit", minutes: 30 }, session);
  if (made.s !== 200) throw new Error("could not create a test request (status " + made.s + ")");
  const token = made.j.token;
  const page = await fetch(base + made.j.path);
  const html = await page.text();
  const h = (k) => page.headers.get(k) || "";
  const csp = h("content-security-policy");
  check(page.status === 200, "consent page opens for a live link");
  check(!!csp, "Content-Security-Policy header is present");
  const script = /<script>([\s\S]*?)<\/script>/.exec(html);
  check(!!script && csp.includes("'sha256-" + sha(script[1]) + "'"), "CSP allows only the page's own script (sha256 hash matches)");
  const style = /<style>([\s\S]*?)<\/style>/.exec(html);
  if (style) check(csp.includes("'sha256-" + sha(style[1]) + "'"), "CSP allows only the page's own style (hash matches)", true);
  console.log("  CSP: " + csp.replace(/'sha256-[^']+'/g, "'sha256-…'"));
  const dirs = Object.fromEntries(csp.split(";").map((d) => d.trim()).filter(Boolean).map((d) => { const [k, ...v] = d.split(/\s+/); return [k, v.join(" ")]; }));
  const sd = dirs["script-src"] ?? dirs["default-src"] ?? "";
  check(!/unsafe-inline|unsafe-eval/.test(sd), "scripts: no 'unsafe-inline' or 'unsafe-eval'");
  check(!/unsafe-inline|unsafe-eval/.test(dirs["style-src"] ?? ""), "styles: no 'unsafe-inline' in style-src (move inline style attributes into the hashed <style>)", true);
  check(!/script-src[^;]*https?:|default-src[^;]*https?:/.test(csp), "CSP lets no outside website run script");
  check(/frame-ancestors/.test(csp) || /deny|sameorigin/i.test(h("x-frame-options")), "page cannot be placed inside another site's frame");
  check(h("referrer-policy") === "no-referrer", "Referrer-Policy: no-referrer");
  check(/nosniff/i.test(h("x-content-type-options")), "X-Content-Type-Options: nosniff");
  check(/no-store/.test(h("cache-control")), "Cache-Control: no-store");
  check(!!h("permissions-policy"), "Permissions-Policy is set", true);
  check(!/\s(?:src|href)\s*=\s*["']?https?:\/\//i.test(html), "no outside script, style or image is loaded");
  check(!html.includes("owner@example.com") && !html.includes(token), "page never contains the owner's email or the raw link token");
  const unknown = await fetch(base + "/rq/" + "a".repeat(32));
  check(unknown.status === 404, "an unknown link answers 404 and reveals nothing");
  check(unknown.headers.get("referrer-policy") === "no-referrer", "the unknown-link answer also sends no referrer", true);
  const postC = (b) => fetch(base + made.j.path + "/consent", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(b) });
  const SA = "a".repeat(32), SB = "b".repeat(32);
  check((await postC({ lat: 11.5, lon: 104.9, acc: 10, sec: SA })).status === 200, "the visitor's Allow is accepted");
  check((await postC({ lat: 1, lon: 1, acc: 10, sec: SB })).status === 403, "a second device with the same link cannot overwrite the location after consent");
  check((await postC({ lat: 1, lon: 1, acc: 10 })).status === 403, "a send without the browser key is refused after consent");
  check((await postC({ lat: 11.51, lon: 104.91, acc: 10, sec: SA })).status === 200, "the first browser keeps working");
  await api("/request/stop", { id: made.j.id }, session);
  const gone = await fetch(base + made.j.path);
  check(gone.status === 410, "a stopped link answers 410 (gone)");
  const late = await fetch(base + made.j.path + "/consent", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ lat: 11.5, lon: 104.9, acc: 10 }) });
  check(late.status === 410, "a stopped link accepts no location");
  let stored = "";
  if (typeof app.flush === "function") { try { app.flush(); } catch {} }
  for (let i = 0; i < 40 && !stored; i++) { await sleep(500); try { stored = fs.readFileSync(dbFile, "utf8"); } catch {} }
  if (!stored) warn("database file not written in time · token-storage check skipped");
  else check(!stored.includes(token), "the database keeps only a hash of the token, never the token");
} catch (e) {
  bad("could not run the live check: " + ((e && e.message) || e));
} finally {
  if (app) { try { app.server.close(); } catch {} }
  try { fs.rmSync(tmp, { recursive: true, force: true }); } catch {}
}

console.log("2) stable-link redirector (" + GO + ")");
const rf = path.join(GO, "r.html"), cf = path.join(GO, "current.json");
if (!fs.existsSync(rf)) warn("r.html not found · skipped");
else {
  const r = fs.readFileSync(rf, "utf8");
  check(r.includes("{32}"), "r.html accepts only a 32-character token");
  check(r.includes("trycloudflare") && /\[a-z0-9-\]\+/.test(r), "r.html forwards only to a trycloudflare.com address");
  check(/name="referrer"\s+content="no-referrer"/.test(r), "r.html sends no referrer");
  check(!/<script[^>]*\ssrc=/i.test(r), "r.html loads no outside script");
  check(/location\.hash/.test(r) && !/location\.search/.test(r), "the token is read from the # part (GitHub never receives it)");
  check(r.includes("crypto.subtle") && r.includes("importKey"), "r.html follows an address only after verifying its signature");
}
if (fs.existsSync(cf)) {
  try {
    const j = JSON.parse(fs.readFileSync(cf, "utf8"));
    check(j.url === "" || /^https:\/\/[a-z0-9-]+\.trycloudflare\.com$/.test(String(j.url)), "current.json holds only an empty value or a trycloudflare.com address");
    check(!j.url || !!j.sig, "current.json address carries a signature");
  } catch { bad("current.json is not valid JSON"); }
}

console.log("3) private data files");
for (const [p, label] of [[path.join(home, ".cai-share.json"), "share database"], [path.join(home, ".cai-share.json.bak.d"), "backup folder"]]) {
  if (!fs.existsSync(p)) { warn(label + " not found · skipped"); continue; }
  const m = fs.statSync(p).mode & 0o777;
  check((m & 0o077) === 0, label + " is private to you (mode " + m.toString(8) + ")");
}

console.log("\n" + (fails ? "✘ " + fails + " problem(s)" : "✔ all checks passed") + (warns ? " · " + warns + " note(s)" : ""));
process.exit(fails ? 1 : 0);
