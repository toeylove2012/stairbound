// How a minion takes the field. A boss or Legendary gets its own entrance, chosen from what it is; ordinary minions use the
// quick drop, or a short version of an entrance that fits their tribe. The light and debris are in ../fx/recipes.js (enter).
const BY_ID = {
  lord_rakta_ember_tiger: 'burrow', lord_gilded_scarab: 'dive', lord_queen_of_wasps: 'thunder', lord_antlion_empress: 'burrow', lord_captain_drownbeard: 'grave', lord_lady_of_foxfires: 'petals', lord_pale_widow: 'petals',
  lord_general_stoneback: 'burrow', lord_nameless_ronin: 'rift', lord_osiris: 'grave', lord_pharaoh_of_ash: 'burrow', lord_serpent_oracle: 'burrow', lord_doppelganger: 'rift', lord_red_moon_wolf: 'thunder',
  lord_warchief_ugarth: 'meteor', lord_lord_of_the_last_candle: 'meteor', lord_baphomet: 'rift', lord_fallen_bishop: 'grave', lord_ifrit: 'meteor', lord_valkyrie_of_dawn: 'descend', lord_beelzebub: 'dive',
  lord_thorn_lich: 'grave', lord_blade_of_nightfall: 'rift', neu_glacier_wyrm: 'glacier', clk_queen_of_the_stopped_lake: 'glacier', clk_hour_that_ate_the_sun: 'rift', clk_noon_blade_of_day: 'blade',
  gls_stained_glass_giant: 'descend', gls_copyist_and_reflection: 'rift', chf_elder_sourdough: 'grave',
  cnd_first_violin: 'downbeat', cnd_bellows_drake: 'dive', cnd_locust_tenor: 'downbeat', cnd_choirmaster_of_bones: 'downbeat', cnd_brass_sentinel: 'downbeat', cnd_timpani_ghoul: 'downbeat', cnd_organist_of_ash: 'downbeat', tok_bone_fiddler: 'downbeat', tok_grave_cellist: 'downbeat', tok_flute_phantom: 'downbeat', tok_snare_ghoul: 'downbeat'
};
const BY_TRIBE = { Angel: 'descend', Dragon: 'dive', Insect: 'dive', Undead: 'grave', Demon: 'rift', Plant: 'burrow' };
const PAL = { fire: 'fire', water: 'ice', wind: 'lightning', holy: 'holy', shadow: 'shadow' };
const PAL_OF = { clk_hour_that_ate_the_sun: 'shadow', lord_lady_of_foxfires: 'blood', lord_pale_widow: 'holy', gls_stained_glass_giant: 'holy', gls_copyist_and_reflection: 'ice', chf_elder_sourdough: 'gold', cnd_bellows_drake: 'shadow' };
const HIT = { dive: 520, burrow: 620, grave: 640, rift: 560, meteor: 560, glacier: 660, thunder: 560, blade: 560, petals: 620, descend: 760, downbeat: 420 }; // ms until the body arrives

// { kind, hit (ms), pal, big }; kind 'drop' = the ordinary landing
export function entryOf(d, legend, elem) {
  if (!d) return { kind: 'drop', hit: 200, pal: 'gold', big: false };
  const big = !!legend, kind = BY_ID[d.id] || BY_TRIBE[d.tribe] || (big ? { fire: 'meteor', water: 'glacier', wind: 'thunder', holy: 'descend', shadow: 'rift' }[elem] || 'blade' : 'drop');
  const pal = PAL_OF[d.id] || (kind === 'burrow' ? 'gold' : PAL[elem] || 'gold');
  if (kind === 'downbeat') return { kind, hit: big ? 420 : 300, pal: d.cost > 1 ? 'arcane' : 'shadow', big }; // the Grave Conductor's army comes out of the floor: 'shadow' = Infantry, 'arcane' = a Knight or better
  if (big) return { kind, hit: HIT[kind], pal, big };
  return (d.cost || 0) >= 3 && kind !== 'drop' ? { kind, hit: 260, pal, big } : { kind: 'drop', hit: 200, pal, big }; // small bodies stay quick
}

