import json,os,shutil,uuid,wave,glob,re
from PIL import Image
P='/tmp/tm/out/TrouserAndMinx'; NAME='TrouserAndMinx'
B='/tmp/tm/build'; SRC='/tmp/tm/src'
shutil.rmtree(P,ignore_errors=True); os.makedirs(P)
NS=uuid.UUID('8d6f2f0e-6a55-4a3e-9d6c-3b5f5f0a7711')
gid=lambda *a:str(uuid.uuid5(NS,'/'.join(map(str,a))))
def dump(o,ind=0):
    # GameMaker's own style: trailing commas are allowed, plain JSON is too
    return json.dumps(o,indent=2)
def w(path,txt):
    p=f'{P}/{path}'; os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'w',newline='\n').write(txt)
res=[]; folders=set()
def folder(f): folders.add(f); return {'name':f.split('/')[-1],'path':f'folders/{f}.yy'}
def base(t,n,f,**k): return {f'${t}':'','%Name':n,**k,'name':n,'parent':folder(f),'resourceType':t,'resourceVersion':'2.0'}
def add(kind,n,o,): w(f'{kind}/{n}/{n}.yy',dump(o)); res.append({'id':{'name':n,'path':f'{kind}/{n}/{n}.yy'}})
# --- font widths become part of scr_font
ws=json.load(open(B+'/widths.json'))
os.makedirs(SRC+'/scripts',exist_ok=True)
open(SRC+'/scripts/scr_font.gml','w').write('// How wide each letter in sFont is, from space (32) to ~ (126).\nglobal.font_widths = [\n'+''.join('    '+', '.join(map(str,ws[i:i+16]))+(',\n' if i+16<95 else '\n') for i in range(0,95,16))+'];\n')
# --- sprites
meta=json.load(open(B+'/sprites.json'))
grp=lambda n:'Sprites/'+('Trouser and Minx' if n.startswith(('sTrouser','sMinx','sShot')) else 'Enemies' if n in('sSlime','sPrickle','sBee','sBall') else 'Background' if n in('sSky','sHillsFar','sHillsMid','sHillsNear','sMist','sVignette') else 'Screen' if n in('sPad','sFont','sRubber','sPuff','sGlow','sButton','sPanel','sPill','sLogo','sLock','sShadow','sClock') else 'Scenery' if n in('sBush','sGrass','sRock','sFence','sArrow') else 'Level pieces')
for n,m in sorted(meta.items()):
    sp={'name':n,'path':f'sprites/{n}/{n}.yy'}; ly=gid(n,'layer'); fr=[gid(n,'f',i) for i in range(m['n'])]
    for i,f in enumerate(fr):
        d=f'{P}/sprites/{n}/layers/{f}'; os.makedirs(d)
        shutil.copy(f'{B}/frames/{n}_{i}.png',f'{P}/sprites/{n}/{f}.png'); shutil.copy(f'{B}/frames/{n}_{i}.png',f'{d}/{ly}.png')
    l,t,r,b=m['bbox']
    keys=[{'$Keyframe<SpriteFrameKeyframe>':'','Channels':{'0':{'$SpriteFrameKeyframe':'','Id':{'name':f,'path':sp['path']},'resourceType':'SpriteFrameKeyframe','resourceVersion':'2.0'}},'Disabled':False,'id':gid(n,'k',i),'IsCreationKey':False,'Key':float(i),'Length':1.0,'resourceType':'Keyframe<SpriteFrameKeyframe>','resourceVersion':'2.0','Stretch':False} for i,f in enumerate(fr)]
    ks=lambda T,K=[]:{f'$KeyframeStore<{T}>':'','Keyframes':K,'resourceType':f'KeyframeStore<{T}>','resourceVersion':'2.0'}
    seq={'$GMSequence':'','%Name':n,'autoRecord':True,'backdropHeight':768,'backdropImageOpacity':0.5,'backdropImagePath':'','backdropWidth':1366,'backdropXOffset':0.0,'backdropYOffset':0.0,'events':ks('MessageEventKeyframe'),'eventStubScript':None,'eventToFunction':{},'length':float(m['n']),'lockOrigin':False,'moments':ks('MomentsEventKeyframe'),'name':n,'playback':1,'playbackSpeed':0.0,'playbackSpeedType':0,'resourceType':'GMSequence','resourceVersion':'2.0','showBackdrop':True,'showBackdropImage':False,'timeUnits':1,
      'tracks':[{'$GMSpriteFramesTrack':'','builtinName':0,'events':[],'inheritsTrackColour':True,'interpolation':1,'isCreationTrack':False,'keyframes':ks('SpriteFrameKeyframe',keys),'modifiers':[],'name':'frames','resourceType':'GMSpriteFramesTrack','resourceVersion':'2.0','spriteId':None,'trackColour':0,'tracks':[],'traits':0}],
      'visibleRange':None,'volume':1.0,'xorigin':m['ox'],'yorigin':m['oy']}
    add('sprites',n,base('GMSprite',n,grp(n),bboxMode=2,bbox_bottom=b,bbox_left=l,bbox_right=r,bbox_top=t,collisionKind=1,collisionTolerance=0,DynamicTexturePage=False,edgeFiltering=False,For3D=False,
      frames=[{'$GMSpriteFrame':'','%Name':f,'name':f,'resourceType':'GMSpriteFrame','resourceVersion':'2.0'} for f in fr],gridX=0,gridY=0,height=m['h'],HTile=False,
      layers=[{'$GMImageLayer':'','%Name':ly,'blendMode':0,'displayName':'default','isLocked':False,'name':ly,'opacity':100.0,'resourceType':'GMImageLayer','resourceVersion':'2.0','visible':True}],
      nineSlice=None,origin=9,preMultiplyAlpha=False,sequence=seq,swatchColours=None,swfPrecision=0.5,textureGroupId={'name':'Default','path':'texturegroups/Default'},type=0,VTile=False,width=m['w']))
