// A small stand-in for GameMaker's runner so the same GML can be played in a browser.
const VW=1280,VH=720,cv=document.getElementById('c'),mainx=cv.getContext('2d');let cx=mainx;
const noone=null,c_white=0xffffff,c_black=0,c_red=0x0000ff,c_yellow=0x00ffff,c_aqua=0xffff00,c_lime=0x00ff00,c_gray=0x808080,c_ltgray=0xc0c0c0;
const vk_left=37,vk_up=38,vk_right=39,vk_down=40,vk_space=32,vk_escape=27,vk_enter=13,vk_control=17,vk_shift=16,vk_backspace=8,vk_f11=122,mb_left=1,mb_right=2,cr_none=0;
const os_windows=0,os_android=4,os_ios=3,kbv_type_default=0,kbv_returnkey_done=0,kbv_autocapitalize_words=0,view_camera=[0],matrix_world=2;
let os_type=(matchMedia('(pointer:coarse)').matches||/[?&]touch/.test(location.search))?os_android:os_windows;
let room=null,nextRoom=null,frame=0,insts=[],grid=new Map(),cam=[0,0],dcol='#fff',view=[0,0],current_time=0;const $g={};let keyboard_string='';
// ---- helpers
const abs=Math.abs,sign=Math.sign,floor=Math.floor,ceil=Math.ceil,sin=Math.sin,max=Math.max,min=Math.min,clamp=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,t)=>a+(b-a)*t;
const round=v=>{const f=Math.floor(v),d=v-f;return d<.5?f:d>.5?f+1:(f%2?f+1:f)};
const random=n=>Math.random()*n,random_range=(a,b)=>a+Math.random()*(b-a),irandom_range=(a,b)=>a+Math.floor(Math.random()*(b-a+1)),randomise=()=>{};
const array_create=(n,v=0)=>Array(n).fill(v),array_length=a=>a.length,array_copy=(d,i,s,j,n)=>{for(let k=0;k<n;k++)d[i+k]=s[j+k]},array_push=(a,...v)=>{a.push(...v)},array_pop=a=>a.pop(),array_delete=(a,i,n)=>{a.splice(i,n)};
const string=v=>typeof v=='number'&&!Number.isInteger(v)?v.toFixed(2):String(v),string_length=s=>s.length,string_char_at=(s,i)=>s[i-1]||'',string_copy=(s,i,n)=>s.substr(i-1,n),string_pos=(a,b)=>b.indexOf(a)+1,string_digits=s=>s.replace(/\D/g,''),string_trim=s=>s.trim(),string_split=(s,d)=>s.split(d),string_format=(v,a,b)=>v.toFixed(b),ord=s=>s.charCodeAt(0),real=Number,is_undefined=v=>v===undefined;
const make_colour_rgb=(r,g,b)=>r|g<<8|b<<16,css=c=>`rgb(${c&255},${c>>8&255},${c>>16&255})`,merge_colour=(a,b,t)=>{const f=s=>Math.round(lerp(a>>s&255,b>>s&255,t))<<s;return f(0)|f(8)|f(16)};
// ---- saves
const mem={},LS={get(k){try{return localStorage.getItem('tm_'+k)??mem[k]??null}catch(e){return mem[k]??null}},set(k,v){mem[k]=v;try{localStorage.setItem('tm_'+k,v)}catch(e){}},del(k){delete mem[k];try{localStorage.removeItem('tm_'+k)}catch(e){}}};
let ini={},inif='';const ini_open=f=>{inif=f;ini=JSON.parse(LS.get(f)||'{}')},ini_read_real=(s,k,d)=>ini[s+'.'+k]??d,ini_write_real=(s,k,v)=>{ini[s+'.'+k]=v},ini_close=()=>LS.set(inif,JSON.stringify(ini));
const file_exists=f=>LS.get(f)!==null,file_delete=f=>LS.del(f),file_text_open_write=f=>({f,t:''}),file_text_open_read=f=>({f,t:LS.get(f),r:1}),file_text_write_string=(h,s)=>{h.t+=s},file_text_read_string=h=>h.t,file_text_close=h=>{if(!h.r)LS.set(h.f,h.t)};
// ---- small page for typing and sharing codes
const ov=document.getElementById('ov'),ovt=document.getElementById('ovt'),ovi=document.getElementById('ovi');let clip='',typing=false;
function sheet(title,val){ovt.textContent=title;ovi.value=val;ov.style.display='flex';ovi.focus();ovi.select()}
document.getElementById('ovb').onclick=()=>{ov.style.display='none';if(!typing)clip=ovi.value;typing=false};
ovi.oninput=()=>{if(typing)keyboard_string=ovi.value};
const clipboard_set_text=t=>{clip=t;try{navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}sheet('Your level code. Copy it and send it to a friend.',t)},clipboard_has_text=()=>{if(clip)return true;sheet('Put the level code here, press OK, then press Paste code again.','');return false},clipboard_get_text=()=>{const t=clip;clip='';return t};
const keyboard_virtual_show=()=>{if(os_type==os_android){typing=true;sheet('Name your level',keyboard_string)}},keyboard_virtual_hide=()=>{ov.style.display='none';typing=false};
// ---- input
const keys={},kq=[],kp={},btn=[{},{},{},{},{}],dev=[0,1,2,3,4].map(()=>({x:640,y:360})),mp={},touchIds=[null,null,null,null,null];let wheel=0,wheelNow=0;
const keyboard_check=k=>!!keys[k],keyboard_check_pressed=k=>!!kp[k],mouse_check_button=b=>!!btn[0][b],mouse_check_button_pressed=b=>!!mp[b],device_mouse_check_button=(d,b)=>!!btn[d][b],mouse_wheel_up=()=>wheelNow<0,mouse_wheel_down=()=>wheelNow>0;
const device_mouse_x_to_gui=d=>dev[d].x,device_mouse_y_to_gui=d=>dev[d].y,device_mouse_x=d=>dev[d].x+cam[0],device_mouse_y=d=>dev[d].y+cam[1];
const pos=(d,e)=>{const r=cv.getBoundingClientRect();if(document.body.classList.contains('turn')){dev[d].x=(e.clientY-r.top)/r.height*VW;dev[d].y=(r.right-e.clientX)/r.width*VH}else{dev[d].x=(e.clientX-r.left)/r.width*VW;dev[d].y=(e.clientY-r.top)/r.height*VH}};
addEventListener('keydown',e=>{if(ov.style.display=='flex')return;const k=e.keyCode;if(!e.repeat){keys[k]=1;kq.push(k)}if(k==8)keyboard_string=keyboard_string.slice(0,-1);else if(e.key.length==1&&!e.ctrlKey)keyboard_string+=e.key;if([32,37,38,39,40,8].includes(k)||(e.ctrlKey&&(k==83||k==90)))e.preventDefault()});
addEventListener('keyup',e=>{keys[e.keyCode]=0});addEventListener('blur',()=>{for(const k in keys)keys[k]=0});
const mq=[];cv.addEventListener('mousedown',e=>{unlock();pos(0,e);const b=e.button==2?2:1;btn[0][b]=1;mq.push(b);e.preventDefault();focus()});addEventListener('mouseup',e=>{btn[0][e.button==2?2:1]=0});addEventListener('mousemove',e=>{if(!touched)pos(0,e)});cv.addEventListener('contextmenu',e=>e.preventDefault());
cv.addEventListener('wheel',e=>{wheel+=e.deltaY;e.preventDefault()},{passive:false});let touched=false;
const tq=[];
cv.addEventListener('touchstart',e=>{touched=true;os_type=os_android;$g.touch_on=true;unlock();for(const t of e.changedTouches){const d=touchIds.indexOf(null);if(d<0)continue;touchIds[d]=t.identifier;pos(d,t);btn[d][1]=1;tq.push(d)}e.preventDefault()},{passive:false});
const te=e=>{for(const t of e.changedTouches){const d=touchIds.indexOf(t.identifier);if(d>=0){touchIds[d]=null;if(tq.includes(d))late.push(d);else btn[d][1]=0}}e.preventDefault()};const late=[];
cv.addEventListener('touchend',te,{passive:false});cv.addEventListener('touchcancel',te,{passive:false});
cv.addEventListener('touchmove',e=>{for(const t of e.changedTouches){const d=touchIds.indexOf(t.identifier);if(d>=0)pos(d,t)}e.preventDefault()},{passive:false});
// ---- sound
let ac=null,playing={},wantMusic=null;const bufs={};
function unlock(){if(ac){if(ac.state=='suspended')ac.resume();return}try{ac=new(window.AudioContext||webkitAudioContext)()}catch(e){return}for(const k in SND){const b=Uint8Array.from(atob(SND[k]),c=>c.charCodeAt(0));ac.decodeAudioData(b.buffer).then(x=>{bufs[k]=x;if(wantMusic==k){wantMusic=null;audio_play_sound(k,0,true)}}).catch(()=>{})}}
const audio_play_sound=(s,p,loop)=>{if(window.$slog)$slog.push([frame,s]);if(!ac||!bufs[s]){if(loop)wantMusic=s;return}const n=ac.createBufferSource(),g=ac.createGain();n.buffer=bufs[s];n.loop=loop;g.gain.value=loop?.4:.7;n.connect(g).connect(ac.destination);n.start();if(loop)playing[s]=n},audio_is_playing=s=>!!playing[s]||wantMusic==s,audio_stop_sound=s=>{if(wantMusic==s)wantMusic=null;playing[s]?.stop();delete playing[s]};
document.addEventListener('visibilitychange',()=>{if(ac)document.hidden?ac.suspend():ac.resume()});
// ---- drawing
const tints=new Map(),img={};
function pic(s,f,c){const S=SPR[s],i=((Math.floor(f)%S.n)+S.n)%S.n,a=img[s][i];if(c===c_white||c===undefined)return a;const k=s+i+'_'+c;let t=tints.get(k);if(!t){t=document.createElement('canvas');t.width=S.w;t.height=S.h;const q=t.getContext('2d');q.drawImage(a,0,0);q.globalCompositeOperation='multiply';q.fillStyle=css(c);q.fillRect(0,0,S.w,S.h);q.globalCompositeOperation='destination-in';q.drawImage(a,0,0);tints.set(k,t);if(tints.size>400)tints.delete(tints.keys().next().value)}return t}
let galpha=1;
const draw_sprite_ext=(s,f,x,y,xs,ys,r,c,a)=>{const S=SPR[s],p=pic(s,f,c);cx.globalAlpha=clamp(a,0,1);if(!r&&xs==1&&ys==1)cx.drawImage(p,x-S.ox,y-S.oy);else{cx.save();cx.translate(x,y);if(r)cx.rotate(-r*Math.PI/180);cx.scale(xs,ys);cx.drawImage(p,-S.ox,-S.oy);cx.restore()}cx.globalAlpha=galpha},draw_sprite=(s,f,x,y)=>draw_sprite_ext(s,f,x,y,1,1,0,c_white,galpha);
const draw_sprite_part_ext=(s,f,l,t,w,h,x,y,xs,ys,c,a)=>{cx.globalAlpha=a;cx.drawImage(pic(s,f,c),l,t,w,h,x,y,w*xs,h*ys);cx.globalAlpha=galpha};
const draw_self=i=>{if(i.sprite_index)draw_sprite_ext(i.sprite_index,i.image_index,i.x,i.y,i.image_xscale,i.image_yscale,i.image_angle,i.image_blend,i.image_alpha)};
const draw_set_colour=c=>{dcol=css(c);cx.fillStyle=cx.strokeStyle=dcol},draw_set_alpha=a=>{galpha=a;cx.globalAlpha=a};
const draw_roundrect_ext=(a,b,c,d,rx,ry,o)=>{cx.beginPath();cx.roundRect(a,b,c-a,d-b,rx/2);cx.fillStyle=dcol;o?cx.stroke():cx.fill()},draw_rectangle=(a,b,c,d,o)=>{cx.fillStyle=cx.strokeStyle=dcol;if(o)cx.strokeRect(a+.5,b+.5,c-a,d-b);else cx.fillRect(a,b,c-a+1,d-b+1)},draw_line=(a,b,c,d)=>{cx.strokeStyle=dcol;cx.lineWidth=1;cx.beginPath();cx.moveTo(a+.5,b+.5);cx.lineTo(c+.5,d+.5);cx.stroke()};
const sprite_get_width=s=>SPR[s].w,sprite_get_height=s=>SPR[s].h,sprite_get_xoffset=s=>SPR[s].ox,sprite_get_yoffset=s=>SPR[s].oy;
const K=1.5,base=(a,d,x,y)=>cx.setTransform(a*K,0,0,d*K,Math.round(x*K),Math.round(y*K));const matrix_build=(x,y,z,a,b,c,sx,sy)=>[x,y,sx,sy],matrix_build_identity=()=>[0,0,1,1],matrix_set=(_,m)=>base(m[2],m[3],m[0]-view[0],m[1]-view[1]);
const camera_set_view_pos=(c,x,y)=>{cam=[x,y]},display_set_gui_size=()=>{},gpu_set_texfilter=()=>{},window_set_cursor=()=>{},window_get_fullscreen=()=>!!document.fullscreenElement,window_set_fullscreen=f=>{try{f?document.documentElement.requestFullscreen():document.exitFullscreen()}catch(e){}},game_end=()=>{window.TMApp?TMApp.close():room_goto('rmTitle')};
// ---- instances
let nid=0;const STATIC=new Set(['oGround','oThin','oSpike']);
const isa=(o,t)=>{for(;o;o=OBJ[o].parent)if(o==t)return true;return false};
const find=(o,e)=>{for(;o;o=OBJ[o].parent)if($ev[o][e])return $ev[o][e]};
function instance_create_depth(x,y,d,o){const i={id:++nid,object_index:o,x,y,depth:d,sprite_index:OBJ[o].sprite,image_index:0,image_speed:1,image_xscale:1,image_yscale:1,image_angle:0,image_blend:c_white,image_alpha:1,persistent:OBJ[o].persistent,$dead:false};
 i.$step=find(o,'Step_0');i.$draw=find(o,'Draw_0');insts.push(i);if(STATIC.has(o)){const k=Math.floor(x/64)+','+Math.floor(y/64);(grid.get(k)||grid.set(k,[]).get(k)).push(i)}find(o,'Create_0')?.(i);return i}
