from cardlib import *
from scipy.cluster.vq import kmeans2
s=reset(); g=GL('tree_small_02'); R=np.random.default_rng(7); pr={m:(P,U,I) for nd,m,P,U,I in g.prims()}
P,U,I=pr['tree_small_02_leaves']; C=P[I].mean(1); C=np.stack([C[:,0],-C[:,2],C[:,1]],1); sub=C[R.choice(len(C),30000,False)]; K=64; cen,lab=kmeans2(sub.astype(float),K,minit='++',seed=3,iter=30)
from scipy.spatial import cKDTree
L=cKDTree(cen).query(C)[1]; cnt=np.bincount(L,minlength=K); rad=np.array([np.percentile(np.linalg.norm(C[L==k]-cen[k],axis=1),92) if cnt[k] else 0 for k in range(K)]); print('rad',rad.mean(),rad.max(),cnt.min())
np.savez('cards/tree1_cl.npz',cen=cen,rad=rad,cnt=cnt)
# 4 touffes rendues
order=np.argsort(-cnt/np.maximum(rad,.1)); pick=[order[2],order[6],order[11],order[17]]; b=pr['tree_small_02_branches']; BC=b[0][b[2]].mean(1); BC=np.stack([BC[:,0],-BC[:,2],BC[:,1]],1)
for i,k in enumerate(pick):
    s=reset(); lm=emat('l',W+'cards/tree_small_02_leaves_diff.png',W+'cards/tree_small_02_leaves_alpha.png',ao=.8,dist=.18); bm=emat('b',W+'cards/tree_small_02_branch_diff.png',None,ao=.6)
    d=np.linalg.norm(C-cen[k],axis=1); sel=d<rad[k]*(1.02+.12*np.sin(np.arctan2((C-cen[k])[:,2],(C-cen[k])[:,0])*5+i)); mesh('l',P,U,I[sel],lm); q=np.linalg.norm(BC-cen[k],axis=1)<rad[k]*.9; 
    if q.any(): mesh('b',*b[:2],b[2][q],bm)
    r=rad[k]*1.12; v=[(0,-1,.25),(1,0,.3),(-.7,.7,.2),(.6,.8,.4)][i]; ortho(s,cen[k],v,2*r,2*r,512,W+f'cards/leaf_{i}.png',16); bleed(W+f'cards/leaf_{i}.png')
from PIL import Image
A=Image.new('RGBA',(1024,1024))
for i in range(4): A.paste(Image.open(W+f'cards/leaf_{i}.png'),((i%2)*512,(i//2)*512))
A.save(W+'cards/leaf_atlas.png')
