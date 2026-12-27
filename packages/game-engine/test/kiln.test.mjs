// the Glasswright (Glasswright) and the Infernal Chef (Infernal Chef): resources, empowered spells, Infinity, Elder Sourdough, Banquet, starter decks, self-play
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import * as E from '../src/index.js';
import { CARDS, HEROES, QUESTS, LODESTAR_POOLS } from '../../shared-data/src/index.js';
import { STARTER_CLASSES, buildStarterRecipes, recipeCount, validateStarterRecipe } from '../../shared-data/src/starterDecks.js';

const FILL = Array(30).fill('neu_dune_gulper'), H = (side) => ({ side, kind: 'hero' }), M = (m) => ({ side: m.side, kind: 'minion', uid: m.uid });
function game(hero0 = 'glasswright', hero1 = 'infernal_chef', seed = 7) {
  const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0, hero1, seed, deck0: FILL, deck1: FILL });
  g.human1 = true; for (const p of g.players) { p.hand = []; p.board = []; p.secrets = []; p.quest = null; p.mana = p.maxMana = 10; } g.events = []; return g;
}
const put = (g, side, o = {}) => { const m = { uid: g.uid++, id: 'gls_master_of_measures', side, name: 'Dummy', isLocation: false, atk: 2, hp: 20, maxHp: 20, attacks: 1, sick: false, frozen: false, thorns: 0, spellDmg: 0, dr: null, silenced: false, ...o }; g.players[side].board.push(m); return m; };
const body = (g, side, id, o = {}) => { E.summonN(g, side, id, 1); const m = g.players[side].board.at(-1); return Object.assign(m, { sick: false, attacks: 1 }, o); };
const cast = (g, id, target = null, side = g.active) => { const p = g.players[side]; p.hand.push({ uid: g.uid++, id }); const ok = E.playCard(g, side, p.hand.length - 1, target); assert.ok(ok, `${id} was not playable`); };
const full = (g) => { for (const p of g.players) p.mana = 10; };
const costOf = (g, side, id) => E.effectiveCost(g, side, { uid: 0, id });

