"""Every picture in the game, drawn as SVG. Foreground art is exported at double size (hd)."""
import math,random
OUT='/tmp/tm/build'
S={}
def sp(n,w,h,ox,oy,bb,frames,hd=True): S[n]=dict(w=w,h=h,ox=ox,oy=oy,bbox=bb,frames=frames,hd=hd)
_g=[0]
def uid(p='u'): _g[0]+=1; return f'{p}{_g[0]}'
def lg(*cs,x2=0,y2=1):
    i=uid('g'); n=len(cs)-1
    st=''.join(f'<stop offset="{(c[1] if isinstance(c,tuple) else k/n)}" stop-color="{c[0] if isinstance(c,tuple) else c}"/>' for k,c in enumerate(cs))
    return f'<defs><linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}">{st}</linearGradient></defs>',f'url(#{i})'
def rg(c1,o1,c2,o2):
    i=uid('r'); return f'<defs><radialGradient id="{i}"><stop offset="0" stop-color="{c1}" stop-opacity="{o1}"/><stop offset="1" stop-color="{c2}" stop-opacity="{o2}"/></radialGradient></defs>',f'url(#{i})'
def clip(d,inner):
    i=uid('c'); return f'<defs><clipPath id="{i}"><path d="{d}"/></clipPath></defs><g clip-path="url(#{i})">{inner}</g>'
GLOBAL=''.join(f'<filter id="b{k}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="{v}"/></filter>' for k,v in ((1,1),(2,2),(3,3),(5,5),(9,9),(20,20)))
def vol(d,cs,dark,lite='#fff',k=4,lo=.55,hi=.6,edge=None,ew=1.6,extra=''):
    """a rounded, softly lit shape: light from the top left"""
    df,f=lg(*cs)
    s=df+clip(d,f'<path d="{d}" fill="{f}"/><path d="{d}" fill="none" stroke="{dark}" stroke-width="{k*2}" opacity="{lo}" filter="url(#b3)" transform="translate({-k*.55} {-k*.8})"/>{extra}<path d="{d}" fill="none" stroke="{lite}" stroke-width="{k*.9}" opacity="{hi}" filter="url(#b1)" transform="translate({k*.4} {k*.55})"/>')
    if edge: s+=f'<path d="{d}" fill="none" stroke="{edge}" stroke-width="{ew}" stroke-linejoin="round"/>'
    return s
el=lambda x,y,a,b=None:f'M{x-a} {y}A{a} {b or a} 0 1 0 {x+a} {y}A{a} {b or a} 0 1 0 {x-a} {y}Z'
def rr(x,y,w,h,r): r=min(r,w/2,h/2); return f'M{x+r} {y}H{x+w-r}Q{x+w} {y} {x+w} {y+r}V{y+h-r}Q{x+w} {y+h} {x+w-r} {y+h}H{x+r}Q{x} {y+h} {x} {y+h-r}V{y+r}Q{x} {y} {x+r} {y}Z'
# ================= LAND
def rpath(r):
    a,b,c,d=r; return f'M{a} 0H{64-b}Q64 0 64 {b}V{64-c}Q64 64 {64-c} 64H{d}Q0 64 0 {64-d}V{a}Q0 0 {a} 0Z'
def stone(x,y,w,h,c='#8a5a46'):
    return f'<path d="{rr(x,y+1.6,w,h,min(w,h)*.42)}" fill="#4a2a2c" opacity=".55"/><path d="{rr(x,y,w,h,min(w,h)*.42)}" fill="{c}"/><path d="{rr(x+1.5,y+1.2,w-3,h*.4,h*.2)}" fill="#c08c6c" opacity=".55"/>'
ST=[[(7,30,17,11),(34,27,12,8),(47,41,12,9),(21,47,15,10)],[(39,31,18,11),(8,40,12,8),(27,52,11,7),(50,52,9,7)]]
def blades(seed):
    R=random.Random(seed); x=0; back='M0 0H64V17'; 
    # hanging fringe: soft tongues of different length, meeting at the same height on both sides
    pts=[(64,17),(55,27),(46,18),(38,25),(30,17),(21,30),(12,18),(5,24),(0,17)] if seed==0 else [(64,17),(57,24),(49,17),(40,30),(31,18),(24,24),(16,17),(8,28),(0,17)]
    d='M0 0H64V17'
    for i in range(0,len(pts)-2,2):
        (x0,y0),(x1,y1),(x2,y2)=pts[i:i+3]; d+=f'C{x0-1} {y1} {x1+3} {y1+2} {x1} {y1}S{x2+2} {y1-3} {x2} {y2}'
    return d+'Z'
def ground(m,v):
    t,r,b,l=m&1,m&2,m&4,m&8; R=17
    p=rpath([R if t and l else 0,R if t and r else 0,R if b and r else 0,R if b and l else 0])
    s='<rect width="64" height="64" fill="#6d4338"/>'
    if t:
        d,f=lg('#b97a55',('#935c45',.55),'#6d4338'); s+=d+f'<rect width="64" height="64" fill="{f}"/>'
    s+=''.join(stone(*z,c='#96654c' if t else '#80513f') for z in ST[v])
    s+=f'<circle cx="{[29,22][v]}" cy="{[38,28][v]}" r="1.8" fill="#b98463" opacity=".7"/><circle cx="{[56,60][v]}" cy="{[30,45][v]}" r="1.5" fill="#b98463" opacity=".6"/><circle cx="{[5,34][v]}" cy="{[56,46][v]}" r="1.8" fill="#4a2a2c" opacity=".5"/>'
    if b: d,f=lg('#2f1a24','#2f1a24'); i=uid('q'); s+=f'<defs><linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2f1a24" stop-opacity="0"/><stop offset="1" stop-color="#2f1a24" stop-opacity=".65"/></linearGradient></defs><rect y="34" width="64" height="30" fill="url(#{i})"/>'
    if l: i=uid('q'); s+=f'<defs><linearGradient id="{i}"><stop offset="0" stop-color="#ffd9a8" stop-opacity=".5"/><stop offset="1" stop-color="#ffd9a8" stop-opacity="0"/></linearGradient></defs><rect width="13" height="64" fill="url(#{i})"/>'
    if r: i=uid('q'); s+=f'<defs><linearGradient id="{i}"><stop offset="0" stop-color="#2f1a24" stop-opacity="0"/><stop offset="1" stop-color="#2f1a24" stop-opacity=".55"/></linearGradient></defs><rect x="44" width="20" height="64" fill="url(#{i})"/>'
    if t:
        g=blades(v); s+=f'<path d="{g}" fill="#2f1a24" opacity=".45" transform="translate(0 4)" filter="url(#b2)"/>'
        d,f=lg('#5fd068','#1f9a63'); s+=d+f'<path d="{g}" fill="#157a55"/><path d="{g}" fill="{f}" transform="translate(0 -3.5)"/>'
        s+='<rect width="64" height="7" fill="#a5ee7c"/><path d="M0 7Q8 11 16 7T32 7T48 7T64 7V0H0Z" fill="#8fe574"/><rect width="64" height="2.2" fill="#e2ffb0"/>'
    return clip(p,s)
sp('sGround',64,64,0,0,(0,0,63,63),[ground(i,v) for v in (0,1) for i in range(16)])
def thin(m):
    r,l=m&1,m&2; a=13 if l else 0; b=13 if r else 0
    p=f'M{a} 0H{64-b}'+('Q64 0 64 11Q63 26 48 27' if r else 'V27')+f'H{16 if l else 0}'+('Q1 26 0 11Q0 0 13 0' if l else 'V0')+'Z'
    d,f=lg('#b97a55','#6d4338'); s=d+f'<rect width="64" height="28" fill="{f}"/>'+stone(12,15,14,8)+stone(40,16,12,7)+'<rect y="21" width="64" height="7" fill="#2f1a24" opacity=".35"/>'
    g='M0 0H64V10C61 17 57 18 54 13S46 11 43 14S36 19 32 12S24 12 21 16S13 17 10 12S3 14 0 10Z'
    d,f=lg('#7fdc6c','#1f9a63'); s+=f'<path d="{g}" fill="#157a55" transform="translate(0 2.500)"/>'+d+f'<path d="{g}" fill="{f}"/><rect width="64" height="4.500" fill="#a5ee7c"/><rect width="64" height="1.800" fill="#e2ffb0"/>'
    return clip(p,s)
