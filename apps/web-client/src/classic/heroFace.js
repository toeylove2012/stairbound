// How a hero's picture sits in its arch on the board (heroSlot.js): every face about the same size, eyes at the same height.
// FACE: where the face is in the square picture, in % of its side: [middle of the face, eye line, height of the head]. A new portrait needs a line here (a test checks).
export const FACE = {
  swordsman: [52, 28, 33], knight: [49, 27, 33], rune_knight: [52, 27, 33], crusader: [49, 25, 30], royal_guard: [49, 25, 30], magician: [49, 32, 31], wizard: [49, 33, 31], warlock: [49, 33, 31], sage: [49, 35, 35], sorcerer: [50, 35, 35],
  thief: [54, 27, 34], assassin: [56, 26, 33], guillotine_cross: [55, 26, 33], rogue: [51, 28, 34], shadow_chaser: [51, 28, 34], archer: [60, 34, 31], hunter: [48, 27, 30], ranger: [57, 35, 31], bard: [50, 25, 34], minstrel: [49, 26, 34],
  acolyte: [50, 27, 36], priest: [50, 27, 36], arch_bishop: [50, 27, 36], monk: [50, 25, 32], sura: [50, 25, 32], merchant: [48, 27, 32], blacksmith: [48, 25, 32], mechanic: [47, 26, 32], alchemist: [49, 34, 41], genetic: [49, 34, 41],
  novice: [49, 28, 35], super_novice: [50, 29, 35], taekwon: [58, 27, 33], star_gladiator: [57, 27, 33], star_emperor: [56, 27, 33], soul_linker: [48, 31, 37], soul_reaper: [47, 31, 37], ninja: [50, 31, 34], kagerou: [48, 31, 34], gunslinger: [50, 32, 36], rebellion: [50, 32, 36],
  returner: [52, 32, 32], limitless: [50, 23, 25], curseking: [48, 23, 33], shadowmonarch: [58, 32, 27],
  boss_eddga: [49, 32, 35], boss_gtb: [50, 40, 60], boss_mistress: [49, 26, 24], boss_maya: [50, 25, 24], boss_drake: [51, 22, 27], boss_moonlight: [50, 26, 28], boss_white_lady: [48, 21, 19], boss_turtle_gen: [41, 44, 34], boss_samurai: [49, 20, 24], boss_osiris: [51, 25, 27], boss_pharaoh: [50, 19, 30], boss_snake_lord: [50, 25, 34],
  boss_doppel: [48, 19, 16], boss_atroce: [60, 32, 34], boss_orc_hero: [52, 30, 32], boss_dark_lord: [49, 24, 25], boss_baphomet: [52, 36, 26], boss_hibram: [48, 27, 30], boss_ifrit: [54, 28, 34], boss_valkyrie: [55, 28, 24], boss_beelzebub: [42, 23, 25], boss_entweihen: [52, 25, 26], boss_naght: [53, 22, 24]
};
const HEAD = 42, EYE = 44, ZOOM = 1.6; // the head and the eye line in % of the opening's height
const mid = (v, a, b) => Math.min(b, Math.max(a, v)), r = (n) => +n.toFixed(2);
export function faceStyle(id, BOX = 0.95) { // BOX: the opening's width / height
  const [x, y, head] = FACE[id] || [50, 30, HEAD], z = mid(HEAD / head, 1, ZOOM), w = (z * 100) / BOX; // the picture's side: z x the frame's height
  return `width:${r(w)}%;height:${r(z * 100)}%;left:${r(mid(50 - (x / 100) * w, 100 - w, 0))}%;top:${r(mid(EYE - y * z, 100 - z * 100, 0))}%`;
}
