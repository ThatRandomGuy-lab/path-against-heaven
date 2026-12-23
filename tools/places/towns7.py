#!/usr/bin/env python3
"""DESIGN/41 §1 (L7): the grounds behind the clickable buildings of the three sects and Wanbao City. No Buzz: sky, hills, rock,
walls and water are drawn here in flat colours with a dark line; small things come from the building kit.
Usage: python3 tools/places/towns7.py [qingxu_sect xuanji_sect xuesha_sect wanbao_market wanbao_lantern wanbao_lower] [--out folder]"""
import sys, os, math, numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pictures import *
import pictures as pc
from PIL import Image, ImageDraw
from scipy import ndimage as nd
X=np.arange(W)
def hx(v): return '%02x%02x%02x'%tuple(int(max(0,min(255,q))) for q in v)
def shade(c,k): return hx(C(c)*k)
def curve(pts,rough=0,seed=1):
    """a line across the picture through some points, smooth between them; NaN outside"""
    xs,ys=zip(*pts); y=np.interp(X,xs,ys); y=nd.gaussian_filter1d(y,14)
    if rough: y=y+nd.gaussian_filter1d(np.random.default_rng(seed).normal(0,1,W),9)*rough*4
    return np.where((X>=xs[0])&(X<=xs[-1]),y,np.nan)
def fill(p,y0,y1,col,col2=None,tex=None):
    """between two lines: a colour, two colours from top to bottom, or a texture (H x W x 3)"""
    a=np.nan_to_num(y0,nan=9999.); b=np.nan_to_num(y1 if hasattr(y1,'__len__') else np.full(W,float(y1)),nan=-1.); yy=np.arange(H)[:,None]
    m=(np.clip(yy-a[None]+.5,0,1)*np.clip(b[None]-yy+.5,0,1))[...,None]
    if tex is not None: c=tex
    else:
        t=np.clip((yy-a[None])/np.maximum(b-a,1)[None],0,1)[...,None]; c=C(col)*(1-t)+C(col2 or col)*t
    p.a=p.a*(1-m)+c*m; p.lit*=(1-m[...,0])
def ink(p,y,w=3.4,col='181416',a=1.):
    ok=~np.isnan(y); xs=X[ok]; ys=y[ok]
    if len(xs): p.layer(lambda d:d.line([(int(x*K),int(v*K)) for x,v in zip(xs[::3],ys[::3])],fill=int(255*a),width=round(w*K),joint='curve'),col)
def bricks(col,bw=74,bh=26,seed=1,var=.09,line=.55,moss=None):
    """a wall of cut stone"""
    r=np.random.default_rng(seed); o=np.zeros((H,W,3),np.float32); base=C(col); y=0; j=0
    while y<H:
        x=-int(r.uniform(0,bw)); 
        while x<W:
            w=int(bw*r.uniform(.7,1.35)); c=base*(1+r.uniform(-var,var)); x0,x1=max(0,x),min(W,x+w); 
            if x1>x0: o[y:y+bh,x0:x1]=c; o[y:y+3,x0:x1]=c*1.13; o[y+bh-3:y+bh,x0:x1]=c*.84; o[y:y+bh,max(0,x):max(0,x)+2]=base*line
            x+=w
        o[y:y+2]=base*line; y+=bh; j+=1
    if moss is not None:
        f=nd.gaussian_filter(r.normal(0,1,(H,W)),(6,14)); f/=f.std(); k=nd.gaussian_filter((f>1.5).astype(np.float32),.8)[...,None]; o=o*(1-k)+C(moss)*k
    return o
def tiles(col,rows=((0,30),(30,36),(66,44),(110,54)),bw=150,seed=1,line=.62,vanish=960):
    """paving seen flat: rows get higher towards the front, joints lean away from the middle"""
    r=np.random.default_rng(seed); base=C(col); o=np.broadcast_to(base,(H,W,3)).copy(); return o,rows