sp('sThin',64,64,0,0,(0,0,63,20),[thin(i) for i in range(4)])
# ================= BLOCKS
def crate(cs,dark,sym,rim):
    d=rr(1,1,62,62,15)
    return vol(d,cs,dark,k=6,lo=.6,hi=.75)+f'<path d="{rr(9,9,46,46,10)}" fill="{dark}" opacity=".22"/><path d="{rr(9,10.500,46,45,10)}" fill="none" stroke="{rim}" stroke-width="1.500" opacity=".5"/><path d="M12 6.500H40" stroke="#fff" stroke-width="3.200" stroke-linecap="round" opacity=".75"/>'+sym
def glowsym(d,c): return f'<path d="{d}" fill="{c}" filter="url(#b3)" opacity=".9"/><path d="{d}" fill="#fff"/>'
ar='M32 13L40 22H35V29H42V24L51 32L42 40V35H35V42H40L32 51L24 42H29V35H22V40L13 32L22 24V29H29V22H24Z'
sp('sBlock',64,64,0,0,(0,0,63,63),[crate(['#5cc4ff','#2f7bf0','#2250c8'],'#122a86',glowsym(ar,'#8fe3ff'),'#a9e2ff')])
sk=lambda x,y,r:f'M{x} {y-r}Q{x+r*.12} {y-r*.12} {x+r} {y}Q{x+r*.12} {y+r*.12} {x} {y+r}Q{x-r*.12} {y+r*.12} {x-r} {y}Q{x-r*.12} {y-r*.12} {x} {y-r}Z'
sp('sMagic',64,64,0,0,(0,0,63,63),[crate(['#c79bff','#8a4bf2','#5a24c4'],'#2f0e86',glowsym(sk(31,33,17),'#ffb8ff')+f'<path d="{sk(48,17,6)}" fill="#fff"/><path d="{sk(16,48,5)}" fill="#fff"/>','#ecd4ff')])
sp('sGlow',64,64,0,0,(0,0,63,63),[f'<path d="{rr(4,4,56,56,13)}" fill="#fff" fill-opacity=".2" stroke="#bff0ff" stroke-width="7" filter="url(#b2)"/><path d="{rr(3,3,58,58,14)}" fill="none" stroke="#fff" stroke-width="3"/>'])
# ================= SPIKES
def spikes(rot):
    s=''
    for x,h in ((0,20),(21.3,14),(42.6,22)):
        s+=f'<path d="M{x+.5} 66L{x+10.6} {h}L{x+10.6} 66Z" fill="#dfeaff"/><path d="M{x+21} 66L{x+10.6} {h}L{x+10.6} 66Z" fill="#7f93c4"/><path d="M{x+5} 60L{x+10} {h+8}" stroke="#fff" stroke-width="1.800" stroke-linecap="round"/>'
    i=uid('q'); s+=f'<defs><linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#34275e" stop-opacity="0"/><stop offset="1" stop-color="#34275e" stop-opacity=".6"/></linearGradient></defs>'
    body='M0.5 66L10.6 20L21 66L31.900 14L42.300 66L53.200 22L63.600 66Z'
    s+=f'<path d="{body}" fill="url(#{i})"/>'
    return f'<g transform="rotate({rot} 32 32)">{s}</g>'
sp('sSpikeUp',64,64,0,0,(8,30,55,63),[spikes(0)]); sp('sSpikeDown',64,64,0,0,(8,0,55,33),[spikes(180)])
sp('sSpikeRight',64,64,0,0,(0,8,33,55),[spikes(90)]); sp('sSpikeLeft',64,64,0,0,(30,8,63,55),[spikes(270)])
def spring(o):
    top=8 if o else 34; n=4; s=''
    for i in range(n):
        y=top+12+(54-top-12)*(i+.5)/n; s+=f'<ellipse cx="32" cy="{y:.1f}" rx="14" ry="{3.6 if o else 2.4}" fill="none" stroke="#5e6f9e" stroke-width="4"/><path d="M18 {y:.1f}Q32 {y+(5 if o else 3):.1f} 46 {y:.1f}" fill="none" stroke="#dfe9ff" stroke-width="3"/>'
    return s+vol(rr(8,53,48,11,4),['#6d5fb0','#3b2f78'],'#1d1450',k=2.5)+vol(rr(4,top,56,14,7),['#ff8a8f','#f0365f'],'#8f0f42',k=3.5,hi=.8)
sp('sSpring',64,64,32,64,(6,34,57,63),[spring(0),spring(1)])
# ================= TREASURE
def starpath(cx,cy,R,r,rot=-90): return 'M'+'L'.join(f'{cx+(R if i%2==0 else r)*math.cos(math.radians(rot+36*i)):.1f} {cy+(R if i%2==0 else r)*math.sin(math.radians(rot+36*i)):.1f}' for i in range(10))+'Z'
def softstar(c,R):
    P=[(c+(R if i%2==0 else R*.58)*math.cos(math.radians(-90+36*i)),c+1+(R if i%2==0 else R*.58)*math.sin(math.radians(-90+36*i))) for i in range(10)]
    mid=lambda a,b,t:(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t); d=''
    for i in range(10):
        p,q,n=P[i-1],P[i],P[(i+1)%10]; t=.28 if i%2==0 else .16; a=mid(q,p,t); b=mid(q,n,t); d+=('M' if i==0 else 'L')+f'{a[0]:.1f} {a[1]:.1f}Q{q[0]:.1f} {q[1]:.1f} {b[0]:.1f} {b[1]:.1f}'
    return d+'Z'
def halo(c,r,col): d,f=rg(col,.75,col,0); return d+f'<circle cx="{c}" cy="{c}" r="{r}" fill="{f}"/>'
def star(sz,R,h=True):
    c=sz/2; return (halo(c,c,'#ffe27a') if h else '')+vol(softstar(c,R),['#fff07a','#ffc22e','#ff9417'],'#c2520a',k=R*.2,lo=.6,hi=.95)+f'<ellipse cx="{c-R*.28}" cy="{c-R*.12}" rx="{R*.2}" ry="{R*.1}" fill="#fff" opacity=".9" transform="rotate(-35 {c-R*.28} {c-R*.12})"/>'
sp('sStar',56,56,28,28,(8,8,47,47),[star(56,22)]); sp('sShot',32,32,16,16,(6,6,25,25),[star(32,13)])
hp='M28 48C12 36 7 28 7 20C7 12.500 12 8.500 17.500 8.500C22.500 8.500 26 11 28 15C30 11 33.500 8.500 38.500 8.500C44 8.500 49 12.500 49 20C49 28 44 36 28 48Z'
sp('sHeart',56,56,28,28,(8,8,47,47),[halo(28,28,'#ff8fa8')+vol(hp,['#ff8794','#f5315f','#c4124e'],'#6d0633',k=5,lo=.6,hi=.7)+'<ellipse cx="17.500" cy="17.500" rx="5.500" ry="3.400" fill="#fff" opacity=".9" transform="rotate(-38 17.5 17.5)"/>'])
gem=halo(28,28,'#7ffff0')+'<path d="M17 11H39L49 23L28 48L7 23Z" fill="#14b8b4"/><path d="M17 11L20 23H7Z" fill="#8ffbee"/><path d="M39 11L36 23H49Z" fill="#3fdcd2"/><path d="M17 11H39L36 23H20Z" fill="#d9fffa"/><path d="M20 23H36L28 48Z" fill="#4eeadd"/><path d="M36 23H49L28 48Z" fill="#0b8f98"/><path d="M7 23H20L28 48Z" fill="#22cfc6"/><path d="M20 13.500H31" stroke="#fff" stroke-width="2.600" stroke-linecap="round"/>'+f'<path d="{sk(41,14,7)}" fill="#fff"/>'
sp('sGem',56,56,28,28,(8,8,47,47),[gem])
# ================= ENEMIES
def eye(x,y,rx,ry,iris,look=-1.2,w='#fff'):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{w}"/><ellipse cx="{x+look}" cy="{y+.8}" rx="{rx*.62}" ry="{ry*.68}" fill="{iris}"/><ellipse cx="{x+look}" cy="{y+1.2}" rx="{rx*.36}" ry="{ry*.42}" fill="#140a26"/><circle cx="{x+look+rx*.22}" cy="{y-ry*.28}" r="{rx*.24}" fill="#fff"/>'
def slime(k):
    t=15+k*6; w=2.5*k; d=f'M{6-w} 49Q{3-w} {t} 32 {t}T{58+w} 49Q{59+w} 54 51 54H13Q{5-w} 54 {6-w} 49Z'
    ex=f'<ellipse cx="42" cy="44" rx="6" ry="4" fill="#eaffb0" opacity=".35"/><circle cx="48" cy="34" r="2.500" fill="#eaffb0" opacity=".5"/><circle cx="44" cy="27" r="1.600" fill="#eaffb0" opacity=".5"/>'
    return vol(d,['#c4f75c','#58cf4a','#189a55'],'#075a45',k=6,lo=.6,hi=.7,extra=ex)+f'<path d="M15 {t+15}Q18 {t+7} 27 {t+5}" stroke="#fff" stroke-width="4" stroke-linecap="round" fill="none" opacity=".8"/>'+eye(17,t+20,5.6,7,'#1c6b52')+eye(33,t+20,5.6,7,'#1c6b52')+f'<path d="M20 {t+31}Q25 {t+35} 30 {t+31}" stroke="#0b5a42" stroke-width="2.400" fill="none" stroke-linecap="round"/>'
