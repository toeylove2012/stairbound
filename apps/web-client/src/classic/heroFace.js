// How a hero's picture sits in its arch on the board (heroSlot.js): every face about the same size, eyes at the same height.
// FACE: where the face is in the square picture, in % of its side: [middle of the face, eye line, height of the head]. A new portrait needs a line here (a test checks).
export const FACE = {
  swordsman: [52, 28, 33], knight: [49, 27, 33], dragonblade: [52, 27, 33], crusader: [49, 25, 30], lion_guard: [49, 25, 30], magician: [49, 32, 31], wizard: [49, 33, 31], warlock: [49, 33, 31], sage: [49, 35, 35], sorcerer: [50, 35, 35],
  thief: [54, 27, 34], assassin: [56, 26, 33], veilblade: [55, 26, 33], rogue: [51, 28, 34], phantom: [51, 28, 34], archer: [60, 34, 31], hunter: [48, 27, 30], ranger: [57, 35, 31], bard: [50, 25, 34], minstrel: [49, 26, 34],
  acolyte: [50, 27, 36], priest: [50, 27, 36], high_priest: [50, 27, 36], monk: [50, 25, 32], grandmaster: [50, 25, 32], merchant: [48, 27, 32], blacksmith: [48, 25, 32], engineer: [47, 26, 32], alchemist: [49, 34, 41], botanist: [49, 34, 41],
  novice: [49, 28, 35], prodigy: [50, 29, 35], striker: [58, 27, 33], sunfist: [57, 27, 33], comet_lord: [56, 27, 33], spiritcaller: [48, 31, 37], soul_warden: [47, 31, 37], ninja: [50, 31, 34], shadowmaster: [48, 31, 34], gunslinger: [50, 32, 36], outlaw: [50, 32, 36],
  clockwright: [52, 32, 32], glasswright: [50, 23, 25], infernal_chef: [48, 23, 33], grave_conductor: [58, 32, 27],
  boss_rakta_ember_tiger: [49, 32, 35], boss_gilded_scarab: [50, 40, 60], boss_queen_of_wasps: [49, 26, 24], boss_antlion_empress: [50, 25, 24], boss_captain_drownbeard: [51, 22, 27], boss_lady_of_foxfires: [50, 26, 28], boss_pale_widow: [48, 21, 19], boss_general_stoneback: [41, 44, 34], boss_nameless_ronin: [49, 20, 24], boss_osiris: [51, 25, 27], boss_pharaoh_of_ash: [50, 19, 30], boss_serpent_oracle: [50, 25, 34],
  boss_doppelganger: [48, 19, 16], boss_red_moon_wolf: [60, 32, 34], boss_warchief_ugarth: [52, 30, 32], boss_lord_of_the_last_candle: [49, 24, 25], boss_baphomet: [52, 36, 26], boss_fallen_bishop: [48, 27, 30], boss_ifrit: [54, 28, 34], boss_valkyrie_of_dawn: [55, 28, 24], boss_beelzebub: [42, 23, 25], boss_thorn_lich: [52, 25, 26], boss_blade_of_nightfall: [53, 22, 24]
};
const HEAD = 42, EYE = 44, ZOOM = 1.6; // the head and the eye line in % of the opening's height
const mid = (v, a, b) => Math.min(b, Math.max(a, v)), r = (n) => +n.toFixed(2);
export function faceStyle(id, BOX = 0.95) { // BOX: the opening's width / height
  const [x, y, head] = FACE[id] || [50, 30, HEAD], z = mid(HEAD / head, 1, ZOOM), w = (z * 100) / BOX; // the picture's side: z x the frame's height
  return `width:${r(w)}%;height:${r(z * 100)}%;left:${r(mid(50 - (x / 100) * w, 100 - w, 0))}%;top:${r(mid(EYE - y * z, 100 - z * 100, 0))}%`;
}
