# Qinghe City by mix and match (DESIGN/28), no Buzz: the upper town and the harbour are put together from paintings we
# already have, the city's red-pillar walls are the village walls in other colours, small things are drawn in the same
# line style. Run from the repo root: python3 tools/building_parts/city.py [parts|grounds]
import sys, json, numpy as np
sys.path.insert(0,'tools/building_parts')
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from signs_gate import canvas, L, P, done, grain, INK
D='project/art/buildings/'; T='project/art/towns/'; RAW='art/raw/'; rng=np.random.default_rng(28)
def arr(im): return np.asarray(im.convert('RGB')).astype(np.float32)
def big(path): im=Image.open(path).convert('RGB'); return arr(im.resize((1920,round(im.height*1920/im.width)),Image.LANCZOS))
def hsv(a): return np.asarray(Image.fromarray(a[...,:3].clip(0,255).astype('uint8')).convert('HSV')).astype(int)
def rgb(h): return np.asarray(Image.fromarray(h.clip(0,255).astype('uint8'),'HSV').convert('RGB')).astype(np.float32)
def R(d,x0,y0,x1,y1,f,w=3): d.rectangle((x0*3,y0*3,x1*3,y1*3),fill=f,outline=INK if w else None,width=round(w*3))
def ell(d,x0,y0,x1,y1,f,w=3): d.ellipse((x0*3,y0*3,x1*3,y1*3),fill=f,outline=INK if w else None,width=int(w*3))
STONE=(176,172,164,255); STONE_L=(204,200,190,255); STONE_D=(142,138,134,255); WOOD=(120,74,44,255); WOOD_D=(88,54,36,255); WOOD_L=(160,106,66,255); RED=(178,52,40,255); GOLD=(222,176,88,255); CLOTH=(236,222,190,255)
# ------------------------------------------------------------------ parts
def red_walls():
    """The tiled houses' walls with vermilion wood: the walls of a hall. The shade under the eaves gets lighter."""
    m={}
    for n in ('bay_plain','bay_window','bay_door','bay_window2','bay_plain2','end_l','end_r'):
        a=np.asarray(Image.open(D+f'tile/{n}.png').convert('RGBA')).astype(np.float32); h=hsv(a); wood=(h[...,0]<26)&(h[...,1]>62)&(h[...,2]>27)&(h[...,2]<150); k=nd.gaussian_filter(wood.astype(np.float32),.6)[...,None]
        q=h.copy(); q[...,0]=5; q[...,1]=np.clip(h[...,1]*1.1+40,150,196); q[...,2]=np.interp(h[...,2],[26,34,60,115,150],[40,100,122,184,210]); a[...,:3]=a[...,:3]*(1-k)+rgb(q)*k; m[n]=a
    return m
def stairs(w=236,h=124,n=8):
    im,d=canvas(w,h)
    for i in range(n):   # wider towards the viewer
        t0,t1=i/n,(i+1)/n; x0,x1=30-14*t0,30-14*t1; y0,y1=2+(h-6)*t0,2+(h-6)*t1; ym=y0+(y1-y0)*.52
        P(d,[(x0,y0),(w-x0,y0),(w-x1,ym),(x1,ym)],STONE_L,0); P(d,[(x1,ym),(w-x1,ym),(w-x1,y1),(x1,y1)],STONE_D,0); L(d,[(x1,ym),(w-x1,ym)],(120,114,108,255),1); L(d,[(x1,y1),(w-x1,y1)],INK,1.4)
    for s in (0,1):
        X=lambda x:w-x if s else x
        P(d,[(X(30),0),(X(16),h-4),(X(1),h-4),(X(12),0)],STONE,2.6); P(d,[(X(12),0),(X(30),0),(X(32),-1),(X(10),-1)],STONE_L,2); L(d,[(X(24),4),(X(10),h-10)],(198,194,184,255),2)
    return done(im)
def platform(w=176,h=66):   # one bay of a stone base under a hall
    im,d=canvas(w,h); R(d,0,0,w,h,STONE,0); R(d,0,0,w,11,STONE_L,0); L(d,[(0,11),(w,11)],INK,2); L(d,[(0,1),(w,1)],INK,2.6); L(d,[(0,h-2),(w,h-2)],INK,3); L(d,[(0,38),(w,38)],(120,114,108,255),1.6)
    for x,y0,y1 in ((44,12,38),(130,12,38),(0,38,h-2),(88,38,h-2),(w-1,38,h-2)): L(d,[(x,y0),(x,y1)],(120,114,108,255),1.6)
    for _ in range(9): x=rng.uniform(4,w-24); y=rng.uniform(16,h-8); L(d,[(x,y),(x+rng.uniform(5,16),y)],(158,152,146,255),1.4)
    return done(im)
