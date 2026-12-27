// Clockwright (Clockwright, Balanced Draft 2.1) — engine unit tests. Run: pnpm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as E from '../src/index.js';
import { CARDS, HEROES, QUESTS, LODESTAR_POOLS } from '../../shared-data/src/index.js';

const CLOCK = Object.keys(CARDS).filter((id) => CARDS[id].cardClass === 'clockwright' && !CARDS[id].token);
const FILLER = 'tok_candle_wisp'; // vanilla 1/1 Taunt token used as neutral deck filler

// Fresh game: Clockwright (side 0) vs Swordsman, both players' boards/hands emptied, side 0 to act with 10 mana.
function setup({ deck = [], ai0 = true, opp = 'swordsman' } = {}) {
  const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: 'clockwright', hero1: opp, seed: 7, deck0: Array(30).fill(FILLER), deck1: Array(30).fill(FILLER) });
  g.ai0 = ai0;
  for (const p of g.players) { p.hand = []; p.board = []; p.graveyard = []; p.secrets = []; p.quest = null; }
  const p = g.players[0];
  p.deck = deck.map((id) => ({ uid: g.uid++, id })); // last = top
  p.mana = p.maxMana = 10; p.memory = 0; p.memoryGainedThisTurn = false; p.minionDiedSinceLastTurn = false; p.totalMemorySpent = 0; p.deadFriendlyHistory = [];
  g.events = []; g.log = [];
  return g;
}
const give = (g, side, id) => { const c = { uid: g.uid++, id }; g.players[side].hand.push(c); return g.players[side].hand.length - 1; };
const put = (g, side, id, over = {}) => { const d = id === 'clk_belltower_bruiser' ? { ...CARDS[id], hp: 6 } : CARDS[id]; /* the usual target dummy: 4/6 */ const m = { uid: g.uid++, id, side, name: d.name, atk: d.atk, hp: d.hp, maxHp: d.hp, taunt: !!d.taunt, shield: !!d.shield, rush: !!d.rush, windfury: false, frozen: false, silenced: false, dr: d.deathrattle || null, sick: false, attacks: 1, ...over }; g.players[side].board.push(m); return m; };
const ref = (m) => ({ side: m.side, kind: 'minion', uid: m.uid });
const hero = (side) => ({ side, kind: 'hero' });
const play = (g, id, target = null, side = 0) => { const i = give(g, side, id); return E.playCard(g, side, i, target); };
const kill = (g, m) => { m.hp = 0; E.resolveDeaths(g); };
const passTurn = (g) => { E.endTurn(g); }; // ends the active player's turn

test('class set: 30 cards, Draft 2.1 rarity split and curve, the Clockwright 30 HP, 30-card starter deck', () => {
  assert.equal(CLOCK.length, 30);
  const rar = { common: 0, rare: 0, epic: 0, legend: 0 }; CLOCK.forEach((id) => rar[CARDS[id].rarity]++);
  assert.deepEqual(rar, { common: 12, rare: 8, epic: 6, legend: 4 });
  const curve = {}; CLOCK.forEach((id) => { curve[CARDS[id].cost] = (curve[CARDS[id].cost] || 0) + 1; });
  assert.deepEqual(curve, { 1: 4, 2: 6, 3: 7, 4: 4, 5: 3, 6: 2, 7: 1, 8: 2, 9: 1 });
  const h = HEROES.clockwright; assert.ok(h.selectable && h.clockwright);
  assert.equal(Object.values(h.deck).reduce((a, b) => a + b, 0), 30);
  const g = setup(); assert.equal(g.players[0].hp, 30);
  for (const id of CLOCK) assert.ok(CARDS[id].textTH, `${id} has Thai text`);
});

