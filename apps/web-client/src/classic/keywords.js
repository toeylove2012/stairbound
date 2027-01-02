// Keyword names and definitions, one place. Cards print only the NAME; the definition is shown when the card is hovered, held
// (hand / board / History) or opened (Inspect). A new keyword needs: an entry here (EN + TH) and a line in TEXT_KW.
import { isTH } from './i18n.js';
import { TH_KEYWORDS } from './i18n_data.js';
import { signImg } from './symbols.js';

const KW_EN = {
  taunt: ['Taunt', 'Enemies must attack this minion first.'], shield: ['Ward', 'Ignores the first damage taken.'],
  charge: ['Charge', 'Can attack at once, Heroes too.'], battlecry: ['Arrival', 'Happens when played from your hand.'],
  deathrattle: ['Last Breath', 'Happens when this minion dies.'], quest: ['Job Quest', 'Complete it to change your job.'],
  cleave: ['Cleave', 'Also hits the minions next to its target.'], thorns: ['Thorns', 'Whoever attacks it takes X more damage.'], block: ['Block', 'The first attack on it each turn deals X less.'],
  dodge: ['Dodge', 'The first attack on it misses: neither is hurt (once).'], parry: ['Parry', 'Stops the first attack on it and deals that damage back (once).'],
  deflect: ['Deflect', 'Stops the first enemy Spell or Hero Power aimed at it (once).'],
  bleed: ['Bleed', 'Takes X damage every 2 turns, twice. Healing stops it.'],
  poison: ['Poisonous', 'Kills any minion it damages.'], stealth: ['Stealth', 'Enemies cannot target it until it attacks.'],
  windfury: ['Flurry', 'Can attack twice each turn.'], combo: ['Combo', 'Stronger if you played another card this turn.'],
  spellDmg: ['Spell Damage', 'Your Spells deal that much more damage.'], spellGrow: ['Spell Growth', 'Gains +1/+1 whenever you cast a Spell.'],
  frozen: ['Frozen', 'Misses its next attack.'], secret: ['Secret Trap', 'Hidden until an enemy triggers it.'],
  location: ['Location', 'Use it for free, then it rests 1 turn. Works as often as its Durability. Cannot be attacked.'],
  rush: ['Rush', 'Can attack at once, but only minions.'], lifesteal: ['Lifesteal', 'Its damage also heals your Hero.'],
  weapon: ['Weapon', 'Your Hero attacks with it. Each hit costs 1 Durability.'], discover: ['Find', 'Choose 1 of 3 cards for your hand.'],
  forgeUp: ['Forge', 'Drag it onto your deck and pay 2 Mana to make it stronger (once).'],
  memory: ['Memory', 'The Clockwright\'s points (0–5): 1 when your minion dies (once a turn). With X of them the card does more and spends X.'],
  predict: ['Predict', 'Look at the top X cards of your deck. Put 1 on top, the rest at the bottom.'],
  contract: ['Contract', 'You pay this price first. The card is stronger for it.']
};
Object.assign(KW_EN, { silence: ['Silence', 'Removes text, buffs and keywords from a minion.'], freeze: ['Freeze', 'The target misses its next attack.'],
  hero: ['Job Card', 'Play it to change your job and get a new Hero Power.'],
  titan: ['Colossus', 'Has 3 skills, one each turn (free). Attacks only after all 3 are used.'],
  crowns: ['Crowns', 'Lantern Trader money. Kept between turns (max 20).'],
  coins: ['Coins', 'Dustshot ammo. Kept between turns (max 10).'],
  immune: ['Immune', 'Takes no damage.'],
  reborn: ['Reborn', 'The first time it dies, it returns with 1 Health.'],
  elusive: ['Elusive', 'Spells and Hero Powers cannot target it, not even yours.'],
  overload: ['Strain', 'X of your Mana is locked next turn.'],
  outcast: ['Edge', 'Stronger at the left or right end of your hand.'],
  overheal: ['Overheal', 'Happens when healed past full Health.'],
  lenses: ['Lenses', 'The Glasswright\'s points (0–3), mostly from his Hero Power. Each Spell uses 1: it costs 1 less, or does more if the card says so.'],
  domain: ['Spectacle', 'Lasts 2 turns. Deal that much damage to its Hero to stop it early: you draw a card and he loses his next Hero Power. Of two, the higher number stays.'],
  tempered: ['Tempered Glass', 'The next hit takes no Health from your Hero.'],
  souls: ['Echoes', 'The Grave Conductor\'s points (0–10): 1 when an enemy minion dies. Some cards are stronger with them.'],
  finger: ['Spice', 'The Infernal Chef\'s points (0–5). Only Grand Banquet uses them: 1 more damage for every 2.'],
  pierce: ['Piercing', 'Ignores Armor and Ward.'],
  frostTouch: ['Frost Touch', 'Freezes any minion it damages.'],
  passive: ['Passive', 'Works by itself while on the board.'] });
