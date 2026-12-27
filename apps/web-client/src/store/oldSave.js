// Players of the earlier version keep their collection: that game is served from the same address and its save is read ONCE, turned into ours and
// never written to. Card, Hero and Overlord ids were renamed after what the cards are called now; oldIds.json maps the hash of an old id to the new one.
import ids from './oldIds.json';

const hash = (s) => { let x = 2166136261; for (let i = 0; i < s.length; i++) x = Math.imul(x ^ s.charCodeAt(i), 16777619) >>> 0; return x.toString(16).padStart(8, '0'); };
export const newId = (s) => ids[hash(s)] || s;
// every key and every value that is an id, wherever it stands; a name the player typed is left alone
export function renamed(o, key = '') {
  if (typeof o === 'string') return key === 'name' ? o : newId(o);
  if (Array.isArray(o)) return o.map((x) => renamed(x));
  if (!o || typeof o !== 'object') return o;
  return Object.fromEntries(Object.entries(o).map(([k, v]) => [newId(k), renamed(v, k)]));
}
export const fromOldSave = (o) => ({ ...renamed(o), schemaVersion: 3 });

const OLD = 'ro_duel_', KEPT = { lang: 'lang', mute_v2: 'mute', bgm_v2: 'bgm', speed_v2: 'speed' };
export function oldGame() { // the other game's save, turned into ours; null when there is none
  try { const o = JSON.parse(localStorage.getItem(`${OLD}store_v2`) || 'null'); return o && !Array.isArray(o) && o.schemaVersion === 2 ? fromOldSave(o) : null; } catch { return null; }
}
// language and sound, before anything reads them (main.js imports this file first)
try { if (localStorage.getItem('sb_save') === null) for (const [a, b] of Object.entries(KEPT)) { const v = localStorage.getItem(OLD + a); if (v !== null && localStorage.getItem(`sb_${b}`) === null) localStorage.setItem(`sb_${b}`, v); } } catch { /* no storage */ }
