// Turns the rules engine (packages/game-engine/src, plain JavaScript) into one GDScript file for the Godot client.
// The JavaScript stays the only place where a rule is written: 249 tests and the balance sims run on it. Never edit the output by hand.
//   node tools/godot-engine/js2gd.mjs <out.gd>       (needs `typescript`, only for its parser)
// It knows the part of the language that the engine uses, nothing more: an unknown construct stops it with the place.
import fs from 'node:fs'; import path from 'node:path'; import { createRequire } from 'node:module'; import { fileURLToPath } from 'node:url';
const req = createRequire(import.meta.url); const ts = (() => { for (const p of ['typescript', '/opt/npm-tools/node_modules/typescript']) try { return req(p); } catch { /* next */ } throw new Error('typescript is missing'); })();
const here = path.dirname(fileURLToPath(import.meta.url)), SRC = path.resolve(here, '../../packages/game-engine/src');
const MODS = ['rules', 'music', 'kiln', 'state', 'domain', 'clockwright', 'combat', 'effects', 'queries', 'quests', 'turns', 'forge', 'actions', 'preview', 'ai', 'save', 'lesson'], K = ts.SyntaxKind;
// spots written another way in GDScript (helpers are in prelude.gd)
const SWAPS = { state: [["g.log[at].replace(/([.!])$/, (m) => ` (${own})${m}`)", '__endNote(g.log[at], own)']],
  turns: [["!/^(nv_|mc_|gs_|clk_|gls_|chf_|cnd_)/.test(id)", '!__ownWorld(id)'], ['seed = Date.now()', 'seed = 1']],
  save: [['g.rng.state()', '__rngState(g.rng)'], ['JSON.parse(JSON.stringify(data))', '__deep(data)'], ['delete s.rng;', '__drop(s, "rng");']] };
const files = {}; for (const m of MODS) { let t = fs.readFileSync(path.join(SRC, m + '.js'), 'utf8'); for (const [a, b] of SWAPS[m] || []) { if (!t.includes(a)) throw new Error(`${m}: not found: ${a}`); t = t.replace(a, b); } files[path.join(SRC, m + '.js')] = t; }
files[path.join(SRC, 'rng.js')] = 'export function createSeededRng(seed) { return seed; }';
const host = ts.createCompilerHost({}); const real = host.getSourceFile; host.getSourceFile = (f, v) => (files[f] !== undefined ? ts.createSourceFile(f, files[f], v, true, ts.ScriptKind.JS) : real(f, v)); host.fileExists = (f) => f in files || fs.existsSync(f); host.readFile = (f) => files[f] ?? fs.readFileSync(f, 'utf8');
const prog = ts.createProgram(Object.keys(files), { allowJs: true, noLib: true, module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ESNext }, host), ck = prog.getTypeChecker();
const RES = new Set('func var pass match in is as self signal class static enum const extends and or not if else elif for while break continue return true false null void preload await yield assert super trait namespace PI TAU INF NAN name script free get set has call str len min max floor ceil round abs sign sqrt pow sin cos tan range print load hash char lerp clamp wrap seed randi randf int float bool snapped step_decimals is_same typeof convert notification to_string'.split(' '));
const die = (n, why) => { const sf = n.getSourceFile(), p = sf.getLineAndCharacterOfPosition(n.getStart()); throw new Error(`${path.basename(sf.fileName)}:${p.line + 1}: ${why}: ${n.getText().slice(0, 140)}`); };
const symOf = (n) => { let s = n.parent && ts.isShorthandPropertyAssignment(n.parent) ? ck.getShorthandAssignmentValueSymbol(n.parent) : ck.getSymbolAtLocation(n); if (s && s.flags & ts.SymbolFlags.Alias) s = ck.getAliasedSymbol(s); return s; };
const isFn = (n) => n && (ts.isArrowFunction(n) || ts.isFunctionExpression(n) || ts.isMethodDeclaration(n) || ts.isFunctionDeclaration(n));
const strip = (n) => { while (ts.isParenthesizedExpression(n)) n = n.expression; return n; };

// ---------- module level names ----------
const G = new Map(), used = new Set(); // symbol -> { name, kind: 'fn' | 'const', n: params }
const take = (want, mod) => { let n = want; if (used.has(n) || RES.has(n)) n = `${mod}_${want}`; used.add(n); return n; };
for (const m of MODS) for (const st of prog.getSourceFile(path.join(SRC, m + '.js')).statements) {
  if (ts.isFunctionDeclaration(st)) G.set(ck.getSymbolAtLocation(st.name), { name: take(st.name.text, m), kind: 'fn', n: st.parameters.length });
  else if (ts.isVariableStatement(st)) for (const d of st.declarationList.declarations) G.set(ck.getSymbolAtLocation(d.name), isFn(d.initializer) ? { name: take(d.name.text, m), kind: 'fn', n: d.initializer.parameters.length } : { name: take(d.name.text, m), kind: 'const', init: d.initializer });
}
const rngSym = ck.getSymbolAtLocation(prog.getSourceFile(path.join(SRC, 'rng.js')).statements[0].name); G.set(rngSym, { name: 'createSeededRng', kind: 'fn', n: 1 }); used.add('createSeededRng');
const HELP = { __endNote: 2, __ownWorld: 1, __rngState: 1, __deep: 1, __drop: 2 };

