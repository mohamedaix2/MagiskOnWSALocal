import numpy as np,sys,subprocess,os
from scipy.signal import lfilter,butter,sosfilt,fftconvolve
SR=44100; rng=np.random.default_rng(7); tau=2*np.pi
def T(d): return np.arange(int(d*SR))/SR
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,b],'band',fs=SR,output='sos'),x)
def lp(x,f,o=2): return sosfilt(butter(o,min(f,SR*.45),'low',fs=SR,output='sos'),x)
def hp(x,f,o=2): return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x)
def nz(n): return rng.standard_normal(n)
def env(n,a,d,p=1.): t=np.arange(n)/SR; return np.clip(t/max(a,1e-4),0,1)*np.exp(-np.maximum(0,t-a)/d)**p
def hz(m): return 440*2**((m-69)/12)
def save(name,x,peak=.89,q=4,fo=0):
    x=np.asarray(x,float); 
    if x.ndim==1: x=x[:,None]
    x=x-x.mean(0) if len(x)>2000 else x; x=x/np.abs(x).max()*peak
    if fo: k=int(fo*SR); x[-k:]*=np.linspace(1,0,k)[:,None]
    p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac',str(x.shape[1]),'-i','-','-c:a','libvorbis','-q:a',str(q),'-map_metadata','-1',f'/root/w/game/audio/{name}.ogg'],stdin=subprocess.PIPE); p.communicate((x*32767).astype('<i2').tobytes())
# ------------------------------------------------------------- instruments
def pluck(f,d,b=.5,br=.5):
    n=int(d*SR); N=max(2,int(SR/f-.5)); ex=np.zeros(n); e=nz(N); e=lp(e,900+f*7*br) if br<1 else e; ex[:N]=e; a=np.zeros(N+2); a[0]=1; g=.9965**(f/220*.6+.4); a[N]=-g*(1-b*.5) ; a[N+1]=-g*b*.5; y=lfilter([1],a,ex); return y/np.abs(y).max()*np.minimum(1,(n-np.arange(n))/(SR*.05))
def saw(f,t,k=14): return sum(np.sin(tau*f*i*t+i*i*.7)/i for i in range(1,k+1) if f*i<9000)
def strings(f,d,a=.5,r=.8,br=1500):
    n=int((d+r)*SR); t=np.arange(n)/SR; v=1+.0035*np.sin(tau*5.1*t)*np.clip(t-.3,0,1); ph=np.cumsum(v)/SR; y=sum(saw(f*2**(c/1200),ph+i*.013) for i,c in enumerate((-9,-3,4,10))); y=lp(y,br); e=np.clip(t/a,0,1)**1.4*np.clip((d+r-t)/r,0,1)**1.5; return y*e/4
def choir(f,d,a=.7,r=1.2,vow=((650,1.),(1080,.55),(2650,.22))):
    n=int((d+r)*SR); t=np.arange(n)/SR; y=0
    for i,c in enumerate((-11,-4,3,9)): ph=np.cumsum(1+.005*np.sin(tau*(4.6+i*.35)*t+i))/SR; y=y+saw(f*2**(c/1200),ph+i*.017,22)
    y=y+nz(n)*.12; o=sum(bp(y,q*.86,q*1.16)*g for q,g in vow); e=np.clip(t/a,0,1)**1.3*np.clip((d+r-t)/r,0,1)**1.5; return o*e
def bell(f,d,k=1.): n=int(d*SR); t=np.arange(n)/SR; return sum(np.sin(tau*f*r*t)*g*np.exp(-t*q/d*4) for r,g,q in((.5,.35,.6),(1,1,1),(1.19,.35,1.2),(1.5,.25,1.4),(2,.55,1.5),(2.74,.32*k,2.3),(3.76,.2*k,3.2),(5.4,.12*k,4.4)))*np.clip(t/.003,0,1)
def cele(f,d): n=int(d*SR); t=np.arange(n)/SR; return (np.sin(tau*f*t)+.35*np.sin(tau*f*3.01*t)*np.exp(-t*7)+.12*np.sin(tau*f*6.2*t)*np.exp(-t*16))*np.exp(-t*3.2/d)*np.clip(t/.004,0,1)
def flute(f,d):
    n=int((d+.18)*SR); t=np.arange(n)/SR; vib=1+.006*np.sin(tau*5.3*t)*np.clip(t*2.4-.5,0,1); ph=np.cumsum(vib)*tau*f/SR; y=np.sin(ph)+.32*np.sin(2*ph+.4)+.14*np.sin(3*ph)+.05*np.sin(4*ph); br=bp(nz(n),f*.9,min(f*2.6,15000))*.16; e=np.clip(t/.07,0,1)*np.clip((d+.18-t)/.18,0,1); return (y+br*(1+2*np.exp(-t*25)))*e
