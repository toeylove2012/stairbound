// The voices may be used only with the name of their maker: as long as they are in the game, he stands in CREDITS.md and on the credits page, with the licence and what was changed.
import { test } from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
const root = new URL('../../../', import.meta.url), read = (p) => fs.readFileSync(new URL(p, root), 'utf8');
test('who lends his voice is named, in the game and in the repository', () => {
  if (!fs.readdirSync(new URL('apps/godot-client/sfx/', root)).some((f) => f.startsWith('vo_'))) return;
  for (const t of [read('CREDITS.md'), read('apps/godot-client/pages.gd')]) for (const w of ['Dillon Becker', 'CC BY 4.0', 'https://creativecommons.org/licenses/by/4.0/', 'Super Dialogue Audio Pack']) assert.ok(t.includes(w), w);
  assert.match(read('apps/godot-client/main.gd'), /pages\.credits/);
});
