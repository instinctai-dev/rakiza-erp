// Dev helper: headless Chrome via CDP. Usage: node tools/shot.mjs <outdir>
import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync } from 'node:fs';
const out = process.argv[2] || '/tmp/shots'; mkdirSync(out, { recursive: true });
const chrome = spawn('google-chrome', ['--headless=new', '--no-sandbox', '--disable-gpu', '--remote-debugging-port=9333', '--window-size=1366,1500', 'about:blank'], { stdio: 'ignore' });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let targets; for (let i = 0; i < 40; i++) { try { targets = await (await fetch('http://127.0.0.1:9333/json')).json(); if (targets.length) break; } catch { /* wait */ } await sleep(250); }
const ws = new WebSocket(targets.find((t) => t.type === 'page').webSocketDebuggerUrl);
await new Promise((r) => (ws.onopen = r));
let id = 0; const pending = new Map(); const logs = [];
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { pending.get(d.id)(d); pending.delete(d.id); } else if (d.method === 'Runtime.exceptionThrown') logs.push('EXC ' + JSON.stringify(d.params.exceptionDetails.exception?.description || d.params.exceptionDetails.text)); else if (d.method === 'Runtime.consoleAPICalled' && d.params.type === 'error') logs.push('CONSOLE ' + d.params.args.map((a) => a.value || a.description).join(' ')); else if (d.method === 'Log.entryAdded' && d.params.entry.level === 'error') logs.push('LOG ' + d.params.entry.text + ' ' + (d.params.entry.url || '')); };
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const ev = async (expr) => (await send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true })).result?.result?.value;
await send('Runtime.enable'); await send('Page.enable'); await send('Log.enable');
const shot = async (name) => { const r = await send('Page.captureScreenshot', { format: 'png' }); writeFileSync(`${out}/${name}.png`, Buffer.from(r.result.data, 'base64')); };
const go = async (u) => { await send('Page.navigate', { url: u }); await sleep(1200); };
const click = (sel) => ev(`(()=>{const e=document.querySelector(${JSON.stringify(sel)});if(!e)return 'missing';e.click();return 'ok'})()`);
const base = 'http://localhost:8099/app/index.html';
await go(base); await ev(`localStorage.clear();sessionStorage.clear();localStorage.setItem('rk.lang','ar')`); await go(base);
await shot('01-login-ar');
console.log('demo click', await click('[data-role="admin"]')); await sleep(1500); await shot("02-dashboard-ar");
console.log('arfonts', await ev(`[...document.fonts].filter(f=>f.status==='loaded').map(f=>f.family+f.weight).join(',')`));
await ev(`location.hash='#/production'`); await sleep(700); await shot('03-production-ar');
console.log('add', await click('[data-action="add"]')); await sleep(400); await shot('04-form-ar');
await click('[data-action="mclose"]'); await ev(`document.querySelector('[data-action=lang]').click()`); await sleep(500); await shot('05-production-en');
await ev(`location.hash='#/dashboard'`); await sleep(600); await shot('06-dashboard-en');
await ev(`document.querySelector('[data-action=theme]').click()`); await sleep(1200); await shot('07-dashboard-dark');
// mobile
await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true });
await sleep(500); await shot('08-mobile-dark-en');
console.log('fonts', await ev(`[...document.fonts].filter(f=>f.status==='loaded').map(f=>f.family+f.weight).join(',')`));
console.log('title', await ev('document.title'), 'dir', await ev('document.documentElement.dir'));
console.log('errors', JSON.stringify(logs));
ws.close(); chrome.kill();
