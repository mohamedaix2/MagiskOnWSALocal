from kit import *; from village import window,door,clockface; import sys
def bridge(ruin):
    k=K(3); L=17.5; W=2.3; dy=.0; m='castle'; spans=[(-L,-6.2),(-6.2,6.2),(6.2,L)]; piers=[-6.2,6.2]
    gone=lambda s:ruin and -7.4<s<8.6
    N=28
    for a,b in((-L-1.5,-6.2),(-6.2,6.2),(6.2,L+1.5)):
        n=round((b-a)/.8); r=(b-a)/2; 
        for i in range(n):
            s0,s1=a+(b-a)*i/n,a+(b-a)*(i+1)/n
            if gone((s0+s1)/2): continue
            if ruin and abs((s0+s1)/2+7.8)<.5: pass
            ar=lambda s:-1.1-5.6*(1-math.sqrt(max(0,1-((s-(a+b)/2)/r)**2)))*1.0
            y0,y1=ar(s0),ar(s1); cap=.35*(1-(((s0+s1)/2)/L)**2)
            for sd in(1,-1):
                z=sd*W; A,B,C,D=(s0,y0,z),(s1,y1,z),(s1,.02+cap,z),(s0,.02+cap,z)
                if sd<0: A,B,C,D=B,A,D,C
                k.quad(m,A,B,C,D,(s0*sd,y0),1.6)
            k.quad(m,(s1,y1,W),(s0,y0,W),(s0,y0,-W),(s1,y1,-W),(s0,0),1.6); k.quad('floor',(s0,cap+.02,W-.35),(s1,cap+.02,W-.35),(s1,cap+.02,-W+.35),(s0,cap+.02,-W+.35),(s0,0),1.6); k.cbox(((s0+s1)/2,cap-.48,0),(s1-s0,1.,2*W))
            if gone(s1+.4) or gone(s0-.4): k.quad(m,(s0,y0,-W),(s0,y0,W),(s0,cap,W),(s0,cap,-W)); k.quad(m,(s1,y1,W),(s1,y1,-W),(s1,cap,-W),(s1,cap,W))
            for sd in(1,-1):
                if ruin and k.r.random()<.35: continue
                h=.95 if not ruin else k.r.uniform(.4,.95); k.box('stone',((s0+s1)/2,cap+h/2,sd*(W-.18)),(s1-s0+.01,h,.36)); k.cbox(((s0+s1)/2,cap+1.2,sd*(W-.1)),(s1-s0,2.6,.3))
    for p in piers:
        if ruin and p>0: k.box(m,(p,-12.5,0),(2.4,7,W*2+.8)); k.rubble(m,(p,-9,0),1.6,10,.8); continue
        k.box(m,(p,-7.6,0),(2.2,16.5,W*2),cell=2.); 
        for sd in(1,-1): k.box(m,(p,-9,sd*(W+.55)),(1.5,13,1.1),cell=2.)
    if ruin:
        for s in(-7.2,8.4): k.rubble(m,(s,.0,0),1.5,9,.45)
        k.rubble(m,(0,-14.5,0),6,26,1.3)
    else:
        for s in(-L,L):
            for sd in(1,-1): k.box('stone',(s,.9,sd*(W+.05)),(.8,1.9,.8),col=True); k.box('stone',(s,1.95,sd*(W+.05)),(1.,.2,1.)); k.mark('lamp',(s,2.3,sd*(W+.05)))
    k.save('bridge_r' if ruin else 'bridge',ground=False)
def menhir(k,x,z,h,w,yaw,lean=0,rune=True):
    k.push((x,0,z),yaw,lean); r=k.r; n=5; pr=None
    for i in range(n+1):
        t=i/n; s=1-.35*t**2; o=[(-w/2*s*r.uniform(.88,1.08),w*.26*s*r.uniform(.85,1.1)),(w/2*s*r.uniform(.9,1.08),w*.26*s*r.uniform(.85,1.1)),(w/2*s*r.uniform(.9,1.08),-w*.26*s*r.uniform(.85,1.1)),(-w/2*s*r.uniform(.9,1.1),-w*.26*s*r.uniform(.85,1.1))]; c=[V((a,-.4+(h+.4)*t+r.uniform(-.06,.06)*(i>0),b)) for a,b in o]
        if pr:
            for j in range(4): k.quad('rock',pr[j],pr[(j+1)%4],c[(j+1)%4],c[j],(j*w,h*t),1.2)
        pr=c
    k.quad('rock',pr[0],pr[1],pr[2],pr[3]); k.cbox((0,h/2,0),(w*.95,h,w*.55))
    if rune:
        for q in range(3): 
            a=r.random()*3; k.box('glow',(0,h*(.35+.17*q),w*.26*.93+.0),(.05,.26,.05),roll=a); k.box('glow',(.07,h*(.35+.17*q),w*.26*.93),(.05,.2,.05),roll=a+1.1)
    k.pop()
