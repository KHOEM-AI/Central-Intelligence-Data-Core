const test = require("node:test");
const assert = require("node:assert");
const { build } = require("./server");

test("health", async () => {
  const app = build();
  const res = await app.inject({ method: "GET", url: "/health" });
  assert.deepStrictEqual(res.json(), { ok: true });
  await app.close();
});
