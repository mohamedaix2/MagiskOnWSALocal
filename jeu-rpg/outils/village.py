from kit import *; import sys
def window(k,x,y,z,w=.8,h=1.,shut=True,lit=True,ruin=False):
    k.box('timber',(x,y-h/2-.05,z+.05),(w+.24,.1,.2),faces='xXyYZ'); k.box('timber',(x,y+h/2+.05,z+.04),(w+.2,.1,.16),faces='xXyYZ'); 
    for a in(-1,1): k.box('timber',(x+a*(w/2+.05),y,z+.04),(.1,h,.16),faces='xXZ')
    if ruin: return
    k.quad('glass',(x-w/2,y-h/2,z-.04),(x+w/2,y-h/2,z-.04),(x+w/2,y+h/2,z-.04),(x-w/2,y+h/2,z-.04)); k.box('timber',(x,y,z),(.045,h,.05),faces='xXZ'); k.box('timber',(x,y,z),(w,.045,.05),faces='yYZ')
    if shut:
        for a in(-1,1): k.box('planks',(x+a*(w*.5+.1+w*.27),y,z+.09),(w*.52,h+.06,.05),long='y',faces='xXYZ'); k.box('timber',(x+a*(w*.5+.1+w*.27),y+h*.3,z+.125),(w*.5,.07,.03),faces='YZ'); k.box('timber',(x+a*(w*.5+.1+w*.27),y-h*.3,z+.125),(w*.5,.07,.03),faces='YZ')
def door(k,x,z,w=1.05,h=2.05,ruin=False,y=0):
    k.box('stone',(x,y+.06,z+.42),(w+.5,.16,.75),col=True)
    for a in(-1,1): k.box('timber',(x+a*(w/2+.08),y+h/2,z+.03),(.16,h,.3))
    k.box('timber',(x,y+h+.1,z+.03),(w+.46,.2,.34))
    if not ruin:
        k.box('door',(x,y+h/2,z-.02),(w,h,.09),long='x'); 
        for q in(.35,1.6): k.box('metal',(x-.1,y+q,z+.035),(w*.75,.07,.02))
        k.cyl('metal',(x+w*.36,y+1.02,z+.03),.045,.05,8)
def frame(k,x0,x1,y0,y1,z,seed,holes=(),t=.17,ruin=False):
    # colombages d'un panneau
    r=random.Random(seed); f=z+.02; n=max(2,round((x1-x0)/1.25)); xs=[x0+(x1-x0)*i/n for i in range(n+1)]
    for y in(y0+t/2,y1-t/2): k.box('timber',((x0+x1)/2,y,f),(x1-x0+.02,t,.17),faces='xXyYZ')
    ym=(y0+y1)/2-.25
    for i,x in enumerate(xs):
        xx=min(max(x,x0+t/2),x1-t/2)
        if any(h[0]-.05<xx<h[1]+.05 for h in holes): continue
        k.box('timber',(xx,(y0+y1)/2,f),(t,y1-y0-2*t,.17),faces='xXZ')
    for a,b in zip(xs,xs[1:]):
        if any(h[0]<b and h[1]>a for h in holes): continue
        q=r.random()
        if q<.45: k.beam('timber',(a+.12,y0+t,f),(b-.12,y1-t,f),.13)
        elif q<.8: k.beam('timber',(b-.12,y0+t,f),(a+.12,y1-t,f),.13)
        else: k.beam('timber',(a+.12,y0+t,f),(b-.12,y1-t,f),.12); k.beam('timber',(b-.12,y0+t,f-.01),(a+.12,y1-t,f-.01),.12)