def stones(ruin):
    k=K(8); R=11.5; n=12
    for i in range(n):
        a=i/n*2*math.pi; x,z=math.sin(a)*R,math.cos(a)*R; h=4.6 if i%3==0 else 3.7; fall=ruin and i in(1,2,5,8,10)
        if i==6: continue
        if fall and i in(2,8): k.push((x*1.08,.45,z*1.08),a+.4,1.5); menhir(k,0,-1.6,h,1.5,0,0,False); k.pop(); continue
        menhir(k,x,z,h*(.45 if fall else 1),1.65 if i%3==0 else 1.35,a+math.pi,0 if not ruin else k.r.uniform(-.12,.12),not fall)
    if not ruin:
        for i in(0,3,9): a=(i+.5)/n*2*math.pi
    k.cyl('floor',(0,-.3,0),3.4,.55,24,3.2,col=False); k.cyl('stone',(0,.2,0),2.3,.3,24,2.2); k.cbox((0,0,0),(5.2,.5,5.2)); k.cbox((0,.25,0),(3.4,.5,3.4)); k.cyl('rock',(0,.45,0),.85,1.0,10,.65); k.cyl('stone',(0,1.4,0),1.0,.16,16); k.cbox((0,.9,0),(1.5,1.2,1.5)); k.cyl('glow',(0,1.55,0),.8,.03,24)
    for i in range(12): a=i/12*2*math.pi; k.box('bronze',(math.sin(a)*2.75,.27,math.cos(a)*2.75),(.14,.05,.5),yaw=a)
    k.mark('altar',(0,1.6,0)); k.save('stones_r' if ruin else 'stones')
