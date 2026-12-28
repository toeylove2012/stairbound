// node tools/godot-engine/economy.mjs /tmp/economy.json   then: godot --headless --path apps/godot-client -- --economy
import fs from 'node:fs';
import { rollCardPack } from '../../packages/shared-data/src/economy.js';
import { CARDS } from '../../packages/shared-data/src/index.js';
let x = 12345; const dice = [], rand = () => { x = (x * 1103515245 + 12345) % 2147483648; const r = x / 2147483648; dice.push(r); return r; };
const st = { collection: {} }, packs = [];
for (let i = 0; i < 400; i++) { const p = rollCardPack(st, CARDS, rand); for (const c of p) st.collection[c.id] = 1; packs.push(p); }
fs.writeFileSync(process.argv[2], JSON.stringify({ dice, packs }));
