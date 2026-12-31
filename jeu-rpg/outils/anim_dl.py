import json,urllib.request,os,sys
from concurrent.futures import ThreadPoolExecutor as P
cm=[json.loads(x) for x in open('cmu_meta.jsonl')]; rb=[json.loads(x) for x in open('rb_meta.jsonl')]
def g(pfx): return next(x for x in cm if x['id'].startswith(pfx+'-'))
W=['02_05','02_07','02_08','104_41','120_22','104_02','120_03','111_33','144_07','144_20','79_01','62_07','132_42','77_23','16_36','90_33','55_17']
for k in cm:
    t=k['id']
    if any(q in t for q in ('-run','-walk','jog')) and k['seconds']<6 and k.get('retarget_ok') and k['subject'] in (2,7,8,9,16,35,38,39): print(t,k['seconds'],end='; ')
print()
J=[('https://huggingface.co/datasets/codepawl/cmu-mocap-glb/resolve/main/'+g(w)['files']['skeleton'],'anim/c_'+w+'.glb') for w in W+['07_01','09_01','35_01','35_17','16_35','02_03','02_01','08_01','39_01']]
R='m-idle-neutral-03 m-idle-breathe-03 f-idle-neutral-03 f-idle-breathe-03 m-gestic-talk-neutral-01 m-gestic-talk-excited-01 f-gestic-talk-neutral-01 f-gestic-talk-relaxed-01 m-gestic-listen-neutral-01 f-work-mid m-idle-angry-01 m-gestic-thoughtful-01 m-idle-look-around-03 m-sit-chair-idle-neutral-01 m-drink-drinking m-crouch-idle f-crouch-gestic m-gestic-talk-sad-01'.split()
J+=[('https://huggingface.co/datasets/codepawl/rocketbox-motions-glb/resolve/main/engine/%s/%s.glb'%(r,r),'anim/r_'+r+'.glb') for r in R]
J+=[('https://huggingface.co/datasets/codepawl/quaternius-glb/resolve/main/engine/rpgcharacters__%s/rpgcharacters__%s.glb'%(q,q),'anim/q_'+q+'.glb') for q in ('Wizard','Warrior','Cleric','Monk','Rogue')]
J+=[('https://huggingface.co/datasets/codepawl/quaternius-glb/resolve/main/engine/animatedzombie__Zombie/animatedzombie__Zombie.glb','anim/q_Zombie.glb')]
def d(j):
    if not os.path.exists(j[1]):
        try: open(j[1],'wb').write(urllib.request.urlopen(j[0],timeout=60).read())
        except Exception as e: return j[1]+' '+str(e)
print([x for x in P(10).map(d,J) if x]); print(len(os.listdir('anim')))