def small():
    k=K(1); k.cyl('stone',(0,-.2,0),1.25,1.1,16,1.2,cap=False); k.cyl('stone',(0,.9,0),1.32,.14,16); k.cyl('crypt',(0,.3,0),.95,.75,16,.95,cap=False); k.cyl('metal',(0,.96,0),.9,.09,16); k.cbox((0,.5,0),(2.2,1.2,2.2))
    for a in(-1,1): k.box('timber',(a*1.15,1.7,0),(.17,1.9,.17)); k.beam('timber',(a*1.15,2.1,0),(a*.6,2.6,0),.1)
    k.box('timber',(0,2.62,0),(2.6,.16,.18)); 
    for sd in(1,-1): k.quad('planks',*((( -1.6,2.35,sd*1.05),(1.6,2.35,sd*1.05),(1.6,3.25,0),(-1.6,3.25,0)) if sd>0 else ((1.6,2.35,-1.05),(-1.6,2.35,-1.05),(-1.6,3.25,0),(1.6,3.25,0)))); k.quad('planks',*(((1.6,2.33,sd*1.05),(-1.6,2.33,sd*1.05),(-1.6,3.23,0),(1.6,3.23,0)) if sd>0 else ((-1.6,2.33,-1.05),(1.6,2.33,-1.05),(1.6,3.23,0),(-1.6,3.23,0))))
    k.cyl('timber',(-.9,2.2,0),.09,.01,8); k.beam('timber',(-1.1,2.15,0),(1.1,2.15,0),.16); k.beam('cloth2',(0,2.1,0),(0,1.3,0),.03); k.save('well')
    for nm,cl in(('stall1','cloth'),('stall2','cloth2')):
        k=K(2); 
        for x in(-1.4,1.4):
            for z,h in((-.9,2.7),(.9,2.25)): k.box('timber',(x,h/2,z),(.12,h,.12),col=True)
        k.box('planks',(0,.88,.35),(3.,.08,1.15),col=True); k.box('planks',(0,.45,.86),(2.9,.8,.05)); k.box('planks',(0,.45,-.2),(2.9,.8,.05))
        n=6
        for i in range(n):
            a,b=-1.65+3.3*i/n,-1.65+3.3*(i+1)/n; m=cl if i%2==0 else 'plaster'; sg=.0
            k.quad(m,(a,2.2,1.35),(b,2.2,1.35),(b,2.86,-1.05),(a,2.86,-1.05)); k.quad(m,(b,2.18,1.35),(a,2.18,1.35),(a,2.84,-1.05),(b,2.84,-1.05)); k.quad(m,(a,1.95,1.37),(b,1.95,1.37),(b,2.2,1.35),(a,2.2,1.35)); k.quad(m,(b,1.95,1.36),(a,1.95,1.36),(a,2.2,1.34),(b,2.2,1.34))
        k.mark('goods',(-.9,.93,.35)); k.mark('goods',(0,.93,.35)); k.mark('goods',(.9,.93,.35)); k.save(nm)
    k=K(3); 
    for x in(-1.5,0): k.box('timber',(x,.55,0),(.14,1.3,.14),jit=True)
    for y in(.45,.9): k.box('planks',(0,y,.08),(3.06,.13,.05),roll=k.r.uniform(-.02,.02))
    k.cbox((0,.6,0),(3.,1.4,.2)); k.save('fence')
    k=K(4); k.box('timber',(0,1.2,0),(.16,2.6,.16),col=True); 
    for y,a in((2.2,.25),(1.85,-.9),(1.5,2.3)): k.push((0,y,0),a); k.box('planks',(.5,0,.1),(1.05,.24,.05)); k.pop()
    k.save('sign')
    k=K(5); k.box('stone',(0,.15,0),(.5,.5,.5)); k.box('timber',(0,1.5,0),(.14,2.9,.14),col=True); k.beam('metal',(0,2.85,0),(.62,2.85,0),.05); k.beam('metal',(0,2.5,0),(.4,2.85,0),.04); k.mark('lamp',(.55,2.3,0)); k.save('lamp')
    k=K(6); 
    for i in range(16): k.box('planks',(k.r.uniform(-.03,.03),0,i*.62),(2.2,.09,.56),long='x')
    for z in(0,3,6,9): [k.box('timber',(a*1.05,-1.3,z),(.2,3.2,.2)) for a in(-1,1)]
    k.cbox((0,0,4.65),(2.2,.12,10)); k.save('pier',ground=False)
    for i,(w,h) in enumerate(((.62,1.05),(.55,.85),(.75,1.3))):
        k=K(20+i); k.push((0,0,0),0,k.r.uniform(-.12,.04),k.r.uniform(-.07,.07)); k.box('rock',(0,h/2-.1,0),(w,h,.17)); k.cyl('rock',(0,0,0),.01,.01,4)
        if i==2: k.box('rock',(0,h+.18,0),(.16,.75,.15)); k.box('rock',(0,h+.28,0),(.52,.16,.14))
        else: k.push((0,h-.1,0),0,math.pi/2); k.cyl('rock',(0,-.085,0),w/2,.17,12); k.pop()
        k.pop(); k.box('t_dirt',(0,.03,.95),(.95,.24,1.9)); k.cbox((0,h/2,0),(w,h,.25)); k.save('grave%d'%(i+1))
    k=K(9); k.box('planks',(0,.95,0),(1.5,.09,2.8)); [k.box('planks',(a*.75,1.2,0),(.06,.5,2.8)) for a in(-1,1)]; k.box('planks',(0,1.2,-1.4),(1.5,.5,.06)); [k.beam('timber',(a*.55,.85,1.2),(a*.45,.62,3.3),.1) for a in(-1,1)]
    for a in(-1,1):
        k.push((a*.92,.62,-.1),math.pi/2)
        for i in range(14): q=i/14*2*math.pi; k.box('timber',(math.cos(q)*.6,math.sin(q)*.6,0),(.09,.3,.09),roll=q); i%2==0 and k.beam('timber',(0,0,0),(math.cos(q)*.58,math.sin(q)*.58,0),.05)
        k.box('timber',(0,0,0),(.2,.2,.3)); k.pop()
    k.box('hay',(0,1.35,0),(1.35,.75,2.5)); k.cbox((0,.8,0),(1.9,1.6,2.9)); k.save('cart')
    k=K(10); k.cyl('hay',(0,-.1,0),1.5,1.5,14,1.35,cap=False); k.cyl('hay',(0,1.4,0),1.42,1.2,14,.12); k.cbox((0,1,0),(2.3,2.2,2.3)); k.save('haystack')
    k=K(11)
    for r in range(4):
        for i in range(7-r): k.push(((i-(6-r)/2)*.24,.12+r*.21,0),0,math.pi/2); k.cyl('t_bark',(0,-.55,0),.12,1.1,7); k.pop()
    k.cbox((0,.45,0),(1.7,.9,1.1)); k.save('woodpile')