// ---------- the Glasswright ----------
test('the Glasswright: the Hero Power deals 1 and gains a Lenses, up to 3', () => {
  const g = game();
  g.players[0].domainUsed = true; for (let i = 1; i <= 4; i++) { g.players[0].powerUsed = false; assert.ok(E.usePower(g, 0, H(1))); assert.equal(g.players[1].hp, 30 - i); assert.equal(g.players[0].lenses, Math.min(3, i)); full(g); }
});
test('the Glasswright: a Glasswright spell spends one Lenses for (1) off; Kiln Rest spends it to draw', () => {
  const g = game(), p = g.players[0], foe = put(g, 1); p.lenses = 2;
  assert.equal(costOf(g, 0, 'gls_cobalt_pour'), 2); assert.equal(costOf(g, 0, 'gls_kiln_rest'), 3); assert.equal(costOf(g, 0, 'gls_bellows_boy'), 1, 'minions are not discounted');
  cast(g, 'gls_cobalt_pour', M(foe)); assert.deepEqual([p.mana, p.lenses], [8, 1]);
  p.hp = 20; p.frozen = true; const n = p.hand.length; cast(g, 'gls_kiln_rest'); assert.deepEqual([p.hp, p.frozen, p.lenses, p.hand.length], [26, false, 0, n + 1]);
  cast(g, 'gls_kiln_rest'); assert.equal(p.hand.length, n + 1, 'no charge, no card'); assert.equal(costOf(g, 0, 'gls_cobalt_pour'), 3);
});
test('the Glasswright: Infinity gives 4 Armor and negates exactly one hit to the Hero, whatever its size', () => {
  const g = game(), p = g.players[0]; cast(g, 'gls_tempered_glass'); assert.deepEqual([p.armor, p.temperedGlass, p.lenses], [4, true, 1]);
  assert.equal(E.dealDamage(g, H(0), 25, 1, {}), 0); assert.deepEqual([p.hp, p.armor, p.temperedGlass], [30, 4, false]);
  E.dealDamage(g, H(0), 6, 1, {}); assert.deepEqual([p.hp, p.armor], [28, 0]);
});
test('the Glasswright: White Light Prism hits everyone for 6, and for 10 once Blue AND Red were cast; it pierces Armor and Ward', () => {
  for (const [blue, red, dmg] of [[0, 0, 6], [1, 0, 6], [0, 1, 6], [1, 1, 10]]) {
    const g = game(), p = g.players[0], foe = put(g, 1, { hp: 40, maxHp: 40 });
    if (blue) { cast(g, 'gls_cobalt_pour', M(foe)); full(g); } if (red) { cast(g, 'gls_ruby_pour', M(foe)); full(g); }
    assert.deepEqual([p.castCobalt, p.castRuby], [!!blue, !!red]);
    foe.shield = true; g.players[1].armor = 5; const hp = foe.hp, face = g.players[1].hp; cast(g, 'gls_white_light_prism');
    assert.deepEqual([hp - foe.hp, face - g.players[1].hp, g.players[1].armor], [dmg, dmg, 5], `blue ${blue} red ${red}`);
  }
});
test('the Glasswright: White Light Prism does not pierce Infinity (only Last Cut and Palate Cleanser do)', () => {
  const g = game('glasswright', 'glasswright'); g.players[1].temperedGlass = true; cast(g, 'gls_white_light_prism'); assert.deepEqual([g.players[1].hp, g.players[1].temperedGlass], [30, false]);
});
test('the Glasswright: Grand Kaleidoscope opens a Domain: freezes the row, +3 Lenses, draws 2; enemy cards cost (1) more and their strongest minion is stopped', () => {
  const g = game(), a = put(g, 1, { atk: 5 }), b = put(g, 1, { atk: 2 }), p = g.players[0], o = g.players[1]; o.hand = [{ uid: g.uid++, id: 'neu_stalactite_golem' }]; cast(g, 'gls_grand_kaleidoscope');
  assert.deepEqual([a.frozen, b.frozen, p.lenses, p.hand.length, p.domain.barrier, p.domain.left], [true, true, 3, 2, 10, 2]); assert.equal(E.effectiveCost(g, 1, o.hand[0]), 5); E.endTurn(g); E.endTurn(g); assert.deepEqual([a.frozen, b.frozen, p.domain.left], [false, false, 2]);
  E.endTurn(g); assert.deepEqual([a.frozen, b.frozen, p.domain.left], [true, false, 1], 'only the strongest'); E.endTurn(g); E.endTurn(g); assert.equal(p.domain, null); assert.equal(p.burnout, 0, 'out of time: no burnout'); assert.equal(E.effectiveCost(g, 1, o.hand[0]), 4);
});
test('Domain: anybody breaks it by hurting its caster; the breaker draws, the caster loses the next Hero Power', () => {
  const g = game('glasswright', 'thief'), p = g.players[0], o = g.players[1]; cast(g, 'gls_grand_kaleidoscope'); p.armor = 0; E.endTurn(g); const n = o.hand.length;
  E.dealDamage(g, H(0), 4, 1, {}); assert.equal(p.domain.barrier, 6); E.dealDamage(g, H(0), 2, null, {}); assert.equal(p.domain.barrier, 6, 'self-damage does not count'); E.dealDamage(g, H(0), 6, 1, {}); assert.equal(p.domain, null); assert.equal(o.hand.length, n + 1);
  E.endTurn(g); p.mana = 10; assert.equal(E.powerUsable(g, 0), false); E.endTurn(g); E.endTurn(g); assert.equal(E.powerUsable(g, 0), true);
});
test('Domain clash: the higher Barrier stays with what is left of it, equal ones both fall', () => {
  const g = game('glasswright', 'infernal_chef'), [p, o] = g.players; p.domainCharge = 5; E.usePower(g, 0, null); assert.deepEqual([p.domain.id, p.domain.barrier, p.domainUsed], ['kaleido', 4, true]); E.endTurn(g); o.mana = 10; o.hand = [{ uid: g.uid++, id: 'chf_grand_banquet' }]; g.players[1].domain = null;
  assert.equal(E.effectiveCost(g, 1, o.hand[0]), 10); assert.ok(E.playCard(g, 1, 0, null)); assert.deepEqual([p.domain, o.domain && o.domain.barrier], [null, 8]); assert.ok(p.hp < 30, 'and the Banquet cuts');
  const h = game('glasswright', 'infernal_chef'), [q, r] = h.players; q.domain = { id: 'kaleido', barrier: 7, max: 7, left: 2, cast: -1, dmg: 0 }; E.endTurn(h); r.domainCharge = 5; r.mana = 10; E.usePower(h, 1, null); assert.deepEqual([q.domain, r.domain, q.hp], [null, null, 30]);
});
test('Domain by Hero Power: awakens after five spells, once per match', () => {
  const g = game('infernal_chef'), p = g.players[0]; p.spice = 4; for (let i = 0; i < 4; i++) cast(g, 'chf_pinch_of_hellspice'); p.spice = 4; assert.equal(E.heroPower(g, 0).cost, 2); cast(g, 'chf_pinch_of_hellspice'); p.spice = 4; p.mana = 10; assert.equal(E.heroPower(g, 0).cost, 4); const hp = g.players[1].hp; assert.ok(E.usePower(g, 0, null)); assert.deepEqual([p.spice, g.players[1].hp, p.domain.id], [4, hp - 2, 'banquet']);
  E.endTurn(g); E.endTurn(g); E.endTurn(g); assert.equal(g.players[1].hp, hp - 4); p.domainCharge = 5; p.domain = null; assert.equal(E.heroPower(g, 0).cost, 2);
});
test('the Glasswright: Blue pulls the neighbours in, Red also strikes the Hero (even on an empty board)', () => {
  const g = game(), [a, b, c] = [put(g, 1), put(g, 1), put(g, 1)]; cast(g, 'gls_cobalt_pour', M(b)); assert.deepEqual([a.hp, b.hp, c.hp], [19, 17, 19]);
  cast(g, 'gls_ruby_pour', M(a)); assert.deepEqual([a.hp, g.players[1].hp], [15, 28]); g.players[1].board = []; full(g); cast(g, 'gls_ruby_pour'); assert.equal(g.players[1].hp, 26);
});
test('the Glasswright: Sudden Flare deals 4 and charges after another card OR an attack this turn', () => {
  const g = game(); g.players[0].played = 0; cast(g, 'gls_sudden_flare', H(1)); assert.deepEqual([g.players[1].hp, g.players[0].lenses], [28, 0]);
  cast(g, 'gls_sudden_flare', H(1)); assert.deepEqual([g.players[1].hp, g.players[0].lenses], [24, 1]);
  const h = game(), m = put(h, 0); h.players[0].played = 0; E.attack(h, 0, M(m), H(1)); cast(h, 'gls_sudden_flare', H(1)); assert.equal(h.players[1].hp, 24);
});
test('the Glasswright: One-Way Mirror prevents 3 and deals 3 back, against an attack and against a damage spell', () => {
  const g = game(); cast(g, 'gls_one_way_mirror'); E.endTurn(g); const a = put(g, 1, { atk: 5 }); E.attack(g, 1, M(a), H(0)); assert.deepEqual([g.players[0].hp, a.hp, g.players[0].secrets.length], [28, 17, 0]);
  const h = game(); cast(h, 'gls_one_way_mirror'); E.endTurn(h); full(h); cast(h, 'chf_pinch_of_hellspice'); assert.equal(h.players[0].secrets.length, 1, 'not a damage spell');
  const hp = h.players[1].hp; full(h); cast(h, 'chf_flambe_for_everyone'); assert.deepEqual([h.players[0].hp, h.players[1].hp, h.players[0].guard], [28, hp - 3, 0]);
});
test('every spell whose text deals damage to the enemy wakes One-Way Mirror', () => {
  const odd = Object.entries(CARDS).filter(([, c]) => c.type === 'spell' && !c.isSecret && /\b(deal|dmg|damage|fire)\b/i.test(c.text || '') && !E.isDamageSpell(c)).map(([k]) => k);
  // damage only to yourself, Spell Damage buffs, or only through what they summon / cast at random
  const fine = odd.filter((k) => /yourself|your Hero|Take \d|Spell Damage|random (SKL )?spell|if your|Thorns|chosen card/i.test(CARDS[k].text)); assert.deepEqual(odd.filter((k) => !fine.includes(k)), []);
});
test('the Glasswright: the minions do what they say', () => {
  let g = game(), foe = put(g, 1); const yuji = body(g, 0, 'gls_bellows_boy'); E.attack(g, 0, M(yuji), M(foe)); assert.equal(foe.hp, 17, 'Bellows Boy: 2, then 1 more');
  foe.shield = true; const maki = body(g, 0, 'gls_diamond_cutter'); E.attack(g, 0, M(maki), M(foe)); assert.equal(foe.hp, 13); g.players[1].armor = 5; Object.assign(maki, { attacks: 1, hp: 9 }); E.attack(g, 0, M(maki), H(1)); assert.deepEqual([g.players[1].hp, g.players[1].armor], [26, 5]);
  g = game(); cast(g, 'gls_keeper_of_glass_hounds'); assert.deepEqual(g.players[0].board.map((m) => [m.id, m.atk, m.hp, m.rush]), [['gls_keeper_of_glass_hounds', CARDS.gls_keeper_of_glass_hounds.atk, CARDS.gls_keeper_of_glass_hounds.hp, false], ['tok_glass_hound', 1, 1, true]]);
  foe = put(g, 1, { hp: 20 }); full(g); cast(g, 'gls_master_of_measures', M(foe)); assert.equal(foe.hp, 15); full(g); cast(g, 'gls_master_of_measures', M(foe)); assert.equal(foe.hp, 12);
  g = game(); foe = put(g, 1, { atk: 1, hp: 7, maxHp: 7 }); cast(g, 'gls_mirror_juggler', M(foe)); assert.deepEqual([foe.atk, foe.hp, foe.maxHp], [7, 1, 1]); assert.deepEqual([g.players[0].board[0].atk, g.players[0].board[0].hp], [6, CARDS.gls_mirror_juggler.hp + 2]);
  g = game(); foe = put(g, 1, { taunt: true }); cast(g, 'gls_hushing_chime', M(foe)); assert.deepEqual([foe.frozen, foe.taunt, g.players[0].hp], [true, false, 29]); E.endTurn(g); assert.equal(foe.taunt, false); E.endTurn(g); assert.equal(foe.taunt, true);
  g = game(); cast(g, 'gls_stained_glass_giant'); assert.deepEqual(g.players[0].hand.map((c) => c.id), ['gls_cobalt_pour', 'gls_ruby_pour']); assert.equal(g.players[0].board[0].deflect, true); assert.equal(E.spellBonus(g, 0), 2);
  g = game(); cast(g, 'gls_copyist_and_reflection'); const c = g.players[0].hand[0]; assert.equal(CARDS[c.id].cardClass, 'infernal_chef'); assert.equal(CARDS[c.id].type, 'spell'); assert.equal(costOf(g, 0, c.id) - E.effectiveCost(g, 0, c), Math.min(2, CARDS[c.id].cost));
  g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: 'glasswright', hero1: 'boss_rakta_ember_tiger', seed: 3 }); g.players[0].hand = []; full(g); cast(g, 'gls_copyist_and_reflection'); assert.equal(CARDS[g.players[0].hand[0].id].type, 'spell', 'an Overlord boss has no class: its deck is copied from');
});

