// The heroes stand in frames of the board's own stone or gold (assets/ui/board/hero_<board>_<foe|me>.webp, painted by tools/make_hero_frames.py from this file).
// SLOT: the inner edge of the gold rim in stage units (1600 x 900), measured on each board picture: [left, right, tip of the arch, bottom], enemy first.
// A new or repainted board needs a line here (a test checks that every board has one).
export const SLOT = {
  board_aldermere: [[726, 875, 93, 252], [724, 876, 675, 844]],
  board_aldermere_pc: [[726, 875, 97, 252], [724, 876, 586, 756]],
  board_the_long_stair: [[723, 879, 74, 241], [724, 877, 671, 840]],
  board_the_long_stair_pc: [[722, 880, 79, 242], [724, 876, 584, 751]],
  board_candlewick_court: [[727, 876, 65, 236], [724, 876, 689, 858]],
  board_candlewick_court_pc: [[727, 877, 69, 236], [724, 876, 588, 758]]
};
const r = (n) => +n.toFixed(1);
// the shape of the opening belongs to the board: a round arch in Aldermere, a cut slab on the Long Stair, a low curve at Candlewick Court (the same shapes: outline() in tools/make_hero_frames.py)
export const kindOf = (key) => (/long_stair/.test(key) ? 'octa' : /candlewick/.test(key) ? 'court' : 'round');
export function arch(w, h, kind = 'round') {
  const m = r(w / 2);
  if (kind === 'octa') return `M0 ${h}V36L36 0H${w - 36}L${w} 36V${h}Z`;
  if (kind === 'court') return `M0 ${h}V20Q${m} -20 ${w} 20V${h}Z`;
  return `M0 ${h}V70A${m} 70 0 0 1 ${w} 70V${h}Z`;
}
export const slotOf = (url, side) => { const k = (/(board_\w+)\.webp/.exec(url || '') || [])[1], key = SLOT[k] ? k : 'board_aldermere', [l, rt, t, b] = SLOT[key][side === 1 ? 0 : 1]; return { x: l, y: t, w: rt - l, h: b - t, kind: kindOf(key), frame: `/assets/ui/board/hero_${key.slice(6)}_${side === 1 ? 'foe' : 'me'}.webp` }; };
