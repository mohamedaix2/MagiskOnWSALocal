import json,sys,os
from phdl import files,get
from concurrent.futures import ThreadPoolExecutor as P
def one(k):
    try:
        f=files(k)
        for m,o in(('Diffuse','a'),('nor_gl','n'),('Rough','r'),('AO','o')):
            p=f'pht/{k}_{o}.jpg'
            if not os.path.exists(p) and m in f: open(p,'wb').write(get(f[m]['1k']['jpg']['url']))
        return k
    except Exception as e: return k+' ERR '+str(e)
print([r for r in P(10).map(one,sys.argv[1:]) if 'ERR' in r])
