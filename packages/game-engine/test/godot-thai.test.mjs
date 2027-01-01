// The Godot client shows Thai that tools/godot-engine/build_client.py wrote into its data. 28 Dec 2026: 205 cards and 87 Hero Powers were English there.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
const url = (p) => new URL('../../../' + p, import.meta.url), data = JSON.parse(fs.readFileSync(url('apps/godot-client/data/game.json'), 'utf8'));
const now = JSON.parse(execFileSync(process.execPath, [url('tools/godot-engine/thai.mjs').pathname], { encoding: 'utf8' }));

test('Godot client: every card, Hero Power and boss text has Thai, and it is the Thai of today (else run tools/godot-engine/build_client.py)', () => {
  const bad = [];
  for (const [k, c] of Object.entries(data.cards)) if (c.text && (!c.textTH || c.textTH !== (now.cards[k] || now.tale.cards[k]?.textTH))) bad.push(k);
  for (const [k, t] of Object.entries(now.powers)) { const [h, p] = k.split('.'); if (!t || data.heroes[h][p].textTH !== t) bad.push(k); }
  for (const [k, h] of Object.entries(data.heroes)) if (h.p2Desc && !/[ก-๙]/.test(h.p2DescTH)) bad.push(k);
  assert.deepEqual(bad, []);
  assert.deepEqual(data.thai.log, now.log);
});
test('Godot client: no Thai line may break inside a loan word', () => {
  const bad = Object.values(now.cards).filter((t) => /มิ\u200b|มิน\u200b|ดา\u200bเมจ|เวท\u200bม|การ\u200b์ด/.test(t));
  assert.deepEqual(bad, []);
});
test('Godot client: no lambda uses a local variable that gets its value only afterwards', () => { // 28 Dec 2026: the 1x/2x/3x button did nothing at all
  const dir = url('apps/godot-client/'), bad = [];
  for (const f of fs.readdirSync(dir)) if (f.endsWith('.gd')) for (const l of fs.readFileSync(new URL(f, dir), 'utf8').split('\n')) if (/\bvar (\w+)(?:: \w+)?; \1 = [^\n]*func\([^\n]*\b\1\./.test(l)) bad.push(`${f}: ${l.trim().slice(0, 90)}`);
  assert.deepEqual(bad, []);
});
