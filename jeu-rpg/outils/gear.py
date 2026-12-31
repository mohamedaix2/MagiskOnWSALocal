from kit import *; import sys
def staff(n,L=1.62):
    k=K(60+n); r=k.r; m='timber' if n<3 else 'trunk' if n==3 else 'metal'; ring='bronze' if n<4 else 'gold'
    P=[V((math.sin(i*1.7+n)*.012*(1 if n<4 else .2),L*i/10,math.cos(i*2.1)*.012*(1 if n<4 else .2))) for i in range(11)]
    for i,(a,b) in enumerate(zip(P,P[1:])): k.beam(m,a,b+V((0,.01,0)),.036 if n!=5 else .03)
    top=P[-1]
    for y in ([.5] if n==1 else [.5,.8,1.38] if n<4 else [.35,.55,.95,1.4]): k.cyl(ring,(0,y,0),.032,.035,12)
    k.cyl('cloth' if n<4 else 'cloth2',(0,.82,0),.029,.2,10)
    if n==1:
        for i in range(7): a=i/7*5.2; q=lambda a:top+V((math.sin(a)*.075-.0,.07-math.cos(a)*.075,0)); k.beam(m,q(a),q(a+5.2/7),.026)
    if n in(2,3):
        for s in range(3): 
            b=s*2.094; d=V((math.sin(b),0,math.cos(b))); k.beam(m if n==2 else ring,top,top+d*.075+V((0,.09,0)),.024); k.beam(m if n==2 else ring,top+d*.075+V((0,.09,0)),top+d*.03+V((0,.22,0)),.018)
        crystal(k,top+V((0,.045,0)),.034,.14)
    if n==4:
        for i in range(12): a,b=[-2.3+4.6*j/12 for j in(i,i+1)]; q=lambda a:top+V((math.sin(a)*.12,.15-math.cos(a)*.12,0)); k.beam(ring,q(a),q(b),.022)
        crystal(k,top+V((0,.08,0)),.036,.17)
    if n==5:
        for i in range(24): a,b=[j/24*6.2832 for j in(i,i+1)]; q=lambda a,R:top+V((math.sin(a)*R,.17-math.cos(a)*R,0)); k.beam('gold',q(a,.15),q(b,.15),.02); i%2==0 and k.beam('gold',q(a,.15),q(a,.178),.018)
        for i in range(12): a,b=[j/12*6.2832 for j in(i,i+1)]; q=lambda a:top+V((0,.17-math.cos(a)*.105,math.sin(a)*.105)); k.beam('gold',q(a),q(b),.012)
        crystal(k,top+V((0,.085,0)),.042,.18)
    k.mark('tip',tuple(top+V((0,.13,0)))); k.save('staff%d'%n,ground=False,aodist=.05)
def crystal(k,p,r,h,m='glow',n=6):
    R=[p+V((math.sin(i/n*6.283)*r,h*.38,math.cos(i/n*6.283)*r)) for i in range(n)]; R2=[p+V((math.sin(i/n*6.283)*r*.85,h*.68,math.cos(i/n*6.283)*r*.85)) for i in range(n)]; b=p; t=p+V((0,h,0))
    for i in range(n): j=(i+1)%n; k.tri(m,b,R[j],R[i]); k.quad(m,R[i],R[j],R2[j],R2[i]); k.tri(m,R2[i],R2[j],t)
def items():
    k=K(70); crystal(k,V((0,0,0)),.16,.75); crystal(k,V((.13,.05,.05)),.07,.36); crystal(k,V((-.12,.08,-.05)),.06,.32); k.save('shard',ground=False,aodist=.05)
    k=K(71); k.cyl('glass',(0,0,0),.06,.02,14,.075,cap=False); k.cyl('glass',(0,.02,0),.075,.075,14,.06,cap=False); k.cyl('glass',(0,.095,0),.06,.03,14,.024,cap=False); k.cyl('glass',(0,.125,0),.024,.045,14,.026); k.cyl('timber',(0,.165,0),.021,.03,10); k.save('bottle',ground=False,aodist=.02)
    k=K(72)
    for a in(-1,1):
        for z in(-1.3,1.3): k.beam('timber',(a*1.3,0,z),(-a*.12,2.2,z),.07)
    k.beam('timber',(0,2.08,-1.5),(0,2.08,1.5),.07)
    for s in(1,-1): A,B,C,D=(s*1.42,.02,1.4),(s*1.42,.02,-1.4),(0,2.12,-1.4),(0,2.12,1.4); k.quad('cloth2',*((A,B,C,D) if s>0 else (B,A,D,C))); k.quad('cloth2',*((D,C,B,A) if s>0 else (C,D,A,B)))
    k.tri('cloth2',(-1.42,.02,-1.4),(1.42,.02,-1.4),(0,2.12,-1.4)); k.tri('cloth2',(1.42,.02,-1.4),(-1.42,.02,-1.4),(0,2.12,-1.4)); k.box('cloth',(.3,.1,0),(.9,.14,2.)); k.cbox((0,.8,0),(2.2,1.7,2.6)); k.save('tent')
    k=K(73); n=28
    for i in range(n):
        a0,a1=[-2.55+5.1*j/n for j in(i,i+1)]; q=lambda a,R:(math.sin(a)*R,2.1+math.cos(a)*R,0); k.beam('stone' if i%4 else 'bronze',q(a0,2.05),q(a1,2.05),.34,.5)
        if i%4==0: k.beam('glow',q(a0,2.05),q(a0+.03,2.05),.12,.56)
    k.save('portal',ground=False)
    k=K(74); k.cyl('timber',(0,0,0),.3,.75,14,.33,cap=False); k.cyl('metal',(0,.35,0),.42,.4,16,.47,cap=False); k.cyl('glow',(0,.68,0),.43,.02,16); 
    for i in range(3): a=i*2.094; k.beam('metal',(math.sin(a)*.42,.0,math.cos(a)*.42),(math.sin(a)*.42,.4,math.cos(a)*.42),.05)
    k.cbox((0,.4,0),(.9,.8,.9)); k.save('cauldron')
for i in range(1,6): staff(i)
items()
