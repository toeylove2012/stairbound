// Cards whose rule is easy to break by accident: each one does what its text says.
import test from 'node:test';
import assert from 'node:assert/strict';
import * as E from '../src/index.js';
import { makeMinion, gainCoins } from '../src/state.js';
import { clockCandidates } from '../src/ai.js';
import { CARDS, HEROES, QUESTS, LODESTAR_POOLS } from '../../shared-data/src/index.js';

const duel = () => { const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: 'acolyte', hero1: 'swordsman', seed: 5 }); Object.assign(g, { active: 0, turn: 9 }); for (const p of g.players) Object.assign(p, { hand: [], board: [], secrets: [], mana: 10, maxMana: 10, hp: 30, armor: 0 }); return g; };
const put = (g, side, id, x = {}) => { const m = { ...makeMinion(g, id, side), sick: false, attacks: 1, ...x }; g.players[side].board.push(m); return m; };
const play = (g, id, target = null) => { g.players[0].hand = [{ uid: g.uid++, id }]; assert.ok(E.playCard(g, 0, 0, target), id); }, ref = (m) => ({ side: m.side, kind: 'minion', uid: m.uid }), face = { side: 1, kind: 'hero' };

test('original: Lex Mark doubles the next damage, once', () => { const g = duel(), m = put(g, 1, 'neu_stalactite_golem', { hp: 20, maxHp: 20, taunt: false }); g.cards = { ...CARDS, neu_stalactite_golem: { ...CARDS.neu_stalactite_golem, elem: undefined } };
  play(g, 'sig_mark_of_judgment', ref(m)); assert.equal(m.judged, true); play(g, 'mg_lightning_bolt', ref(m)); assert.equal(m.hp, 14); play(g, 'mg_lightning_bolt', ref(m)); assert.equal(m.hp, 11); });
test('original: Suffragium makes only the next Spell cheaper', () => { const g = duel(), p = g.players[0]; play(g, 'ac_shared_chant'); const s = { uid: g.uid++, id: 'mg_howling_blizzard' }; assert.equal(E.effectiveCost(g, 0, s), CARDS.mg_howling_blizzard.cost - 3); p.mana = 10; play(g, 'mg_howling_blizzard'); assert.equal(E.effectiveCost(g, 0, s), CARDS.mg_howling_blizzard.cost); });
test('original: Magnus Exorcismus burns Undead and Demons', () => { const g = duel(), a = put(g, 1, 'sw_orc_warrior', { hp: 9, maxHp: 9 }), b = put(g, 1, 'tok_grave_cellist', { hp: 9, maxHp: 9 }); play(g, 'ac_great_exorcism'); const e = CARDS.ac_great_exorcism.effect; assert.deepEqual([a.hp, b.hp], [9 - e.amount, 9 - e.vs.amount]); });
test('original: Kaizel brings back from death, Drifting Spirit and Wind Walk dodge, Cicada leaves a body that dodges', () => { const g = duel(), m = put(g, 0, 'sw_orc_warrior'); play(g, 'sig_second_breath', ref(m)); assert.equal(m.reborn, true); play(g, 'sig_drifting_spirit'); assert.ok(m.dodge && !m.shield); const n = put(g, 0, 'sw_orc_warrior'); play(g, 'ar_borrowed_breeze', ref(n)); assert.equal(n.dodge, true); play(g, 'sig_empty_robe_trick'); assert.equal(g.players[0].board.at(-1).dodge, true); });
test('original: Final Strike burns your own life but never kills you; All-In Punch and the spear are Neutral', () => { const g = duel(), p = g.players[0]; p.hp = 2; play(g, 'nj_all_or_nothing', face); assert.deepEqual([p.hp, g.players[1].hp], [1, 30 - CARDS.nj_all_or_nothing.effect.amount]); for (const id of ['sig_all_in_punch', 'sig_tigers_roar', 'sig_hundred_spears', 'sig_piercing_high_note']) assert.ok(!CARDS[id].elem && !CARDS[id].effect.elem, id); });
test('original: Heat Barrel spends Coins, Adoramus weakens', () => { const g = duel(), p = g.players[0], m = put(g, 0, 'sw_orc_warrior'), a0 = m.atk; p.coins = 5; play(g, 'gs_red_hot_barrel'); assert.deepEqual([p.coins, m.atk], [3, a0 + 2]); const f = put(g, 1, 'sw_orc_warrior', { atk: 5, hp: 20, maxHp: 20 }); play(g, 'ac_falling_radiance', ref(f)); assert.deepEqual([f.atk, f.hp], [3, 16]); });
test('the bot sees every target on two full boards', () => { const g = duel(); for (const s of [0, 1]) for (let i = 0; i < 7; i++) put(g, s, 'sw_orc_warrior', { taunt: false }); g.players[0].hand = [{ uid: g.uid++, id: 'mg_lightning_bolt' }]; assert.equal(clockCandidates(g, 0).filter((a) => a.type === 'play').length, E.validTargets(g, 0, E.needsTarget(g, 0, 0)).length); });

test('one purse: the Lantern Trader and Dustshot both pay with Coins, and nobody sees two kinds of money', async () => {
  const { readFileSync } = await import('node:fs'); const d = JSON.parse(readFileSync(new URL('../../../apps/godot-client/data/game.json', import.meta.url), 'utf8'));
  for (const c of [...Object.values(d.cards), ...Object.values(d.heroes)]) assert.ok(!/\bCrowns\b/.test(JSON.stringify([c.text, c.textTH, c.power])), c.name);
  const g = duel(), p = g.players[0]; assert.equal('crowns' in p, false); p.baseHeroId = 'merchant'; p.coins = 19; gainCoins(g, p, 3); assert.equal(p.coins, 20); p.baseHeroId = 'gunslinger'; p.coins = 9; gainCoins(g, p, 3); assert.equal(p.coins, 10);
});
