import test from 'node:test';
import assert from 'node:assert/strict';
import { CARDS, HEROES, DECKS, ASSETS_MANIFEST } from '../../shared-data/src/index.js';
import { STARTER_CLASSES, buildStarterRecipes, validateStarterRecipe, grantStarterCollection, isDeckPlayable, isStarterOriginal, recipeCount, buildRecommended, allRecipes, styleOf, starterCopies, DECK_STYLES, copyLimit } from '../../shared-data/src/starterDecks.js';

const R = buildStarterRecipes(HEROES);

test('starter: a Starter Original exists for all 14 playable classes', () => {
  assert.equal(STARTER_CLASSES.length, 14);
  assert.deepEqual(Object.keys(R).sort(), [...STARTER_CLASSES].sort());
  for (const k of Object.keys(HEROES)) if (HEROES[k].selectable) assert.ok(STARTER_CLASSES.includes(k), `selectable class ${k} has no Starter Original`);
});

test('starter: every recipe is 30 legal cards (class or Neutral, 1 Legendary / 2 others, no Overlord drops)', () => {
  for (const k of STARTER_CLASSES) {
    assert.equal(recipeCount(R[k]), 30, k);
    assert.deepEqual(validateStarterRecipe(k, R[k], CARDS), [], k);
  }
});

test('starter: Clockwright is Balanced Draft 2.1, with two Neutral bodies for the late game instead of Ram and the second Caravan Timekeeper', () => {
  const two = ['clk_pocketwatch_thief', 'clk_vault_doorman', 'clk_rewound_mistake', 'clk_windup_courser', 'clk_stopped_smoke', 'clk_pendulum_wrecker', 'clk_keeper_of_lost_hours', 'clk_shattered_dial'];
  const one = ['clk_caravan_timekeeper', 'neu_duchess_of_thorns', 'neu_ice_colossus', 'clk_sundial_vendor', 'clk_borrowed_heartbeat', 'clk_tomorrows_almanac', 'clk_bargain_at_dusk', 'clk_archivist_of_what_ifs', 'clk_queen_of_the_stopped_lake', 'clk_hour_that_ate_the_sun', 'clk_noon_blade_of_day', 'clk_veteran_of_yesterday', 'clk_belltower_bruiser', 'clk_thirteenth_strike'];
  assert.deepEqual({ ...R.clockwright }, Object.fromEntries([...two.map((id) => [id, 2]), ...one.map((id) => [id, 1])]));
});

test('starter: a fresh save owns every Starter Original card, so all 14 decks are playable out of the box', () => {
  const s = { collection: {} };
  for (const k of STARTER_CLASSES) assert.equal(isDeckPlayable(s, { classId: k, cards: { ...R[k] } }, CARDS), false, `${k} playable before the grant`);
  assert.equal(grantStarterCollection(s, R), true);
  for (const k of STARTER_CLASSES) {
    const d = { classId: k, cards: { ...R[k] } };
    assert.equal(isDeckPlayable(s, d, CARDS), true, k);
    assert.equal(isStarterOriginal(d, R), true, k);
  }
  assert.equal(grantStarterCollection(s, R), false, 'the grant is idempotent');
});

test('starter: an old save keeps its golden copies and only gets the missing ones', () => {
  const s = { collection: { clk_pocketwatch_thief: { normal: 0, golden: 1 }, clk_queen_of_the_stopped_lake: { normal: 1, golden: 0 } } };
  grantStarterCollection(s, R);
  assert.deepEqual(s.collection.clk_pocketwatch_thief, { normal: 1, golden: 1 });
  assert.deepEqual(s.collection.clk_queen_of_the_stopped_lake, { normal: 1, golden: 0 });
  const edited = { classId: 'clockwright', cards: { ...R.clockwright, clk_pocketwatch_thief: 1, clk_tomorrows_almanac: 2 } };
  assert.equal(isStarterOriginal(edited, R), false);
});

