// The look of the match (the owner's pictures, 2 Jan 2027): every world has its frame and the mask of its window, every Hero and boss his cut-out portrait, every board its stage.
import test from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const root = new URL('../../../', import.meta.url), at = (p) => new URL(p, root), read = (p) => fs.readFileSync(at(p), 'utf8'), has = (p) => fs.existsSync(at(p));
const unit = read('apps/godot-client/unit.gd'), card = read('apps/godot-client/card.gd'), match = read('apps/godot-client/match.gd'), data = JSON.parse(read('apps/godot-client/data/game.json'));
test('every frame a minion can wear is there, with the mask of its window', () => {
  const worlds = new Set(['iron', 'bolt', 'ice', 'rune', ...['WORLD', 'PEOPLE', 'CLASS'].flatMap((k) => [...unit.match(new RegExp(`const ${k} := \\{(.*?)\\}`))[1].matchAll(/: "(\w+)"/g)].map((m) => m[1]))]);
  assert.ok(worlds.size >= 12); assert.deepEqual([...worlds].flatMap((k) => [`${k}.webp`, `${k}_in.webp`]).filter((f) => !has('apps/godot-client/art/fr/' + f)), []);
});
test('every face has a portrait for the table, every board a stage', () => {
  assert.deepEqual([...new Set(Object.values(data.faces))].map((f) => f.split('/').pop()).filter((f) => !has(`apps/web-client/public/assets/bust/${f}${data.cut.includes(f) ? '_c' : ''}.webp`)), []);
  const boards = [...match.match(/const SLOTS := \[(.*?)\]/)[1].matchAll(/"(\w+)"/g)].map((m) => m[1]); assert.equal(boards.length, 7); assert.deepEqual(boards.filter((b) => !has(`apps/web-client/public/assets/stage_${b}.webp`)), []);
});
test('every class has its own colour on the card, and no two are alike', () => {
  const dye = [...card.match(/const DYE := \{(.*?)\}/)[1].matchAll(/"(\w+)": (Color\([^)]*\))/g)].map((m) => [m[1], m[2]]); const names = dye.map((d) => d[0]);
  assert.deepEqual([...new Set(Object.values(data.cards).map((c) => c.cardClass || 'neutral'))].filter((k) => !names.includes(k)), []); assert.equal(new Set(dye.map((d) => d[1])).size, dye.length);
});
// The pages (2 Jan 2027): one world of our own, a stone stair at night with sky lanterns. Nothing of the old kit (wood, leather, foil packs, a violet dust bottle, a row of blue crystals) may come back, and no page may ask for a picture that is not there.
test('the pages are made of steel, stone and lanterns, and every piece they ask for is there', () => {
  const gd = fs.readdirSync(at('apps/godot-client')).filter((f) => f.endsWith('.gd')).map((f) => [f, read('apps/godot-client/' + f)]), all = gd.map((x) => x[1]).join('\n');
  const asked = [...new Set([...all.matchAll(/"res:\/\/(art\/[\w/]+\.(?:webp|png))"/g)].map((m) => m[1]))]; assert.ok(asked.length > 25); assert.deepEqual(asked.filter((f) => !has('apps/godot-client/' + f)), []);
  const names = [...all.matchAll(/\[?"((?:ic|sq|plate)_?\w*)"/g)].map((m) => m[1]).filter((n) => /^(ic_\w+|sq(_on)?)$/.test(n)); assert.ok(names.length > 2); assert.deepEqual([...new Set([...names, ...'shut oil coin book dummy comet cards lamp dark lock wheel back stair'.split(' ').map((k) => 'ic_' + k)])].filter((n) => !has(`apps/godot-client/art/kit/${n}.webp`)), []);
  const rooms = [...new Set([...all.matchAll(/"(ui\/(?:night|scene|room)_\w+)"/g)].map((m) => m[1]))]; assert.ok(rooms.length >= 9); assert.deepEqual(rooms.filter((r) => !has(`apps/web-client/public/assets/${r}.webp`)), []); assert.deepEqual(rooms.filter((r) => r.startsWith('ui/room_')), []);
  for (const k of Object.keys(data.heroes).filter((k) => data.heroes[k].selectable)) assert.ok(has(`apps/godot-client/art/kit/sign_${k}.webp`), 'sign of ' + k);
  for (const old of ['button_wood', 'kit/plaque', 'panel_dark', 'icon_pack', 'icon_dust', 'pack_moonstair', 'cardback_stair', 'orb.webp', 'emblem_']) assert.ok(!all.includes(old), 'the old kit is back: ' + old);
});
test('the new words are the same in both languages: lanterns and lamp oil, no packs and no dust', () => {
  const pages = ['pages.gd', 'main.gd', 'road.gd'].map((f) => read('apps/godot-client/' + f)).join('\n'); const said = [...pages.matchAll(/A\.L\("([^"]*)",\s*"([^"]*)"/g)].filter((m) => !/Sound Pack|Audio Pack/.test(m[1]));
  assert.ok(said.length > 120); assert.deepEqual(said.filter((m) => /\bpacks?\b|\bdust\b/i.test(m[1]) || /ซอง(?!อ)|ผง/.test(m[2])).map((m) => m[1]), []);
});
// Names of our own (the owner, 2 Jan 2027): the whole class tree and its skills read like one well-known MMO before. None of those names may come back as a class, a skill or a promotion.
test('no class, skill or quest carries a job name of another game', () => {
  const theirs = /\b(Swordsman|Swordman|Knight|Crusader|Paladin|Magician|Mage|Wizard|Warlock|Sage|Sorcerer|Thief|Assassin|Rogue|Stalker|Archer|Hunter|Ranger|Bard|Dancer|Minstrel|Acolyte|Priest|Monk|Champion|Merchant|Blacksmith|Alchemist|Novice|Ninja|Gunslinger)\b/;
  const mine = Object.entries(data.heroes).filter(([, h]) => !h.boss).flatMap(([, h]) => [h.name, h.className, h.path, h.power && h.power.name]).filter(Boolean), quests = Object.values(data.cards).filter((c) => c.type === 'quest').flatMap((c) => [c.name, c.text, c.textTH]).filter(Boolean);
  assert.ok(mine.length > 80 && quests.length > 30); assert.deepEqual([...mine, ...quests].filter((n) => theirs.test(n)), []);
  for (const n of ['Fire Bolt', 'Heal', 'Overcharge', 'Double Shot', 'Fire Ball', 'Lightning Bolt', 'Blessing', 'Orc Warrior', 'Kobold Archer', 'Stalactite Golem', 'Whisper', 'Baphomet', 'Doppelganger', 'Hunter Bow', 'Novice Cutter']) assert.ok(![...Object.values(data.cards), ...Object.values(data.heroes), ...Object.values(data.heroes).map((h) => h.power || {})].some((x) => x.name === n), n);
});
// add_bus() in the browser puts the new bus in front of Master: every sound runs in a circle and nobody hears anything (2 Jan 2027). `tools/web_sound.mjs` listens to the finished web build before it goes online.
test('the sound buses are made with bus_count, never with add_bus, and the deploy listens first', () => {
  const gd = fs.readdirSync(at('apps/godot-client')).filter((f) => f.endsWith('.gd')).map((f) => read('apps/godot-client/' + f).replace(/#.*$/gm, '')).join('\n');
  assert.ok(!/\.add_bus\(/.test(gd)); assert.match(gd, /AudioServer\.bus_count = /); assert.match(read('.github/workflows/pages.yml'), /web_sound\.mjs/);
});