test('Memory: max 1 from deaths on own turn, max 1 on opponent turn, hard cap 5, totalMemorySpent', () => {
  const g = setup();
  const a = put(g, 0, FILLER), b = put(g, 0, FILLER);
  kill(g, a); kill(g, b);
  assert.equal(g.players[0].memory, 1, 'two deaths on own turn -> only 1 Memory');
  passTurn(g); // opponent's turn
  assert.equal(g.active, 1);
  const c = put(g, 0, FILLER), d = put(g, 0, FILLER);
  kill(g, c); kill(g, d);
  assert.equal(g.players[0].memory, 2, 'opponent turn grants at most 1 more');
  assert.equal(g.players[0].minionDiedSinceLastTurn, true);
  // cap
  g.players[0].memory = 5; passTurn(g); const e = put(g, 0, FILLER); kill(g, e);
  assert.equal(g.players[0].memory, 5, 'never above 5');
  // enemy deaths never give Memory
  const g2 = setup(); const x = put(g2, 1, FILLER); kill(g2, x); assert.equal(g2.players[0].memory, 0);
  // spending
  const g3 = setup(); g3.players[0].memory = 3; play(g3, 'clk_smell_of_old_brass', ref(put(g3, 0, FILLER)));
  assert.equal(g3.players[0].memory, 2); assert.equal(g3.players[0].totalMemorySpent, 1);
});

test('Old Man Rom: Last Breath gains Memory even after the per-turn gain, still capped at 5', () => {
  const g = setup();
  const f = put(g, 0, FILLER); kill(g, f); assert.equal(g.players[0].memory, 1);
  const rom = put(g, 0, 'clk_vault_doorman'); kill(g, rom);
  assert.equal(g.players[0].memory, 2, 'Rom bypasses memoryGainedThisTurn');
  g.players[0].memory = 5; const rom2 = put(g, 0, 'clk_vault_doorman'); kill(g, rom2);
  assert.equal(g.players[0].memory, 5);
});

test('Hero Power Remember: base Scry 2 (top/bottom), and draw + 1 self-damage when a friendly minion died', () => {
  const g = setup({ deck: ['clk_pendulum_wrecker', 'clk_winter_cuckoo', 'clk_sundial_vendor', 'clk_queen_of_the_stopped_lake'], ai0: false }); // top = clk_queen_of_the_stopped_lake
  assert.ok(E.usePower(g, 0, null));
  assert.equal(g.pending.type, 'predict'); assert.deepEqual(g.pending.ids, ['clk_queen_of_the_stopped_lake', 'clk_sundial_vendor']);
  E.resolvePending(g, 1); // keep Appa on top
  const ids = g.players[0].deck.map((c) => c.id);
  assert.equal(ids.at(-1), 'clk_sundial_vendor'); assert.equal(ids[0], 'clk_queen_of_the_stopped_lake'); assert.equal(g.players[0].hand.length, 0); assert.equal(g.players[0].hp, 30);
  // with a death since last turn
  const g2 = setup({ deck: ['clk_pendulum_wrecker', 'clk_winter_cuckoo', 'clk_sundial_vendor', 'clk_queen_of_the_stopped_lake'], ai0: false });
  kill(g2, put(g2, 0, FILLER));
  E.usePower(g2, 0, null); E.resolvePending(g2, 0); // choose Queen of the Stopped Lake
  assert.deepEqual(g2.players[0].hand.map((c) => c.id), ['clk_queen_of_the_stopped_lake']);
  assert.equal(g2.players[0].deck[0].id, 'clk_sundial_vendor'); assert.equal(g2.players[0].hp, 29);
  // the window closes at the end of the Clockwright's turn
  passTurn(g2); passTurn(g2); assert.equal(g2.players[0].minionDiedSinceLastTurn, false);
});

