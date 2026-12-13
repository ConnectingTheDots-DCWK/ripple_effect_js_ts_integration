# The player's suites

The tests in `packages/player/test/`: the conformance fixtures in Node, the driver, the soundscape scheduler, and the browser pass. Root: `../../../CLAUDE.md`.

See also:
- `../src/CLAUDE.md` (optional): the API under test.

## What it holds

The Node suite plays every conformance fixture of the pinned release through
`Session` and through `Player`, in both variants: 33 with Python, and 27 without,
skipping 6. `test/driver.ts` is the driver, written from the release's
`FORMAT.md` and touching no file, so the browser pass runs the same code in a
page. **A test has to be able to fail.** The suite was seen red three ways
before it was trusted: a passage's title in place of its text (88 failures),
a hold one millisecond long (6), an Int as a JavaScript number (14).

**The soundscape driver is tested against a speaker that writes down what
it is told**, on a clock that is a number (`test/soundscape.test.ts`). It was
seen red three ways: no latency added to a late voice, no wrap inside a loop,
gains before a voice was ready dropped. The speaker itself is tested only in
browsers, which is the only place Web Audio exists, and **heard** in the
example: every check there passing says nothing about a seam in a loop.

## Traps

- **The 1.6 `FORMAT.md` does not describe what 1.6 added to a fixture**:
  `input.json`'s `now`, `permit` and `standIns`, the `countdown`, `expire`
  and `permit` moves, a passage's `timer` and the `permit` and `notice`
  events. The driver follows the engine's runner,
  crates/ripple-runtime/src/conformance/, instead: `now` is read at its
  own offset, a stand-in typed without one at UTC, the host's answers are
  told before `start` and again after every resume, and the reader leaving
  stops at a `permit` turn.
- **A browser's `JSON.parse` cannot be relied on to say whether `7` was
  `7.0`.** The Node suite reads fixtures with a reviver over the number's
  source text. The browser pass sends Ints across as `{"$int": "7"}`.
