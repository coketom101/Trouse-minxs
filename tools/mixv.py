import json,wave,numpy as np,subprocess,glob
S=['title','2_0_9999','6_0_9999','9_13_9999','14_0_9999','10_13_9999','build'];R=44100
rd=lambda f:(lambda w:np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(np.float32)/32768)(wave.open(f))
subprocess.run('ffmpeg -v error -y -i build/snd/musTheme.ogg -ac 1 -ar 44100 build/mm.wav',shell=True,check=True)
J=[json.load(open(f'build/v_{s}.json')) for s in S];T=sum(j['len'] for j in J);n=int(T*R)+R;m=np.resize(rd('build/mm.wav'),n)*.35
o=0;c={}
for j in J:
    for t,s in j['s']:
        if s=='musTheme' or t>j['len']: continue
        x=c.setdefault(s,rd(f'build/snd/{s}.wav'));k=int((o+t)*R);m[k:k+len(x)]+=x[:n-k]*.6
    o+=j['len']
e=int(T*R);m[e-2*R:e]*=np.linspace(1,0,2*R);m=np.clip(m[:e],-1,1)
w=wave.open('build/mix.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((m*32767).astype('<i2').tobytes());w.close()
open('build/l.txt','w').write(''.join(f"file 'v_{s}.mp4'\n" for s in S))
subprocess.run('ffmpeg -v error -y -f concat -i build/l.txt -i build/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 128k -shortest -movflags +faststart out/gameplay.mp4',shell=True,check=True)
