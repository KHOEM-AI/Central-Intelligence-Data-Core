"use strict";

const test = require("node:test");
const assert = require("node:assert");
const { NoteStore, ValidationError } = require("./store");

test("create trims the title and assigns increasing ids", () => {
  const s = new NoteStore();
  assert.deepStrictEqual(s.create({ title: "  a  " }), { id: 1, title: "a", body: "" });
  assert.strictEqual(s.create({ title: "b", body: "x" }).id, 2);
  assert.strictEqual(s.list().length, 2);
});

test("invalid input is rejected", () => {
  const s = new NoteStore();
  for (const bad of [undefined, null, [], "x", {}, { title: "" }, { title: "   " },
    { title: "x".repeat(101) }, { title: "x", body: 5 }, { title: "x", body: "y".repeat(1001) }]) {
    assert.throws(() => s.create(bad), ValidationError);
  }
  assert.strictEqual(s.list().length, 0);
});

test("get and delete", () => {
  const s = new NoteStore();
  const n = s.create({ title: "a" });
  assert.deepStrictEqual(s.get(n.id), n);
  assert.strictEqual(s.delete(n.id), true);
  assert.strictEqual(s.delete(n.id), false);
  assert.strictEqual(s.get(n.id), undefined);
});
