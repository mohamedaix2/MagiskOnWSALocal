import json,urllib.request,os,sys
from concurrent.futures import ThreadPoolExecutor as P
H={'User-Agent':'Mozilla/5.0 asset-fetch'}
def get(u): return urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=90).read()
def files(k):
    p=f'ph/{k}.json'
    if not os.path.exists(p): open(p,'wb').write(get('https://api.polyhaven.com/files/'+k))
    return json.load(open(p))
def model(k,res='1k'):
    try:
        f=files(k); g=f['gltf'][res]['gltf']; d=f'ph/{k}'; os.makedirs(d,exist_ok=True); J=[(g['url'],d+'/m.gltf',g['size'])]+[(v['url'],d+'/'+n,v['size']) for n,v in g.get('include',{}).items()]
        for u,p,sz in J:
            os.makedirs(os.path.dirname(p),exist_ok=True)
            if not (os.path.exists(p) and os.path.getsize(p)==sz): open(p,'wb').write(get(u))
        return k,sum(j[2] for j in J)//1000
    except Exception as e: return k,'ERR '+str(e)[:80]
if __name__=='__main__':
    a=sys.argv[1:]
    if a[0]=='maps':
        for k in a[1:]:
            f=files(k); print(k,{m:(f[m].get('1k') or {}).keys().__len__() for m in f if isinstance(f[m],dict) and '1k' in f[m]}, (f['gltf']['1k']['gltf'].get('include') or {}).keys().__len__(), sum(v['size'] for v in f['gltf']['1k']['gltf']['include'].values())//1000000,'MB')
    else:
        for r in P(8).map(model,a): print(*r,end='; ')
        print()
