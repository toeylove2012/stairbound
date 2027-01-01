# Voices of the minions: the order

The script is `tools/audio/vo_script.tsv` (185 minions, three clips each: play, attack, death). It replaces the first blueprint: no line is used twice, and every voice fits the PICTURE of the card.
22 minions that are things (walls, bombs, carts, eggs ...) get no voice; they are not in the list.

## Two kinds of clips
- `kind = words`: an actor says the line exactly as written, in English, with the voice in the column `voice`. Short, full of character, clean. Orcs, goblins and the drowned pirate may sound rough.
- `kind = beast, undead, demon, machine`: NO human language. The columns describe what the creature does. An animal sounds like that animal, a ghoul like a ghoul, a demon like a demon (growls, or a tongue that does not exist).
  - It must come from a throat: performed growls, hisses, howls, moans, breaths, clicks, then pitch, layers and space on top. Two or three layers make a big creature (one low, one at normal pitch, one of breath).
  - NOT made of beeps, sine waves, square waves or plain noise. That was tried once and friends laughed at it.
  - Nobody may hear a person reading "roar" or "growl". If a clip contains a spoken word, do it again.

## Rules
- Nothing cut out of another game, film, anime or sound library without a free licence. No line and no voice that imitates a known character of another game.
- Effects are baked into the file (reverb, pitch), because the web version can not do them. Keep the reverb short, the words clear.
- Length: **never cut a word or a cry off.** Aim for play 4 s, attack 2 s, death 3 s; if the take is longer, let it finish (ceiling play 5.5 s, attack 3 s, death 4 s; still longer: a quicker take, not a cut). Nothing before the first sound. End with the voice's own end and its short tail.
- It must be heard on a phone: at least a fifth of the energy above 350 Hz. Deep layers only under a middle one.
- Format: mp3, mono, 44100 Hz, 64 kbps or better (wav is welcome too). Loudness does not matter, it is made equal afterwards.
- File names: `<card_id>_play.mp3`, `<card_id>_attack.mp3`, `<card_id>_death.mp3`, exactly the card_id of the list.

## Delivery
One zip for each batch (column `batch`): `vo_batch1.zip` ... `vo_batch5.zip`. If a batch is too much at once: parts `vo_batch1a.zip`, `vo_batch1b.zip`. Say at the end which card_ids are in it and which are still missing. Do not push to this repository; the zips are taken in with `python3 tools/audio/lines.py <zip>`.