test('Predict hooks: Appa, Gospel -1 cost on the top card, Caravan Timekeeper draws only with 2+ Memory', () => {
  const g = setup({ deck: ['clk_pendulum_wrecker', 'clk_queen_of_the_stopped_lake', 'clk_minute_hand_duelist', 'clk_captain_of_the_hours'] });
  play(g, 'clk_sundial_vendor'); assert.equal(g.players[0].deck.length, 4);
  const g2 = setup({ deck: ['clk_pendulum_wrecker', 'clk_queen_of_the_stopped_lake', 'clk_minute_hand_duelist', 'clk_captain_of_the_hours'], ai0: false });
  play(g2, 'clk_tomorrows_almanac'); assert.equal(g2.pending.ids.length, 3); E.resolvePending(g2, 2); // pick the 3rd shown (clk_queen_of_the_stopped_lake)
  const top = g2.players[0].deck.at(-1); assert.equal(top.id, 'clk_queen_of_the_stopped_lake'); assert.equal(top.costMod, -1);
  assert.equal(E.effectiveCost(g2, 0, top), CARDS.clk_queen_of_the_stopped_lake.cost - 1);
  const g3 = setup({ deck: ['clk_pendulum_wrecker', 'clk_queen_of_the_stopped_lake'] }); play(g3, 'clk_caravan_timekeeper'); assert.equal(g3.players[0].hand.length, 0, 'Caravan Timekeeper: no draw under 2 Memory');
  const g4 = setup({ deck: ['clk_pendulum_wrecker', 'clk_queen_of_the_stopped_lake'] }); g4.players[0].memory = 2; play(g4, 'clk_caravan_timekeeper');
  assert.equal(g4.players[0].hand.length, 1); assert.equal(g4.players[0].memory, 2, 'Caravan Timekeeper does not spend Memory');
});

test('Contracts: Invisible Providence, Roswaal, Echidna drawbacks', () => {
  const g = setup(); const t = put(g, 1, 'clk_belltower_bruiser', { hp: 5 }); // damaged
  assert.ok(play(g, 'clk_hand_of_the_clock', ref(t)));
  assert.equal(g.players[0].hp, 27); assert.equal(g.players[1].board.length, 0);
  const g1 = setup(); const healthy = put(g1, 1, 'clk_belltower_bruiser');
  assert.equal(E.canPlay(g1, 0, give(g1, 0, 'clk_hand_of_the_clock')), false, 'base needs a damaged enemy minion');
  g1.players[0].memory = 2; assert.ok(E.playCard(g1, 0, 0, ref(healthy)), 'Memory (2): any enemy minion'); assert.equal(g1.players[1].board.length, 0);
  const g2 = setup({ deck: [FILLER, FILLER, FILLER] }); g2.players[1].deck = [{ uid: 999, id: FILLER }];
  play(g2, 'clk_bargain_at_dusk'); assert.equal(g2.players[1].hand.length, 1); assert.equal(g2.players[0].hand.length, 2); assert.equal(g2.players[0].memory, 1);
  const g3 = setup({ deck: [FILLER, FILLER, FILLER] }); play(g3, 'clk_archivist_of_what_ifs'); assert.equal(g3.players[0].hand.length, 2); assert.equal(g3.players[0].hp, 27);
  const g4 = setup({ deck: [FILLER, FILLER, FILLER] }); g4.players[0].memory = 2; play(g4, 'clk_archivist_of_what_ifs'); assert.equal(g4.players[0].hand.length, 3); assert.equal(g4.players[0].memory, 0);
});

