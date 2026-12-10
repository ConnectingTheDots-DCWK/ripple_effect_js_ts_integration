# ripple_effect_js_ts_integration

The JavaScript and TypeScript bindings of the Ripple Effect engine: npm
packages under `packages/`, each carrying the engine as WebAssembly components
transpiled by jco. **The engine is not built here.** It is released from the
private `ripple_effect` repository as `engine-v<version>` in the public
`ripple_engine_releases`, and this repository pins one (`engine.json`). Why it
is shaped as it is lives in that repository, as ADR
*a-campaign-plays-in-a-page* and *docs/internals/integrating-a-host.md* §12.
Neither is repeated here.

Generic conventions come from the ctd plugin and are not repeated here.

## Where things live

| Path | Scope |
| --- | --- |
| `packages/player/` | `@ripplefx/player`: `Campaign`, `Session`, `Player`, the effects, the values; see `packages/player/CLAUDE.md` |
| `packages/soundscape/` | `@ripplefx/soundscape`, the Web Audio speaker; see `packages/soundscape/CLAUDE.md` |
| `examples/player` | A campaign in a page, the packages used as a page uses them, over any folder of compiled bundles (`RIPPLE_CAMPAIGNS`). The listening pass, and the demo site's starting point. |
| `docs/speaker.md` | The public speaker contract, transcribed from the engine's `host-audio-system.md` §9. |
| `engine.json` | The pin: the engine version, and the digests of both component archives and of the conformance fixtures. |
| `engine-signing.pub` | The key the manifest's signature is checked against, a copy of packages/ripple_native/native/engine-signing.pub there. |
| `tool/engine.ts` | `pnpm engine`: download, verify, unpack into `engine/`. |

## Environment

Node at `mise.toml`'s version — at or above `engines`' 22.18, the first that
runs `.ts` scripts without a build step — and pnpm at `packageManager`'s.
`mise install` puts Node and the hooks' tools on a machine, `mise run doctor`
(`tool/doctor.sh`) checks the rest, pnpm and Playwright's browsers
included, `ctd-doctor` the pins and the hooks, and CI installs Node with
`jdx/mise-action` from the same file.

`pnpm install`, then **`pnpm engine` before anything
else**: typecheck, tests and the build all read `engine/` and the
`generated/` made from it, and none of that is committed. To play an
unreleased engine, `RIPPLE_ENGINE_TREE=<a ripple_effect checkout> pnpm
engine` takes what that checkout's `melos run wasm:build`
made, and writes `engine/UNVERIFIED` to say so.

## Verifying a change

```sh
pnpm check                                       # tool/check.sh: biome, typecheck, the Node suites
pnpm --filter @ripplefx/player browsers          # every fixture in Chromium, Firefox, WebKit
pnpm --filter @ripplefx/soundscape browsers      # real voices in the same three
RIPPLE_CAMPAIGNS=… pnpm --filter @ripplefx/example-player dev   # and listen
```

## What is deliberately not here

- **A Worker transport.** Every verb is synchronous on the caller's thread, so
  a host keeps one queue in call order. A Worker would make every verb a
  promise. It is a later minor version, when a campaign needs one.
- **Markdown rendering.** A page picks its renderer, and its sanitiser.
- **A re-test of the engine's rules.** The fixtures test the spelling; the
  rules are tested where they run.

## Releasing

A package's version is the contract's `MAJOR.MINOR` and its own `PATCH`.

- Pin the release in `engine.json`: the version, `keyId`, and the three
  digests from its signed manifest.
- Run `pnpm engine` (it refuses a mismatch), then `pnpm check` and the
  browser pass.
- Head the package's `CHANGELOG.md` section `## <version>`, then dispatch
  **publish** on `main`, naming the package. It refuses a version already
  tagged, a version with no section and an unverified engine; tags
  `<package>-v<version>`, creates the GitHub release from that section and
  publishes with npm's trusted publishing and provenance. `player` goes
  first: `soundscape` peers on it.
- **A package's first version is published by hand**, because npm's
  trusted-publisher page exists only for a package that does: `npm publish
  --access public` from the packed archive, then the package's Settings →
  Trusted publishing → GitHub Actions, this repository, `publish.yml`. Every
  later version goes through the workflow and no token is stored.
- **Check the archive, not the dry run.** Run `npm pack` and read the file
  list: `dist/`, `generated/<both>/`, `ENGINE-NOTICE`, `LICENSE`.