# --- sounds
for f in sorted(glob.glob(B+'/snd/*')):
    fn=os.path.basename(f); n=fn.split('.')[0]; os.makedirs(f'{P}/sounds/{n}'); shutil.copy(f,f'{P}/sounds/{n}/{fn}')
    if fn.endswith('wav'):
        q=wave.open(f); dur=q.getnframes()/q.getframerate()
    else: dur=32.0
    add('sounds',n,base('GMSound',n,'Sounds',audioGroupId={'name':'audiogroup_default','path':'audiogroups/audiogroup_default'},bitDepth=1,bitRate=128,compression=0 if fn.endswith('wav') else 1,conversionMode=0,duration=round(dur,6),preload=False,sampleRate=44100,soundFile=fn,type=0,volume=0.8 if n!='musTheme' else 0.45))
# --- scripts
order=['scr_config','scr_story_levels','scr_input','scr_level','scr_build','scr_move','scr_ui','scr_font']
for n in order:
    add('scripts',n,base('GMScript',n,'Scripts',isCompatibility=False,isDnD=False)); shutil.copy(f'{SRC}/scripts/{n}.gml',f'{P}/scripts/{n}/{n}.gml')
# --- objects:  name: (sprite, parent, persistent, folder)
O={'oControl':(None,None,True,'Screens'),'oTitle':(None,None,0,'Screens'),'oLevels':(None,None,0,'Screens'),'oEditor':(None,None,0,'Screens'),'oGame':(None,None,0,'Screens'),
'oTrouser':('sTrouserIdle',None,0,'Heroes'),'oMinx':(None,None,0,'Heroes'),'oShot':('sShot',None,0,'Heroes'),
'oSolid':(None,None,0,'Level pieces'),'oGround':('sGround','oSolid',0,'Level pieces'),'oBlock':('sBlock','oSolid',0,'Level pieces'),'oMagic':('sMagic','oSolid',0,'Level pieces'),'oThin':('sThin',None,0,'Level pieces'),'oSpike':('sSpikeUp',None,0,'Level pieces'),'oSpring':('sSpring',None,0,'Level pieces'),'oCheckpoint':('sFlagBlue',None,0,'Level pieces'),'oExit':('sFlagExit',None,0,'Level pieces'),'oScenery':('sBush',None,0,'Level pieces'),
'oPickup':(None,None,0,'Pickups'),'oStar':('sStar','oPickup',0,'Pickups'),'oHeart':('sHeart','oPickup',0,'Pickups'),'oGem':('sGem','oPickup',0,'Pickups'),
'oEnemy':(None,None,0,'Enemies'),'oSlime':('sSlime','oEnemy',0,'Enemies'),'oPrickle':('sPrickle','oEnemy',0,'Enemies'),'oBee':('sBee','oEnemy',0,'Enemies'),'oMover':('sMover','oThin',0,'Level pieces'),'oCrumble':('sCrumble','oSolid',0,'Level pieces'),'oSurprise':('sSurprise','oSolid',0,'Level pieces'),'oDoor':('sDoor','oSolid',0,'Level pieces'),'oPortal':('sPortal',None,0,'Level pieces'),'oCannon':('sCannon','oSolid',0,'Level pieces'),'oBall':('sBall','oEnemy',0,'Enemies'),'oKey':('sKey','oPickup',0,'Pickups'),'oPuff':('sPuff',None,0,'Screens')}
ET={'Create':0,'Destroy':1,'Alarm':2,'Step':3,'Other':7,'Draw':8}
objmeta={}
for n,(s,par,pers,fo) in O.items():
    ev=[]; os.makedirs(f'{P}/objects/{n}')
    for f in sorted(glob.glob(f'{SRC}/objects/{n}/*.gml')):
        e=os.path.basename(f)[:-4]; k,num=e.split('_'); shutil.copy(f,f'{P}/objects/{n}/{e}.gml')
        ev.append({'$GMEvent':'','%Name':'','collisionObjectId':None,'eventNum':int(num),'eventType':ET[k],'isDnD':False,'name':'','resourceType':'GMEvent','resourceVersion':'2.0'})
    rid=lambda k,z:{'name':z,'path':f'{k}/{z}/{z}.yy'} if z else None
    add('objects',n,base('GMObject',n,'Objects/'+fo,eventList=ev,managed=True,overriddenProperties=[],parentObjectId=rid('objects',par),persistent=bool(pers),physicsAngularDamping=0.1,physicsDensity=0.5,physicsFriction=0.2,physicsGroup=1,physicsKinematic=False,physicsLinearDamping=0.1,physicsObject=False,physicsRestitution=0.1,physicsSensor=False,physicsShape=1,physicsShapePoints=[],physicsStartAwake=True,properties=[],solid=False,spriteId=rid('sprites',s),spriteMaskId=None,visible=True))
    objmeta[n]=dict(sprite=s,parent=par,persistent=bool(pers))