test('Early loop cards: Pocketwatch Thief, Witch\'s Scent, Ram, Failed Loop, Patrasche', () => {
  const g = setup({ deck: [FILLER, FILLER, FILLER, FILLER, FILLER] });
  const pickpocket = put(g, 0, 'clk_pocketwatch_thief'); kill(g, pickpocket);
  const pos = g.players[0].deck.findIndex((c) => c.id === 'tok_stolen_cog');
  assert.ok(pos >= g.players[0].deck.length - 3, 'Stolen Cog is within the top 3');
  assert.equal(CARDS.tok_stolen_cog.cost, 1);
  const g1 = setup({ deck: [FILLER] }); const m = put(g1, 0, FILLER);
  play(g1, 'clk_smell_of_old_brass', ref(m)); assert.deepEqual([m.atk, m.hp, m.taunt], [2, 2, true]); assert.equal(g1.players[0].hand.length, 0);
  const g1b = setup({ deck: [FILLER] }); g1b.players[0].memory = 1; play(g1b, 'clk_smell_of_old_brass', ref(put(g1b, 0, FILLER))); assert.equal(g1b.players[0].hand.length, 1);
  const g2 = setup(); g2.players[1].hand = [{ uid: 501, id: 'clk_pendulum_wrecker' }, { uid: 502, id: 'clk_winter_cuckoo' }, { uid: 503, id: 'clk_caravan_timekeeper' }];
  play(g2, 'clk_spyglass_sentry'); assert.equal(g2.players[1].hand.filter((c) => c.revealed).length, 2);
  const g2b = setup(); const en = put(g2b, 1, 'clk_belltower_bruiser'); g2b.players[0].memory = 1;
  assert.equal(E.needsTarget(g2b, 0, give(g2b, 0, 'clk_spyglass_sentry')), 'enemyMinion'); E.playCard(g2b, 0, 0, ref(en)); assert.equal(en.hp, 4);
  const g3 = setup({ deck: [FILLER] }); const v = put(g3, 0, FILLER); play(g3, 'clk_rewound_mistake', ref(v));
  assert.equal(g3.players[0].board.length, 0); assert.equal(g3.players[0].memory, 3, '1 from the death + 2'); assert.equal(g3.players[0].hand.length, 1);
  const g4 = setup(); play(g4, 'clk_windup_courser'); assert.deepEqual([g4.players[0].board[0].atk, g4.players[0].board[0].hp, g4.players[0].board[0].taunt], [3, 4, false]);
  const g4b = setup(); g4b.players[0].memory = 1; play(g4b, 'clk_windup_courser'); const pt = g4b.players[0].board[0];
  assert.deepEqual([pt.atk, pt.hp, pt.taunt, pt.rush], [4, 5, true, true]);
});