const KW_TH_EXTRA = {
  forgeUp: ['หลอม', 'ลากใบนี้ไปที่เด็คแล้วจ่าย 2 มานา ใบนี้จะแรงขึ้น (ครั้งเดียว)'],
  silence: ['ใบ้', 'ลบข้อความ บัฟ และคีย์เวิร์ดของมินเนี่ยน'],
  freeze: ['แช่แข็ง', 'เป้าหมายข้ามการโจมตีครั้งถัดไป'],
  hero: ['การ์ดอาชีพ', 'เล่นเพื่อเปลี่ยนอาชีพ ได้สกิลฮีโร่ใหม่'],
  titan: ['ยักษ์ใหญ่', 'มี 3 สกิล ใช้ได้เทิร์นละ 1 (ฟรี) ใช้ครบแล้วจึงโจมตีได้'],
  crowns: ['Crowns', 'เงินของ Lantern Trader เก็บข้ามเทิร์นได้ (สูงสุด 20)'],
  coins: ['Coins', 'กระสุนของ Dustshot เก็บข้ามเทิร์นได้ (สูงสุด 10)'],
  immune: ['อมตะ', 'ไม่โดนดาเมจ'],
  reborn: ['คืนชีพ', 'ตายครั้งแรก กลับมาด้วยเลือด 1'],
  elusive: ['ล็อกไม่ติด', 'เวทและสกิลฮีโร่เลือกเป็นเป้าไม่ได้ แม้ของเราเอง'],
  overload: ['ล้า', 'เทิร์นหน้ามานาถูกล็อก X'],
  outcast: ['ขอบมือ', 'แรงขึ้นถ้าใบนี้อยู่ซ้ายสุดหรือขวาสุดของมือ'],
  overheal: ['ฮีลเกิน', 'ทำงานเมื่อถูกฮีลเกินเลือดเต็ม'],
  lenses: ['เลนส์', 'แต้มของ Glasswright (0–3) ได้จากสกิลฮีโร่เป็นหลัก ร่ายเวทใช้ทีละ 1 แต้ม: ถูกลง 1 หรือได้ผลเพิ่มตามที่การ์ดเขียน'],
  domain: ['มหกรรม', 'อยู่ 2 เทิร์น ถ้าตีฮีโร่ฝ่ายนั้นรวมครบตามตัวเลข จะจบก่อน คนตีได้จั่ว 1 ใบ คนเปิดอดใช้สกิลฮีโร่ครั้งถัดไป ถ้าเปิดชนกัน เลขสูงกว่าอยู่ต่อ'],
  tempered: ['กระจกนิรภัย', 'โดนตีครั้งถัดไป ฮีโร่เราไม่เสียเลือด'],
  souls: ['เสียงสะท้อน', 'แต้มของ Grave Conductor (0–10) ได้ 1 ทุกครั้งที่มินเนี่ยนศัตรูตาย การ์ดบางใบแรงขึ้นเมื่อมีแต้มนี้'],
  finger: ['เครื่องเทศ', 'แต้มของ Infernal Chef (0–5) ใช้กับ Grand Banquet ใบเดียว ทุก 2 แต้ม ดาเมจ +1'],
  pierce: ['ทะลวง', 'ทะลุเกราะและบาเรีย'],
  frostTouch: ['สัมผัสน้ำแข็ง', 'มินเนี่ยนที่โดนดาเมจจากตัวนี้ ถูกแช่แข็ง'],
  passive: ['ติดตัว', 'ทำงานเองตลอดที่อยู่บนสนาม'],
};
export const kwOf = (k, th = isTH()) => (th ? KW_TH_EXTRA[k] || TH_KEYWORDS[k] || KW_EN[k] : KW_EN[k]); // [name, definition]
export const kwTip = (k, struck) => { const p = kwOf(k); return p ? `<div${struck ? ' class="kw-struck"' : ''}>${signImg(k)}<b>${p[0]}</b>: ${p[1]}</div>` : ''; };
// canonical keyword detection: never from translated text
export const TEXT_KW = [['Taunt', 'taunt'], ['Ward', 'shield'], ['Charge', 'charge'], ['Rush', 'rush'], ['Stealth', 'stealth'], ['Poisonous', 'poison'], ['Bleed', 'bleed'], ['Lifesteal', 'lifesteal'],
  ['Freeze', 'freeze'], ['Frozen', 'frozen'], ['Flurry', 'windfury'], ['Last Breath', 'deathrattle'], ['Arrival', 'battlecry'], ['Find', 'discover'], ['Secret Trap', 'secret'],
  ['Silence', 'silence'], ['Combo', 'combo'], ['Cleave(?!\\.| this)', 'cleave'], ['Job Quest', 'quest'], ['Spell Damage', 'spellDmg'], ['Thorns', 'thorns'], ['Block', 'block'], ['Dodge', 'dodge'], ['Parry', 'parry'], ['Deflect', 'deflect'],
  ['Colossus', 'titan'], ['Freezes', 'freeze'], ['Crowns', 'crowns'], ['Coins?', 'coins'], ['Immune', 'immune'],
  ['Reborn', 'reborn'], ['Elusive', 'elusive'], ['Strain', 'overload'], ['Edge', 'outcast'], ['Overheal', 'overheal'],
  ['Memory', 'memory'], ['Predict', 'predict'], ['Contract', 'contract'],
  ['Lens(?:es)?', 'lenses'], ['Tempered Glass', 'tempered'], ['Spectacle', 'domain'], ['Spice', 'finger'], ['Echo(?:es)?', 'souls'], ['Piercing', 'pierce']]; 
