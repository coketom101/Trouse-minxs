// Turns this project's GML into JavaScript (only the parts of GML the game uses).
const fs=require('fs'),path=require('path');
const KW=new Set('if else for while do until switch case default break continue return var function new true false undefined global static'.split(' '));
const SELF=new Set('place_meeting instance_place draw_self event_user event_inherited instance_destroy collision_rectangle instance_position position_meeting'.split(' '));
function lex(s){const o=[];const re=/\/\/[^\n]*|\/\*[\s\S]*?\*\/|"(?:[^"\\]|\\.)*"|\d+\.?\d*|[A-Za-z_]\w*|&&|\|\||[=!<>+\-*\/|&]=|\+\+|--|\s+|./g;let m;while(m=re.exec(s)){const t=m[0];if(/^\s+$/.test(t)){if(t.includes('\n'))o.push('\n');continue}if(t.startsWith('//')||t.startsWith('/*'))continue;o.push(t)}return o}
exports.make=function(root,builtins,meta){
 const scripts={},objs={};const rd=d=>fs.readdirSync(d).sort();
 for(const f of rd(root+'/scripts'))scripts[f]=fs.readFileSync(`${root}/scripts/${f}/${f}.gml`,'utf8');
 for(const o of rd(root+'/objects')){objs[o]={};for(const f of rd(`${root}/objects/${o}`))if(f.endsWith('.gml'))objs[o][f.slice(0,-4)]=fs.readFileSync(`${root}/objects/${o}/${f}`,'utf8')}
 const macros={},fns=new Set();
 for(const k in scripts){scripts[k]=scripts[k].replace(/^#macro\s+(\w+)\s+(.+?)(\s*\/\/.*)?$/gm,(_,a,b)=>{macros[a]=b;return''});for(const m of scripts[k].matchAll(/^function (\w+)/gm))fns.add(m[1])}
 const assets=new Set([...rd(root+'/sprites'),...rd(root+'/sounds'),...rd(root+'/rooms')]),objects=new Set(Object.keys(objs));
 const problems=[],reads={},writes=new Set();
 function comp(src,where){let t=lex(src);const loc=new Set();
  const T=t.filter(x=>x!='\n');
  for(let i=0;i<T.length;i++){if(T[i]=='var')loc.add(T[i+1]);if(T[i]=='function'){let j=i+1;if(T[j]!='(')j++;for(j++;T[j]!=')';j++)if(T[j]!=',')loc.add(T[j])}}
  const out=[];const nx=i=>{let j=i+1;while(t[j]=='\n')j++;return t[j]},pv=i=>{let j=i-1;while(t[j]=='\n')j--;return t[j]};
  for(let i=0;i<t.length;i++){const k=t[i],n=nx(i),p=pv(i);
   if(!/^[A-Za-z_]/.test(k)){out.push(k);continue}
   if(p=='.'){out.push(k);if(n=='=')writes.add(k);continue}
   if(n==':'&&(p=='{'||p==',')){out.push(k);writes.add(k);continue}
   if(k=='exit'){out.push('return');continue}
   if(k=='with'){out.push('for(const self of $with');let j=i+1;while(t[j]!='(')j++;let d=0,s=j;for(;;j++){if(t[j]=='(')d++;if(t[j]==')'&&--d==0)break}
     out.push(...comp0(t.slice(s,j+1)),')');i=j;continue}
   if(k=='repeat'){let j=i+1;while(t[j]!='(')j++;let d=0,s=j;for(;;j++){if(t[j]=='(')d++;if(t[j]==')'&&--d==0)break}out.push('for(let $n=',...comp0(t.slice(s,j+1)),';$n>0;$n--)');i=j;continue}
   if(k=='mod'){out.push('%');continue} if(k=='div'){out.push('div');continue}
   if(KW.has(k)){out.push(k=='global'?'$g':k);
     if(k=='function'&&n!='('){/* named */let j=i+1;while(t[j]=='\n')j++;out.push(t[j],'(','self');while(t[j]!='(')j++;if(nx(j)!=')')out.push(',');i=j}
     continue}
   if(loc.has(k)||macros[k]!==undefined||assets.has(k)){out.push(k);continue}
   if(objects.has(k)){out.push(n=='.'?`$ob(${k})`:k);continue}
   if(fns.has(k)||SELF.has(k)){if(n!='('){problems.push(where+': function used as value '+k)}let j=i+1;while(t[j]!='(')j++;out.push(k,'(','self');if(nx(j)!=')')out.push(',');i=j;continue}
   if(builtins.has(k)){out.push(k);continue}
   if(n=='(')(reads[k+'()']??=[]).push(where);
   if(n=='=')writes.add(k);(reads[k]??=[]).push(where);out.push('self.'+k)}
  return out;
  function comp0(sub){const save=t;t=sub;const o=comp1();t=save;return o}
  function comp1(){return comp(t.join(' '),where,loc).slice()}}
 // locals must be known to nested pieces, so expand 'with' heads using the whole file's locals
 function full(src,where){const L=new Set();const T=lex(src).filter(x=>x!='\n');for(let i=0;i<T.length;i++){if(T[i]=='var')L.add(T[i+1]);if(T[i]=='function'){let j=i+1;if(T[j]!='(')j++;for(j++;T[j]!=')';j++)if(T[j]!=',')L.add(T[j])}}
  let o=comp(src,where);let js=fixdiv(o).join(' ').replace(/ \n /g,'\n');for(const l of L)js=js.replace(new RegExp('self\\.'+l+'\\b','g'),l);return js}
 function fixdiv(o){for(;;){const i=o.indexOf('div');if(i<0)return o;const sk=(j,d)=>{while(o[j]=='\n')j+=d;return j};
   let a=sk(i-1,-1),b=sk(i+1,1);const back=()=>{if(o[a]==')'||o[a]==']'){const c=o[a],e=c==')'?'(':'[';let d=0;for(;;a--){if(o[a]==c)d++;if(o[a]==e&&--d==0)break}if(/^[\w$.()]+$/.test(o[a-1]||'')&&!['return','%','('].includes(o[a-1])){a--;}}if(o[a-1]=='.'){a-=2;back()}};back();
   const fwd=()=>{if(o[b]=='('){let d=0;for(;;b++){if(o[b]=='(')d++;if(o[b]==')'&&--d==0)break}}if(o[b+1]=='.'||o[b+1]=='('){b+=o[b+1]=='.'?2:1;fwd()}};fwd();
   const L=o.slice(a,i),R=o.slice(i+1,b+1);o.splice(a,b-a+1,'Math.trunc((',...L,')/(',...R,'))')}}
 let js='';for(const m in macros)js+=`const ${m}=${macros[m]};\n`;
 for(const k in scripts)js+=`// ${k}\n`+full(scripts[k],k)+'\n';
 js+='const $ev={};\n';for(const o in objs){js+=`$ev.${o}={`;for(const e in objs[o])js+=`${e}(self){\n${full(objs[o][e],o+'.'+e)}\n},`;js+='};\n'}
 for(const k in reads){const b=k.replace('()','');if(!writes.has(b))problems.push('never set / unknown: '+k+' in '+[...new Set(reads[k])].join(','))}
 return{js,problems}}