def mausoleum():
    k=K(14); w,d,h=7.,8.,4.6; m='mossy'
    k.box('crypt',(0,.15,0),(w+1.6,.5,d+1.6),col=True)
    for i in range(3): k.box('crypt',(0,.0+.13*(2-i)-.1,d/2+1.+i*.4),(3.2,.27,.45),col=True)
    y0=.4; k.wall(m,-w/2,w/2,y0,h,d/2-.35,.7,[(-1.,1.,y0,3.2)]); k.push((0,0,0),math.pi); k.wall(m,-w/2,w/2,y0,h,d/2-.35,.7); k.pop()
    for q in(1,-1): k.push((0,0,0),math.pi/2*q); k.wall(m,-d/2+.7,d/2-.7,y0,h,w/2-.35,.7); k.pop()
    for x in(-3.1,-1.5,1.5,3.1): k.cyl('stone',(x,y0,d/2+.55),.27,3.6,12,.23,col=True); k.box('stone',(x,y0+.1,d/2+.55),(.7,.22,.7)); k.box('stone',(x,y0+3.7,d/2+.55),(.66,.2,.66))
    k.box('stone',(0,h+.05,d/2+.45),(w+.9,.55,1.3)); y=h+.3
    for sd in(1,-1): A=((sd*(w/2+.5)),y,d/2+1.15); B=((sd*(w/2+.5)),y,-d/2-.3); C=(0,y+2.1,-d/2-.3); D=(0,y+2.1,d/2+1.15); k.quad('slate',*((A,B,C,D) if sd>0 else (B,A,D,C)))
    k.tri('stone',(-w/2-.4,y,d/2+1.),(w/2+.4,y,d/2+1.),(0,y+2.,d/2+1.)); k.tri('stone',(w/2+.4,y,-d/2-.2),(-w/2-.4,y,-d/2-.2),(0,y+2.,-d/2-.2)); k.push((0,y+.85,d/2+1.05)); clockface(k,.55,1); k.pop()
    k.box('door',(0,y0+1.4,d/2-.4),(2.,2.8,.12),long='x'); k.box('metal',(0,y0+1.4,d/2-.32),(.08,2.7,.04)); k.box('floor',(0,y0+.02,0),(w-1,.05,d-1)); k.mark('door',(0,.4,d/2+2.)); k.save('mausoleum')
def trunk():
    k=K(15); n=22; L=52.; seg=14; prev=None; r=k.r; ph=[r.random()*6 for _ in range(4)]
    for i in range(n+1):
        t=i/n; z=-L/2+L*t; rad=2.1-1.1*t+(1.6*max(0,.12-t)/.12); y=-rad*.92+1.1*math.sin(math.pi*t)*1.2; ring=[]
        for j in range(seg): a=j/seg*2*math.pi; q=rad*(1+.09*math.sin(3*a+ph[0]+t*5)+.05*math.sin(7*a+ph[1]-t*9)); yy=math.cos(a)*q; yy=min(yy,rad*.80); ring.append(V((math.sin(a)*q+.5*math.sin(t*7),y+yy,z)))
        if prev:
            for j in range(seg): j2=(j+1)%seg; k.quad('trunk',prev[j2],prev[j],ring[j],ring[j2],(j*.9,L*t),2.6)
        prev=ring
        if i<n: 
            t2=(i+.5)/n; ra=2.1-1.1*t2+(1.6*max(0,.12-t2)/.12); yc=-ra*.92+1.1*math.sin(math.pi*t2)*1.2+ra*.8; tn=(i+1)/n; y1=-(2.1-1.1*tn)*.12+1.32*math.sin(math.pi*tn); y0=-(2.1-1.1*t)*.12+1.32*math.sin(math.pi*t); k.cbox((.5*math.sin(t2*7),yc-.6,-L/2+L*t2),(max(ra*1.5,1.95),1.2,L/n+.25),pitch=-math.atan2(y1-y0,L/n))
    for i in range(11): a=i/11*6.283; p=V((math.sin(a)*1.6,-1.6+math.cos(a)*1.5,-L/2)); e=p+V((math.sin(a)*r.uniform(2,3.4),math.cos(a)*r.uniform(1.6,3.)-.4,-r.uniform(1.5,3.4))); k.beam('trunk',p+V((0,0,1.2)),p.lerp(e,.5)+V((0,.3,0)),.75); k.beam('trunk',p.lerp(e,.45)+V((0,.3,0)),e,.42)
    for i in range(9): t=.45+.5*r.random(); a=r.choice((-1,1))*r.uniform(1.,1.9); z=-L/2+L*t; b=V((math.sin(a)*.8,math.cos(a)*.6-.5,z)); k.beam('trunk',b,b+V((math.sin(a)*r.uniform(2,5),math.cos(a)*2.4+.6,r.uniform(1,4))),.32)
    k.save('trunkbridge',ground=False)