def roof(k,w,d,y,pitch,m,ov=.55,axis='x',th=.17,ruin=0.):
    # faîtage le long de x
    run=d/2+ov; rise=math.tan(pitch)*run; L=math.hypot(run,rise); y0=y-math.tan(pitch)*ov; W=w+2*ov*.75
    for sd in(1,-1):
        n=max(1,round(W/1.3)); 
        for i in range(n):
            if ruin and k.r.random()<ruin: continue
            xa=-W/2+W*i/n; xb=-W/2+W*(i+1)/n; l=L if not ruin else L*k.r.uniform(.35,1)
            a=V((xa,y0,sd*run)); b=V((xb,y0,sd*run)); u=V((0,rise,-sd*run))/L; nrm=V((0,run,sd*rise)).normalized()*th
            A,B,C,D=a,b,b+u*l,a+u*l
            if sd<0: A,B,C,D=B,A,D,C
            wob=[V((0,k.r.uniform(-.025,.025),0)) for _ in range(2)]
            off=(-(xa+W/2) if sd<0 else xa+W/2,0)
            if sd<0: off=(-(xb+W/2)+W*2,0)
            k.quad(m,A+nrm,B+nrm,C+nrm,D+nrm,off,1.3); k.quad('planks',B,A,D,C,off,3); k.quad(m,A,B,B+nrm,A+nrm,off,3)
            if i==0 or ruin: e=(A,D) if sd>0 else (B,C); k.quad('timber',*( (e[1],e[0],e[0]+nrm,e[1]+nrm) if sd>0 else (e[0],e[1],e[1]+nrm,e[0]+nrm)))
            if i==n-1 or ruin: e=(B,C) if sd>0 else (A,D); k.quad('timber',*( (e[0],e[1],e[1]+nrm,e[0]+nrm) if sd>0 else (e[1],e[0],e[0]+nrm,e[1]+nrm)))
    top=y0+rise
    if not ruin:
        k.box(m if m!='thatch' else 'thatch',(0,top+th*1.02,0),(W+.04,.14,.34)); s_=1
        for sx in(-1,1):
            x=sx*(W/2+.01)
            for sd in(1,-1): k.beam('timber',(x,y0-.02,sd*run),(x,top-.02,0),.09,.24)
    k.cbox((0,(y+top)/2,d*.0),(w,.3,.5)); return top
def gable(k,w,d,y,pitch,m,seed,ruin=False,win=True):
    h=math.tan(pitch)*d/2
    for sx in(1,-1):
        x=sx*w/2; a=(x,y,d/2*sx); b=(x,y,-d/2*sx); c=(x,y+h,0); n=4
        for i in range(n):   # bandes horizontales
            t0,t1=i/n,(i+1)/n; p=lambda t,s_:(x,y+h*t,s_*sx*d/2*(1-t)); 
            if i<n-1: k.quad(m,p(t0,1),p(t0,-1),p(t1,-1),p(t1,1),(0,h*t0),1.3)
            else: k.tri(m,p(t0,1),p(t0,-1),c)
        k.push((x,0,0),math.pi/2*sx)
        k.box('timber',(0,y+h/2,.03),(.17,h,.15)); k.box('timber',(0,y+h*.42,.03),(d*.58,.15,.15)); k.box('timber',(0,y+.08,.03),(d,.17,.16))
        for q in(-1,1): k.beam('timber',(q*d*.3,y+.1,.03),(q*d*.02,y+h*.42,.03),.12)
        if win and h>2.2: window(k,d*.0+.0,y+h*.24,.06,.6,.7,False)
        k.pop()
def chimney(k,x,z,y0,y1,s=.8,ruin=False):
    k.box('stone',(x,(y0+y1)/2,z),(s,y1-y0,s*.8),col=True); 
    if not ruin: k.box('stone',(x,y1+.08,z),(s+.22,.18,s*.8+.22)); k.cyl('clay',(x-.15,y1+.15,z),.12,.4,8,.1); k.cyl('clay',(x+.18,y1+.15,z),.12,.32,8,.1); k.mark('smoke',(x,y1+.6,z))