def pave(p,y0,y1,col,seed=1,rows=5,line=.66,vanish=960,var=.045,alpha=1.):
    """a paved floor between two heights, drawn over what is there"""
    r=np.random.default_rng(seed); t=np.linspace(0,1,rows+1)**1.35; ys=[y0+(y1-y0)*q for q in t]; c=C(col)
    for i in range(rows):
        a,b=ys[i],ys[i+1]; k=1+.9*(a-y0)/max(1,y1-y0); w=130*k; x=vanish-w*14+(i%2)*w*.5
        while x<W+300:
            q=w*r.uniform(.92,1.08); f=lambda u,y:vanish+(u-vanish)*(1+.0012*(y-a)*(1.6))
            if x>-400: p.layer(lambda d:d.polygon([(f(x,a)*K,a*K),(f(x+q,a)*K,a*K),(f(x+q,b)*K,b*K),(f(x,b)*K,b*K)],fill=int(255*alpha)),hx(c*(1+r.uniform(-var,var)))); p.layer(lambda d:d.line([(f(x,a)*K,a*K),(f(x,b)*K,b*K)],fill=int(255*alpha),width=4),hx(c*line))
            x+=q
        p.layer(lambda d:d.line([(0,a*K),(W*K,a*K)],fill=int(255*alpha),width=4),hx(c*line))
def tufts(p,box,col,n,seed=1,h=13,line=None):
    """grass: groups of three blades"""
    r=np.random.default_rng(seed); x0,y0,x1,y1=box; q=[(r.uniform(x0,x1),y0+(y1-y0)*r.uniform(0,1)**.8,r.uniform(.6,1.3)) for _ in range(n)]
    def dr(d):
        for x,y,s in q:
            for a in (-6,0,6): d.polygon([((x+a*s-2.2*s)*K,y*K),((x+a*s+2.2*s)*K,y*K),((x+a*1.9*s)*K,(y-h*s*(1.25 if a==0 else 1))*K)],fill=255)
    p.layer(dr,col)
def spots(p,box,col,n,seed=1,rx=(16,60),flat=.24,a=.7):
    r=np.random.default_rng(seed); x0,y0,x1,y1=box; q=[(r.uniform(x0,x1),r.uniform(y0,y1),r.uniform(*rx)) for _ in range(n)]
    p.layer(lambda d:[d.ellipse(((x-w)*K,(y-w*flat)*K,(x+w)*K,(y+w*flat)*K),fill=int(255*a)) for x,y,w in q],col)
def way(p,pts,col,edge,w0,w1,seed=1):
    """a trodden path from far (w0 wide) to near (w1 wide)"""
    r=np.random.default_rng(seed); t=np.linspace(0,1,70); xs=nd.gaussian_filter1d(np.interp(t,np.linspace(0,1,len(pts)),[q[0] for q in pts]),4,mode='nearest'); ys=nd.gaussian_filter1d(np.interp(t,np.linspace(0,1,len(pts)),[q[1] for q in pts]),2.4,mode='nearest'); w=w0+(w1-w0)*(ys-ys.min())/max(1,np.ptp(ys)); n1,n2=(nd.gaussian_filter1d(r.normal(0,1,70),1.2)*w*.09 for _ in range(2))
    G=lambda g:[((x-v*.5-g+a)*K,y*K) for x,y,v,a in zip(xs,ys,w,n1)]+[((x+v*.5+g+b)*K,y*K) for x,y,v,b in zip(xs[::-1],ys[::-1],w[::-1],n2[::-1])]
    p.layer(lambda d:d.polygon(G(5),fill=255),edge); p.layer(lambda d:d.polygon(G(0),fill=255),col)
    for _ in range(26): i=int(r.integers(2,68)); x=xs[i]+r.uniform(-.34,.34)*w[i]; q=r.uniform(5,16); p.layer(lambda d:d.ellipse(((x-q)*K,(ys[i]-q*.28)*K,(x+q)*K,(ys[i]+q*.28)*K),fill=130),edge)
def steps(p,x,y0,y1,z,tint=(1,1,1)):
    im=arch('city/stairs'); im=im.resize((round(im.width*z),round(y1-y0)),Image.LANCZOS); p.put(im,x,y1,1.,lit=False,tint=tint)
def out(p,name,folder):
    a=(p.a+p.glow).clip(0,255); a=a+np.random.default_rng(1).normal(0,.6,a.shape); Image.fromarray(a.clip(0,255).astype('uint8')).save('%s/%s.jpg'%(folder,name),quality=91,optimize=True)
def at(p,x,y,rx,ry,col,k):   # light on the ground or in the air
    yy,xx=np.mgrid[0:H,0:W]; p.glow+=np.exp(-(((xx-x)/rx)**2+((yy-y)/ry)**2))[...,None]*C(col)*k
