import sys,json; sys.path.insert(0,'/root/w'); from glb import *
tg=G('chars/hero_m.glb'); tT,tR=tg.rest(); tn=tg.name
TB='pelvis spine_01 spine_02 spine_03 neck_01 head clavicle_l upperarm_l lowerarm_l hand_l clavicle_r upperarm_r lowerarm_r hand_r thigh_l calf_l foot_l ball_l thigh_r calf_r foot_r ball_r'.split()
CH={'clavicle':'upperarm','upperarm':'lowerarm','lowerarm':'hand','thigh':'calf','calf':'foot'}
def LR(m): 
    o={}
    for k,v in m.items():
        if '#' in v:
            o[k+'_l']=v.replace('#','L' if 'Bip' in v or '.' in v else 'l'); o[k+'_r']=v.replace('#','R' if 'Bip' in v or '.' in v else 'r')
        else: o[k]=v
    return o
MAP={'c':LR({'pelvis':'root','spine_01':'lowerback','spine_02':'upperback','spine_03':'thorax','neck_01':'lowerneck','head':'head','clavicle':'#clavicle','upperarm':'#humerus','lowerarm':'#radius','hand':'#wrist','thigh':'#femur','calf':'#tibia','foot':'#foot','ball':'#toes'}),
'r':LR({'pelvis':'Bip01 Pelvis','spine_01':'Bip01 Spine','spine_02':'Bip01 Spine1','spine_03':'Bip01 Spine2','neck_01':'Bip01 Neck','head':'Bip01 Head','clavicle':'Bip01 # Clavicle','upperarm':'Bip01 # UpperArm','lowerarm':'Bip01 # Forearm','hand':'Bip01 # Hand','thigh':'Bip01 # Thigh','calf':'Bip01 # Calf','foot':'Bip01 # Foot','ball':'Bip01 # Toe0'}),
'q':LR({'pelvis':'Body','spine_01':'Hips','spine_02':'Abdomen','spine_03':'Torso','neck_01':'Neck','head':'Head','clavicle':'Shoulder.#','upperarm':'UpperArm.#','lowerarm':'LowerArm.#','hand':'Fist.#','thigh':'UpperLeg.#','calf':'LowerLeg.#','foot':'Foot.#'})}
SCH={'c':{'thigh':'calf'},'r':{},'q':{}}
cache={}
def load(f):
    if f not in cache: cache[f]=G('anim/'+f+'.glb')
    return cache[f]
def fk(loc,pel):
    # positions/rotations globales cible depuis rotations globales
    F=len(pel); return None
def retarget(f,anim=0,a=0,b=None,face=None,fps=30):
    k=f[0]; g=load(f); M=MAP[k]
    if isinstance(anim,str): anim=g.anims().index(anim)
    T,R,S=g.sample(anim,fps); gT,gR=g.glob(T,R,S); b=len(T) if b is None else min(b,len(T)); gT=gT[a:b]; gR=gR[a:b]; F=len(gT)
    sT,sR=g.rest()
    pi=g.name[M['pelvis']]; pel=gT[:,pi].copy(); yaw=np.array([0,0,0,1.])
    if face=='travel':
        d=pel[-1]-pel[0]; an=np.arctan2(d[0],d[2]); yaw=np.array([0,np.sin(-an/2),0,np.cos(-an/2)])
    elif face=='hips':
        q=qmul(gR[:,pi],qinv(sR[pi][None])); fw=qrot(q,np.array([0,0,1.])[None].repeat(F,0)).mean(0); an=np.arctan2(fw[0],fw[2]); yaw=np.array([0,np.sin(-an/2),0,np.cos(-an/2)])
    out={}
    for t in TB:
        s=M.get(t); ti=tn[t]
        if s is None or s not in g.name:
            out[t]=None; continue
        si=g.name[s]; D=qmul(gR[:,si],qinv(sR[si])[None].repeat(F,0)); D=qmul(yaw[None].repeat(F,0),D)
        base=t[:-2] if t[-2:] in('_l','_r') else t; A=np.array([0,0,0,1.])
        if base in CH:
            ch=CH[base]+t[-2:]; dt=tT[tn[ch]]-tT[ti]; ds=sT[g.name[M[ch]]]-sT[si]
            if k=='c' and base=='upperarm': pass
            A=qbetween(dt,ds)
        elif base=='hand':
            # la main suit l'avant-bras au repos
            la='lowerarm'+t[-2:]; dt=tT[ti]-tT[tn[la]]; ds=sT[si]-sT[g.name[M[la]]]; A=qbetween(dt,ds)
        out[t]=qnorm(qmul(qmul(D,A[None].repeat(F,0)),tR[ti][None].repeat(F,0)))
    legs=lambda gg,T_,m:np.linalg.norm(T_[gg.name[m['thigh_l']]]-T_[gg.name[m['calf_l']]])+np.linalg.norm(T_[gg.name[m['calf_l']]]-T_[gg.name[m['foot_l']]])
    idm={x:x for x in TB}; sc=legs(tg,tT,idm)/legs(g,sT,M)
    p=qrot(yaw[None].repeat(F,0),pel-np.array([pel[0,0],0,pel[0,2]]))*sc
    p[:,1]=tT[tn['pelvis']][1]+(pel[:,1]-sT[pi][1])*sc
    return out,p
