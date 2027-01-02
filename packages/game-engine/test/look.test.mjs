// The look of the match (the owner's pictures, 2 Jan 2027): every world has its frame and the mask of its window, every Hero and boss his cut-out portrait, every board its stage.
import test from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const root = new URL('../../../', import.meta.url), at = (p) => new URL(p, root), read = (p) => fs.readFileSync(at(p), 'utf8'), has = (p) => fs.existsSync(at(p));
const unit = read('apps/godot-client/unit.gd'), card = read('apps/godot-client/card.gd'), match = read('apps/godot-client/match.gd'), data = JSON.parse(read('apps/godot-client/data/game.json'));
test('every frame a minion can wear is there, with the mask of its window', () => {
  const worlds = new Set(['iron', 'bolt', 'ice', 'rune', ...['WORLD', 'PEOPLE', 'CLASS'].flatMap((k) => [...unit.match(new RegExp(`const ${k} := \\{(.*?)\\}`))[1].matchAll(/: "(\w+)"/g)].map((m) => m[1]))]);
  assert.ok(worlds.size >= 12); assert.deepEqual([...worlds].flatMap((k) => [`${k}.webp`, `${k}_in.webp`]).filter((f) => !has('apps/godot-client/art/fr/' + f)), []);
});
test('every face has a portrait for the table, every board a stage', () => {
  assert.deepEqual([...new Set(Object.values(data.faces))].map((f) => f.split('/').pop()).filter((f) => !has(`apps/web-client/public/assets/bust/${f}.webp`)), []);
  const boards = [...match.match(/const SLOTS := \[(.*?)\]/)[1].matchAll(/"(\w+)"/g)].map((m) => m[1]); assert.equal(boards.length, 7); assert.deepEqual(boards.filter((b) => !has(`apps/web-client/public/assets/stage_${b}.webp`)), []);
});
test('every class has its own colour on the card, and no two are alike', () => {
  const dye = [...card.match(/const DYE := \{(.*?)\}/)[1].matchAll(/"(\w+)": (Color\([^)]*\))/g)].map((m) => [m[1], m[2]]); const names = dye.map((d) => d[0]);
  assert.deepEqual([...new Set(Object.values(data.cards).map((c) => c.cardClass || 'neutral'))].filter((k) => !names.includes(k)), []); assert.equal(new Set(dye.map((d) => d[1])).size, dye.length);
});
