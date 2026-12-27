// Plays a finisher as a film over the whole screen: a Colossus's last skill (fx/ultimate.js) or the last techniques of the Glasswright and the Infernal Chef
// (fx/films.js). The board drains to grey, the film runs, and `impact` resolves when it tears open, so the damage is played on the
// real board underneath. A film is a plan (when things happen) and draw(t); this file is the projector.
import { warm } from '../hd.js';
import { createUltimate, planUltimate, ZAN } from '../fx/ultimate.js';
import { createFilmGovernor } from '../fx/governor.js';
import { createFilm, planFilm, FILM_SPECS } from '../fx/films.js';
import { U } from './common.js';
import ASSETS_MANIFEST from '@shared/assets-manifest.json';
import CARDS from '@shared/cards.json';

const SAMURAI = { eyes: [[0.474, 0.196], [0.512, 0.196]] }; // where the eyes are in the art (0..1)
export const FILM_OF = { gls_white_light_prism: 'prism', gls_grand_kaleidoscope: 'kaleido', chf_flambe_for_everyone: 'flambe', chf_last_cut: 'lastcut', chf_grand_banquet: 'banquet', sig_all_in_punch: 'all_in', mg_fire_ball: 'meteor_fall', sig_four_element_vortex: 'meteor_fall', th_eightfold_slash: 'eightfold_film', cnd_midnight_symphony: 'symphony', lord_lord_of_the_last_candle: 'dl_meteor', lord_ifrit: 'ifrit_breath', lord_blade_of_nightfall: 'nightfall_cross', lord_thorn_lich: 'crothen_thorns', clk_queen_of_the_stopped_lake: 'queen_frost', gls_master_of_measures: 'measure_cut', clk_minute_hand_duelist: 'duelist_gale' }; // a spell, or a minion whose Arrival hits hard
// a card whose picture is still a stand-in (ow/soon_*) has no film yet: its film is made of that picture
for (const id of Object.keys(FILM_OF)) if (/\/soon_/.test(ASSETS_MANIFEST.CARD_ARTS[(CARDS[id] || {}).artKey] || '')) delete FILM_OF[id];
export const filmHero = (film) => FILM_SPECS[film] && FILM_SPECS[film].hero; // whose portrait the film needs // spells that are a film
export const filmFits = (id, amts) => amts.length > 0 && Math.max(...amts) >= ((FILM_SPECS[FILM_OF[id]] || {}).min || 1); // a minion's film needs a blow to show
export const filmOfCard = (d) => (d ? FILM_OF[d.id] || ((d.titan || []).find((s) => s.film) || {}).film || null : null);
const calmNow = () => { try { return matchMedia('(prefers-reduced-motion: reduce)').matches; } catch { return false; } };
// one brush character per film (outlines from Noto Serif CJK, SIL OFL 1.1)
const GLYPH = { samurai: ZAN };
const COARSE = (() => { try { return matchMedia('(pointer: coarse)').matches; } catch { return false; } })();

// a phone began every film at 1.15 px per CSS px (414 lines on a 720 line screen) and only then grew: a two-second film was over before it was sharp.
// It starts at what this phone managed last time; the first time at 1.6, or its own pixels if there are fewer
const Q_KEY = 'sb_film_q', startQ = (h) => { let k = 0; try { k = +localStorage.getItem(Q_KEY) || 0; } catch {} return Math.max(0.9, Math.min(k || 1.6, window.devicePixelRatio || 1, 1100 / h, 2.2)); };

