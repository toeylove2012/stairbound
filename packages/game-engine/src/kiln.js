// The two Glasswright and Infernal Chef crossover classes: Glasswright (the Glasswright) and Infernal Chef (the Infernal Chef).
//   the Glasswright:   Lenses (0-3), Infinity (the next damage hit to the Hero is negated), Blue + Red cast this match -> White Light Prism hits for 10
//   the Infernal Chef: Spice (0-5), Dice + Cleave cast this match -> Flambe hits for 9, Burnt Tongue
//   Both: a Domain (domain.js), by their 9-Mana card or, once per match, by a Hero Power that awakens after five spells
// Two damage options of combat.js belong here: `pierce` goes through Armor and Ward, `pierceTempered` also through Infinity.
import { dealDamage, heal, silenceMinion, summonN, resolveDeaths, bleedMinion } from './combat.js';
import { domainHit, domainTurnEnd, domainTurnStart, openDomain, banquetCut, banquetDamage } from './domain.js';
import { UNSUPPORTED, runEffect } from './effects.js';
import { GAME_RULES } from './rules.js';
import { MAX_HAND, emit, note, withSource, pick, shuffle, foe, mk, R, MR, makeMinion, findMinion, liveMinions, enemyCands, setFrozen, freezeRef, spellBonus, byItself } from './state.js';
import { draw } from './turns.js';

export const LENS_MAX = GAME_RULES.LENS_MAX, SPICE_MAX = GAME_RULES.SPICE_MAX;
export const isGlasswright = (g, side) => !!(g.heroes[g.players[side].heroId] || {}).glasswright;
export const isInfernalChef = (g, side) => !!(g.heroes[g.players[side].heroId] || {}).infernal_chef;
export const isKiln = (g, side) => isGlasswright(g, side) || isInfernalChef(g, side);
// every player has these, so an effect never reads undefined (a card can be Discovered or copied by any class)
export const kilnState = () => ({ lenses: 0, temperedGlass: false, castCobalt: false, castRuby: false, spice: 0, castDice: false, castSlice: false, burntDiscount: 0, domain: null, domainUsed: false, domainCharge: 0, burnout: 0, attackTurn: 0, guard: 0 });

// ---------- resources ----------
const bump = (g, side, key, max, n, label, type) => {
  const p = g.players[side], was = p[key]; p[key] = Math.max(0, Math.min(max, was + n)); if (p[key] === was) return 0;
  note(g, `${p.name}: ${label} ${p[key]}/${max}.`); emit(g, type, { side, delta: p[key] - was, value: p[key] }); return p[key] - was;
};
export const gainLenses = (g, side, n) => bump(g, side, 'lenses', LENS_MAX, n, 'Lenses', 'lens');
export const gainSpice = (g, side, n) => bump(g, side, 'spice', SPICE_MAX, n, 'Spice', 'pinch');
function mark(g, side, key) { const p = g.players[side]; if (p[key]) return; p[key] = true; emit(g, 'mark', { side, key }); }
export const prismReady = (p) => p.castCobalt && p.castRuby;
export const flambeReady = (p) => p.castDice && p.castSlice;
// is this card's stronger version live for `side` right now? (the glow in hand)
export const kilnReady = (g, side, id) => (id === 'gls_white_light_prism' ? prismReady(g.players[side]) : id === 'chf_flambe_for_everyone' ? flambeReady(g.players[side]) : id === 'gls_kiln_rest' && g.players[side].lenses > 0);
export { banquetDamage };

// ---------- costs (queries.js asks, actions.js pays) ----------
// One Lenses is spent per Glasswright spell: it takes (1) off the cost, or pays for the bonus printed on the card (Reverse Cursed
// Technique). A spell that already costs nothing keeps the charge.
const lensBonus = (c) => !!(c.effect && c.effect.key === 'kiln_rest');
const usesLens = (p, c, cost) => p.lenses > 0 && c.type === 'spell' && c.cardClass === 'glasswright' && (lensBonus(c) || cost > 0);
// cost: the price after every other discount
export function kilnCost(g, side, c, cost) {
  const p = g.players[side]; if (c.type !== 'spell') return cost;
  const burnt = Math.max(0, cost - p.burntDiscount);
  return usesLens(p, c, burnt) && !lensBonus(c) ? burnt - 1 : burnt;
}
// called once the card is certain to be played, before its effect; returns true when a Lenses was spent on it
export function kilnPay(g, side, c, costBefore) {
  const p = g.players[side]; if (c.type !== 'spell') return false;
  const burnt = Math.max(0, costBefore - p.burntDiscount), eyes = usesLens(p, c, burnt);
  p.burntDiscount = 0; if (eyes) gainLenses(g, side, -1);
  if (isKiln(g, side) && !p.domainUsed) p.domainCharge = Math.min(GAME_RULES.DOMAIN_CHARGE, p.domainCharge + 1); // every spell brings the Domain closer
  return eyes;
}

