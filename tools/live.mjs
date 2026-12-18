// فحص السيرفر المنشور: حسابات، أوضة بين اتصالين، تجديد الاتصال، 2 ضد 2، ونتيجة. بيمسح حساباته في الآخر
import WebSocket from 'ws';
const H=process.env.HOST||'https://football-3d-xi.vercel.app',U=H+'/api/g'; let bad=0; const ck=(n,c,x='')=>{console.log((c?'ok ':'XX ')+n+' '+x);if(!c)bad++};
const P=async b=>{const t=Date.now(),r=await(await fetch(U,{method:'POST',body:JSON.stringify(b)})).json();r.ms=Date.now()-t;return r}; const sleep=s=>new Promise(r=>setTimeout(r,s*1000));
const C=tk=>new Promise((ok,no)=>{const w=new WebSocket(U.replace('http','ws'));w.q=[];w.f=[];w.on('message',(d,b)=>{const m=b?{a:'bin',n:d.length}:JSON.parse(d),i=w.f.findIndex(x=>x[0]===m.a);i>=0?w.f.splice(i,1)[0][1](m):w.q.push(m)});w.get=(a,s=15)=>{const i=w.q.findIndex(m=>m.a===a);return i>=0?Promise.resolve(w.q.splice(i,1)[0]):new Promise((y,n)=>{w.f.push([a,y]);setTimeout(()=>n(Error('timeout '+a)),s*1000)})};w.s=x=>w.send(JSON.stringify(x));w.on('error',e=>no(e));w.on('close',c=>console.log('closed',c,Math.round((Date.now()-w.t)/1000)+'s'));w.on('open',async()=>{w.t=Date.now();w.s({a:'auth',tk,sq:{n:'t'}});await w.get('in');ok(w)})});
const p='chk'+Math.random(),A=[];
try{
 for(let i=0;i<4;i++){const r=await P({a:'reg',u:'chk'+Math.random().toString(36).slice(2,9),p});ck('reg',r.tk,(r.e||'')+r.ms+'ms');A.push(r)}
 let W=[];for(const a of A){W.push(await C(a.tk));await sleep(.7)}
 W[0].s({a:'mk',type:2});const r=await W[0].get('room');for(const i of [1,2,3]){let e;for(let k=0;k<8;k++){W[i].s({a:'jn',code:r.code});e=await Promise.race([W[i].get('room'),W[i].get('e')]);if(e.a==='room')break;W[i].close();await sleep(1.5);W[i]=await C(A[i].tk)}ck('join',e.a==='room',e.e||'')}
 const g=await Promise.all(W.map(w=>w.get('go')));ck('2v2 start',g.every(x=>x.a==='go'));
 W[0].s({a:'end',sc:[1,0]});W[2].s({a:'end',sc:[0,1]});W[1].s({a:'end',sc:[0,3]});W[3].s({a:'end',sc:[3,0]});ck('team',(await W[3].get('team')).sc.join()==='3,1');W.forEach(w=>w.close());
 let x=await C(A[0].tk),y=await C(A[1].tk);x.s({a:'q'});await x.get('wait');y.s({a:'q'});const go=await y.get('go');await x.get('go');ck('ranked pair',go.rank);
 let t=Date.now();for(let k=0;k<20;k++){x.send(Buffer.alloc(700));await y.get('bin');y.s({a:'d',d:{k:1}});await x.get('d')}ck('live',true,'round trip '+(Date.now()-t)/20+'ms');
 const t0=Date.now();let n=0,rn=[0,0],S=[x,y];const iv=setInterval(()=>{if(S[0].readyState===1){S[0].send(Buffer.alloc(700));n++}},50);
 while(Date.now()-t0<+(process.env.LONG||330)*1000){await sleep(1);for(const i of [0,1])if((Date.now()-S[i].t)/1000>235){for(let k=0;k<15;k++){const z=await C(A[i].tk);z.s({a:'re',code:go.code,tic:go.tic,soft:k<12});const e=await Promise.race([z.get('back'),z.get('lost')]);if(e.a==='back'){S[i]=z;rn[i]=k+1;break}z.close();await sleep(3)}}}
 clearInterval(iv);await sleep(1);const got=[S[1].q,y===S[1]?[]:y.q].flat().filter(m=>m.a==='bin').length;ck('long match',got>n*.97,`sent ${n} got ${got} renew tries ${rn}`);
 S[0].s({a:'end',sc:[2,0]});S[1].s({a:'end',sc:[0,2]});const q=await S[0].get('res');ck('ranked points',q.g===25);S.forEach(w=>w.close());
}catch(e){ck('stopped',false,e.message)}
for(const a of A)if(a.tk){const d=await P({a:'del',tk:a.tk,p});ck('cleanup',d.ok,d.e||'')} process.exit(bad?1:0);
