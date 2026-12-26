import json
from PIL import Image
B='/tmp/tm/build';m=json.load(open(B+'/sprites.json'));import os;O='/tmp/tm/out/spritesheets';os.makedirs(O,exist_ok=True)
G={'characters':['sTrouserIdle','sTrouserRun','sTrouserAir','sTrouserDash','sTrouserSlide','sMinx','sSlime','sPrickle','sBee','sBall'],'level-pieces':['sGround','sThin','sBlock','sMagic','sCrumble','sMover','sSurprise','sDoor','sPortal','sCannon','sSpikeUp','sSpikeDown','sSpikeLeft','sSpikeRight','sSpring','sFlagLimp','sFlagBlue','sFlagExit','sBush','sGrass','sRock','sFence','sArrow'],'items-and-buttons':['sStar','sShot','sHeart','sGem','sKey','sClock','sLock','sPuff','sGlow','sShadow','sRubber','sButton','sPanel','sPill','sPad','sLogo'],'letters':['sFont'],'backgrounds':['sSky','sHillsFar','sHillsMid','sHillsNear','sMist','sVignette']}
assert sorted(sum(G.values(),[]))==sorted(m),set(m)^set(sum(G.values(),[]))
idx={}
for g,ns in G.items():
    W=1560 if g!='backgrounds' else 2576;x=y=8;h=0;pos=[]
    for n in ns:
        for i in range(m[n]['n']):
            w=m[n]['w'];
            if x+w+8>W:x=8;y+=h+8;h=0
            pos.append((n,i,x,y));x+=w+8;h=max(h,m[n]['h'])
    s=Image.new('RGBA',(W,y+h+8))
    for n,i,a,b in pos:
        f=Image.open(f'{B}/frames/{n}_{i}.png');s.paste(f,(a,b));idx.setdefault(g+'.png',[]).append(dict(sprite=n,frame=i,x=a,y=b,w=m[n]['w'],h=m[n]['h']))
    s.save(f'{O}/{g}.png')
json.dump(idx,open(O+'/where-things-are.json','w'),indent=1)
