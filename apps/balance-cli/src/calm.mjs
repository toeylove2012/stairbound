// How hard is the opponent people meet (`calm` in ai.js)? He plays every Hero with the balanced deck against the strong bot; 50 % would be as hard as before.
//   node apps/balance-cli/src/calm.mjs [n = 4]     n matches of every Hero against every other
import { fork } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { CARDS, HEROES, DECKS, QUESTS, LODESTAR_POOLS } from '../../../packages/shared-data/src/index.js';
import { STARTER_CLASSES as C, buildRecommended } from '../../../packages/shared-data/src/starterDecks.js';
import * as E from '../../../packages/game-engine/src/index.js';
const list = (r) => Object.entries(r).flatMap(([id, n]) => Array(n).fill(id)), REC = buildRecommended(HEROES, DECKS);
if (process.send) {
  const N = +process.argv[2], part = +process.argv[3], strong = process.argv[4] === 'strong', r = {};
  C.forEach((k, i) => { if (i % 2 !== part) return; r[k] = [0, 0, 0, 0]; for (const o of C) if (o !== k) for (let n = 0; n < N; n++) {
    const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, hero0: o, hero1: k, deck0: list(REC[o].balanced), deck1: list(REC[k].balanced), seed: 1000 * n + i * 37 + C.indexOf(o), calm: !strong, first: n % 2 }); g.ai0 = true;
    let t = 0; for (; t < 140 && !g.over; t++) { const s = g.active, t0 = performance.now(); if (s) { E.aiTurn(g, 1); r[k][3] += performance.now() - t0; } else E.smartTurn(g, 0); g.events.length = 0; g.log.length = 0; if (!g.over && g.active === s) throw new Error('stalled ' + k); }
    if (g.over && g.winner !== null) { r[k][1]++; if (g.winner === 1) r[k][0]++; r[k][2] += t; }
  } });
  process.send(r, () => process.exit(0));
} else {
  const rs = await Promise.all(['0', '1'].map((p) => new Promise((ok) => fork(fileURLToPath(import.meta.url), [process.argv[2] || '4', p, process.argv[3] || '']).on('message', ok)))), all = Object.assign({}, ...rs); let w = 0, n = 0;
  for (const k of C) { const [a, b, t, ms] = all[k]; w += a; n += b; console.log(k.padEnd(16), (100 * a / b).toFixed(0).padStart(3), '%', (t / b).toFixed(1), 'turns', (ms / (t / 2)).toFixed(1), 'ms a turn'); }
  console.log(`all ${(100 * w / n).toFixed(1)} % of ${n}`);
}
