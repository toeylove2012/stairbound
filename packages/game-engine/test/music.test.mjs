// the Grave Conductor, the Grave Conductor (src/music.js)
import test from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { CARDS, HEROES } from '../../shared-data/src/index.js';
import * as E from '../src/index.js';
const Q = createRequire(import.meta.url)('../../shared-data/src/quests.json');
const duel = (foe = 'swordsman', seed = 5) => { const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: Q.QUESTS, lodestar: Q.LODESTAR_POOLS, hero0: 'grave_conductor', hero1: foe, seed }); g.active = 0; g.turn = 9; Object.assign(g.players[0], { hand: [], mana: 10, maxMana: 10 }); g.players[1].hand = []; g.events.length = 0; return g; };
const put = (g, side, id, o = {}) => { const d = CARDS[id], m = { uid: g.uid++, id, side, name: d.name, atk: d.atk, hp: d.hp, maxHp: d.hp, attacks: 1, sick: false, thorns: 0, spellDmg: 0, ...['taunt', 'shield', 'rush', 'lifesteal', 'windfury'].reduce((a, k) => ({ ...a, [k]: !!d[k] }), {}), ...o }; g.players[side].board.push(m); return m; };
const play = (g, id, target = null) => { const p = g.players[0]; p.mana = 10; p.hand.push({ uid: g.uid++, id }); return E.playCard(g, 0, p.hand.length - 1, target); };
const ref = (m) => ({ kind: 'minion', uid: m.uid, side: m.side }), face = { kind: 'hero', side: 1 }, ids = (g, s = 0) => g.players[s].board.map((m) => m.id.replace('tok_', ''));
const kill = (g) => { const m = put(g, 1, 'tok_candle_wisp', { hp: 1 }); const a = put(g, 0, 'tok_candle_wisp', { atk: 1, hp: 9 }); E.attack(g, 0, ref(a), ref(m)); g.players[0].board = []; };

