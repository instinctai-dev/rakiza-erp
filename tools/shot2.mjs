import { spawn } from 'node:child_process'; import { writeFileSync } from 'node:fs';
const chrome = spawn('google-chrome', ['--headless=new','--no-sandbox','--disable-gpu','--remote-debugging-port=9334','--window-size=1366,1900','about:blank'],{stdio:'ignore'});
const sleep=(ms)=>new Promise(r=>setTimeout(r,ms)); let tg; for(let i=0;i<40;i++){try{tg=await(await fetch('http://127.0.0.1:9334/json')).json();if(tg.length)break}catch{}await sleep(250)}
const ws=new WebSocket(tg.find(t=>t.type==='page').webSocketDebuggerUrl); await new Promise(r=>ws.onopen=r); let id=0;const p=new Map();const errs=[];
ws.onmessage=m=>{const d=JSON.parse(m.data);if(d.id&&p.has(d.id)){p.get(d.id)(d);p.delete(d.id)}else if(d.method==='Runtime.exceptionThrown')errs.push(JSON.stringify(d.params.exceptionDetails.text))};
const send=(m,pr={})=>new Promise(r=>{const i=++id;p.set(i,r);ws.send(JSON.stringify({id:i,method:m,params:pr}))});
await send('Runtime.enable');await send('Page.enable');
const shot=async n=>{const r=await send('Page.captureScreenshot',{format:'png'});writeFileSync(`/tmp/site-${n}.png`,Buffer.from(r.result.data,'base64'))};
await send('Page.navigate',{url:'http://localhost:8099/site/index.html'});await sleep(1500);await shot('light-ar');
await send('Runtime.evaluate',{expression:"document.getElementById('theme').click();document.getElementById('lang').click()"});await sleep(900);await shot('dark-en');
console.log('errors',errs);chrome.kill();process.exit(0);