def horn(f,d): n=int((d+.4)*SR); t=np.arange(n)/SR; ph=np.cumsum(1+.002*np.sin(tau*4.6*t))/SR; y=saw(f,ph,12); e=np.clip(t/.14,0,1)*np.clip((d+.4-t)/.4,0,1); return (lp(y,520)*.8+lp(y,1300)*.35*np.clip(t*3,0,1))*e
def taiko(f=62,d=1.1,k=1.): n=int(d*SR); t=np.arange(n)/SR; return np.sin(tau*(f*t+f*.055*(1-np.exp(-t*26))*1.5))*np.exp(-t*5.5/k)+lp(nz(n),700)*np.exp(-t*42)*.8+bp(nz(n),1500,4000)*np.exp(-t*90)*.12
def frame(d=.35): n=int(d*SR); t=np.arange(n)/SR; return np.sin(tau*(118*t+9*(1-np.exp(-t*30))))*np.exp(-t*17)*.8+bp(nz(n),900,5200)*np.exp(-t*55)*.35
def shak(d=.09): n=int(d*SR); return hp(nz(n),5200)*env(n,.018,.022)
def tick(hi=True): n=int(.07*SR); t=np.arange(n)/SR; f=2600 if hi else 1900; return (np.sin(tau*f*t)*np.exp(-t*170)+np.sin(tau*f*1.7*t)*np.exp(-t*260)*.6+hp(nz(n),3000)*np.exp(-t*420)*.5)
def spic(f): n=int(.19*SR); t=np.arange(n)/SR; return lp(saw(f,t,18)+saw(f*1.006,t+.01,18),2100)*np.clip(t/.008,0,1)*np.exp(-t*17)
# ------------------------------------------------------------- piste bouclable
class Tk:
    def __init__(s,sec): s.n=int(sec*SR); s.x=np.zeros((s.n,2)); s.w=np.zeros((s.n,2))
    def add(s,y,t,g=1.,pan=0.,wet=.35):
        i=int(t*SR)%s.n; L,R=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4); st=np.stack([y*L,y*R],1)*g; p=0
        while p<len(st): k=min(len(st)-p,s.n-i); s.x[i:i+k]+=st[p:p+k]*(1-wet*.5); s.w[i:i+k]+=st[p:p+k]*wet; p+=k; i=0
    def out(s,name,rev=2.6,bright=3800,peak=.8,q=3,wet=1.):
        m=int(rev*1.6*SR); t=np.arange(m)/SR; ir=np.stack([lp(nz(m),bright),lp(nz(m),bright)],1)*(np.exp(-t*6.9/rev)*np.clip(t/.012,0,1))[:,None]; ir/=np.sqrt((ir**2).sum(0)); L=s.n
        if m>L: ir=ir[:L]
        k=np.fft.rfft(s.w,axis=0)*np.fft.rfft(ir,n=L,axis=0); r=np.fft.irfft(k,n=L,axis=0); y=s.x+r*wet; y=np.tanh(y/np.percentile(np.abs(y),99.7)*.8); save(name,y,peak,q)
D3=50
theme=[(0,1.5,62),(1.5,.5,65),(2,1,69),(3,1.5,67),(4.5,.5,65),(5,1,64),(6,1.5,65),(7.5,.5,64),(8,1,62),(9,3,57),(12,1.5,62),(13.5,.5,65),(14,1,69),(15,1.5,72),(16.5,.5,70),(17,1,69),(18,1.5,67),(19.5,.5,65),(20,1,64),(21,3,62)]
ch=[(50,(62,65,69)),(48,(60,64,67)),(46,(58,62,65)),(45,(57,61,64)),(50,(62,65,69)),(53,(60,65,69)),(55,(58,62,67)),(50,(57,62,65))]
def m_titre():
    b=.78; k=Tk(b*3*32)
    for r in range(4):
        o=r*24*b
        for i,(ba,c) in enumerate(ch):
            t=o+i*3*b; k.add(strings(hz(ba-12),3*b,.4,1.),t,.34,0,.4); [k.add(strings(hz(n-12),3*b,.7,1.2,1100+300*r),t,.15,p,.5) for n,p in zip(c,(-.5,.1,.5))]
            if r>0: [k.add(pluck(hz(n),2.6),t+j*b*.5,.26,-.4+.16*j,.45) for j,n in enumerate((ba,c[0],c[1],c[2],c[1]+12-0,c[2]))]
            if r>=2: [k.add(choir(hz(n),3*b,.8,1.4),t,.5,p,.6) for n,p in zip(c,(-.4,0,.4))]; k.add(taiko(58),t,.5,0,.4)
        if r in(1,2,3): [k.add((flute(hz(n+12),d*b*.97) if r==1 else horn(hz(n),d*b) if r==2 else flute(hz(n+12),d*b)),o+a*b,.22 if r!=2 else .42,.15 if r!=2 else -.1,.5) for a,d,n in theme]
        if r==3: [k.add(bell(hz(n+12),3.),o+a*b,.09,-.3,.7) for a,d,n in theme if d>.9]
    k.out('mus_titre',3.4)