def stall(cloth,goods,w=230,h=190):
    im,d=canvas(w,h); G=h-3
    for x in (20,w-20): R(d,x-5,44,x+5,G,WOOD); L(d,[(x-1,48),(x-1,G-3)],WOOD_L,2)
    R(d,12,112,w-12,126,WOOD_L); R(d,18,126,w-18,G-10,WOOD); grain(im,(22,130,w-22,G-14),WOOD_D,10); L(d,[(w/2,126),(w/2,G-10)],INK,2)
    for i,(c,k) in enumerate(goods):
        x=34+i*(w-68)/(len(goods)-1)
        if k=='jar': ell(d,x-13,84,x+13,112,c); R(d,x-7,79,x+7,87,(90,60,44,255),2)
        elif k=='heap': [ell(d,x+a-8,b-8,x+a+8,b+8,c,2) for a,b in ((-12,105),(0,105),(12,105),(-6,95),(6,95),(0,86))]
        elif k=='roll': [ell(d,x+a-9,b-8,x+a+9,b+8,c2,2) for a,b,c2 in ((-10,104,c),(9,104,(208,170,96,255)),(0,91,(96,120,150,255)))]
    n=8; a0,a1=6,w-6
    for i in range(n):   # a striped awning with a scalloped edge
        c=cloth if i%2==0 else CLOTH; u0,u1=a0+(a1-a0)*i/n,a0+(a1-a0)*(i+1)/n; t0,t1=24+(w-48)*i/n,24+(w-48)*(i+1)/n
        P(d,[(t0,10),(t1,10),(u1,48),(u0,48)],c,0); d.pieslice((u0*3,(48-9)*3,u1*3,(48+13)*3),0,180,fill=c,outline=INK,width=6); L(d,[(t0,10),(u0,48)],INK,1.6)
    L(d,[(24,10),(w-24,10)],INK,4); L(d,[(w-24,10),(a1,48)],INK,2.6); L(d,[(24,10),(a0,48)],INK,2.6); return done(im)
def rack(w=150,h=176):   # blades for sale
    im,d=canvas(w,h); G=h-3
    for x in (16,w-16): R(d,x-5,54,x+5,G,WOOD)
    R(d,8,G-8,w-8,G,WOOD_D); R(d,10,84,w-10,94,WOOD_L); R(d,10,138,w-10,148,WOOD_L)
    for i,(x,k) in enumerate(((36,'spear'),(60,'sword'),(82,'saber'),(108,'spear2'))):
        if 'spear' in k: R(d,x-2.5,34,x+2.5,G-10,(148,96,58,255),2); P(d,[(x,2),(x+7,22),(x+3,36),(x-3,36),(x-7,22)],(206,212,218,255),2); P(d,[(x-5,36),(x+5,36),(x+9,52),(x,46),(x-9,52)],RED,2)
        elif k=='sword': P(d,[(x-5,60),(x+5,60),(x+5,146),(x,158),(x-5,146)],(212,218,224,255),2); L(d,[(x,62),(x,150)],(150,158,168,255),1.4); R(d,x-12,54,x+12,60,GOLD,2); R(d,x-3.5,32,x+3.5,54,(60,40,34,255),2)
        else: P(d,[(x-4,60),(x+5,60),(x+12,112),(x+9,152),(x-1,128),(x-5,92)],(212,218,224,255),2); R(d,x-9,54,x+9,60,GOLD,2); R(d,x-3.5,32,x+3.5,54,(120,40,34,255),2)
    return done(im)
def jars(w=150,h=100):   # big medicine jars with paper lids and a drying tray
    im,d=canvas(w,h); G=h-3
    for x,s,c in ((34,1.,(92,112,96,255)),(82,.82,(150,104,70,255)),(120,.66,(108,100,120,255))):
        W,Hh=30*s,70*s; P(d,[(x-W*.6,G-Hh),(x+W*.6,G-Hh),(x+W,G-Hh*.62),(x+W*.9,G-Hh*.2),(x+W*.55,G),(x-W*.55,G),(x-W*.9,G-Hh*.2),(x-W,G-Hh*.62)],c,2.6); L(d,[(x-W*.62,G-Hh*.72),(x-W*.7,G-Hh*.34)],tuple(min(255,int(v*1.35)) for v in c[:3])+(255,),4*s)
        P(d,[(x-W*.7,G-Hh-6*s),(x+W*.7,G-Hh-6*s),(x+W*.82,G-Hh+7*s),(x-W*.82,G-Hh+7*s)],(222,196,150,255),2.2); R(d,x-9*s,G-Hh*.6,x+9*s,G-Hh*.26,RED,1.6)
    return done(im)
