# Stairbound

A card battler for the web (PWA, phone and desktop): choose a trade, duel the AI, climb the Long Stair, open packs, build decks. English and Thai.

- `packages/shared-data`: cards, heroes, quests, picture list (JSON, one source for everything)
- `packages/game-engine`: the rules, without any screen (`src/engine.js`), and all tests
- `apps/web-client`: the game itself (Vite + PWA). `src/match/` runs a duel, `src/classic/` draws it, `src/ui/` holds the menus, `qa/` plays it in a real browser
- `apps/balance-cli`: checks the data and simulates matches
- `apps/game-server`: sketch of an online server, not in use

```bash
pnpm install
pnpm dev:client     # play it locally
npm test            # all rules and data
pnpm sim:verify     # after a change to engine or data
pnpm build:client   # what goes online
```

Going online: Actions > Deploy to GitHub Pages > Run workflow. Never automatic.

Read first: `.claude-notes/NOTES.md` (decisions, what was tried, what is open), `GEMINI.md` (locked rules), `ART_RULES.md` (every picture), `GODOT_TRIAL.md` (the trial scene).
