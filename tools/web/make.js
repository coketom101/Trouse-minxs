const fs=require('fs');const {make}=require('./gml2js.js');const R='/tmp/tm/out/TrouserAndMinx',B='/tmp/tm/build';
const eng=fs.readFileSync(__dirname+'/engine.js','utf8');
const builtins=new Set([...eng.matchAll(/(?:const|let|,|function)\s*([a-z][A-Za-z0-9_]*)(?==|\()/g)].map(m=>m[1]));['x','y','id','depth','visible','persistent','object_index','sprite_index','image_index','image_speed','image_xscale','image_yscale','image_angle','image_blend','image_alpha'].forEach(k=>builtins.delete(k));
['step','all','find','hit','box','run','draw','tick','pic','css','mem','cam','view','frame','insts','grid','clip','typing','keys','btn','dev','img','ini','wheel','room','sheet','pos','playing','touched','late','tap','dyn','isa','dcol','galpha','refresh','unlock','te','tq','mq','mp','kp','kq','nid','ac','cx','cv','ov','ovt','ovi','inif','tints','bufs'].forEach(k=>builtins.delete(k));
const meta=JSON.parse(fs.readFileSync(B+'/meta.json')),spr=JSON.parse(fs.readFileSync(B+'/sprites.json'));
let {js,problems}=make(R,builtins,meta);
const ambient=new Set(['x','y','depth','sprite_index','image_index','image_speed','image_xscale','image_yscale','image_angle','image_blend','image_alpha','object_index','keyboard_string']);
problems=problems.filter(p=>!/: _/.test(p)&&!ambient.has(p.split(': ')[1].split(' in ')[0]));if(problems.length)console.log(problems.join('\n'));
js=js.replace(/\n(\w+)\(self\)\{/g,m=>m);let cur='';js=js.replace(/\$ev\.(\w+)=\{([\s\S]*?)\n\},\};/g,(m,o)=>{return m.replace(/event_inherited \( self \)/g,()=>`$ev[OBJ.${o}.parent].Create_0(self)`)});
if(js.includes('event_inherited'))console.log('inherit left');
const names=[...Object.keys(spr),...Object.keys(meta.objects),...meta.rooms.map(r=>r[0])],snd={};for(const n of fs.readdirSync(R+'/sounds')){const f=fs.readdirSync(R+'/sounds/'+n).find(z=>!z.endsWith('.yy'));snd[n]=fs.readFileSync(`${R}/sounds/${n}/${f}`).toString('base64')}
snd.musTheme=fs.readFileSync(B+'/mus_web.wav').toString('base64');const pics={};for(const n in spr)pics[n]=Array.from({length:spr[n].n},(_,i)=>'data:image/webp;base64,'+fs.readFileSync(`${B}/webp/${n}_${i}.webp`).toString('base64'));
const html=`<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Trouser &amp; Minx</title><meta name="claude:search" content="Trouser &amp; Minx, a colourful side-scrolling platform game in the browser. Run, jump and throw stars as Trouser, drag and draw blocks as Minx the cat, and build your own levels in a level maker like Mario Maker. Works with a keyboard and mouse or with thumb buttons on a phone."><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><style>
html,body{margin:0;height:100%;background:#2b2140;overflow:hidden;touch-action:none;overscroll-behavior:none;-webkit-user-select:none;user-select:none}
#c{position:fixed;left:50%;top:50%;transform:translate(-50%,-50%);width:min(100vw,177.78vh);width:min(100dvw,177.78dvh);aspect-ratio:16/9;touch-action:none;cursor:none;display:block}
.turn #c{width:min(100dvh,177.78dvw);transform:translate(-50%,-50%) rotate(90deg)}
#ov{display:none;position:fixed;inset:0;background:#2b2140cc;align-items:flex-start;justify-content:center;padding:5vh 16px;z-index:2;font:600 17px system-ui,sans-serif}
#ov>div{background:#fffaf0;color:#2b2140;border-radius:16px;padding:16px;width:min(460px,100%);display:grid;gap:10px;box-sizing:border-box}
#ovi{font:16px ui-monospace,monospace;padding:12px;border:3px solid #2b2140;border-radius:10px;min-width:0;background:#fff;color:#2b2140;user-select:text;-webkit-user-select:text}
#ovb{font:700 18px system-ui;padding:12px;border:0;border-radius:10px;background:#0d7f7b;color:#fff}
#ovi:focus-visible,#ovb:focus-visible{outline:3px solid #7e57e8;outline-offset:2px}
</style></head><body><canvas id="c" width="1920" height="1080"></canvas><div id="ov"><div><label id="ovt" for="ovi"></label><input id="ovi" autocomplete="off"><button id="ovb">OK</button></div></div><script>
const SPR=${JSON.stringify(spr)},OBJ=${JSON.stringify(meta.objects)},ROOMS=${JSON.stringify(meta.rooms)},PICS=${JSON.stringify(pics)},SND=${JSON.stringify(snd)};
${names.map(n=>`const ${n}='${n}';`).join('')}${Object.keys(snd).map(n=>`const ${n}='${n}';`).join('')}
${eng}
${js}
const turn=()=>document.body.classList.toggle('turn',matchMedia('(pointer:coarse)').matches&&innerHeight>innerWidth);addEventListener('resize',turn);turn();
(async()=>{for(const n in PICS)img[n]=await Promise.all(PICS[n].map(u=>new Promise(r=>{const i=new Image();i.onload=()=>r(i);i.src=u})));
gotoRoom('rmBoot');window.$ready=true;if(/[?&]step/.test(location.search))return;let last=performance.now(),acc=0;const loop=t=>{requestAnimationFrame(loop);acc=Math.min(acc+t-last,60);last=t;while(acc>=16.6){tick();acc-=1000/60}};requestAnimationFrame(loop)})();
</script></body></html>`;
fs.writeFileSync('/tmp/tm/out/play.html',html);fs.writeFileSync(B+'/game.js',js);console.log('html',(html.length/1e6).toFixed(1)+'MB');