def sacks(w=170,h=96):
    im,d=canvas(w,h); G=h-3
    for x,y,s in ((36,G,1.),(88,G,1.05),(136,G,.9),(62,G-38,.92),(110,G-38,.86)):
        c=(206,176,128,255); W,Hh=29*s,42*s; P(d,[(x-W*.8,y),(x-W,y-Hh*.45),(x-W*.55,y-Hh*.92),(x-W*.2,y-Hh),(x+W*.2,y-Hh),(x+W*.55,y-Hh*.92),(x+W,y-Hh*.45),(x+W*.8,y)],c,2.6); L(d,[(x-W*.55,y-Hh*.5),(x-W*.3,y-Hh*.16)],(178,146,100,255),2); L(d,[(x+W*.4,y-Hh*.7),(x+W*.55,y-Hh*.3)],(178,146,100,255),2); R(d,x-6*s,y-Hh-5*s,x+6*s,y-Hh+3*s,(150,104,66,255),2)
    return done(im)
def crane(w=330,h=420):   # a harbour crane: post, long arm, rope and a crate in the air
    im,d=canvas(w,h); G=h-3; P(d,[(74,G),(92,130),(112,130),(130,G)],WOOD); L(d,[(98,140),(92,G-6)],WOOD_L,3)
    for y in (G-60,G-130): R(d,80,y-5,126,y+5,WOOD_D,2.4)
    P(d,[(30,186),(26,172),(296,16),(302,30)],WOOD_L); L(d,[(36,180),(296,28)],(188,132,84,255),2); R(d,18,166,56,206,STONE); ell(d,90,118,114,142,GOLD); 
    L(d,[(297,26),(297,214)],(76,56,40,255),3); L(d,[(297,214),(268,244)],(76,56,40,255),2.4); L(d,[(297,214),(326,244)],(76,56,40,255),2.4); R(d,264,244,329,292,WOOD_L); L(d,[(266,268),(327,268)],INK,2); [L(d,[(x,246),(x,290)],INK,2) for x in (280,313)]
    R(d,56,G-14,148,G,STONE); return done(im)
def junk(sail,w=520,h=430):   # a river junk with batten sails, seen from the side
    im,d=canvas(w,h); Y=h-70; HULL=(134,84,50,255)
    for mx,top,sw,sh in ((330,22,104,250),(176,70,84,210)):
        R(d,mx-5,top-14,mx+5,Y+6,WOOD_D,2.4); p=[(mx-sw*.52,top+26),(mx+sw*.62,top),(mx+sw*.98,top+sh*.36),(mx+sw*.9,top+sh),(mx-sw*.62,top+sh*.96),(mx-sw*.7,top+sh*.5)]; P(d,p,sail); dk=tuple(int(v*.78) for v in sail[:3])+(255,)
        P(d,[p[5],(mx-sw*.36,top+sh*.5),(mx-sw*.3,top+sh*.97),p[4]],dk,0); P(d,[p[0],(mx-sw*.22,top+22),(mx-sw*.36,top+sh*.5),p[5]],dk,0)
        for i in range(1,6):
            t=i/6; l=(mx-sw*(.52+.18*min(1,t*2)-.08*max(0,t*2-1)),top+26+(sh*.96-26)*t); r=(mx+sw*(.62+.36*min(1,t/.36) if t<.36 else .98-.08*(t-.36)/.64),top+sh*t); L(d,[l,r],WOOD_D,3.4); L(d,[(l[0],l[1]-1),(r[0],r[1]-1)],WOOD_L,1)
        L(d,p+[p[0]],INK,3); P(d,[(mx,top-14),(mx+34,top-8),(mx,top)],RED,2)
    P(d,[(22,Y-44),(60,Y-36),(78,Y-4),(410,Y-4),(434,Y-58),(500,Y-66),(488,Y-10),(452,Y+44),(414,Y+62),(94,Y+62),(52,Y+34)],HULL); P(d,[(30,Y-8),(480,Y-14),(470,Y+6),(40,Y+10)],RED,2); P(d,[(60,Y+36),(454,Y+36),(414,Y+62),(94,Y+62)],WOOD_D,0)
    for y in (22,): L(d,[(48,Y+y),(464,Y+y)],WOOD_D,2)
    P(d,[(420,Y-56),(494,Y-64),(490,Y-92),(424,Y-88)],WOOD_L); P(d,[(410,Y-86),(504,Y-94),(494,Y-108),(424,Y-104)],(96,70,56,255)); [R(d,x,Y-80,x+14,Y-66,(250,214,130,255),2) for x in (434,460)]
    for x in (120,160,200,240,280,320,360): R(d,x,Y-24,x+5,Y-4,WOOD,1.6)
    L(d,[(98,Y-24),(400,Y-24)],INK,3); L(d,[(22,Y-44),(60,Y-36),(78,Y-4),(410,Y-4),(434,Y-58),(500,Y-66)],INK,3); return done(im)