// ---------- the Infernal Chef ----------
const chefGame = (seed) => game('infernal_chef', 'glasswright', seed);
test('the Infernal Chef: the Hero Power deals 1, or 2 to a damaged target', () => {
  const g = chefGame(), a = put(g, 1), b = put(g, 1, { hp: 10 }); E.usePower(g, 0, M(a)); assert.equal(a.hp, 19); g.players[0].powerUsed = false; E.usePower(g, 0, M(b)); assert.equal(b.hp, 8);
});
test('the Infernal Chef: Spice come from the spell and Finger Bearers, up to 5', () => {
  const g = chefGame(), p = g.players[0]; cast(g, 'chf_pinch_of_hellspice'); assert.deepEqual([p.spice, p.hp, p.hand.length], [1, 29, 1]);
  const m = body(g, 0, 'chf_spice_smuggler'); E.dealDamage(g, M(m), 9, 1, {}); E.resolveDeaths(g); assert.equal(p.spice, 2); E.gainSpice(g, 0, 9); assert.equal(p.spice, 5);
});
test('the Infernal Chef: Burnt Tongue makes only the NEXT spell this turn cost 3 less', () => {
  const g = chefGame(), p = g.players[0]; cast(g, 'chf_burnt_tongue'); assert.equal(p.hp, 27); assert.deepEqual([costOf(g, 0, 'chf_flambe_for_everyone'), costOf(g, 0, 'chf_dice'), costOf(g, 0, 'chf_grease_fire')], [4, 0, 5]);
  cast(g, 'chf_dice'); assert.equal(p.mana, 9); assert.equal(costOf(g, 0, 'chf_flambe_for_everyone'), 7); cast(g, 'chf_burnt_tongue'); E.endTurn(g); assert.equal(p.burntDiscount, 0);
});
test('the Infernal Chef: Flambe hits all enemies for 5, and for 9 once Dice AND Cleave were cast', () => {
  for (const [d, c, dmg] of [[0, 0, 5], [1, 0, 5], [0, 1, 5], [1, 1, 9]]) {
    const g = chefGame(), foe = put(g, 1, { hp: 40, maxHp: 40 }); if (d) { cast(g, 'chf_dice'); full(g); } if (c) { cast(g, 'chf_slice', M(foe)); full(g); }
    const hp = foe.hp, face = g.players[1].hp; cast(g, 'chf_flambe_for_everyone'); assert.deepEqual([hp - foe.hp, face - g.players[1].hp], [dmg, dmg], `diceCut ${d} cleave ${c}`);
  }
  const g = chefGame(); E.usePower(g, 0, H(1)); assert.equal(g.players[0].castDice, false, 'the Hero Power is not the spell');
});
test('the Infernal Chef: Dice picks two different enemies; Cleave hits for 3 and Bleed 1, a damaged one for 6', () => {
  for (let s = 1; s < 12; s++) { const g = chefGame(s), a = put(g, 1), b = put(g, 1); cast(g, 'chf_dice'); assert.deepEqual([20 - a.hp, 20 - b.hp, 30 - g.players[1].hp].sort(), [0, 2, 2]); }
  const g = chefGame(), a = put(g, 1); cast(g, 'chf_slice', M(a)); assert.deepEqual([a.hp, a.bleed], [17, 1]); cast(g, 'chf_slice', M(a)); assert.deepEqual([a.hp, a.bleed], [11, 1]);
});
test('the Infernal Chef: Elder Sourdough gains +2/+2 and Ward each time it survives damage, and not once silenced', () => {
  const g = chefGame(), m = body(g, 0, 'chf_elder_sourdough'), a = CARDS.chf_elder_sourdough.atk; E.dealDamage(g, M(m), 3, 1, {}); assert.deepEqual([m.atk, m.hp, m.maxHp, m.shield], [a + 2, 7, 10, true]);
  E.dealDamage(g, M(m), 5, 1, {}); assert.deepEqual([m.atk, m.hp, m.shield], [a + 2, 7, false], 'the shield took it'); E.dealDamage(g, M(m), 1, 1, {}); assert.deepEqual([m.atk, m.hp, m.shield], [a + 4, 8, true]);
  E.silenceMinion(g, M(m)); E.dealDamage(g, M(m), 1, 1, {}); assert.deepEqual([m.atk, m.shield], [a, false]); const k = body(g, 0, 'chf_elder_sourdough'); E.dealDamage(g, M(k), 8, 1, {}); assert.ok(k.hp <= 0 && !k.shield, 'a killing blow is not survived');
});
test('the Infernal Chef: Last Cut goes through Infinity, Ward and Armor', () => {
  const g = chefGame(), foe = put(g, 1, { shield: true, hp: 30 }), o = g.players[1]; o.temperedGlass = true; o.armor = 9; cast(g, 'chf_last_cut', M(foe));
  assert.equal(o.board.length, 0); assert.deepEqual([o.hp, o.armor, o.temperedGlass], [24, 9, true]); full(g); cast(g, 'chf_last_cut'); assert.equal(o.hp, 18, 'playable on an empty board');
});
test('the Infernal Chef: Palate Cleanser silences, tears Ward and Infinity, then deals 2', () => {
  const g = chefGame(), foe = put(g, 1, { shield: true, taunt: true, hp: 4, maxHp: 4 }), o = g.players[1]; o.temperedGlass = true; cast(g, 'chf_palate_cleanser', M(foe)); assert.deepEqual([foe.taunt, foe.shield, foe.hp, o.temperedGlass], [false, false, 2, false]);
  o.temperedGlass = true; cast(g, 'chf_palate_cleanser', H(1)); assert.deepEqual([o.hp, o.temperedGlass], [28, false]);
});
test('the Infernal Chef: Grand Banquet cuts now and at the end of the next 2 own turns, +1 per 2 Fingers', () => {
  const g = chefGame(), foe = put(g, 1, { hp: 40, maxHp: 40 }), p = g.players[0]; p.spice = 2; cast(g, 'chf_grand_banquet'); assert.deepEqual([foe.hp, g.players[1].hp, p.domain.left], [36, 26, 2]);
  E.endTurn(g); assert.equal(foe.hp, 36, 'not on the turn it was cast'); E.endTurn(g); p.spice = 4; E.endTurn(g); assert.deepEqual([foe.hp, p.domain.left], [31, 1]); E.endTurn(g); E.endTurn(g); assert.deepEqual([foe.hp, p.domain], [26, null]); E.endTurn(g); E.endTurn(g); assert.equal(foe.hp, 26);
  const h = chefGame(); h.players[0].domain = { id: 'banquet', barrier: 5, max: 5, left: 1, cast: -1, dmg: 3 }; h.players[1].hp = 3; E.endTurn(h); assert.deepEqual([h.over, h.winner, h.active], [true, 0, 0], 'an echo can win the duel');
});
test('the Infernal Chef: the minions and the weapon do what they say', () => {
  let g = chefGame(), [a, b, c] = [put(g, 1), put(g, 1), put(g, 1)]; cast(g, 'chf_ice_box_attendant', M(b)); assert.deepEqual([a.frozen, b.frozen, c.frozen], [true, true, true]);
  g = chefGame(); a = put(g, 1); b = put(g, 1, { hp: 5, dr: { kind: 'randomEnemyDamage', amount: 9 } }); c = put(g, 1); assert.deepEqual(E.validTargets(g, 0, 'damagedEnemyMinion').map((r) => r.uid), [b.uid]); cast(g, 'chf_pastry_moulder', M(b));
  assert.deepEqual(g.players[1].board.map((m) => m.id), ['gls_master_of_measures', 'tok_dough_man', 'gls_master_of_measures'], 'same place, no Last Breath'); assert.equal(g.players[0].hp, 30);
  g = chefGame(); a = put(g, 0); b = put(g, 0); g.players[0].hand = [{ uid: g.uid++, id: 'chf_herb_garden_golem' }]; E.playCard(g, 0, 0, null, 1); assert.deepEqual([a.atk, a.hp, b.atk, b.hp], [3, 22, 3, 22]);
  g = chefGame(); a = put(g, 0); b = put(g, 1); cast(g, 'chf_grease_fire'); assert.deepEqual([a.hp, b.hp, g.players[0].board[1].hp], [18, 18, CARDS.chf_grease_fire.hp]);
  g = chefGame(); g.players[0].hp = 20; body(g, 0, 'chf_bottomless_stockpot'); E.endTurn(g); assert.equal(g.players[0].hp, 23); E.endTurn(g); assert.equal(g.players[0].hp, 23, 'only at the end of its owner\'s turn');
  g = chefGame(); a = put(g, 1); cast(g, 'chf_sparking_ladle'); E.attack(g, 0, H(0), H(1)); assert.deepEqual([a.hp, g.players[1].hp, g.players[0].weapon.durability], [18, 30 - CARDS.chf_sparking_ladle.atk, 2]);
  g = chefGame(); cast(g, 'chf_runaway_dumplings'); assert.deepEqual(g.players[0].board.map((m) => [m.id, m.atk, m.hp, m.taunt]), Array(3).fill(['tok_runaway_dumpling', 1, 1, true]));
});

