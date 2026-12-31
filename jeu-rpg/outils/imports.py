# réglages d'import des textures 3D pour mobile : compression GPU, mipmaps, tailles
import glob,re,os
from PIL import Image
B=('statue','castledoor','irongate','mrock','cliff','rock0','boulder','nboulder','log','stump','roots','table','bench','barrel','chest','watch')
n=0; px=0
for d in('tex','veg','chars','crea','props'):
    for f in glob.glob(f'/root/w/game/{d}/*.import'):
        s=open(f).read()
        if 'importer="texture"' not in s: continue
        b=os.path.basename(f)[:-7]; nm=bool(re.search(r'(_n\.|_nor_|_nor\.|wolfn|goln|fmonn|_gl_)',b)); im=Image.open(f[:-7]); lim=0
        if d=='chars' and not b.startswith('hero') and not re.search('skin(_n)?\\.',b): lim=512
        if d=='chars' and re.search('eyes|brows|lash',b): lim=256
        if d=='props' and (nm or '_arm' in b or '_rough' in b or '_ao' in b) and not b.startswith(('statue','castledoor','mrock','cliff')): lim=512
        if d=='props' and not b.startswith(B): lim=512
        if b.startswith('mrock') or (d=='props' and '_rough' in b) or (d=='tex' and re.match('(metal|door|clay|slate|cloth|branch|plaster|fort_plaster|damaged)_n',b)): lim=512
        P={'compress/mode':'2','compress/high_quality':'false','compress/normal_map':'1' if nm else '2','mipmaps/generate':'true','process/size_limit':str(lim),'detect_3d/compress_to':'0','roughness/mode':'0' if not nm else '1'}
        P['roughness/mode']='1'
        t=s
        for k,v in P.items(): t=re.sub(rf'^{re.escape(k)}=.*$',f'{k}={v}',t,flags=re.M)
        if t!=s: open(f,'w').write(t); n+=1
        w,h=im.size; m=max(w,h); q=1 if not lim or m<=lim else lim/m; px+=w*h*q*q*(1.33 if nm or im.mode in('RGBA','LA') else .67)
print('modifiés',n,' mémoire GPU estimée Mo',round(px/1e6))
