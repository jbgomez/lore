// In-process cache of search results, keyed by normalized query text.
// Entries are never removed.

export function normalize(query) {
  return query.trim().toLowerCase().replace(/\s+/g, " ");
}

export class QueryCache {
  #entries = new Map();

  get(query) {
    return this.#entries.get(normalize(query));
  }

  set(query, results) {
    this.#entries.set(normalize(query), results);
  }

  get size() {
    return this.#entries.size;
  }
}
