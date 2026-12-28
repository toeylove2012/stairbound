// The Godot client shows Thai that tools/godot-engine/build_client.py wrote into its data. 28 Dec 2026: 205 cards and 87 Hero Powers were English there.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
const url = (p) => new URL('../../../' + p, import.meta.url), data = JSON.parse(fs.readFileSync(url('apps/godot-client/data/game.json'), 'utf8'));
const now = JSON.parse(execFileSync(process.execPath, [url('tools/godot-engine/thai.mjs').pathname], { encoding: 'utf8' }));

test('Godot client: every card, Hero Power and boss text has Thai, and it is the Thai of today (else run tools/godot-engine/build_client.py)', () => {
  const bad = [];
  for (const [k, c] of Object.entries(data.cards)) if (c.text && (!c.textTH || c.textTH !== now.cards[k])) bad.push(k);
  for (const [k, t] of Object.entries(now.powers)) { const [h, p] = k.split('.'); if (!t || data.heroes[h][p].textTH !== t) bad.push(k); }
  for (const [k, h] of Object.entries(data.heroes)) if (h.p2Desc && !/[ก-๙]/.test(h.p2DescTH)) bad.push(k);
  assert.deepEqual(bad, []);
  assert.deepEqual(data.thai.log, now.log);
});
test('Godot client: no Thai line may break inside a loan word', () => {
  const bad = Object.values(now.cards).filter((t) => /มิ\u200b|มิน\u200b|ดา\u200bเมจ|เวท\u200bม|การ\u200b์ด/.test(t));
  assert.deepEqual(bad, []);
});
