python3 levels.py; python3 - <<'P'
import json,sys;sys.path.insert(0,'/tmp/tm')
import levels
json.dump([dict(name=l.name,rows=l.rows(),solved=l.solved(),magic=l.magic,moves=[[list(a),list(b)] for a,b in (l.sol or ([],[]))[0]],kit=l.kit,kits=[list(c) for c in (l.sol[2] if l.sol and len(l.sol)>2 else [])],magicCells=[list(c) for c in (l.sol or ([],[]))[1]]) for l in levels.A],open('/tmp/tm/build/levels.json','w'))
P
node solve.js $1