const NONE = 'inset(-60px -60px -60px -60px)';
// the body's own movement: keyframes up to `hit`, then it settles (bend, small bounce)
export function entryFrames(kind, hit) {
  const T = hit / 0.62, at = 0.62, settle = [{ transform: 'translateY(0) scale(1.06,.9)', opacity: 1, offset: at, easing: 'ease-out' }, { transform: 'translateY(-6px) scale(.98,1.04)', offset: 0.76 }, { transform: 'none', opacity: 1 }];
  // out of the ground: the part below the ground line is hidden (the clip moves with the body, so it is the same line all the way)
  const rise = (d, ease) => [{ transform: `translateY(${d}px)`, clipPath: `inset(-60px -60px ${d - 10}px -60px)`, opacity: 1 }, { transform: `translateY(${d}px)`, clipPath: `inset(-60px -60px ${d - 10}px -60px)`, opacity: 1, offset: at * 0.42, easing: ease }, { transform: 'translateY(0)', clipPath: 'inset(-60px -60px -10px -60px)', opacity: 1, offset: at, easing: 'ease-out' }, { transform: 'translateY(-9px) scale(.98,1.04)', clipPath: NONE, offset: 0.78 }, { transform: 'none', clipPath: NONE, opacity: 1 }];
  const hidden = (o) => ({ opacity: 0, offset: o });
  const F = {
    dive: [{ transform: 'translate(-460px,-340px) rotate(-26deg) scale(1.9)', opacity: 0, easing: 'cubic-bezier(.4,0,.7,.6)' }, { opacity: 1, offset: 0.12 }, { transform: 'translate(-120px,-150px) rotate(-14deg) scale(1.5)', opacity: 1, offset: 0.4, easing: 'cubic-bezier(.5,0,1,.7)' }, ...settle],
    downbeat: rise(140, 'cubic-bezier(.2,.9,.3,1.1)'), burrow: rise(150, 'cubic-bezier(.2,.9,.3,1.15)'), grave: rise(150, 'cubic-bezier(.4,0,.4,1)'),
    rift: [{ opacity: 0, transform: 'scale(.02,1.5)' }, { opacity: 0, transform: 'scale(.02,1.5)', offset: at * 0.6 }, { opacity: 1, transform: 'scale(.1,1.35) skewY(-6deg)', offset: at * 0.72, easing: 'cubic-bezier(.2,.9,.2,1)' }, { transform: 'scale(1.08)', opacity: 1, offset: at }, { transform: 'none', opacity: 1 }],
    meteor: [hidden(0), hidden(at * 0.97), { opacity: 1, transform: 'scale(1.3)', offset: at }, { transform: 'scale(.96)', offset: 0.78 }, { transform: 'none', opacity: 1 }],
    glacier: [hidden(0), { opacity: 0, transform: 'scale(.94)', offset: at * 0.5 }, { opacity: 0.55, transform: 'scale(.97)', offset: at * 0.95 }, { opacity: 1, transform: 'scale(1.09)', offset: at }, { transform: 'none', opacity: 1 }],
    thunder: [hidden(0), hidden(at * 0.97), { opacity: 1, transform: 'scale(1.12)', offset: at }, { transform: 'none', opacity: 1 }],
    blade: [hidden(0), hidden(at * 0.8), { opacity: 1, transform: 'translateY(-26px) scale(1.16)', offset: at * 0.9, easing: 'ease-in' }, ...settle],
    petals: [{ opacity: 0, transform: 'rotate(-50deg) scale(.4)' }, { opacity: 0, transform: 'rotate(-34deg) scale(.6)', offset: at * 0.6 }, { opacity: 1, transform: 'rotate(4deg) scale(1.08)', offset: at }, { transform: 'none', opacity: 1 }],
    descend: [{ transform: 'translateY(-330px) scale(1.12)', opacity: 0, easing: 'cubic-bezier(.2,.6,.3,1)' }, { opacity: 1, offset: 0.16 }, { transform: 'translateY(0) scale(1)', opacity: 1, offset: at }, { transform: 'translateY(3px)', offset: 0.8 }, { transform: 'none', opacity: 1 }]
  };
  return { frames: F[kind], duration: T };
}
