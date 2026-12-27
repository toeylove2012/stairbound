// The Grave Conductor crossover class: Grave Conductor (the Grave Conductor).
//   Echoes (0-10): one for every enemy minion that dies. Downbeat! spends one, First Violin asks for three.
//   "If an enemy minion died this turn": Downbeat! and Call the Strings raise Knights instead of Infantry, for free.
// His dead soldiers are the ordinary graveyard (p.graveyard): Midnight Symphony calls the three costliest back.
import { dealDamage, enterBoard, heal, lowerAtk, summonN, sweepDeaths } from './combat.js';
import { UNSUPPORTED } from './effects.js';
import { GAME_RULES } from './rules.js';
import { MAX_BOARD, MAX_HAND, emit, note, pick, foe, mk, R, MR, makeMinion, findMinion, liveMinions, enemyCands, setFrozen, freezeRef, grantWindfury, byItself } from './state.js';

export const ECHO_MAX = GAME_RULES.ECHO_MAX, ECHO_VIOLIN = 3;
const INFANTRY = 'tok_bone_fiddler', KNIGHT = 'tok_grave_cellist', MAGE = 'tok_flute_phantom';
export const isConductor = (g, side) => !!(g.heroes[g.players[side].heroId] || {}).grave_conductor;
// every player has these, so an effect never reads undefined (a card can be copied by any class)
export const musicState = () => ({ echoes: 0, rehearsals: 0, enemyDiedTurn: 0 });
export function gainEchoes(g, side, n) {
  const p = g.players[side], was = p.echoes; p.echoes = Math.max(0, Math.min(ECHO_MAX, was + n)); if (p.echoes === was) return 0;
  note(g, `${p.name}: Echoes ${p.echoes}/${ECHO_MAX}.`); emit(g, 'souls', { side, delta: p.echoes - was, value: p.echoes }); return p.echoes - was;
}
export const enemyDied = (g, side) => g.players[side].enemyDiedTurn === g.turn; // did an enemy minion of `side` die this turn?
export const musicReady = (g, side, id) => (id === 'cnd_call_the_strings' ? enemyDied(g, side) : id === 'cnd_first_violin' ? g.players[side].echoes >= ECHO_VIOLIN : false); // the glow in hand

// ---------- hooks ----------
// a minion of `side` left the board dead (combat.js, sweepDeaths)
export function musicOnDeath(g, side) { const o = foe(side); g.players[o].enemyDiedTurn = g.turn; if (isConductor(g, o)) gainEchoes(g, o, 1); }
// Iron: every hit it takes turns into Armor (combat.js, dealDamage)
export function musicAfterHit(g, m) { const n = (g.cards[m.id] || {}).armorOnHit; if (n && !m.silenced) g.players[m.side].armor += n; }
// Locust Tenor: whoever falls to it in combat, on either side's turn, feeds it. a and b have just struck each other
export function musicAfterCombat(g, a, b) {
  for (const [m, prey] of [[a, b], [b, a]]) { const n = (g.cards[m.id] || {}).feast; if (!n || m.silenced || m.hp <= 0 || prey.hp > 0) continue; byItself(g, m, () => { m.atk += n; m.hp += n; m.maxHp += n; }); note(g, `${m.name} feeds: +${n}/+${n}.`); emit(g, 'feast', { uid: m.uid, side: m.side, n }); heal(g, R(m.side), 3, m.side); }
}
export const weaponSwings = (w) => (w ? (w.windfury ? 2 : 1) : 0); // a Flurry weapon strikes twice
export function weaponBonus(g, w, target) { // Twin Drumsticks: more against a shield wall
  const n = (g.cards[w.id] || {}).guardBreaker; if (!n) return 0;
  if (target.kind === 'hero') return g.players[target.side].armor > 0 ? n : 0; const f = findMinion(g, target.uid); return f && f.m.taunt ? n : 0;
}
export function musicAfterHeroAttack(g, side, weaponId, target) {
  const d = g.cards[weaponId] || {};
  if (d.venomStrike) { const f = target.kind === 'minion' ? findMinion(g, target.uid) : null; if (f && f.m.hp > 0) f.m.atk = lowerAtk(f.m.atk, d.venomStrike); if (target.kind === 'hero' || (f && f.m.hp > 0)) { emit(g, 'weaponfx', { side, id: weaponId }); dealDamage(g, target, d.venomStrike, side, {}); } }
  if (d.afterHeroWave) { emit(g, 'weaponfx', { side, id: weaponId }); for (const r of enemyCands(g, side)) dealDamage(g, r, d.afterHeroWave, side, {}); }
}