function effectKws(e, out) {
  if (!e || typeof e !== 'object') return;
  if (e.kind === 'silence' || e.silence || e.silenceAll) out.add('silence');
  if (e.kind === 'freezeEnemy' || e.kind === 'freezeAttackerAndArmor' || e.freeze) out.add('freeze');
  if (e.kind === 'discover') out.add('discover');
}
export function cardKeywords(d) {
  const out = new Set(KW_KEYS.filter((k) => d[k]));
  if (d.freezeAttacker) out.add('freeze'); if (d.forge) out.add('forgeUp');
  if (d.memory || d.memorySpentReq) out.add('memory'); if (d.predict) out.add('predict'); if (d.contract) out.add('contract');
  if (d.isSecret) out.add('secret'); if (d.type === 'quest') out.add('quest'); if (d.type === 'hero') out.add('hero');
  [d.effect, d.battlecry, d.deathrattle, d.onEquip, d.secret && d.secret.effect].forEach((e) => effectKws(e, out));
  const raw = String(d.text || '').replace(/<[^>]+>/g, ' ');
  for (const [w, k] of TEXT_KW) if (new RegExp(`\\b${w}\\b`).test(raw)) out.add(k);
  if (out.has('freeze')) out.delete('frozen'); // Freeze already says what Frozen means
  return [...out];
}
const KW_KEYS = ['taunt', 'shield', 'charge', 'rush', 'lifesteal', 'cleave', 'thorns', 'block', 'dodge', 'parry', 'deflect', 'poison', 'stealth', 'windfury', 'combo', 'spellDmg', 'spellGrow', 'frozen', 'battlecry', 'deathrattle'];