const event_inherited=i=>{const s=curEv;const f=OBJ[s.o].parent;let o=f;for(;o;o=OBJ[o].parent)if($ev[o][s.e]){$ev[o][s.e](i);return}};let curEv={o:null,e:'Create_0'};
const event_user=(i,n)=>find(i.object_index,'Other_1'+n)?.(i),instance_destroy=(s,t)=>{(t||s).$dead=true};
const all=o=>insts.filter(i=>!i.$dead&&isa(i.object_index,o)),instance_exists=o=>o&&typeof o=='object'?!o.$dead:insts.some(i=>!i.$dead&&isa(i.object_index,o)),instance_find=(o,i)=>all(o)[i]||null,instance_number=o=>all(o).length,$ob=o=>insts.find(i=>!i.$dead&&i.object_index==o),$with=o=>o===null?[]:typeof o=='string'?all(o):[o];
function box(i,x,y){const S=SPR[i.sprite_index];if(!S)return null;const b=S.bbox,a=i.image_xscale,d=i.image_yscale;return[x+(b[0]-S.ox)*a,y+(b[1]-S.oy)*d,x+(b[2]+1-S.ox)*a,y+(b[3]+1-S.oy)*d]}
function hit(b,o,not){const chk=i=>{if(i===not||i.$dead||!isa(i.object_index,o))return false;const c=box(i,i.x,i.y);return c&&c[0]<b[2]&&c[2]>b[0]&&c[1]<b[3]&&c[3]>b[1]};
 if(o=='oSolid'||STATIC.has(o))for(let gx=Math.floor(b[0]/64);gx<=Math.floor((b[2]-.001)/64);gx++)for(let gy=Math.floor(b[1]/64);gy<=Math.floor((b[3]-.001)/64);gy++){const l=grid.get(gx+','+gy);if(l)for(const i of l)if(chk(i))return i}
 if(o!='oGround'&&o!='oSpike')for(const i of dyn)if(chk(i))return i;return null}
