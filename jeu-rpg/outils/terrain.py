import numpy as np,json,math,random
from PIL import Image
from scipy.ndimage import gaussian_filter,distance_transform_edt
from scipy.spatial import cKDTree
N=513; HALF=256; OUT='/root/w/game/world/'; import os; os.makedirs(OUT,exist_ok=True)
x=np.linspace(-HALF,HALF,N); X,Z=np.meshgrid(x,x)   # [iz,ix]
def noise(seed,freq,oct=5,gain=.5):
    r=np.random.default_rng(seed); o=np.zeros((N,N)); a=1;t=0
    for k in range(oct):
        n=int(freq*2**k)+3; g=r.random((n,n))*2-1; im=Image.fromarray(g.astype(np.float32)); o+=a*np.asarray(im.resize((N,N),Image.BICUBIC)); t+=a; a*=gain
    return o/t
ss=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
def dist(cx,cz): return np.hypot(X-cx,Z-cz)
def poly(P):
    d=np.full((N,N),1e9); tt=np.zeros((N,N)); L=0; tot=sum(math.dist(a,b) for a,b in zip(P,P[1:]))
    for a,b in zip(P,P[1:]):
        l=math.dist(a,b); ux,uz=(b[0]-a[0])/l,(b[1]-a[1])/l; s=np.clip((X-a[0])*ux+(Z-a[1])*uz,0,l); q=np.hypot(X-a[0]-ux*s,Z-a[1]-uz*s); m=q<d; d[m]=q[m]; tt[m]=((L+s)/tot)[m]; L+=l
    return d,tt
def curve(P,n=14):
    P=[P[0]]+list(P)+[P[-1]]; o=[]
    for i in range(1,len(P)-2):
        a,b,c,d=[np.array(p,float) for p in P[i-1:i+3]]
        for k in range(n): t=k/n; o.append(tuple(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3)))
    return o+[tuple(P[-1])]
WATER=4.0
VIL=(-10,100); CIR=(-110,-70); FOR=(140,-160); CEM=(-150,140); QUA=(-84,-180); ISL=(99,84); LAKE=(134,72)
w1=noise(3,5,4); w2=noise(4,14,4); w3=noise(8,40,3)
h=13+noise(1,4,5)*13+w2*2.2+w3*.35
edge=np.minimum.reduce([X+HALF,HALF-X,Z+HALF,HALF-Z])+w1*26+w2*9
mt=ss(58,4,edge); ridg=1-np.abs(noise(6,9,5,.55))*2.2; h=h+mt*(26+26*ridg+w2*9)+mt**2*(1-np.abs(noise(16,17,6,.55))*2.6)*26
import ctypes; hh=np.ascontiguousarray(h.astype(np.float32)); mm=np.ascontiguousarray(np.clip(mt*1.2,0,1).astype(np.float32)); fp=ctypes.POINTER(ctypes.c_float); ctypes.CDLL('/root/w/ero.so').erode(hh.ctypes.data_as(fp),mm.ctypes.data_as(fp),420000); h=gaussian_filter(hh.astype(float),.7)
def flat(h,c,y,r0,r1,wob=6): d=dist(*c)+w1*wob; k=ss(r1,r0,d); return h*(1-k)+y*k
h=flat(h,VIL,10,58,92); h=flat(h,CIR,25,17,58,4); h=flat(h,FOR,27,46,82); h=flat(h,CEM,12.5,30,60); h=flat(h,QUA,15,30,56); h=flat(h,(-140,30),14+w2*2.5,40,80)
GO=curve([(24,-256),(14,-190),(8,-130),(30,-85),(56,-44),(88,8),(116,40)]); gd,gt=poly(GO); gd=gd+w2*3.2; bank=15.5; k=ss(40,20,gd); h=h*(1-k)+(bank+w2*1.2)*k; k=ss(17,8.5,gd); h=h*(1-k)+(1.0+w3*.8)*k
dl=np.hypot((X-LAKE[0])/1.16,(Z-LAKE[1])/.92)+w1*13+w2*4; k=ss(82,52,dl); h=h*(1-k)+(-3.5)*k
isl=dist(*ISL)+w2*4; k=ss(20,9,isl); h=h*(1-k)+(7.2+w3*.6)*k
roads=dict(vc=[(-22,72),(-46,38),(-70,0),(-92,-38),(-104,-58)],vb=[(4,72),(14,30),(5,-20),(1,-56),(5,-70.5),(12.6,-75.7),(16,-77.5)],bf=[(44,-92.5),(70,-104),(96,-124),(118,-142),(128,-148)],vl=[(26,102),(40,101),(52,96)],vf=[(-52,104),(-84,92),(-112,66),(-138,36)],fc=[(-138,36),(-160,72),(-158,104),(-152,122)],cq=[(-108,-86),(-104,-116),(-94,-150)],vs=[(-10,140),(-14,170),(-30,196)])
rd=np.full((N,N),1e9)
for n,P in roads.items():
    C=curve(P); d,t=poly(C); rd=np.minimum(rd,d); 
    hs=gaussian_filter(h,5); k=ss(6.5,2.2,d); h=h*(1-k)+hs*k
