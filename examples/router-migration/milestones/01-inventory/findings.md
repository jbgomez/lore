# M1 findings: what later milestones still need

The M1 inventory also counted call sites per v5 API to size and order the M2
conversion. M2 is finished, so those counts have been removed; the codemod in
`tools/codemods/router-v6/` and the repository history are the record of what
was converted. What remains here is what M3–M5 still depend on.

## Route trees and owners

Each tree's owners review changes to it.

| Tree | Entry file | Owner | Still relevant because |
|---|---|---|---|
| Catalog | `src/routes/catalog.tsx` | Discovery | — |
| Product detail | `src/routes/product.tsx` | Discovery | — |
| Cart | `src/routes/cart.tsx` | Checkout | — |
| Checkout | `src/routes/checkout.tsx` | Checkout | M3: `<Prompt>` replacement, payment-provider redirects |
| Account | `src/routes/account.tsx` | Identity | — |
| Help | `src/routes/help.tsx` | Support tooling | M4: splat route with relative links (`v7_relativeSplatPath`) |
| Legacy redirects | `src/routes/legacy.tsx` | Discovery | M4: `/shop/*` splat; hash-fallback URLs of unknown usage (open question in `PLAN.md`) |

## Non-React consumers of the `history` singleton

`src/lib/history.ts` cannot be removed (M3) until each of these has a
replacement. Under a data router the equivalents are `router.navigate` and
`router.subscribe` on the router instance.

- `packages/analytics/` — page views through `history.listen`. Growth team's
  package; see "Blockers" in `TODO.md`.
- `src/lib/scrollRestoration.ts` — custom scroll restoration through
  `history.listen`.
- `src/api/interceptors/authRedirect.ts` — `history.push('/login')` on a 401.
- `src/checkout/providers/redirectReturn.ts` — `history.replace` after a
  payment-provider round trip.
- Five feature-flag and experiment helpers that only read `history.location`.

## Ruled out as problems

So that nobody investigates them again:

- Query-string handling. The app uses its own `useQueryParams` hook on
  `URLSearchParams`, with no dependency on v5 internals.
- Code splitting. Every route already uses `React.lazy`, which works unchanged
  under v6 and v7.