// ---------- turns ----------
export function kilnTurnStart(g, side) {
  g.players[side].burntDiscount = 0; domainTurnStart(g, side);
  for (const P of g.players) for (const m of P.board) if (m.tauntOffUntil === side) { m.tauntOffUntil = null; if (!m.silenced) m.taunt = true; } // Hushing Chime's word wears off
}
// end of `side`'s turn: minions with an `endTurn` effect, then the Banquet cuts again. Returns true when the duel ended here.
export function kilnTurnEnd(g, side) {
  const p = g.players[side]; p.burntDiscount = 0;
  for (const m of [...p.board]) { const d = g.cards[m.id]; if (d && d.endTurn && !m.silenced && m.hp > 0) withSource(g, m.name, () => runEffect(g, d.endTurn, side, null, MR(m), false, false)); }
  domainTurnEnd(g, side);
  resolveDeaths(g);
  return g.over;
}

// ---------- combat hooks ----------
// Elder Sourdough: whatever does not kill it is learned. Called by dealDamage right after the hit.
export function adaptAfterHit(g, m) {
  const n = (g.cards[m.id] || {}).adapt; if (!n || m.silenced || m.hp <= 0) return;
  byItself(g, m, () => { m.atk += n; m.hp += n; m.maxHp += n; m.shield = true; }); note(g, `${m.name} adapts: +${n}/+${n} and Ward.`); emit(g, 'adapt', { uid: m.uid, side: m.side, n });
}
// a minion's own rider after it attacked a minion (Bellows Boy's second impact comes even if he fell)
export function afterMinionAttack(g, side, a, target) {
  const n = (g.cards[a.id] || {}).afterAttack; if (!n || a.silenced || target.kind !== 'minion') return;
  const f = findMinion(g, target.uid); if (f && f.m.hp > 0) dealDamage(g, target, n, side, {});
}
export function afterHeroAttack(g, side, weaponId) {
  const d = g.cards[weaponId] || {}; if (!d.afterHeroAttack) return;
  if (d.afterHeroAll) { const l = liveMinions(g, foe(side)); if (l.length) emit(g, 'weaponfx', { side, id: weaponId }); l.forEach((m) => dealDamage(g, MR(m), d.afterHeroAttack, side, { elem: d.elem || null })); return; } // forged
  const t = pick(g, liveMinions(g, foe(side))); if (t) { emit(g, 'weaponfx', { side, id: weaponId }); dealDamage(g, MR(t), d.afterHeroAttack, side, { elem: d.elem || null }); }
}
// spells One-Way Mirror answers: the ones that damage the other side
const DAMAGE_KINDS = new Set(['damage', 'damageAndHeal', 'damageAndSummon', 'damageAndMulti', 'aoe', 'aoeAll', 'randomMulti', 'randomEnemyDamage', 'allInPunch', 'acidVolley', 'shatterArmor', 'fourVortex', 'looseString', 'disarmTrick',
  'spendCrownsDmg', 'spendCrownsAoE', 'spendCoinsMulti', 'spendCoinsAoE', 'spendCoinsDmg']);
const DAMAGE_KEYS = new Set(['shattered_dial', 'smoke', 'lake_queen', 'thirteenth', 'sudden_flare', 'cobalt', 'ruby', 'furnace', 'prism', 'dice', 'slice', 'cleanser', 'flambe', 'last_cut', 'banquet', 'sharp_note', 'staccato', 'pause', 'symphony']);
export function isDamageSpell(c) {
  const e = c && c.type === 'spell' && !c.isSecret && c.effect; if (!e) return false;
  return DAMAGE_KINDS.has(e.kind) || (e.kind === 'freezeEnemy' && !!e.amount) || (e.kind === 'gainArmor' && !!e.aoe) || (e.kind === 'summon' && !!e.aoe) || (['clock', 'kiln', 'music'].includes(e.kind) && DAMAGE_KEYS.has(e.key));
}