def crypt():
    M=["    BBBBBB  ","    BBBBBB  ","    BBBBBB  ","    BBBBBB  ","      cc    ","    CCCCCC  "," TT XXXXXX  "," TT XXXXXX  "," TTcCCCCCC  ","      cc    ","   HHHHHHHH ","   HHHHHHHHcKK","   HHHHHHHH KK","   HHHHHHHH  ","      cc    ","      cc    ","     SSSS   ","     SSSS   "]
    k=K(30); C=4.; H=4.7; W=max(map(len,M)); M=[r.ljust(W) for r in M]; at=lambda x,z:M[z][x] if 0<=z<len(M) and 0<=x<W else ' '
    ox,oz=-7.*C,-17.*C; P=lambda x,z:(ox+x*C,oz+z*C)
    for z in range(len(M)):
        for x in range(W):
            c=at(x,z)
            if c==' ': continue
            X,Z=P(x,z); h=H if c!='c' else 3.4; h=7.2 if c=='B' else h
            if c!='X': k.quad('floor',(X,0,Z+C),(X+C,0,Z+C),(X+C,0,Z),(X,0,Z),(X,Z),1.35); k.cbox((X+C/2,-.25,Z+C/2),(C,.5,C))
            k.quad('crypt',(X,h,Z),(X+C,h,Z),(X+C,h,Z+C),(X,h,Z+C),(X,Z),2.)
            for dx,dz,a,b in((0,-1,(X,Z),(X+C,Z)),(0,1,(X+C,Z+C),(X,Z+C)),(-1,0,(X,Z+C),(X,Z)),(1,0,(X+C,Z),(X+C,Z+C))):
                n=at(x+dx,z+dz); nh=0 if n==' ' else (3.4 if n=='c' else 7.2 if n=='B' else H); y0=0
                if c=='X': y0=-9.
                if n==' ': k.quad('crypt',(a[0],y0,a[1]),(b[0],y0,b[1]),(b[0],h,b[1]),(a[0],h,a[1]),(a[0]+a[1],0),1.35); mx,mz=(a[0]+b[0])/2,(a[1]+b[1])/2; k.cbox((mx+dx*.25,h/2,mz+dz*.25),(C if dz else .5,h,C if dx else .5))
                elif nh<h: k.quad('crypt',(a[0],nh,a[1]),(b[0],nh,b[1]),(b[0],h,b[1]),(a[0],h,a[1]),(a[0]+a[1],nh),1.35)
                if c=='X' and n!='X' and n!=' ': k.quad('crypt',(a[0],-9,a[1]),(b[0],-9,b[1]),(b[0],0,b[1]),(a[0],0,a[1]),(a[0]+a[1],0),1.6)
            if c=='X': k.quad('rock',(X,-9,Z+C),(X+C,-9,Z+C),(X+C,-9,Z),(X,-9,Z),(X,Z),2.)
    def pillar(x,z,h,r=.42): k.cyl('stone',(x,0,z),r,h,12,r*.9,cap=False); k.box('stone',(x,.18,z),(r*2.7,.36,r*2.7)); k.box('stone',(x,h-.18,z),(r*2.8,.36,r*2.8)); k.cbox((x,h/2,z),(r*1.8,h,r*1.8))
    def arch(x,z,w,h,yaw=0,m='stone'):   # nervure
        k.push((x,0,z),yaw); n=8
        for i in range(n):
            a0,a1=math.pi*i/n,math.pi*(i+1)/n; f=lambda a:(-math.cos(a)*(w/2-.12),h-1.5+math.sin(a)*1.38); p,q=f(a0),f(a1); k.beam(m,(*p,0),(*q,0),.34,.5)
        for sx in(-1,1): k.box(m,(sx*(w/2-.17),(h-1.5)/2,0),(.34,h-1.5,.5))
        k.pop()
    cx=lambda x:ox+x*C; cz=lambda z:oz+z*C
    for x in(4.5,6.,8.,9.5):
        for z in(11,13): pillar(cx(x),cz(z),H)
    for x in(5.2,8.8):
        for z in(1,2,3): pillar(cx(x),cz(z),7.2,.6)
    for z in(14,15,16): arch(cx(7),cz(z),8,3.4)
    for z in(4,5): arch(cx(7),cz(z),8,3.4)
    for z in(9,10): arch(cx(7),cz(z),8,3.4)
    arch(cx(3),cz(8.5),4,3.4,math.pi/2); arch(cx(11),cz(11.5),4,3.4,math.pi/2); arch(cx(7),cz(6),23,H); arch(cx(7),cz(8),23,H)
    for i,(x,z,y) in enumerate(((3.15,10.6,1),(3.15,12.2,1),(3.15,13.2,1),(10.85,10.5,-1),(10.85,13.3,-1),(3.15,11.5,1))):   # sarcophages
        X,Z=cx(x)+y*.65,cz(z); k.box('stone',(X,.42,Z),(1.1,.84,2.2),col=True); k.box('rock',(X,.94,Z),(1.24,.2,2.36))
    for z in(5.,9.,11.,12.5,14.8,2.,.8,16.5): 
        w=[x for x in range(W) if at(x,int(z))!=' ']; k.mark('torch',(cx(min(w) if int(z)!=8 else 4)+.25,2.4,cz(z)+(1.2)),math.pi/2); k.mark('torch',(cx(max(q for q in w if q<10)+1)-.25,2.4,cz(z)+1.2),-math.pi/2)
    k.push((cx(7),0,cz(.0)+2.4)); k.box('stone',(0,.2,0),(5,.4,3),col=True); k.box('stone',(0,.5,-.3),(3.4,.3,2),col=True); k.cyl('rock',(0,.6,-.3),.5,.7,10,.4); k.pop(); k.push((cx(7),4.,cz(0)+.06)); clockface(k,1.6,(5,5)); k.pop()
    k.mark('shard',(cx(7),1.65,cz(0)+2.1)); k.mark('spawn',(cx(7),.1,cz(17.2)),math.pi); k.mark('exit',(cx(7),.1,cz(17.75))); k.mark('chestT',(cx(1.4),0,cz(6.6)),math.pi/2); k.mark('chestK',(cx(12.6),0,cz(12.4)),-math.pi/2); k.mark('gate',(cx(7),0,cz(4.5))); k.mark('elite',(cx(2),0,cz(7.2))); k.mark('boss',(cx(7),0,cz(2)))
    for x,z in((4.8,11),(8,10.6),(9.6,12.6),(5.6,12.8),(12,11.8),(5,5.4),(9,5.4)): k.mark('foe',(cx(x),0,cz(z)))
    k.save('crypt',ground=False)
    k=K(31); 
    for z in(6,7):
        for x in range(4,10): X,Z=P(x,z); k.quad('floor',(X,0,Z+C),(X+C,0,Z+C),(X+C,0,Z),(X,0,Z),(X,Z),1.35); k.cbox((X+C/2,-.25,Z+C/2),(C,.5,C))
    k.save('crypt_floor',ground=False)
    k=K(32); X0,Z0=cx(6)+.3,cz(4.5)
    for i in range(16): k.cyl('metal',(X0+i*.49,0,Z0),.045,3.4,6,cap=False)
    for y in(.4,1.3,2.2,3.1): k.box('metal',(cx(7),y,Z0),(7.4,.09,.07))
    k.cbox((cx(7),1.7,Z0),(8,3.4,.3)); k.save('crypt_gate',ground=False)
