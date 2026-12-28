// Plays matches with the JavaScript rules and writes down every action with a fingerprint of the whole state after it.
// play.gd plays the same matches with the GDScript rules: every fingerprint has to be the same.
//   node trace.mjs <out.json> <random games> <AI games> [seed]          node trace.mjs show <file> <game> <step>   prints that state
import fs from 'node:fs'; import crypto from 'node:crypto';
import * as E from '../../packages/game-engine/src/index.js'; import { CARDS, HEROES, QUESTS, LODESTAR_POOLS } from '../../packages/shared-data/src/index.js';
const SKIP = new Set(['cards', 'heroes', 'quests', 'lodestar', 'otherSpells', 'src']), num = (x) => (Number.isInteger(x) ? String(x) : x.toFixed(6));
export const canon = (v, top) => (v === null || v === undefined ? '~' : typeof v === 'number' ? num(v) : typeof v === 'boolean' ? (v ? 'T' : 'F') : typeof v === 'string' ? `"${v}"` : typeof v === 'function' ? `R${v.state()}` : Array.isArray(v) ? `[${v.map((x) => canon(x)).join(',')}]`
  : `{${Object.keys(v).filter((k) => v[k] !== null && v[k] !== undefined && !(top && SKIP.has(k))).sort((a, b) => (a < b ? -1 : 1)).map((k) => `${k}:${canon(v[k])}`).join(',')}}`);
const md5 = (s) => crypto.createHash('md5').update(s).digest('hex').slice(0, 12), SEL = Object.keys(HEROES).filter((k) => HEROES[k].selectable), BOSS = Object.keys(HEROES).filter((k) => HEROES[k].boss), POOL = Object.keys(CARDS).filter((k) => !CARDS[k].token && CARDS[k].type !== 'quest');
export function acts(g) {
  const s = g.active, p = g.players[s], out = [], each = (spec, a, magic = false) => { if (spec) for (const t of E.validTargets(g, s, spec, magic)) out.push([...a, t]); else out.push([...a, null]); };
  p.hand.forEach((c, k) => { if (E.canPlay(g, s, k)) each(E.needsTarget(g, s, k), ['play', k], g.cards[c.id].type === 'spell'); if (E.canForge(g, s, k)) out.push(['forge', k]); if (E.canRefine(g, s, k)) out.push(['refine', k]); });
  if (E.powerUsable(g, s)) each(E.heroPower(g, s).target, ['power'], true);
  for (const m of p.board) { if (m.isLocation) { if (m.durability > 0 && m.cooldown === 0) { const spec = E.locationTargetSpec(g, m); if (!spec || E.validTargets(g, s, spec).length) each(spec, ['loc', m.uid]); } } else if (E.minionCanAttack(g, m)) E.minionTargets(g, m).forEach((t) => out.push(['attack', { side: s, kind: 'minion', uid: m.uid }, t])); for (let k = 0; k < 3; k++) if (E.titanReady(g, m, k)) out.push(['titan', m.uid, k]); }
  if (E.canHeroAttack(g, s)) E.attackTargets(g, s).forEach((t) => out.push(['attack', { side: s, kind: 'hero' }, t])); return out;
}
export function act(g, a) { const s = g.active; switch (a[0]) { case 'mull': return E.mulligan(g, a[1], a[2]); case 'play': return E.playCard(g, s, a[1], a[2]); case 'power': return E.usePower(g, s, a[1]); case 'loc': return E.activateLocation(g, s, a[1], a[2]); case 'attack': return E.attack(g, s, a[1], a[2]); case 'titan': return E.useTitan(g, s, a[1], a[2]); case 'forge': return E.forgeCard(g, s, a[1]); case 'refine': return E.doRefine(g, s, a[1], false); case 'choose': return E.resolvePending(g, a[1]); case 'end': return E.endTurn(g); case 'ai': return E.aiStep(g, s); case 'smart': return E.smartTurn(g, s); case 'preview': return JSON.stringify(E.previewAction(g, s, a[1])).length; } }
function setup(o) { const g = E.createGame({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, ...o }); if (o.ai0) g.ai0 = true; return g; }
function match(o, mode, rnd, stop = Infinity) {
  const g = setup(o), steps = [], one = (a) => a[Math.floor(rnd() * a.length)]; let last = canon(g, true);
  const go = (a) => { g.events = []; act(g, a); last = canon(g, true); steps.push([a, md5(last)]); return steps.length > stop; };
  if (go(['mull', 0, [0, 2]])) return last; if (go(['mull', 1, [1]])) return last;
  for (let i = 0; i < (mode === 'ai' ? 700 : 260) && !g.over; i++) {
    if (g.pending) { const n = (g.pending.choices || g.pending.uids || [0]).length; if (go(['choose', Math.floor(rnd() * n)])) return last; continue; }
    if (mode === 'ai') { const h = g.logSeq + ':' + g.rng.state(); if (go(o.smart ? ['smart'] : ['ai'])) return last; if (!g.over && !g.pending && h === g.logSeq + ':' + g.rng.state()) if (go(['end'])) return last; continue; }
    const l = acts(g); if (go(l.length && rnd() < 0.86 ? one(l) : ['end'])) return last;
  }
  return stop === Infinity ? { o, steps, over: g.over, winner: g.winner } : last;
}
function games(nr, na, seed) { const rnd = E.createSeededRng(seed), one = (a) => a[Math.floor(rnd() * a.length)], deck = () => Array.from({ length: 30 }, () => one(POOL)), list = [];
  for (let i = 0; i < nr; i++) { const h1 = rnd() < 0.3 ? one(BOSS) : one(SEL); list.push([{ hero0: one(SEL), hero1: h1, seed: i + seed, first: i % 2, ...(rnd() < 0.7 ? { deck0: deck() } : {}), ...(rnd() < 0.6 && !HEROES[h1].boss ? { deck1: deck() } : {}) }, 'random', 1000 + i]); }
  for (let i = 0; i < na; i++) list.push([{ hero0: SEL[i % SEL.length], hero1: i % 4 === 3 ? one(BOSS) : SEL[(i * 5 + 3) % SEL.length], seed: i + seed, first: i % 2, ai0: true }, 'ai', 5000 + i]); return list; }
if (process.argv[2] === 'show') { const d = JSON.parse(fs.readFileSync(process.argv[3], 'utf8')), [o, mode, r] = d.list[+process.argv[4]]; process.stdout.write(match(o, mode, E.createSeededRng(r), +process.argv[5])); }
else { const [, , out, nr, na, seed = 1] = process.argv, list = games(+nr, +na, +seed), t = Date.now(), done = list.map(([o, mode, r]) => match(o, mode, E.createSeededRng(r)));
  fs.writeFileSync(out, JSON.stringify({ cards: CARDS, heroes: HEROES, quests: QUESTS, lodestar: LODESTAR_POOLS, list, games: done })); console.log(done.length, 'games', done.reduce((s, x) => s + x.steps.length, 0), 'steps', done.filter((x) => x.over).length, 'finished', Date.now() - t, 'ms'); }
