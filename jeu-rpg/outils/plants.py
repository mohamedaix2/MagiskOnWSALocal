from cardlib import *
import sys
# rendus orthographiques des plantes -> cartes alpha
L=[('grass_medium_01','grass_medium_01_mid_a',''),('grass_medium_01','grass_medium_01_mid_c',''),('grass_medium_01','grass_medium_01_tall_a',''),('grass_medium_01','grass_medium_01_large_a',''),('grass_medium_02','grass_medium_02_d',''),('fern_02','fern_02_b',''),('fern_02','fern_02_c',''),('celandine_01','celandine_01_c',''),('dandelion_01','dandelion_01_c',''),('nettle_plant','nettle_plant_tall_a',''),('weed_plant_02','weed_plant_02_a',''),('shrub_01','shrub_01_a',''),('shrub_02','shrub_02_c',''),('shrub_03','shrub_03_a',''),('shrub_04','shrub_04',''),('fir_sapling','fir_sapling_a',''),('fir_sapling','fir_sapling_b',''),('fir_sapling','fir_sapling_c',''),('pine_sapling_small','pine_sapling_small_a','')]
i0,i1=int(sys.argv[1]),int(sys.argv[2])
for k,n,_ in L[i0:i1]:
    s=reset(); g=GL(k); lo=np.full(3,9.);hi=np.full(3,-9.)
    for nd,m,P,U,I in g.prims(n):
        im=[x['uri'] for x in g.j['images'] if '_diff' in x['uri']]; key='twig' if 'twig' in m else 'branch' if 'branch' in m else 'bark' if 'bark' in m else None
        d=next((x for x in im if key and key in x),im[0]); al=[f for f in os.listdir(W+'cards') if f.startswith(k) and 'lpha' in f] if key in(None,'twig') else []
        mesh(m,P,U,I,emat(m,f'{W}ph/{k}/{d}',W+'cards/'+al[0] if al else None,ao=.75,dist=.12)); u=P[np.unique(I)]; lo=np.minimum(lo,u.min(0)); hi=np.maximum(hi,u.max(0))
    w=max(-lo[0],hi[0])*2.04; h=(hi[1])*1.03; print(n,'w',round(w,3),'h',round(h,3),'y0',round(lo[1],3)); ortho(s,(0,0,h/2),(0,-1,.12),w,h,512,f'{W}cards/p_{n}.png',16); bleed(f'{W}cards/p_{n}.png')