sp('sSlime',64,56,32,54,(9,24,54,53),[slime(0),slime(1)])
def prickle(k):
    f1,f2=(4,0) if k else (0,4); s=''
    foot=lambda x:vol(rr(x,46,12,8,4),['#ffb08f','#d9684f'],'#7a2440',k=2)
    s+=foot(18-f1)+foot(38+f2)
    for row,(n,R0,R1,cs) in enumerate(((10,22,38,['#6a3fb8','#35177a']),(9,16,33,['#9a68ea','#5a2fb0']),(7,10,26,['#c79cff','#7d4bd8']))):
        for i in range(n):
            a=math.radians(188+i*(172/(n-1))); wd=.17+.03*row; cx,cy=37,45; yk=.98-k*.02
            p=lambda r,q:(cx+r*math.cos(q)*.92,cy+r*math.sin(q)*yk)
            (x1,y1),(x2,y2),(x3,y3)=p(R0,a-wd*1.5),p(R1,a),p(R0,a+wd*1.5); d,f=lg(*cs); s+=d+f'<path d="M{x1:.1f} {y1:.1f}L{x2:.1f} {y2:.1f}L{x3:.1f} {y3:.1f}Z" fill="{f}"/><path d="M{x1:.1f} {y1:.1f}L{x2:.1f} {y2:.1f}" stroke="#ecd4ff" stroke-width="1" opacity=".55"/>'
    s+=vol('M4 42Q7 26 22 26Q37 27 38 41Q37 51 24 51H11Q4 50 4 42Z',['#ffe9d2','#ffc39c'],'#b0573f',k=4,lo=.45,hi=.7)
    s+=f'<circle cx="5.500" cy="39" r="4.200" fill="#e8315f"/><circle cx="4.300" cy="37.600" r="1.300" fill="#fff" opacity=".9"/>'+eye(18,38,3.8,4.8,'#5a2fb0')+'<path d="M12.500 31.500L22.500 34" stroke="#4a1d5e" stroke-width="2.600" stroke-linecap="round"/><path d="M11 46Q15 48 19 46" stroke="#8a3148" stroke-width="1.900" fill="none" stroke-linecap="round"/>'
    return s
sp('sPrickle',64,56,32,54,(9,18,54,53),[f'<g transform="translate(1 6.5) scale(.88)">{prickle(k)}</g>' for k in (0,1.5)])
def bee(k):
    s=''
    for x,r in ((30,-24+k*30),(40,8+k*30)): s+=f'<g transform="rotate({r} {x} 24)"><ellipse cx="{x}" cy="13" rx="8" ry="13" fill="#d6f6ff" opacity=".8"/><ellipse cx="{x-2}" cy="11" rx="3.5" ry="8" fill="#fff" opacity=".8"/></g>'
    d=el(33,36,22,16.5); st='<path d="M30 16Q37 36 30 56M43 16Q50 36 43 56" stroke="#4a2348" stroke-width="7" fill="none" opacity=".9"/>'
    s+=f'<path d="M53 33L63 37L53 41Z" fill="#4a2348"/>'+vol(d,['#ffe96b','#ffb524','#f07d12'],'#93360a',k=5,lo=.55,hi=.75,extra=st)
    s+='<path d="M17 24Q13 14 7 15M23 21Q21 11 15 9" stroke="#4a2348" stroke-width="2.4" fill="none" stroke-linecap="round"/><circle cx="7" cy="15" r="2.6" fill="#4a2348"/><circle cx="15" cy="9" r="2.6" fill="#4a2348"/>'
    return s+eye(16,34,4.6,6,'#7a2f8a',-1)+'<path d="M11 26L20 29" stroke="#4a2348" stroke-width="2.6" stroke-linecap="round"/><path d="M12 45Q16 47 20 44" stroke="#7a2f12" stroke-width="2.2" fill="none" stroke-linecap="round"/>'
sp('sBee',68,60,34,54,(14,22,52,52),[bee(0),bee(1)])
# ================= THINGS THAT MOVE
def mover(up):
    d=rr(2,2,124,20,9); ch='M56 9L52 12L56 15M72 9L76 12L72 15' if not up else 'M60 9.500L64 6L68 9.500M60 14.500L64 18L68 14.500'
    s=f'<path d="{rr(8,16,112,12,6)}" fill="#1a0f33" opacity=".35" filter="url(#b2)"/>'
    for x in (24,104): s+=vol(el(x,21,6),['#cfd9f5','#7486b8'],'#2c2f63',k=1.6)+f'<circle cx="{x}" cy="21" r="2" fill="#2c2f63"/>'
    s+=vol(d,['#ffd76a','#ff9d2e','#ec6a1a'],'#8a2f0a',k=4,lo=.5,hi=.85)+f'<path d="{rr(44,4.500,40,15,7)}" fill="#5a1f3a" opacity=".5"/><path d="{ch}" stroke="#fff" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    return s+''.join(f'<circle cx="{x}" cy="12" r="2.600" fill="#8a2f0a" opacity=".7"/><circle cx="{x-.6}" cy="11.400" r="1" fill="#fff" opacity=".9"/>' for x in (12,34,94,116))
sp('sMover',128,64,64,0,(0,0,127,20),[mover(0),mover(1)])
def crumble(k):
    s=vol(rr(1,1,62,62,13),['#f3cfa0','#c98f5c','#9a6240'],'#5a2c22',k=6,lo=.55,hi=.7)
    cr='M20 2L26 16L17 27L30 38L25 50L33 62M26 16L41 21L48 12L62 17M30 38L46 41L52 54M17 27L3 31M46 41L61 37'
    return s+clip(rr(1,1,62,62,13),f'<path d="{cr}" stroke="#fff0cf" stroke-width="2" fill="none" transform="translate(1.500 1.500)" opacity=".6" stroke-linejoin="round"/><path d="{cr}" stroke="#5a2c22" stroke-width="{4.5 if k else 2.6}" fill="none" stroke-linejoin="round" stroke-linecap="round"/>')
sp('sCrumble',64,64,0,0,(0,0,63,63),[crumble(0),crumble(1)])
def surprise(e):
    s=vol(rr(1,1,62,62,15),['#ffe27a','#ffb21f','#e8780f'] if not e else ['#b9a9d6','#8b7bb0','#66588c'],'#8a2f0a' if not e else '#2c2350',k=6,lo=.55,hi=.8)
    s+=''.join(f'<circle cx="{x}" cy="{y}" r="3.200" fill="{"#8a2f0a" if not e else "#3d3266"}" opacity=".7"/><circle cx="{x-.8}" cy="{y-.8}" r="1.200" fill="#fff" opacity=".9"/>' for x in (11,53) for y in (11,53))
    if e: return s+'<path d="M22 32H42" stroke="#3d3266" stroke-width="6" stroke-linecap="round" opacity=".6"/>'
    q='M22.500 24Q23 14 32.500 14Q42 14.500 42 23Q42 28.500 36 31.500Q32 33.500 32 38'
    return s+f'<path d="{q}" stroke="#8a2f0a" stroke-width="10" fill="none" stroke-linecap="round" opacity=".55" transform="translate(0 2)"/><path d="{q}" stroke="#fff" stroke-width="7" fill="none" stroke-linecap="round"/><circle cx="32" cy="50" r="5.500" fill="#8a2f0a" opacity=".55"/><circle cx="32" cy="48.500" r="4.800" fill="#fff"/>'