// (kept here, not in classic.css: the card Inspect screen plays the film too, outside a duel)
const CSS = `
#ultFilm{position:fixed;inset:0;z-index:40;overflow:hidden;cursor:pointer}
#ultFilm canvas{position:absolute;inset:0;width:100%;height:100%}
.uf-bar{position:absolute;left:0;right:0;height:9%;background:#000;transition:transform .32s cubic-bezier(.2,.8,.2,1)}
.uf-bar.t{top:0;transform:translateY(-100%)}.uf-bar.b{bottom:0;transform:translateY(100%)}
#ultFilm.on .uf-bar{transform:none}#ultFilm.open .uf-bar.t{transform:translateY(-100%)}#ultFilm.open .uf-bar.b{transform:translateY(100%)}
.uf-zan{position:absolute;right:3.5%;top:15%;height:46%;aspect-ratio:1;fill:var(--uf-ink,#0a0809);opacity:0;transform:scale(1.9) rotate(-9deg)}
.uf-name{position:absolute;left:5%;bottom:12.5%;color:#fff;opacity:0;transform:translateX(-7%) skewX(-8deg)}
.uf-name b{display:block;font:italic 900 clamp(30px,13vh,120px)/.95 'Arial Black','Segoe UI Black',Impact,system-ui,sans-serif;letter-spacing:-.035em;text-transform:uppercase;text-shadow:0 0 .35em var(--uf-glow,#ff1030aa),0 .03em 0 #000}
.uf-name em{display:block;margin-bottom:.35em;font:italic 800 clamp(13px,4.2vh,36px)/1 system-ui,sans-serif;letter-spacing:.14em;text-transform:uppercase;color:#ffffffd9;text-shadow:0 0 .6em var(--uf-glow,#ff1030aa),0 1px 4px #000}.uf-name em:empty{display:none}
.uf-name small{display:block;max-width:62vw;margin-top:.5em;font:700 clamp(12px,3.4vh,26px)/1.2 system-ui,'Noto Sans Thai',sans-serif;color:#ffd7d2;text-shadow:0 1px 4px #000}
#ultFilm.named .uf-zan{opacity:.93;transform:rotate(-6deg);transition:transform .16s cubic-bezier(.1,.9,.2,1),opacity .06s}
#ultFilm.named .uf-name{opacity:1;transform:skewX(-8deg);transition:transform .34s .1s cubic-bezier(.08,.9,.2,1),opacity .1s .1s}
.uf-skip{position:absolute;right:2.5%;bottom:2.2%;font:600 12px system-ui,'Noto Sans Thai',sans-serif;color:#ffffff80;opacity:0;transition:opacity .4s 1s}
#ultFilm.lit .uf-zan{filter:drop-shadow(0 0 14px var(--uf-glow)) drop-shadow(0 0 3px #000)}#ultFilm.on .uf-skip{opacity:1}#ultFilm.cut .uf-skip{opacity:.6}#ultFilm.open .uf-skip{opacity:0;transition:none}
#ultFilm.open{pointer-events:none}
.uf-slash{position:absolute;left:-4%;bottom:10.5%;min-width:58%;padding:1.6vh 9% 1.8vh 9%;color:#fff;transform:rotate(-8deg) translateX(-112%);transform-origin:0 100%;background:linear-gradient(90deg,#000000e6 55%,#00000000);overflow:hidden}
.uf-slash::before,.uf-slash::after{content:'';position:absolute;left:0;right:0;height:3px;background:linear-gradient(90deg,var(--uf-glow) 60%,transparent)}.uf-slash::before{top:0}.uf-slash::after{bottom:0}
.uf-slash b{display:block;font:italic 900 clamp(26px,10.5vh,100px)/1 'Arial Black','Segoe UI Black',Impact,system-ui,sans-serif;letter-spacing:.02em;text-transform:uppercase;white-space:nowrap;text-shadow:0 0 .3em var(--uf-glow),0 .04em 0 #000}
.uf-slash small{display:block;margin-top:.35em;font:800 clamp(12px,3.3vh,28px)/1.25 system-ui,'Noto Sans Thai',sans-serif;letter-spacing:.2em;text-transform:uppercase;white-space:nowrap;color:var(--uf-glow);text-shadow:0 1px 4px #000}.uf-slash small:lang(th){letter-spacing:.04em}
.uf-slash i{position:absolute;top:-20%;bottom:-20%;left:-30%;width:16%;background:linear-gradient(90deg,transparent,#ffffffd0,transparent);transform:skewX(-24deg)}
#ultFilm.named .uf-slash{transform:rotate(-8deg);transition:transform .26s cubic-bezier(.06,.92,.2,1)}#ultFilm.named .uf-slash i{left:120%;transition:left .5s .12s ease-out}
#ultFilm.cut .uf-slash{transform:rotate(-8deg) translateX(112%);opacity:0;transition:transform .16s ease-in,opacity .16s}`;

