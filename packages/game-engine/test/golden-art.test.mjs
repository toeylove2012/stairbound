import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const root = new URL('../../../', import.meta.url), read = (p) => JSON.parse(fs.readFileSync(new URL(p, root), 'utf8'));
const M = read('packages/shared-data/src/assets-manifest.json'), KIND = read('packages/shared-data/src/golden-kinds.json');
const files = [...new Set([...Object.values(M.CARD_ARTS), ...Object.values(M.PORTRAITS)].map((p) => path.posix.basename(p)))];

test('golden art: every picture has an effect and a motion map (new art: add it to golden-kinds.json, then run tools/make_motion_maps.py)', () => {
  const src = fs.readFileSync(new URL('apps/web-client/src/shaders/goldenCardShader.js', root), 'utf8'), known = [...src.match(/const KINDS = \{([\s\S]*?)\};/)[1].matchAll(/(\w+): \[/g)].map((m) => m[1]);
  assert.ok(known.length >= 10);
  assert.deepEqual(files.filter((f) => !known.includes(KIND[f])), []);
  assert.deepEqual(files.filter((f) => !fs.existsSync(new URL(`apps/web-client/public/assets/motion/${f}`, root))), []);
});

test('portraits: every job has its own picture, with a 1536 px version', () => {
  const jobs = Object.entries(M.PORTRAITS).filter(([k]) => !k.startsWith('boss_')), names = jobs.map(([, p]) => path.posix.basename(p));
  assert.equal(new Set(names).size, names.length);
  assert.deepEqual(names.filter((f) => !M.HD.includes(f) || !M.HD_NATIVE.includes(f)), []);
  assert.deepEqual(jobs.filter(([, p]) => ![p, p.replace(/([^/]+)$/, 'hd/$1')].every((f) => fs.existsSync(new URL(`apps/web-client/public${f}`, root)))), []);
});

test('portraits: every hero and boss has its face marked for the round frame, and the picture always fills the frame', async () => {
  const { FACE, faceStyle } = await import(new URL('apps/web-client/src/classic/heroFace.js', root));
  assert.deepEqual(Object.keys(M.PORTRAITS).filter((k) => !FACE[k]), []);
  for (const k of [...Object.keys(FACE), 'unknown']) {
    const [w, h, l, t] = [...faceStyle(k).matchAll(/(-?[\d.]+)%/g)].map((m) => +m[1]);
    assert.ok(l <= 0 && t <= 0 && l + w >= 99.98 && t + h >= 99.98, `${k}: ${faceStyle(k)}`);
  }
});

test('boards: every board, computer and phone version, has the measure of its two hero arches', async () => {
  const { SLOT, slotOf } = await import(new URL('apps/web-client/src/classic/heroSlot.js', root));
  const urls = [...Object.values(M.BOARDS), ...Object.values(M.BOARDS_PC)];
  assert.deepEqual(urls.filter((u) => !SLOT[path.posix.basename(u, '.webp')]), []);
  for (const u of urls) for (const o of [0, 1]) { const s = slotOf(u, o); assert.ok(Math.abs(s.x + s.w / 2 - 800) < 3 && s.w > 140 && s.w < 165 && s.h > 150 && s.h < 195, `${u} ${o}`); }
});
test("on a PC no board puts your Hero's frame under your hand", async () => { // 28 Dec 2026: 10 px of it was hidden on Candlewick Court; the browser check met that board only one time in three
  const { SLOT } = await import(new URL('apps/web-client/src/classic/heroSlot.js', root)); const pc = Object.entries(SLOT).filter(([k]) => k.endsWith('_pc')); assert.ok(pc.length >= 3);
  assert.deepEqual(pc.filter(([, [, me]]) => me[3] > 760).map(([k]) => k), []); // the hand begins at 770 of 900
});
test("every hero frame is painted, and cut for the opening it stands round", async () => { // 28 Dec 2026: frames in the board's own stone (tools/make_hero_frames.py); a slot that moves needs its frame painted again
  const { slotOf, arch } = await import(new URL('apps/web-client/src/classic/heroSlot.js', root)); const { readFileSync } = await import('node:fs');
  for (const u of [...Object.values(M.BOARDS), ...Object.values(M.BOARDS_PC)]) for (const o of [0, 1]) {
    const s = slotOf(u, o), b = readFileSync(new URL('apps/web-client/public' + s.frame, root)), i = b.indexOf('VP8X'); assert.ok(i > 0, s.frame);
    assert.deepEqual([b.readUIntLE(i + 12, 3) + 1, b.readUIntLE(i + 15, 3) + 1], [(s.w + 68) * 2, (s.h + 68) * 2], s.frame); assert.match(arch(s.w, s.h, s.kind), /^M0 .*Z$/);
  }
});