def local(out,p):
    # vers rotations locales + positions FK
    F=len(p); gr={}; gp={}; loc={}
    par={t:tg.N[tg.par[tn[t]]]['name'] for t in TB}
    for t in TB:
        ti=tn[t]; pn=par[t]
        pr=gr[pn] if pn in gr else tR[tn[pn]][None].repeat(F,0)
        if out[t] is None: r=qmul(pr,tg.R[ti][None].repeat(F,0))
        else: r=out[t]
        gr[t]=r; loc[t]=qnorm(qmul(qinv(pr),r))
        gp[t]=p if t=='pelvis' else gp[pn]+qrot(pr,tg.T[ti][None].repeat(F,0))
    return loc,gp
def ground(loc,p,gp,pct=8,follow=False):
    rf=min(tT[tn['foot_l']][1],tT[tn['foot_r']][1]); rb=tT[tn['ball_l']][1]
    h=np.min([gp['foot_l'][:,1]-rf,gp['foot_r'][:,1]-rf,gp['ball_l'][:,1]-rb,gp['ball_r'][:,1]-rb],0)
    off=h if follow else np.percentile(h,pct); p=p.copy(); p[:,1]-=off; return p
def feat(loc,gp): return np.concatenate([gp[t]-gp['pelvis'] for t in('foot_l','foot_r','hand_l','hand_r','calf_l','calf_r','head')],1)
def cycle(loc,p,gp,lo,hi,minv=.3):
    X=feat(loc,gp); V=np.gradient(X,axis=0)*4; Y=np.concatenate([X,V],1); best=(9e9,0,0)
    for P in range(lo,min(hi,len(Y)-2)):
        for s in range(0,len(Y)-P-1):
            if np.hypot(*(p[s+P]-p[s])[[0,2]])/P*30<minv: continue
            d=np.linalg.norm(Y[s]-Y[s+P])
            if d<best[0]: best=(d,s,P)
    return best
def loopify(loc,p,s,P,bl,inplace=True):
    # P images + fondu des bl images suivant la fin
    n=len(p); L={}; w=np.zeros(P+1)
    idx=np.arange(P+1)
    for t in loc:
        q=loc[t][s:s+P+1].copy()
        for i in range(bl):
            f=.5*(1-i/bl); 
            if s+P+i<n: q[i]=slerp(q[i],loc[t][s+P+i],f)
            if s-i>=0: q[P-i]=slerp(q[P-i],loc[t][s-i],f)
        q[P]=q[0]; L[t]=q
    pp=p[s:s+P+1].copy(); v=(pp[P]-pp[0])/P
    if inplace: pp[:,0]-=v[0]*idx; pp[:,2]-=v[2]*idx
    pp[:,[0,2]]-=pp[:,[0,2]].mean(0)
    e=pp[P]-pp[0]; pp-=e*np.linspace(-.5,.5,P+1)[:,None]*np.array([1,1,1]); 
    return L,pp,np.hypot(v[0],v[2])*30
FING={}
def grip(side,amt):
    r={}
    for fi in('index','middle','ring','pinky'):
        for j,a in((1,.95),(2,1.25),(3,.8)):
            b=f'{fi}_0{j}_{side}'; i=tn[b]; c=tn.get(f'{fi}_0{j+1}_{side}')
            d=(tT[c]-tT[i]) if c is not None else (tT[i]-tT[tn[f'{fi}_0{j-1}_{side}']]); d/=np.linalg.norm(d)
            kn=tT[tn['pinky_01_'+side]]-tT[tn['index_01_'+side]]; kn/=np.linalg.norm(kn)
            ax=kn*(1 if side=='l' else 1); ax=ax-d*(ax@d); ax/=np.linalg.norm(ax)
            # signe : se ferme vers la paume (vers le pouce)
            th=tT[tn['thumb_03_'+side]]-tT[tn['hand_'+side]]; s=np.sign(np.cross(ax,d)@th) or 1
            la=qrot(qinv(tR[tg.par[i]]),ax*s); an=a*amt/2
            r[b]=qnorm(qmul(np.array([*(la*np.sin(an)),np.cos(an)]),tg.R[i]))
    return r
