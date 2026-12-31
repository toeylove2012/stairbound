// Card effects: one handler per effect kind.
import { bleedMinion, dealDamage, heal, silenceMinion, enterBoard, summonN, lowerAtk, sweepDeaths } from './combat.js';
import { validTargets } from './queries.js';
import { trackQuest } from './quests.js';
import { predict, runClockwright } from './clockwright.js';
import { runKiln, KILN_POWERS } from './kiln.js';
import { runMusic, MUSIC_POWERS, weaponSwings } from './music.js';
import { MAX_MANA, MAX_HAND, MAX_BOARD, elementOf, emit, note, tally, withSource, dealtBy, isHuman, askPlayer, shuffle, pick, foe, mk, R, MR, tribeOf, makeMinion, findMinion, liveMinions, spellBonus, enemyCands, setFrozen, freezeRef, grantWindfury, gainCrowns, gainCoins } from './state.js';
import { draw } from './turns.js';

export const UNSUPPORTED = new Set();
export const DUEL_ROUNDS = 12; // two that cannot kill each other part after this many rounds
// the buff stays on this copy of the card: it is added when the card is played and lost if the card leaves the hand another way
function buffHandCard(c, type, atk, hp) {
  if (type === 'weapon') { c.bonusAtk = (c.bonusAtk || 0) + atk; c.bonusDur = (c.bonusDur || 0) + hp; } // the same fields the Weapon Forge uses
  else { c.atkBuff = (c.atkBuff || 0) + atk; c.hpBuff = (c.hpBuff || 0) + hp; }
}
// ---------- effects ----------
function addMods(g, e, side, p) {
  if (e.armor) p.armor += e.armor;
  if (e.crowns) gainCrowns(g, p, e.crowns);
  if (e.coins) gainCoins(g, p, e.coins);
  if (e.healSelf) heal(g, R(side), e.healSelf, side);
  if (e.addCard && p.hand.length < MAX_HAND) p.hand.push(mk(g, e.addCard));
  if (e.addRandomSpell && p.hand.length < MAX_HAND && g.otherSpells.length) p.hand.push(mk(g, pick(g, g.otherSpells)));
  if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  if (e.summonToken) enterBoard(g, side, makeMinion(g, e.summonToken, side));
}
function discoverPool(g, side, poolType) {
  if (poolType === 'lodestar') {
    const key = g.players[side].baseHeroId;
    return (g.lodestar[key] || g.lodestar.swordsman || []).filter((id) => g.cards[id]);
  }
  const out = [];
  for (const [id, c] of Object.entries(g.cards)) {
    if (c.token || c.type === 'quest' || c.isSecret) continue;
    if (poolType === 'minion' && c.type !== 'minion') continue;
    if (poolType === 'spell' && (c.type !== 'spell' || (c.effect && c.effect.kind === 'discover'))) continue;
    if (poolType !== 'minion' && poolType !== 'spell' && c.type !== 'minion' && c.type !== 'spell') continue;
    out.push(id);
  }
  return out;
}
// One handler per effect kind (the `kind` field in cards.json / heroes.json). To add an effect, add a handler here.
const EFFECTS = {
  buffTribe({ g, e, side, source, p }) {
    let n = 0;
    for (const m of p.board) {
      if (m.isLocation || m.hp <= 0 || (source && m.uid === source.uid)) continue;
      const tr = tribeOf(g.cards[m.id]);
      if (tr && e.tribes.includes(tr)) { m.atk += e.atk || 0; m.hp += e.hp || 0; m.maxHp += e.hp || 0; n++; }
    }
    if (n) { trackQuest(g, side, 'heal_or_buff'); trackQuest(g, side, 'attack_or_buff'); }
  },
  holdTribe({ g, e, target, p, elem, hit }) {
    if (!target) return;
    const holding = p.hand.some((c) => tribeOf(g.cards[c.id]) === e.tribe);
    if (holding) hit(target, e.amount);
    if (e.freeze) freezeRef(g, target); // an enemy hero can be Frozen too
  },
  discover({ g, e, side, p }) {
    const pool = shuffle(g, discoverPool(g, side, e.pool || 'minion').slice());
    const choices = pool.slice(0, 3);
    if (!choices.length) return;
    if (isHuman(g, side)) askPlayer(g, { type: 'discover', side, choices, title: e.title || 'Discover', ...(e.title ? {} : { titleTH: 'ค้นหา' }) });
    else if (p.hand.length < MAX_HAND) p.hand.push(mk(g, pick(g, choices)));
  },
  quickMinds({ g, e, side, p }) {
    p.spellDiscount += e.amount || 2; if (!e.noRefresh) p.powerUsed = false;
    if (e.draw) for (let i = 0; i < (e.draw === true ? 1 : e.draw); i++) draw(g, side);
  },
  disarmTrick({ g, e, side, p, o, sd, hit, enemyMin }) {
    const had = !!o.weapon;
    if (had) {
      const stolen = { ...o.weapon }; o.weapon = null; o.heroAttacks = 0;
      if (e.steal) { p.weapon = stolen; p.heroAttacks = p.heroAttacked ? 0 : weaponSwings(stolen); }
    }
    if (!had || e.alwaysDmg) {
      const mins = e.silenceFallback ? enemyMin().map(MR) : []; // "... and Silence a random enemy minion": prefers a minion
      const t = pick(g, mins.length ? mins : enemyCands(g, side));
      hit(t, (e.fallbackDmg || 3) + sd);
      if (!had && e.silenceFallback && t.kind === 'minion') silenceMinion(g, t);
    }
    if (e.draw) draw(g, side);
    if (e.crowns) gainCrowns(g, p, e.crowns);
    if (e.coins) gainCoins(g, p, e.coins);
  },
  allInPunch({ e, target, p, sd, elem, hit }) {
    if (!target) return;
    const spend = Math.min(e.maxSpend || 6, p.mana); p.mana -= spend;
    hit(target, (e.base || 4) + spend + sd); // Neutral, whatever the caster wears
  },
  reclaimGround({ g, e, side, p, o }) {
    o.board = o.board.filter((m) => !m.isLocation);
    p.board.forEach((m) => { if (!m.isLocation && m.hp > 0) m.shield = true; });
    if (e.armor) p.armor += e.armor;
    if (e.draw) draw(g, side);
  },
  acidVolley({ g, e, target, p, sd, elem, hit }) {
    if (!target) return;
    let bonus = 0;
    if (target.kind === 'minion') { const f = findMinion(g, target.uid); if (f) bonus = Math.min(5, Math.floor((f.m.maxHp || f.m.hp) / 2)); }
    else bonus = Math.min(5, Math.floor(((g.players[target.side].armor || 0) + 4) / 2));
    hit(target, (e.base || 3) + bonus + sd);
    if (e.crowns) gainCrowns(g, p, e.crowns);
  },
  shatterArmor({ e, side, target, o, sd, elem, hit }) { // no target: strip the enemy Hero's Armor, then hit the enemy Hero
    o.armor = 0;
    hit(R(foe(side)), (e.amount || 3) + sd);
  },
  sinkMire({ g, e, side, enemyMin }) {
    enemyMin().forEach((m) => { setFrozen(g, m); m.atk = lowerAtk(m.atk, e.atkDebuff || 1); });
    if (e.draw) draw(g, side);
  },
  fourVortex({ g, e, side, o, sd, hit }) { for (let k = 0; k < (e.hits || 4) + sd; k++) { if (o.hp <= 0) break; sweepDeaths(g); const t = pick(g, enemyCands(g, side)); if (t) hit(t, e.amount || 2); } sweepDeaths(g); const f = pick(g, enemyCands(g, side)); if (f) freezeRef(g, f); },
  looseString({ g, e, side, p, o, sd, hit }) {
    p.board.forEach((m) => { if (!m.isLocation && m.hp > 0) { m.atk += e.atk || 2; m.hp += e.hp || 1; m.maxHp += e.hp || 1; } });
    for (let k = 0; k < (e.hits || 3); k++) { if (o.hp <= 0) break; sweepDeaths(g); const t = pick(g, enemyCands(g, side)); if (t) hit(t, (e.hitAmt || 1) + sd); }
  },
  shelter({ g, e, side, p }) {
    p.board.forEach((m) => { if (!m.isLocation && m.hp > 0) { m.atk += e.atk || 1; m.hp += e.hp || 2; m.maxHp += e.hp || 2; m.shield = true; } });
    if (e.healHero) heal(g, R(side), e.healHero, side);
    if (e.armor) p.armor += e.armor;
  },
  noviceMiracle({ g, e, side, source, p }) {
    if (e.healHero) heal(g, R(side), e.healHero, side);
    if (e.armor) p.armor += e.armor;
    runEffect(g, { kind: 'castRandomSpell', times: 1 }, side, null, source, false, true);
  },
  driftSpirit({ g, e, side, p }) {
    if (e.healHero) heal(g, R(side), e.healHero, side);
    if (e.armor) p.armor += e.armor;
    const t = pick(g, liveMinions(g, side).filter((m) => !m.dodge)); if (t) t.dodge = true; // Drifting Spirit lets one attack miss
  },
  emptyRobe({ g, e, side, p }) { if (e.armor) p.armor += e.armor; enterBoard(g, side, makeMinion(g, 'tok_empty_robe', side)); if (e.draw) draw(g, side); },
  damage({ g, e, side, target, isCombo, p, sd, hit }) {
    if (!target) return;
    let amt = (target.kind === 'hero' && e.heroAmount ? e.heroAmount : e.amount) + sd; if (isCombo && e.comboBonus) amt += e.comboBonus;
    hit(target, amt); if (e.bleed) bleedMinion(g, target, e.bleed);
    if (e.freeze) freezeRef(g, target);
    if (e.silence && target.kind === 'minion') silenceMinion(g, target);
    if (e.atkDown && target.kind === 'minion') { const f = findMinion(g, target.uid); if (f) f.m.atk = lowerAtk(f.m.atk, e.atkDown); }
    if (e.selfDmg) { const hp0 = p.hp; p.hp = Math.max(1, p.hp - e.selfDmg); if (hp0 > p.hp) emit(g, 'dmg', { ref: R(side), amt: hp0 - p.hp, hp0, armor0: p.armor, hp: p.hp, armor: p.armor }); if (hp0 > p.hp) tally(g, R(side), p.hp - hp0); } // Final Strike burns the user's own life, never the last point
    addMods(g, e, side, p);
  },
  // Death Duel: this minion takes `steal` Attack and Health from an enemy minion for good, then the two trade blows until one falls. Nobody
  // else can step in: no Taunt, no neighbours, no Dodge or Parry (nobody is caught off guard); Ward, Poisonous and elements count.
  deathDuel({ g, e, side, target, source }) {
    const a = source && findMinion(g, source.uid), b = target && target.kind === 'minion' && findMinion(g, target.uid); if (!a || !b || a.m.hp <= 0 || b.m.hp <= 0) return;
    const A = a.m, B = b.m, n = e.steal || 1; emit(g, 'duel', { a: MR(A), b: MR(B), steal: n, was: [[A.atk, A.hp], [B.atk, B.hp]] });
    B.atk = Math.max(0, B.atk - n); B.hp -= n; B.maxHp = Math.max(1, B.maxHp - n); A.atk += n; A.hp += n; A.maxHp += n;
    for (let i = 0; i < DUEL_ROUNDS && A.hp > 0 && B.hp > 0 && (A.atk > 0 || B.atk > 0); i++) {
      const x = A.atk, y = B.atk, blow = (from, to, amt, s) => { if (amt > 0) dealDamage(g, MR(to), amt, s, { poison: from.poison, elem: elementOf(g.cards[from.id]), lifesteal: from.lifesteal }); };
      emit(g, 'duelround', { n: i }); blow(A, B, x, side); blow(B, A, y, foe(side)); if (!x && !y) break;
    }
    emit(g, 'duelend', { a: MR(A), b: MR(B), aLives: A.hp > 0, bLives: B.hp > 0 });
  },
  damageAndHeal({ g, e, side, target, sd, hit }) {
    if (!target) return;
    hit(target, e.amount + sd);
    heal(g, R(side), e.heal || e.healHero || e.amount, side);
  },
  damageAndSummon({ g, e, side, target, sd, hit }) {
    if (target) hit(target, e.amount + sd);
    if (e.token) enterBoard(g, side, makeMinion(g, e.token, side));
  },
  damageAndMulti({ g, e, side, target, o, sd, hit }) {
    if (target) hit(target, e.amount + sd);
    for (let h = 0; h < e.hits; h++) { if (g.over || o.hp <= 0) break; sweepDeaths(g); const t = pick(g, enemyCands(g, side)); if (t) hit(t, (e.hitAmt || e.amount) + sd); }
  },
  randomMulti({ g, e, side, p, o, sd, hit }) {
    const hits = e.hits + (sd > 0 && e.hits > 0 ? sd : 0);
    for (let h = 0; h < hits; h++) { if (g.over || o.hp <= 0) break; const t = pick(g, enemyCands(g, side)); if (t) hit(t, e.amount); }
    if (e.coins) gainCoins(g, p, e.coins);
  },
  heal({ g, e, side, target, p }) {
    const tg = e.selfHero ? R(side) : target; if (!tg) return;
    heal(g, tg, e.amount, side);
    if (e.armor) p.armor += e.armor;
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  gainArmor({ g, e, side, p, hit, enemyMin }) {
    p.armor += e.amount;
    if (e.armor) p.armor += e.armor;
    if (e.aoe) enemyMin().forEach((m) => hit(MR(m), e.aoe));
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  silence({ g, e, side, target }) { if (!target || target.kind !== 'minion') return; silenceMinion(g, target); if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side); },
  castRandomSpell({ g, e, side, source, p }) {
    const safe = g.otherSpells.filter((id) => {
      const d = g.cards[id]; if (!d || d.isSecret || !d.effect) return false;
      if (d.effect.kind === 'resurrect' && (!p.graveyard.length || p.board.length >= MAX_BOARD)) return false;
      if (d.effect.kind === 'copyFriendly' && p.board.length >= MAX_BOARD) return false;
      return true;
    });
    for (let i = 0; i < (e.times || 1) && safe.length; i++) {
      if (g.over) break;
      const d = g.cards[pick(g, safe)]; let tg = null;
      if (d.target) {
        const vt = validTargets(g, side, d.target, true); if (!vt.length) continue;
        const eo = vt.filter((r) => r.side === foe(side));
        tg = pick(g, d.effect.kind === 'damage' && eo.length ? eo : vt);
      }
      emit(g, 'cast', { side, id: d.id, from: source && source.kind ? source : R(side), target: tg }); // which spell it became: both players see it (never a Secret, see above)
      withSource(g, d.name, () => runEffect(g, d.effect, side, tg, source, false, true));
    }
  },
  noviceLuck({ g, side, source, p }) {
    if (p.board.length < MAX_BOARD && g.rng() < 0.55) summonN(g, side, 'tok_mossling', 1);
    else runEffect(g, { kind: 'addRandomClassSpell', n: 1 }, side, null, source);
  },
  addRandomClassSpell({ g, e, p }) { for (let i = 0; i < (e.n || 1); i++) { if (p.hand.length >= MAX_HAND) break; const id = pick(g, g.otherSpells); if (id) p.hand.push(mk(g, id)); } },
  addCard({ g, e, p }) { if (p.hand.length < MAX_HAND) p.hand.push(mk(g, e.card)); },
  comboSelfBuff({ g, e, source, isCombo }) { if (isCombo && source) { const f = findMinion(g, source.uid); if (f) { f.m.atk += e.atk; f.m.hp += e.hp; f.m.maxHp += e.hp; } } },
  buff({ g, e, side, target, isCombo, p }) {
    if (!target) return;
    const f = findMinion(g, target.uid); if (!f) return;
    const a = (e.atk || 0) + (isCombo && e.comboAtk ? e.comboAtk : 0), h = (e.hp || 0) + (isCombo && e.comboHp ? e.comboHp : 0), m = f.m;
    m.atk += a; m.hp += h; m.maxHp += h;
    if (e.grantTaunt) m.taunt = true; if (e.grantShield) m.shield = true; if (e.grantThorns) m.thorns = (m.thorns || 0) + e.grantThorns;
    if (e.grantPoison) m.poison = true; if (e.grantSpellDmg) m.spellDmg = (m.spellDmg || 0) + e.grantSpellDmg; if (e.grantStealth) m.stealth = true; if (e.grantReborn) m.reborn = true; if (e.grantDodge) m.dodge = true;
    if ((e.grantWindfury && isCombo) || e.grantWindfuryAlways) grantWindfury(m);
    if (e.armor) p.armor += e.armor;
    if (e.buffWeapon && p.weapon) { p.weapon.atk += e.buffWeapon; p.weapon.durability += e.buffWeapon; p.weapon.maxDurability = (p.weapon.maxDurability || p.weapon.durability) + e.buffWeapon; }
    if (e.crowns) gainCrowns(g, p, e.crowns); if (e.coins) gainCoins(g, p, e.coins);
    if (f.side === side) { trackQuest(g, side, 'heal_or_buff'); trackQuest(g, side, 'attack_or_buff'); }
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  buffAll({ g, e, side, p }) {
    let n = 0;
    p.board.forEach((m) => { if (m.isLocation || m.hp <= 0) return; m.atk += e.atk || 0; m.hp += e.hp || 0; m.maxHp += e.hp || 0; n++; });
    if (n) { trackQuest(g, side, 'heal_or_buff'); trackQuest(g, side, 'attack_or_buff'); }
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  // the classic hand buffs. { kind: 'buffHand', atk, hp, type = 'minion' | 'weapon', tribe?, n? = that many at random (default: all) }
  buffHand({ g, e, side, p }) {
    const type = e.type || 'minion';
    let list = p.hand.filter((c) => { const d = g.cards[c.id]; return d && d.type === type && (!e.tribe || tribeOf(d) === e.tribe); });
    if (e.n > 0 && e.n < list.length) list = shuffle(g, list.slice()).slice(0, e.n);
    for (const c of list) buffHandCard(c, type, e.atk || 0, e.hp || 0);
    if (!list.length) return;
    note(g, `${p.name} gives ${list.length} card(s) in hand +${e.atk || 0}/+${e.hp || 0}.`);
    // the enemy only learns how many cards were buffed, not which
    emit(g, 'handbuff', { side, n: list.length, atk: e.atk || 0, hp: e.hp || 0, uids: side === 0 || g.human1 ? list.map((c) => c.uid) : [] });
  },
  draw({ g, e, side, p }) {
    if (e.nextSpell) p.burntDiscount = Math.max(p.burntDiscount, e.nextSpell); // Suffragium: the next cast is shorter
    for (let i = 0; i < (e.n || 1); i++) draw(g, side);
    if (e.armor) p.armor += e.armor;
    if (e.healHero) heal(g, R(side), e.healHero, side);
  },
  summon({ g, e, side, at, p, hit, enemyMin }) {
    if (e.healHero) heal(g, R(side), e.healHero, side);
    if (e.armor) p.armor += e.armor;
    summonN(g, side, e.token, e.n || 1, at);
    if (e.aoe) enemyMin().forEach((m) => hit(MR(m), e.aoe));
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  aoe({ g, e, side, isCombo, p, sd, hit, enemyMin }) {
    const amt = e.amount + sd + (isCombo && e.comboBonus ? e.comboBonus : 0);
    const tg = enemyMin();
    if (e.silenceAll) tg.forEach((m) => silenceMinion(g, MR(m)));
    tg.forEach((m) => hit(MR(m), e.vs && e.vs.tribes.includes(tribeOf(g.cards[m.id])) ? e.vs.amount + sd : amt));
    if (e.freeze) tg.forEach((m) => freezeRef(g, MR(m)));
    if (e.healHero) heal(g, R(side), e.healHero, side);
    if (e.armor) p.armor += e.armor;
    if (e.crowns) gainCrowns(g, p, e.crowns); if (e.coins) gainCoins(g, p, e.coins);
    if (e.summonToken) enterBoard(g, side, makeMinion(g, e.summonToken, side));
    if (e.addCard && p.hand.length < MAX_HAND) p.hand.push(mk(g, e.addCard));
    if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side);
  },
  aoeAll({ e, side, sd, hit, enemyMin }) { const amt = e.amount + sd; [...enemyMin().map(MR), R(foe(side))].forEach((r) => hit(r, amt)); },
  randomEnemyDamage({ g, e, side, hit }) { const t = pick(g, enemyCands(g, side)); if (t) hit(t, e.amount); },
  freezeAttackerAndArmor({ g, e, target, p }) {
    p.armor += e.armor || 3;
    if (target) freezeRef(g, target);
  },
  resurrect({ g, e, side, p }) {
    if (!p.graveyard.length) return;
    for (let i = 0; i < e.n; i++) { if (p.board.length >= MAX_BOARD) break; enterBoard(g, side, makeMinion(g, pick(g, p.graveyard), side)); }
  },
  steal({ g, e, p, o }) {
    for (let i = 0; i < e.n; i++) { if (!o.deck.length || p.hand.length >= MAX_HAND) break; p.hand.push(mk(g, pick(g, o.deck).id)); }
  },
  copyFriendly({ g, e, side, target, p }) {
    if (!target || target.kind !== 'minion' || p.board.length >= MAX_BOARD) return;
    const f = findMinion(g, target.uid); if (!f) return;
    for (let i = 0; i < (e.n || 1) && p.board.length < MAX_BOARD; i++) enterBoard(g, side, { ...f.m, uid: g.uid++, side, sick: true, attacks: f.m.windfury ? 2 : 1, attackedTurn: 0 });
  },
  freezeEnemy({ g, e, sd, elem, hit, enemyMin }) {
    if (e.all) { enemyMin().forEach((m) => { if (e.amount) hit(MR(m), e.amount + sd, { freeze: true }); setFrozen(g, m); }); return; }
    const t = pick(g, enemyMin().filter((m) => !m.frozen)); if (t) setFrozen(g, t);
  },
  gainCrowns({ g, e, side, p }) { gainCrowns(g, p, e.n); if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side); },
  gainManaAndCrowns({ g, e, p }) { p.mana = Math.min(MAX_MANA, p.mana + e.n); gainCrowns(g, p, (e.crowns || 0)); },
  spendCrownsDmg({ e, target, p, sd, hit }) { if (!target) return; const sp = Math.min(p.crowns, e.maxSpend); p.crowns -= sp; hit(target, e.base + sp * e.perCrown + sd); },
  spendCrownsBuff({ g, e, side, target, p }) {
    if (!target) return; const f = findMinion(g, target.uid); if (!f) return;
    let a = e.baseAtk, h = e.baseHp; if (p.crowns >= e.costCrowns) { p.crowns -= e.costCrowns; a += e.bonusAtk; h += e.bonusHp; }
    f.m.atk += a; f.m.hp += h; f.m.maxHp += h;
    if (f.side === side) { trackQuest(g, side, 'heal_or_buff'); trackQuest(g, side, 'attack_or_buff'); }
  },
  spendCrownsAoE({ e, p, sd, hit, enemyMin }) { let amt = e.base; if (p.crowns >= e.costCrowns) { p.crowns -= e.costCrowns; amt += e.bonus; } enemyMin().forEach((m) => hit(MR(m), amt + sd)); },
  gainCoins({ g, e, side, p }) { gainCoins(g, p, e.n); if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side); },
  spendCoinsMulti({ g, e, side, p, o, sd, hit }) {
    const sp = p.coins; p.coins = 0; const hits = e.minHits + sp * (e.perCoin || 1) + sd;
    for (let h = 0; h < hits; h++) { if (g.over || o.hp <= 0) break; const t = pick(g, enemyCands(g, side)); if (t) hit(t, e.dmg); }
  },
  spendCoinsAoE({ e, p, sd, hit, enemyMin }) { const sp = Math.min(p.coins, e.maxSpend); p.coins -= sp; const amt = e.base + sp * e.perCoin + sd; enemyMin().forEach((m) => hit(MR(m), amt)); },
  spendCoinsBuff({ g, e, side, p }) { const sp = Math.min(p.coins, e.maxSpend); p.coins -= sp; if (sp) runEffect(g, { kind: 'buffAll', atk: sp * e.perCoin, hp: 0 }, side, null, null, false, false); if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side); },
  judged({ g, e, side, target }) { const f = target && findMinion(g, target.uid); if (f) { f.m.judged = true; emit(g, 'judged', { uid: f.m.uid, side: f.side }); } if (e.draw) for (let i = 0; i < e.draw; i++) draw(g, side); },
  spendCoinsDmg({ e, target, p, sd, hit }) { if (!target) return; let amt = e.base + sd; if (p.coins >= e.costCoins) { p.coins -= e.costCoins; amt += e.bonus; } hit(target, amt); },
  locCathedral({ g, side, target }) {
    if (!target) return;
    if (target.kind === 'hero') heal(g, target, 3, side);
    else { const f = findMinion(g, target.uid); if (f) { f.m.atk += 1; f.m.maxHp += 1; f.m.hp += 1; heal(g, target, 3, side); } }
  },
  locWoods({ g, side, p }) {
    enterBoard(g, side, makeMinion(g, 'tok_steel_falcon', side));
    p.board.forEach((m) => { if (!m.isLocation && m.hp > 0) m.atk += 1; });
  },
  locRuins({ g, side, p, elem, hit }) {
    gainCrowns(g, p, 2); gainCoins(g, p, 2);
    const t = pick(g, enemyCands(g, side)); if (t) hit(t, 2);
  },
  kiln(ctx) { runKiln(ctx); }, ...KILN_POWERS, music(ctx) { runMusic(ctx, draw); }, ...MUSIC_POWERS,
  clock({ g, e, side, target, source, isSpell, sd, elem }) { runClockwright(g, e, side, target, source, isSpell, elem, sd); },
  rewindPower({ g, side }) { const P = g.players[side]; predict(g, side, 2, { kind: 'remember', drawInstead: !!P.minionDiedSinceLastTurn }); },
};
export function runEffect(g, e, side, target, source, isCombo, isSpell, at) {
  if (!e || g.over) return;
  const p = g.players[side], o = g.players[foe(side)];
  const sd = (isSpell || e.isSpell) ? spellBonus(g, side) : 0;
  const elem = e.elem || null; // only what the card says ("2 Fire dmg"): the sign of the minion itself counts in a fight, never for its Arrival (the owner, 30 Dec 2026)
  const hit = (ref, amt, op = {}) => dealDamage(g, ref, amt, side, { elem, ...op });
  const enemyMin = () => liveMinions(g, foe(side));
  const run = EFFECTS[e.kind];
  const from = g.events.length;
  if (run) run({ g, e, side, target, source, isCombo, isSpell, at, p, o, sd, elem, hit, enemyMin });
  else { UNSUPPORTED.add(e.kind); note(g, `(effect "${e.kind}" not ported)`); }
  if (source && source.uid && !isSpell && !e.isSpell) dealtBy(g, source, from);
}
