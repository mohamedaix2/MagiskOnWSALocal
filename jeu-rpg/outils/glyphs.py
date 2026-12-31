from PIL import Image,ImageDraw,ImageFilter,ImageChops; import math,random,numpy as np
S=768; O='/root/w/game/ui/'; C=S/2
def P(a,r,cx=C,cy=C): return (cx+math.cos(a)*r,cy+math.sin(a)*r)
def new(): return Image.new('L',(S,S),0)
def glow(m,col,bg,name,core=(255,255,255),disc=True):
    A=np.asarray(m).astype(float)/255; g1=np.asarray(m.filter(ImageFilter.GaussianBlur(14))).astype(float)/255; g2=np.asarray(m.filter(ImageFilter.GaussianBlur(50))).astype(float)/255; col=np.array(col,float); bg=np.array(bg,float); core=np.array(core,float)
    y,x=np.mgrid[0:S,0:S]; r=np.hypot(x-C,y-C)/C; B=np.clip(1.15-r,0,1)[...,None]
    r2=random.Random(3); n=np.asarray(Image.fromarray((np.random.default_rng(4).random((14,14))*255).astype(np.uint8)).resize((S,S),Image.BICUBIC)).astype(float)/255
    img=bg*(.35+.9*B)*(.75+.5*n[...,None])+col*g2[...,None]*.9+col*g1[...,None]*.9; edge=np.clip((np.asarray(m.filter(ImageFilter.GaussianBlur(9))).astype(float)/255-.35)*1.7,0,1)[...,None]; ink=col*(1-edge)+core*edge; img=img*(1-A[...,None])+ink*A[...,None]
    al=np.clip((1-r)*60,0,1)*255 if disc else np.maximum(A,np.clip(g1*.8,0,1))*255
    Image.fromarray(np.dstack([np.clip(img,0,255),al]).astype(np.uint8),'RGBA').resize((192,192),Image.LANCZOS).save(O+name+'.png')
def poly(d,pts,**k): d.polygon(pts,fill=255,**k)
def flame(d,cx,cy,s,v=255):
    L=[]; 
    for i in range(61):
        t=i/60*2*math.pi; r=s*(1-.0*math.cos(t)); x=math.sin(t)*r*.62*(1+.12*math.sin(3*t)); y=math.cos(t)*r; 
        if y<0: y*=1.45; x*=max(.0,(1+y/(1.5*s)))**.7
        x+=math.sin(y/s*3.2)*s*.12; L.append((cx+x,cy+y*.8))
    d.polygon(L,fill=v)
def spell():
    m=new(); d=ImageDraw.Draw(m); flame(d,C,C+70,235); 
    for dx,sc in((-150,.42),(150,.36)): flame(d,C+dx,C+150,235*sc)
    flame(d,C+4,C+130,120,0); flame(d,C+4,C+160,66); glow(m,(255,120,30),(70,16,6),'s_trait',(255,236,170))
    m=new(); d=ImageDraw.Draw(m)
    for i in range(6):
        a=i*math.pi/3; d.line([(C,C),P(a,280)],fill=255,width=26)
        for r,l in((110,70),(180,82),(240,50)):
            for s in(-1,1): b=P(a,r); d.line([b,(b[0]+math.cos(a+s*.95)*l,b[1]+math.sin(a+s*.95)*l)],fill=255,width=20)
    d.ellipse([C-34,C-34,C+34,C+34],fill=255); d.ellipse([C-318,C-318,C+318,C+318],outline=150,width=10); glow(m,(90,190,255),(8,26,62),'s_nova',(235,250,255))
    m=new(); d=ImageDraw.Draw(m); poly(d,[(430,70),(230,410),(365,410),(300,700),(560,320),(415,320),(520,70)])
    for a,b in(((230,410),(120,500)),((560,320),(660,250)),((300,700),(400,640))): d.line([a,((a[0]+b[0])/2+30,(a[1]+b[1])/2-20),b],fill=230,width=14)
    glow(m,(170,140,255),(28,16,66),'s_eclair',(255,250,255))
    m=new(); d=ImageDraw.Draw(m); poly(d,[(640,120),(560,330),(260,640),(130,640),(130,510),(430,210)]); 
    d.line([(640,120),(195,575)],fill=70,width=12); [d.line([(x,y),(x-70,y+10)],fill=255,width=12) for x,y in((250,250),(180,330),(330,170))]; [d.line([(x,y),(x-10,y+75)],fill=255,width=12) for x,y in((500,520),(590,440),(420,600))]; glow(m,(110,215,255),(8,30,56),'s_lance',(240,252,255))
    m=new(); d=ImageDraw.Draw(m); 
    for i in range(7): t=i/6-.5; d.polygon([(250+t*150,520+t*150),(290+t*190,560+t*190-0),(700-abs(t)*180+t*60,70+abs(t)*180+t*60)],fill=150)
    d.ellipse([130,360,410,640],fill=255); [d.ellipse([x-r,y-r,x+r,y+r],fill=90) for x,y,r in((230,470,34),(310,540,26),(300,440,18))]; glow(m,(255,110,20),(60,12,8),'s_meteore',(255,225,150))
    m=new(); d=ImageDraw.Draw(m); d.ellipse([C-250,C-250,C+250,C+250],outline=255,width=26); [d.line([P(i*math.pi/6,205),P(i*math.pi/6,168 if i%3 else 140)],fill=255,width=16 if i%3 else 24) for i in range(12)]; d.line([(C,C),P(-2.2,120)],fill=255,width=26); d.line([(C,C),P(-.75,170)],fill=255,width=18); d.ellipse([C-22,C-22,C+22,C+22],fill=255); [d.arc([C-r,C-r,C+r,C+r],200,340,fill=170,width=10) for r in(290,325)]; glow(m,(255,190,80),(56,34,8),'s_ralentir',(255,246,215))
    m=new(); d=ImageDraw.Draw(m); d.arc([C-230,C-230,C+230,C+230],-60,235,fill=255,width=44); a=math.radians(-60); q=P(a,230); poly(d,[(q[0]-120,q[1]-10),(q[0]+50,q[1]-110),(q[0]+60,q[1]+90)]); poly(d,[(C-100,C),(C-0,C-80),(C,C+80)]); poly(d,[(C+5,C),(C+105,C-80),(C+105,C+80)]); glow(m,(255,205,90),(52,36,10),'s_rembobiner',(255,248,220))
    m=new(); d=ImageDraw.Draw(m); d.ellipse([C-265,C-265,C+265,C+265],outline=255,width=16); d.arc([C-215,C-215,C+215,C+215],195,250,fill=230,width=26); poly(d,[(C-95,C-150),(C+95,C-150),(C+12,C),(C+95,C+150),(C-95,C+150),(C-12,C)]); d.line([(C-125,C-160),(C+125,C-160)],fill=255,width=26); d.line([(C-125,C+160),(C+125,C+160)],fill=255,width=26); [d.ellipse([x-10,y-10,x+10,y+10],fill=220) for x,y in((200,390),(560,330),(590,440),(230,500))]; glow(m,(255,175,90),(46,26,40),'s_stase',(255,244,214))