# pont : axe perpendiculaire a la gorge en (30,-85)
BR=(30,-85); bd=np.array([.885,-.466]); s=(X-BR[0])*bd[0]+(Z-BR[1])*bd[1]; q=np.abs(-(X-BR[0])*bd[1]+(Z-BR[1])*bd[0]); k=ss(9.5,5,q)*ss(13.5,16,np.abs(s))*ss(40,26,np.abs(s)); h=h*(1-k)+15.6*k
h=gaussian_filter(h,.8)*(1-mt)+gaussian_filter(h,.45)*mt
np.save('/root/w/h.npy',h)
g2=h[::2,::2]; # grille 2 m utilisée par le maillage et les collisions
g2.astype(np.float32).tofile(OUT+'height.bin')
from numpy import gradient
gz,gx=gradient(h); slope=np.hypot(gx,gz)
Nn=np.stack([-gx,np.ones_like(h),-gz],-1); Nn/=np.linalg.norm(Nn,axis=-1,keepdims=True)
# --- masques
M=1024; up=lambda a:np.asarray(Image.fromarray(a.astype(np.float32)).resize((M,M),Image.BICUBIC))
fo=ss(95,55,dist(-145,30)+w1*25)*.95+ss(50,20,dist(-60,-120)+w1*20)*.7+ss(46,20,dist(40,190)+w1*20)*.8+ss(44,16,dist(78,-120)+w1*14)*.5
forest=np.clip(fo+w2*.35,0,1); road=ss(2.9,1.3,rd+w3*1.6+w2*.9); shore=ss(1.6,.2,h-WATER)
dirt=np.clip(road+shore*.9+ss(36,24,dist(*QUA)+w2*8)*.8+ss(28,14,dist(*CEM)+w2*9)*.35,0,1)
sq=ss(27,23,np.hypot((X+10)*1.,(Z-98)*.85)+w2*2.5); cob=np.clip(sq+ss(24,20,np.hypot(X-FOR[0],Z-FOR[1])+w2*3)*.9+ss(11,9,dist(*CIR)+w2*1.5),0,1)
rock=np.clip(ss(.75,1.15,slope+w3*.15)+ss(30,46,h)*.55*(1+w2),0,1)
S=np.stack([up(forest*(1-rock)),up(dirt),up(cob),up(rock)],-1); Image.fromarray((np.clip(S,0,1)*255).astype(np.uint8),'RGBA').save(OUT+'splat.png')
# occlusion large échelle + variations
ao=np.clip(1-np.clip(gaussian_filter(h,7)-h,0,8)/8*.75,.25,1)*np.clip(1-np.clip(gaussian_filter(h,2)-h,0,2)/2*.5,.4,1)
cor=np.clip(.5+noise(21,18,5)*1.3,0,1); var=np.clip(.5+noise(22,30,5)*1.1,0,1)
Image.fromarray((np.stack([up(ao),up(var),up(cor)],-1).clip(0,1)*255).astype(np.uint8)).save(OUT+'macro.png')
nn=np.stack([up(Nn[...,0]),up(Nn[...,2])],-1); Image.fromarray((np.stack([nn[...,0]*.5+.5,nn[...,1]*.5+.5,np.ones((M,M))],-1).clip(0,1)*255).astype(np.uint8)).save(OUT+'normal.png')
# --- végétation
B=json.load(open('/root/w/layout.json')) if os.path.exists('/root/w/layout.json') else []
r=random.Random(12); at=lambda a,px,pz:float(a[int(round(min(512,max(0,pz+256)))),int(round(min(512,max(0,px+256))))])
excl=[(b['x'],b['z'],b.get('r',6)) for b in B]+[(FOR[0],FOR[1],44),(CIR[0],CIR[1],15),(BR[0],BR[1],22),(QUA[0],QUA[1],24),(-10,98,27),(52,95,6),(-150,140,17),(-138,36,12)]
def ok(px,pz,mr=3.4): return at(rd,px,pz)>mr and at(h,px,pz)>WATER+.5 and at(slope,px,pz)<.72 and at(h,px,pz)<44 and all((px-a)**2+(pz-b)**2>c*c for a,b,c in excl)
T=[];pts=[]
def put(kind,px,pz,s,mind):
    for a,b,c in pts[-900:]:
        if (a-px)**2+(b-pz)**2<max(c,mind)**2: return False
    pts.append((px,pz,mind*.75)); T.append([kind,round(px,2),round(at(h,px,pz)-.12,2),round(pz,2),round(r.random()*6.283,2),round(s,2)]); return True