// ---------- data ----------
test('the Glasswright / the Infernal Chef: 22 cards each, 30-card legal Starter decks, tokens, and every picture exists', () => {
  const R = buildStarterRecipes(HEROES), man = JSON.parse(readFileSync(new URL('../../shared-data/src/assets-manifest.json', import.meta.url))), pub = new URL('../../../apps/web-client/public', import.meta.url).pathname;
  for (const k of ['glasswright', 'infernal_chef']) {
    assert.ok(STARTER_CLASSES.includes(k) && HEROES[k].selectable && HEROES[k][k]); assert.equal(recipeCount(R[k]), 30); assert.deepEqual(validateStarterRecipe(k, R[k], CARDS), []); assert.ok(Object.keys(R[k]).length >= 18);
    const own = Object.entries(CARDS).filter(([, c]) => c.cardClass === k); assert.equal(own.filter(([, c]) => !c.token).length, 22);
    for (const [id, c] of own) assert.ok(man.ART_PENDING.includes(c.artKey) || readFileSync(pub + man.CARD_ARTS[c.artKey]).length > 1000, id); assert.ok(readFileSync(pub + man.PORTRAITS[k]).length && readFileSync(pub + man.CARD_ARTS[HEROES[k].power.artKey]).length);
  }
  assert.deepEqual(['tok_glass_hound', 'tok_runaway_dumpling', 'tok_dough_man'].map((k) => { const c = CARDS[k]; return [c.atk, c.hp, !!c.rush, !!c.taunt, c.token]; }), [[1, 1, true, false, true], [1, 1, false, true, true], [1, 1, false, false, true]]);
  assert.equal(Object.keys(man.VFX_SPRITES).length, 8); for (const s of Object.values(man.VFX_SPRITES)) assert.ok(readFileSync(pub + s.file).length > 1000);
});

