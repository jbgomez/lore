# M1 findings: routing usage in the storefront

Inventory taken on 2026-01-16 against `main`, using the search script at
`tools/codemods/router-v6/inventory.sh`. Counts are call sites, not files.

## API usage

| v5 API | Call sites | v6 replacement | Notes |
|---|---:|---|---|
| `<Switch>` | 19 | `<Routes>` | Mechanical; codemod handles it |
| `<Route component=…>` / `render=…` | 142 | `<Route element=…>` | Mechanical; 6 `render` props close over local state and need hand conversion |
| `<Redirect>` | 23 | `<Navigate>` | 9 are inside `<Switch>` with `from=`, which has no direct equivalent |
| `useHistory` | 88 | `useNavigate` | 4 call `history.block` — all in checkout |
| `useRouteMatch` | 31 | `useMatch` / relative routes | 12 are used only to build nested paths and can simply be deleted |
| `withRouter` | 11 | hooks | All in class components under `src/account/legacy/` |
| `<Prompt>` | 2 | `useBlocker` | `AddressForm.tsx`, `PaymentForm.tsx`; needs a data router |
| `matchPath` | 7 | `matchPath` | Argument order changed between versions |

Routing APIs appear in 96 files in total.

## Route trees

| Tree | Entry file | Owner | Files | Risk |
|---|---|---|---:|---|
| Catalog | `src/routes/catalog.tsx` | Discovery | 27 | Low |
| Product detail | `src/routes/product.tsx` | Discovery | 9 | Low |
| Cart | `src/routes/cart.tsx` | Checkout | 6 | Low |
| Checkout | `src/routes/checkout.tsx` | Checkout | 18 | **High** — `<Prompt>`, `history.block`, payment-provider redirects |
| Account | `src/routes/account.tsx` | Identity | 22 | Medium — class components using `withRouter` |
| Help | `src/routes/help.tsx` | Support tooling | 8 | Medium — splat route with relative links |
| Legacy redirects | `src/routes/legacy.tsx` | Discovery | 6 | Medium — `/shop/*` splat, hash-fallback URLs of unknown usage |

Agreed conversion order for M2: catalog, product detail, cart, help, account,
legacy redirects, checkout.

## Non-React consumers of the `history` singleton

`src/lib/history.ts` exports a `createBrowserHistory()` instance that is passed
to v5's `<Router>`. Nine modules outside the React tree import it:

- `packages/analytics/` — page views through `history.listen` (Growth team).
- `src/lib/scrollRestoration.ts` — custom scroll restoration through
  `history.listen`.
- `src/api/interceptors/authRedirect.ts` — `history.push('/login')` on a 401.
- `src/checkout/providers/redirectReturn.ts` — `history.replace` after a
  payment-provider round trip.
- Five feature-flag and experiment helpers that only read
  `history.location`.

Each of these needs a replacement before the singleton can be removed. Under a
data router the equivalents are `router.navigate` and `router.subscribe` on the
router instance.

## Things that turned out not to be problems

- Query-string handling: the app already uses its own `useQueryParams` hook on
  top of `URLSearchParams`, with no dependency on v5 internals.
- Code splitting: every route already uses `React.lazy`, which works unchanged
  under v6.
