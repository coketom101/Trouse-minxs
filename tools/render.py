import sys; sys.path.insert(0,'/tmp/tm')
from art import S,OUT,GLOBAL
import json,base64,subprocess,os,shutil
from PIL import Image
font=lambda w:base64.b64encode(open(f'/tmp/npmx/fred/package/files/fredoka-latin-{w}-normal.woff2','rb').read()).decode()
css=f'<style>@font-face{{font-family:F;font-weight:600;src:url(data:font/woff2;base64,{font(600)})}}@font-face{{font-family:L;font-weight:700;src:url(data:font/woff2;base64,{font(700)})}}body{{margin:0}}svg{{display:block}}.t text{{font:600 40px F;fill:#fff;white-space:pre}}</style>'
defs=f'<svg width="0" height="0" style="position:absolute"><defs>{GLOBAL}</defs></svg>'
def pack(names,W):
    X=Y=8;H=0;pos={}
    for n in sorted(names,key=lambda n:S[n]['h']):
        s=S[n]
        for i in range(len(s['frames'])):
            if X+s['w']+8>W: X=8;Y+=H+10;H=0
            pos[n,i]=(X,Y);X+=s['w']+10;H=max(H,s['h'])
    return pos,Y+H+8
jobs=[]
for tag,names,sc,W in (('hd',[n for n in S if S[n]['hd']],2,1400),('bg',[n for n in S if not S[n]['hd']],1,2600)):
    pos,TH=pack(names,W); svg=''.join(f'<svg x="{x}" y="{y}" width="{S[n]["w"]}" height="{S[n]["h"]}" viewBox="0 0 {S[n]["w"]} {S[n]["h"]}">{S[n]["frames"][i]}</svg>' for (n,i),(x,y) in pos.items())
    open(f'{OUT}/{tag}.html','w').write('<!DOCTYPE html>'+css+defs+f'<svg width="{W}" height="{TH}">{svg}</svg>'); jobs.append((tag,W,TH,sc,pos))
cells=''.join(f'<text x="{(k%16)*48+8}" y="{(k//16)*56+41}">{chr(32+k).replace("&","&amp;").replace("<","&lt;")}</text>' for k in range(95))
open(OUT+'/font.html','w').write('<!DOCTYPE html>'+css+f'<svg class="t" width="768" height="336">{cells}</svg>')
js='const {chromium}=require("/tmp/pw/node_modules/playwright-core");(async()=>{const b=await chromium.launch({executablePath:"/usr/bin/google-chrome",args:["--no-sandbox"]});await Promise.all(%s.map(async([t,w,h,s])=>{const p=await b.newPage({viewport:{width:w,height:h},deviceScaleFactor:s});await p.goto("file://%s/"+t+".html");await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(400);await p.screenshot({path:"%s/"+t+".png",omitBackground:true});if(t=="font"){const w=await p.evaluate(()=>{const c=document.createElement("canvas").getContext("2d");c.font="600 40px F";return Array.from({length:95},(_,k)=>Math.round(c.measureText(String.fromCharCode(32+k)).width*10)/10)});require("fs").writeFileSync("%s/widths.json",JSON.stringify(w))}}));await b.close()})()'%(json.dumps([[t,w,h,s] for t,w,h,s,_ in jobs]+[['font',768,336,2]]),OUT,OUT,OUT)
open(OUT+'/shot.js','w').write(js); subprocess.run(['node',OUT+'/shot.js'],check=True)
shutil.rmtree(OUT+'/frames',ignore_errors=True); os.makedirs(OUT+'/frames')
meta={}
for t,W,TH,sc,pos in jobs:
    im=Image.open(f'{OUT}/{t}.png').convert('RGBA')
    for (n,i),(x,y) in pos.items(): im.crop((x*sc,y*sc,(x+S[n]['w'])*sc,(y+S[n]['h'])*sc)).save(f'{OUT}/frames/{n}_{i}.png')
    if t=='hd': bg=Image.new('RGBA',im.size,(96,170,205,255)); bg.alpha_composite(im); bg.convert('RGB').save(OUT+'/look.png')
for n,s in S.items():
    k=2 if s['hd'] else 1; l,t_,r,b=s['bbox']
    meta[n]=dict(w=s['w']*k,h=s['h']*k,ox=s['ox']*k,oy=s['oy']*k,bbox=[l*k,t_*k,(r+1)*k-1,(b+1)*k-1],n=len(s['frames']))
Image.open(OUT+'/font.png').convert('RGBA').save(OUT+'/frames/sFont_0.png'); meta['sFont']=dict(w=1536,h=672,ox=0,oy=0,bbox=[0,0,1535,671],n=1)
json.dump(meta,open(OUT+'/sprites.json','w'))
from concurrent.futures import ThreadPoolExecutor
shutil.rmtree(OUT+'/webp',ignore_errors=True); os.makedirs(OUT+'/webp')
def wp(f): Image.open(f'{OUT}/frames/{f}').save(f'{OUT}/webp/{f[:-4]}.webp',quality=88,alpha_quality=95,method=4)
with ThreadPoolExecutor(4) as e: list(e.map(wp,os.listdir(OUT+'/frames')))
