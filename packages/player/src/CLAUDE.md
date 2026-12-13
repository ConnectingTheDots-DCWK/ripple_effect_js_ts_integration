# The player's API

The sources in `packages/player/src/`: `Engine`, `Campaign`, `Session`, `Player`, the effects and values, and `SoundscapeDriver`. Root: `../../../CLAUDE.md`.

See also:
- `../CLAUDE.md` (mandatory): the package, and how jco's output is made.
- `../../soundscape/CLAUDE.md` (optional): the speaker the driver drives.

## Decisions

- **One instance per campaign, one compile per page.** `Engine.load`
  instantiates afresh, and the compiled `WebAssembly.Module`s are cached by
  URL. A trap ruins an instance, and this way it ruins one campaign.
- **Every engine call goes through `Engine.call`.** That is where a
  `WebAssembly.RuntimeError` becomes `EngineTrap` and poisons the instance,
  and where a WIT `result`'s error becomes the class that names it. A new
  verb that returns a `result` passes its mapping as the second argument, or
  jco's bare `ComponentError` reaches the host. `soundscape`, `board` and
  `Session.create` were found doing exactly that.
- **The variant follows the bundle**, read from `campaign.json` before any
  engine exists. `needs` decides when it is there. From bundle format 15 an
  absent `needs` means none. **Below 15 it means "cannot say", and the
  interpreter is loaded**: the conformance fixtures are formats 2–6, and three
  of them run scripts without saying so.
- **A callback's handler table is the `Player`'s, host-side**, as
  `campaign-host-api.md` §5b puts it: the engine emits a name, and the
  lookup, the miss count and the absorbing of a throwing handler are here.
  It is the JS spelling of the designed `ripple_session_on_callback`. A
  handler runs in place rather than queued, so §5b rule 4 holds for it: a
  callback about a passage arrives before the passage. That is also why a
  verb from inside any handler throws `ReentrantVerb`: the rest of the
  batch would otherwise arrive after the new one.
- **A handler's error never cuts a batch short.** `onEffect`, a callback
  handler or the sound throwing goes to `onError` (or `reportError`), and
  delivery goes on. The Dart binding doesn't do this yet; the spec asks for
  it.
- **The `Player` is the host's clock three times over**: for a `hold`, for
  a passage's countdown, and for the instant a story reads. It waits a
  countdown's `afterMs`, says `beginCountdown`, waits `timeoutMs`, says
  `expire`, and drops both waits when the story moves; `countdowns: false`
  hands that to the host, and the fixture driver sets it, because a clock
  that does not wait would only ever take the default (ADR
  *a-countdown-is-the-hosts*). It stamps `setNow` before every verb **only
  once `dateTime` was granted through its own `permit`**, as §7a puts it —
  the Dart binding stamps whenever it has a clock and leaves the refusal to
  the engine; a grant made on `player.session` goes round it.
- **Only a verb that moved the story drops a wait.** The verb runs first,
  and the pending hold and countdown are dropped once it has answered,
  before its batch is delivered. A refusal throws before that, a `pause`
  that answered no save stopped nothing, and `setLocale` and `permit` never
  move anything, so all of those leave both running. Cancelling first
  stranded the story for good three ways: a change of language during a
  wait, which 1.5.0 shipped, and a spent choice pressed or a pause during a
  hold, which the 1.6 review found.
- **A partly answered `permit` turn narrows `turn`.** The engine delivers
  nothing until the last kind is answered, so `Player.turn` is that turn
  less the kinds answered, as the Dart binding's is.
- **Ints are `bigint`, Floats are `number`**, in both directions. A plain
  object is accepted as a map when writing, and a `Map` is what comes back.
- **The driver is the host's half of the scheduler, and a speaker is only
  the sound.** `SoundscapeDriver`, in the player, does every duty
  `host-audio-system.md` §9 gives a host, ported from the editor's
  `SoundscapeMixer`. That is the timer, a late voice's `from`, a loop's wrap,
  pending gains, unresolved tracks and routing a voice's end and length
  back. A `Speaker` opens a file and obeys. A new duty goes in the driver,
  or every speaker has to learn it.

## Traps

- **jco spells a WIT enum's members with dashes**: `cvar-changed`,
  `date-time`. A value a host matches on by the spec's name is mapped back
  through a table, as `CALLBACK_EVENTS` and `PERMISSION_KINDS` in
  `effects.ts` do. The callback event shipped spelled the WIT way until the
  fixtures' `callbacks` list compared it. A host-facing enum the world only
  passes through — `TurnKind`, `Verb` in a `wrong-turn` — keeps the world's
  spelling.
- **A `ComponentError` is known by its own `payload` property**, not its name
  (jco sets none) and not its class (a minifier renames it).
- **The scheduler opens a `looping` track as a fresh voice per pass.** Only
  a gapless `auto` bed with a known clip end is one looping voice. A test of
  the loop arithmetic needs that shape, not the fixture's own.
- **A handover waits for the fade-out.** Elsenmar's gates soundscape fades
  over five seconds before tavern starts. A check that moves on every half
  second never hears tavern at all, which looks like a bug and is the spec.