OUT={}
def add(name,f,anim=0,a=0,b=None,face='hips',mode='loop',lo=20,hi=60,bl=6,speed=1.,follow=False,gr=(0.,.25),pct=8,lean=0.,fps=30):
    o,p=retarget(f,anim,a,b,face,fps); loc,gp=local(o,p); p=ground(loc,p,gp,pct,follow)
    v=0
    if mode=='cycle':
        d,s,P=cycle(loc,p,gp,lo,hi); loc,p,v=loopify(loc,p,s,P,min(bl,P//4)); info=f'cycle s={s} P={P} d={d:.2f} v={v:.2f}m/s'
    elif mode=='loop':
        P=len(p)-1-bl; loc,p,v=loopify(loc,p,0,P,bl,inplace=False); info=f'loop {P}'
    else: p[:,[0,2]]-=p[0,[0,2]]; info=f'once {len(p)}'
    fr={}
    for sd,am in zip('rl',gr):
        fr.update(grip(sd,am))
    OUT[name]=dict(fps=fps*speed,n=len(p),loop=mode!='once',speed=float(v*speed),pel=np.round(p-tT[tn['pelvis']],4).tolist(),rot={t:np.round(q,4).tolist() for t,q in loc.items()},fing={k:np.round(q,4).tolist() for k,q in fr.items()})
    print(name,info,f'{len(p)/fps/speed:.2f}s')
def save():
    json.dump(dict(pelvis=tT[tn['pelvis']].tolist(),pelvis_local=tg.T[tn['pelvis']].tolist(),proot=tR[tg.par[tn['pelvis']]].tolist(),anims=OUT),open('anim/humanoid.json','w'))
if __name__=='__main__':
    G1=(1.,.3)
    add('idle','r_m-idle-neutral-03',b=300,bl=20,gr=G1); add('idle_f','r_f-idle-neutral-03',b=300,bl=20,gr=G1); add('breathe','r_m-idle-breathe-03',b=300,bl=20,gr=(.3,.3))
    add('talk1','r_m-gestic-talk-neutral-01',b=420,bl=20,gr=(.2,.2)); add('talk2','r_m-gestic-talk-excited-01',b=420,bl=20,gr=(.2,.2)); add('talk_f','r_f-gestic-talk-neutral-01',b=420,bl=20,gr=(.2,.2)); add('talk_sad','r_m-gestic-talk-sad-01',b=420,bl=20,gr=(.2,.2))
    add('listen','r_m-gestic-listen-neutral-01',b=360,bl=20,gr=(.2,.2)); add('work','r_f-work-mid',b=420,bl=20,gr=(.8,.6)); add('angry','r_m-idle-angry-01',b=360,bl=20,gr=(.8,.8)); add('think','r_m-gestic-thoughtful-01',b=360,bl=20,gr=(.2,.2)); add('look','r_m-idle-look-around-03',bl=15,gr=G1); add('sit','r_m-sit-chair-idle-neutral-01',b=360,bl=20,gr=(.2,.2)); add('drink','r_m-drink-drinking',b=420,bl=20,gr=(.8,.2))
    add('walk','c_35_01',face='travel',mode='cycle',lo=24,hi=45,gr=G1); add('walk2','c_07_01',face='travel',mode='cycle',lo=24,hi=45,gr=(.3,.3)); add('jog','c_16_35',face='travel',mode='cycle',lo=14,hi=30,gr=G1); add('run','c_09_01',face='travel',mode='cycle',lo=14,hi=30,gr=G1); add('run2','c_35_17',face='travel',mode='cycle',lo=14,hi=30,gr=G1)
    add('zwalk','c_104_41',face='travel',mode='cycle',lo=25,hi=80,gr=(.4,.4)); add('zwalk2','c_120_22',face='travel',mode='cycle',lo=25,hi=80,gr=(.4,.4))
    for n,f,an in [('atk1','q_Warrior','Sword_Attack'),('atk2','q_Warrior','Sword_AttackFast'),('atk3','q_Wizard','Staff_Attack'),('cast1','q_Wizard','Spell1'),('cast2','q_Wizard','Spell2'),('hit','q_Wizard','RecieveHit'),('hit2','q_Wizard','RecieveHit_2'),('death','q_Wizard','Death'),('roll','q_Wizard','Roll'),('pickup','q_Wizard','PickUp'),('claw1','q_Monk','Attack'),('claw2','q_Monk','Attack2'),('stab','q_Rogue','Dagger_Attack')]:
        add(n,f,an,mode='once',face=None,gr=(1.,.4) if n[:4]!='claw' else (.4,.4),pct=4)
    add('cidle','q_Wizard','Idle_Attacking',face=None,bl=4,gr=G1); add('crun','q_Wizard','Run_Weapon',face=None,bl=2,gr=G1)
    add('chop','c_79_01',b=150,bl=10,gr=(1.,1.)); add('hammer','c_62_07',b=240,bl=10,gr=(1.,.5))
    save()