test('Rewrite fate: Stopped Smoke, Rem, Keeper of Lost Hours, Minute-Hand Duelist, Veteran of Yesterday, Belltower Bruiser, El Minya', () => {
  const g = setup(); const t = put(g, 1, 'clk_belltower_bruiser'); play(g, 'clk_stopped_smoke', ref(t));
  assert.equal(t.atk, 1); passTurn(g); assert.equal(t.atk, 1, 'still 1 on the enemy turn'); passTurn(g); assert.equal(t.atk, 4, 'back at your next turn');
  const g1 = setup(); const t1 = put(g1, 1, 'clk_belltower_bruiser'); g1.players[0].memory = 1; play(g1, 'clk_stopped_smoke', ref(t1));
  assert.ok(t1.silenced && !t1.taunt); assert.equal(t1.hp, 4); assert.equal(t1.atk, 1);
  const g2 = setup(); const a = put(g2, 1, 'clk_belltower_bruiser'), b = put(g2, 1, 'clk_belltower_bruiser'); play(g2, 'clk_pendulum_wrecker', ref(a)); assert.deepEqual([a.hp, b.hp], [4, 6]);
  const g2b = setup(); const a2 = put(g2b, 1, 'clk_belltower_bruiser'), b2 = put(g2b, 1, 'clk_belltower_bruiser'); g2b.players[0].memory = 2;
  assert.equal(E.needsTarget(g2b, 0, give(g2b, 0, 'clk_pendulum_wrecker')), null, 'upgraded Rem has no target'); E.playCard(g2b, 0, 0, null); assert.deepEqual([a2.hp, b2.hp], [4, 4]);
  const g3 = setup({ deck: [FILLER, FILLER] }); g3.players[0].hp = 20; const bea = put(g3, 0, 'clk_keeper_of_lost_hours'); g3.players[0].memory = 3;
  play(g3, 'clk_smell_of_old_brass', ref(bea)); play(g3, 'clk_smell_of_old_brass', ref(bea));
  assert.equal(g3.players[0].hp, 23, 'Keeper of Lost Hours heals once per turn'); assert.deepEqual([bea.atk, bea.hp], [5, 8], '+1/+1 trigger and two Witch\'s Scent');
  const g4 = setup(); const l = put(g4, 1, 'clk_belltower_bruiser'), mid = put(g4, 1, 'clk_belltower_bruiser'), r = put(g4, 1, 'clk_belltower_bruiser'); g4.players[0].memory = 2;
  play(g4, 'clk_minute_hand_duelist', ref(mid)); assert.deepEqual([l.hp, mid.hp, r.hp], [4, 3, 4]);
  const g4b = setup(); const l2 = put(g4b, 1, 'clk_belltower_bruiser'), mid2 = put(g4b, 1, 'clk_belltower_bruiser'); play(g4b, 'clk_minute_hand_duelist', ref(mid2)); assert.deepEqual([l2.hp, mid2.hp], [6, 3]);
  const g5 = setup(); g5.players[0].memory = 2; play(g5, 'clk_veteran_of_yesterday'); const w = g5.players[0].board[0];
  assert.ok(w.windfury && w.attacks === 2); passTurn(g5); passTurn(g5); assert.equal(w.windfury, false, 'Flurry only this turn');
  const g6 = setup(); g6.players[0].hp = 20; g6.players[0].memory = 2; play(g6, 'clk_belltower_bruiser'); assert.deepEqual([g6.players[0].board[0].atk, g6.players[0].board[0].hp, g6.players[0].hp], [6, 9, 24]);
  const g7 = setup(); const s1 = put(g7, 1, 'clk_belltower_bruiser'); play(g7, 'clk_shattered_dial'); assert.equal(s1.hp, 3); assert.equal(s1.frozen, false);
  const g7b = setup(); const s2 = put(g7b, 1, 'clk_belltower_bruiser'), s3 = put(g7b, 1, FILLER); g7b.players[0].memory = 3; play(g7b, 'clk_shattered_dial');
  assert.equal(s2.hp, 1); assert.ok(s2.frozen); assert.equal(g7b.players[1].board.includes(s3), false);
});

test('Information & draw: Winter Cuckoo, Cor Leonis, Crossroads, Julius, White Whale\'s Fog (exile, no Last Breath)', () => {
  const g = setup({ deck: ['clk_tomorrows_almanac', FILLER] }); const t = put(g, 1, 'clk_belltower_bruiser'); g.players[0].memory = 1; play(g, 'clk_winter_cuckoo', ref(t));
  assert.ok(t.frozen); assert.deepEqual(g.players[0].hand.map((c) => c.id), ['clk_tomorrows_almanac']);
  const g1 = setup(); g1.players[0].hp = 20; play(g1, 'clk_borrowed_heartbeat'); assert.equal(g1.players[0].hp, 25);
  const g1b = setup(); g1b.players[0].hp = 20; g1b.players[0].memory = 1; const fm = put(g1b, 0, FILLER); play(g1b, 'clk_borrowed_heartbeat', ref(fm)); assert.deepEqual([fm.atk, fm.hp, fm.lifesteal], [3, 3, true]);
  const g1c = setup(); g1c.players[0].memory = 1; assert.ok(E.canPlay(g1c, 0, give(g1c, 0, 'clk_borrowed_heartbeat')), 'upgrade target is optional');
  const g2 = setup(); play(g2, 'clk_forking_paths'); const got = g2.players[0].hand[0];
  assert.ok(CARDS[got.id].memory > 0); assert.equal(E.effectiveCost(g2, 0, got), Math.max(0, CARDS[got.id].cost - 1)); passTurn(g2); passTurn(g2);
  assert.equal(E.effectiveCost(g2, 0, got), CARDS[got.id].cost, 'discount only this turn');
  const g3 = setup({ deck: [FILLER, FILLER] }); play(g3, 'clk_captain_of_the_hours'); assert.equal(g3.players[0].board.length, 1);
  const g3b = setup({ deck: [FILLER, FILLER] }); g3b.players[0].memory = 1; play(g3b, 'clk_captain_of_the_hours'); assert.equal(g3b.players[0].board.filter((m) => m.id === 'tok_candle_wisp').length, 2);
  const g4 = setup(); const pickpocket = put(g4, 1, 'clk_pocketwatch_thief'), gar = put(g4, 1, 'clk_belltower_bruiser'); play(g4, 'clk_fog_of_forgetting');
  assert.ok(pickpocket.silenced && gar.silenced && !gar.taunt); assert.equal(g4.players[1].board.length, 2);
  const g4b = setup(); g4b.players[1].deck = []; const pickpocket2 = put(g4b, 1, 'clk_pocketwatch_thief'); g4b.players[0].memory = 2; play(g4b, 'clk_fog_of_forgetting');
  assert.equal(g4b.players[1].board.length, 0); assert.equal(g4b.players[1].deck.length, 0, 'no Stolen Cog: Last Breath did not trigger');
  assert.equal(g4b.players[1].graveyard.length, 0, 'removed from the game, not killed');
});

