# Stairbound: the first scene in Godot

Decided 27 Dec 2026 with the owner. The web game in this repo stays playable as the reference. Nothing is released without a clear yes.
Answer in Thai, short, phone-sized. Show pictures or a clip first.

## What to build
A separate Godot 4 project in `godot-trial/` (branch `godot-trial`, made from `main`). GDScript, Mobile renderer, landscape, 1600 x 900 stage, wide screens show more at the sides.
- Board Aldermere (`apps/web-client/public/assets/board_aldermere_pc.webp`), both Heroes in their brass arches: Barbazza (`ow/hd/hero_barbazza.webp`) against Maud (`ow/hd/hero_maud.webp`), Health badges, decks on their landings (`ui/board/deck_rest_aldermere.webp`, `cardback_stair.webp`), End Turn button.
- Six minions, only with our own new art (`public/assets/ow/`): Pitchfork Imp, Halo Moth, Crested Ridgebird against Beelzebub, Bell Wraith, Mimic. They can be tapped and can attack; numbers come out right, no other rules, no AI.
- One big move: Flambe for Everyone (`chf_flambe_for_everyone`, 7 Mana, 5 damage to ALL enemies). Blue and orange flame rolls over the whole enemy side. Our own idea: nothing out of an anime. Particles, a shader for the fire, light on the board, camera, sound from our own files.
- A frame meter like the web one: FPS, longest frame, p95 of the last 600 frames; a button that plays the big move ten times in a row and shows the p95 of that run.
- The same move on the web board, so that the two can be compared on one phone. Web: compile the shaders before the match starts, not when the move is played.

## What to hand over
An APK (debug-signed) for the owner's Android phone, a link or build of the web version, a clip of both, the size of each download.

## How to decide
Same phone, same move, ten times: looks side by side, p95 and longest frame. Up to 17 ms is smooth. Move only if Godot is clearly better.
A move would mean: rules 2,400 lines, screens and effects 12,200, styles 3,000 and all tests written again. Pictures, sounds and the 400 cards of data carry over. iPhone players would need a store app.

## Needed
Network access to `downloads.godotengine.org`, `github.com`, `release-assets.githubusercontent.com`, `objects.githubusercontent.com` (Godot and its export templates) and `dl.google.com` (Android build tools).

## Where it stands (28 Dec 2026, 08:00)
- Built in `godot-trial/` with Godot 4.5: board, two Heroes, six minions that fight, the frame meter, x10, and the big move. The same project exports to Android (35 MB APK) and to the browser (38 MB + 6 MB, not published).
- The move follows the method of the owner's reference clip, with an object of our own: the chef's great copper pan. A stair of light is drawn on a stove plate, the pan lands and tosses three times, it catches fire, the fire rolls over everybody, the pan bursts and the damage lands. All of it is a function of time (`flambe.gd`): no simulation, one draw call per thing, 260 + 64 + 9 flames, 850 sparks.
- Renderer: Compatibility (OpenGL ES 3), not Mobile (Vulkan): it is the one that also runs in a browser, and the only one that can be looked at in the workshop. The 2D table is drawn into a picture that stands behind the 3D stage, because that renderer cannot put a canvas behind 3D.
- Everything is drawn once behind a curtain at the start, so no shader is compiled while the move plays.
- NOT known yet: how smooth it is on a real phone. The workshop has no graphics card; its frame times mean nothing. The owner presses x10 and reads the line at the top left.
- NOT done: the same pan in the web game, for a side-by-side.
- Pictures without a phone: `godot --path godot-trial -- --shot=1.2,5.4 --out=/tmp`; film: `--write-movie film.avi -- --film`.
- Second look (the first one was judged 6-7 out of 10 beside the reference clip): (1) mist round the plate and smoke that takes the colour of the fire; (2) the plate is a carved relief (`tools/make_plate.py`: tiles, chips, cracks, bolts) lit by the fire above it, with eight iron lamps on the rim; (3) thin lines in the drawing, sparks are short streaks; (4) darker fire and metal, so the pan can be read inside its own fire; (5) the broken pan is a second mesh with real thickness, smooth faces and torn edges that cool, bounces once and burns away.
- `Smoke: on/off` in the trial: press x10 once with each, the difference is the price of the smoke. If the phone is over 17 ms (p95): first smoke off, then fewer flames in the wave, then the noise look-ups in `floor.gdshader`.

## The standard every big move follows (owner, 28 Dec 2026)
The owner's verdict on the old moves: "skill, cut to a film, boom: I can guess it". So:
1. No cut and no blackout: the table itself turns into the place of the move.
2. The one who casts stays calm; the world is late. The blow and its result are two different moments.
3. The enemies' real cards are in it (`_halves()`, `take()`): lifted, cut, cooked. Never an effect over an empty row.
4. One moment belongs to the player: the move stops at `hold_at`, a ring shows, he taps (or it goes on after `wait` seconds; longer = more aura).
5. A silence before the result. The damage number comes when something hits the table, and the table jumps (`land`).
6. One bright moment only. Measured in the reference clip: 71 % of the picture is dark, white never covers more than 10 %, a flash rises in 1-2 frames and is gone in 0.2-0.4 s.
7. Every move has another ending. Ronin: everything falls apart in silence. Flambe: they are served.
8. Own objects and figures only; clips the owner sends are for the method (arc meshes for a blade, layered sounds), never for pictures or sounds.
- First number from a phone: p95 23 ms (before the second look). Now the sharpness of the 3D picture follows the phone between two moves (`_tune`, 55-100 %); wait for the next x10 line, which also says Hz and size.
- Done: Final Judgement (`judgement.gd`), Flambe for Everyone (`flambe.gd`), The Last Cut (`last_cut.gd`: the cleaver never touches; what stood in its mirror is cut as well). To do, in this order: Grand Banquet, White Light Prism, Grand Kaleidoscope, Midnight Symphony, then the older films (All-In Punch, Fire Ball / Four-Element Vortex, Eightfold Slash, Last Candle, Ifrit, Nightfall, Thorn Lich, Stopped Lake, Master of Measures, Minute-Hand Duelist).
- 28 Dec 2026, 10:23, the owner on this direction: "you have cracked my brief". Keep it.
- `nudge` moves the enemies aside, `holds(slot)` / `holds_hero()` hide what the move has taken, `back.grey` turns the table into two tones for two frames.