def m_passe():
    b=.42; k=Tk(b*6*32); C=[(50,(62,66,69)),(55,(62,67,71)),(50,(62,66,69)),(57,(61,64,69)),(59,(62,66,71)),(55,(62,67,71)),(57,(61,64,69)),(50,(62,66,69))]
    mel=[(0,3,78),(3,1,76),(4,2,74),(6,4,71),(10,2,74),(12,3,74),(15,1,76),(16,2,78),(18,5,76),(24,3,78),(27,1,79),(28,2,81),(30,4,79),(34,2,78),(36,2,76),(38,2,74),(40,2,73),(42,6,74)]
    for r in range(4):
        o=r*48*b
        for i,(ba,c) in enumerate(C):
            t=o+i*6*b; pat=(ba,c[0],c[1],c[2],c[1],c[0]); [k.add(pluck(hz(n),1.9,.45,.8),t+j*b,.32,-.35,.3) for j,n in enumerate(pat)]; [k.add(pluck(hz(n+12),1.6,.5,.6),t+(j*2+1)*b,.12,.5,.45) for j,n in enumerate(c)]
            if r in(1,2): [k.add(strings(hz(n),6*b,1.,1.4,1000),t,.10,p,.5) for n,p in zip(c,(-.5,0,.5))]
            if r in(1,2): k.add(frame(),t,.28,.2,.3); k.add(frame(),t+3*b,.16,.2,.3); [k.add(shak(),t+q*b,.05,.4,.2) for q in(2,5)]
        if r in(0,2): [k.add(flute(hz(n),d*b*.95),o+a*b,.17,.2,.5) for a,d,n in mel]
        if r==3: [k.add(cele(hz(n+12),2.4),o+a*b,.13,-.2,.6) for a,d,n in mel]
    k.out('mus_passe',2.2)
def m_present():
    k=Tk(76.8); b=1.2
    for i,(ba,c) in enumerate(((50,(57,62,65)),(46,(58,62,65)),(43,(58,62,67)),(45,(57,61,64)),(50,(57,62,64)),(41,(57,60,65)),(46,(58,62,65)),(45,(57,61,67)))):
        t=i*8*b; k.add(strings(hz(ba-12),8*b,2.5,3.,500),t,.5,0,.5); [k.add(strings(hz(n-12),7*b,3.,3.,850),t+j*.4,.12,p,.6) for j,(n,p) in enumerate(zip(c,(-.5,0,.5)))]; k.add(choir(hz(c[2]),6*b,2.4,3.,((420,1.),(900,.3),(2300,.1))),t+b,.35,.3,.8)
        for q in(0,2.5,3,5.5,6.25): 
            if rng.random()<.8: k.add(cele(hz(c[int(rng.integers(3))]+12),4.5),t+q*b,.13,rng.uniform(-.6,.6),.85)
    for a,d,n in theme[:10]: k.add(pluck(hz(n),4,.6,.4),38.4+a*b*1.05,.24,-.2,.7)
    k.out('mus_present',4.2,2600)
def m_nuit():
    k=Tk(64.); 
    for i,c in enumerate(((52,59,64,67),(48,55,64,67),(45,57,60,64),(47,54,59,66))*2): t=i*8.; [k.add(strings(hz(n),7.,3.,3.5,700),t,.13 if j else .26,(-.5,.2,.5,-.1)[j],.6) for j,n in enumerate(c)]; [k.add(cele(hz(c[1+int(rng.integers(3))]+12+12*int(rng.random()<.35)),4.),t+q,.13,rng.uniform(-.7,.7),.8) for q in(0,1.5,2,3.5,5,6.5) if rng.random()<.78]
    k.out('mus_nuit',4.,3200)
