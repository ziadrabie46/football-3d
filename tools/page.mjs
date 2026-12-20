// بيفتح الموقع الحقيقي في كروم ويتأكد إن اللعبة اشتغلت وصوت المعلق وصل
import { execSync } from 'node:child_process';
execSync('npm i --no-save --no-audit --no-fund playwright-core@1.49.0', { stdio: 'ignore' });
const { chromium } = (await import('playwright-core')).default;
const b = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const g = await (await b.newContext({ viewport: { width: 760, height: 351 } })).newPage(), t = Date.now(), sec = () => ((Date.now() - t) / 1000).toFixed(1);
g.on('console', m => { if (/error/i.test(m.text())) console.log('XX', m.text().slice(0, 200)); });
g.on('response', r => { if (/voice|clubs/.test(r.url())) console.log('ok ', r.status(), r.url().split('/').pop(), sec()); });
await g.goto('https://football-3d-xi.vercel.app/');
try { await g.waitForSelector('#load', { state: 'detached', timeout: 120000 }); console.log('ok  game opened', sec()); }
catch { console.log('XX not opened:', await g.textContent('#msg')); }
await g.waitForTimeout(8000);
const px = await g.screenshot(); console.log('ok  picture bytes', px.length);
await b.close();