def act():
    W=(255,236,196); G=(255,205,120); Z=(20,16,26)
    m=new(); d=ImageDraw.Draw(m); d.line([(170,640),(560,210)],fill=255,width=38); d.ellipse([500,90,680,270],outline=255,width=30); poly(d,[(590,130),(625,180),(590,230),(555,180)]); [d.arc([C-r,C-r,C+r,C+r],100,200,fill=200,width=18) for r in(250,310)]; glow(m,G,Z,'a_attaque',W,False)
    m=new(); d=ImageDraw.Draw(m); d.arc([170,170,600,600],150,420,fill=255,width=46); q=P(math.radians(60),215,385,385); poly(d,[(q[0]-120,q[1]+30),(q[0]+60,q[1]+90),(q[0]+40,q[1]-90)]); [d.line([(90,y),(230,y)],fill=210,width=24) for y in(300,390,480)]; glow(m,G,Z,'a_esquive',W,False)
    m=new(); d=ImageDraw.Draw(m); [d.line([(180,y+150),(C,y),(588,y+150)],fill=255,width=52,joint='curve') for y in(190,340)]; d.line([(230,650),(540,650)],fill=200,width=26); glow(m,G,Z,'a_saut',W,False)
    m=new(); d=ImageDraw.Draw(m); d.ellipse([C-200,C-200,C+200,C+200],outline=255,width=34); [d.line([P(i*math.pi/2,120),P(i*math.pi/2,300)],fill=255,width=34) for i in range(4)]; d.ellipse([C-28,C-28,C+28,C+28],fill=255); glow(m,G,Z,'a_cible',W,False)
    m=new(); d=ImageDraw.Draw(m); [d.rounded_rectangle([170,y,598,y+54],26,fill=255) for y in(210,357,504)]; glow(m,G,Z,'a_menu',W,False)
    m=new(); d=ImageDraw.Draw(m); d.ellipse([C-290,C-290,C+290,C+290],outline=255,width=20); d.pieslice([C-240,C-240,C+240,C+240],90,270,fill=235); d.pieslice([C-240,C-240,C+240,C+240],270,450,fill=60); [d.line([P(i*math.pi/6,285),P(i*math.pi/6,250)],fill=255,width=16) for i in range(12)]; d.line([(C,C),(C,C-190)],fill=0,width=26); d.line([(C,C),(C,C-190)],fill=255,width=14); poly(d,[(C+60,C-60),(C+150,C),(C+60,C+60)]); d.polygon([(C-60,C-60),(C-150,C),(C-60,C+60)],fill=10); glow(m,(255,200,110),(34,24,44),'a_epoque',W)
    m=new(); d=ImageDraw.Draw(m); d.rounded_rectangle([250,360,560,680],80,fill=255); [d.rounded_rectangle([x,y,x+66,480],33,fill=255) for x,y in((250,210),(334,130),(418,150),(500,220))]; d.line([(270,560),(170,430)],fill=255,width=66); Image.merge('RGBA',[Image.new('L',(S,S),255)]*3+[m]).resize((192,192),Image.LANCZOS).save(O+'a_main.png')
spell(); act()
