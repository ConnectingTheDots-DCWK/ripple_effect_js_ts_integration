# @ripplefx/soundscape

The package in `packages/soundscape/`: the Web Audio speaker. Root: `../../CLAUDE.md`.

See also:
- `../player/src/CLAUDE.md` (mandatory): the driver that tells a speaker what to play.

## What is here

| Path | What it is |
| --- | --- |
| `packages/soundscape` | `@ripplefx/soundscape`: the Web Audio speaker, plain MIT because it carries no engine. Optional: `docs/speaker.md` is the contract another speaker implements. |

## Decisions

- **A gain is the editor's level, and amplitude is its cube.** The editor
  writes a gain to mpv's volume, whose curve is cubic. The engine's
  `host-audio-system.md` §9 says so, and `docs/speaker.md` repeats it.
- **A track streams, a cue is a buffer.** Decoding Elsenmar's music beds
  would take about 0.75 GB, while a cue that starts late is the one lateness
  anyone hears.

## Traps

- **WebKitGTK stalls a media element routed into Web Audio before it
  plays**: it sits at time 0, silently, for ever. It also never fires
  `ended` for one that is routed. So `TrackVoice` routes in `play()`'s
  resolution, muted until then, and watches for the file's end as well as
  listening for it. Chromium and Firefox needed neither. Real Safari is
  unproven on this until someone plays the example on a Mac and an iPhone.
