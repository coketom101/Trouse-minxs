# compile with GameMaker's own compiler:  gm.sh [platform command]
P=${1:-Linux}; C=${2:-Compile}; D=/tmp/igor; rm -rf /tmp/gmtest; cp -r /tmp/tm/out/TrouserAndMinx /tmp/gmtest; rm -rf $D/c2 $D/out $D/tmp; mkdir -p $D/c2 $D/out $D/tmp
timeout 280 $D/linux/x64/Igor -rp $D/rt/runtime-2024.14.4.268 -cache $D/c2 -temp $D/tmp -project /tmp/gmtest/TrouserAndMinx.yyp -runtime VM -of $D/out/${3:-game} -tf ${4:-game.zip} -lf $D/licence.plist -uf $D/uf -prefabs $D/pf -v -- $P $C > /tmp/igor/comp.log 2>&1; echo "igor exit $?"
grep -nE 'rror|ailed|xception' /tmp/igor/comp.log | grep -v local_settings | head -${N:-25}; ls -la $D/out
