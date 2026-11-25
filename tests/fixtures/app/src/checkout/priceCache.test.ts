import { PriceCache } from "./priceCache";

test("returns a cached price until it expires", () => {
  let now = 0;
  const cache = new PriceCache(1000, () => now);
  cache.set("sku-1", 499);
  expect(cache.get("sku-1")).toBe(499);
  now = 1000;
  expect(cache.get("sku-1")).toBeUndefined();
});
