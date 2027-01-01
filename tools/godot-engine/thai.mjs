// The Thai the web game makes on the fly (thCardText), written out for the Godot client: { cards: { id: text }, powers: { hero: text }, tribes, log: [[pattern, replacement]], logEnd }
import { setLangRaw, thCardText, TRIBE_TH } from '../../apps/web-client/src/classic/i18n_data.js';
import fs from 'node:fs';
import { LOGR, LOG_END } from '../../apps/web-client/src/classic/i18n.js';
import { buildJobCards } from '../../packages/game-engine/src/index.js';
import { CARDS, HEROES, QUESTS } from '../../packages/shared-data/src/index.js';
import { cardKeywords, kwOf } from '../../apps/web-client/src/classic/keywords.js';
import { keepWords, TERMS } from '../../apps/web-client/src/classic/cardText.js';
setLangRaw('th');
const cut = (t) => keepWords(t).replace(/<wbr>/g, '\u200b').replace(/<\/?nobr>/g, ''); // a line may end at a space or at a U+200B, never inside a word (A.wrap)
const ends = (t) => t.replace(/(?<!และ|แล้ว|,|:|:<\/b>|\)) (?=(?:จั่วการ์ด|จั่ว \d|รับเกราะ|รับ<b>(?!พุ่ง|ยั่ว|โล่)|ถ้า|เวทใบถัดไป))/g, '\u2002'); // the cards written by hand have no marks between sentences
const rows = (t0) => ((t) => t.replace(/(\S)[ \u2002](<b>[^<>:]{2,24}<\/b>:)/g, '$1<br>$2').replace(/(<b>[^<>:]{2,24}<\/b>)[ \u2002](?=<b>[^<>:]{2,24}<\/b>(?!:))/g, '$1, ').replace(/(\S)[ \u2002](<b>[^<>:]{2,24}:<\/b>)/g, '$1<br>$2') // "Combo:" begins a line of its own, keywords stand apart
  .replace(/\u2002/g, t.replace(/<[^>]+>/g, '').length < 80 ? '<br>' : ' ') // so does a new sentence, if there is room
  .replace(/(\d(?:<\/b>)?) (?=แทน|(?:<b>)?(?:Crowns|Coins?)\b)/g, '$1\u00a0').replace(/([ก-๙a-z]) (?=\d+\/\d+)/g, '$1\u00a0').replace(/(เกราะ|โจมตี|พลังเวท|ดาเมจ[ก-๙]*) (?=(?:<b>)?\+?\d)/g, '$1\u00a0'))(ends(t0)); // a number stays with its word
const th = (o) => cut(rows(o.textTH || (o.text ? thCardText(o.text) : '')));
const log = LOGR.flatMap(([rx, to]) => {
  if (typeof to === 'string') return [[rx.source, to]];
  if (/ plays /.test(rx.source)) return [['^(.+) plays (.+?) \\(targeted\\) \\(COMBO!\\)\\.$', '$1 เล่น $2 (เลือกเป้า) (คอมโบ!)'], ['^(.+) plays (.+?) \\(targeted\\)\\.$', '$1 เล่น $2 (เลือกเป้า)'], ['^(.+) plays (.+?) \\(COMBO!\\)\\.$', '$1 เล่น $2 (คอมโบ!)'], ['^(.+) plays (.+?)\\.$', '$1 เล่น $2']];
  if (/NEW QUEST/.test(rx.source)) return [[rx.source, 'เควสต์ใหม่: $1']];
  throw new Error('no plain form for ' + rx.source);
});
// which definitions belong beside a card; what a minion can also be given in a match comes with them
const jobs = buildJobCards(HEROES, QUESTS), kws = {}; for (const [k, c] of [...Object.entries(CARDS), ...Object.entries(jobs), ...Object.entries(HEROES).flatMap(([h, d]) => ['power', 'phase2Power', 'domainPower'].filter((p) => d[p]).map((p) => [d[p].name, d[p]]))]) { const l = cardKeywords(c); if (l.length) kws[k] = l; }
const KEYS = new Set([...Object.values(kws).flat(), 'taunt', 'shield', 'charge', 'rush', 'lifesteal', 'cleave', 'poison', 'stealth', 'windfury', 'reborn', 'elusive', 'dodge', 'parry', 'deflect', 'frozen', 'bleed', 'thorns', 'block', 'spellDmg']);
const read = (f) => JSON.parse(fs.readFileSync(new URL(f, import.meta.url), 'utf8')), two = (t) => [t[0], cut(t[1])], laid = (ls) => ls.map((l) => ({ ...l, ...(l.say ? { say: two(l.say) } : {}), end: two(l.end), steps: l.steps.map((s) => ({ ...s, t: two(s.t) })) }));
const TALE = read('./tale.json');
console.log(JSON.stringify({
  cards: Object.fromEntries(Object.entries(CARDS).filter(([, c]) => c.text).map(([k, c]) => [k, th(c)])),
  powers: Object.fromEntries(Object.entries(HEROES).flatMap(([k, h]) => ['power', 'phase2Power', 'domainPower'].filter((p) => h[p] && h[p].text).map((p) => [`${k}.${p}`, th(h[p])]))),
  jobs: Object.fromEntries(Object.entries(jobs).filter(([, c]) => HEROES[c.heroKey] && HEROES[c.heroKey].power).map(([k, c]) => { const p = HEROES[c.heroKey].power, n = `<b>${p.name}:</b><br>`; return [k, [n + p.text, n + th(p)]]; })), // what the new Hero Power does, not only its name
  quests: Object.fromEntries(Object.entries(QUESTS).map(([k, q]) => [k, cut(q.descTH || thCardText(q.desc || ''))])),
  bosses: Object.fromEntries(Object.entries(HEROES).filter(([, h]) => h.p2DescTH).map(([k, h]) => [k, cut(h.p2DescTH)])),
  kw: Object.fromEntries([...KEYS].map((k) => [k, [...kwOf(k, false), kwOf(k, true)[0], cut(kwOf(k, true)[1])]])), kws,
  lessons: laid(read('./lessons.json')), // the training hall
  tale: { ...TALE, cards: Object.fromEntries(Object.entries(TALE.cards).map(([k, c]) => [k, c.text ? { ...c, textTH: th(c) } : c])), intro: TALE.intro.map(two), last: two(TALE.last), bosses: Object.fromEntries(Object.entries(TALE.bosses).map(([k, v]) => [k, v.map(two)])), scenes: laid(TALE.scenes) }, // the first chapter of the story (tale.gd)
  terms: TERMS, tribes: TRIBE_TH, log, logEnd: LOG_END.map(([rx, to]) => [rx.source, to]),
}));
