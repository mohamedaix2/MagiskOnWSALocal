import sys
from PIL import Image,ImageDraw
out=sys.argv[1]; cols=int(sys.argv[2]); h=int(sys.argv[3]); fs=sys.argv[4:]
ims=[Image.open(f).convert('RGB') for f in fs]; ims=[i.resize((int(i.width*h/i.height),h)) for i in ims]; w=max(i.width for i in ims)
rows=(len(ims)+cols-1)//cols; S=Image.new('RGB',(w*cols,h*rows)); d=ImageDraw.Draw(S)
for k,i in enumerate(ims): S.paste(i,((k%cols)*w,(k//cols)*h)); d.text(((k%cols)*w+4,(k//cols)*h+4),fs[k].split('/')[-1],fill='yellow')
S.save(out)
