import assert from "node:assert/strict";
import { test } from "node:test";
import { greet } from "./index";

test("greet", () => {
  assert.equal(greet("KHOEM"), "Hello, KHOEM!");
  assert.equal(greet(), "Hello, world!");
});