assert set(os.listdir(SRC+'/objects'))<=set(O)
# --- rooms
RO=[('rmBoot','oControl'),('rmTitle','oTitle'),('rmLevels','oLevels'),('rmEditor','oEditor'),('rmPlay','oGame')]
for n,o in RO:
    lay=dict(effectEnabled=True,effectType=None,gridX=32,gridY=32,hierarchyFrozen=False,inheritLayerDepth=False,inheritLayerSettings=False,inheritSubLayers=True,inheritVisibility=True,layers=[])
    iname='inst_'+gid(n,o)[:8].upper()
    add('rooms',n,base('GMRoom',n,'Rooms',creationCodeFile='',inheritCode=False,inheritCreationOrder=False,inheritLayers=False,instanceCreationOrder=[{'name':iname,'path':f'rooms/{n}/{n}.yy'}],isDnd=False,
     layers=[{'$GMRInstanceLayer':'','%Name':'Instances','depth':0,**lay,'instances':[{'$GMRInstance':'','%Name':iname,'colour':4294967295,'frozen':False,'hasCreationCode':False,'ignore':False,'imageIndex':0,'imageSpeed':1.0,'inheritCode':False,'inheritedItemId':None,'inheritItemSettings':False,'isDnd':False,'name':iname,'objectId':{'name':o,'path':f'objects/{o}/{o}.yy'},'properties':[],'resourceType':'GMRInstance','resourceVersion':'2.0','rotation':0.0,'scaleX':1.0,'scaleY':1.0,'x':0.0,'y':0.0}],'name':'Instances','properties':[],'resourceType':'GMRInstanceLayer','resourceVersion':'2.0','userdefinedDepth':False,'visible':True},
      {'$GMRBackgroundLayer':'','%Name':'Background','animationFPS':15.0,'animationSpeedType':0,'colour':4278190080+0x40212b,'depth':10000,**lay,'hspeed':0.0,'htiled':False,'name':'Background','properties':[],'resourceType':'GMRBackgroundLayer','resourceVersion':'2.0','spriteId':None,'stretch':False,'userdefinedAnimFPS':False,'userdefinedDepth':True,'visible':True,'vspeed':0.0,'vtiled':False,'x':0,'y':0}],
     parentRoom=None,physicsSettings={'inheritPhysicsSettings':False,'PhysicsWorld':False,'PhysicsWorldGravityX':0.0,'PhysicsWorldGravityY':10.0,'PhysicsWorldPixToMetres':0.1},
     roomSettings={'Height':720,'inheritRoomSettings':False,'persistent':False,'Width':1280},sequenceId=None,
     views=[{'hborder':32,'hport':720,'hspeed':-1,'hview':720,'inherit':False,'objectId':None,'vborder':32,'visible':i==0,'vspeed':-1,'wport':1280,'wview':1280,'xport':0,'xview':0,'yport':0,'yview':0} for i in range(8)],
     viewSettings={'clearDisplayBuffer':True,'clearViewBackground':False,'enableViews':True,'inheritViewSettings':False},volume=1.0))