test('Echoes: one per enemy minion that dies, ten at most, only for the Grave Conductor', () => {
  const g = duel(); kill(g); assert.equal(g.players[0].echoes, 1); assert.equal(g.players[1].echoes, 0); assert.ok(E.enemyDied(g, 0) && !E.enemyDied(g, 1)); for (let i = 0; i < 12; i++) kill(g); assert.equal(g.players[0].echoes, E.ECHO_MAX);
  E.endTurn(g); assert.ok(!E.enemyDied(g, 0)); // only "this turn"
});
test('Downbeat!: a Knight for free after a kill, a Knight for a soul, else Infantry; a full board costs nothing', () => {
  const g = duel(), p = g.players[0]; E.usePower(g, 0, null); assert.deepEqual(ids(g), ['bone_fiddler']); p.powerUsed = false; p.board = []; p.echoes = 2; E.usePower(g, 0, null); assert.deepEqual([ids(g), p.echoes], [['grave_cellist'], 1]);
  p.powerUsed = false; kill(g); E.usePower(g, 0, null); assert.deepEqual([ids(g), p.echoes], [['grave_cellist'], 2]); // the kill gave one, the Knight took none
  p.powerUsed = false; p.board = []; for (let i = 0; i < 7; i++) put(g, 0, 'tok_candle_wisp'); const mana = p.mana; assert.equal(E.powerUsable(g, 0), false); assert.equal(E.usePower(g, 0, null), false); assert.equal(p.mana, mana);
});
test('spells: Daily Quest, Call the Strings, Vital Strike, Mutilate, Ruler\'s Authority', () => {
  let g = duel(), p = g.players[0]; p.hp = 20; play(g, 'cnd_daily_rehearsal'); assert.deepEqual([p.hp, p.echoes, p.hand.length], [20, 1, 1]); play(g, 'cnd_daily_rehearsal'); assert.deepEqual([p.hp, p.echoes], [24, 2]);
  g = duel(); play(g, 'cnd_call_the_strings'); assert.deepEqual(ids(g), ['bone_fiddler', 'bone_fiddler']); g = duel(); kill(g); play(g, 'cnd_call_the_strings'); assert.deepEqual(ids(g), ['grave_cellist', 'grave_cellist']);
  g = duel(); play(g, 'cnd_sharp_note', face); assert.deepEqual([g.players[1].hp, g.players[0].echoes], [26, 1]); play(g, 'cnd_sharp_note', face); assert.deepEqual([g.players[1].hp, g.players[0].echoes], [23, 1]);
  g = duel(); play(g, 'cnd_staccato'); assert.equal(g.players[1].hp, 22);
  g = duel(); const a = put(g, 1, 'tok_candle_wisp', { hp: 9, maxHp: 9 }), b = put(g, 1, 'tok_candle_wisp', { hp: 2, maxHp: 2 }); play(g, 'cnd_grand_pause'); assert.ok(a.hp === 6 && a.frozen && b.hp <= 0); assert.equal(g.players[0].echoes, 3); // two, and one for the dead
});
test('Bloodlust wears off at the end of the turn; Shadow Exchange returns a cheaper card and leaves a Mage', () => {
  let g = duel(); const mine = put(g, 0, 'tok_candle_wisp', { atk: 1, hp: 1, maxHp: 1 }), his = put(g, 1, 'tok_candle_wisp', { atk: 5, hp: 5 }); play(g, 'cnd_muted_passage', ref(mine)); assert.deepEqual([mine.atk, mine.hp, mine.stealth, his.atk], [3, 2, true, 3]); E.endTurn(g); assert.equal(his.atk, 5);
  g = duel(); const locust_tenor = put(g, 0, 'cnd_locust_tenor'); play(g, 'cnd_changing_seats', ref(locust_tenor)); const back = g.players[0].hand.find((c) => c.id === 'cnd_locust_tenor'); assert.deepEqual(ids(g), ['flute_phantom']); assert.equal(E.effectiveCost(g, 0, back), CARDS.cnd_locust_tenor.cost - 2); assert.equal(g.players[0].graveyard.length, 0);
});
test('weapons: the fang weakens, Twin Drumsticks swings twice and breaks guards, Last Baton rolls over everyone', () => {
  let g = duel(), p = g.players[0]; play(g, 'cnd_rusty_fiddle_bow'); const m = put(g, 1, 'tok_candle_wisp', { atk: 3, hp: 9, maxHp: 9 }); E.attack(g, 0, { kind: 'hero', side: 0 }, ref(m)); assert.deepEqual([m.hp, m.atk], [9 - CARDS.cnd_rusty_fiddle_bow.atk - 1, 2]);
  g = duel(); p = g.players[0]; play(g, 'cnd_twin_drumsticks'); assert.equal(p.heroAttacks, 2); g.players[1].armor = 1; E.attack(g, 0, { kind: 'hero', side: 0 }, face); assert.equal(g.players[1].hp, 26); E.attack(g, 0, { kind: 'hero', side: 0 }, face); assert.equal(g.players[1].hp, 23); assert.equal(p.weapon.durability, CARDS.cnd_twin_drumsticks.durability - 2);
  g = duel(); p = g.players[0]; p.hp = 10; play(g, 'cnd_baton_of_last_nights'); const x = put(g, 1, 'tok_candle_wisp', { hp: 9, taunt: false }); E.attack(g, 0, { kind: 'hero', side: 0 }, face); assert.deepEqual([g.players[1].hp, x.hp, p.hp], [24, 7, 14]);
});
test('the generals: Iron, Tank, Organist, First Violin, Bellows Drake, Locust Tenor, Choirmaster', () => {
  let g = duel(), p = g.players[0]; const iron = put(g, 0, 'cnd_brass_sentinel', { shield: false }), e = put(g, 1, 'tok_candle_wisp', { atk: 1, hp: 9, sick: false }); E.attack(g, 0, ref(iron), ref(e)); assert.equal(p.armor, CARDS.cnd_brass_sentinel.armorOnHit);
  g = duel(); play(g, 'cnd_timpani_ghoul'); assert.deepEqual(ids(g), ['cnd_timpani_ghoul', 'snare_ghoul']); g = duel(); const f = put(g, 1, 'tok_candle_wisp', { hp: 9, maxHp: 9 }); play(g, 'cnd_organist_of_ash'); assert.equal(f.hp, 7);
  g = duel(); put(g, 1, 'tok_candle_wisp'); play(g, 'cnd_first_violin'); assert.equal(g.players[0].board[0].windfury, false); g = duel(); g.players[0].echoes = 3; play(g, 'cnd_first_violin'); assert.ok(g.players[0].board[0].windfury && g.players[0].board[0].attacks === 2 && g.players[0].echoes === 3);
  g = duel(); p = g.players[0]; p.deck = [{ uid: 1e6, id: 'cnd_organist_of_ash' }, { uid: 1e6 + 1, id: 'cnd_rusty_fiddle_bow' }]; play(g, 'cnd_bellows_drake'); assert.deepEqual(p.hand.map((c) => [c.id, E.effectiveCost(g, 0, c)]), [['cnd_organist_of_ash', CARDS.cnd_organist_of_ash.cost - 2]]);
  g = duel(); p = g.players[0]; p.hp = 5; const b = put(g, 0, 'cnd_locust_tenor'), prey = put(g, 1, 'tok_candle_wisp', { hp: 1, atk: 1 }); E.attack(g, 0, ref(b), ref(prey)); assert.deepEqual([b.atk, b.hp, p.hp], [8, 7, 14]); // Lifesteal 6 and the feast 3
  g = duel(); put(g, 0, 'tok_candle_wisp', { atk: 1, hp: 1, maxHp: 1 }); play(g, 'cnd_choirmaster_of_bones'); assert.deepEqual(g.players[0].board.map((m) => [m.atk, m.hp]), [[3, 3], [CARDS.cnd_choirmaster_of_bones.atk, CARDS.cnd_choirmaster_of_bones.hp], [4, 4], [4, 4]]);
});
test("Midnight Symphony: the costliest of the fallen come back, as many as the card says, everyone may fight at once", () => {
  const g = duel(), p = g.players[0]; p.graveyard = ['cnd_timpani_ghoul', 'tok_candle_wisp', 'cnd_locust_tenor', 'cnd_first_violin']; play(g, 'cnd_midnight_symphony'); const D = CARDS.cnd_midnight_symphony.effect; assert.deepEqual(ids(g), ['cnd_locust_tenor', 'cnd_first_violin', 'cnd_timpani_ghoul'].slice(0, D.raise)); assert.ok(p.board.every((m) => m.rush && m.atk === CARDS[m.id].atk && m.hp === CARDS[m.id].hp)); assert.equal(g.players[1].hp, 30 - D.dmg); for (const t of [CARDS.cnd_midnight_symphony.text, CARDS.cnd_midnight_symphony.textTH]) assert.ok(!t.includes('+1/+1') && t.includes(` ${D.raise} `) && t.includes(` ${D.dmg} `), t);
});
test('the souls belong to the save and to the online view; 40 matches against every class end without an error', () => {
  const g = duel(); g.players[0].echoes = 4; const h = E.loadGame(JSON.parse(JSON.stringify(E.saveGame(g))), { cards: CARDS, heroes: HEROES, quests: Q.QUESTS, lodestar: Q.LODESTAR_POOLS }); assert.equal(h.players[0].echoes, 4);
  const foes = Object.keys(HEROES).filter((k) => HEROES[k].selectable); for (let i = 0; i < 40; i++) { const m = E.createGame({ cards: CARDS, heroes: HEROES, quests: Q.QUESTS, lodestar: Q.LODESTAR_POOLS, hero0: i % 2 ? foes[i % foes.length] : 'grave_conductor', hero1: i % 2 ? 'grave_conductor' : foes[i % foes.length], seed: i + 1 }); m.ai0 = true; for (let t = 0; t < 160 && !m.over; t++) E.aiTurn(m, m.active); assert.ok(m.over, `match ${i}`); for (const p of m.players) assert.ok(p.board.length <= 7 && p.hand.length <= 10 && p.echoes >= 0 && p.echoes <= 10); }
});
