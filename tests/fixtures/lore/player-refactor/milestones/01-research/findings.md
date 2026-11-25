# M1 findings: the legacy player

Source: `src/player/legacy/AudioEngine.ts`.

## Lifecycle states

Seven states, held in a string field:

`idle` → `loading` → `ready` → `playing` ⇄ `paused` → `ended`, plus `error`,
which can be entered from `loading` or `playing`.

`dispose()` returns to `idle` from any state.

## Commands

| Command | Notes |
|---|---|
| `load(src)` | Creates the audio element; state becomes `loading` |
| `play()` | Silently does nothing before `load()` |
| `pause()` | |
| `seek(seconds)` | No bounds checking |
| `setVolume(volume)` | Expects 0–1; no clamping |
| `dispose()` | Drops the element and all listeners |

## Events

`onStateChange(listener)` registers a listener for every state change. There is
no way to remove a listener other than `dispose()`.

## Quirks worth preserving or fixing deliberately

- `play()` before `load()` is a silent no-op.
- `seek` and `setVolume` accept out-of-range values and pass them straight to
  the element.