sp('sSurprise',64,64,0,0,(0,0,63,63),[surprise(0),surprise(1)])
kp='M28 7A11 11 0 1 1 27.900 7ZM28 13A5 5 0 1 0 28.100 13Z'
sp('sKey',56,56,28,28,(8,8,47,47),[halo(28,28,'#ffe27a')+'<g transform="rotate(35 28 28)">'+vol(rr(25,26,6.500,24,2.500),['#ffe98a','#ff9d2e'],'#93360a',k=2)+vol(rr(29,38,10,5,2),['#ffe98a','#ff9d2e'],'#93360a',k=1.500)+vol(rr(29,45,8,5,2),['#ffe98a','#ff9d2e'],'#93360a',k=1.500)+f'<path d="{el(28,18,11.500)}" fill="none" stroke="#93360a" stroke-width="8"/><path d="{el(28,18,11.500)}" fill="none" stroke="#ffc22e" stroke-width="6"/><path d="M19 13Q23 7.500 30 8" stroke="#fff" stroke-width="2.400" fill="none" stroke-linecap="round"/></g>'])
sp('sDoor',64,64,0,0,(0,0,63,63),['<rect width="64" height="64" fill="#5a2c22"/>'+vol(rr(3,0,58,64,3),['#d08a55','#9a5a38'],'#4a1d1a',k=5,lo=.6,hi=.5,extra='<path d="M22 0V64M42 0V64" stroke="#5a2c22" stroke-width="2.400" opacity=".7"/>')+vol(rr(0,6,64,9,2),['#aeb9dd','#6675a8'],'#22306e',k=2)+vol(rr(0,49,64,9,2),['#aeb9dd','#6675a8'],'#22306e',k=2)+''.join(f'<circle cx="{x}" cy="{y}" r="2" fill="#22306e"/>' for x in (8,56) for y in (10.5,53.5))+vol(el(32,32,11),['#ffd968','#f59a23'],'#9a4a0a',k=2.500)+'<circle cx="32" cy="29.500" r="3.400" fill="#5a2408"/><path d="M32 30V38" stroke="#5a2408" stroke-width="3.600" stroke-linecap="round"/>'])
def portal(k):
    arm=lambda a,r0,r1,w,c,o:f'<path d="M'+'L'.join(f'{48+(r0+(r1-r0)*t/24)*math.cos(a+t*.13):.1f} {48+(r0+(r1-r0)*t/24)*math.sin(a+t*.13):.1f}' for t in range(25))+f'" stroke="{c}" stroke-width="{w}" fill="none" stroke-linecap="round" opacity="{o}"/>'
    if k: return ''.join(arm(i*2.094,4,24,4.5,'#ffffff',.85) for i in range(3))
    d,f=rg('#2a0f6e',1,'#7d3fe0',.95); d2,f2=rg('#8fe3ff',.8,'#8fe3ff',0)
    return d2+f'<circle cx="48" cy="48" r="47" fill="{f2}"/>'+d+f'<circle cx="48" cy="48" r="33" fill="{f}"/>'+''.join(arm(i*1.571,8,31,7,['#c79bff','#8fe3ff'][i%2],.8) for i in range(4))+'<circle cx="48" cy="48" r="34" fill="none" stroke="#4a1fa0" stroke-width="8"/><circle cx="48" cy="48" r="34" fill="none" stroke="#b07bff" stroke-width="5"/><circle cx="48" cy="48" r="34" fill="none" stroke="#fff" stroke-width="2" stroke-dasharray="26 28" opacity=".8"/>'
sp('sPortal',96,96,48,48,(24,24,71,85),[portal(0),portal(1)])
sp('sCannon',72,64,36,32,(4,0,67,63),['<g>'+vol('M4 24Q4 14 14 14H46Q64 14 64 31Q64 48 46 48H14Q4 48 4 38Z',['#8794c8','#4b588f','#2c3468'],'#141a40',k=6,lo=.6,hi=.7)+vol(rr(1,10,12,42,5),['#a9b6e6','#5f6ca6'],'#1b2250',k=3)+'<ellipse cx="6" cy="31" rx="3.500" ry="13" fill="#0d1130"/>'+vol(el(46,48,14.5),['#d08a55','#8a4a30'],'#3a1512',k=4)+vol(el(46,48,6),['#ffd968','#f59a23'],'#9a4a0a',k=2)+f'<path d="{softstar(42,8)}" fill="#ffc22e" transform="translate(-6 -13)"/></g>'])
sp('sBall',44,44,22,22,(5,5,38,38),[vol(el(22,22,18),['#6f7bb5','#353d73','#1d2350'],'#0b0f2c',k=5,lo=.6,hi=.7)+eye(15,20,4.200,5.200,'#ff5a3c',-.6)+eye(28,20,4.200,5.200,'#ff5a3c',-.6)+'<path d="M9 13L19 16M34 13L25 16" stroke="#0b0f2c" stroke-width="2.800" stroke-linecap="round"/><path d="M16 30Q21.500 27 27 30" stroke="#fff" stroke-width="2.200" fill="none" stroke-linecap="round"/>'])
sp('sClock',56,56,28,28,(0,0,55,55),[vol(el(28,30,18),['#fff','#cfe0ff'],'#4a5a9c',k=3.5,edge='#4b5fb0',ew=4)+vol(rr(24,5,8,8,2),['#8fa4e8','#4b5fb0'],'#22306e',k=1.5)+'<path d="M28 20V30L35 34" stroke="#f0365f" stroke-width="3.600" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'])
# ================= FLAGS
def flag(cs,dark,k,sym,limp=False):
    pole=vol(rr(14.5,8,6,88,3),['#ffffff','#c9d2ea'],'#66749f',k=1.6)+vol(el(17.5,7,5.5),['#ffe98a','#ffa726'],'#b35508',k=2)
    cloth=f'M20 13C32 {3+9*k} 42 {8+6*k} 50 {15-3*k}S66 {15+4*k} 71 {12+4*k}Q66 28 71 {43-3*k}C62 {50-5*k} 54 {48-6*k} 47 {44+k}S30 {38+7*k} 20 44Z' if not limp else 'M20 13Q31 15 31 28Q33 46 27 58Q22 58 20 50Z'
    fold='' if limp else f'<path d="M36 6Q33 26 37 46" stroke="{dark}" stroke-width="7" opacity=".35" filter="url(#b2)" fill="none"/><path d="M55 12Q51 28 56 48" stroke="#fff" stroke-width="7" opacity=".35" filter="url(#b2)" fill="none"/>'
    return pole+vol(cloth,cs,dark,k=3.5,lo=.5,hi=.6,extra=fold)+sym
fs=f'<path d="{softstar(44,9)}" fill="#fff" transform="translate(0 -17)"/>'
sp('sFlagBlue',72,96,36,96,(10,10,61,95),[flag(['#7fe6ff','#1f9df5'],'#0b4bb0',k,'') for k in (0,1)])
sp('sFlagLimp',72,96,36,96,(10,10,61,95),[flag(['#c3d3e8','#7f98bd'],'#3f557f',0,'',True)])
sp('sFlagExit',72,96,36,96,(16,10,55,95),[flag(['#ffc24d','#ff5a3c'],'#a81648',k,fs) for k in (0,1)])
# ================= SCENERY
def leafy(circles,cs,dark,seed):
    R=random.Random(seed); s=''
    for i,(x,y,r) in enumerate(circles): s+=vol(el(x,y,r),cs,dark,lite='#eaff9a',k=r*.22,lo=.55,hi=.5)
    for x,y,r in circles:
        for _ in range(int(r/2.4)):
            a=R.random()*6.28; q=R.random()*r*.72; X=x+q*math.cos(a)-r*.12; Y=y+q*math.sin(a)-r*.12; s+=f'<ellipse cx="{X:.1f}" cy="{Y:.1f}" rx="3.400" ry="1.900" fill="{R.choice(["#c5f57a","#8fe574","#1d8f5c"])}" opacity=".7" transform="rotate({R.randrange(-70,20)} {X:.1f} {Y:.1f})"/>'
    return s