// ---------- one function at a time ----------
let names, taken, boxed, buf, ind, tmp = 0, fnStack; // boxed: locals that a nested function shares and somebody changes (GDScript copies what a lambda catches)
// a `return` inside a loop of the callback leaves the callback, not only that loop: such a callback stays a function
const deepReturn = (f) => { let hit = false; const w = (n, loop) => { if (isFn(n)) return; if (ts.isReturnStatement(n) && loop) hit = true; ts.forEachChild(n, (c) => w(c, loop || ts.isForStatement(n) || ts.isForOfStatement(n) || ts.isForInStatement(n) || ts.isWhileStatement(n))); }; w(f.body, false); return hit; };
const inlineEach = (call) => ts.isCallExpression(call) && ts.isPropertyAccessExpression(call.expression) && call.expression.name.text === 'forEach' && isFn(call.arguments[0]) && call.arguments[0].parameters.length <= 2 && !deepReturn(call.arguments[0]) && (ts.isExpressionStatement(call.parent) || (ts.isArrowFunction(call.parent) && inlineEach(call.parent.parent)));
const lambda = (n) => isFn(n) && !(n.parent && ts.isCallExpression(n.parent) && inlineEach(n.parent));
function analyse(root) {
  names = new Map(); taken = new Set(); boxed = new Set(); const home = new Map(), writes = new Set(), cross = new Set(), order = [];
  const bind = (b, f) => { if (ts.isIdentifier(b)) { const s = ck.getSymbolAtLocation(b); let n = b.text === '_' ? '_x' : b.text, i = 2; const w = n; while (taken.has(n) || used.has(n) || RES.has(n)) n = `${w}_${i++}`; taken.add(n); names.set(s, n); home.set(s, f); } else for (const e of b.elements) if (!ts.isOmittedExpression(e)) bind(e.name, f); };
  const walk = (n, f) => {
    if (lambda(n) || n === root) f = n;
    if (ts.isParameter(n) || ts.isVariableDeclaration(n)) bind(n.name, f);
    if (ts.isFunctionDeclaration(n) && n !== root) bind(n.name, fnOuter(n));
    order.push([n, f]); ts.forEachChild(n, (c) => walk(c, f));
  };
  const fnOuter = (n) => { let p = n.parent; while (p && p !== root && !lambda(p)) p = p.parent; return p || root; };
  walk(root, root);
  const stmt = (n) => { let p = n.parent; while (ts.isParenthesizedExpression(p) || (ts.isBinaryExpression(p) && p.operatorToken.kind === K.CommaToken)) { n = p; p = p.parent; } return ts.isExpressionStatement(p) || (ts.isForStatement(p) && p.incrementor === n) || (ts.isArrowFunction(p) && p.body === n && ts.isCallExpression(p.parent) && inlineEach(p.parent)); };
  for (const [n, f] of order) {
    if (ts.isIdentifier(n)) { const s = symOf(n); if (s && home.has(s)) { if (home.get(s) !== f) cross.add(s); const d = s.valueDeclaration; if (d && ts.isVariableDeclaration(d) && isFn(d.initializer) && f === d.initializer) { writes.add(s); cross.add(s); } if (d && ts.isFunctionDeclaration(d) && f === d && n !== d.name) { writes.add(s); cross.add(s); } } }
    const w = (ts.isPrefixUnaryExpression(n) || ts.isPostfixUnaryExpression(n)) && (n.operator === K.PlusPlusToken || n.operator === K.MinusMinusToken) ? n.operand : ts.isBinaryExpression(n) && n.operatorToken.kind >= K.FirstAssignment && n.operatorToken.kind <= K.LastAssignment ? n.left : null;
    if (w && ts.isIdentifier(w)) { const s = symOf(w); writes.add(s); if (!stmt(n)) boxed.add(s); }
  }
  for (const s of writes) if (cross.has(s)) boxed.add(s);
}
const put = (s) => buf.push('\t'.repeat(ind) + s);
const sub = (fn) => { const b = buf, i = ind; buf = []; ind = 0; fn(); const out = buf; buf = b; ind = i; return out; };
const block = (fn) => { ind++; const n = buf.length; fn(); if (buf.length === n) put('pass'); ind--; };
const key = (s) => JSON.stringify(s);

