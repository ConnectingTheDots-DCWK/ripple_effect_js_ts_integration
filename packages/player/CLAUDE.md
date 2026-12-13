# @ripplefx/player

The package in `packages/player/`: the engine's components transpiled by jco, and the TypeScript API over them. Root: `../../CLAUDE.md`.

See also:
- `src/CLAUDE.md` (mandatory): the API's decisions and traps.
- `test/CLAUDE.md` (optional): what the suites hold, and the fixtures' traps.

## What is here

| Path | What it is |
| --- | --- |
| `packages/player` | `@ripplefx/player`: `Campaign`, `Session`, `Player`, the effects, the values. Mandatory. |

## Traps

- **jco's glue carries its own core-module loader**, as `new URL(`./${name}`,
  import.meta.url)`, for a caller that passes no `getCoreModule`. A bundler
  reading that template globs the directory: Vite copied `engine.d.ts` into a
  page's assets. `tool/transpile.ts` replaces it with a refusal, and
  **fails if jco's output stops containing it exactly once**, which is what a
  jco upgrade should be met with.
- **`--no-nodejs-compat` is needed with `--instantiation async`.** Without it
  the glue keeps an `import('node:fs/promises')` that a browser bundler trips
  on, in a branch that mode never takes.
- **`node tool/x.ts` cannot import `src/`**, whose specifiers are `.js` as
  the TypeScript build wants. A script under plain Node imports only files
  that import nothing from `src/`, which is why `test/canonical.ts` exists.
- **`generated/` is under the Runtime Licence and is never committed.** It is
  built from the verified release and shipped only inside a package, beside
  `ENGINE-NOTICE`.