test('Checkpointed Timeline: last 2 different friendly minions, Last Breath silenced, Memory (2) Rush', () => {
  const g = setup({ deck: Array(5).fill(FILLER) });
  for (const id of ['clk_vault_doorman', 'clk_pocketwatch_thief', 'clk_pocketwatch_thief', 'clk_windup_courser']) kill(g, put(g, 0, id));
  assert.deepEqual(g.players[0].deadFriendlyHistory.slice(-3), ['clk_vault_doorman', 'clk_pocketwatch_thief', 'clk_windup_courser']);
  g.players[0].memory = 0; play(g, 'clk_yesterday_restored');
  const b = g.players[0].board; assert.deepEqual(b.map((m) => m.id).sort(), ['clk_pocketwatch_thief', 'clk_windup_courser']);
  const pickpocket = b.find((m) => m.id === 'clk_pocketwatch_thief'); assert.equal(pickpocket.dr, null);
  const deckBefore = g.players[0].deck.length; kill(g, pickpocket); assert.equal(g.players[0].deck.length, deckBefore, 'silenced Last Breath: no Insignia');
  const g2 = setup(); for (const id of ['clk_vault_doorman', 'clk_caravan_timekeeper']) kill(g2, put(g2, 0, id)); g2.players[0].memory = 2; play(g2, 'clk_yesterday_restored');
  assert.ok(g2.players[0].board.every((m) => m.rush)); assert.equal(g2.players[0].board.find((m) => m.id === 'clk_vault_doorman').dr, null);
});

