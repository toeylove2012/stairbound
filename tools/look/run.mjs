import { chromium } from '/opt/node22/lib/node_modules/playwright/index.mjs'; import fs from 'fs';
const D=fs.readFileSync('data.json','utf8'),kit=fs.readFileSync('kit.js','utf8'),css=fs.readFileSync('kit.css','utf8'),scr=fs.readFileSync('screens.js','utf8');
const want=(process.argv[2]||'').split(',').filter(Boolean); fs.mkdirSync('out',{recursive:true});
fs.writeFileSync('p.html',`<meta charset=utf8><style>${css}</style><body></body><script>const D=${D};${kit}${scr}</script>`);
const b=await chromium.launch(),p=await b.newPage({viewport:{width:1600,height:900}}); p.on('pageerror',e=>console.log('ERR',e.message)); p.on('requestfailed',r=>console.log('MISS',r.url().slice(-60)));
await p.goto('file:///home/claude/mock/p.html'); const names=await p.evaluate(()=>Object.keys(SCR));
if(process.argv[3]){const z=await p.evaluate(()=>{for(const k in SCR)SCR[k]();SZ.add('btn 0 224 52');return [...SZ]});fs.writeFileSync('sizes.txt',z.join('\n'));console.log(z.length);await b.close();process.exit()} for(const n of names){if(want.length&&!want.includes(n))continue; await p.evaluate(n=>{document.body.innerHTML=SCR[n]()},n); await p.waitForLoadState('networkidle'); await p.evaluate(()=>document.fonts.ready); await p.waitForTimeout(250); await p.screenshot({path:`out/${n}.png`}); console.log(n)}
await b.close();
