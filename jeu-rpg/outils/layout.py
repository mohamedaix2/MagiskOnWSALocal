import json,math
D=math.radians; L=[]
def b(n,x,z,yaw,r,ruin=None): L.append(dict(n=n,x=x,z=z,yaw=D(yaw),r=r,ruin=ruin if ruin else n+'_r'))
b('tower',-10,72,0,8,'tower_ruin'); b('inn',-39,97,90,10); b('forge',18,90,-90,7); b('house_b',17,110,-104,7); b('house_c',-35,121,122,7); b('house_a',-15,131,176,6); b('house_b',5,130,196,7); b('house_a',36,86,-60,6); b('barn',-52,74,52,8); b('house_c',-32,70,28,7); b('house_a',13,66,-34,6); b('house_b',-56,122,96,7); b('house_a',33,124,-130,6); b('house_a',-34,144,160,6)
json.dump(L,open('/root/w/layout.json','w')); json.dump(L,open('/root/w/game/world/layout.json','w'))