berry=lambda x,y:f'<circle cx="{x}" cy="{y}" r="3.600" fill="#e8315f"/><circle cx="{x-1.1}" cy="{y-1.2}" r="1.200" fill="#fff" opacity=".9"/>'
sp('sBush',96,64,48,64,(0,0,95,63),[clip('M0 0H96V64H0Z',leafy([(20,54,18),(76,54,17),(36,40,19),(60,38,20),(48,54,20)],['#7ddc62','#1f9a63'],'#0b5648',3)+berry(30,46)+berry(62,34)+berry(74,52)+berry(46,56))])
def blade(x,h,lean,w,c1,c2):
    d,f=lg(c1,c2); return d+f'<path d="M{x-w} 64Q{x-w*.6+lean*.3} {64-h*.55} {x+lean} {64-h}Q{x+w*.9+lean*.4} {64-h*.45} {x+w} 64Z" fill="{f}"/>'
sp('sGrass',64,64,32,64,(0,0,63,63),[blade(16,26,-9,4,'#4cc06a','#157a55')+blade(48,30,11,4,'#4cc06a','#157a55')+blade(24,40,-7,4.5,'#8fe574','#1f9a63')+blade(41,36,8,4.5,'#8fe574','#1f9a63')+blade(32,46,1,5,'#c5f57a','#2bb069')+f'<circle cx="52" cy="38" r="3.500" fill="#fff"/><circle cx="52" cy="38" r="1.500" fill="#ffc22e"/>'])
sp('sRock',80,64,40,64,(0,0,79,63),[clip('M0 0H80V64H0Z',vol('M4 66Q2 48 17 42Q22 24 42 25Q60 24 65 42Q80 48 77 66Z',['#dbe3f7','#8b99c4','#5f6b9c'],'#2c2f63',k=8,lo=.55,hi=.7)+'<path d="M42 28L36 42L46 50L43 64M46 50L58 47" stroke="#4b5487" stroke-width="1.800" fill="none" opacity=".6" stroke-linejoin="round"/><path d="M12 47Q24 40 33 45" stroke="#7bdc7a" stroke-width="5" stroke-linecap="round" fill="none" opacity=".85"/>')])
wood=lambda d,k=2.5:vol(d,['#e0a56f','#a7663f'],'#5a2c22',k=k,lo=.5,hi=.55)
sp('sFence',64,64,32,64,(0,0,63,63),[clip('M0 0H64V64H0Z',wood('M-4 30H68V38H-4Z')+wood('M-4 47H68V55H-4Z')+wood('M10 68V22Q10 19 12 17L17 12L22 17Q24 19 24 22V68Z')+wood('M41 68V22Q41 19 43 17L48 12L53 17Q55 19 55 22V68Z'))])
sp('sArrow',80,80,40,80,(0,0,79,79),[wood(rr(34,38,9,46,3))+vol('M10 12H49Q52 12 54 14L73 30Q76 32.500 73 35L54 51Q52 53 49 53H10Q5 53 5 48V17Q5 12 10 12Z',['#f0bd84','#c07f4d'],'#6d3826',k=4,extra='<path d="M4 26Q30 22 74 27M4 40Q34 44 74 38" stroke="#8a4f32" stroke-width="1.400" fill="none" opacity=".5"/>')+'<path d="M19 33H49M40 23L50 33L40 43" stroke="#6d3826" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round" opacity=".35"/><path d="M19 32H49M40 22L50 32L40 42" stroke="#fffaf0" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'])
sp('sRubber',48,48,24,24,(0,0,47,47),[f'<g transform="rotate(-35 24 24)">{vol(rr(4,14,40,20,6),["#ffb3c4","#f0688c"],"#8f2456",k=3)}{vol("M25 14H38Q44 14 44 20V28Q44 34 38 34H25Z",["#7fc4ff","#2f7bf0"],"#122a86",k=3)}</g>'])
d,f=rg('#ffffff',1,'#ffffff',0); sp('sPuff',24,24,12,12,(0,0,23,23),[d+f'<circle cx="12" cy="12" r="12" fill="{f}"/><circle cx="12" cy="12" r="4.500" fill="#fff"/>'])
d,f=rg('#1a0f33',.55,'#1a0f33',0); sp('sShadow',64,16,32,8,(0,0,63,15),[d+f'<ellipse cx="32" cy="8" rx="32" ry="8" fill="{f}"/>'])
# ================= TROUSER
SK=['#ffe3c4','#f7b98c']; SKD='#a8503f'
def limb(x1,y1,a,l1,b,l2):
    x2=x1+l1*math.sin(math.radians(a)); y2=y1+l1*math.cos(math.radians(a)); return x2,y2,x2+l2*math.sin(math.radians(b)),y2+l2*math.cos(math.radians(b))
def tube(pts,w,cs,edge):
    p='M'+'L'.join(f'{x:.1f} {y:.1f}' for x,y in pts); d,f=lg(*cs); i=uid('t'); ys=[y for _,y in pts]
    d=f'<defs><linearGradient id="{i}" gradientUnits="userSpaceOnUse" x1="0" y1="{min(ys)-w/2:.1f}" x2="0" y2="{max(ys)+w/2:.1f}"><stop offset="0" stop-color="{cs[0]}"/><stop offset="1" stop-color="{cs[1]}"/></linearGradient></defs>'
    s=lambda c,ww,ex='':f'<path d="{p}" stroke="{c}" stroke-width="{ww}" fill="none" stroke-linecap="round" stroke-linejoin="round" {ex}/>'
    return d+s(edge,w+2.4)+s(f'url(#{i})',w)+s('#fff',w*.22,f'opacity=".4" transform="translate({-w*.2:.1f} {-w*.12:.1f})"')
def boot(x,y,r,back):
    return f'<g transform="translate({x:.1f} {y:.1f}) rotate({r:.0f})">{vol("M-7 -5H5Q8 -2 13 0Q16 2 15 7H-7Z",["#ff7a5c","#d92f4b"] if not back else ["#c94a4a","#96224a"],"#5e0f33",k=2.4,edge="#6b1236",ew=1.2)}<path d="M-7 7H15" stroke="#fff4e6" stroke-width="2.800" stroke-linecap="round"/></g>'