test('recommended: every class has a balanced, an aggro and a control deck, all legal and clearly different', () => {
  const REC = buildRecommended(HEROES, DECKS), avg = (d) => Object.entries(d).reduce((a, [id, n]) => a + CARDS[id].cost * n, 0) / 30, differ = (a, b) => Object.entries(a).reduce((s, [id, n]) => s + Math.max(0, n - (b[id] || 0)), 0);
  assert.deepEqual(Object.keys(DECKS).sort(), [...STARTER_CLASSES].sort());
  for (const k of STARTER_CLASSES) { const r = REC[k]; assert.deepEqual(Object.keys(r), DECK_STYLES);
    for (const s of DECK_STYLES) { assert.deepEqual(validateStarterRecipe(k, r[s], CARDS), [], `${k} ${s}`); assert.equal(styleOf({ classId: k, cards: { ...r[s] } }, REC), s); }
    assert.ok(avg(r.aggro) < avg(r.control) - 0.3, `${k}: aggro is the faster one`); assert.ok(differ(r.aggro, r.balanced) >= 8 && differ(r.control, r.balanced) >= 8 && differ(r.aggro, r.control) >= 12, k); }
});
test('recommended: every card of the three decks is owned, so a player can mix them into a deck of their own', () => {
  const REC = buildRecommended(HEROES, DECKS), s = { collection: {} }; grantStarterCollection(s, allRecipes(REC)); const have = starterCopies(allRecipes(REC));
  for (const k of STARTER_CLASSES) { const mix = {}; let n = 0; for (const id of [...new Set(DECK_STYLES.flatMap((x) => Object.keys(REC[k][x])))].reverse()) for (let i = 0; i < Math.min(have[id], copyLimit(CARDS[id])) && n < 30; i++) { mix[id] = (mix[id] || 0) + 1; n++; }
    assert.equal(isDeckPlayable(s, { classId: k, cards: mix }, CARDS), true, k); assert.equal(styleOf({ classId: k, cards: mix }, REC), null); }
});
test('pictures: a card without one is on the waiting list, and nothing on the list has one', () => {
  const none = [...new Set(Object.values(CARDS).filter((c) => c.artKey && !ASSETS_MANIFEST.CARD_ARTS[c.artKey] && !ASSETS_MANIFEST.PORTRAITS[c.artKey]).map((c) => c.artKey))]; assert.deepEqual([...ASSETS_MANIFEST.ART_PENDING].sort(), none.sort());
});
test('every trade shows a face of its own: a Hero portrait is a hero_ picture, and no two trades share one', () => { // 28 Dec 2026: a card picture landed on the Striker's portrait because both use the key "striker"
  const P = Object.entries(ASSETS_MANIFEST.PORTRAITS).filter(([k]) => !k.startsWith('boss_')); assert.ok(P.length >= 45);
  assert.deepEqual(P.filter(([, u]) => !/\/ow\/hero_\w+\.webp$/.test(u)).map(([k]) => k), []); assert.equal(new Set(P.map(([, u]) => u)).size, P.length);
});
test('every Hero Power button has a picture of its own, made for it', () => { // 28 Dec 2026: 19 tower bosses showed their own portrait twice, once as the Hero and once as the button
  const M = ASSETS_MANIFEST.CARD_ARTS, P = Object.entries(HEROES).filter(([, h]) => h && h.power).map(([k, h]) => [k, h.power.artKey]); assert.ok(P.length >= 60);
  assert.deepEqual(P.filter(([, a]) => !M[a]).map(([k]) => k), []); assert.equal(new Set(P.map(([, a]) => M[a])).size, P.length);
  assert.deepEqual(P.filter(([k, a]) => M[a] === ASSETS_MANIFEST.PORTRAITS[k]).map(([k]) => k), []);
});
test('every picture key in the data has a picture: cards, Hero Powers, the second phase of a boss, Spectacles', () => { // 28 Dec 2026: the bosses' second power still asked for the old pictures
  const bad = [], walk = (o, where) => { if (!o || typeof o !== 'object') return; if (typeof o.artKey === 'string' && !ASSETS_MANIFEST.CARD_ARTS[o.artKey] && !ASSETS_MANIFEST.PORTRAITS[o.artKey]) bad.push(`${where}: ${o.artKey}`); for (const [k, v] of Object.entries(o)) walk(v, `${where}.${k}`); };
  walk(CARDS, 'cards'); walk(HEROES, 'heroes'); assert.deepEqual(bad, []);
});
