// The training hall: a small laid table for every word of the game (lessons.json), played with the real rules. A place is written 'm0' (my first minion),
// 'e1' (the enemy's second one), 'me', 'foe'. An action: ['play', card in the hand, place], ['hit', who, whom], ['power', place], ['titan', who, skill],
// ['forge', card in the hand], ['pick', choice], ['end', [what the enemy does]], ['no', who, whom] (this blow is refused: that is the lesson), ['noplay', card, place].
import { createGame, endTurn } from './turns.js';
import { makeMinion, mk, sameRef, R, MR } from './state.js';
import { playCard, attack, usePower, useTitan, resolvePending, minionTargets, minionCanAttack } from './actions.js';
import { needsTarget, validTargets } from './queries.js';
import { forgeCard } from './forge.js';

export function lessonRef(g, w) {
  if (!w) return null;
  if (w === 'me') return R(0);
  if (w === 'foe') return R(1);
  const list = g.players[w.startsWith('m') ? 0 : 1].board, m = list['0123456'.indexOf(w.slice(1))]; return m ? MR(m) : null;
}
export function lessonGame(data, l) {
  const g = createGame({ cards: data.cards, heroes: data.heroes, quests: data.quests, lodestar: data.lodestar, hero0: l.me || 'swordsman', hero1: l.foe || 'magician', seed: l.seed || 7, first: 0 });
  g.human1 = false; g.pending = null; g.pendingQ = [];
  for (let s = 0; s < 2; s++) {
    const p = g.players[s], own = (s === 0 ? l.p : l.q) || {}, row = (s === 0 ? l.board : l.foes) || [], cards = (s === 0 ? l.hand : l.foeHand) || [], pile = (s === 0 ? l.deck : l.foeDeck) || [];
    p.board = []; p.hand = []; p.quest = null; p.maxMana = 5; p.mana = 5;
    for (const c of row) p.board.push(Object.assign(makeMinion(g, c[0], s), { sick: false }, c[1] || {}));
    for (const c of cards) p.hand.push(mk(g, c));
    const deck = []; for (let i = 0; i < 6; i++) deck.push(mk(g, 'sw_haunted_armor'));
    for (let i = pile.length - 1; i >= 0; i--) deck.push(mk(g, pile[i])); // the first one named is drawn first
    p.deck = deck; Object.assign(p, own); if (own.mana) p.maxMana = Math.min(10, own.mana);
  }
  g.events = []; return g;
}
export function lessonDo(g, side, a) {
  const k = a[0];
  if (k === 'play') return !!playCard(g, side, a[1], lessonRef(g, a[2]));
  if (k === 'hit') return !!attack(g, side, lessonRef(g, a[1]), lessonRef(g, a[2]));
  if (k === 'power') return !!usePower(g, side, lessonRef(g, a[1]));
  if (k === 'titan') return !!useTitan(g, side, lessonRef(g, a[1]).uid, a[2]);
  if (k === 'forge') return !!forgeCard(g, side, a[1]);
  if (k === 'pick') { if (!g.pending) return false; resolvePending(g, g.pending.type === 'discover' ? g.pending.choices[a[1]] : a[1]); return true; }
  if (k === 'end') { endTurn(g); return true; }
  if (k === 'no') { const m = g.players[side].board['0123456'.indexOf(a[1].slice(1))], to = lessonRef(g, a[2]); return !minionCanAttack(g, m) || !minionTargets(g, m).some((r) => sameRef(r, to)); }
  if (k === 'noplay') { const to = lessonRef(g, a[2]); return !validTargets(g, side, needsTarget(g, side, a[1]), true).some((r) => sameRef(r, to)); }
  return false;
}