// ---------- self-play ----------
test('AI self-play: 40 the Glasswright vs the Infernal Chef matches finish, keep every limit, and both sides win some', () => {
  const wins = [0, 0], seen = new Set();
  for (let seed = 1; seed <= 40; seed++) {
    const flip = seed % 2, g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: flip ? 'infernal_chef' : 'glasswright', hero1: flip ? 'glasswright' : 'infernal_chef', seed: seed * 7919 }); g.ai0 = true;
    for (let t = 0; t < 120 && !g.over; t++) {
      const s = g.active; E.aiTurn(g, s); for (const e of g.events) if (e.type === 'play' && e.id) seen.add(e.id); g.events.length = 0;
      for (const p of g.players) { assert.ok(p.lenses >= 0 && p.lenses <= 3 && p.spice >= 0 && p.spice <= 5 && (!p.domain || (p.domain.barrier > 0 && p.domain.left > 0)) && !(g.players[0].domain && g.players[1].domain) && p.guard === 0 && p.mana >= 0); assert.ok(p.board.length <= 7 && p.hand.length <= 10); }
      if (!g.over) assert.notEqual(g.active, s, 'the turn passed');
    }
    assert.ok(g.over, `seed ${seed} did not finish`); if (g.winner >= 0) wins[g.players[g.winner].heroId === 'glasswright' ? 0 : 1]++;
  }
  assert.ok(wins[0] >= 8 && wins[1] >= 8, `wins ${wins}`); assert.ok(seen.size >= 34, `the AI only ever played ${seen.size} different cards`); assert.equal(E.UNSUPPORTED.size, 0, [...E.UNSUPPORTED].join());
});
test('the classic AI can play a Glasswright or the Infernal Chef card another class got hold of', () => {
  const g = game('swordsman', 'magician'); g.human1 = false; g.active = 1; const foe = put(g, 0, { hp: 3, maxHp: 3, atk: 6 }); g.players[1].hand = [{ uid: g.uid++, id: 'chf_slice' }]; assert.ok(E.aiStep(g, 1)); assert.ok(foe.hp <= 0 || !g.players[0].board.includes(foe));
});