const seen = new WeakMap(); // duel -> the lib films it has shown
export function mountFilm(X) {
  if (!document.getElementById('film-css')) { const st = document.createElement('style'); st.id = 'film-css'; st.textContent = CSS; document.head.appendChild(st); }
  const { V, rootEl, stage, sfx, cardArtImg, elOfRef } = X;
  const loaded = (src) => new Promise((res) => { const i = new Image(); i.onload = () => res(i); i.onerror = () => res(null); i.src = src; setTimeout(() => res(i.complete && i.naturalWidth ? i : null), 1500); });
  const box = (el) => { if (!el) return null; const r = el.getBoundingClientRect(); return { x: r.left + r.width / 2, y: r.top + r.height / 2, r: r.height / 2 }; };
  // film: 'samurai' or a key of FILM_SPECS · card: whose art it is · from: the caster's ref · targets: [{ ref, img }] · hero: the caster's portrait
  // (FILM_SPECS films) · at: { x, y } in viewport px when nothing is hit. Returns { impact, done } or null when it cannot be shown
  // match: the duel (any object): the first time a `lib` film is seen in it, or when it kills (lethal), it runs in full; after that, brief
  function playFilm({ film, card, from, targets, title, sub, hero, at, match, lethal }) {
    const spec = FILM_SPECS[film], sam = film === 'samurai'; if ((!spec && !sam) || calmNow()) return null; const lib = !!(spec && spec.lib); let brief = false; if (lib && match) { const s = seen.get(match) || new Set(); brief = s.has(film) && !lethal; s.add(film); seen.set(match, s); }
    const w = window.innerWidth, h = window.innerHeight, sEl = elOfRef(from), src = box(sEl && (sEl.querySelector('.m-body') || sEl)) || { x: w / 2, y: h * 0.6, r: h * 0.09 };
    const T = targets.map((t) => { const e = elOfRef(t.ref), b = box(e && (e.querySelector('.m-body') || e)); return b && { ...b, el: e, img: t.img || (e.querySelector('.m-body img') || {}).src }; }).filter(Boolean); if (sam && !T.length) return null;
    const dst = spec && spec.lift && T[0] ? { x: T[0].x, y: T[0].y } : T.length ? { x: T.reduce((a, q) => a + q.x, 0) / T.length, y: T.reduce((a, q) => a + q.y, 0) / T.length } : at || { x: w / 2, y: h * 0.36 };
    const ov = document.createElement('div'); ov.id = 'ultFilm'; if (spec) { ov.style.setProperty('--uf-ink', '#fff'); ov.style.setProperty('--uf-glow', spec.ink); ov.classList.add('lit'); }
    ov.innerHTML = `<canvas></canvas><div class="uf-bar t"></div><div class="uf-bar b"></div>
      <svg class="uf-zan" viewBox="0 0 100 100" aria-hidden="true"><defs><filter id="ufInk" x="-20%" y="-20%" width="140%" height="140%"><feTurbulence type="fractalNoise" baseFrequency=".09" numOctaves="3" seed="4" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="5"/></filter></defs><path d="${GLYPH[film] || 'M0 0'}" filter="url(#ufInk)"/></svg>
      <div class="uf-name"><em></em><b></b><small></small></div><div class="uf-skip"></div>`; if (lib) { ov.querySelector('.uf-zan').remove(); ov.querySelector('.uf-name').outerHTML = `<div class="uf-slash"><em hidden></em><b></b><small lang="${U('en', 'th')}"></small><i></i></div>`; sub = U(...spec.sub); if (spec.title) title = U(...spec.title); }
    { const [kick, big] = /: /.test(title) ? title.split(/: (.*)/) : ['', title]; ov.querySelector('em').textContent = kick; ov.querySelector('b').textContent = big.replace(/\s*\(.*\)$/, ''); } ov.querySelector('small').textContent = sub.trim(); ov.querySelector('.uf-skip').textContent = U('Tap to skip', 'แตะเพื่อข้าม');
    const canvas = ov.querySelector('canvas'), P = sam ? planUltimate({ targets: T, w, h }) : planFilm(film, brief); rootEl.appendChild(ov); void ov.offsetWidth; ov.classList.add('on'); stage.classList.add('ink');
    const up = spec && spec.lift && T[0] && T[0].el, lift = (on) => { if (up) up.style.opacity = on ? '0' : ''; }; // it cannot be in the air and on the board at once
    let hit, end; const impact = new Promise((r) => { hit = () => { lift(false); r(); }; }), done = new Promise((r) => { end = r; });
    let film3 = null, t = 0, last = 0, stop = false, frames = 0, q = COARSE ? startQ(h) : Math.min(1, 1100 / h); const gov = createFilmGovernor(q, Math.max(q, Math.min(window.devicePixelRatio || 1, 1100 / h, 2.2))); const fired = new Set();
    const once = (k, at, fn) => { if (t >= at && !fired.has(k)) { fired.add(k); fn(); } };
    const S = (n, ...a) => { try { sfx[n] && sfx[n](...a); } catch {} };
    function close() { if (stop) return; stop = true; if (COARSE && frames) try { localStorage.setItem(Q_KEY, String(Math.round(q * 100) / 100)); } catch {} stage.classList.remove('ink'); rootEl.classList.remove('film-on'); hit(); ov.remove(); if (film3) film3.destroy(); end(); }
    function frame(now) {
      if (stop) return; requestAnimationFrame(frame);
      const dt = last ? Math.min(66, now - last) : 16; last = now; t += (dt / 1000) * V.SPEED;
      if (++frames > 2) { const w = gov.frame(dt); if (w !== q) film3.setQuality(q = w); } // the first frames compile
      once('wide', P.wide ?? 0.32, () => { rootEl.classList.add('film-on'); ov.classList.add('wide'); });
      P.cues.forEach(([when, ...cue], i) => once('q' + i, when, () => S(...cue)));
      once('name', P.name, () => ov.classList.add('named')); once('unname', P.unname, () => { ov.classList.remove('named'); ov.classList.add('cut'); });
      once('board', P.open, () => { rootEl.classList.remove('film-on'); stage.classList.remove('ink'); ov.classList.add('open'); }); once('hit', P.hit, hit); if (t < P.hit) lift(true);
      let j = 0; for (const [a0, size, fade] of P.jolts) { const a = t - a0; if (a > 0) j = Math.max(j, Math.exp(-a * fade) * size); } // the camera
      canvas.style.transform = j > 0.0004 ? `translate(${((Math.random() - 0.5) * 2 * j * h).toFixed(1)}px,${((Math.random() - 0.5) * 2 * j * h).toFixed(1)}px) scale(${(1 + j * 2.2).toFixed(4)})` : '';
      film3.draw(t); if (t >= P.end) close();
    }
    (async () => {
      const fxp = spec && spec.fx ? await Promise.all(spec.fx.map((u) => loaded(X.asset ? X.asset(u) : document.baseURI + u.slice(1)))) : []; const big = (u) => warm(u).then((im) => im || loaded(u)), [art, pic, ...tp] = await Promise.all([big(cardArtImg(card)), sam ? loaded(cardArtImg(card)) : big(spec.self ? cardArtImg(card) : hero), ...(sam ? T.map((x) => loaded(x.img)) : up || (spec.lift && T[0]) ? [T[0].img ? loaded(T[0].img) : null] : [])]);
      await new Promise((r) => requestAnimationFrame(() => setTimeout(r, 30))); // let the grey start before the shaders compile
      try { film3 = art && !sam ? pic && createFilm({ id: film, brief, canvas, art: pic, card: art, fx: fxp, tgt: tp[0], rad: T[0] && T[0].r, src, dst, w, h, quality: q }) : art && createUltimate({ canvas, art, eyes: SAMURAI.eyes, src: { ...src, img: pic }, targets: T.map((x, i) => ({ ...x, img: tp[i] || pic })), w, h, quality: q }); } catch (e) { console.warn(e); film3 = null; }
      if (!film3 || !ov.isConnected) { close(); return; }
      requestAnimationFrame(frame);
    })();
    setTimeout(() => close(), 14000 / V.SPEED); // never leave the screen covered (a sleeping tab, a lost context)
    canvas.addEventListener('webglcontextlost', close);
    ov.addEventListener('click', (e) => { e.stopPropagation(); if (film3 && t < P.last) { t = P.last; P.cues.forEach(([when], i) => { if (when < P.last) fired.add('q' + i); }); for (const k of ['wide', 'name', 'unname']) fired.add(k); rootEl.classList.add('film-on'); ov.classList.remove('named'); ov.classList.add('wide', 'cut'); } });
    return { impact, done, close, burst: lib ? spec.burst : null };
  }
  return { playFilm, canFilm: (d) => !!(d && FILM_OF[d.id]) && !calmNow() };
}