let dyn=[];const instance_place=(s,x,y,o)=>{const b=box(s,x,y);return b?hit(b,o,s):null},place_meeting=(s,x,y,o)=>!!instance_place(s,x,y,o),instance_position=(s,x,y,o)=>hit([x,y,x+.01,y+.01],o,null),position_meeting=(s,x,y,o)=>!!instance_position(s,x,y,o),collision_rectangle=(s,a,b,c,d,o,p,n)=>hit([a,b,c+1,d+1],o,n?s:null);
const room_goto=r=>{nextRoom=r},room_restart=()=>{nextRoom=room};
function gotoRoom(r){room=r;nextRoom=null;insts=insts.filter(i=>i.persistent);grid=new Map();cam=[0,0];refresh();const o=ROOMS.find(q=>q[0]==r)[1];instance_create_depth(0,0,0,o);refresh();if(nextRoom)gotoRoom(nextRoom)}
function refresh(){if(insts.some(i=>i.$dead))insts=insts.filter(i=>!i.$dead);dyn=insts.filter(i=>!STATIC.has(i.object_index))}
function run(e){for(const i of insts.slice())if(!i.$dead){const f=e=='Step_0'?i.$step:$ev[i.object_index][e]||find(i.object_index,e);f?.(i)}refresh()}
function tick(){frame++;current_time=frame*1000/60;for(const k in kp)delete kp[k];for(const k of kq.splice(0))kp[k]=1;for(const b in mp)delete mp[b];for(const b of mq.splice(0))mp[b]=1;for(const b in mp)if(!btn[0][b]){btn[0][b]=1;tap.push(b)}wheelNow=wheel;wheel=0;
 dyn=insts.filter(i=>!STATIC.has(i.object_index));
 run('Step_1');run('Step_0');run('Step_2');for(const b of tap.splice(0))btn[0][b]=0;tq.length=0;for(const d of late.splice(0))btn[d][1]=0;draw();if(nextRoom)gotoRoom(nextRoom)}
const tap=[];
function draw(){view=cam;base(1,1,0,0);cx.globalAlpha=1;cx.fillStyle='#2b2140';cx.fillRect(0,0,VW,VH);const L=insts.slice().sort((a,b)=>b.depth-a.depth||a.id-b.id);base(1,1,-cam[0],-cam[1]);
 for(const i of L){if(i.$draw)i.$draw(i);else if(i.sprite_index&&i.x>cam[0]-150&&i.x<cam[0]+VW+150&&i.y>cam[1]-150&&i.y<cam[1]+VH+150)draw_self(i)}
 view=[0,0];base(1,1,0,0);for(const e of['Draw_64','Draw_75'])for(const i of L)if(!i.$dead)find(i.object_index,e)?.(i)}
