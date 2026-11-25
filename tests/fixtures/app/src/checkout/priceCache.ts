// In-memory price cache with a time-to-live, keyed by SKU.

type Entry = { price: number; expiresAt: number };

export class PriceCache {
  private entries = new Map<string, Entry>();

  constructor(private ttlMs: number = 60_000, private now: () => number = Date.now) {}

  get(sku: string): number | undefined {
    const entry = this.entries.get(sku);
    if (!entry) return undefined;
    if (entry.expiresAt <= this.now()) {
      this.entries.delete(sku);
      return undefined;
    }
    return entry.price;
  }

  set(sku: string, price: number): void {
    this.entries.set(sku, { price, expiresAt: this.now() + this.ttlMs });
  }
}
