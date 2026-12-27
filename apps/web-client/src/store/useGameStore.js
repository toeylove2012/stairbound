// The one save of the game (schema 3; schema 2 is the earlier version, see oldSave.js)
import { fromOldSave, oldGame } from './oldSave.js';
const STORE_KEY = 'sb_save';

export const newSave = () => ({ schemaVersion: 3, gold: 300, dust: 0, packs: 2, winsTowardBonus: 0, dailyWinGold: 0, pityEpic: 0, pityLeg: 0, firstLegDone: false, packsOpened: 0, collection: {}, overlordKills: {}, etCleared: {}, decks: {}, stats: {} });

// What is kept beside the save. PREV: the save as it was when the day's first change was made. BAD: the text of a save that could not be read,
// untouched, so it can still be sent to somebody who can. NOTE: what happened to it, until the player has been told (takeSaveNote).
const PREV = 'sb_save_prev', BAD = 'sb_save_bad', NOTE = 'sb_save_note';
const get = (k) => { try { return localStorage.getItem(k); } catch { return null; } };
const put = (k, v) => { try { localStorage.setItem(k, v); return true; } catch { return false; } };
const drop = (k) => { try { localStorage.removeItem(k); } catch { /* nothing to remove */ } };
const parse = (raw) => { try { const o = JSON.parse(raw || 'null'); return o && !Array.isArray(o) && o.schemaVersion === 3 ? o : null; } catch { return null; } };

export function loadUnifiedStore() {
  const raw = get(STORE_KEY), ok = parse(raw); if (ok) return ok;
  if (raw === null) { const first = oldGame() || newSave(); saveUnifiedStore(first); return first; } // a new player, or one who comes from the earlier version
  // cut off, broken, or written by a newer version: never written over before it is safe under another name
  const back = parse(get(PREV)), state = back || newSave();
  if (!put(BAD, raw)) { drop(PREV); if (!put(BAD, raw)) { drop(STORE_KEY); if (!put(BAD, raw)) put(STORE_KEY, raw); } } // no room for both: the broken one moves
  put(NOTE, JSON.stringify({ how: back ? 'restored' : 'new', at: (back && back.savedAt) || 0 }));
  saveUnifiedStore(state); return state;
}
// { how: 'restored' | 'new', at, code } once, after a save could not be read
export function takeSaveNote() { const n = get(NOTE); if (!n) return null; drop(NOTE); try { return { ...JSON.parse(n), code: get(BAD) || '' }; } catch { return null; } }

let onFail = null; export const onSaveFailed = (f) => { onFail = f; };
const dayOf = (t) => { const d = new Date(t || 0); return `${d.getFullYear()}-${d.getMonth()}-${d.getDate()}`; };
// rev / savedAt: which copy is newer, for a later cloud save. false: it could not be written (the player is told)
export function saveUnifiedStore(state) {
  const old = get(STORE_KEY), was = parse(old), now = Date.now();
  if (was && (dayOf(was.savedAt) !== dayOf(now) || get(PREV) === null)) put(PREV, old); // the last state of the day before (on the first day: the first one)
  state.rev = (state.rev || 0) + 1; state.savedAt = now; const text = JSON.stringify(state);
  if (put(STORE_KEY, text)) return true;
  drop(PREV); if (put(STORE_KEY, text)) return true; // the copy gives its room to the real save
  if (onFail) onFail(); return false;
}

export function exportSaveCode(state) {
  return btoa(unescape(encodeURIComponent(JSON.stringify(state))));
}

export function importSaveCode(code) {
  const parsed = JSON.parse(decodeURIComponent(escape(atob(code.trim()))));
  if (!parsed || Array.isArray(parsed) || ![2, 3].includes(parsed.schemaVersion)) throw new Error('Invalid Save Code');
  const save = parsed.schemaVersion === 2 ? fromOldSave(parsed) : parsed;
  if (!saveUnifiedStore(save)) throw new Error('No room for the save');
  return save;
}