def m_combat():
    b=60/132; k=Tk(b*4*24)
    for m in range(24):
        t=m*4*b; ro=(38,38,34,36,38,41,43,45)[(m//1)%8] if m>=8 else (38,38,41,36)[m%4]; [k.add(spic(hz(ro+12+(0,0,12,0,3,0,7,0)[j])),t+j*b*.5,.42,-.25,.25) for j in range(8)]; [k.add(spic(hz(ro+24+(7,0,3,0)[j%4])),t+(j+.5)*b*.5,.14,.4,.3) for j in range(8)]
        for q,g in((0,1.),(1.5,.6),(2,.8),(3,.5),(3.5,.65)): k.add(taiko(60 if q in(0,2) else 84,.9),t+q*b,.62*g,0,.3)
        [k.add(shak(),t+j*b*.5,.09,.5,.1) for j in range(8)]; k.add(strings(hz(ro),4*b,.1,.3,900),t,.3,0,.3)
        if m>=8: [k.add(horn(hz(n),d*b),t+a*b,.42,.1,.4) for a,d,n in (((0,2,62),(2,1,65),(3,1,64)),((0,3,60),(3,1,58)),((0,2,62),(2,2,67)),((0,4,69),))[m%4]]
        if m>=16: [k.add(choir(hz(ro+24+n),4*b,.15,.4),t,.4,p,.5) for n,p in((0,-.4),(3 if m%4!=2 else 4,0),(7,.4))]
        if m%8==7: [k.add(taiko(100-j*5,.5),t+(2+j*.25)*b,.5,.3-.1*j,.3) for j in range(8)]
    k.out('mus_combat',1.5,3600)
def m_boss():
    b=60/144; k=Tk(b*4*32)
    for m in range(32):
        t=m*4*b; ro=(38,39,38,36,34,33,39,38)[(m//2)%8]; [k.add(spic(hz(ro+12+(0,12,0,1,0,12,7,1)[j])),t+j*b*.5,.44,-.3,.25) for j in range(8)]; [k.add(tick(j%2==0),t+j*b,.22,.6*(-1)**j,.4) for j in range(4)]
        for q,g in((0,1.),(.75,.5),(1.5,.8),(2.5,.8),(3,.7),(3.5,.5)): k.add(taiko(54,1.2),t+q*b,.66*g,0,.35)
        k.add(strings(hz(ro-12),4*b,.05,.2,700),t,.42,0,.3)
        if m>=8: [k.add(choir(hz(ro+24+n),4*b,.12,.5),t,.5,p,.55) for n,p in((0,-.5),(3,-.1),(7,.3),(12,.5))]
        if m%2==0 and m>=16: [k.add(horn(hz(n-(0 if m%4 else 0)),d*b),t+a*b,.5,0,.45) for a,d,n in ((0,3,62),(3,1,63),(4,2,65),(6,2,61))]
        if m%8==0: k.add(bell(110,5.,1.4),t,.5,0,.7)
        if m>=24 and m%2: [k.add(strings(hz(74+(0,1,-1,3)[j]),b,.05,.1,3000),t+j*b,.2,.3,.4) for j in range(4)]
    k.out('mus_boss',2.,3600)
def m_crypte():
    k=Tk(60.); 
    for i,n in enumerate((38,37,38,34,33)): t=i*12.; k.add(strings(hz(n-12),11,4,4,260),t,.8,0,.5); k.add(choir(hz(n+12),8,3.5,4,((400,1.),(800,.25),(2200,.05))),t+2,.55,-.4,.9); k.add(choir(hz(n+18),5,2.5,3,((380,1.),(750,.2),(2100,.04))),t+6,.25,.5,.9)
    for _ in range(26): t=rng.uniform(0,60); n=int(.12*SR); q=np.arange(n)/SR; k.add(np.sin(tau*(900+rng.uniform(0,900))*(q+q*q*3))*np.exp(-q*45),t,.12,rng.uniform(-.9,.9),.95)
    for _ in range(9): k.add(bell(hz(int(rng.choice([50,53,56,57]))),6.,1.6),rng.uniform(0,60),.10,rng.uniform(-.8,.8),.95)
    k.out('mus_crypte',6.,1900)
def m_arene():
    k=Tk(32.); [k.add(tick(i%2==0),i*.5,.3,.5*(-1)**i,.7) for i in range(64)]; [k.add(strings(hz(n),15,4,4,600),t,.35,p,.6) for t in(0,16) for n,p in((26,0),(38,-.4),(45,.4),(39 if t else 41,.1))]; [k.add(bell(hz(38),7,1.5),t,.4,0,.9) for t in(0,8,16,24)]; k.out('mus_arene',5.,2400)
def m_fin():
    b=.92; k=Tk(b*3*16); C=[(50,(62,66,69)),(47,(62,66,71)),(43,(62,67,71)),(45,(61,64,69)),(50,(62,66,69)),(54,(61,66,69)),(55,(62,67,71)),(50,(62,66,69))]; mj=[(a,d,{65:66,60:61,72:73,70:71}.get(n,n)) for a,d,n in theme]
    for r in range(2):
        o=r*24*b
        for i,(ba,c) in enumerate(C): t=o+i*3*b; k.add(strings(hz(ba-12),3*b,.6,1.4,900),t,.32,0,.5); [k.add(strings(hz(n),3*b,.8,1.5,1500),t,.12,p,.6) for n,p in zip(c,(-.5,0,.5))]; [k.add(pluck(hz(n),2.6),t+j*b*.5,.24,-.3+.12*j,.5) for j,n in enumerate((ba,*c,c[1],c[0]))]; r and [k.add(choir(hz(n),3*b,1.,1.6),t,.42,p,.6) for n,p in zip(c,(-.4,0,.4))]
        [k.add(flute(hz(n+12),d*b),o+a*b,.2,.1,.5) for a,d,n in mj]
    k.out('mus_fin',3.6)
def m_mort(): k=Tk(20.); [k.add(bell(hz(n),8),t,.4,p,.8) for t,n,p in((0,50,0),(1.6,49,-.3),(3.2,45,.3),(4.8,38,0))]; k.add(strings(hz(26),12,2,6,400),0,.7,0,.5); k.add(choir(hz(50),9,2,6),1.,.4,0,.9); k.out('mus_mort',5.,2200)
# ------------------------------------------------------------- ambiances
def amb():
    n=24*SR; t=np.arange(n)/SR; w=lambda f,p=0:.5+.5*np.sin(tau*round(f*24)/24*t+p)
    def loop(x,c=2):
        k=c*SR; f=np.linspace(0,1,k)[:,None]; y=x[:-k].copy(); y[:k]=x[:k]*np.sqrt(f)+x[-k:]*np.sqrt(1-f); return y
    st=lambda f:np.stack([f(),f()],1)
    save('amb_vent',loop(st(lambda:bp(nz(n),160,520)*(.25+.75*w(.09,1)*w(.21))+bp(nz(n),500,1300)*.30*w(.13,2)**2)),.6,2)
    save('amb_pluie',loop(st(lambda:hp(nz(n),1400)*.5+bp(nz(n),400,1500)*.35+hp(nz(n)*(rng.random(n)>.9985),900)*9)),.6,2)
    save('amb_eau',loop(st(lambda:bp(nz(n),300,1100)*(.5+.5*w(.4)*w(.7,1))+bp(nz(n),1200,3600)*.4*w(.9,2)*w(.5))),.5,2)
    k=Tk(24.); 
    def tweet(f,m,d,s): q=T(d); return np.sin(tau*np.cumsum(f+m*np.sin(tau*s*q)+m*.6*q/d)/SR)*np.sin(np.pi*q/d)**.8
    for _ in range(17):
        t0,p,f=rng.uniform(0,24),rng.uniform(-.9,.9),rng.uniform(2600,4700); kd=rng.integers(3)
        for j in range(rng.integers(2,8)): k.add(tweet(f*(1+.05*rng.standard_normal()),(300,900,150)[kd],(.09,.16,.05)[kd],(9,14,30)[kd]),t0+j*(.13,.22,.08)[kd],rng.uniform(.05,.2),p,.5)
    k.out('amb_oiseaux',1.2,6000,.5,2)
    k=Tk(24.)
    for t0 in(2.,9.5,11.,18.7): 
        p=rng.uniform(-.8,.8)
        for j in range(rng.integers(2,5)): d=.34; q=T(d); y=saw(1.,np.cumsum(520-90*q/d)/SR,14)*(1+.8*nz(len(q))*.5); y=bp(y,900,2300)*np.sin(np.pi*q/d)**.6; k.add(y,t0+j*.5,.2,p,.85)
    k.out('amb_corbeaux',2.6,2600,.45,2)
    k=Tk(24.); q=T(24); 
    for f,p in((4300,-.6),(4650,.5),(3900,.1)): e=(np.sin(tau*(18 if f>4000 else 22)*q)>0)*(np.sin(tau*round(24*.8)/24*q+p*4)>.1); k.add(np.sin(tau*f*q)*lp(e.astype(float),80),0,.05,p,.3)
    for t0,p in((3,.6),(4,.6),(15,-.5),(16,-.5)): [k.add(np.sin(tau*(390-12*T(.45)/.45)*T(.45))*np.sin(np.pi*T(.45)/.45),t0+z,.2,p,.8) for z in((0,.55) if t0 in(4,16) else (0,))]
    k.out('amb_nuit',2.5,4500,.45,2)
    save('amb_arene',loop(st(lambda:lp(nz(n),140)*2+bp(nz(n),240,420)*.5*w(.2)+np.sin(tau*55*t)*.6*w(.3)+np.sin(tau*82.5*t)*.3*w(.1,1))),.55,2)
# ------------------------------------------------------------- bruitages
def rv(x,r=.8,w=.35,b=5000): m=int(r*1.4*SR); t=np.arange(m)/SR; ir=lp(nz(m),b)*np.exp(-t*6.9/r); ir/=np.sqrt((ir**2).sum()); y=fftconvolve(x,ir); z=np.zeros(len(y)); z[:len(x)]=x; return z+y*w
def swp(f0,f1,d,p=1.): t=T(d); f=f0*(f1/f0)**((t/d)**p); return np.sin(tau*np.cumsum(f)/SR)
def mix(L):
    n=max(int(t*SR)+len(y) for t,y in L); o=np.zeros(n)
    for t,y in L: i=int(t*SR); o[i:i+len(y)]+=y
    return o
def sfx():
    n=lambda d:int(d*SR)
    def E(d,a,k): return env(n(d),a,k)
    save('feu',rv(bp(nz(n(.5)),200,1800)*E(.5,.03,.13)+swp(300,90,.5)*E(.5,.02,.1)*.7+hp(nz(n(.5)),3000)*E(.5,.02,.07)*.3))
    save('impact_feu',rv(lp(nz(n(.6)),1100)*E(.6,.004,.11)*1.4+swp(170,45,.6)*E(.6,.003,.15)+hp(nz(n(.6))*(rng.random(n(.6))>.985),1500)*E(.6,.05,.2)*2))
    ice=sum(bell(rng.uniform(1800,5200),.7)*rng.uniform(.2,1) for _ in range(7)); save('glace',rv(ice[:n(.7)]*.4+hp(nz(n(.7)),2600)*E(.7,.01,.12)+bp(nz(n(.7)),400,900)*E(.7,.01,.1),1.3)); y=np.zeros(n(.6)); 
    for _ in range(14): i=rng.integers(0,n(.18)); b=bell(rng.uniform(2200,6500),.3); y[i:i+len(b)]+=b*rng.uniform(.2,.8)
    save('impact_glace',rv(y+hp(nz(n(.6)),2500)*E(.6,.002,.06)*1.5)); save('impact_magie',rv(swp(900,180,.45)*E(.45,.003,.09)+bp(nz(n(.45)),500,2500)*E(.45,.003,.06)+bell(660,.45)*.3))
    d=1.3; y=hp(nz(n(d)),600)*E(d,.002,.05)*2+bp(nz(n(d)),80,900)*E(d,.01,.34); y*=1+.8*np.sign(np.sin(tau*47*T(d)))*np.exp(-T(d)*9); save('foudre',rv(y,1.6,.5)); save('meteore',rv(bp(nz(n(1.1)),150,900)*np.linspace(0,1,n(1.1))**2+swp(120,420,1.1)*np.linspace(0,1,n(1.1))**2*.5,.8)); save('explosion',rv(lp(nz(n(1.6)),600)*E(1.6,.004,.3)*2+swp(95,28,1.6)*E(1.6,.004,.42)*1.3+hp(nz(n(1.6)),2000)*E(1.6,.002,.07)*.6,1.8,.5))
    save('bascule',rv(np.concatenate([(swp(180,1400,.55)*np.linspace(0,1,n(.55))**2*.7+bp(nz(n(.55)),700,3500)*np.linspace(0,1,n(.55))**3),bell(440,1.8)*.7+bell(659,1.8)*.5+swp(1400,90,1.8,.4)*E(1.8,.002,.35)]),2.4,.6)); save('temps_lent',rv(sum(np.interp(np.linspace(0,1,n(1.6))**1.7,np.linspace(0,1,n(1.6)),bell(f,1.6))*g for f,g in((330,1),(495,.6),(247,.7))),2.4,.6)); y=np.concatenate([np.concatenate([tick(i%2==0),np.zeros(int(SR*(.075-.004*i)))]) for i in range(12)]); y=rv(y,1.2,.4)[::-1]; save('rembobine',np.concatenate([y,rv(bell(880,.8)*.4,.8)])); save('stase',rv(bell(523,1.6)*.5+bell(784,1.6)*.4+swp(700,350,1.6)*E(1.6,.3,.4)*.4,2.2,.6))
    save('refus',lp(np.sin(tau*150*T(.16))*E(.16,.005,.05)+np.sin(tau*112*T(.16))*E(.16,.05,.05),900),.5); save('souffle',bp(nz(n(.32)),500,2600)*np.sin(np.pi*T(.32)/.32)**2.5,.6); save('elan',bp(nz(n(.4)),250,1300)*np.sin(np.pi*T(.4)/.4)**2.5,.6); save('coup',rv(swp(190,60,.3)*E(.3,.002,.07)+lp(nz(n(.3)),1500)*E(.3,.002,.035)*1.2,.3,.2)); save('touche',rv(lp(nz(n(.2)),2200)*E(.2,.002,.03)+swp(240,90,.2)*E(.2,.002,.04),.25,.15),.7); save('choc',rv(swp(85,30,.9)*E(.9,.003,.2)*1.4+lp(nz(n(.9)),500)*E(.9,.004,.16)*1.4+hp(nz(n(.9))*(rng.random(n(.9))>.99),700)*E(.9,.08,.25)*1.5,.9,.3)); save('roulade',bp(nz(n(.45)),180,900)*(np.sin(np.pi*T(.45)/.45)**1.5)*(1+.6*np.sin(tau*11*T(.45))),.6); save('saut',bp(nz(n(.2)),300,1400)*np.sin(np.pi*T(.2)/.2)**2,.4)
    save('pas_herbe',bp(nz(n(.17)),900,4200)*E(.17,.02,.035)*(.6+.4*nz(n(.17)))*.6+lp(nz(n(.17)),260)*E(.17,.004,.03),.42); save('pas_terre',lp(nz(n(.15)),900)*E(.15,.004,.03)+hp(nz(n(.15))*(rng.random(n(.15))>.96),1500)*E(.15,.02,.03),.45); save('pas_pierre',rv(bp(nz(n(.12)),700,3200)*E(.12,.001,.012)+swp(210,120,.12)*E(.12,.002,.025),.35,.25),.45)
    def voice(f0,f1,d,F,rough=.0,br=.1,a=.03): t=T(d); f=f0*(f1/f0)**(t/d)*(1+.02*np.sin(tau*6*t)); ph=np.cumsum(f*(1+rough*lp(nz(len(t)),120)*3))/SR; y=saw(1.,ph,26); y+=nz(len(t))*br*6; o=sum(bp(y,q*.82,q*1.2)*g for q,g in F); return o*np.clip(t/a,0,1)*np.clip((d-t)/(d*.5),0,1)
    AH=((700,1.),(1150,.6),(2600,.25)); UH=((450,1.),(900,.5),(2300,.15)); EH=((850,1.),(1700,.7),(3000,.4))
    save('aie_m',voice(190,120,.28,UH,.05),.6); save('aie_f',voice(330,240,.26,EH,.04),.55); save('cri_homme',voice(150,110,.4,AH,.12),.6); save('mort_homme',rv(voice(190,70,.9,AH,.14),.6),.7); save('cri_goule',rv(voice(105,75,.8,UH,.5,.5,.1),.5),.7); save('mort_goule',rv(voice(130,45,1.2,UH,.6,.6,.05),.7),.7); y=voice(95,120,.7,((380,1.),(800,.5),(1900,.3)),.35,.4,.08)*(1+.7*np.sin(tau*27*T(.7))); save('cri_loup',y,.7); save('mort_loup',rv(voice(620,240,.6,((700,1.),(1500,.8),(2800,.3)),.08,.2),.5),.55); y=np.zeros(n(.7)); 
    for i in range(9): j=int(rng.uniform(0,.45)*SR); q=swp(rng.uniform(900,1900),700,.07)*E(.07,.001,.012); y[j:j+len(q)]+=q*rng.uniform(.4,1)
    save('cri_os',rv(y,.5),.6); y=np.zeros(n(1.2))
    for i in range(22): j=int(rng.uniform(0,.8)**1.3*SR); q=swp(rng.uniform(700,2100),600,.08)*E(.08,.001,.014); y[j:j+len(q)]+=q*rng.uniform(.4,1)
    save('mort_os',rv(y,.6),.7); save('cri_spectre',rv(voice(420,610,1.1,((600,1.),(1300,.5)),.02,.7,.4),2.2,.8),.5); save('mort_spectre',rv(voice(760,190,1.4,((700,1.),(1500,.5)),.02,.8,.1),2.4,.8),.55); save('cri_pierre',rv(lp(nz(n(.9)),380)*E(.9,.1,.3)*(1+.8*nz(n(.9))*.4)+voice(58,48,.9,((180,1.),(420,.5)),.6,.6),.8),.8); save('mort_pierre',rv(lp(nz(n(1.8)),700)*E(1.8,.02,.5)*(rng.random(n(1.8))**4*3)+swp(70,28,1.8)*E(1.8,.02,.5),1.),.85); save('cri_bete',rv(voice(72,52,1.3,((300,1.),(700,.7),(1700,.3)),.55,.5,.15),.9),.85); save('mort_bete',rv(voice(95,36,2.,((320,1.),(720,.6)),.6,.6,.1),1.2),.85); save('cri_brute',rv(voice(88,64,.9,((420,1.),(850,.6),(2100,.2)),.35,.3,.08),.6),.8); save('mort_brute',rv(voice(105,42,1.6,((450,1.),(850,.6)),.4,.4,.06),.9),.85)
    save('ombre',rv(swp(420,110,.5)*E(.5,.02,.13)*(1+.5*np.sin(tau*38*T(.5)))+bp(nz(n(.5)),200,700)*E(.5,.03,.12),.9),.7); save('eau',lp(nz(n(.9)),1400)*E(.9,.02,.2)+bp(nz(n(.9)),400,900)*E(.9,.1,.25),.7)
    arp=lambda N,s,d,f=cele:mix([(i*s,f(hz(m),d)) for i,m in enumerate(N)]); save('eclat',rv(arp((74,78,81,86,90),.11,1.8,bell),2.6,.6),.8); save('niveau',rv(arp((62,66,69,74,78),.09,1.4)+arp((50,57,62,66,69),.09,1.4,bell)*.4,2.,.5),.8); save('butin',rv(arp((86,93),.06,.5),.6,.3),.45); save('cueille',bp(nz(n(.2)),1200,5000)*E(.2,.03,.04)+np.pad(cele(hz(88),.12),(0,n(.2)-n(.12)))*.4,.45); save('plante',rv(lp(nz(n(.5)),700)*E(.5,.03,.1)*1.5+np.pad(cele(hz(81),.4),(n(.1),0))[:n(.5)]*.3,.6),.6); save('clic',swp(1500,900,.05)*E(.05,.002,.01),.35); save('potion',rv(mix([(i*.085,swp(380+60*i,760+90*i,.07)*E(.07,.01,.03)) for i in range(7)]),.4),.6)
    save('coffre',rv(np.concatenate([bp(nz(n(.35)),200,900)*np.abs(np.sin(tau*17*T(.35)))*.6,swp(140,70,.35)*E(.35,.002,.07)+lp(nz(n(.35)),900)*E(.35,.002,.04)])+0,.7),.7); save('porte',rv(np.concatenate([voice(70,95,1.1,((500,1.),(1200,.5)),.5,.4,.2)*.5,swp(75,35,1.)*E(1.,.003,.22)*1.4+lp(nz(n(1.)),500)*E(1.,.003,.12)]),2.2,.6),.8); save('cloche',rv(bell(hz(43),6.,1.5)+bell(hz(43)*1.003,6.,1.)*.5,4.,.6),.85); save('enclume',rv(sum(np.sin(tau*f*T(1.4))*np.exp(-T(1.4)*k)*g for f,k,g in((1240,3.,1),(2380,4.5,.7),(3710,7,.5),(5230,11,.35),(640,8,.5)))+hp(nz(n(1.4)),3000)*E(1.4,.001,.01),1.,.3),.75); save('equipe',bp(nz(n(.3)),900,3600)*np.sin(np.pi*T(.3)/.3)**2+np.pad(cele(hz(79),.2),(n(.1),0))*.4,.45)
G=globals(); L=['m_titre','m_passe','m_present','m_nuit','m_combat','m_boss','m_crypte','m_arene','m_fin','m_mort','amb','sfx']
for x in sys.argv[1:]: G[x](); print('OK',x)
