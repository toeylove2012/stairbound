// Spoken lines of minions (tools/audio/lines.py -> apps/godot-client/data/lines.json + lines/*.mp3): nobody unknown, no file missing, none left over, and the web build brings them beside the package.
import { test } from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const app = new URL('../../../apps/godot-client/', import.meta.url), read = (p) => fs.readFileSync(new URL(p, app), 'utf8');
test('the spoken lines fit the cards and their files', () => {
  assert.match(read('export_presets.cfg'), /name="Web"[\s\S]*?exclude_filter="[^"]*lines\/\*\.mp3/); assert.match(read('../../.github/workflows/pages.yml'), /cp lines\/\*\.mp3/);
  if (!fs.existsSync(new URL('data/lines.json', app))) return;
  const T = JSON.parse(read('data/lines.json')), C = JSON.parse(read('data/game.json')).cards, have = fs.readdirSync(new URL('lines/', app)).filter((f) => f.endsWith('.mp3')).map((f) => f.slice(0, -4)), S = JSON.parse(read('data/tale_lines.json')), used = new Set([...Object.values(T).flatMap((l) => Object.values(l)), ...Object.values(S).flatMap((l) => Object.values(l).map((q) => q[0]))]);
  assert.deepEqual(Object.keys(T).filter((k) => C[k]?.type !== 'minion'), []); assert.deepEqual([...used].filter((f) => !have.includes(f)), []); assert.deepEqual(have.filter((f) => !used.has(f)), []);
});
test('the story is spoken in both languages, and the voices say the words of today', () => { // who changes a sentence in tale.json has to order its voice again (vo_tale.tsv is what was ordered)
  const t = JSON.parse(read('../../tools/godot-engine/tale.json')), S = JSON.parse(read('data/tale_lines.json')), want = {};
  t.intro.forEach((q, i) => { want[`tale_intro${i + 1}`] = q; }); want.tale_last = t.last;
  t.scenes.forEach((s, i) => { want[`tale_${i + 1}_say`] = s.say; want[`tale_${i + 1}_end`] = s.end; s.steps.forEach((x, j) => { want[`tale_${i + 1}_step${j + 1}`] = x.t; }); });
  for (const [k, b] of Object.entries(t.bosses)) { want[`${k}_meet`] = b[0]; want[`${k}_lit`] = b[1]; }
  const plain = (q) => q.replace(/\n/g, ' ').replace(/^\(|\)$/g, ''), said = Object.fromEntries(read('../../tools/audio/vo_tale.tsv').trim().split('\n').slice(1).map((l) => l.split('\t')).map((c) => [c[0], [c[5], c[6]]]));
  for (const k in want) { assert.deepEqual(said[k], want[k].map(plain), k); for (const q of ['en', 'th']) { const c = S[k]?.[q]; assert.ok(c, `${k} ${q} has no voice`); assert.ok(c[1] > 0.5 && c[1] < 14, `${k} ${q} ${c[1]} s`); } }
});
test('who speaks English speaks Thai too', () => {
  const T = JSON.parse(read('data/lines.json')), no = [];
  for (const l of read('../../tools/audio/vo_script_th.tsv').trim().split('\n').slice(1)) for (const k of ['play_th', 'attack_th', 'death_th']) if (!T[l.split('\t')[1]]?.[k]) no.push(l.split('\t')[1] + ' ' + k);
  assert.deepEqual(no, []);
});