// Watch it from the card Inspect screen: no duel, five stand-in targets. resolves when it is over
export function previewFilm({ card, art, hero, targets, sfx }) {
  const id = FILM_OF[card.id], last = id ? card : card.titan.find((s) => s.last), root = document.createElement('div'), w = window.innerWidth, h = window.innerHeight, un = Math.min(w / 16, h / 9);
  root.style.cssText = 'position:fixed;inset:0;z-index:9000'; const spot = (x, y) => { const e = document.createElement('div'); e.style.cssText = `position:absolute;left:${x - un * 0.62}px;top:${y - un * 0.73}px;width:${un * 1.24}px;height:${un * 1.46}px`; root.appendChild(e); return e; };
  const me = spot(w / 2, h * (id ? 0.78 : 0.6)), foes = targets.map((_, i) => (i === targets.length - 1 ? spot(w / 2, h * 0.14) : spot(w / 2 + (i - (targets.length - 2) / 2) * un * 1.5, h * 0.4))); document.body.appendChild(root);
  const film = mountFilm({ V: { SPEED: 1 }, rootEl: root, stage: document.createElement('div'), sfx, cardArtImg: () => art, elOfRef: (k) => (k === 'me' ? me : foes[k]) })
    .playFilm({ film: id || last.film, card, hero, from: 'me', targets: targets.map((img, i) => ({ ref: i, img })), title: last.name, sub: U(last.text, last.textTH || last.text).replace(/<[^>]+>/g, '') });
  if (!film) { root.remove(); return Promise.resolve(false); }
  return film.done.then(() => { root.remove(); return true; });
}
