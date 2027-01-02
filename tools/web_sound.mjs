// Is the web build heard? node tools/web_sound.mjs <folder of the export> [seconds]   (needs playwright and a chromium: PW=.../playwright/index.js CH=.../chrome)
// Opens the game, taps, and measures the loudest sample on its way to the loudspeaker. Silent = exit 1. Run it before every web publish.
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path';
const dir = process.argv[2], secs = +(process.argv[3] || 60), { default: pw } = await import(process.env.PW || '/opt/npm-tools/node_modules/playwright/index.js');
const T = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' };
const srv = http.createServer((q, r) => { const f = path.join(dir, decodeURIComponent(q.url.split('?')[0]).replace(/\/$/, '/index.html')); fs.readFile(f, (e, b) => { r.writeHead(e ? 404 : 200, { 'content-type': T[path.extname(f)] || 'application/octet-stream' }); r.end(e ? '' : b); }); }).listen(0);
const b = await pw.chromium.launch({ executablePath: process.env.CH, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] }), p = await b.newPage({ viewport: { width: 800, height: 450 } });
p.on('pageerror', (e) => console.log('ERR', e.message.slice(0, 200)));
await p.addInitScript(() => {
  const W = window.__w = { peak: 0, out: [], starts: 0 }, con = AudioNode.prototype.connect, go = AudioBufferSourceNode.prototype.start;
  AudioNode.prototype.connect = function (d, ...a) { if (d === this.context.destination) { const n = this.context.createAnalyser(); con.call(this, n); W.out.push(n); } return con.call(this, d, ...a); };
  AudioBufferSourceNode.prototype.start = function (...a) { W.starts++; return go.apply(this, a); };
  const s = new Float32Array(2048); setInterval(() => { for (const n of W.out) { n.getFloatTimeDomainData(s); for (const v of s) W.peak = Math.max(W.peak, Math.abs(v)); } }, 30);
});
await p.goto(`http://127.0.0.1:${srv.address().port}/index.html`); let w = {};
for (let t = 0; t < secs && !(w.peak > 0.02 && w.starts > 8); t += 2) { await p.waitForTimeout(2000); await p.mouse.click(400, 225); w = await p.evaluate(() => ({ peak: +window.__w.peak.toFixed(4), starts: window.__w.starts })); }
console.log('WEB SOUND', JSON.stringify(w), w.peak > 0.02 ? 'heard' : 'SILENT'); await b.close(); srv.close(); process.exit(w.peak > 0.02 ? 0 : 1);
