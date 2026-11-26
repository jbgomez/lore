import assert from "node:assert/strict";
import { test } from "node:test";

import { QueryCache } from "./queryCache.mjs";

test("returns what was stored, ignoring case and extra whitespace", () => {
  const cache = new QueryCache();
  cache.set("Red  Shoes", ["sku-1"]);
  assert.deepEqual(cache.get(" red shoes "), ["sku-1"]);
});

test("returns undefined for a query that was never stored", () => {
  const cache = new QueryCache();
  assert.equal(cache.get("blue hat"), undefined);
  assert.equal(cache.size, 0);
});