def hero(lA,lB,aA,aB,dy=0,mouth='smile',hair=0,blink=False):
    hx,hy=39,63+dy; T='#0a5a68'; s=''
    def leg(a,cs,off,back):
        x2,y2,fx,fy=limb(hx+off,hy,a[0],9,a[1],8); r=-a[1]*.6 if abs(a[1])>25 else 0
        u=a[1]; cx,cy=fx-3*math.sin(math.radians(u)),fy-3*math.cos(math.radians(u))
        return boot(fx,fy+2,r,back)+tube([(hx+off,hy),(x2,y2),(cx,cy)],14.5,cs,T)+f'<g transform="translate({cx:.1f} {cy:.1f}) rotate({-u:.0f})"><path d="{rr(-8.4,3.500,16.800,4.800,2.400)}" fill="{"#8ff5e4" if not back else "#3fa9a8"}" stroke="{T}" stroke-width="1"/></g>'
    def arm(a,back):
        x2,y2,fx,fy=limb(39+(6 if back else -4),49+dy,a[0],8,a[1],8.5); cs=['#fff','#d5def5'] if not back else ['#c3cdea','#9aa6cf']
        return tube([(39+(6 if back else -4),49+dy),(x2,y2)],8,cs,'#5f6b9c')+tube([(x2,y2),(fx,fy)],5.5,SK if not back else ['#e8ad86','#d08f6c'],'#a8503f')+vol(el(fx,fy,4.8),SK if not back else ['#e8ad86','#d08f6c'],SKD,k=1.8,lo=.4,edge='#a8503f',ew=1)
    s+=arm(aB,True)+leg(lB,['#1b9aa0','#0f7480'],4,True)+leg(lA,['#3fe0cf','#14a5a8'],-3,False)
    s+=vol(f'M27 {45+dy}Q39 {39+dy} 51 {45+dy}L53 {62+dy}H25Z',['#ffffff','#dbe3f7'],'#66749f',k=3,edge='#5f6b9c',ew=1.2)
    s+=vol(f'M24.500 {56+dy}Q39 {53+dy} 53.500 {56+dy}L55 {67+dy}Q46 {73+dy} 39 {69+dy}Q32 {73+dy} 23 {67+dy}Z',['#4fead8','#14a5a8'],'#07505f',k=3.5,edge=T,ew=1.2)
    for x in (31,47): s+=f'<path d="M{x} {43.5+dy}V{57+dy}" stroke="{T}" stroke-width="5.400"/><path d="M{x} {43.5+dy}V{57+dy}" stroke="#27c4bd" stroke-width="3.600"/><circle cx="{x}" cy="{58+dy}" r="2.700" fill="#ffc22e"/><circle cx="{x-.7}" cy="{57.3+dy}" r="1" fill="#fff"/>'
    s+=arm(aA,False); y=dy; h=hair
    s+=vol(el(25,31+y,4.6,5.4),SK,SKD,k=2,edge='#b8644a',ew=1.2)
    s+=vol(el(40,28.5+y,18.5,17.2),['#ffeacd','#fbc79c'],'#c06a4e',k=4.5,lo=.45,hi=.6,edge='#b8644a',ew=1.3)
    s+=f'<ellipse cx="35" cy="{37+y}" rx="4.400" ry="2.700" fill="#ff7f78" opacity=".55" filter="url(#b1)"/><ellipse cx="55" cy="{36+y}" rx="2.600" ry="2.400" fill="#ff7f78" opacity=".5" filter="url(#b1)"/>'
    H=f'M21 {31+y}Q14 {20+y} 20 {12+y+h}Q15 {9+y+h} 15 {4+y+h}Q21 {6+y+h} 26 {4+y+h}Q26 {0+y+h} 30 {-2.500+y+h}Q32 {1+y+h} 38 {1.500+y+h}Q43 {-1.500+y+h} 49 {-1+y+h}Q48 {2.500+y+h} 52 {5+y+h}Q63 {8+y} 60 {24+y}Q57 {16+y} 49 {16.500+y}Q47 {20+y} 41 {20+y}Q43 {17.500+y} 42 {16+y}Q35 {22+y} 29 {20.500+y}Q29 {27+y} 25 {28+y}Q22 {28+y} 21 {31+y}Z'
    str_=f'<path d="M24 {14+y+h}Q32 {5+y+h} 45 {6+y+h}M31 {17+y+h}Q38 {10+y+h} 50 {11+y+h}" stroke="#ffe09a" stroke-width="2.200" fill="none" stroke-linecap="round" opacity=".85"/><path d="M22 {20+y+h}Q24 {14+y+h} 28 {11+y+h}" stroke="#b8330f" stroke-width="2" fill="none" stroke-linecap="round" opacity=".5"/>'
    s+=vol(H,['#ffb648','#ff7a26','#e24a1c'],'#a8261d',k=3,lo=.4,hi=.6,edge='#a32f16',ew=1.3,extra=str_)
    if blink: s+=f'<path d="M39 {31+y}Q42 {33+y} 45 {31+y}M51 {31+y}Q53.500 {33+y} 56 {31+y}" stroke="#4a1d2e" stroke-width="2.200" stroke-linecap="round" fill="none"/>'
    else: s+=eye(42.5,30+y,4.6,6,'#1f8fb0',1)+eye(53,30+y,3.9,5.7,'#1f8fb0',.9)+f'<path d="M37.500 {25+y}Q41 {21.500+y} 46 {23.500+y}M50.500 {23.500+y}Q54 {21.500+y} 57 {24+y}" stroke="#a32f16" stroke-width="2.200" stroke-linecap="round" fill="none"/>'
    s+={'smile':f'<path d="M43.500 {38.500+y}Q48 {42.500+y} 52.500 {38.500+y}" stroke="#7a2440" stroke-width="2.200" fill="none" stroke-linecap="round"/>',
        'open':f'<path d="M42.500 {37.500+y}Q48 {39+y} 54 {37.500+y}Q53.500 {45+y} 48 {45+y}T42.500 {37.500+y}Z" fill="#8a1538"/><path d="M45 {43+y}Q48 {40.500+y} 51.500 {43+y}Q48.500 {45.800+y} 45 {43+y}Z" fill="#ff7f8f"/><path d="M43.500 {38+y}Q48 {39.300+y} 53 {38+y}L52.500 {39.800+y}H44Z" fill="#fff"/>',
        'oh':f'<ellipse cx="48.500" cy="{40.5+y}" rx="3" ry="3.700" fill="#8a1538"/>'}[mouth]
    return s
bb=(23,42,56,97)
up=lambda fs:[f'<g transform="translate(0 8)">{q}</g>' for q in fs]
sp('sTrouserIdle',80,98,40,98,bb,up([hero((-4,0),(6,0),(-14,8),(16,24)),hero((-4,0),(6,0),(-16,4),(18,20),1,'smile',1)]))
run=[]
for i in range(8):
    p=i/8*2*math.pi
    def L(q): a=44*math.sin(q); return (a,a-max(0,46*math.cos(q+.3+math.pi)))
    def A(q): a=-48*math.sin(q); return (a,a+58)
    run.append(hero(L(p),L(p+math.pi),A(p),A(p+math.pi),-2.2*abs(math.cos(p)),'smile',1.4*math.sin(2*p)))
sp('sTrouserRun',80,98,40,98,bb,up(run))
sp('sTrouserAir',80,98,40,98,bb,up([hero((48,-10),(-22,-50),(-120,-140),(120,140),-1,'open',2),hero((-24,-4),(28,10),(-130,-160),(125,155),0,'oh',-1),hero((-18,-6),(22,10),(-155,-170),(155,170),1,'open',1)]))
sp('sTrouserDash',80,98,40,98,bb,[f'<g transform="translate(0 4) rotate(16 40 60)">{hero((30,8),(-58,-72),(-70,-84),(82,96),0,"open",1)}</g>'])
sp('sTrouserSlide',80,98,40,98,bb,up([hero((30,-22),(-8,-30),(128,150),(108,140),0,'oh',-1)]))
# ================= MINX (the tip of the wand is at 6,6)
def minx(k,grab):
    wy=[-14,10,-4][k]; P=['#d9b3ff','#8a4bf2']; D='#3a1690'; E='#4a1fa0'; s=''
    for q in (-1,1):
        x=43+q*17; s+=f'<g transform="rotate({q*(-24+wy)} {43+q*7} 44)"><ellipse cx="{x}" cy="37" rx="14" ry="8.500" fill="#bff3ff" opacity=".75"/><ellipse cx="{x}" cy="35.500" rx="11" ry="5" fill="#fff" opacity=".6"/><path d="M{43+q*6} 41L{x+q*8} 35" stroke="#7fd4f2" stroke-width="1.200"/></g>'
    if grab: d,f=rg('#fff7b0',.95,'#ffd34d',0); s+=d+f'<circle cx="7" cy="7" r="16" fill="{f}"/>'
    else: d,f=rg('#fff7b0',.7,'#ffd34d',0); s+=d+f'<circle cx="7" cy="7" r="10" fill="{f}"/>'
    s+='<path d="M8 8L30 41" stroke="#9a4a12" stroke-width="4.600" stroke-linecap="round"/><path d="M8.500 8L30 40.500" stroke="#ffc22e" stroke-width="2.800" stroke-linecap="round"/>'+f'<path d="{sk(7,7,8)}" fill="#ffb21f"/><path d="{sk(6.6,6.6,6)}" fill="#fffbd6"/>'
    s+=tube([(53,57),(62,57),(65,49)],5,['#b07bff','#7d3fe0'],E)
    s+=vol('M35 46Q42 42 50 46L55 60Q43 67 30 60Z',['#ff9fd0','#e8418c'],'#7a0f55',k=3,edge='#8f1f63',ew=1)
    s+=vol(el(31,43,4.2),P,D,k=1.6,edge=E,ew=1)
    s+=vol('M27 29Q24 18 27 11Q33 12 37 18Q42 16.500 47 18Q51 12 57 11Q60 18 57 29Q60 47 42 47T27 29Z',['#dcb8ff','#9a5cf5','#6a30d8'],D,k=4,lo=.5,hi=.6,edge=E,ew=1.2)
    s+='<path d="M29 15Q32 16 34 20L30 24Q28 19 29 15ZM55 15Q52 16 50 20L54 24Q56 19 55 15Z" fill="#ff9fd0"/>'+eye(36,32,4.4,5.6,'#17a58c',-.6)+eye(48,32,4.4,5.6,'#17a58c',-.6)+'<path d="M40.800 38H43.200L42 39.400Z" fill="#ff8fc0"/><path d="M38 40.500Q40.500 43 42 40.500Q43.500 43 46 40.500" stroke="#3a1690" stroke-width="1.700" fill="none" stroke-linecap="round"/><path d="M33 23Q36 20 40 21" stroke="#fff" stroke-width="2.500" stroke-linecap="round" fill="none" opacity=".6"/>'
    return s
