import numpy as np,wave,subprocess,os
R=44100;O='/tmp/tm/build/snd';os.makedirs(O,exist_ok=True)
def env(n,a=.005,d=8): t=np.arange(n)/R; return np.minimum(1,t/a)*np.exp(-t*d)
def tone(f0,f1,s,kind='sq',d=8,v=.4):
    n=int(s*R);f=np.geomspace(f0,f1,n);p=np.cumsum(f)/R*2*np.pi
    w={'sq':np.tanh(3*np.sin(p)),'sin':np.sin(p)+.3*np.sin(2*p),'tri':2/np.pi*np.arcsin(np.sin(p))}[kind]
    return w*env(n,d=d)*v
def seq(notes,step,s=.18,kind='tri',d=10,v=.45):
    out=np.zeros(int((len(notes)*step+s)*R)+10)
    for i,f in enumerate(notes):
        x=tone(f,f,s,kind,d,v);k=int(i*step*R);out[k:k+len(x)]+=x
    return out
def noise(s,d,v,lp=.3):
    x=np.random.default_rng(1).normal(size=int(s*R));y=np.convolve(x,np.ones(int(1/lp))/int(1/lp),'same');return y*env(len(y),d=d)*v
def mix(a,b): n=max(len(a),len(b));o=np.zeros(n);o[:len(a)]+=a;o[:len(b)]+=b;return o
def save(n,x,p=.7):
    x=x/max(1e-6,abs(x).max())*p;x[-200:]*=np.linspace(1,0,200)
    with wave.open(f'{O}/{n}.wav','wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
save('sndJump',tone(280,620,.2,'tri',9),.5); save('sndThrow',mix(tone(900,500,.13,'tri',18),noise(.12,30,.2)),.45)
save('sndPickup',seq([988,1319],.06,.25),.5); save('sndHeart',seq([659,784,1047],.07,.3),.5)
save('sndHurt',mix(tone(400,110,.35,'sq',7,.3),noise(.15,20,.2)),.5); save('sndStomp',mix(tone(320,90,.16,'sin',14),noise(.08,40,.3)),.6)
x=tone(170,760,.35,'sin',5);t=np.arange(len(x))/R;save('sndSpring',x*(1+.5*np.sin(2*np.pi*24*t)),.55)
save('sndFlag',seq([523,659,784,1047],.08,.35),.5); save('sndWin',seq([523,659,784,1047,784,1047,1319],.12,.5,d=6),.6)
save('sndPlace',tone(420,560,.06,'tri',30),.4); save('sndErase',tone(360,220,.09,'tri',25),.4); save('sndClick',tone(700,820,.05,'tri',35),.4)
save('sndMagic',seq([1175,1480,1760,2349],.035,.2,'sin',14),.4)
n=noise(.22,9,1,.08);save('sndDash',mix(n,tone(260,980,.2,'sin',12,.35)),.5); save('sndCrumble',mix(noise(.3,10,1,.05),tone(150,60,.25,'sin',10,.5)),.5); save('sndCannon',mix(tone(150,45,.3,'sin',10,.6),noise(.18,18,.8,.12)),.55); save('sndStarUp',seq([784,1175,1568],.05,.35,'tri',8),.5)
# music: 16 bars, 120bpm, loops exactly
bt=.5;N=int(64*bt*R);m=np.zeros(N+R*2)
def put(f,b,l,kind,v,d):
    x=tone(f,f,l,kind,d,v);k=int(b*bt*R);m[k:k+len(x)]+=x
hz=lambda n:440*2**((n-69)/12)
ch=[(48,[60,64,67]),(45,[57,60,64]),(41,[57,60,65]),(43,[59,62,67])]*2+[(41,[57,60,65]),(43,[59,62,67]),(40,[59,64,67]),(45,[57,60,64]),(41,[57,60,65]),(43,[59,62,67]),(48,[60,64,67]),(43,[59,62,67])]
mel=[76,None,79,None,84,83,79,None, 81,None,76,None,72,None,74,76, 77,None,81,None,79,77,76,None, 74,None,79,None,71,None,74,None,
     76,79,84,None,88,None,84,None, 83,None,81,None,76,None,None,None, 77,79,81,None,84,None,81,None, 79,None,83,None,86,None,None,None,
     81,None,81,84,None,81,77,None, 79,None,79,83,None,79,74,None, 76,None,79,None,83,None,79,None, 81,84,83,81,76,None,None,None,
     77,None,81,None,84,None,89,None, 86,None,83,None,79,None,74,None, 84,None,79,None,76,None,79,None, 74,76,77,79,81,83,None,None]
for b,(bs,c) in enumerate(ch):
    for k in (0,1.5,2,3.5): put(hz(bs-12+(7 if k==1.5 else 0)),b*4+k,.4,'tri',.34,5)
    for k in (.5,1.5,2.5,3.5):
        for n in c: put(hz(n),b*4+k,.22,'tri',.075,12)
    for k in range(4):
        x=tone(130,45,.14,'sin',22,.3) if k%2==0 else noise(.12,32,.18); q=int((b*4+k)*bt*R);m[q:q+len(x)]+=x
    for k in range(8): x=noise(.04,90,.05,1);q=int((b*4+k/2)*bt*R);m[q:q+len(x)]+=x
for i,n in enumerate(mel):
    if n: put(hz(n),i/2,.5,'tri',.26,5); put(hz(n+12),i/2,.3,'sin',.05,9)
m[:R*2]+=m[N:];m=m[:N]
m=m/abs(m).max()*.5
with wave.open(f'{O}/m.wav','wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((m*32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg','-v','error','-y','-i',f'{O}/m.wav','-c:a','libvorbis','-q:a','4',f'{O}/musTheme.ogg'],check=True);os.remove(f'{O}/m.wav')
