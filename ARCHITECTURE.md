# Architecture

- **Engine** (`packages/game-engine`): no DOM, seeded random numbers, emits `g.events`. A new card effect = one handler in `effects.js`. `test/fuzz-lib.mjs` plays random and AI matches with checks after every step.
- **Client** (`apps/web-client`): `classic/stage/playback.js` replays the events on a 1600x900 stage. `classic/fx/` is our own WebGL layer (particles, spells, films); `match/` runs turns, input, sound and saves.
- **Data** (`packages/shared-data`): every id is made from the name of the thing (list of prefixes in GEMINI.md section 1). A save of the earlier version is turned into ours once, by `apps/web-client/src/store/oldSave.js` (`oldIds.json`: hash of the old id → new id). Ids are never shown.
- **Saves**: `localStorage` of the address. The older game on the same address shares them, so saves carry over; the offline caches are separate (`stairbound-*` in `public/sw.js`).

Locked rules: section 2 of `GEMINI.md`.