allf=set()
for f in folders:
    pt=f.split('/')
    for i in range(len(pt)): allf.add('/'.join(pt[:i+1]))
yyp={'$GMProject':'v1','%Name':NAME,'AudioGroups':[{'$GMAudioGroup':'v1','%Name':'audiogroup_default','exportDir':'','name':'audiogroup_default','resourceType':'GMAudioGroup','resourceVersion':'2.0','targets':-1}],
'configs':{'children':[],'name':'Default'},'defaultScriptType':1,'Folders':[{'$GMFolder':'','%Name':f.split('/')[-1],'folderPath':f'folders/{f}.yy','name':f.split('/')[-1],'resourceType':'GMFolder','resourceVersion':'2.0'} for f in sorted(allf)],
'ForcedPrefabProjectReferences':[],'IncludedFiles':[],'isEcma':False,'LibraryEmitters':[],'MetaData':{'IDEVersion':'2024.14.4.268'},'name':NAME,'resources':res,'resourceType':'GMProject','resourceVersion':'2.0','RoomOrderNodes':[{'roomId':{'name':n,'path':f'rooms/{n}/{n}.yy'}} for n,_ in RO],'templateType':'game',
'TextureGroups':[{'$GMTextureGroup':'','%Name':'Default','autocrop':True,'border':2,'compressFormat':'bz2','customOptions':'','directory':'','groupParent':None,'isScaled':True,'loadType':'default','mipsToGenerate':0,'name':'Default','resourceType':'GMTextureGroup','resourceVersion':'2.0','targets':-1}]}
shutil.copytree('/tmp/tm/opt/android',P+'/options/android')
w(NAME+'.yyp',dump(yyp))
json.dump(dict(objects=objmeta,rooms=RO),open(B+'/meta.json','w'))
print(len(res),'resources')
