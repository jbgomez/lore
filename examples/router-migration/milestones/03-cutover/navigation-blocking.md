# Navigation blocking with `useBlocker`

Notes for replacing v5's `<Prompt>` in checkout. Written during M3 while
converting `AddressForm.tsx`, which is the reference implementation.

## How `useBlocker` behaves

- It only works under a data router. Calling it under `BrowserRouter` throws.
- `useBlocker(shouldBlock)` takes a boolean or a function of
  `{ currentLocation, nextLocation, historyAction }` and returns a blocker
  whose `state` is `unblocked`, `blocked`, or `proceeding`.
- When `state` is `blocked` the navigation is paused. Nothing is shown to the
  user automatically: the component must render its own confirmation and call
  `blocker.proceed()` or `blocker.reset()`.
- It intercepts in-app navigations and browser back/forward. It does **not**
  intercept tab close, reload, or navigation to another origin. Those need a
  separate `beforeunload` listener.
- Only one blocker is active at a time. Mounting two triggers a warning and
  only one of them is honored.

## Pattern adopted

```tsx
const blocker = useBlocker(
  ({ currentLocation, nextLocation }) =>
    isDirty && currentLocation.pathname !== nextLocation.pathname,
);

return (
  <>
    <Form … />
    <UnsavedChangesDialog
      open={blocker.state === "blocked"}
      onStay={() => blocker.reset?.()}
      onLeave={() => blocker.proceed?.()}
    />
  </>
);
```

`UnsavedChangesDialog` lives in `src/checkout/UnsavedChangesDialog.tsx` and is
shared by both forms.

## Gotchas found so far

- **Submit, then navigate.** After a successful submit the form is still
  "dirty" when it navigates onward, so the blocker fires on the success path.
  Clear the dirty flag first and navigate in an effect once it has cleared.
- **Same-path navigations.** Changing only the query string (the address form
  does this when the country changes) should not prompt; hence the pathname
  comparison above.
- **Payment-provider redirects** leave the origin, so the blocker never sees
  them. That matches the old `<Prompt>` behavior and is intended.

## Not done yet

- The `beforeunload` guard for tab close and reload, in both forms.
- The payment form (see `TODO.md` and `HANDOFF.md`).