def city_gate():   # a stone gate with a guard house on top, from the tiled house's own parts
    w,h=760,760; im,d=canvas(w,h); G=h-4; x0,x1=70,w-70; top=360
    P(d,[(x0+16,top),(x1-16,top),(x1,G),(x0,G)],STONE,0); rows=list(np.linspace(top+22,G,9))
    for i,(a,b) in enumerate(zip(rows[:-1],rows[1:])):
        L(d,[(x0,b),(x1,b)],(124,118,112,255),1.8); x=x0-(i%2)*36
        while x<x1:
            if x>x0: L(d,[(x,a),(x,b)],(124,118,112,255),1.8)
            if rng.random()<.32 and min(x1-14,x+68)>max(x0+14,x+3)+4: R(d,max(x0+14,x+3),a+3,min(x1-14,x+68),b-3,(lambda g:tuple(v+g for v in STONE[:3])+(255,))(int(rng.integers(-10,13))),0)
            x+=72
    for s_ in (0,1):   # nothing sticks out of the sloping sides
        q=[(0,0),(x0+16,top),(x0,G),(0,h)] if s_==0 else [(w,0),(x1-16,top),(x1,G),(w,h)]; d.polygon([(x*3,y*3) for x,y in q],fill=(0,0,0,0))
    for x in np.arange(x0+4,x1-20,58): R(d,x,top-24,x+38,top+4,STONE,2.6); L(d,[(x+3,top-20),(x+35,top-20)],STONE_L,3)
    R(d,x0+8,top,x1-8,top+22,STONE_L,2.6)
    cx=w/2; arch=[(cx-92,G)]+[(cx-92*np.cos(t),548-104*np.sin(t)) for t in np.linspace(0,np.pi,24)]+[(cx+92,G)]; ring=[(cx-116,G)]+[(cx-116*np.cos(t),548-130*np.sin(t)) for t in np.linspace(0,np.pi,24)]+[(cx+116,G)]
    P(d,ring,STONE_L,2.6); P(d,arch,(58,48,50,255),3)
    for t in np.linspace(.15,np.pi-.15,11): L(d,[(cx-92*np.cos(t),548-104*np.sin(t)),(cx-116*np.cos(t),548-130*np.sin(t))],(124,118,112,255),2)
    for s in (-1,1):   # the open leaves of the gate, with brass nails
        P(d,[(cx+s*90,G),(cx+s*90,540),(cx+s*56,494),(cx+s*56,G-10)],(140,48,38,255),2.6); [ell(d,cx+s*x-3,y-3,cx+s*x+3,y+3,GOLD,1) for x in (66,80) for y in range(560,740,34)]
    P(d,[(cx-54,G),(cx-54,G-30),(cx+54,G-30),(cx+54,G)],(188,180,164,255),0)
    for s in (-1,1): L(d,[(x0+16 if s<0 else x1-16,top),(x0 if s<0 else x1,G)],INK,3)
    R(d,cx-96,392,cx+96,440,(120,74,44,255)); R(d,cx-88,399,cx+88,433,(44,28,26,255),2)
    im=done(im); H=Image.new('RGBA',(1200,700)); M=json.load(open(D+'parts.json')); W=red_walls(); bays=['window','window2','door','window','window2']; X,Y=160,660
    def put(p,a,x): H.alpha_composite(p,(max(0,int(x-a[0])),max(0,int(Y-a[1]))))
    F=lambda n:Image.fromarray(W[n].clip(0,255).astype('uint8'))
    for i,b in enumerate(bays): put(F('bay_'+('window' if b=='door' else b)),M['tile']['bay_'+b]['anchor'],X+i*176)
    put(F('end_l'),M['tile']['end_l']['anchor'],X); put(F('end_r'),M['tile']['end_r']['anchor'],X+5*176)
    for i in range(5): n='roof_l' if i==0 else 'roof_r' if i==4 else f'roof_m{1+i%3}'; put(Image.open(D+f'tile/{n}.png').convert('RGBA'),M['tile'][n]['anchor'],X+i*176)
    H=H.crop(H.getbbox()); k=600/H.width; H=H.resize((600,int(H.height*k)),Image.LANCZOS); o=Image.new('RGBA',im.size); o.alpha_composite(H,(w//2-300,top-4-H.height+int(20*k))); o.alpha_composite(im); return o
def parts():
    M=json.load(open(D+'parts.json')); import os
    os.makedirs(D+'hall',exist_ok=True); M['hall']={}
    for n,a in red_walls().items(): Image.fromarray(a.clip(0,255).astype('uint8')).save(D+f'hall/{n}.png',optimize=True); M['hall'][n]=M['tile'][n]
    C={'platform':(platform(),(0,0)),'stairs':(stairs(),None),'stall_red':(stall(RED,[((196,120,60,255),'jar'),((222,120,50,255),'heap'),((120,150,90,255),'jar'),((206,196,120,255),'heap')]),None),
       'stall_blue':(stall((58,92,128,255),[((178,60,60,255),'roll'),((120,150,110,255),'roll'),((150,110,160,255),'roll')]),None),'rack':(rack(),None),'jars':(jars(),None),'sacks':(sacks(),None),'crane':(crane(),(102,416)),'gate':(city_gate(),(380,756))}
    os.makedirs(D+'city',exist_ok=True); M['city']={}
    for n,(im,a) in C.items(): im.save(D+f'city/{n}.png',optimize=True); M['city'][n]=dict(size=list(im.size),anchor=list(a or (im.width//2,im.height-4)))
    json.dump(M,open(D+'parts.json','w'),indent=1); print({k:list(v) for k,v in M.items() if k in('hall','city')})
# ------------------------------------------------------------------ grounds
def close(m,n): return nd.binary_closing(np.pad(m,n+2,mode='edge'),iterations=n)[n+2:-n-2,n+2:-n-2]
def wide(a,x0,x1):   # a clean stretch, mirrored until it fills the picture
    s=a[:,x0:x1]; o=s
    while o.shape[1]<1920: o=np.concatenate([o,s[:,::-1] if (o.shape[1]//s.shape[1])%2 else s],1)
    return o[:,:1920]
def rows(a,y0,y1,h): return arr(Image.fromarray(a[int(y0):int(y1)].clip(0,255).astype('uint8')).resize((a.shape[1],int(h)),Image.LANCZOS))
def over(a,im,x,y,haze=0.):
    q=np.asarray(im.convert('RGBA')).astype(np.float32); h,w=q.shape[:2]; X0,Y0=max(0,x),max(0,y); X1,Y1=min(1920,x+w),min(a.shape[0],y+h); q=q[Y0-y:Y1-y,X0-x:X1-x]; k=q[...,3:]/255; c=q[...,:3]*(1-haze)+np.array((190,214,216))*haze; a[Y0:Y1,X0:X1]=a[Y0:Y1,X0:X1]*(1-k)+c*k
def line(a,y,t=3,col=(70,64,62)): a[int(y):int(y)+t]=np.array(col)
def save(a,name): Image.fromarray(a.clip(0,255).astype('uint8')).save(T+name,quality=92)
def upper():
    s=big(RAW+'batch11c_qinghe_city/TOWN-qinghe-1_0.jpg'); m=arr(Image.open(T+'qinghe_city.jpg')); off=round(62*1920/1216); a=np.zeros((1080,1920,3),np.float32)
    top=s[off:off+508].copy(); h=hsv(top); g=(h[...,0]>36)&(h[...,0]<100)&(h[...,1]>58); g[230:480,:270]|=(h[230:480,:270,0]>90)&(h[230:480,:270,0]<128)&(h[230:480,:270,2]<96)&(h[230:480,:270,1]>50); g[:226]=0   # the garden trees blossom
    lab,_=nd.label(nd.binary_opening(np.pad(g,9,mode='edge'),np.ones((13,13)))[9:-9,9:-9]); keep=np.zeros(g.shape,bool)
    for x,y in ((120,330),(1500,360),(1800,330),(1720,420),(210,455)):
        l=lab[y-25:y+25,x-25:x+25]; l=l[l>0]
        if len(l): keep|=lab==np.bincount(l).argmax()
    keep[492:]=0; k=nd.gaussian_filter((close(nd.binary_dilation(keep,iterations=4)&nd.binary_dilation(g,iterations=1),3)).astype(np.float32),.9)[...,None]; v=h[...,2]/255.; t=np.clip((v-.22)/.5,0,1)[...,None]
    pink=np.array((132,72,96))*(1-t)+np.array((250,196,206))*t; top=top*(1-k)+pink*k; a[:508]=top
    a[505:648]=rows(wide(m,120,1400),528,668,143); line(a,503,4)
    w=wide(s,300,1036); y=round(405*1920/1216); a[648:762]=rows(w,y,round(500*1920/1216),114); line(a,646,4); a[762:]=m[762:]
    cap=rows(wide(m,120,1400),528,552,14); a[636:650]=cap*1.05; line(a,634,3); line(a,650,3)
    sh=np.linspace(.62,1,16)[:,None,None]; a[762:778]*=sh; line(a,760,3)
    over(a,stairs(),1110-118,642); 
    for _ in range(420):   # fallen petals
        x,y=int(rng.integers(0,1920)),int(rng.integers(515,1070)); r=int(rng.integers(1,4)); a[y:y+r,x:x+r+2]=a[y:y+r,x:x+r+2]*.25+np.array((246,186,200))*.75
    save(a,'qinghe_upper.jpg')
def harbour():
    s=big(RAW+'batch10c_willow_ferry/TOWN-willow-1_0.jpg'); m=arr(Image.open(T+'qinghe_city.jpg')); k=1920/1216; off=round(28*k); a=np.zeros((1080,1920,3),np.float32)
    lake=wide(s,round(300*k),round(785*k)); a[:492]=lake[off:off+492]
    b=s[round(240*k):round(322*k),round(124*k):round(288*k)]; h=hsv(b); water=(h[...,0]>112)&(h[...,0]<160)&(h[...,1]>70); bm=nd.binary_fill_holes(nd.binary_opening(~water,iterations=1)); lb,_=nd.label(bm); bm=lb==np.bincount(lb[lb>0]).argmax(); boat=Image.fromarray(np.dstack([b,nd.gaussian_filter(bm.astype(np.float32),.6)*255]).clip(0,255).astype('uint8'),'RGBA')
    def put(im,x,base,z,flip=False,haze=0.):
        im=im.resize((int(im.width*z),int(im.height*z)),Image.LANCZOS); im=im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im; ref=im.transpose(Image.FLIP_TOP_BOTTOM).resize((im.width,int(im.height*.22))); q=np.asarray(ref).astype(np.float32); q[...,:3]=q[...,:3]*.45+np.array((40,104,130))*.55; q[...,3]*=np.linspace(.5,0,q.shape[0])[:,None]
        over(a,Image.fromarray(q.astype('uint8'),'RGBA'),x,base-3); over(a,im,x,base-im.height,haze)
    j1,j2=junk((196,92,58,255)),junk((226,196,140,255))
    put(j2,560,368,.27,True,.28); put(boat,1180,366,.5,False,.2); put(j1,1500,392,.42,False,.12); put(boat,400,414,.95); put(j1,-60,506,.92,True); put(j2,1050,508,.8); put(boat,860,470,1.12,True)
    a[492:510]=rows(wide(m,120,1400),528,552,18)*1.04; a[510:675]=rows(wide(m,120,1400),524,668,165); line(a,490,4); line(a,508,3); a[675:]=m[675:]
    h=hsv(a); g=(h[...,0]>34)&(h[...,0]<110)&(h[...,1]>52); g[:505]=0; g=close(g,1); q=h.copy(); q[...,0]=22; q[...,1]=np.minimum(150,h[...,1]*.62+8); q[...,2]=np.minimum(255,h[...,2]*1.12+22); kk=nd.gaussian_filter(g.astype(np.float32),.8)[...,None]; a=a*(1-kk)+rgb(q)*kk    # trodden earth instead of lawn
    for x in range(70,1920,232):   # mooring posts
        im,d=canvas(30,46); R(d,7,8,23,44,WOOD); ell(d,5,2,25,14,WOOD_L,2.4); L(d,[(6,24),(24,27)],(216,196,150,255),4); over(a,done(im),x,468)
    save(a,'qinghe_harbour.jpg')
if __name__=='__main__':
    w=sys.argv[1] if len(sys.argv)>1 else 'all'
    if w in('all','parts'): parts()
    if w in('all','grounds'): upper(); harbour()
