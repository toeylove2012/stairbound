# NOTES
Read this first. Fix or delete a line that is wrong or old. No tokens, keys or private data in here.

## DECISIONS
- 28 Dec 2026 · new repo `stairbound`, started without the old history: the old public repo (`ro-card-duel-v2`, last commit of branch `stairbound`) keeps anime and RO pictures in its past, and deleting files there does not remove them.
- 28 Dec 2026 · nothing goes online by itself: `pages.yml` runs only by hand, after a clear yes from the owner. The old site stays up until this one is ready.
- 28 Dec 2026 · all sounds cut from anime and games are out (142 files). Ours are synthesised (`tools/make_own_sfx.py`, `make_film_sfx.py`); the two songs come from Gemini. A test refuses any other sound file.
- 28 Dec 2026, 06:15-07:30 · every id, file and code name renamed after our own names, by one script from a clean copy · proof: 280 bot matches with the same seeds, 277 the same move for move, 3 differ only because the Copyist picks from an alphabetical list · `elemIcon` = element shown and used in a fight, `elem` = also the bonus of a spell or an Arrival (writing `elem` on Fire Ball changed the balance; that is how it was found) · the bosses' second power had kept the old pictures, now a test looks at every picture key.
- 27 Dec 2026 · everything a player reads, sees or hears is our own: names, worlds, boards, looks. Mechanics and numbers unchanged. Base 30 Health of classes and tower bosses unchanged; balance 45-55 %, tuning stopped.
- 27 Dec 2026 · every picture follows `ART_RULES.md`: one style text word for word, one head size for all heroes.
- 28 Dec 2026 · Stairbound goes to Godot (owner's words: "stairbound ใช้ godot นะ"). First step is the trial scene in `GODOT_TRIAL.md`; the web game in this repo stays playable and is the reference for rules, data and look until the Godot version can replace it. Goal: big skill films, smooth, Play Store too.
- Owner writes Thai on a phone: short answers, clips or pictures before a visual change goes in.
- 28 Dec 2026: no stand-in picture is left (#1-#141 are painted in the locked style by Gemini, `tools/new_art.json`). New ones: `python3 tools/take_new_art.py <folder>`, `make_motion_maps.py`, `node tools/media_lock.mjs`. `ow_hero_*` files are square, the rest 4:3.
- The stair is the brand, so the UI says it: menu plates climb, a pack deals its five cards as a flight, Mana is ten lit steps (`.gems`, `.hm-gems`), the tower's progress is 23 steps, packs open on the same stepped landing the decks lie on, END TURN is a stepped brass plate.
- Six finishers of our own in `fx/ownFilms.js` (prism, kaleido, flambe, lastcut, banquet, symphony), made of the card's own picture. The six older ones that followed an anime are deleted, do not bring them back. The prism film uses a cut gem, not a triangle: a triangle with a rainbow is a famous album cover.
- Panels of the menu are indigo glass (70 %), so the painted hall behind stays visible.
- 28 Dec 2026: 36 card and power names that came from the old game's skill list have names of their own (Frost Diver is Creeping Frost, Envenom is Dirty Needle ...). Class names stay: Swordsman, Thief, Priest are plain words. Card ids still carry the old short names: rename with a save migration before the release.
- Hero portraits: one person per trade, the same face through all three ranks (`ow_hero_*`), adults of all ages, no anime faces. A new one needs a line in `heroFace.js`, and `eyes` in films.js if a film shows it (grandmaster, magician, assassin).
- Own picture for every card and Hero Power: a card that shared a picture has a key of its own (`own_<card id>`, `pow_<hero id>`); `only` in tools/new_art.json says which keys a new picture goes to. An element must be written on the card (`elem`): `elementOf` still reads a few old picture keys (fire, ice, lightning, archer ...).
- A film that shows a face belongs to a picture: new picture of grandmaster, magician, assassin, Dark Lord, Ifrit, Nightfall, Thorn Lich, the Ronin (`SAMURAI` in stage/film.js and `ink` in ultimate.js), Lake Queen, Minute-Hand, Master of Measures = new positions, then look at the stills.
- Gemini has a limit: about 18 batches of 10-16 pictures, then it says when it starts again. Never press Upgrade.

## TRIED
- Hero Powers (28 Dec, 04:00): 64 square button pictures (`pow_<hero>` → `ow/<name>.webp`, 512 px, HD 1024). One bold thing on a dark ground, because the button is 70 px wide. A square source stays square in `take_new_art.py`. Test: every power has its own picture, never the Hero's portrait.
- Batches 19 and 20 are in; about 130 older pictures stay: plain fantasy, no known character, same paint style.
- Gemini (the owner's chat, model Neon, in the app's own browser pane): Claude types the order, Gemini paints 12 pictures and packs one zip with the right file names, about 5-8 minutes a batch · works, one hand in the whole batch. The in-app browser pane blocks its download button (new tab); Chrome with the Claude extension works: open the chat at gemini.google.com/u/0, click Download, the zip lands in Downloads. `take_new_art.py` puts it in.
- Text beside a picture about a tool or an engine: checked against the code first; several claims were wrong (we use our own WebGL 1 layer; `pixi.js` is installed but unused).
- iOS Safari: no OffscreenCanvas hand-over, no createImageBitmap, no regex lookbehind · broke or crashed · do not use.
- Replacing a picture or sound under its old name · players kept the old one for good · new name every time, then `node tools/media_lock.mjs`.
- Two browser QAs at once · false timing failures · run one at a time.
- CI draws slowly · two timing checks failed 3 runs with the same 17 ms median frame · limits widened with QA_SLOW, passed.

## OPEN
- Film shaders compile at play time: warm them up at the start of a match.
- Godot needs `downloads.godotengine.org`, `github.com`, `release-assets.githubusercontent.com`, `objects.githubusercontent.com`, `dl.google.com` allowed in claude.ai > Settings > Capabilities, then a NEW chat: this one cannot download it.
- VFX technique the owner wants kept in mind (28 Dec 2026, NOT to be built yet): the game stays 2D and turn-based; a big skill is a real-time 3D scene (Three.js / WebGL 2) laid over the board, about 8 s, one at a time. Own VFX kit: GLSL shaders, particles, instancing, bloom. What the reference clip does well: one dark round floor and a fixed high camera for every skill; each skill is ONE object with a story (bell, butterfly, giant hand, scroll, tea bowls), never "a bigger explosion"; three acts: a drawing on the floor shows the area, the object strikes in rhythm, then the object itself breaks; one or two colours per skill, the rest nearly black. Take the method, never its designs or names.
- Name check: "Stairbound" is one letter from Starbound, and a small itch.io game has the same name. No trademark search done.
- 28 Dec 2026, 09:20: hero frames are painted in each board's own stone or gold (`tools/make_hero_frames.py` reads the openings from `heroSlot.js`; move a slot = run the script again, a test compares the sizes). The old pointed brass rim was judged 6/10: it lay on the board like a sticker. Tried: one rim for all boards; does not work, the three boards have three different shapes.
- 28 Dec 2026: the real game runs as an Android app (`tools/android-wrap/`, 133 MB, WebView). Played one whole match in a browser that answers like the app does; not yet confirmed on a phone.
- DECISION (owner, 28 Dec 2026): big moves must not be guessable ("skill, cut, boom"). The standard is written in GODOT_TRIAL.md on branch `godot-trial`; Ronin and Flambe follow it, the others are to be redone one by one.
- 28 Dec 2026, 11:40, from the owner's own recording of the Android app (133 s, the game's FPS meter in the picture): it runs on his phone, mostly 60 FPS. Drops: Job Change 11-13, a prop breaking 6-17, right after a flame sweep 12, first second of a match 2.
  - CAUSE: `#stageShade` had no `will-change`, so every dimming (`stageDim`, each heavy blow) became a new layer and the browser painted everything above it again: 425 raster tasks each time. With `will-change:opacity` 12. Keep it.
  - The Job Change band moved its lines with background-position under a mask (painted every frame, 464 ms of raster); now a child moved by transform: 20 ms. The scene itself: 5 full-height lights and 2 turning squares -> one column and one ring (WebGL work 1522 -> about 600 ms in software GL). Its second banner said the same thing again: gone.
  - Props break 260 ms after the blow and 380 ms apart, not in the same frames.
  - Tried and thrown away: `will-change:scale` on #shaker during the camera push (more raster, not less).
  - Measured here only; not yet confirmed on the phone. Left: the camera push (`scale` on #shaker) still paints about 57 times.

## Godot client (from 28 Dec 2026, the owner: "move the whole game to Godot, and it must also play on the web")
- DECISION: one Godot 4.5 project, `apps/godot-client`, for Android and the web. The web client stays as it is until the Godot one can do everything.
- DECISION: the rules are NOT written a second time. `tools/godot-engine/js2gd.mjs` turns packages/game-engine (JavaScript) into `rules/sb.gd`. JavaScript stays the only source: tests, sims and balance hold for both. After any change of rules or cards: `python3 tools/godot-engine/build_client.py`.
- PROOF: `trace.mjs` plays matches in JavaScript and writes a fingerprint of the state after every action, `play.gd` plays the same in GDScript. 483 matches, about 64,000 actions, all the same (400 random play, 83 by the bots). Bot: at most 0.78 s for one action here (JavaScript is about 20 times faster).
- Found on the way: a Callable does not keep its object alive (the random source is a lambda now); GDScript lambdas copy what they catch (the converter boxes shared variables); a `return` inside a loop inside forEach must stay a function.
- Screen test: `godot --headless --path apps/godot-client -- --soak=14` (bot against bot, compares the screen with the rules after every turn) and `--hands=6` (a real pointer drags). 14 + 9 matches, over 200 drags: no difference, none refused.
- Web: 38 MB wasm (9.3 MB gzipped) + 3 MB + pictures one by one from pics/ (20 MB for all 524). One thread: the bot thinks on the main thread there, on Android beside the picture.
- Pictures: small WebP files called .pic so that Godot does not import them; made by build_client.py, not in git.
- Font for Thai: Loma (GPL with font exception). Before a release change it for an OFL one (Noto Sans Thai or Sarabun).
- NOT there yet: big moves inside a match (they still live on the branch godot-trial), golden cards, forge, collection, shop, packs, tower, deck building, tutorial, music, history, board toys, save. New signing key before a release.
- 28 Dec 12:40, the owner: "fix the minions and how crowded the board is". CAUSE: the desktop boards were used (own Hero at y 586, 334 units left for two rows of 168). DECISION: the Godot client uses the phone boards everywhere (own Hero at 675, 423 units). Minions 10% bigger, painted signs of the web game (state/, charms/, location frame) instead of drawn shapes, hand small at the lower right and spread out by a tap, one mana crystal, no banner for the enemy's turn. Seven against seven fits (`-- --look` makes the pictures).
  - Found by `--hands`: a spell could not be dropped on the own Hero, because everything below y 745 counted as "back into the hand". Now only the corner where the hand is.
- 28 Dec 13:00, the owner on FLAMBE: "it goes through the pan". Found and fixed (branch godot-trial): lamp posts through the pan on its way in and out (it is carried 1.45 higher away from the stove), burner and wave flames through its bottom (shader function `metal()`: a flame below the pan ends at its underside, leaning included), the great flame cut the cards in a straight line (near flames start above them), cards through the rim (thrown higher, from where the pan stands), a hard line in the sauce (glow without depth test).
  - RULE for every big move: solid things stay solid. Before showing a move, look at stills of every moment where two things cross, not only at the best ones.