def gear(k,m,R,t,n,sp=6,hub=.22,ri=.74):
    # engrenage dans le plan xz, épaisseur t
    N=n*4
    for i in range(N):
        a0,a1=i/N*2*math.pi,(i+1)/N*2*math.pi; ro=R*(1.1 if i%4 in(0,1) else 1.); p=lambda a,r,y:(math.sin(a)*r,y,math.cos(a)*r); T,B=t/2,-t/2
        k.quad(m,p(a0,ro,T),p(a1,ro,T),p(a1,R*ri,T),p(a0,R*ri,T)); k.quad(m,p(a1,ro,B),p(a0,ro,B),p(a0,R*ri,B),p(a1,R*ri,B)); k.quad(m,p(a0,ro,B),p(a1,ro,B),p(a1,ro,T),p(a0,ro,T)); k.quad(m,p(a1,R*ri,B),p(a0,R*ri,B),p(a0,R*ri,T),p(a1,R*ri,T))
        if i%4 in(0,2): r0,r1=(R,R*1.1); a=a0; q=(p(a,r1,B),p(a,r1,T),p(a,r0,T),p(a,r0,B)); k.quad(m,*(q if i%4==0 else q[::-1]))
    for i in range(sp): a=i/sp*2*math.pi; k.box(m,(math.sin(a)*R*(ri+hub)/2,0,math.cos(a)*R*(ri+hub)/2),(R*.1,t*.7,R*(ri-hub+.06)),yaw=a)
    k.cyl(m,(0,-t*.75,0),R*hub,t*1.5,20); k.cyl(m,(0,-t,0),R*hub*.45,t*2,12)
