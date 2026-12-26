// physics replica of oTrouser, oMover and oCrumble; finds inputs from P to X.   node solve.js [i,j,..]
const fs=require('fs'),{Worker,isMainThread,parentPort,workerData}=require('worker_threads');
const rnd=v=>{const f=Math.floor(v),d=v-f;return d<.5?f:d>.5?f+1:(f%2?f+1:f)};
function solve(rows,ms,basic,nokick){const H=rows.length,W=rows[0].length,at=(c,r)=>c<0||r<0||c>=W||r>=H?'.':rows[r][c];
 const cells=(l,t,r,b,f)=>{for(let y=Math.floor(t/64);y<=Math.floor((b-1)/64);y++)for(let x=Math.floor(l/64);x<=Math.floor((r-1)/64);x++)if(f(x,y,at(x,y)))return true;return false};
 // moving platforms do not depend on the player, so work their paths out first
 const mov=[],P=[];rows.forEach((r,j)=>[...r].forEach((c,i)=>{if(c=='W'||c=='V')mov.push({x:i*64+32,y:j*64,hx:i*64+32,hy:j*64,up:c=='V',d:1,p:0});if(c=='P')P.push(i,j)}));const T=3600,path=mov.map(()=>[]);
 const mb=(x,y,q)=>cells(x-64,y,x+64,y+21,(a,b,c)=>'GBRQZD'.includes(c)||(c=='H'&&y<b*64+21&&y+21>b*64))||mov.some(n=>n!=q&&Math.abs(n.x-x)<128&&Math.abs(n.y-y)<21);
 for(let t=0;t<T;t++)mov.forEach((m,k)=>{const g0=(m.up?m.y-m.hy:m.x-m.hx)*m.d;m.p+=Math.max(.5,Math.min(2.5,(192-g0)/24));let n=Math.floor(m.p);m.p-=n;const s={x:m.x,y:m.y,d:m.d,n:0};
  while(n--){const nx=m.x+(m.up?0:m.d),ny=m.y+(m.up?m.d:0),g=(m.up?ny-m.hy:nx-m.hx)*m.d;if(g>192||mb(nx,ny,m)||nx<64||nx>W*64-64){m.d=-m.d;m.p=0;break}m.x=nx;m.y=ny;s.n++}path[k].push(s)});
 const bees=[];rows.forEach((r,j)=>[...r].forEach((c,i)=>{if(c!='Y')return;const hx=i*64+32,hy=(j+1)*64-8;let x=hx,f=-1,a=0;const p=[];for(let t=0;t<T;t++){a+=.35;if(Math.abs(x+1.6*f-hx)>160||cells(x+f*4-20,hy-32,x+f*4+19,hy-1,(a,b,c)=>c=='G'||c=='B'||c=='R'))f=-f;else x+=1.6*f;p.push([x,hy+Math.sin(a*.18)*10])}bees.push(p)}));
 const stung=s=>bees.some(p=>{const[x,y]=p[Math.min(s.t,T-1)];return Math.abs(x-s.x)<44&&s.y>y-38&&s.y-56<y+5});
 const solidc=(cr)=>(a,b,c)=>c=='G'||c=='B'||c=='Q'||c=='Z'||(c=='D'&&!cr['D'+a])||(c=='R'&&!(cr[a+','+b]<0));
 const solid=(s,x,y)=>cells(x-17,y-56,x+17,y,solidc(s.cr));
 const thin=(s,x,y)=>cells(x-17,y-56,x+17,y,(a,b,c)=>c=='H'&&y>b*64&&y-56<b*64+21)||s.mv.some(m=>Math.abs(m.x-x)<81&&y>m.y&&y-56<m.y+21);
 const g=(c,r)=>r>=0&&at(Math.max(0,Math.min(W-1,c)),Math.min(r,H-1))=='G';
 const hitR=(x,y,X0,Y0,X1,Y1)=>x+17>X0&&x-17<X1&&y>Y0&&y-56<Y1;
 const spike=(x,y)=>cells(x-17,y-56,x+17,y,(a,b,c)=>{if(c!='S')return false;const X=a*64,Y=b*64;if(g(a,b+1))return hitR(x,y,X+8,Y+30,X+56,Y+64);if(g(a,b-1)||at(a,b-1)=='H')return hitR(x,y,X+8,Y,X+56,Y+34);if(at(a-1,b)=='G')return hitR(x,y,X,Y+8,X+34,Y+56);if(at(a+1,b)=='G')return hitR(x,y,X+30,Y+8,X+64,Y+56);return hitR(x,y,X+8,Y+30,X+56,Y+64)});
 const spring=(x,y)=>cells(x-17,y-56,x+17,y,(a,b,c)=>c=='T'&&hitR(x,y,a*64+6,b*64+34,a*64+58,b*64+64));
 const exit=(x,y)=>cells(x-17,y-56,x+17,y+40,(a,b,c)=>c=='X'&&hitR(x,y,a*64+12,b*64-22,a*64+52,b*64+64));
 const floor=(s,x,y)=>solid(s,x,y+1)||(thin(s,x,y+1)&&!thin(s,x,y));
 const mx=(s,m)=>{const d=Math.sign(m);for(let i=0;i<Math.abs(m);i++){if(solid(s,s.x+d,s.y))return false;s.x+=d}return true};
 const my=(s,m)=>{const d=Math.sign(m);for(let i=0;i<Math.abs(m);i++){if(d>0?floor(s,s.x,s.y):solid(s,s.x,s.y-1))return false;s.y+=d}return true};
 const hasR=rows.some(r=>r.includes('R')),hasK=rows.some(r=>r.includes('N')),ports=[];rows.forEach((r,j)=>[...r].forEach((c,i)=>{if(c=='O')ports.push([i*64+32,(j+1)*64])}));
 function step(s,dir,now,held,dash){s={...s};
  // Begin Step: platforms, then crumbling blocks
  if(mov.length){s.mv=s.mv.map(m=>({...m}));path.forEach((p,k)=>{const q=p[Math.min(s.t,T-1)],m=s.mv[k];for(let i=0;i<q.n;i++){const ride=s.vsp>=0&&s.y==m.y&&Math.abs(s.x-m.x)<80;if(mov[k].up)m.y+=q.d;else m.x+=q.d;m.d=q.d;if(ride){if(!mov[k].up)mx(s,q.d);else if(q.d<0)my(s,-1);else if(!solid(s,s.x,s.y+1))s.y++}}})}
  s.t++;
  if(hasR){const c={...s.cr};for(const k in c){if(!k.includes(','))continue;if(c[k]>0){if(--c[k]==0)c[k]=-180}else if(c[k]<0){if(++c[k]==0){const[a,b]=k.split(',').map(Number);if(s.x+17>a*64&&s.x-17<a*64+64&&s.y>b*64&&s.y-56<b*64+64)c[k]=-10;else delete c[k]}}}
   cells(s.x-17,s.y-55,s.x+17,s.y+1,(a,b,ch)=>{if(ch=='R'&&!((a+','+b)in c))c[a+','+b]=31});s.cr=c}
  if(s.lock>0)s.lock--;else{s.hsp+=Math.max(-.9,Math.min(.9,dir*6-s.hsp));if(dir)s.face=dir}
  const fl=s.vsp>=0&&floor(s,s.x,s.y);if(fl){s.coy=6;s.cd=1}else s.coy--;s.jw=now?7:s.jw-1;
  let wall=0;if(!fl){if(solid(s,s.x+4,s.y))wall=1;else if(solid(s,s.x-4,s.y))wall=-1}
  s.vsp=Math.min(s.vsp+(held&&!fl&&Math.abs(s.vsp)<2.5?.4:.8),20);if(wall&&dir==wall&&s.vsp>3)s.vsp=3;
  if(s.jw>0&&s.coy>0){s.vsp=-18;s.hsp=Math.max(-6,Math.min(6,s.hsp));s.dt=0;s.jw=0;s.coy=0;s.spr=false}
  else if(s.jw>0&&wall&&!nokick){s.vsp=-18*.9;s.hsp=-wall*8;s.face=-wall;s.lock=9;s.dt=0;s.jw=0;s.spr=false}
  if(s.vsp<-6&&!held&&!s.spr)s.vsp=-6;
  if(s.dr>0)s.dr--;if(dash&&s.cd&&s.dr<=0){if(dir)s.face=dir;s.dt=10;s.dr=24;s.cd=0;s.lock=0}
  if(s.dt>0){s.dt--;s.vsp=0;s.py=0;s.spr=false;s.hsp=s.face*(s.dt>0?15:6)}
  s.px+=s.hsp;let m=rnd(s.px);s.px-=m;if(!mx(s,m)){s.hsp=0;s.px=0;s.dt=0}
  s.py+=s.vsp;m=rnd(s.py);s.py-=m;if(!my(s,m)){s.vsp=0;s.py=0;s.spr=false}
  s.x=Math.max(18,Math.min(W*64-18,s.x));if(spring(s.x,s.y)&&s.vsp>=0){s.vsp=-27;s.spr=true}
  if(hasK){cells(s.x-17,s.y-56,s.x+17,s.y,(a,b,c)=>{if(c=='N'&&!s.cr['N'+a]&&Math.abs(s.x-a*64-32)<35&&s.y>b*64+17&&s.y-56<b*64+47){s.cr={...s.cr,['N'+a]:1};s.keys=(s.keys||0)+1}});if(s.keys>0){const X=s.x+s.face*4;let da=-1;cells(X-17,s.y-56,X+17,s.y,(a,b,c)=>{if(c=='D'&&!s.cr['D'+a]){da=a;return true}});if(da>=0){s.keys--;s.cr={...s.cr,['D'+da]:1}}}}
  if(ports.length>1){if(s.pr>0)s.pr--;if(!(s.pr>0)){const i=ports.findIndex(([X,Y])=>s.x+17>X-24&&s.x-17<X+24&&s.y>Y-64&&s.y-56<Y-2);if(i>=0){[s.x,s.y]=ports[(i+1)%ports.length];s.px=s.py=0;s.pr=45}}}
  if(exit(s.x,s.y))s.win=true;else if(s.y>H*64+140||spike(s.x,s.y)||(process.env.BEES&&stung(s)))s.dead=true;return s}
 let ex;rows.forEach(r=>{if(r.includes('X'))ex=r.indexOf('X')});
 const s0={x:P[0]*64+32,y:(P[1]+1)*64,hsp:0,vsp:0,px:0,py:0,coy:0,jw:0,spr:false,face:1,lock:0,cd:1,dt:0,dr:0,t:0,cr:{},mv:mov.map(m=>({x:m.hx,y:m.hy}))};
 const seen=new Set(),buckets=new Map();const push=n=>{const k=Math.max(0,Math.round((ex*64-n.s.x)/48))+Math.round(n.t/(mov.length?14:6));(buckets.get(k)||buckets.set(k,[]).get(k)).push(n)};
 push({s:s0,p:null,a:null,t:0,h:0});let best=0,cnt=0;const t0=Date.now();
 const SD=+process.env.SEED||0;const acts=[];for(const d of[1,0,-1])for(const j of[0,1])acts.push([d,j,0]);if(!basic)acts.push([1,0,1],[-1,0,1],[1,1,1]);
 let z=SD*7919+1;const rn=()=>(z=(z*16807)%2147483647)/2147483647;if(SD)acts.sort(()=>rn()-.5);
 while(buckets.size&&Date.now()-t0<ms){const k=Math.min(...buckets.keys()),q=buckets.get(k),n=q.shift();if(!q.length)buckets.delete(k);cnt++;
  const fl=floor(n.s,n.s.x,n.s.y),near=!basic&&!nokick&&!fl&&(solid(n.s,n.s.x+20,n.s.y)||solid(n.s,n.s.x-20,n.s.y));
  for(const[dir,j,da]of acts){if(j&&!n.h&&!fl&&!near)continue;if(da&&(!n.s.cd||n.s.dr>1||fl))continue;let s=n.s,ok=true,f=0;const N=da?10:5;
   for(;f<N&&ok;){s=step(s,dir,j&&!n.h&&f==0,j,da&&f==0);f++;if(s.dead)ok=false;if(s.win)break}
   if(!ok)continue;best=Math.max(best,s.x);const m={s,p:n,a:[dir,j,f,da],t:n.t+f/5+(SD?rn()*2.5:0),h:j};if(s.win){const o=[],w=[];for(let z=m;z.p;z=z.p){o.unshift(z.a);if(z.a[3])w.unshift('dash@'+(z.p.s.x/64).toFixed(1)+','+(z.p.s.y/64).toFixed(1));else if(z.a[1]&&!z.p.h&&!floor(z.p.s,z.p.s.x,z.p.s.y))w.unshift('kick@'+(z.p.s.x/64).toFixed(1)+','+(z.p.s.y/64).toFixed(1))}return{ok:true,o,cnt,w}}
   const nm=s.mv.filter(m=>Math.abs(m.x-s.x)<450).map(m=>(m.x>>4)+'_'+(m.y>>4)+(m.d<0));const key=[s.x>>3,s.y>>3,Math.round(s.vsp/3),Math.round(s.hsp/3),j,s.spr,s.cd,s.dr>0,s.lock>0,nm.join('|'),hasR||hasK?Object.keys(s.cr).filter(k=>s.cr[k]<16).join('|'):'',s.pr>0].join();if(seen.has(key))continue;seen.add(key);push(m)}}
 return{ok:false,best:(best/64).toFixed(1),cnt,gave:buckets.size>0}}
