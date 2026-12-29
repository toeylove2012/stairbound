// The forge. A card is dragged onto the deck, FORGE_COST Mana are paid, a hammer falls on it and it is its stronger self from then on (`forge` on the card
// names that card). Once, never by chance. (Until 29 Dec 2026 weapons were refined +1 to +10 with odds; the owner: "just a forge".)
import { emit, note } from './state.js';

export const FORGE_COST = 2;
export const canForge = (g, side, i) => { const p = g.players[side], c = p.hand[i], d = c && g.cards[c.id]; return !!d && !!g.cards[d.forge] && p.mana >= FORGE_COST && !g.over && !g.pending && g.active === side; };
export function forgeCard(g, side, i) {
  if (!canForge(g, side, i)) return false;
  const p = g.players[side], c = p.hand[i], was = c.id, secret = side === 1 && !g.human1; p.mana -= FORGE_COST; c.id = g.cards[was].forge;
  note(g, secret ? `${p.name} forges a card.` : `${p.name} forges ${g.cards[was].name}.`); emit(g, 'forged', { side, ...(secret ? {} : { uid: c.uid, was, id: c.id }) }); return true; // the enemy's hand stays secret
}