test('painted skills: every card that uses one exists, every choreography has its picture', async () => {
  const fs = await import('node:fs'); const { default: path } = await import('node:path'); const { fileURLToPath } = await import('node:url'); const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..'), web = path.join(root, 'apps/web-client');
  const read = (f) => fs.readFileSync(path.join(web, f), 'utf8'), ro = read('src/classic/fx/skills.js'), helpers = read('src/classic/helpers.js'), gl = read('src/classic/fx/gl.js');
  const cards = JSON.parse(fs.readFileSync(path.join(root, 'packages/shared-data/src/cards.json'), 'utf8')), quests = fs.readFileSync(path.join(root, 'packages/shared-data/src/heroes.json'), 'utf8') + JSON.stringify(cards) + fs.readFileSync(path.join(root, 'packages/shared-data/src/quests.json'), 'utf8');
  const kinds = new Set([...ro.matchAll(/^ {4}(sk[A-Z]\w+)\(/gm)].map((m) => m[1])), used = [...helpers.matchAll(/'?([\w:]+)'?: \['\w+', '(sk[A-Z]\w+)'/g)];
  assert.ok(kinds.size >= 14 && used.length > 40); for (const [, id, kind] of used) { assert.ok(kinds.has(kind), `${id}: no choreography ${kind}`); const k = id.replace('power:', ''); assert.ok(quests.includes(`"${k}"`), `${id} is not a card or a Hero`); }
  const cells = JSON.parse(read('public/assets/vfx/skills-manifest.json')).SKILL_SPR; for (const m of ro.matchAll(/SKL\.(\w+)/g)) if (m[1] !== 'js') assert.ok(m[1] in cells, m[1]); assert.deepEqual(gl.match(/export const SKL = [^\n]*\[('[^\]]+)\]/)[1].match(/\w+/g), Object.keys(cells).sort((a, b) => cells[a] - cells[b])); // same order as the sheet
  for (const f of ['vfx_skills_atlas', 'decal_crack', 'decal_scorch', 'decal_frost', 'decal_poison', 'flare', 'smoke']) assert.ok(fs.existsSync(path.join(web, `public/assets/vfx/${f}.webp`)), f);
});