if(!isMainThread)(()=>{const[l,i]=workerData;if(process.env.BASIC){const a=solve(l.solved,40000,process.env.BASIC=='1');parentPort.postMessage([i,a,null,a]);return}let a=l.solved.join().match(/[WV]/)?solve(l.solved,15000,true):{};if(!a.ok)a=solve(l.solved,40000);let b=null,c=null;if(l.solved.join()!=l.rows.join())b=solve(l.rows,20000,false,true);else c=solve(l.rows,12000,true);parentPort.postMessage([i,a,b,c])})()
else{const L=JSON.parse(fs.readFileSync('/tmp/tm/build/levels.json')),F=process.env.OUT||'/tmp/tm/build/solutions.json';let out=[];try{out=JSON.parse(fs.readFileSync(F))}catch(e){}const want=process.argv[2]?process.argv[2].split(',').map(Number):L.map((_,i)=>i);let q=want.slice();out.length=L.length;
 const go=()=>{if(!q.length)return;const i=q.shift();new Worker(__filename,{workerData:[L[i],i]}).on('message',([i,a,b,c])=>{out[i]=a.o||null;console.log(i,L[i].name,a.ok?'OK '+(a.o.reduce((s,z)=>s+z[2],0)/60).toFixed(1)+'s dashes '+a.o.filter(z=>z[3]).length:'STUCK at '+a.best+(a.gave?' gave up':''),b?(b.ok?'| ALSO passable without Minx and without wall jumps! '+b.w.join(' '):'| needs Minx (stops at col '+b.best+(b.gave?', gave up':'')+')'):'| run and jump only: '+(c.ok?'yes':'no, stops at '+c.best));fs.writeFileSync(F,JSON.stringify(out))}).on('error',e=>console.log(e)).on('exit',go)};for(let k=0;k<4;k++)go()}