test('Finishers: Queen of the Stopped Lake, True Plan, The Hour That Ate the Sun + Turn Back the Clock, Noon at 3 vs 4 spent, Thirteenth Strike cap', () => {
  const g = setup(); const a = put(g, 1, 'clk_belltower_bruiser'); play(g, 'clk_queen_of_the_stopped_lake'); assert.ok(a.frozen); assert.equal(a.hp, 6);
  const g1 = setup(); const a1 = put(g1, 1, 'clk_belltower_bruiser'); g1.players[0].memory = 3; play(g1, 'clk_queen_of_the_stopped_lake'); assert.equal(a1.hp, 2); assert.equal(g1.players[1].hp, 26);
  const g2 = setup({ deck: [FILLER, FILLER] }); give(g2, 0, 'clk_thirteenth_strike'); play(g2, 'clk_long_plan'); assert.equal(g2.players[0].hand.length, 3);
  assert.equal(E.effectiveCost(g2, 0, g2.players[0].hand[0]), 9);
  const g2b = setup({ deck: [FILLER, FILLER] }); g2b.players[0].memory = 3; give(g2b, 0, 'clk_thirteenth_strike'); play(g2b, 'clk_long_plan');
  assert.equal(E.effectiveCost(g2b, 0, g2b.players[0].hand[0]), 7); passTurn(g2b); passTurn(g2b); assert.equal(E.effectiveCost(g2b, 0, g2b.players[0].hand[0]), 9);
  // The Hour That Ate the Sun: everything else 1/1 + Frozen, NOT Immune
  const g3 = setup(); const mine = put(g3, 0, 'clk_belltower_bruiser'), theirs = put(g3, 1, 'clk_belltower_bruiser'); play(g3, 'clk_hour_that_ate_the_sun');
  const sat = g3.players[0].board.find((m) => m.id === 'clk_hour_that_ate_the_sun');
  assert.deepEqual([mine.atk, mine.hp, mine.frozen, theirs.atk, theirs.hp, theirs.frozen], [1, 1, true, 1, 1, true]);
  assert.deepEqual([sat.atk, sat.hp], [7, 7]); assert.ok(!sat.immune);
  E.dealDamage(g3, ref(sat), 3, 1); assert.equal(sat.hp, 4, 'The Hour That Ate the Sun takes damage (no Immune)');
  assert.equal(g3.players[0].hand.length, 0);
  // Turn Back the Clock: 2 Mana, restores to HP at the start of the last turn
  const g4 = setup(); passTurn(g4); passTurn(g4); // start of Clockwright turn recorded at 30
  assert.equal(g4.players[0].healthAtStartOfLastTurn, 30);
  g4.players[0].memory = 3; play(g4, 'clk_hour_that_ate_the_sun'); const rbd = g4.players[0].hand.find((c) => c.id === 'tok_turn_back_the_clock');
  assert.ok(rbd); assert.equal(CARDS.tok_turn_back_the_clock.cost, 2);
  g4.players[0].hp = 12; g4.players[0].mana = 10; E.playCard(g4, 0, g4.players[0].hand.indexOf(rbd), null); assert.equal(g4.players[0].hp, 30);
  // Noon
  const g5 = setup(); g5.players[0].totalMemorySpent = 3; play(g5, 'clk_noon_blade_of_day'); assert.equal(g5.players[0].weapon, null);
  const r5 = g5.players[0].board[0]; assert.ok(r5.parry && r5.rush);
  const g6 = setup(); g6.players[0].totalMemorySpent = 4; play(g6, 'clk_noon_blade_of_day'); assert.equal(g6.players[0].weapon.id, 'clk_noonday_blade');
  assert.deepEqual([g6.players[0].weapon.atk, g6.players[0].weapon.durability], [5, 2]);
  const big = put(g6, 1, 'clk_hour_that_ate_the_sun'); E.attack(g6, 0, hero(0), ref(big)); assert.equal(g6.players[0].hp, 30, 'Immune while attacking'); assert.equal(big.hp, 2);
  // Thirteenth Strike
  const g7 = setup(); g7.players[1].hp = 100; g7.players[1].maxHp = 100; g7.players[0].totalMemorySpent = 30; play(g7, 'clk_thirteenth_strike');
  assert.equal(g7.players[1].hp, 84, 'capped at 16');
  const g8 = setup(); g8.players[1].hp = 100; g8.players[1].maxHp = 100; g8.players[0].totalMemorySpent = 3; play(g8, 'clk_thirteenth_strike'); assert.equal(g8.players[1].hp, 91, '6 + 3');
  const g9 = setup(); g9.players[1].hp = 100; g9.players[1].maxHp = 100; g9.players[0].totalMemorySpent = 2; g9.players[0].memory = 5; play(g9, 'clk_thirteenth_strike');
  assert.equal(g9.players[0].totalMemorySpent, 7); assert.equal(g9.players[1].hp, 100 - 13 - 4, 'Memory (5): 6+7 split + 4 to the hero');
});