// ---------- one handler per card (`key` in cards.json) ----------
const MUSIC_EFFECTS = {
  rehearsal({ g, side, p, draw }) { draw(g, side); gainEchoes(g, side, 1); p.rehearsals++; if (p.rehearsals >= 2) heal(g, R(side), 4, side); },
  strings({ g, side }) { summonN(g, side, enemyDied(g, side) ? KNIGHT : INFANTRY, 2); },
  muted({ g, side, tm, buff }) {
    if (tm) { buff(tm.m, 2, 1); tm.m.stealth = true; }
    const r = pick(g, liveMinions(g, foe(side)).map(MR)); if (!r) return; const m = findMinion(g, r.uid).m, n = m.atk - lowerAtk(m.atk, 2); if (!n) return; // back at the end of the turn (musicTurnEnd)
    m.atk -= n; m.bloodlust = (m.bloodlust || 0) + n; emit(g, 'weaken', { ref: r, n });
  },
  seats({ g, side, tm, p }) {
    if (tm) { const m = tm.m; emit(g, 'exile', { uid: m.uid, side: tm.side }); g.players[tm.side].board = g.players[tm.side].board.filter((x) => x !== m); if (p.hand.length < MAX_HAND) { p.hand.push({ ...mk(g, m.id), costMod: -2, ...(m.golden && { golden: true }) }); note(g, `${m.name} returns to ${p.name}'s hand.`); } }
    summonN(g, side, MAGE, 1, tm ? tm.idx : undefined);
  },
  sharp_note({ g, side, target, sd, hit }) { const e = target.kind === 'hero' ? g.players[target.side] : (findMinion(g, target.uid) || {}).m, whole = !!e && e.hp >= e.maxHp; hit(target, (whole ? 4 : 3) + sd); if (whole) gainEchoes(g, side, 1); },
  staccato({ g, side, o, sd, hit }) { for (let k = 0; k < 4 && o.hp > 0; k++) { sweepDeaths(g); const t = pick(g, enemyCands(g, side)); if (t) hit(t, 2 + sd); } },
  pause({ g, side, sd, hit, enemyMin }) { const t = enemyMin().map(MR); t.forEach((r) => hit(r, 3 + sd)); t.forEach((r) => freezeRef(g, r)); gainEchoes(g, side, 2); },
  organist({ hit, enemyMin }) { enemyMin().forEach((m) => hit(MR(m), 2, { elem: 'fire' })); },
  first_violin({ p, self }) { if (self && p.echoes >= ECHO_VIOLIN) grantWindfury(self.m); },
  bellows({ g, side, p, draw }) { // the topmost Spell or minion comes up first
    for (let i = p.deck.length - 1; i >= 0; i--) if (['spell', 'minion'].includes(g.cards[p.deck[i].id].type)) { const [c] = p.deck.splice(i, 1); p.deck.push(c); const got = draw(g, side); if (got) got.costMod = (got.costMod || 0) - 2; return; }
  },
  choirmaster({ g, side, self, buff }) { summonN(g, side, KNIGHT, 2, self ? self.idx + 1 : undefined); liveMinions(g, side).filter((m) => !self || m.uid !== self.m.uid).forEach((m) => buff(m, 2, 2)); },
  symphony({ g, e, side, p, sd, hit, all }) { // e.raise, e.dmg: on the card
    const fallen = p.graveyard.map((id, i) => [id, i]).sort((a, b) => g.cards[b[0]].cost - g.cards[a[0]].cost || b[1] - a[1]).slice(0, e.raise);
    for (const [id] of fallen) if (p.board.length < MAX_BOARD) enterBoard(g, side, makeMinion(g, id, side));
    liveMinions(g, side).forEach((m) => { m.rush = true; }); all().forEach((r) => hit(r, e.dmg + sd));
  }
};
export function runMusic(ctx, draw) { // ctx: what effects.js hands every handler
  const { g, e, side, target, source } = ctx, run = MUSIC_EFFECTS[e.key]; if (!run) { UNSUPPORTED.add('music:' + e.key); return; }
  const self = source && source.kind === 'minion' ? findMinion(g, source.uid) : null, tm = target && target.kind === 'minion' ? findMinion(g, target.uid) : null;
  run({ ...ctx, draw, self, tm, all: () => enemyCands(g, side), buff: (m, a, h) => { m.atk += a; m.hp += h; m.maxHp += h; } });
}
export function musicTurnEnd(g) { for (const P of g.players) for (const m of P.board) if (m.bloodlust) { m.atk += m.bloodlust; m.bloodlust = 0; } } // "this turn"
// Hero Power: a Knight when an enemy minion died this turn (free) or for one soul, else an Infantry
export const MUSIC_POWERS = {
  downbeatPower({ g, side, p }) { const free = enemyDied(g, side), pay = !free && p.echoes > 0; if (pay) gainEchoes(g, side, -1); summonN(g, side, free || pay ? KNIGHT : INFANTRY, 1); }
};
export const powerBlocked = (g, side, pw) => g.players[side].burnout > 0 || !!pw.effect && pw.effect.kind === 'downbeatPower' && g.players[side].board.length >= MAX_BOARD; // no room: the Mana is not wasted
