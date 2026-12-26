const {chromium}=require('/tmp/pw/node_modules/playwright-core');(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});const p=await b.newPage({viewport:{width:1280,height:720}});
p.on('pageerror',e=>console.log('ERR',e.message,(e.stack||'').split('\n')[1]));p.on('console',m=>console.log('LOG',m.text()));
await p.goto('file:///tmp/tm/out/play.html?step');await p.waitForFunction('window.$ready',null,{timeout:20000});
const sn=async(n,k)=>{await p.evaluate(k=>{draw=()=>{};for(let i=0;i<k;i++)tick();draw=D},k);await snap(n);await p.evaluate(()=>{draw=()=>{}})};const snap=async n=>{const d=await p.evaluate(()=>{tick();return cv.toDataURL('image/jpeg',.92)});require('fs').writeFileSync('/tmp/tm/build/'+n+'.jpg',Buffer.from(d.split(',')[1],'base64'))};
const mode=process.argv[2]||'all',only=process.argv[3]?process.argv[3].split(',').map(Number):null;await p.evaluate(()=>{window.D=draw;draw=()=>{};for(let i=0;i<40;i++)tick();draw=D});if(mode!='logic')await snap('s_title');await p.evaluate(()=>{draw=()=>{}});
// replay solver inputs through the real game code on every level (enemies removed, blocks and magic where the solution puts them)
const L=JSON.parse(require('fs').readFileSync('/tmp/tm/build/levels.json')),sol=JSON.parse(require('fs').readFileSync('/tmp/tm/build/solutions.json'));
if(mode!='pics')for(let i=0;i<L.length;i++){if(only&&!only.includes(i))continue;const r=await p.evaluate(([l,s,i])=>{$g.play_mode='story';$g.story_num=i;$g.level=tm_level_from_rows(null,l.name,0,0,l.solved.map(r=>r.replace(/[EKY]/g,'.')));gotoRoom('rmPlay');const O=()=>$ob('oGame');
 let n=0;const press=(k,on)=>{if(on&&!keys[k])kq.push(k);keys[k]=on};outer:for(const[d,j,f,da]of s){for(let q=0;q<f;q++){press(37,d<0);press(39,d>0);press(32,!!j);press(16,!!da&&q==0);tick();n++;if(O().state!='play')break outer}}
 for(const k of[16,32,37,39])keys[k]=0;return[O().state,O().hearts,Math.round($ob('oTrouser').x/64),n]},[L[i],sol[i],i]);console.log(L[i].name,JSON.stringify(r))}
if(mode!='logic'){await p.evaluate(()=>{$g.unlocked=9;$g.best_stars=[3,3,2,3,1,2,3,2,1,0,0,0];$g.play_mode='story';gotoRoom('rmLevels')});await sn('s_levels',30);for(let i=0;i<L.length;i++){await p.evaluate(i=>{$g.play_mode='story';$g.level=$g.story[i];gotoRoom('rmPlay');for(let q=0;q<40;q++)tick()},i);await sn('s_l'+i,1)}
await p.evaluate(()=>{$g.play_mode='mine';$g.level=$g.story[1];gotoRoom('rmEditor');$g.message_t=0;tick()});await sn('s_ed',5)}
await b.close()})();