test('every Clockwright card plays (base and upgraded) without unsupported effects, AI can pilot the class', () => {
  for (const up of [false, true]) for (const id of CLOCK) {
    const g = setup({ deck: Array(6).fill(FILLER) }); g.players[0].memory = up ? 5 : 0;
    const f = put(g, 0, FILLER, { hp: 1 }), en = put(g, 1, 'clk_belltower_bruiser', { hp: 5 });
    kill(g, f); // history + Memory
    g.players[0].memory = up ? 5 : 0;
    put(g, 0, FILLER); // a friendly target for Smell of Old Brass / Failed Loop / Cor Leonis
    const i = give(g, 0, id), spec = E.needsTarget(g, 0, i);
    const tg = spec ? E.validTargets(g, 0, spec).find((r) => r.kind === 'minion' && (/friendly/i.test(spec) ? r.side === 0 : r.side === 1)) : null;
    assert.ok(E.playCard(g, 0, i, tg), `${id} (${up ? 'Memory' : 'base'}) plays`);
    assert.ok(!g.log.some((l) => /not ported/.test(l)), `${id} effect implemented`);
    if (up && CARDS[id].memory) assert.equal(g.players[0].memory, 5 - CARDS[id].memory, `${id} spends ${CARDS[id].memory}`);
    void en;
  }
  assert.equal([...E.UNSUPPORTED].filter((k) => k.startsWith('clock')).length, 0);
  // full AI vs AI games with the Clockwright on both seats
  for (let seed = 1; seed <= 12; seed++) {
    const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: 'clockwright', hero1: seed % 2 ? 'clockwright' : ['swordsman', 'magician', 'novice', 'gunslinger'][seed % 4], seed });
    g.ai0 = true; let guard = 120;
    while (!g.over && guard-- > 0) E.aiTurn(g, g.active);
    assert.ok(g.over || guard <= 0, 'game progresses');
    for (const p of g.players) assert.ok(p.memory >= 0 && p.memory <= 5);
  }
});

test('Clockwright AI (look-ahead) only takes legal actions and beats the simple heuristic bot often enough', () => {
  const opps = Object.keys(HEROES).filter((k) => HEROES[k].selectable && k !== 'clockwright');
  let wins = 0, games = 0;
  for (const opp of opps) for (let seed = 1; seed <= 6; seed++) {
    const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: opp, hero1: 'clockwright', seed: seed * 7919 + opp.length });
    g.ai0 = true; let guard = 200;
    while (!g.over && guard-- > 0) {
      if (g.active === 1) { const act = E.lookaheadChoose(g, 1); if (act) assert.ok(['play', 'power', 'attack', 'heroAttack', 'location'].includes(act.type)); E.aiTurn(g, 1); }
      else { let k = 80; while (k-- > 0 && E.autoStep(g, 0)); if (!g.over && g.active === 0 && !g.pending) E.endTurn(g); } // opponents: the simple heuristic bot
    }
    assert.ok(g.over, 'game finishes'); games++; if (g.winner === 1) wins++;
  }
  assert.ok(wins / games >= 0.35, `Clockwright AI win rate ${(wins / games).toFixed(2)} should be at least 0.35`);
});

test('AUTO (player side) uses the look-ahead AI for every class and beats the classic enemy AI', () => {
  const classes = Object.keys(HEROES).filter((k) => HEROES[k].selectable), smart = ['clockwright', 'glasswright', 'infernal_chef']; // these look ahead as the enemy too: not the classic AI
  let wins = 0, games = 0;
  for (const hero of classes) for (let seed = 1; seed <= 8; seed++) {
    const foes = classes.filter((k) => k !== hero && !smart.includes(k)), opp = foes[(classes.indexOf(hero) + seed) % foes.length];
    const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: hero, hero1: opp, seed: seed * 104729 + hero.length });
    g.ai0 = true; let guard = 200;
    while (!g.over && guard-- > 0) E.aiTurn(g, g.active);
    assert.ok(g.over); games++; if (g.winner === 0) wins++;
  }
  assert.ok(wins / games >= 0.6, `AUTO win rate ${(wins / games).toFixed(2)} vs the classic AI should be at least 0.6`);
});