// ---------- expressions ----------
const BOOLCALL = new Set(['includes', 'some', 'every', 'has']), CMP = new Map([[K.LessThanToken, '<'], [K.GreaterThanToken, '>'], [K.LessThanEqualsToken, '<='], [K.GreaterThanEqualsToken, '>=']]), EQ = new Set([K.EqualsEqualsEqualsToken, K.ExclamationEqualsEqualsToken, K.EqualsEqualsToken, K.ExclamationEqualsToken]);
const SURE = new Set(['hp', 'maxHp', 'armor', 'mana', 'maxMana', 'turn', 'uid', 'side', 'logSeq', 'barrier', 'played', 'length', 'fatigue', 'attacks']);
const isBool = (n) => { n = strip(n); if (n.kind === K.TrueKeyword || n.kind === K.FalseKeyword) return true; if (ts.isPrefixUnaryExpression(n)) return n.operator === K.ExclamationToken; if (ts.isBinaryExpression(n)) { const o = n.operatorToken.kind; return CMP.has(o) || EQ.has(o) || o === K.InKeyword || ((o === K.AmpersandAmpersandToken || o === K.BarBarToken) && isBool(n.left) && isBool(n.right)); } return ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression) && BOOLCALL.has(n.expression.name.text); };
const pure = (n) => { let ok = true; const w = (x) => { if (ts.isCallExpression(x) || ts.isNewExpression(x) || isFn(x) || ((ts.isPrefixUnaryExpression(x) || ts.isPostfixUnaryExpression(x)) && x.operator !== K.ExclamationToken && x.operator !== K.MinusToken) || (ts.isBinaryExpression(x) && x.operatorToken.kind >= K.FirstAssignment && x.operatorToken.kind <= K.LastAssignment)) ok = false; else ts.forEachChild(x, w); }; w(n); return ok; };
const small = (n) => { n = strip(n); return ts.isNumericLiteral(n) || ts.isStringLiteral(n) || ts.isIdentifier(n) || (ts.isArrayLiteralExpression(n) && !n.elements.length) || (ts.isObjectLiteralExpression(n) && !n.properties.length) || n.kind === K.NullKeyword || n.kind === K.FalseKeyword || n.kind === K.TrueKeyword; };
const num = (n) => { n = strip(n); if (ts.isNumericLiteral(n)) return true; if (ts.isPropertyAccessExpression(n)) return SURE.has(n.name.text); if (ts.isBinaryExpression(n)) return [K.PlusToken, K.MinusToken, K.AsteriskToken, K.SlashToken].includes(n.operatorToken.kind); if (ts.isCallExpression(n)) return /^Math\./.test(n.expression.getText()); if (ts.isPrefixUnaryExpression(n)) return n.operator === K.MinusToken || n.operator === K.PlusPlusToken || n.operator === K.MinusMinusToken; if (ts.isIdentifier(n)) { const d = symOf(n)?.valueDeclaration; return !!d && ts.isVariableDeclaration(d) && !!d.initializer && ts.isNumericLiteral(strip(d.initializer)); } return false; };
function cond(n) { n = strip(n);
  if (ts.isPrefixUnaryExpression(n) && n.operator === K.ExclamationToken) return `(not ${cond(n.operand)})`;
  if (ts.isBinaryExpression(n)) { if (n.operatorToken.kind === K.AmpersandAmpersandToken) return `(${cond(n.left)} and ${cond(n.right)})`; if (n.operatorToken.kind === K.BarBarToken) return `(${cond(n.left)} or ${cond(n.right)})`; }
  return isBool(n) ? ex(n) : `T(${ex(n)})`; }
