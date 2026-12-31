from PIL import Image,ImageDraw,ImageFilter; import math,numpy as np
S=1024
def grad(a,b,c,d):
    y,x=np.mgrid[0:S,0:S]/S; r=np.hypot(x-.5,y-.5); t=np.clip((x-.5)*60+.5,0,1)[...,None]
    L=np.array(a)*(1-y[...,None])+np.array(b)*y[...,None]; R=np.array(c)*(1-y[...,None])+np.array(d)*y[...,None]
    n=np.asarray(Image.fromarray((np.random.default_rng(3).random((9,9))*255).astype('uint8')).resize((S,S),Image.BICUBIC),float)[...,None]/255
    return Image.fromarray(np.clip((L*(1-t)+R*t)*(.78+.45*n)*(1.12-.75*r[...,None]),0,255).astype('uint8'))
bg=grad((250,186,96),(168,84,34),(74,58,140),(22,16,46))
def fg(mono=False):
    k=S*.31; C=S/2; m=Image.new('L',(S,S),0); d=ImageDraw.Draw(m); P=lambda a,r:(C+math.cos(a)*r,C+math.sin(a)*r)
    d.ellipse([C-k,C-k,C+k,C+k],outline=255,width=int(S*.030)); d.ellipse([C-k*.86,C-k*.86,C+k*.86,C+k*.86],outline=150,width=int(S*.006))
    for i in range(12): a=i*math.pi/6; d.line([P(a,k*.80),P(a,k*(.62 if i%3==0 else .71))],fill=255,width=int(S*(.020 if i%3==0 else .011)))
    d.line([P(-math.pi/2,-k*.16),P(-math.pi/2,k*.60)],fill=255,width=int(S*.024)); d.line([P(-.35,-k*.12),P(-.35,k*.42)],fill=255,width=int(S*.030)); d.ellipse([C-S*.03,C-S*.03,C+S*.03,C+S*.03],fill=255)
    d.rounded_rectangle([C-S*.032,C-k-S*.072,C+S*.032,C-k+S*.004],S*.012,fill=255); d.ellipse([C-S*.055,C-k-S*.15,C+S*.055,C-k-S*.05],outline=255,width=int(S*.016))
    if mono: o=Image.new('RGBA',(S,S),(255,255,255,0)); o.putalpha(m); return o
    A=np.asarray(m,float)/255; g=np.asarray(m.filter(ImageFilter.GaussianBlur(26)),float)/255; sh=np.asarray(m.filter(ImageFilter.GaussianBlur(9)),float)/255; y,x=np.mgrid[0:S,0:S]; t=np.clip((x-C)/40+.5,0,1)[...,None]
    c1=np.array((255,244,214.)); c2=np.array((206,226,255.)); col=c1*(1-t)+c2*t; dk=np.array((30,14,10.)); al=np.clip(A+sh*.55*(1-A)+g*.25,0,1); img=dk*(1-A[...,None])+col*A[...,None]
    disc=np.clip((k*.985-np.hypot(x-C,y-C))/3,0,1)*.34; al2=np.maximum(al,disc); return Image.fromarray(np.dstack([img,al2*255]).astype('uint8'),'RGBA')
f=fg(); O='/root/w/game/ui/'
bg.resize((432,432),Image.LANCZOS).save(O+'icon_bg.png'); f.resize((432,432),Image.LANCZOS).save(O+'icon_fg.png'); fg(True).resize((432,432),Image.LANCZOS).save(O+'icon_mono.png')
full=bg.convert('RGBA'); full.alpha_composite(f); c=int(S*.13); full=full.crop((c,c,S-c,S-c)).resize((512,512),Image.LANCZOS); M=Image.new('L',(1024,1024),0); ImageDraw.Draw(M).rounded_rectangle([0,0,1023,1023],230,fill=255); full.putalpha(M.resize((512,512),Image.LANCZOS)); full.save(O+'icon.png'); full.resize((192,192),Image.LANCZOS).save(O+'icon192.png')
