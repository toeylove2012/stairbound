import test from 'node:test';
import assert from 'node:assert/strict';
import { rollOverlordCardDrop, rollOverlordGolden, grantOverlordCard, OVERLORD_DROP_RATE, OVERLORD_GOLDEN_RATE } from '../../shared-data/src/economy.js';

const ID = 'lord_nameless_ronin', save = (normal, golden) => ({ dust: 0, collection: normal === undefined ? {} : { [ID]: { normal, golden } } });
const give = (s, g) => { const r = grantOverlordCard(s, ID, g), e = s.collection[ID]; return [e.normal, e.golden, s.dust, r.upgraded]; };

test('Overlord drop: the card drops at the rate, and a share of the drops is golden', () => {
  assert.equal(OVERLORD_DROP_RATE, 0.0001);
  assert.ok(rollOverlordCardDrop(() => 0.00009)); assert.ok(!rollOverlordCardDrop(() => 0.0001));
  assert.ok(rollOverlordGolden(() => OVERLORD_GOLDEN_RATE - 0.001)); assert.ok(!rollOverlordGolden(() => OVERLORD_GOLDEN_RATE));
});
test('Overlord drop: one copy at most; a golden drop replaces the normal copy instead of becoming dust', () => {
  assert.deepEqual(give(save(), false), [1, 0, 0, false]);
  assert.deepEqual(give(save(), true), [0, 1, 0, false]);
  assert.deepEqual(give(save(1, 0), true), [0, 1, 400, true]);
  assert.deepEqual(give(save(1, 0), false), [1, 0, 400, false]);
  assert.deepEqual(give(save(0, 1), false), [0, 1, 400, false]);
  assert.deepEqual(give(save(0, 1), true), [0, 1, 1600, false]);
});