def house(name,w,d,fl,rm,seed,ruin=False,pitch=.92,wm='plaster',ch=True,inn=False,open_front=False):
    k=K(seed); r=k.r; H=2.75; t=.38; ov=.38 if fl>1 else 0
    k.box('stone',(0,.02,0),(w+.3,.44,d+.3),col=True); by=.24
    dx=r.uniform(-.2,.2)*w; dz=d/2; fh=[(dx-.55,dx+.55,by,by+2.08)]; ws=[x for x in(-w*.32,w*.32,0) if abs(x-dx)>1.15]
    if inn: dx=-w*.18; fh=[(dx-.75,dx+.75,by,by+2.3)]; ws=[-w*.40,w*.06,w*.24,w*.41]
    wf=[(x-.42,x+.42,by+.95,by+1.9) for x in ws]; bh=[(x-.4,x+.4,by+1.,by+1.85) for x in(-w*.28,w*.25)]; sh=[(-.4,.4,by+1.,by+1.85)]
    if ruin:
        k.box('floor',(0,by+.02,0),(w-.5,.06,d-.5)); lo,hi=(.7,3.1)
        k.ruinwall('stone',-w/2,w/2,by,lo,hi,dz-t/2,t,fh+wf); k.push((0,0,0),math.pi); k.ruinwall('stone',-w/2,w/2,by,lo,hi,dz-t/2,t,bh); k.pop()
        for q in(1,-1): k.push((0,0,0),math.pi/2*q); k.ruinwall('stone',-d/2+t,d/2-t,by,lo,hi,w/2-t/2,t,sh); k.pop()
        for i in range(5): a=r.uniform(-w*.4,w*.4); b=r.uniform(-d*.35,d*.35); k.beam('timber',(a,by+.1,b),(a+r.uniform(-2,2),by+r.uniform(.5,3.2),b+r.uniform(-1.6,1.6)),.19)
        for a in(-1,1): 
            if r.random()<.8: k.box('timber',(a*(w/2-.3),by+1.9+r.random(),r.choice((-1,1))*(d/2-.3)),(.2,3.6,.2),roll=r.uniform(-.1,.1))
        door(k,dx,dz,1.5 if inn else 1.05,2.2 if inn else 2.05,True,by); k.rubble('stone',(0,by,0),min(w,d)*.42,26,.42); k.rubble('stone',(w*.3,0,d*.62),1.2,9,.4); k.rubble('clay' if rm=='clay' else 'stone',(-w*.25,0,d*.6),1.1,8,.3)
        if ch: chimney(k,w*.28,-d/2+.3,0,4.3 if fl>1 else 3.4,.85,True)
        k.mark('door',(dx,0,dz+1.1)); return k.save(name)
    if open_front:
        for x in(-w/2+.2,0,w/2-.2): k.box('timber',(x,by+H/2,dz-.2),(.26,H,.26),col=True); 
        for x in(-w/2+.2,0,0,w/2-.2):
            q=1 if x<=0 else -1; k.beam('timber',(x,by+H-.75,dz-.2),(x+q*.7,by+H-.1,dz-.2),.14)
        k.box('timber',(0,by+H-.1,dz-.2),(w,.24,.26)); k.box('floor',(0,by+.0,0),(w-.4,.05,d-.4))
    else:
        k.wall('stone' if not wm=='planks' else 'planks',-w/2,w/2,by,by+H,dz-t/2,t,fh+wf); door(k,dx,dz,1.5 if inn else 1.05,2.2 if inn else 2.05,False,by)
        for x in ws: window(k,x,by+1.42,dz-.03,.84,.95)
        k.cbox((dx,by+1,dz-.1),(1.6,2.3,.2))
    gm='planks' if wm=='planks' else 'stone'
    k.push((0,0,0),math.pi); k.wall(gm,-w/2,w/2,by,by+H,dz-t/2,t,bh if not open_front else []); 
    if not open_front: [window(k,(h[0]+h[1])/2,(h[2]+h[3])/2,dz-.03,.8,.85) for h in bh]
    k.pop()
    for q in(1,-1): k.push((0,0,0),math.pi/2*q); k.wall(gm,-d/2+t,d/2-t,by,by+H,w/2-t/2,t,sh if not open_front else []); (not open_front) and window(k,0,by+1.42,w/2-.03,.8,.85); k.pop()
    y=by+H; W,Dp=w+2*ov,d+2*ov
    if fl>1:
        n=round(w/.7)
        for i in range(n+1): x=-w/2+.1+(w-.2)*i/n; k.box('timber',(x,y-.1,0),(.15,.2,Dp-.04),cell=4)
        k.box('planks',(0,y+.06,0),(W,.12,Dp),faces='yY'); y+=.1
        for f_ in range(fl-1):
            hh=2.45; m=max(2,round(W/2.3)); wx=[-W/2+W*(i+.5)/m for i in range(m)]; hs=[(x-.42,x+.42,y+.8,y+1.75) for x in wx]
            for yaw,LN,D2,hs_ in((0,W,Dp,hs),(math.pi,W,Dp,hs[1::2]),(math.pi/2,Dp,W,[(-.42,.42,y+.8,y+1.75)]),(-math.pi/2,Dp,W,[(-.42,.42,y+.8,y+1.75)])):
                k.push((0,0,0),yaw); k.wall('plaster',-LN/2+(.0 if D2==Dp else .2),LN/2-(.0 if D2==Dp else .2),y,y+hh,D2/2-.1,.2,hs_,col=False); frame(k,-LN/2,LN/2,y,y+hh,D2/2,seed*7+int(yaw*10)+f_,hs_)
                for h in hs_: window(k,(h[0]+h[1])/2,(h[2]+h[3])/2,D2/2,.84,.95,yaw==0)
                k.pop()
            k.cbox((0,y+hh/2,0),(W,hh,Dp)); y+=hh
    gable(k,W,Dp,y,pitch,'plaster' if wm!='planks' else 'planks',seed); top=roof(k,W,Dp,y,pitch,rm)
    if ch: chimney(k,w*.28,-d*.18,by if open_front else y-.3,top+.75)
    k.mark('door',(dx,0,dz+1.1)); k.mark('lamp',(dx+1.05,by+2.05,dz+.32))
    if inn:   # enseigne + bancs + galerie
        k.beam('metal',(dx+1.6,by+2.9,dz+.35),(dx+1.6,by+2.9,dz+1.55),.05); k.box('planks',(dx+1.6,by+2.35,dz+1.),(.06,.75,.95)); k.box('gold',(dx+1.6,by+2.35,dz+1.),(.09,.34,.34),roll=0,pitch=.78)
        for x in(.06,.24,.41): k.box('planks',(w*x,by+.28,dz+.55),(1.3,.07,.34)); [k.box('timber',(w*x+a*.5,by+.05,dz+.55),(.08,.42,.3)) for a in(-1,1)]
    if open_front:   # forge
        k.box('stone',(w*.28,by+.45,-d*.18),(1.7,.9,1.3),col=True); k.box('glow',(w*.28,by+.92,-d*.12),(1.1,.06,.7)); k.box('stone',(w*.28,by+1.75,-d*.32),(1.7,1.8,.5)); k.mark('fire',(w*.28,by+1.,-d*.1)); k.box('timber',(-.4,by+.3,.5),(.5,.6,.5),col=True); k.box('metal',(-.4,by+.72,.5),(.28,.16,.62)); k.box('metal',(-.4,by+.86,.5),(.24,.14,.86)); k.cyl('metal',(-.4,by+.84,.98),.09,.12,8,.02); k.box('planks',(-w*.33,by+.85,-d*.3),(1.9,.09,.8),col=True); [k.box('timber',(-w*.33+a*.8,by+.42,-d*.3+b*.3),(.1,.84,.1)) for a in(-1,1) for b in(-1,1)]; k.mark('anvil',(-.4,by,1.35),math.pi)
    k.save(name)
