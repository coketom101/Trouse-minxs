// injected in page: plays a level for real (enemies on, Minx by hand)
window.bot=function*(i,s,lv){$g.play_mode='story';$g.story_num=i;$g.level=$g.story[i];gotoRoom('rmPlay');
 const press=(k,on)=>{if(on&&!keys[k])kq.push(k);keys[k]=on?1:0};const O=()=>$ob('oGame'),T=()=>$ob('oTrouser');
 const tasks=[];const R=lv.rows,S=lv.solved,H=R.length,W=R[0].length;
 for(const[a,b]of lv.moves)tasks.push({k:'m',a,b});for(const c of lv.magicCells)tasks.push({k:'p',b:c});tasks.sort((p,q)=>p.b[0]-q.b[0]);
 let cur=null,st=0,busy=0;
 const glide=(x,y,v)=>{const X=x-cam[0],Y=y-cam[1],d=dev[0],l=Math.hypot(X-d.x,Y-d.y);if(l<=v){d.x=X;d.y=Y;return true}d.x+=(X-d.x)/l*v;d.y+=(Y-d.y)/l*v;return false};
 const minx=()=>{const inv=c=>c[0]*64+40<cam[0]+1270&&c[0]*64>cam[0]-30&&c[1]*64+32-cam[1]>5;
  if(!cur){const j=tasks.findIndex(t=>inv(t.b)&&(t.k=='p'?t.b[0]*64<T().x+430:inv(t.a)));if(j<0||tasks.slice(0,j).length>3)return;cur=tasks.splice(j,1)[0];st=0}
  const C=c=>[c[0]*64+32,c[1]*64+32];
  if(cur.k=='p'){if(st==0&&glide(...C(cur.b),45)){btn[0][1]=1;st=1}else if(st>=1){glide(...C(cur.b),45);if(++st>4){btn[0][1]=0;cur=null}}}
  else{if(st==0){if(glide(...C(cur.a),60)){btn[0][1]=1;st=1}}else if(st<3){st++;glide(...C(cur.a),60)}else{glide(...C(cur.b),40);if(st==3){st=4}const t=C(cur.b);const h=all('oBlock').find(z=>z.held);if(!h||(h.x==cur.b[0]*64&&h.y==cur.b[1]*64)){btn[0][1]=0;cur=null}else if(st++>200){btn[0][1]=0;cur=null}}}};
 let cd=0;const shoot=()=>{const t=T();press(88,false);if(cd-->0)return;if(all('oEnemy').some(e=>{const d=(e.x-t.x)*t.face;return d>0&&d<430&&e.y-t.y>-40&&e.y-t.y<45})){press(88,true);cd=16}};
 for(let w=0;w<(lv.wait||0);w++){minx();yield}
 for(const[d,j,f,da]of s)for(let q=0;q<f;q++){while(O().freeze>1&&O().state=='play'){minx();yield}press(37,d<0);press(39,d>0);press(32,j);press(16,da&&q==0);shoot();minx();yield;if(O().state!='play'||O().hearts<3&&!lv.go){for(const k of[16,32,37,39,88])keys[k]=0;btn[0][1]=0;return}}
 for(const k of[16,32,37,39,88])keys[k]=0;btn[0][1]=0};