sp('sMinx',84,84,18,18,(0,0,83,83),[f'<g transform="translate(12 12)">{q}</g>' for q in (minx(0,0),minx(1,0),minx(2,1))])
# ================= SCREEN PIECES (white ones get coloured by the game)
d,f=lg('#ffffff',('#f1f1f1',.5),'#dedede')
sp('sButton',64,64,0,0,(0,0,63,63),[f'<path d="{rr(3,8,58,54,18)}" fill="#1a0f33" opacity=".35" filter="url(#b2)"/><path d="{rr(2,5,60,55,18)}" fill="#8f8f98"/>'+d+f'<path d="{rr(2,2,60,53,18)}" fill="{f}"/><path d="{rr(4.500,3.500,55,49,16)}" fill="none" stroke="#fff" stroke-width="1.500" opacity=".8"/>'])
sp('sPanel',96,96,0,0,(0,0,95,95),[f'<path d="{rr(8,13,80,78,24)}" fill="#1a0f33" opacity=".45" filter="url(#b3)"/><path d="{rr(6,5,84,84,24)}" fill="#fff"/>'])
sp('sPill',64,64,0,0,(0,0,63,63),[f'<path d="{rr(1,1,62,62,30)}" fill="#1c1238" opacity=".62"/><path d="{rr(2,2,60,60,29)}" fill="none" stroke="#fff" stroke-width="1.500" opacity=".22"/>'])
sp('sLock',56,56,28,28,(0,0,55,55),['<path d="M18 26V18Q18 8 28 8T38 18V26" fill="none" stroke="#dfe6ff" stroke-width="6"/>'+vol(rr(11,24,34,26,8),['#ffd968','#f59a23'],'#9a4a0a',k=3.5)+'<circle cx="28" cy="35" r="4" fill="#6d3208"/><path d="M28 35V43" stroke="#6d3208" stroke-width="4" stroke-linecap="round"/>'])
pf=[]
for i,p in enumerate(['M84 50L54 74L84 98','M64 50L94 74L64 98','M48 84L74 54L100 84',None,'M52 50L76 74L52 98M80 50L104 74L80 98']):
    c=[('#a77bff','#5a24c4'),('#a77bff','#5a24c4'),('#4fead8','#0d8f98'),('#ffc24d','#f0563c'),('#6cc8ff','#2250c8')][i]; d,f=lg(*c)
    s=f'<circle cx="74" cy="78" r="64" fill="#1a0f33" opacity=".35" filter="url(#b5)"/>'+d+f'<circle cx="74" cy="74" r="65" fill="{f}"/><circle cx="74" cy="74" r="62" fill="none" stroke="#fff" stroke-width="3" opacity=".55"/><ellipse cx="74" cy="40" rx="42" ry="20" fill="#fff" opacity=".2"/>'
    s+=(f'<path d="{p}" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>' if p else f'<path d="{softstar(74,34)}" fill="#fff"/>')
    pf.append(s)
sp('sPad',148,148,74,74,(0,0,147,147),pf)
def word(t,y,size,cs,deep,spc=2):
    d,f=lg(*cs); tx=lambda ex,dx=0,dy=0:f'<text x="{320+dx}" y="{y+dy}" text-anchor="middle" style="font:700 {size}px L;letter-spacing:{spc}px;{ex}">{t}</text>'
    s=f'<g filter="url(#b5)" opacity=".45">{tx("fill:#1a0f33;stroke:#1a0f33;stroke-width:22;stroke-linejoin:round",0,14)}</g>'
    for k in range(9,0,-1): s+=tx(f'fill:{deep};stroke:{deep};stroke-width:18;stroke-linejoin:round',0,k)
    return s+tx('fill:#fff;stroke:#fff;stroke-width:16;stroke-linejoin:round;paint-order:stroke')+d+tx(f'fill:{f}')
sp('sLogo',640,250,320,125,(0,0,639,249),[word('TROUSER',116,118,['#ffc24d','#ff6a2b','#e2371f'],'#5a1a66',3)+word('&amp; MINX',212,84,['#cf9bff','#7a35ea'],'#2f1270',3)+f'<path d="{sk(600,30,20)}" fill="#fff"/><path d="{sk(88,190,16)}" fill="#fff"/><path d="{sk(536,196,11)}" fill="#fff2a8"/>'])
# ================= BACKGROUNDS (normal size, softly out of focus)
TH=[dict(sky=['#2f9bf0','#8fdcff','#eafcff'],far=['#a9dcf0','#d3f3ee'],mid=['#7fd0b8','#a9e6bd'],near=['#3fa889','#5fc48f'],tree='#2f8f7a',haze='#f4fffb'),
    dict(sky=['#4b2a86','#e0527f','#ff9a5c','#ffe0a0'],far=['#c9668f','#ff9f86'],mid=['#93407f','#d3637f'],near=['#5a2768','#8a3a72'],tree='#4a1f5c',haze='#ffd9a0'),
    dict(sky=['#0b1036','#1f2a6b','#4b58b0'],far=['#33438f','#5a6cc0'],mid=['#212e70','#3b4c9c'],near=['#131a4a','#22306e'],tree='#0f1540',haze='#8fa6ff'),
    dict(sky=['#150f2e','#2c2056','#4c3a86'],far=['#3b2f6e','#584a94'],mid=['#2a2154','#403470'],near=['#1a1438','#2a2150'],tree='#140f2c',haze='#9a7fe8')]
def ridge(h,amps,H,jag=0,seed=1):
    pts=[]; R=random.Random(seed); N=160; J=[R.random()-.5 for _ in range(N)]
    for i in range(-2,N+3):
        x=i*8; y=h-sum(a*math.sin(2*math.pi*k*x/1280+p) for a,k,p in amps)-jag*J[i%N]; pts.append((x,y))
    return 'M'+'L'.join(f'{x} {y:.1f}' for x,y in pts)+f'L1310 {H}L-20 {H}Z'
yat=lambda x,h,amps:h-sum(a*math.sin(2*math.pi*k*x/1280+p) for a,k,p in amps)
def cloud(x,y,s,o,c='#fff'):
    d,f=lg('#ffffff',c); i=uid('m')
    shp=f'<ellipse cx="0" cy="26" rx="120" ry="22"/><circle cx="-54" cy="10" r="34"/><circle cx="2" cy="-8" r="48"/><circle cx="58" cy="8" r="36"/><circle cx="-90" cy="22" r="20"/><circle cx="92" cy="22" r="22"/>'
    return f'<g transform="translate({x} {y}) scale({s})" opacity="{o}">{d}<g fill="{f}" filter="url(#b2)">{shp}</g></g>'