# ================================================================ the places
def qingxu_sect(p):
    """old terraces on a green hill: every house has its own step, and the forest is taking the rest back"""
    p.sky('8fc6d2','f6f1d6',520); p.disc(640,170,44,'fff4cc',210); p.hills(330,170,4,'8db8bc','e0ebdf',True,6,470,.75); p.hills(390,120,6,'79aa9c','d3e4cf',True,9,480,.6); p.mist(360,60,'f6f8ec',.7,2)
    hill=curve([(-10,330),(240,262),(520,300),(800,236),(1120,262),(1420,216),(1700,250),(1930,300)],.7,3); fill(p,hill,H,'9fc277','86b06a'); ink(p,hill,2.6,'3f6246')
    many(p,pine,(40,120,214,300,1660,1745,1830,1905),318,.5,col='3f7a62'); many(p,pine,(560,618,1290,1350,1420),286,.34,col='4c8768')
    for i,(y,x0,x1) in enumerate(((322,470,820),(362,420,850),(408,380,880))):   # herb beds on the slope, held by low walls
        e=curve([(x0,y+8),((x0*2+x1)//3,y-4),((x0+2*x1)//3,y-5),(x1,y+8)],.2,i+20); fill(p,e,e+25,['b9cf7c','a4c46e','c6d488'][i]); fill(p,e+25,e+33,'a9a78c'); ink(p,e,2,'56794a'); ink(p,e+25,1.6,'5c6448'); ink(p,e+33,2.2,'4c5a40')
        for q in range(2):
            for x in range(x0+16+q*12,x1-10,24): v=e[x]+8+q*10; p.layer(lambda d:[d.polygon([((x+a-2)*K,(v+5)*K),((x+a+2)*K,(v+5)*K),((x+a*1.7)*K,(v-6)*K)],fill=255) for a in(-5,0,5)],'4f8648'); p.layer(lambda d:d.ellipse(((x-4)*K,(v-9)*K,(x+4)*K,(v-2)*K),fill=255),['e9e2f0','cfa6cc','f0d878','cfa6cc'][(i+x//70)%4])
    wall=bricks('a4a898',66,24,4,.1,.58,'86a35e'); wall2=bricks('989e8e',78,27,9,.1,.58,'7d9c58')
    # the upper step: main hall, library
    t1=curve([(430,520),(560,452),(760,420),(1100,410),(1560,420),(1930,404)],.35,11); fill(p,t1,t1+130,'a9c884','94b872'); ink(p,t1,3,'2f4a34'); e1=curve([(430,560),(620,516),(760,508),(1200,504),(1640,512),(1930,500)],.25,12); hh=62*np.clip((X-430)/170,0,1); fill(p,e1,e1+hh,None,None,wall); ink(p,e1,3.4); fill(p,e1-7,e1+7,'c6cab8'); ink(p,e1-7,2.4); ink(p,e1+7,2)
    b1=e1+hh; fill(p,b1,H,'98bd74','8bb269'); ink(p,b1,3)
    left=curve([(-10,566),(300,556),(445,560)],.3,15); fill(p,left,H,'98bd74','8bb269'); ink(p,left,2.4,'4f7048')
    # the middle step: Pill Hall, bell, tasks, store
    way(p,[(1040,740),(1000,690),(1030,630),(1040,566)],'d8c79a','a9946a',66,112,5); way(p,[(1020,676),(860,668),(700,694),(420,730)],'d8c79a','a9946a',26,36,8); way(p,[(1030,676),(1240,672),(1480,700),(1660,730)],'d8c79a','a9946a',26,36,9)
    e2=curve([(-10,728),(420,744),(900,736),(1400,748),(1930,734)],.25,14); fill(p,e2,e2+58,None,None,wall2); ink(p,e2,3.4); fill(p,e2-8,e2+8,'c0c6b4'); ink(p,e2-8,2.6); ink(p,e2+8,2); b2=e2+58; fill(p,b2,H,'a2c47c','86ad62'); ink(p,b2,3)
    way(p,[(1040,1090),(1052,960),(1030,860),(1040,796)],'d8c79a','a9946a',96,220,3); steps(p,1040,730,804,.66,(1.0,1.02,.94)); steps(p,1040,498,572,.52,(1.0,1.02,.94))
    for b,c,n,s in (((-10,606,930,724),'6f9c56',52,1),((1130,600,1930,724),'6f9c56',46,11),((-10,816,900,1070),'6a9850',86,2),((1190,816,1930,1070),'6a9850',70,12),((560,446,960,500),'7faa60',24,3),((1130,440,1930,500),'7faa60',40,13)): tufts(p,b,c,n,s)
    for b,c,n,s in (((-10,810,880,1070),'b8d490',16,5),((1220,810,1930,1070),'b8d490',14,15)): spots(p,b,c,n,s,(20,70),.16,.5)
    for i in range(4):   # the kitchen garden: a poor sect grows its own cabbages
        y=876+i*30; x0,x1=428-i*8,770-i*2; p.layer(lambda d:d.rounded_rectangle((x0*K,y*K,x1*K,(y+17)*K),18,fill=255),'8a6a4a'); p.layer(lambda d:d.rounded_rectangle((x0*K,y*K,x1*K,(y+6)*K),12,fill=255),'a5835c')
        for x in range(x0+20,x1-8,34): p.layer(lambda d:[d.ellipse(((x+a-7)*K,(y-9+abs(a)*.5)*K,(x+a+7)*K,(y+7)*K),fill=255) for a in(-7,0,7)],'4f8a4c'); p.layer(lambda d:d.ellipse(((x-6)*K,(y-8)*K,(x+6)*K,(y+3)*K),fill=255),'9ccf74')
    p.put(arch('village/well'),836,862,.4,lit=False)
    for x,y,z,k in ((1700,560,.5,3),(80,690,.55,5),(1880,1000,.6,4),(470,560,.45,1)): p.shadow(x,y,88*z); p.put(rock(200,130,'a7ab9c',k),x,y,z,lit=False)
    for x,y,z,k in ((40,560,.62,2),(1898,566,.7,3),(1826,520,.52,4),(470,690,.0,1)):
        if z: p.put(pine(420,'3f7a62',k),x,y,z,lit=False)
def outline(p,pts,w=3,col='181a24'): p.layer(lambda d:d.line([(a*K,b*K) for a,b in list(pts)+[pts[0],pts[1]]],fill=255,width=round(w*K),joint='curve'),col)
def shape(p,pts,col,mist=None,y0=0,y1=H): p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in pts],fill=255),col,mist,y0,y1)
RAIL=None
def rail(p,x0,x1,y,z=.15,tint=(1,1,1),tone=None):
    """a marble railing along an edge, whole panels only"""
    global RAIL
    if RAIL is None: RAIL=Image.open(A+'scene/obj_rail.png').convert('RGBA'); RAIL=RAIL.crop((14,0,1216-14,425))
    w=RAIL.width*z; n=max(1,round((x1-x0)/w)); k=(x1-x0)/(n*RAIL.width); im=RAIL.resize((max(1,round((x1-x0)/n)),round(RAIL.height*z)),Image.LANCZOS)
    for i in range(n): p.put(im,x0+(i+.5)*(x1-x0)/n,y,1.,lit=False,tint=tint)
def isle(p,x0,x1,y0,y1,depth,rock,top,seed,mist=None,foot=.45,green=None):
    """a flat rock over the clouds: a paved top from y0 (behind) to y1 (front edge), and a body that grows narrow below"""
    r=np.random.default_rng(seed); n=max(5,int((x1-x0)/90)); cx=(x0+x1)/2; half=(x1-x0)/2; yb=y1+depth
    edge=[(x0+(x1-x0)*i/n,y1+(0 if i in(0,n) else r.uniform(-3,5))) for i in range(n+1)]; low=[]
    for i in range(n+1): t=i/n; low.append((cx+(t-.5)*2*half*foot+r.uniform(-14,14),yb-abs(t-.5)*depth*.5+r.uniform(-20,20)))
    mid=[((a[0]*.62+b[0]*.38)+r.uniform(-10,10),a[1]*.6+b[1]*.4+r.uniform(-14,14)) for a,b in zip(edge,low)]
    shape(p,edge+low[::-1],rock,mist,y1+depth*.3,yb)
    for i in range(n):   # facets
        k=r.choice([.72,.86,1.0,1.1]) if i<n*.62 else r.choice([.6,.7,.8]); shape(p,[edge[i],edge[i+1],mid[i+1],mid[i]],shade(rock,min(1.12,k+.08)),mist,y1+depth*.3,yb); shape(p,[mid[i],mid[i+1],low[i+1],low[i]],shade(rock,k*.9),mist,y1+depth*.3,yb)
        p.layer(lambda d:d.line([(q[0]*K,q[1]*K) for q in (edge[i],mid[i],low[i])],fill=170,width=4),shade(rock,.45),mist,y1+depth*.3,yb)
    p.layer(lambda d:d.line([(a*K,b*K) for a,b in [edge[0]]+[mid[0],low[0]]],fill=255,width=6),shade(rock,.34),mist,y1+depth*.35,yb); p.layer(lambda d:d.line([(a*K,b*K) for a,b in [edge[-1],mid[-1],low[-1]]],fill=255,width=6),shade(rock,.34),mist,y1+depth*.35,yb)
    if green:
        for i in range(n):
            if r.random()<.62: x,y=edge[i]; w=r.uniform(24,60); shape(p,[(x-w*.2,y+2),(x+w,y+2),(x+w*.8,y+r.uniform(18,40)),(x+w*.45,y+14),(x+w*.2,y+r.uniform(22,50))],green)
    b0=x0+(y1-y0)*.55; b1=x1-(y1-y0)*.55; q=[(b0,y0),(b1,y0)]+edge[::-1]; shape(p,q,top)
    c=C(top); m=5
    for j in range(1,m): t=(j/m)**1.3; y=y0+(y1-y0)*t; xa=b0+(x0-b0)*t; xb=b1+(x1-b1)*t; p.layer(lambda d:d.line([(xa*K,y*K),(xb*K,y*K)],fill=255,width=3),hx(c*.82))
    for x in np.arange(b0+40,b1,84): f=(x-cx)/((b1-b0)/2); p.layer(lambda d:d.line([(x*K,y0*K),((cx+f*half)*K,y1*K)],fill=255,width=3),hx(c*.86))
    outline(p,q,3); return edge
def bridge(p,x0,x1,y,h,col='f2f6fa',under='9fb0c4',t=16):
    """an arched bridge of white stone"""
    u=np.linspace(0,1,40); a=[(x0+(x1-x0)*q,y-h*math.sin(q*math.pi)) for q in u]; b=[(x0+(x1-x0)*q,y+t-(h-2)*math.sin(q*math.pi)*.82) for q in u]
    shape(p,a+b[::-1],under); outline(p,a+b[::-1],2.6); hi=[(q[0],q[1]-12) for q in a]; shape(p,hi+a[::-1],col); outline(p,hi+a[::-1],2.2)
    for i in range(0,40,3): X0,Y0=hi[i]; p.layer(lambda d:d.rectangle(((X0-2.4)*K,(Y0-15)*K,(X0+2.4)*K,Y0*K),fill=255),hx(C(col)*.9))
    rl=[(q[0],q[1]-27) for q in a]; p.layer(lambda d:d.line([(a_*K,b_*K) for a_,b_ in rl],fill=255,width=10),hx(C('181a24'))); p.layer(lambda d:d.line([(a_*K,b_*K) for a_,b_ in rl],fill=255,width=5),col)
def fall(p,x,y0,y1,w,col='eaf6ff'):
    shape(p,[(x-w/2,y0),(x+w/2,y0),(x+w*.8,y1),(x-w*.8,y1)],col,'ffffff',y0,y1); p.layer(lambda d:[d.line([((x+o)*K,(y0+4)*K),((x+o*1.5)*K,(y1-20)*K)],fill=150,width=4) for o in(-w*.25,w*.1)],'9cc4e4')
def crane(p,x,y,s,col='ffffff'):
    pts=[(x-34*s,y-12*s),(x-14*s,y-9*s),(x,y),(x+15*s,y-11*s),(x+36*s,y-15*s),(x+14*s,y-3*s),(x+3*s,y+6*s),(x-3*s,y+6*s),(x-13*s,y-2*s)]; shape(p,pts,col); outline(p,pts,1.4,'44566e'); shape(p,[(x-4*s,y+3*s),(x+4*s,y+3*s),(x+1*s,y+17*s),(x-1*s,y+17*s)],col)
def xuanji_sect(p):
    """white halls on rocks above the clouds, held together by bridges; one peak calls the lightning down"""
    p.sky('3f8bd4','fdf2d8',640); p.disc(1240,150,46,'fffbe6',260); p.karst([(120,130,300),(300,90,240),(620,120,330),(1330,110,300),(1700,150,360),(1880,110,280)],560,'a4bdd2','eef2ee',7,'9cc4be'); p.mist(470,120,'ffffff',.9,3); p.karst([(520,100,210),(1210,90,190),(1860,150,260)],600,'86a4c0','e8f0f2',11,'7fb0a4'); p.mist(520,120,'ffffff',.95,6)
    for i,x in enumerate((560,1255)): p.house('x_rooms',x,[372,392][i],.13,lambda im:pc.roof((150,1.5,1.35))(pc.jade(im)) if False else pc.jade(im)) if False else None
    p.mist(600,150,'fafcff',.98,12); fill(p,np.full(W,640.),H,'f4f9ff','dbe9f6')
    for q,(x,y,s) in enumerate(((1330,250,.8),(1390,226,.62),(560,196,.7),(620,214,.56),(500,226,.5))): crane(p,x,y,s)
    # behind: the Thunder Terrace, the main hall, the library
    isle(p,196,470,470,528,250,'8fa2b8','eaf1f8',21,'f6faff',.4,'86b49a'); fall(p,452,524,690,13)
    isle(p,1330,1640,470,528,260,'8fa2b8','eaf1f8',22,'f6faff',.45,'86b49a')
    bridge(p,452,640,520,34); bridge(p,1178,1348,520,34)
    isle(p,610,1210,494,560,240,'96a9be','f4f8fc',23,'f6faff',.7,'86b49a'); p.mist(690,90,'ffffff',.9,31)
    # the middle rock: missions, treasures, craft
    isle(p,350,1910,668,764,210,'8c9fb6','eef4fa',24,'f4f9ff',.86,'7fae94'); steps(p,900,556,686,.7,(1.12,1.14,1.18)); rail(p,356,800,772,.12); rail(p,1130,1900,772,.12)
    fall(p,1080,768,960,18); fall(p,1118,768,960,10); p.mist(868,90,'ffffff',.92,33)
    # in front: gate, ring, cave
    bridge(p,470,650,952,30); bridge(p,1272,1440,952,30)
    isle(p,-60,500,900,992,200,'8497b0','f2f7fc',25,'eef5fd',.8,'7fae94'); isle(p,640,1284,900,992,200,'8497b0','f2f7fc',26,'eef5fd',.8,'7fae94'); isle(p,1424,1990,900,992,200,'8497b0','f2f7fc',27,'eef5fd',.8,'7fae94')
    for x,y,z,k in ((60,900,.5,2),(1396,700,.3,1),(1880,708,.42,3),(388,690,.32,4)): p.put(pine(420,'4c9486',k),x,y,z,lit=False)
    for x,y,z,k in ((1012,700,.36,3),(820,700,.3,5)): p.put(tree(330,'f4c8d8',k,'7a5a58'),x,y,z,lit=False)
    p.mist(1062,90,'ffffff',.95,35)
    p.mist(118,40,'5a6484',.95,41) if False else None
    r=np.random.default_rng(5)
    def cloud(d):
        for _ in range(16): x,y=330+r.normal(0,56),120+r.normal(0,13); w=r.uniform(26,58); d.ellipse(((x-w)*K,(y-w*.44)*K,(x+w)*K,(y+w*.36)*K),fill=255)
    p.layer(cloud,'59648a'); r=np.random.default_rng(6)
    p.layer(lambda d:[d.ellipse(((330+a-w)*K,(112+b-w*.36)*K,(330+a+w)*K,(112+b+w*.26)*K),fill=255) for a,b,w in((-54,-2,30),(-8,-10,42),(44,-4,32),(80,6,18))],'7d89b0')
PL={f.__name__:f for f in (qingxu_sect,xuanji_sect)}
if __name__=='__main__':
    folder=A+'towns'; av=sys.argv[1:]
    if '--out' in av: i=av.index('--out'); folder=av[i+1]; del av[i:i+2]
    for n in av or PL:
        p=Pic(sum(map(ord,n))); PL[n](p); out(p,n,folder); print(n)
