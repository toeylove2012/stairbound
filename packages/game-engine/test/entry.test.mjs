// Entrances of legends (apps/godot-client/entry.gd): who has one is a legend of the game, its scene is written (in, out, rest), its painted layers, its music and its shaders are there.
import { test } from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const app = new URL('../../../apps/godot-client/', import.meta.url), read = (p) => fs.readFileSync(new URL(p, app), 'utf8');
test('every entrance has all its parts', () => {
  const s = read('entry.gd'), own = JSON.parse(s.match(/const OWN := (\{.*?\})/s)[1]), layers = JSON.parse(s.match(/const LAYERS := (\{.*?\})/s)[1]), C = JSON.parse(read('data/game.json')).cards, L = JSON.parse(read('data/lines.json'));
  for (const [id, k] of Object.entries(own)) {
    assert.equal(C[id]?.type, 'minion', id); for (const p of ['in', 'out', 'rest']) assert.ok(s.includes(`static func ${k}_${p}(`), `${k}_${p}`); for (const q of ['enter', 'leave']) assert.ok(L[id]?.[q], `${id} ${q}`);
    for (const f of layers[k] ?? []) assert.ok(fs.existsSync(new URL(`../web-client/public/assets/${f}.webp`, app)), f);
  }
  for (const m of s.matchAll(/_sheet\([^,]+, "(\w+)"/g)) assert.ok(fs.existsSync(new URL(`shaders/${m[1]}.gdshader`, app)), m[1]);
  for (const f of ['entry.gd', 'match.gd', 'game.gd']) for (const m of read(f).matchAll(/\.sound\("(\w+)"/g)) assert.ok(fs.existsSync(new URL(`sfx/${m[1]}.mp3`, app)) || fs.existsSync(new URL(`sfx/${m[1]}_1.mp3`, app)), `${f}: ${m[1]}`);
});