// ---------- one handler per card (`key` in cards.json) ----------
const near = (g, f) => { const b = g.players[f.side].board; return [b[f.idx - 1], b[f.idx + 1]].filter((m) => m && !m.isLocation && m.hp > 0); };
const KILN_EFFECTS = {
  // the Glasswright
  etcher({ side, target, tm, hit }) { if (tm) hit(target, 1); hit(R(foe(side)), 1); },
  tempered({ g, side, p }) { p.armor += 4; if (!p.temperedGlass) { p.temperedGlass = true; emit(g, 'tempered', { side, on: true }); } gainLenses(g, side, 1); },
  sudden_flare({ g, side, target, combo, p, sd, hit }) { const up = combo || p.attackTurn === g.turn; hit(target, (up ? 4 : 2) + sd); if (up) gainLenses(g, side, 1); },
  cobalt({ g, side, target, sd, hit, tm }) { const adj = tm ? near(g, tm) : []; hit(target, 3 + sd); adj.forEach((m) => hit(MR(m), 1 + sd)); mark(g, side, 'castCobalt'); },
  ruby({ g, side, target, sd, hit, tm }) { if (tm) hit(target, 4 + sd); hit(R(foe(side)), 2 + sd); mark(g, side, 'castRuby'); },
  chime({ g, side, tm }) { if (tm) { freezeRef(g, MR(tm.m)); if (tm.m.taunt) { tm.m.taunt = false; tm.m.tauntOffUntil = side; } } dealDamage(g, R(side), 1, null, {}); },
  kiln_rest({ g, side, p, eyes }) { heal(g, R(side), 6, side); p.frozen = false; if (eyes) draw(g, side); },
  measures({ target, tm, hit }) { if (tm) hit(target, tm.m.hp % 2 === 0 ? 5 : 3); },
  juggler({ tm, self, buff }) { if (tm) { const m = tm.m, a = m.atk; m.atk = m.hp; m.hp = m.maxHp = a; m.atkDebuff = 0; m.atkDebuffUntil = null; } if (self) buff(self.m, 1, 2); },
  // target: whoever attacked, or the Hero who cast the spell. `guard` is damage this side still ignores during the current action
  mirror({ g, side, target, p, hit }) { p.guard = 3; hit(target || R(foe(side)), 3); emit(g, 'guard', { side }); },
  furnace({ g, side, sd, hit, enemyMin }) { const t = enemyMin(); t.forEach((m) => hit(MR(m), 2 + sd)); t.forEach((m) => { if (m.hp > 0) setFrozen(g, m); }); draw(g, side); },
  copyist({ g, side, p }) {
    if (p.hand.length >= MAX_HAND) return; const o = g.players[foe(side)], own = (cls) => Object.keys(g.cards).filter((id) => { const c = g.cards[id]; return c.type === 'spell' && !c.token && c.cardClass === cls; });
    const deckSpells = () => [...o.deck, ...o.hand].map((c) => c.id).filter((id) => { const c = g.cards[id]; return c && c.type === 'spell' && !c.token; }); // an Overlord boss has no class of its own: its deck stands in
    const list = own(o.baseHeroId), id = pick(g, list.length ? list : [...new Set(deckSpells())].sort()); if (!id) return;
    p.hand.push({ ...mk(g, id), costMod: -2 }); note(g, side === 0 && !g.human1 ? `${p.name} copies ${g.cards[id].name}.` : `${p.name} copies a spell.`);
  },
  giant({ g, p }) { for (const id of ['gls_cobalt_pour', 'gls_ruby_pour']) if (p.hand.length < MAX_HAND) p.hand.push(mk(g, id)); },
  prism({ g, side, p, sd, all }) { const amt = (prismReady(p) ? 10 : 6) + sd; all().forEach((r) => dealDamage(g, r, amt, side, { pierce: true })); },
  kaleido({ g, side, enemyMin }) { if (openDomain(g, side, 'kaleido', GAME_RULES.DOMAIN_BARRIER.kaleido)) enemyMin().forEach((m) => setFrozen(g, m)); gainLenses(g, side, 3); draw(g, side); draw(g, side); },
  // the Infernal Chef
  pinch({ g, side }) { gainSpice(g, side, 1); draw(g, side); dealDamage(g, R(side), 1, null, {}); },
  smuggler({ g, side }) { gainSpice(g, side, 1); },
  burnt({ g, side, p }) { dealDamage(g, R(side), 3, null, {}); p.burntDiscount = 3; emit(g, 'burnt', { side }); },
  dice({ g, side, sd, hit }) { shuffle(g, enemyCands(g, side)).slice(0, 2).forEach((r) => hit(r, 2 + sd)); mark(g, side, 'castDice'); },
  slice({ g, side, target, tm, sd, hit }) { if (tm && tm.m.hp < tm.m.maxHp) hit(target, 6 + sd); else if (tm) { hit(target, 3 + sd); bleedMinion(g, target, 1); } mark(g, side, 'castSlice'); },
  cleanser({ g, side, target, tm, o, sd, hit }) {
    if (tm) { silenceMinion(g, target); tm.m.shield = false; }
    if (o.temperedGlass) { o.temperedGlass = false; emit(g, 'tempered', { side: foe(side), on: false, torn: true }); }
    hit(target, 2 + sd, { pierceTempered: true }); domainHit(g, foe(side), 4);
  },
  attendant({ g, tm }) { if (tm) [tm.m, ...near(g, tm)].forEach((m) => setFrozen(g, m)); },
  moulder({ g, tm }) {
    if (!tm) return; const P = g.players[tm.side]; note(g, `${tm.m.name} is transfigured.`); emit(g, 'exile', { uid: tm.m.uid, side: tm.side });
    P.board = P.board.filter((x) => x !== tm.m); summonN(g, tm.side, 'tok_dough_man', 1, tm.idx); // a new minion in the same place: no Last Breath
  },
  golem({ g, self, buff }) { if (self) near(g, self).forEach((m) => buff(m, 1, 2)); },
  grease_fire({ g, side, self, hit }) { [foe(side), side].flatMap((s) => liveMinions(g, s)).filter((m) => !self || m.uid !== self.m.uid).forEach((m) => hit(MR(m), 2)); },
  flambe({ p, sd, hit, all }) { const amt = (flambeReady(p) ? 9 : 5) + sd; all().forEach((r) => hit(r, amt)); },
  last_cut({ g, side, tm, sd, hit }) { if (tm) tm.m.hp = 0; hit(R(foe(side)), 6 + sd, { pierce: true, pierceTempered: true }); },
  banquet({ g, side, sd }) { if (openDomain(g, side, 'banquet', GAME_RULES.DOMAIN_BARRIER.banquet, 3)) banquetCut(g, side, sd, 3); }
};
export function runKiln(ctx) { // ctx: what effects.js hands every handler
  const { g, e, side, target, source, isCombo } = ctx, run = KILN_EFFECTS[e.key]; if (!run) { UNSUPPORTED.add('kiln:' + e.key); return; }
  const self = source && source.kind === 'minion' ? findMinion(g, source.uid) : null, tm = target && target.kind === 'minion' ? findMinion(g, target.uid) : null;
  run({ ...ctx, combo: isCombo, eyes: !!g.lensUp, self, tm, all: () => enemyCands(g, side), buff: (m, a, h) => { m.atk += a; m.hp += h; m.maxHp += h; } });
}
// the two Hero Powers
export const KILN_POWERS = {
  // the awakened ones (heroes.json, domainPower): after DOMAIN_CHARGE spells, one time per match
  openKaleido({ g, side, p }) { p.domainUsed = true; openDomain(g, side, 'kaleido', GAME_RULES.DOMAIN_POWER_BARRIER.kaleido); },
  openBanquet({ g, side, p, sd }) { p.domainUsed = true; if (openDomain(g, side, 'banquet', GAME_RULES.DOMAIN_POWER_BARRIER.banquet, 2)) banquetCut(g, side, sd || 0, 2); },
  lensPower({ g, side, target, hit }) { if (target) hit(target, 1); gainLenses(g, side, 1); },
  chopPower({ g, target, hit }) {
    if (!target) return; const ent = target.kind === 'hero' ? g.players[target.side] : (findMinion(g, target.uid) || {}).m;
    hit(target, ent && ent.hp < ent.maxHp ? 2 : 1);
  }
};