sky=[];far=[];mid=[];near=[]
FA=[(46,2,.5),(22,5,1),(12,9,2)];MA=[(34,1,1.2),(26,3,.4),(8,7,2)];NA=[(26,1,2.6),(20,3,1.5)]
for i,t in enumerate(TH):
    d,f=lg(*t['sky']); s=d+f'<rect width="1280" height="720" fill="{f}"/>'; R=random.Random(9+i)
    if i in(0,1):
        cx,cy,r=[(1010,150,46),(660,430,84)][i]; c=['#fffbe0','#fff3c4'][i]
        for q,o in ((r*7,.35),(r*3.4,.5),(r*1.8,.6)): d,f=rg(c,o,c,0); s+=d+f'<circle cx="{cx}" cy="{cy}" r="{q}" fill="{f}"/>'
        rays=''.join(f'<path d="M{cx} {cy}L{cx+1500*math.cos(a-.05):.0f} {cy+1500*math.sin(a-.05):.0f}L{cx+1500*math.cos(a+.05):.0f} {cy+1500*math.sin(a+.05):.0f}Z" fill="{c}"/>' for a in [k*math.pi/9+.1 for k in range(18)])
        s+=f'<g opacity=".1" filter="url(#b9)">{rays}</g><circle cx="{cx}" cy="{cy}" r="{r}" fill="#fffdf0"/>'
        cc=['#cfeeff','#ff9f8a'][i]
        s+=cloud(190,120,1.05,.95,cc)+cloud(560,84,.7,.8,cc)+cloud(1130,250,.9,.75,cc)+cloud(400,260,.6,.6,cc)+cloud(820,300,.55,.5,cc)
    if i==2:
        d,f=rg('#8fa6ff',.35,'#8fa6ff',0); s+=f'<g transform="rotate(-18 640 200)">{d}<ellipse cx="640" cy="210" rx="800" ry="120" fill="{f}"/></g>'
        for _ in range(170): x,y,r=R.random()*1280,R.random()*520,R.random()**3*2+.5; s+=f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.1f}" fill="#fff" opacity="{R.random()*.7+.3:.2f}"/>'
        for x,y in ((210,130),(700,90),(930,300)): s+=f'<path d="{sk(x,y,9)}" fill="#fff"/>'
        d,f=rg('#dfe6ff',.6,'#8fa6ff',0); s+=d+f'<circle cx="1010" cy="150" r="200" fill="{f}"/>'+vol(el(1010,150,56),['#ffffff','#cfd8ff'],'#5a68b8',k=12,lo=.5)+'<g fill="#a9b6ec" opacity=".6"><circle cx="994" cy="138" r="10"/><circle cx="1026" cy="164" r="14"/><circle cx="1020" cy="124" r="6"/></g>'
    if i==3:
        for x,c,o in ((260,'#58e0ff',.28),(820,'#c77bff',.32),(1120,'#58e0ff',.2)): d,f=rg(c,o,c,0); s+=d+f'<circle cx="{x}" cy="430" r="330" fill="{f}"/>'
        s+=f'<path d="M560 -20L720 -20L860 760L360 760Z" fill="#d9c9ff" opacity=".1" filter="url(#b20)"/>'
        for x,h,w in ((40,190,60),(150,110,36),(270,250,64),(430,130,44),(600,90,40),(770,170,56),(900,270,70),(1060,120,40),(1210,210,64)): d,f=lg('#120c28','#33265f'); s+=d+f'<path d="M{x-w} -5Q{x-w*.3} {h*.5} {x} {h}Q{x+w*.35} {h*.45} {x+w} -5Z" fill="{f}"/>'
    sky.append(s)
    hz=lambda H,o: (lambda q:f'<defs><linearGradient id="{q}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{t["haze"]}" stop-opacity="0"/><stop offset="1" stop-color="{t["haze"]}" stop-opacity="{o}"/></linearGradient></defs>',f'url(#{q})') 
    d,f=lg(*t['far']); p=ridge(120,FA,460,10,3); s=d+f'<path d="{p}" fill="{f}" filter="url(#b1)"/>'
    if i<3: s+=clip(p,f'<path d="{ridge(150,[(a,k,q+.5) for a,k,q in FA],460,14,5)}" fill="#fff" opacity=".12"/>')
    far.append(s)
    d,f=lg(*t['mid']); p=ridge(190,MA,490); s=d
    if i<3:
        for k in range(44):
            x=k*1280/44+R.random()*14; y=yat(x,190,MA)+8; h=26+R.random()*34
            s+=''.join(f'<g transform="translate({x+o:.0f} {y:.0f})"><path d="M0 {-h:.0f}L{h*.3:.0f} 6H{-h*.3:.0f}Z" fill="{t["mid"][0]}"/><path d="M0 {-h:.0f}L{h*.3:.0f} 6H0Z" fill="{t["near"][0]}" opacity=".18"/></g>' for o in ((0,) if 30<x<1250 else (0,1280 if x<=30 else -1280)))
    else:
        for x,h in ((120,90),(170,60),(480,110),(760,70),(980,120),(1030,70)): y=yat(x,190,MA)+20; c=R.choice(['#58e0ff','#c77bff']); d2,f2=rg(c,.5,c,0); s+=d2+f'<circle cx="{x}" cy="{y-h*.5:.0f}" r="{h}" fill="{f2}"/><path d="M{x-h*.16:.0f} {y:.0f}L{x-h*.13:.0f} {y-h*.7:.0f}L{x} {y-h}L{x+h*.15:.0f} {y-h*.66:.0f}L{x+h*.17:.0f} {y:.0f}Z" fill="{c}" opacity=".85"/><path d="M{x} {y-h}L{x+h*.15:.0f} {y-h*.66:.0f}L{x+h*.17:.0f} {y:.0f}H{x}Z" fill="#1a1438" opacity=".35"/>'
    s+=f'<path d="{p}" fill="{f}"/>'; mid.append(s)
    d,f=lg(*t['near'][::-1]); p=ridge(200,NA,400); s=d
    if i<3:
        for x,h in ((90,120),(160,84),(430,100),(500,132),(560,80),(840,112),(1080,92),(1140,126)):
            y=yat(x,200,NA)+10; r=h*.3; tc=t['tree']
            s+=f'<rect x="{x-4}" y="{y-h*.5:.0f}" width="8" height="{h*.6:.0f}" fill="{tc}"/>'+''.join(f'<circle cx="{x+a*r:.0f}" cy="{y-h*.62+b*r:.0f}" r="{r*q:.0f}" fill="{tc}"/>' for a,b,q in ((-.6,.2,.75),(.6,.25,.7),(0,-.3,.95)))+f'<circle cx="{x-r*.3:.0f}" cy="{y-h*.62-r*.5:.0f}" r="{r*.5:.0f}" fill="{t["near"][1]}" opacity=".6"/>'
    else:
        for x,h,w in ((60,70,34),(330,110,46),(610,60,30),(890,100,44),(1180,80,36)): y=yat(x,200,NA)+16; s+=f'<path d="M{x-w} {y:.0f}Q{x-w*.3:.0f} {y-h*.5:.0f} {x} {y-h:.0f}Q{x+w*.3:.0f} {y-h*.5:.0f} {x+w} {y:.0f}Z" fill="{t["tree"]}"/>'
    s+=f'<path d="{p}" fill="{f}"/>'+clip(p,f'<path d="{ridge(200,NA,-60).split("L1310")[0]}" fill="none" stroke="{t["haze"]}" stroke-width="12" opacity=".28" filter="url(#b3)"/>'); near.append(s)
sp('sSky',1280,720,0,0,(0,0,1279,719),sky,False); sp('sHillsFar',1280,460,0,0,(0,0,1279,459),far,False); sp('sHillsMid',1280,490,0,0,(0,0,1279,489),mid,False); sp('sHillsNear',1280,400,0,0,(0,0,1279,399),near,False)
ms=[]
for t in TH: i=uid('q'); ms.append(f'<defs><linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{t["haze"]}" stop-opacity="0"/><stop offset=".6" stop-color="{t["haze"]}" stop-opacity=".5"/><stop offset="1" stop-color="{t["haze"]}" stop-opacity="0"/></linearGradient></defs><rect width="64" height="240" fill="url(#{i})"/>')
sp('sMist',64,240,0,0,(0,0,63,239),ms,False)
i=uid('q'); sp('sVignette',640,360,0,0,(0,0,639,359),[f'<defs><radialGradient id="{i}" cx=".5" cy=".5" r=".75"><stop offset=".62" stop-color="#120a2e" stop-opacity="0"/><stop offset="1" stop-color="#120a2e" stop-opacity=".5"/></radialGradient></defs><rect width="640" height="360" fill="url(#{i})"/>'],False)