KIND=['oak','oak2','fir','fir2','pine','bush','bush2']
for i in range(9000):
    px,pz=r.uniform(-250,250),r.uniform(-250,250); f=at(forest,px,pz); hh=at(h,px,pz)
    if not ok(px,pz): continue
    p=.10+f*.95
    if r.random()>p: continue
    hi=ss(17,30,np.float64(hh)); q=r.random()
    if q<hi*.9 or (f<.35 and q<.25): put(r.choice([2,2,3,4]),px,pz,r.uniform(.75,1.25),3.6)
    elif f>.3 and q<.35: put(r.choice([2,3]),px,pz,r.uniform(.7,1.2),3.8)
    else: put(r.choice([0,0,1]),px,pz,r.uniform(.75,1.2),5.2)
nt=len(T)
for i in range(5200):
    px,pz=r.uniform(-245,245),r.uniform(-245,245)
    if ok(px,pz,2.6) and r.random()<.16+.5*at(forest,px,pz) and at(cob,px,pz)<.1: put(r.choice([5,5,6]),px,pz,r.uniform(.7,1.5),1.6)
R_=[]
for i in range(2600):
    px,pz=r.uniform(-245,245),r.uniform(-245,245); s=at(slope,px,pz); hh=at(h,px,pz)
    if at(rd,px,pz)<3 or hh<WATER-1 or any((px-a)**2+(pz-b)**2<c*c for a,b,c in excl): continue
    if r.random()<.05+.35*(s>.55)+.3*(abs(hh-WATER)<1)+.35*(math.dist((px,pz),QUA)<48): R_.append([r.randrange(6),round(px,2),round(hh-.15,2),round(pz,2),round(r.random()*6.28,2),round(r.uniform(.5,1.5)*(1.5 if s>.8 else 1),2)])
json.dump(dict(kinds=KIND,trees=T,rocks=R_,water=WATER,places=dict(village=VIL,circle=CIR,fort=FOR,cem=CEM,quarry=QUA,isle=ISL,bridge=[*BR,math.atan2(bd[0],bd[1])])),open(OUT+'scatter.json','w'),separators=(',',':'))
print('arbres',nt,'buissons',len(T)-nt,'rochers',len(R_)); [print(n,round(at(h,*p),1)) for n,p in dict(vil=VIL,cir=CIR,fort=FOR,cem=CEM,qua=QUA,isl=ISL,lake=(100,60),br0=(16,-78),br1=(44,-92),brm=BR,shore=(52,95),bord=(58,92),spawn=(-108,-60)).items()]
# carte
L=np.clip(Nn@np.array([-.5,.7,-.5]),.15,1)[...,None]; col=np.array([.42,.47,.26])*np.ones((N,N,1)); mx=lambda c,k:col*(1-k[...,None])+np.array(c)*k[...,None]
col=mx([.22,.33,.17],forest*.85);col=mx([.45,.43,.40],rock);col=mx([.66,.55,.38],np.clip(road,0,1));col=mx([.55,.53,.5],cob);col=col*(.45+.75*L); wtr=(h<WATER); col[wtr]=np.array([.16,.30,.40])*(1+.3*(np.clip(h[wtr],-4,4)/4))[:,None]
Image.fromarray((np.clip(col,0,1)**.9*255).astype(np.uint8)).resize((1024,1024),Image.LANCZOS).save('/root/w/game/ui/map.png'); 
for q in [(42.9,96.8),(44,96.5),(46,96),(47.9,95.6),(50.5,95),(52,95),(56,93.8),(96,84.5),(98.5,83.9)]:
    i=lambda v:int(round((v+256)/512*(h.shape[0]-1))); print(q,round(float(h[i(q[1]),i(q[0])]),2))
