// Every card of the Godot client has an effect of its own (apps/godot-client/data/card_fx.json, drawn by vfx.gd). A new card without a line fails here.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { CARDS, HEROES } from '../../shared-data/src/index.js';
const at = (p) => new URL('../../../apps/godot-client/' + p, import.meta.url);
const FX = JSON.parse(readFileSync(at('data/card_fx.json'), 'utf8')), INK = readFileSync(at('vfx.gd'), 'utf8'), GAME = JSON.parse(readFileSync(at('data/game.json'), 'utf8'));
const block = (n) => INK.slice(INK.indexOf(`const ${n} := {`), INK.indexOf('"}', INK.indexOf(`const ${n} := {`)) + 2), keys = (n) => new Set([...block(n).matchAll(/"([a-z]+)":\s*"/g)].map((m) => m[1]));
const THINGS = keys('THING'), PAINTS = keys('PAINT'), WAYS = ['dart', 'arc', 'fall', 'beam', 'sweep', 'pop'];
test('every minion and every spell has an effect of its own, and no two are the same', () => {
  const seen = new Map();
  for (const [id, c] of Object.entries(CARDS)) {
    if (c.type === 'quest') continue;
    assert.ok(FX[id], `${id} (${c.name}) has no line in card_fx.json`);
    assert.ok(!seen.has(FX[id]), `${id} looks exactly like ${seen.get(FX[id])}`); seen.set(FX[id], id);
    const parts = FX[id].split(' | ').map((s) => s.split(' '));
    if (c.type === 'minion' || c.type === 'weapon') assert.ok(!parts[0][0].startsWith('@') && !WAYS.includes(parts[0][0]), `${id} does not say how it strikes`);
  }
});
test('the effects are made of things and paints that exist, and every class has one for its Hero Power', () => {
  for (const [id, l] of Object.entries(FX)) for (const s of l.split(' | ')) {
    const w = s.split(' '), sign = w[0][0] === '@', paint = sign ? w[2] : WAYS.includes(w[0]) ? w[2] : w[1], things = sign ? [w[1]] : WAYS.includes(w[0]) ? w.slice(3) : [w[2], ...w.slice(3).map((x) => x.replace('>', ''))];
    assert.ok(PAINTS.has(paint.replace('~', '')), `${id}: no paint ${paint}`); for (const t of things) assert.ok(THINGS.has(t), `${id}: no thing ${t}`);
    if (!sign) assert.ok(INK.includes(`\t"${WAYS.includes(w[0]) ? w[1] : w[0]}":`), `${id}: no mark in "${s}"`);
  }
  for (const id of Object.keys(HEROES)) assert.ok(FX['power:' + id], `no effect for the Hero Power of ${id}`);
});
test('the Godot client has the same elements as the rules', () => {
  for (const [id, c] of Object.entries(CARDS)) assert.equal(GAME.cards[id].elem, c.elem, `${id}: run tools/godot-engine/build_client.py`);
});
test('Godot: where the English text names the element of the damage, the Thai text does too, in the form the client turns into a sign', () => {
  const G = JSON.parse(readFileSync(new URL('../../../apps/godot-client/data/game.json', import.meta.url), 'utf8')), th = { Fire: 'ไฟ', Wood: 'ไม้', Wind: 'ลม', Earth: 'ดิน', Lightning: 'สายฟ้า', Water: 'น้ำ', Holy: 'แสง', Shadow: 'เงา' }, wrong = [];
  for (const [id, c] of Object.entries(G.cards)) {
    const en = (c.text || '').replace(/<[^>]+>/g, '').match(/[\d–]+ (?:AoE )?(Fire|Wood|Wind|Earth|Lightning|Water|Holy|Shadow) (?:AoE )?(?:dmg|damage)/); if (!en || !c.textTH) continue;
    if (!new RegExp(`ดาเมจ\\u200b*(หมู่)?\\u200b*${th[en[1]]}[ \\u200b\\u00a0]*[\\d–]+`).test(c.textTH.replace(/<[^>]+>/g, ''))) wrong.push(`${id}: ${c.textTH}`);
  }
  assert.deepEqual(wrong, []);
});