def tower(ruin):
    k=K(5); w=5.6; H=17. if not ruin else 11.; t=.75
    k.box('stone',(0,.3,0),(w+1.1,.9,w+1.1),col=True); k.box('stone',(0,.12,w/2+1.1),(2.6,.24,1.5),col=True); y0=.75
    for i,yaw in enumerate((0,math.pi/2,math.pi,-math.pi/2)):
        k.push((0,0,0),yaw); L=w/2-(0 if i%2==0 else t); hs=[(-.75,.75,y0,y0+2.6)] if i==0 else []
        hs+=[(-.35,.35,y,y+1.3) for y in(5.2,8.6)]
        if ruin: k.ruinwall('castle',-L,L,y0,[6.2,8.6,9.8,4.2][i],[8.8,10.8,12.6,6.5][i],w/2-t/2,t,hs,.55)
        else: k.wall('castle',-L,L,y0,H,w/2-t/2,t,hs); 
        for h in hs[(1 if i==0 else 0):]:
            if not ruin: window(k,0,(h[2]+h[3])/2,w/2-.25,.7,1.3,False)
        k.pop()
    for sx in(-1,1):
        for sz in(-1,1):
            h=H if not ruin else k.r.uniform(5,9); k.box('castle',(sx*(w/2),y0+h*.35/2,sz*(w/2)),(.95,h*.35,.95)); k.box('castle',(sx*(w/2),y0+(h-y0)*.5,sz*(w/2)),(.6,h-y0,.6))
    door(k,0,w/2,1.5,2.5,ruin,y0)
    if ruin:
        k.rubble('castle',(0,0,0),6,46,.75); k.push((3.6,.9,4.6),.6,-1.05,.15); k.cyl('stone',(0,-.12,0),1.75,.24,28); k.push((0,.13,0),0,-math.pi/2); clockface(k,1.6,(10,10)); k.pop(); k.pop()
    else:
        for y in(4.4,11.6): k.box('stone',(0,y,0),(w+.5,.3,w+.5))
        for yaw in(0,math.pi/2,math.pi,-math.pi/2):
            k.push((0,13.9,w/2+.02),yaw) if 0 else None
            k.push((0,0,0),yaw); k.push((0,13.9,w/2),0,math.pi/2); k.cyl('stone',(0,-.1,0),1.95,.32,32,smooth=True); k.pop(); k.push((0,13.9,w/2+.235)); clockface(k,1.7,None); k.mark('clock',(0,0,.05)); k.pop(); k.pop()
        k.box('timber',(0,H+.15,0),(w+1.,.35,w+1.)); y=H+.3; hh=6.6; b=(w+1.3)/2
        for i in range(4):
            k.push((0,0,0),i*math.pi/2); n=5
            for j in range(n):
                t0,t1=j/n,(j+1)/n; f=lambda t:b*(1-t)**1.12+.04; a0,a1=f(t0),f(t1); k.quad('slate',(-a0,y+hh*t0,a0),(a0,y+hh*t0,a0),(a1,y+hh*t1,a1),(-a1,y+hh*t1,a1),(0,hh*t0*1.2),1.4)
            k.pop()
        k.cyl('gold',(0,y+hh-.1,0),.06,1.5,6,.02); k.cyl('gold',(0,y+hh+.5,0),.17,.26,8,.05)
        k.quad('planks',(-b,H+.3,-b),(b,H+.3,-b),(b,H+.3,b),(-b,H+.3,b))
    k.mark('door',(0,0,w/2+1.8)); k.save('tower_ruin' if ruin else 'tower',aodist=3.)
