// The forge: a card is dragged onto the deck, once, for 2 Mana. All weapons work the same way; nothing is refined and nothing breaks (the owner, 29 Dec 2026)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import * as E from '../src/index.js';
import { canForge, forgeCard, FORGE_COST } from '../src/forge.js';
import { CARDS, HEROES, QUESTS, LODESTAR_POOLS } from '../../shared-data/src/index.js';

const FILL = Array(30).fill('neu_dune_gulper'), H = (side) => ({ side, kind: 'hero' }), FORGE = Object.values(CARDS).filter((c) => c.forge);
function game(hero0 = 'grave_conductor', human1 = true) {
  const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0, hero1: 'swordsman', seed: 5, deck0: FILL, deck1: FILL }); g.human1 = human1;
  for (const p of g.players) { p.hand = []; p.board = []; p.secrets = []; p.quest = null; p.mana = p.maxMana = 10; } g.active = 0; g.events = []; return g;
}
const hold = (g, side, id) => g.players[side].hand.push({ uid: g.uid++, id }) - 1;
const foe = (g, side = 1) => { E.summonN(g, side, 'gls_master_of_measures', 1); return Object.assign(g.players[side].board.at(-1), { atk: 3, hp: 20, maxHp: 20 }); };

test('every card with a Forge has a stronger self: a token with the same name, cost and picture, and no Forge of its own', () => {
  assert.ok(FORGE.length >= 14);
  for (const c of FORGE) { const f = CARDS[c.forge]; assert.ok(f, c.id); assert.ok(f.token && !f.forge, c.id); for (const k of ['name', 'nameTH', 'cost', 'artKey', 'type', 'cardClass', 'rarity']) assert.equal(f[k], c[k], `${c.id} ${k}`); assert.notEqual(f.text, c.text); assert.match(c.text, /<b>Forge:<\/b>/); assert.match(c.textTH, /<b>หลอม:<\/b>/); }
  assert.ok(existsSync(new URL('../../../apps/web-client/public/assets/ui/forge_hammer.webp', import.meta.url)));
});
test('forging: 2 Mana, once, the card stays in its place; never on the enemy turn, never without Mana', () => {
  for (const c of FORGE) {
    const g = game(), p = g.players[0]; hold(g, 0, 'neu_dune_gulper'); const i = hold(g, 0, c.id), uid = p.hand[i].uid;
    p.mana = FORGE_COST - 1; assert.equal(forgeCard(g, 0, i), false); p.mana = 10; g.active = 1; assert.equal(canForge(g, 0, i), false); g.active = 0;
    assert.equal(canForge(g, 0, 0), false, 'an ordinary card has no Forge'); assert.ok(forgeCard(g, 0, i)); assert.deepEqual([p.hand[i].id, p.hand[i].uid, p.mana], [c.forge, uid, 8]);
    assert.equal(forgeCard(g, 0, i), false, 'only once'); assert.equal(p.mana, 8); assert.deepEqual(g.events.filter((e) => e.t === 'forged' || e.type === 'forged').length, 1);
  }
});
test('every weapon a player can put into a deck has a Forge; no trace of +1 ... +10 is left', () => {
  for (const c of Object.values(CARDS)) { assert.ok(!('weaponLv' in c) && !('refine' in c), c.id); if (c.type === 'weapon' && !c.token) assert.ok(c.forge, c.id); }
  for (const c of FORGE.filter((c) => c.id.startsWith('wpn_'))) { const f = CARDS[c.forge]; assert.equal(f.atk, c.atk + 2, c.id); for (const k of ['durability', 'elem', 'onEquip', 'comboAtk', 'lifesteal']) assert.deepEqual(f[k], c[k], `${c.id} ${k}`); }
  const g = game('swordsman'), i = hold(g, 0, 'wpn_claymore'); forgeCard(g, 0, i); g.players[0].mana = 10; assert.ok(E.playCard(g, 0, i, null)); assert.deepEqual([g.players[0].weapon.atk, g.players[0].weapon.durability, g.players[0].weapon.name, g.players[0].armor], [5, 2, 'Claymore', 2]);
});
test('the forged effects are the ones on the card', () => {
  const hit = (id, hero, target) => { const g = game(hero), a = foe(g), b = foe(g), i = hold(g, 0, id); if (id === 'cnd_twin_drumsticks') a.taunt = true; forgeCard(g, 0, i); g.players[0].mana = 10; assert.ok(E.playCard(g, 0, i, null)); assert.ok(E.attack(g, 0, H(0), target === 'hero' ? H(1) : { side: 1, kind: 'minion', uid: a.uid })); return { g, a, b }; };
  let r = hit('cnd_rusty_fiddle_bow', 'grave_conductor'); assert.deepEqual([r.a.hp, r.a.atk], [20 - CARDS.cnd_rusty_fiddle_bow.atk - 2, 1]);
  r = hit('cnd_twin_drumsticks', 'grave_conductor'); assert.equal(r.a.hp, 20 - CARDS.cnd_twin_drumsticks.atk - 4);
  r = hit('cnd_baton_of_last_nights', 'grave_conductor', 'hero'); assert.deepEqual([r.a.hp, r.b.hp, r.g.players[1].hp], [17, 17, 30 - CARDS.cnd_baton_of_last_nights.atk - 3]);
  r = hit('chf_sparking_ladle', 'infernal_chef', 'hero'); assert.deepEqual([r.a.hp, r.b.hp], [18, 18]);
});
test('the enemy forges in secret: no name in the log, no card in the event', () => {
  const g = game('swordsman', false); g.active = 1; const i = hold(g, 1, 'cnd_baton_of_last_nights'), n = g.log.length; assert.ok(forgeCard(g, 1, i));
  const said = JSON.stringify([g.log.slice(n), g.events]); assert.doesNotMatch(said, /Last Baton|sl_kamish/); assert.match(said, /forges a card/);
});
test('the bot forges with Mana that is left over, then plays the forged card later', () => {
  const g = game('grave_conductor'); g.ai0 = true; g.players[0].powerUsed = true; g.players[0].mana = 5; hold(g, 0, 'cnd_baton_of_last_nights'); for (let k = 0; k < 10 && g.active === 0; k++) if (!E.aiStep(g, 0)) break;
  assert.equal(g.players[0].hand[0].id, 'cnd_baton_of_last_nights_forged');
});