def arena():
    k=K(40); R=23.
    k.cyl('floor',(0,-1.2,0),R,1.2,64,cap=False,cell=1.3)
    n=64
    for i in range(n):
        a0,a1=i/n*2*math.pi,(i+1)/n*2*math.pi; p=lambda a,r:(math.sin(a)*r,0,math.cos(a)*r)
        for r0,r1,m in((22.2,R,'bronze'),(17.,22.2,'floor'),(16.4,17.,'bronze'),(11,16.4,'floor'),(6.2,11,'floor'),(5.8,6.2,'bronze'),(0.01,5.8,'floor')): k.quad(m,p(a0,r1),p(a1,r1),p(a1,r0),p(a0,r0),(i*2.2,r0),2.6)
        k.quad('rock',(math.sin(a1)*R,-1.2,math.cos(a1)*R),(math.sin(a0)*R,-1.2,math.cos(a0)*R),(math.sin(a0)*5,-15+k.r.uniform(-2,2),math.cos(a0)*5),(math.sin(a1)*5,-15+k.r.uniform(-2,2),math.cos(a1)*5),(i,0),3.)
    for i in range(24): a=i/24*2*math.pi; k.cbox((math.sin(a)*(R+.2),1.5,math.cos(a)*(R+.2)),(6.3,5,.4),yaw=a)
    for i in range(12): a=i/12*2*math.pi; k.box('stone',(math.sin(a)*8,-.0+.0,math.cos(a)*8),(.4,.04,3.),yaw=a) if 0 else k.box('gold',(math.sin(a)*19.6,.012,math.cos(a)*19.6),(.55 if i%3==0 else .3,.03,2.8 if i%3==0 else 1.8),yaw=a)
    for r in(0,5.8): k.cbox((0,-.6,0),(2*R,1.2,2*R)) if r==0 else None
    for i in range(8):
        a=(i+.5)/8*2*math.pi; h=k.r.uniform(5,11); x,z=math.sin(a)*21,math.cos(a)*21; k.cyl('stone',(x,0,z),.75,h,14,.66,cap=True,cell=2.); k.box('stone',(x,.3,z),(2.,.6,2.),yaw=a); k.cbox((x,h/2,z),(1.4,h,1.4)); k.mark('torch',(x*.95,2.6,z*.95),a+math.pi)
    k.save('arena',ground=False)
    for nm,r,t,n in(('gear1',12,1.4,36),('gear2',7,1.,24),('gear3',4,.7,16)): k=K(41); gear(k,'bronze',r,t,n); k.save(nm,ground=False,aodist=1.2)
A=dict(b1=lambda:bridge(False),b2=lambda:bridge(True),s1=lambda:stones(False),s2=lambda:stones(True),small=small,mau=mausoleum,trunk=trunk,crypt=crypt,arena=arena)
if __name__=='__main__': [A[n]() for n in sys.argv[1:] or A]
