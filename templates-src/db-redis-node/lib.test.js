"use strict";

const { spawn, spawnSync } = require("node:child_process");
const { test, before, after } = require("node:test");
const assert = require("node:assert");
const { connect, rateLimit, cached } = require("./lib");

const URL = "redis://127.0.0.1:16380";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const hasRedis = !spawnSync("redis-server", ["--version"]).error;
const skip = !hasRedis && "redis-server not installed";

let server;
let client;

before(async () => {
  if (!hasRedis) return;
  server = spawn("redis-server", ["--port", "16380", "--bind", "127.0.0.1", "--save", "", "--appendonly", "no"], { stdio: "ignore" });
  let lastErr;
  for (let i = 0; i < 20; i++) {
    try {
      client = await connect(URL);
      return;
    } catch (e) {
      lastErr = e;
      await sleep(500);
    }
  }
  throw lastErr;
});

after(async () => {
  if (client) await client.quit();
  if (server) server.kill();
});

test("rate limiter allows `limit` calls then blocks", { skip }, async () => {
  const results = [];
  for (let i = 0; i < 4; i++) results.push(await rateLimit(client, "a", 3, 60));
  assert.deepStrictEqual(results.map((r) => r.allowed), [true, true, true, false]);
  assert.deepStrictEqual(results.map((r) => r.remaining), [2, 1, 0, 0]);
});

test("rate limiter keys are independent and always get an expiry", { skip }, async () => {
  const r = await rateLimit(client, "b", 1, 60);
  assert.strictEqual(r.allowed, true);
  assert.ok(r.resetIn > 0 && r.resetIn <= 60);
  assert.ok((await client.ttl("rl:b")) > 0);
});

test("rate limiter rejects bad arguments", { skip }, async () => {
  await assert.rejects(rateLimit(client, "c", 0, 60), RangeError);
  await assert.rejects(rateLimit(client, "c", 1, 0), RangeError);
});

test("cache calls the loader once and sets a TTL", { skip }, async () => {
  let calls = 0;
  const loader = async () => { calls++; return { n: 1 }; };
  const first = await cached(client, "k", 60, loader);
  const second = await cached(client, "k", 60, loader);
  assert.deepStrictEqual([first.hit, second.hit], [false, true]);
  assert.deepStrictEqual(second.value, { n: 1 });
  assert.strictEqual(calls, 1);
  assert.ok((await client.ttl("cache:k")) > 0);
});

test("connect fails fast when Redis is not running", async () => {
  await assert.rejects(connect("redis://127.0.0.1:1"));
});