const constVal = (n) => { if (!ts.isIdentifier(n.expression)) return null; const s = G.get(symOf(n.expression)); if (!s || s.kind !== 'const' || !s.init || !ts.isObjectLiteralExpression(s.init)) return null; const p = s.init.properties.find((x) => ts.isPropertyAssignment(x) && x.name.text === n.name.text); return p && (ts.isNumericLiteral(p.initializer) || p.initializer.kind === K.TrueKeyword || p.initializer.kind === K.FalseKeyword) ? p.initializer.getText() : null; };
const boxedId = (n) => ts.isIdentifier(n) && boxed.has(symOf(n));
function id(n) { const t = n.text; if (t === 'undefined') return 'null'; if (t === 'Infinity') return 'INF'; const s = symOf(n), g = G.get(s); if (g) return g.name; const l = names.get(s); if (!l) die(n, 'unknown name'); return boxed.has(s) ? `${l}[0]` : l; }
const PLAYERS = (n) => ts.isPropertyAccessExpression(n) && n.name.text === 'players';
// where a value can be written: [object, key] or null for a plain local
function place(n) { n = strip(n); if (ts.isPropertyAccessExpression(n)) return [ex(n.expression), key(n.name.text)]; if (ts.isElementAccessExpression(n)) return [ex(n.expression), ex(n.argumentExpression)]; if (boxedId(n)) return [names.get(symOf(n)), '0']; return null; }
const arrow1 = (n) => isFn(n);
function lam(f, test = false) {
  const save = fnStack; fnStack = { fn: f, test }; const ps = [], pre = [], lines = sub(() => {
    f.parameters.forEach((p) => { if (ts.isIdentifier(p.name)) { const s = ck.getSymbolAtLocation(p.name), l = names.get(s); if (boxed.has(s)) { ps.push(`${l}_p = null`); put(`var ${l} = [${l}_p]`); } else ps.push(`${l} = null`); if (p.initializer) { put(`if ${boxed.has(s) ? l + '[0]' : l} == null: ${boxed.has(s) ? l + '[0]' : l} = ${ex(p.initializer)}`); } } else { const t = `_a${++tmp}`; ps.push(`${t} = null`); if (p.initializer) put(`if ${t} == null: ${t} = ${ex(p.initializer)}`); unpack(p.name, t); } });
    if (ts.isBlock(f.body)) f.body.statements.forEach(st); else ret(f.body);
  }); fnStack = save; void pre;
  if (lines.length === 1) return `(func(${ps.join(', ')}): ${lines[0]})`;
  const v = `_f${++tmp}`; put(`var ${v} = func(${ps.join(', ')}):`); (lines.length ? lines : ['pass']).forEach((l) => put('\t' + l)); return v;
}
const cb = (n, test) => { n = strip(n); if (isFn(n)) return lam(n, test); if (ts.isIdentifier(n) && n.text === 'Number') return '_num'; if (ts.isIdentifier(n) && n.text === 'Boolean') return 'T'; return ex(n); };
const arity = (n) => { n = strip(n); return isFn(n) ? n.parameters.length : 1; };
const flat = (list) => { const out = []; let run = []; for (const e of list) { if (ts.isSpreadElement(e)) { if (run.length) out.push(`[${run.join(', ')}]`); run = []; out.push(`_arr(${ex(e.expression)})`); } else run.push(ex(e)); } if (run.length || !out.length) out.push(`[${run.join(', ')}]`); return out.length === 1 ? out[0] : `(${out.join(' + ')})`; };
function call(n) {
  const f = strip(n.expression), a = n.arguments;
  if (ts.isIdentifier(f)) {
    if (HELP[f.text]) return `${f.text}(${a.map(ex).join(', ')})`; const g = G.get(symOf(f)); if (g && g.kind === 'fn') return `${g.name}(${a.slice(0, g.n).map(ex).join(', ')})`;
    return `${id(f)}.call(${a.map(ex).join(', ')})`;
  }
  if (isFn(f)) return `${lam(f)}.call(${a.map(ex).join(', ')})`;
  if (!ts.isPropertyAccessExpression(f)) return `${ex(f)}.call(${a.map(ex).join(', ')})`;
  const m = f.name.text, on = f.expression.getText(), O = () => ex(f.expression), one = () => ex(a[0]);
  if (on === 'Math') { const sp = a.length === 1 && ts.isSpreadElement(a[0]); switch (m) { case 'max': case 'min': return sp ? `_${m}a(${ex(a[0].expression)})` : a.some(ts.isSpreadElement) ? `_${m}a(${flat(a)})` : `${m}(${a.map(ex).join(', ')})`; case 'floor': case 'ceil': return `int(${m}(${one()}))`; case 'round': return `int(floor(${one()} + 0.5))`; case 'abs': return `abs(${one()})`; case 'sign': return `int(sign(${one()}))`; default: die(n, 'Math'); } }
  if (on === 'Object') switch (m) { case 'keys': return `${one()}.keys()`; case 'values': return `${one()}.values()`; case 'entries': return `_entries(${one()})`; case 'assign': return `_assign(${one()}, ${flat(a.slice(1))})`; default: die(n, 'Object'); }
  if (on === 'Array') { if (m === 'isArray') return `(${one()} is Array)`; die(n, 'Array'); }
  if (on === 'Number') { if (m === 'isInteger') return `_isint(${one()})`; die(n, 'Number'); }
  const many = a.length && isFn(strip(a[0])) && arity(a[0]) > 1;
  switch (m) {
    case 'push': return a.length === 1 && !ts.isSpreadElement(a[0]) ? `${O()}.append(${one()})` : `${O()}.append_array(${flat(a)})`;
    case 'pop': return `${O()}.pop_back()`; case 'shift': return `${O()}.pop_front()`; case 'unshift': return `${O()}.push_front(${one()})`;
    case 'slice': return a.length ? `_slice(${O()}, ${a.map(ex).join(', ')})` : `${O()}.duplicate()`;
    case 'splice': return `_splice(${O()}, ${one()}, ${a[1] ? ex(a[1]) : 9999}, ${flat(a.slice(2))})`;
    case 'indexOf': return `_index(${O()}, ${one()})`; case 'includes': return `_has(${O()}, ${one()})`;
    case 'join': return `_join(${O()}, ${one()})`; case 'concat': return `(${O()} + ${one()})`; case 'split': return `_split(${O()}, ${one()})`;
    case 'map': return `${many ? `_mapi(${O()}, ` : `${O()}.map(`}${cb(a[0])})`;
    case 'filter': return `${many ? `_filteri(${O()}, ` : `${O()}.filter(`}${cb(a[0], true)})`;
    case 'some': return `${many ? `_somei(${O()}, ` : `${O()}.any(`}${cb(a[0], true)})`; case 'every': return `${many ? `_everyi(${O()}, ` : `${O()}.all(`}${cb(a[0], true)})`;
    case 'find': return `_find${many ? 'i' : ''}(${O()}, ${cb(a[0], true)})`; case 'findIndex': return `_findIndex${many ? 'i' : ''}(${O()}, ${cb(a[0], true)})`;
    case 'flatMap': return `_flatMap(${O()}, ${cb(a[0])})`; case 'reduce': return `${O()}.reduce(${cb(a[0])}, ${ex(a[1])})`; case 'sort': return `_sort(${O()}${a.length ? `, ${cb(a[0])}` : ''})`;
    case 'state': return `__rngState(${O()})`; case 'reverse': return `_reverse(${O()})`; case 'has': return `${O()}.has(${one()})`; case 'add': return `_setk(${O()}, ${one()}, true)`; case 'get': return `${O()}.get(${one()})`; case 'set': return `_setk(${O()}, ${one()}, ${ex(a[1])})`;
    case 'forEach': return `_each${many ? 'i' : ''}(${O()}, ${cb(a[0])})`; case 'startsWith': return `${O()}.begins_with(${one()})`;
    default: return `${ex(f)}.call(${a.map(ex).join(', ')})`;
  }
}
const LIT = (n) => { n = strip(n); return ts.isStringLiteral(n) || ts.isNumericLiteral(n) || n.kind === K.NullKeyword || (ts.isIdentifier(n) && n.text === 'undefined'); };
function eq(l, r) { l = strip(l); r = strip(r);
  if (ts.isTypeOfExpression(l)) { const w = r.text, x = ex(l.expression); return w === 'string' ? `(${x} is String)` : w === 'number' ? `_isnum(${x})` : w === 'function' ? `(${x} is Callable)` : die(l, 'typeof'); }
  const nul = (x) => x.kind === K.NullKeyword || (ts.isIdentifier(x) && x.text === 'undefined'), field = (x) => ts.isPropertyAccessExpression(x) || num(x);
  return nul(l) || nul(r) || (LIT(l) && field(r)) || (LIT(r) && field(l)) || (num(l) && num(r)) ? `(${ex(l)} == ${ex(r)})` : `_eq(${ex(l)}, ${ex(r)})`; }
const isStr = (n) => { n = strip(n); return ts.isStringLiteral(n) || ts.isTemplateExpression(n) || ts.isNoSubstitutionTemplateLiteral(n) || (ts.isBinaryExpression(n) && n.operatorToken.kind === K.PlusToken && (isStr(n.left) || isStr(n.right))) || (ts.isConditionalExpression(n) && (isStr(n.whenTrue) || isStr(n.whenFalse))); };
function ex(n) {
  switch (n.kind) {
    case K.ParenthesizedExpression: return ex(n.expression);
    case K.NumericLiteral: return n.text; case K.StringLiteral: case K.NoSubstitutionTemplateLiteral: return key(n.text);
    case K.TrueKeyword: return 'true'; case K.FalseKeyword: return 'false'; case K.NullKeyword: return 'null';
    case K.Identifier: return id(n);
    case K.TemplateExpression: return `(${[...(n.head.text ? [key(n.head.text)] : ['""']), ...n.templateSpans.flatMap((s) => [`S(${ex(s.expression)})`, ...(s.literal.text ? [key(s.literal.text)] : [])])].join(' + ')})`;
    case K.PropertyAccessExpression: { const c = constVal(n); if (c) return c; const o = ex(n.expression), k = n.name.text; if (k === 'length' || k === 'size') return `${o}.size()`; if (n.questionDotToken) return `_opt(${o}, ${key(k)})`; return PLAYERS(n) || (k === 'cards' && n.expression.getText() === 'g') ? `${o}.${k}` : `${o}.get(${key(k)})`; }
    case K.ElementAccessExpression: { const o = n.expression, k = ex(n.argumentExpression); if (PLAYERS(o)) return `${ex(o)}[${k}]`; return ts.isPropertyAccessExpression(o) && ['cards', 'heroes', 'quests'].includes(o.name.text) ? `${ex(o)}.get(${k})` : `_at(${ex(o)}, ${k})`; }
    case K.CallExpression: return call(n);
    case K.NewExpression: { const w = n.expression.getText(); if (w === 'Set') return n.arguments.length ? `_mkset(${ex(n.arguments[0])})` : '{}'; if (w === 'Map') return '{}'; return die(n, 'new'); }
    case K.ArrowFunction: case K.FunctionExpression: return lam(n);
    case K.ArrayLiteralExpression: return flat(n.elements);
    case K.ObjectLiteralExpression: { const parts = []; let run = []; const end = () => { if (run.length) parts.push(`{${run.join(', ')}}`); run = []; };
      for (const p of n.properties) { if (ts.isSpreadAssignment(p)) { end(); parts.push(ex(p.expression)); } else if (ts.isShorthandPropertyAssignment(p)) run.push(`${key(p.name.text)}: ${id(p.name)}`); else if (ts.isMethodDeclaration(p)) run.push(`${key(p.name.text)}: ${lam(p)}`); else if (ts.isPropertyAssignment(p)) run.push(`${ts.isComputedPropertyName(p.name) ? ex(p.name.expression) : ts.isNumericLiteral(p.name) ? p.name.text : key(p.name.text)}: ${ex(p.initializer)}`); else die(p, 'property'); }
      end(); return !parts.length ? '{}' : parts.length === 1 && !n.properties.some(ts.isSpreadAssignment) ? parts[0] : `_merge([${parts.join(', ')}])`; }
    case K.ConditionalExpression: return `(${ex(n.whenTrue)} if ${cond(n.condition)} else ${ex(n.whenFalse)})`;
    case K.PrefixUnaryExpression: if (n.operator === K.ExclamationToken) return `(not ${cond(n.operand)})`; if (n.operator === K.MinusToken) return `(-${ex(n.operand)})`; if (n.operator === K.PlusToken) return `_num(${ex(n.operand)})`; // falls through
    case K.PostfixUnaryExpression: { const p = place(n.operand); if (!p) die(n, 'count in an expression'); return `_inc(${p[0]}, ${p[1]}, ${n.operator === K.PlusPlusToken ? 1 : -1}, ${n.kind === K.PostfixUnaryExpression})`; }
    case K.BinaryExpression: { const o = n.operatorToken.kind, l = n.left, r = n.right;
      if (o === K.EqualsToken) { const p = place(l); if (!p) die(n, 'assignment in an expression'); return `_setk(${p[0]}, ${p[1]}, ${ex(r)})`; }
      if (EQ.has(o)) { const e = eq(l, r); return o === K.ExclamationEqualsEqualsToken || o === K.ExclamationEqualsToken ? (e[0] === '(' && / == /.test(e) && !/ is /.test(e) && e.split(' == ').length === 2 ? e.replace(' == ', ' != ') : `(not ${e})`) : e; }
      if (CMP.has(o)) return num(l) && num(r) ? `(${ex(l)} ${CMP.get(o)} ${ex(r)})` : `${{ '<': '_lt', '>': '_gt', '<=': '_le', '>=': '_ge' }[CMP.get(o)]}(${ex(l)}, ${ex(r)})`;
      if (o === K.InKeyword) return `${ex(r)}.has(${ex(l)})`;
      if (o === K.AmpersandAmpersandToken || o === K.BarBarToken || o === K.QuestionQuestionToken) {
        if (isBool(n)) return cond(n); const and = o === K.AmpersandAmpersandToken, nn = o === K.QuestionQuestionToken;
        if (isBool(l) && and) return `(${ex(r)} if ${ex(l)} else false)`;
        if (pure(l)) { const t = nn ? `(${ex(l)} != null)` : cond(l); return and ? `(${ex(r)} if ${t} else ${ex(l)})` : `(${ex(l)} if ${t} else ${ex(r)})`; }
        const h = and ? '_and' : nn ? '_nn' : '_or'; if (small(r)) return `${h}(${ex(l)}, ${ex(r)})`; const L = ex(l), B = sub(() => put(ex(r))); if (B.length > 1) { const v = `_f${++tmp}`; put(`var ${v} = func():`); B.slice(0, -1).forEach((x) => put('\t' + x)); put(`\treturn ${B.at(-1)}`); return `${h}L(${L}, ${v})`; } return `${h}L(${L}, func(): return ${B[0]})`; }
      if (o === K.PlusToken) return isStr(n) ? `(S(${ex(l)}) + S(${ex(r)}))` : `(${isBool(l) ? `int(${ex(l)})` : ex(l)} + ${isBool(r) ? `int(${ex(r)})` : ex(r)})`;
      const N = (x) => (isBool(x) ? `int(${ex(x)})` : ex(x)); if (o === K.SlashToken) return `(float(${ex(l)}) / ${ex(r)})`; const op = { [K.MinusToken]: '-', [K.AsteriskToken]: '*', [K.PercentToken]: '%', [K.AmpersandToken]: '&', [K.BarToken]: '|', [K.LessThanLessThanToken]: '<<' }[o]; if (op) return `(${N(l)} ${op} ${N(r)})`; return die(n, 'operator'); }
    default: return die(n, 'expression ' + K[n.kind]);
  }
}
// ---------- statements ----------
let tail = null; // the lines of the `finally` around us
const ret = (e) => { const v = e ? (fnStack.test ? cond(e) : null) : null;
  if (tail) { if (e) { const t = `_r${++tmp}`; put(`var ${t} = ${v ?? ex(e)}`); const h = tail; tail = null; h(); tail = h; put(`return ${t}`); } else { const h = tail; tail = null; h(); tail = h; put('return'); } return; }
  if (e && !fnStack.test) { const s = strip(e); if (ts.isConditionalExpression(s) && false) return; } put(e ? `return ${v ?? ex(e)}` : 'return'); };
const setLocal = (b, v) => { const s = ck.getSymbolAtLocation(b), l = names.get(s); put(boxed.has(s) ? `var ${l} = [${v}]` : `var ${l} = ${v}`); };
function unpack(pat, src) {
  if (ts.isIdentifier(pat)) return setLocal(pat, src);
  pat.elements.forEach((e, i) => { if (ts.isOmittedExpression(e)) return; let v; if (ts.isObjectBindingPattern(pat)) { if (e.dotDotDotToken) die(e, 'rest'); v = `${src}.get(${key((e.propertyName || e.name).text)})`; } else v = `_at(${src}, ${i})`;
    if (e.initializer) v = `_nn(${v}, ${ex(e.initializer)})`; unpack(e.name, v); });
}
function assign(n) { // an assignment as a statement
  const o = n.operatorToken.kind, r = strip(n.right);
  if (ts.isArrayLiteralExpression(n.left)) { const t = `_t${++tmp}`; put(`var ${t} = ${ex(r)}`); n.left.elements.forEach((e, i) => { const p = place(e); put(p ? `${p[0]}[${p[1]}] = ${t}[${i}]` : `${id(e)} = ${t}[${i}]`); }); return; }
  let v; if (o === K.EqualsToken && ts.isBinaryExpression(r) && r.operatorToken.kind === K.EqualsToken) { const t = `_t${++tmp}`; let last = r; const all = []; while (ts.isBinaryExpression(last) && last.operatorToken.kind === K.EqualsToken) { all.push(last.left); last = strip(last.right); } put(`var ${t} = ${ex(last)}`); for (const x of all.reverse()) { const p = place(x); put(p ? `${p[0]}[${p[1]}] = ${t}` : `${id(x)} = ${t}`); } v = t; } else v = ex(n.right);
  const op = { [K.EqualsToken]: '=', [K.PlusEqualsToken]: '+=', [K.MinusEqualsToken]: '-=', [K.AsteriskEqualsToken]: '*=', [K.BarEqualsToken]: '|=' }[o]; if (!op) die(n, 'assignment'); const p = place(n.left); put(p ? `${p[0]}[${p[1]}] ${op} ${v}` : `${id(n.left)} ${op} ${v}`);
}
function xs(n) { n = strip(n); // an expression as a statement
  if (ts.isBinaryExpression(n)) { const o = n.operatorToken.kind; if (o === K.CommaToken) { xs(n.left); xs(n.right); return; } if (o >= K.FirstAssignment && o <= K.LastAssignment) return assign(n); if (o === K.AmpersandAmpersandToken) { put(`if ${cond(n.left)}:`); block(() => xs(n.right)); return; } if (o === K.BarBarToken) { put(`if not ${cond(n.left)}:`); block(() => xs(n.right)); return; } }
  if ((ts.isPrefixUnaryExpression(n) || ts.isPostfixUnaryExpression(n)) && n.operator !== K.ExclamationToken) { const p = place(n.operand); put(`${p ? `${p[0]}[${p[1]}]` : id(n.operand)} ${n.operator === K.PlusPlusToken ? '+=' : '-='} 1`); return; }
  if (ts.isConditionalExpression(n)) { put(`if ${cond(n.condition)}:`); block(() => xs(n.whenTrue)); put('else:'); block(() => xs(n.whenFalse)); return; }
  if (ts.isCallExpression(n) && inlineEach(n)) { const f = n.arguments[0], list = ex(n.expression.expression), save = [fnStack, tail]; fnStack = { fn: f, each: true }; tail = null; const [p, q] = f.parameters; const one = ts.isIdentifier(p.name) && !boxed.has(ck.getSymbolAtLocation(p.name)), v = one ? names.get(ck.getSymbolAtLocation(p.name)) : `_e${++tmp}`, qi = q && names.get(ck.getSymbolAtLocation(q.name)); if (qi) put(`var ${qi} = -1`);
    put(`for ${v} in ${list}:`); block(() => { if (qi) put(`${qi} += 1`); if (!one) unpack(p.name, v); if (ts.isBlock(f.body)) f.body.statements.forEach(st); else xs(f.body); }); [fnStack, tail] = save; return; }
  put(ex(n));
}
const decl = (d) => { if (!d.initializer) return setLocal(d.name, 'null'); const r = strip(d.initializer);
  if (ts.isIdentifier(d.name) && isFn(r) && boxed.has(ck.getSymbolAtLocation(d.name))) { setLocal(d.name, 'null'); put(`${names.get(ck.getSymbolAtLocation(d.name))}[0] = ${lam(r)}`); return; }
  if (ts.isIdentifier(d.name)) return setLocal(d.name, ex(r)); const t = `_t${++tmp}`; put(`var ${t} = ${ex(r)}`); unpack(d.name, t); };
let loopInc = null;
function st(n) {
  switch (n.kind) {
    case K.VariableStatement: n.declarationList.declarations.forEach(decl); return; case K.ExpressionStatement: xs(n.expression); return; case K.EmptyStatement: return; case K.Block: n.statements.forEach(st); return;
    case K.ReturnStatement: if (fnStack.each) { if (n.expression && !small(n.expression)) xs(n.expression); put('continue'); } else ret(n.expression); return;
    case K.IfStatement: put(`if ${cond(n.expression)}:`); block(() => st(n.thenStatement)); if (n.elseStatement) { put('else:'); block(() => st(n.elseStatement)); } return;
    case K.BreakStatement: put('break'); return; case K.ContinueStatement: if (loopInc) loopInc(); put('continue'); return;
    case K.FunctionDeclaration: { const s = ck.getSymbolAtLocation(n.name), l = names.get(s); if (boxed.has(s)) { put(`var ${l} = [null]`); put(`${l}[0] = ${lam(n)}`); } else put(`var ${l} = ${lam(n)}`); return; }
    case K.ForInStatement: case K.ForOfStatement: { const b = n.initializer.declarations[0].name, s = loopInc, e = fnStack; loopInc = null; if (e.each) fnStack = { ...e }; const one = ts.isIdentifier(b) && !boxed.has(ck.getSymbolAtLocation(b)), v = one ? names.get(ck.getSymbolAtLocation(b)) : `_e${++tmp}`; put(`for ${v} in _it(${ex(n.expression)}):`); block(() => { if (!one) unpack(b, v); st(n.statement); }); loopInc = s; fnStack = e; return; }
    case K.ForStatement: { const s = loopInc; if (n.initializer) { if (ts.isVariableDeclarationList(n.initializer)) n.initializer.declarations.forEach(decl); else xs(n.initializer); } put(`while ${n.condition ? cond(n.condition) : 'true'}:`); loopInc = n.incrementor ? () => xs(n.incrementor) : null; block(() => { st(n.statement); if (n.incrementor) xs(n.incrementor); }); loopInc = s; return; }
    case K.WhileStatement: { const s = loopInc; loopInc = null; put(`while ${cond(n.expression)}:`); block(() => st(n.statement)); loopInc = s; return; }
    case K.SwitchStatement: { put(`match ${ex(n.expression)}:`); ind++; let labels = []; for (const c of n.caseBlock.clauses) { labels.push(ts.isDefaultClause(c) ? '_' : ex(c.expression)); if (!c.statements.length) continue; put(`${labels.includes('_') ? '_' : labels.join(', ')}:`); labels = []; block(() => c.statements.forEach((x) => { const l = ts.isBlock(x) ? x.statements : [x]; l.forEach((y) => { if (!ts.isBreakStatement(y)) st(y); }); })); } if (!buf.length) put('pass'); ind--; return; }
    case K.TryStatement: { const o = tail; if (n.finallyBlock) { const h = () => n.finallyBlock.statements.forEach(st); tail = h; n.tryBlock.statements.forEach(st); tail = o; const last = n.tryBlock.statements.at(-1); if (!last || !ts.isReturnStatement(last)) h(); } else n.tryBlock.statements.forEach(st); return; }
    default: die(n, 'statement ' + K[n.kind]);
  }
}
// ---------- file ----------
const out = [], boot = [];
function func(name, f) { analyse(f); buf = []; ind = 1; fnStack = { fn: f }; tail = null; loopInc = null; const ps = [];
  for (const p of f.parameters) { if (ts.isIdentifier(p.name)) { const s = ck.getSymbolAtLocation(p.name), l = names.get(s), b = boxed.has(s), v = b ? `${l}_p` : l; ps.push(`${v} = null`); if (p.initializer) put(`if ${v} == null: ${v} = ${ex(p.initializer)}`); if (b) put(`var ${l} = [${v}]`); } else { const t = `_a${++tmp}`; ps.push(`${t} = null`); if (p.initializer) put(`if ${t} == null: ${t} = ${ex(p.initializer)}`); unpack(p.name, t); } }
  if (ts.isBlock(f.body)) f.body.statements.forEach(st); else ret(f.body); if (!/^\treturn /.test(buf.at(-1) || '')) put('return null'); out.push(`static func ${name}(${ps.join(', ')}) -> Variant:`, ...buf.map((l) => (/^\t+return$/.test(l) ? l + ' null' : l))); }
for (const m of MODS) { out.push(`# ---------- ${m}.js ----------`);
  for (const s of prog.getSourceFile(path.join(SRC, m + '.js')).statements) {
    if (ts.isFunctionDeclaration(s)) func(G.get(ck.getSymbolAtLocation(s.name)).name, s);
    else if (ts.isVariableStatement(s)) for (const d of s.declarationList.declarations) { const g = G.get(ck.getSymbolAtLocation(d.name)); if (g.kind === 'fn') { func(g.name, d.initializer); continue; }
      out.push(`static var ${g.name}`); analyse(d); buf = []; ind = 1; fnStack = { fn: d }; tail = null; const r = strip(d.initializer);
      if (ts.isObjectLiteralExpression(r) && r.properties.some((p) => ts.isMethodDeclaration(p) || (ts.isPropertyAssignment(p) && isFn(p.initializer)))) { // a table of functions: each one a function of its own
        put(`${g.name} = {}`); const fns = []; for (const p of r.properties) { if (ts.isSpreadAssignment(p)) put(`${g.name}.merge(${ex(p.expression)}, true)`); else { const k = p.name.text, f = ts.isMethodDeclaration(p) ? p : p.initializer; if (isFn(f)) { const nm = take(`${g.name}_${k}`, m); fns.push([nm, f]); put(`${g.name}[${key(k)}] = ${nm}`); } else put(`${g.name}[${key(k)}] = ${ex(f)}`); } } boot.push(...buf); for (const [nm, f] of fns) func(nm, f);
      } else { put(`${g.name} = ${ex(r)}`); boot.push(...buf); } }
    else if (!ts.isImportDeclaration(s) && !ts.isExportDeclaration(s)) die(s, 'top level');
  } }
const text = `# MADE BY tools/godot-engine/js2gd.mjs FROM packages/game-engine/src. DO NOT EDIT: change the JavaScript and run it again.\n${fs.readFileSync(path.join(here, 'prelude.gd'), 'utf8')}\nstatic var _up = false\nstatic func boot():\n\tif _up: return\n\t_up = true\n${boot.join('\n')}\n${out.join('\n')}\n`;
fs.writeFileSync(process.argv[2], text); console.log(process.argv[2], text.split('\n').length, 'lines', G.size, 'names');
