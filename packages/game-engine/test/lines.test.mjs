// Spoken lines of minions (tools/audio/lines.py -> apps/godot-client/data/lines.json + lines/*.mp3): nobody unknown, no file missing, none left over, and the web build brings them beside the package.
import { test } from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const app = new URL('../../../apps/godot-client/', import.meta.url), read = (p) => fs.readFileSync(new URL(p, app), 'utf8');
test('the spoken lines fit the cards and their files', () => {
  assert.match(read('export_presets.cfg'), /name="Web"[\s\S]*?exclude_filter="[^"]*lines\/\*\.mp3/); assert.match(read('../../.github/workflows/pages.yml'), /cp lines\/\*\.mp3/);
  if (!fs.existsSync(new URL('data/lines.json', app))) return;
  const T = JSON.parse(read('data/lines.json')), C = JSON.parse(read('data/game.json')).cards, have = fs.readdirSync(new URL('lines/', app)).filter((f) => f.endsWith('.mp3')).map((f) => f.slice(0, -4)), used = new Set(Object.values(T).flatMap((l) => Object.values(l)));
  assert.deepEqual(Object.keys(T).filter((k) => C[k]?.type !== 'minion'), []); assert.deepEqual([...used].filter((f) => !have.includes(f)), []); assert.deepEqual(have.filter((f) => !used.has(f)), []);
});
