// The songs of a match (apps/godot-client/game.gd TRACKS): files are there, cuts make sense, loops are whole bars, and the web build brings every newer song beside the package.
import { test } from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const read = (p) => fs.readFileSync(new URL('../../../' + p, import.meta.url), 'utf8'), gd = read('apps/godot-client/game.gd');
const table = (n) => { const i = gd.indexOf(`const ${n} := `) + `const ${n} := `.length, open = gd[i], shut = open === '{' ? '}' : ']'; let k = i, d = 0; do { if (gd[k] === open) d++; if (gd[k] === shut) d--; k++; } while (d); return JSON.parse(gd.slice(i, k)); };
const T = table('TRACKS'), there = (f) => fs.existsSync(new URL(`../../../apps/godot-client/music/${f}.mp3`, import.meta.url));
test('every song is there and every cut runs: enter <= drop < to, from..to whole bars', () => {
  assert.ok(Object.keys(T).length >= 13);
  for (const [k, t] of Object.entries(T)) { assert.ok(there(t.file), t.file); for (const [n, c] of Object.entries(t)) if (typeof c === 'object') { const bars = (c.to - c.from) / t.bar; assert.ok(c.enter >= 0 && c.enter <= c.drop && c.drop < c.to && c.from < c.to, `${k} ${n}`); assert.ok(Math.abs(bars - Math.round(bars)) < 0.03, `${k} ${n}: ${bars} bars`); } }
});
test('the pools hold the right songs: no menu song in a fight, every pool song has its cuts', () => {
  for (const k of table('HERO_POOL')) assert.ok(T[k].hero && T[k].climax, k); for (const k of table('TURN_POOL')) assert.ok(T[k].turn, k); for (const k of Object.values(table('CLASS_HERO_TRACK'))) assert.ok(T[k].hero && T[k].climax, k); for (const f of table('BOSS_POOL')) assert.ok(there(f), f);
  assert.ok(![...table('HERO_POOL'), ...table('TURN_POOL'), ...table('BOSS_POOL')].some((k) => k.startsWith('menu')));
});
test('on the web every song and every sentence lies beside the package, none inside (first load 21 MB, was 46)', () => {
  assert.match(read('apps/godot-client/export_presets.cfg'), /name="Web"[\s\S]*?exclude_filter="[^"]*test\/\*,\*\.jpg[^"]*music\/\*\.mp3,lines\/\*\.mp3/); assert.match(read('.github/workflows/pages.yml'), /cp music\/\*\.mp3/);
});
