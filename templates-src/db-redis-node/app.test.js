const { spawn, spawnSync } = require("node:child_process");
const test = require("node:test");
const assert = require("node:assert");
const { demo } = require("./app");

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const hasRedis = !spawnSync("redis-server", ["--version"]).error;

test("set/get/incr", { skip: !hasRedis && "redis-server not installed" }, async () => {
  const srv = spawn(
    "redis-server",
    ["--port", "16380", "--bind", "127.0.0.1", "--save", "", "--appendonly", "no"],
    { stdio: "ignore" }
  );
  try {
    let out;
    let err;
    for (let i = 0; i < 10; i++) {
      try {
        out = await demo("redis://127.0.0.1:16380");
        break;
      } catch (e) {
        err = e;
        await sleep(500);
      }
    }
    if (!out) throw err;
    assert.deepStrictEqual(out, { greeting: "Hello, KHOEM", counter: 1 });
  } finally {
    srv.kill();
  }
});
