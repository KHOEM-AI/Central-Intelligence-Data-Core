"use strict";

const test = require("node:test");
const assert = require("node:assert");
const { buildApp } = require("./server");

async function withApp(fn) {
  const app = buildApp();
  try {
    await fn(app);
  } finally {
    await app.close();
  }
}

test("GET /health", () =>
  withApp(async (app) => {
    const res = await app.inject({ method: "GET", url: "/health" });
    assert.strictEqual(res.statusCode, 200);
    assert.deepStrictEqual(res.json(), { ok: true });
  }));

test("create, read, list and delete a note", () =>
  withApp(async (app) => {
    let res = await app.inject({ method: "POST", url: "/notes", payload: { title: " hi ", body: "there" } });
    assert.strictEqual(res.statusCode, 201);
    assert.deepStrictEqual(res.json(), { id: 1, title: "hi", body: "there" });

    res = await app.inject({ method: "GET", url: "/notes/1" });
    assert.strictEqual(res.statusCode, 200);

    res = await app.inject({ method: "GET", url: "/notes" });
    assert.strictEqual(res.json().length, 1);

    res = await app.inject({ method: "DELETE", url: "/notes/1" });
    assert.strictEqual(res.statusCode, 204);

    res = await app.inject({ method: "GET", url: "/notes/1" });
    assert.strictEqual(res.statusCode, 404);
  }));

test("validation errors return 400 with a JSON error", () =>
  withApp(async (app) => {
    for (const payload of [{}, { title: "" }, { title: "x", body: 1 }, { title: "x".repeat(101) }]) {
      const res = await app.inject({ method: "POST", url: "/notes", payload });
      assert.strictEqual(res.statusCode, 400);
      assert.ok(res.json().error);
    }
  }));

test("malformed JSON and missing body return 400", () =>
  withApp(async (app) => {
    let res = await app.inject({
      method: "POST", url: "/notes", payload: "{bad", headers: { "content-type": "application/json" },
    });
    assert.strictEqual(res.statusCode, 400);
    res = await app.inject({ method: "POST", url: "/notes" });
    assert.strictEqual(res.statusCode, 400);
  }));

test("unknown routes and ids return 404", () =>
  withApp(async (app) => {
    for (const [method, url] of [["GET", "/nope"], ["GET", "/notes/abc"], ["GET", "/notes/99"], ["DELETE", "/notes/99"]]) {
      const res = await app.inject({ method, url });
      assert.strictEqual(res.statusCode, 404, `${method} ${url}`);
      assert.ok(res.json().error);
    }
  }));
