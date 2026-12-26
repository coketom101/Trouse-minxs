import json
H=14
class L:
    def __init__(s,name,theme,magic,w,tip=''): s.tip=tip;s.name=name;s.theme=theme;s.magic=magic;s.w=w;s.g=[['.']*w for _ in range(H)];s.sol=None
    def r(s,x,y,w,h,c='G'):
        for j in range(y,y+h):
            for i in range(x,x+w): s.g[j][i]=c
        return s
    def p(s,x,y,t):   # text laid along a row
        for i,c in enumerate(t):
            if c!=' ': s.g[y][x+i]=c
        return s
    def rows(s): return [''.join(r) for r in s.g]
    def solved(s):  # rows with blue blocks moved / magic placed where a player would put them
        g=[r[:] for r in s.g]
        if s.sol:
            mv,mg=s.sol
            for (a,b),(c,d) in mv: assert g[b][a]=='B',(s.name,a,b); g[b][a]='.'; g[d][c]='B'
            for c,d in mg: assert g[d][c]=='.',(s.name,c,d,g[d][c]); g[d][c]='B'
        return [''.join(r) for r in g]
A=[]
# 1 -------------------------------------------------- running, jumping, checkpoint (after the video's first level)
l=L('First Steps',0,0,58,'move');A.append(l)
l.r(0,12,10,2).p(1,11,'bPg MgMab')
l.r(13,10,4,1).r(14,11,2,1).p(13,9,'bC g'); l.r(12,6,3,1,'H').p(12,5,'M M')
l.r(20,12,8,2).p(21,11,'g M b a')
l.r(21,8,4,1,'H').p(22,7,'L')
l.r(31,11,6,3).p(32,10,'bEgr')
l.r(38,8,3,1,'H').p(39,7,'M')
l.r(43,12,15,2).p(44,11,'g*b CfffE  X g')
# 2 -------------------------------------------------- throwing stars, thin platforms, spikes
l=L('Star Power',0,0,66,'throw');A.append(l)
l.r(0,12,9,2).p(1,11,'bP*g Eb')
l.r(11,10,5,1).r(12,11,3,1).p(12,9,'E b')
l.r(18,10,2,2).p(18,9,'*')
l.r(16,7,7,1,'H').p(17,6,'g  Mg'); l.r(19,3,2,1).p(18,3,'S').p(21,3,'S').p(19,2,'L')
l.r(22,10,5,1).r(23,11,3,1).p(23,9,'bE')
l.r(29,12,8,2).p(30,11,'CggSSg')
l.r(39,9,2,5).p(39,8,'M').r(41,12,9,2).p(42,11,'E * E b')
l.r(43,8,4,1,'H').p(44,7,'MM')
l.r(50,9,3,5).p(51,8,'E').r(55,11,11,3).p(56,10,'gSbCrg  X')
# --------------------------------------------------- dash
l=L('Dash Away',0,0,64,'dash');A.append(l)
l.r(0,12,9,2).p(1,11,'bPg  a')
l.r(16,12,7,2).p(17,11,'gC b').p(12,8,'M')
l.r(23,9,3,5).p(24,8,'*').r(26,9,2,1)
l.r(35,9,5,5).p(36,8,'g E').p(31,6,'M')
l.r(40,12,9,2).p(41,11,'C  Eg').r(43,8,3,1,'H').p(44,7,'L')
l.r(49,12,1,2).r(56,10,8,4).p(57,9,'gb  X').p(52,8,'M')
# 3 -------------------------------------------------- blue blocks
l=L('Minx Helps',1,0,56,'minx');A.append(l)
l.r(0,12,7,2).p(1,11,'bP  ag')
l.p(9,9,'B').p(12,5,'B')
l.r(16,10,5,1).r(17,11,3,1).p(17,9,'bCg')
l.p(23,7,'B')
l.r(28,8,5,1).r(29,9,3,1).p(28,7,'g E b').r(29,10,3,1,'S')
l.p(35,4,'B').p(37,11,'B').p(33,11,'M')
l.r(33,12,3,2)
l.r(43,7,4,1).r(44,8,2,1).p(43,6,'gC b')
l.r(49,10,7,4).p(50,9,'gM  X')
l.sol=([((9,9),(9,11)),((12,5),(13,10)),((23,7),(24,9)),((35,4),(36,8)),((37,11),(40,8))],[])
# 4 -------------------------------------------------- springs
l=L('Spring Fling',0,0,62);A.append(l)
l.r(0,12,10,2).p(1,11,'bPg a T')
l.r(11,6,5,1).r(12,7,3,1).p(12,5,'gMb')
l.r(18,12,7,2).p(19,11,'gCE T')
l.r(22,4,3,1,'H').p(23,3,'L')
l.r(26,5,4,9).p(27,4,'gM')
l.r(30,12,8,2).r(30,11,4,1,'S').p(35,11,'T')
l.r(38,5,3,9).p(39,4,'b')
l.r(43,12,8,2).p(44,11,'C KgT')
l.r(51,7,4,1,'H').p(52,6,'MM')
l.r(56,8,6,6).p(57,7,'gb X')
# --------------------------------------------------- riding and crumbling
l=L('Moving On',1,0,72,'ride');A.append(l)
l.r(0,12,8,2).p(1,11,'bPg a')
l.p(13,11,'W').p(13,7,'M')
l.r(19,11,5,3).p(20,10,'gC b')
l.r(24,11,5,1,'R').p(26,8,'M').r(29,11,4,3).p(30,10,'E g')
l.p(36,8,'V').p(36,3,'L')
l.r(39,5,5,1).r(40,6,3,1).p(39,4,'gC* b')
l.r(45,6,2,1,'R').r(49,7,2,1,'R').p(49,4,'M').r(53,8,2,1,'R')
l.r(57,10,3,4).p(58,9,'g').p(65,9,'W').r(70,9,2,5).p(71,8,'X').p(65,6,'M')
# 5 -------------------------------------------------- the tunnel (after the video's block level)
l=L('The Tunnel',3,0,60);A.append(l)
l.r(0,12,60,2).r(0,0,60,2).p(1,11,'rPg a')
l.r(8,5,30,2).r(8,7,2,3).r(8,2,2,3)
l.p(8,10,'B').p(8,11,'B')            # a door made of blue blocks
l.r(12,9,8,1).p(13,8,'*rM').p(13,11,'EgrE')
l.r(20,7,1,3).p(20,10,'B').p(20,11,'B')
l.r(24,11,2,1).r(24,10,2,1,'S').p(22,11,'g')
l.p(29,11,'C rE').r(37,7,1,3).p(37,10,'B').p(37,11,'B').p(35,11,'a')
l.r(42,8,4,4).p(43,7,'gK').p(40,5,'B')
l.r(49,9,3,3).p(49,8,'S S').p(50,8,'M').r(46,11,3,1,'S')
l.p(54,11,'g r X')
l.sol=([((8,10),(6,8)),((8,11),(5,8)),((20,10),(22,9)),((20,11),(23,8)),((37,10),(35,8)),((37,11),(34,8)),((40,5),(40,10))],[])
# --------------------------------------------------- wall jumps
l=L('Up the Wall',3,0,56,'wall');A.append(l)
l.r(0,12,56,2).r(0,0,56,1).p(1,11,'rPg a')
l.r(9,5,2,5).r(14,4,3,8).p(12,6,'M')
l.r(9,3,1,2)
l.p(15,3,'C').r(17,8,4,4).p(18,7,'gE')
l.r(26,3,2,7).r(31,6,3,6).p(29,8,'M').p(27,2,'*').r(21,11,2,1,'S')
l.p(32,5,'gC').r(34,11,7,1,'S').r(37,1,2,6)
l.r(41,6,3,6).p(42,5,'g').r(44,11,2,1,'S').r(46,8,10,4).p(47,7,'K  r g X').r(47,4,3,1,'H').p(48,3,'M')
# 6 -------------------------------------------------- purple magic (after the video's spike cave)
l=L('Purple Magic',3,8,58,'magic');A.append(l)
l.r(0,0,58,2).r(0,2,1,12).r(57,2,1,12).r(0,12,58,2).r(1,11,56,1,'S').r(1,2,9,1,'S')
l.r(2,9,5,1).r(3,10,3,1).p(2,8,'rPaCg')
l.r(14,10,3,2).p(15,9,'C')
l.r(11,2,12,2).r(11,4,12,1,'S')
l.r(24,8,4,1).r(25,9,2,1).p(24,7,'gMK')
l.r(33,10,2,2).p(33,9,'L')
l.r(38,6,4,1).p(39,5,'C').r(39,7,2,1)
l.r(46,9,2,3).p(46,8,'M')
l.r(51,7,6,5).p(52,6,'g rX')
l.sol=([],[(8,9),(9,9),(12,10),(19,9),(20,9),(22,8),(30,8),(31,9),(36,8),(44,7),(43,7),(49,8)])
# 7 -------------------------------------------------- night, prickles
l=L('Prickle Night',2,0,68);A.append(l)
l.r(0,12,12,2).p(1,11,'bPg *a E g')
l.r(12,10,3,4).r(15,12,10,2).p(16,11,'K  E  Kg').r(17,8,5,1,'H').p(18,7,'M*M')
l.r(25,9,3,5).p(26,8,'b')
l.r(30,8,4,1).r(31,9,2,1).p(30,7,'g Cg').r(31,10,2,1,'S')
l.r(36,10,4,1).p(36,9,'g*E')
l.r(42,8,2,1,'H').r(45,6,3,1,'H').p(46,5,'L')
l.r(42,12,12,2).p(43,11,'E K SSgT')
l.r(54,6,3,8).p(55,5,'M')
l.r(57,12,11,2).p(58,11,'C K E  X')
# --------------------------------------------------- bees
l=L('Busy Bees',0,0,78,'bees');A.append(l)
l.r(0,12,9,2).p(1,11,'bPg a').p(7,11,'g')
l.p(12,10,'Y').p(12,7,'M').r(15,11,5,3).p(16,10,'gC b')
l.r(20,11,4,1,'R').p(22,8,'Y').r(24,9,4,5).p(25,8,'*g')
l.p(31,8,'Y').p(31,5,'M').r(34,10,5,4).p(35,9,'C E')
l.p(43,10,'W').p(43,7,'Y').r(48,8,3,6).p(49,7,'L')
l.r(51,12,8,2).p(52,11,'g C E').p(55,8,'Y').p(55,5,'M')
l.r(59,9,2,5).p(64,8,'V').p(64,2,'M').r(68,6,10,8).p(69,5,'g bE  X').p(72,3,'Y')
# 8 -------------------------------------------------- everything
l=L('The Big Adventure',1,6,96);A.append(l)
l.r(0,12,9,2).p(1,11,'bPg a E')
l.r(11,10,3,1,'H').r(15,8,3,1,'H').p(16,7,'M').r(19,6,3,8).p(20,5,'*')
l.r(22,12,10,2).p(23,11,'KgrC K T').r(26,7,3,1,'H').p(27,6,'L')
l.r(32,5,3,9).p(33,4,'b')
l.p(37,5,'B').p(39,9,'B')
l.r(43,7,5,1).r(44,8,3,1).p(43,6,'gCEb').r(44,9,3,1,'S')
l.r(48,12,14,2).r(48,11,14,1,'S').r(54,9,2,3).p(54,8,'M')
l.r(62,8,6,6).p(63,7,'gC* ')
l.r(68,12,9,2).p(69,11,'E K E T').r(70,8,4,1,'H').p(71,7,'MM')
l.r(77,5,3,9).p(78,4,'g')
l.r(82,9,14,5).p(83,8,'K rgffff X')
l.sol=([((37,5),(37,6)),((39,9),(40,7))],[(50,8),(51,8),(52,9),(57,9),(58,9),(60,9)])
def gml():
    o='// The story levels. Each letter is one square: the key is at the top of scr_config.\n// Try changing a few letters and pressing F5!\n\nfunction tm_story_setup() {\n    global.story = [];\n'
    for l in A:
        o+=f'\n    array_push(global.story, tm_level_from_rows("{l.name}", {l.theme}, {l.magic}, [\n'+',\n'.join(f'        "{r}"' for r in l.rows())+'\n    ]'+(f', "{l.tip}"' if l.tip else '')+'));\n'
    return o+'}\n'
if __name__=='__main__':
    for l in A:
        t=''.join(l.rows()); assert t.count('P')==1 and t.count('X')==1,(l.name,t.count('P'),t.count('X'))
        assert all(c in '.GHBST*LMEKYWVRCPXbgrfa' for c in t)
        # nothing that needs a floor may float
        for y in range(H-1):
            for x in range(l.w):
                if l.g[y][x] in 'EKCPXbgrfaT' and l.g[y+1][x] not in 'GHBR': print('floating',l.name,x,y,l.g[y][x])
    open('/tmp/tm/src/scripts/scr_story_levels.gml','w').write(gml())
    json.dump([dict(name=l.name,rows=l.rows(),solved=l.solved(),magic=l.magic) for l in A],open('/tmp/tm/build/levels.json','w'))
