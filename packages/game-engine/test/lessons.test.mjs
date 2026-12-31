// Every lesson of the training hall is played with the real rules: a changed rule or card that makes a lesson lie stops here.
import test from 'node:test'; import assert from 'node:assert/strict'; import fs from 'node:fs';
import * as E from '../src/engine.js';
const read = (p) => JSON.parse(fs.readFileSync(new URL('../../../' + p, import.meta.url), 'utf8'));
const lessons = read('tools/godot-engine/lessons.json'), data = read('apps/godot-client/data/game.json');
const see = (g, path) => { let v = g.players; for (const k of path.split('.')) v = v === null || v === undefined ? null : v[k]; return v === undefined ? null : v; }; // '1.board.0.hp'
test('every word of the game has a lesson, and no lesson is about nothing', () => {
  const have = lessons.filter((l) => !l.name).flatMap((l) => [l.k, ...(l.also || [])]); assert.deepEqual([...have].sort(), Object.keys(data.thai.kw).sort());
  assert.deepEqual([...new Set(lessons.map((l) => l.g))], ['attack', 'guard', 'magic', 'cards', 'jobs']);
});
for (const l of lessons) test(`lesson: ${l.k}`, () => {
  const g = E.lessonGame(data, l);
  l.steps.forEach((s, i) => {
    assert.equal(E.lessonDo(g, 0, s.do), true, `step ${i + 1} ${JSON.stringify(s.do)} is refused`);
    if (s.do[0] === 'end') { for (const a of s.do[1]) assert.equal(E.lessonDo(g, 1, a), true, `the enemy cannot ${JSON.stringify(a)}`); E.endTurn(g); }
    for (const [k, v] of Object.entries(s.see)) assert.deepEqual(see(g, k), v, `step ${i + 1}: ${k}`);
    assert.equal(!!g.pending, l.steps[i + 1] ? l.steps[i + 1].do[0] === 'pick' : false, `step ${i + 1}: an open choice`); assert.equal(g.over, false);
    for (const t of [...s.t, ...l.end]) assert.ok(t.length > 3 && t.length <= 110, t);
  });
});