def clockface(k,r,hands=None):
    n=36
    for i in range(n): a0,a1=i/n*2*math.pi,(i+1)/n*2*math.pi; k.tri('face',(0,0,0),(math.cos(a0)*r,math.sin(a0)*r,0),(math.cos(a1)*r,math.sin(a1)*r,0),[(.5,.5),(.5+math.cos(a0)*.5,.5+math.sin(a0)*.5),(.5+math.cos(a1)*.5,.5+math.sin(a1)*.5)]); k.box('bronze',(math.cos((a0+a1)/2)*(r+.06),math.sin((a0+a1)/2)*(r+.06),.02),(.13,r*.19,.13),roll=(a0+a1)/2)
    for i in range(12): a=i/12*2*math.pi; k.box('bronze',(math.sin(a)*r*.82,math.cos(a)*r*.82,.03),(.09 if i%3 else .15,.3 if i%3 else .42,.05),roll=-a)
    if hands: k.beam('metal',(0,0,.07),(math.sin(5.1)*r*.5,math.cos(5.1)*r*.5,.07),.1,.05); k.beam('metal',(0,0,.1),(math.sin(6.18)*r*.75,math.cos(6.18)*r*.75,.1),.07,.05)
A=dict(
 house_a=lambda:house('house_a',6.2,5.2,1,'thatch',11,pitch=.88), house_a_r=lambda:house('house_a_r',6.2,5.2,1,'thatch',11,True),
 house_b=lambda:house('house_b',7.2,5.8,2,'clay',22), house_b_r=lambda:house('house_b_r',7.2,5.8,2,'clay',22,True),
 house_c=lambda:house('house_c',6.2,6.4,3,'slate',33,pitch=1.0), house_c_r=lambda:house('house_c_r',6.2,6.4,3,'slate',33,True),
 barn=lambda:house('barn',9.5,6.6,1,'thatch',44,wm='planks',ch=False,pitch=.8), barn_r=lambda:house('barn_r',9.5,6.6,1,'thatch',44,True,ch=False),
 inn=lambda:house('inn',13.,7.6,2,'clay',55,inn=True), inn_r=lambda:house('inn_r',13.,7.6,2,'clay',55,True,inn=True),
 forge=lambda:house('forge',7.6,6.2,1,'slate',66,open_front=True,pitch=.75), forge_r=lambda:house('forge_r',7.6,6.2,1,'slate',66,True),
 tower=lambda:tower(False), tower_ruin=lambda:tower(True))
if __name__=='__main__':
    for n in sys.argv[1:] or A: A[n]()
