# DESIGN/41 §1 (L7): building parts for the three sects and Wanbao City. No Buzz: the walls and roofs are the village house in
# other materials, everything else is drawn here in the same line style. Run from the repo root:
#   python3 tools/building_parts/sects7.py [walls|roofs|pieces|all]
import sys, os, json, math, numpy as np
sys.path.insert(0,'tools/building_parts'); sys.path.insert(0,'tools/places')
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from signs_gate import canvas, L, P, done, INK
D='project/art/buildings/'
def C(s,a=255): return (int(s[0:2],16),int(s[2:4],16),int(s[4:6],16),a)
def lum(a): return a[...,0]*.3+a[...,1]*.59+a[...,2]*.11
def hsv(a): return np.asarray(Image.fromarray(a[...,:3].clip(0,255).astype('uint8')).convert('HSV')).astype(int)
def ramp(v,pts):
    x=[p[0] for p in pts]; return np.stack([np.interp(v,x,[C(p[1])[i] for p in pts]) for i in range(3)],-1)
def soft(m,s=.6): return nd.gaussian_filter(m.astype(np.float32),s)[...,None]
def R(d,x0,y0,x1,y1,f,w=3): d.rectangle((x0*3,y0*3,x1*3,y1*3),fill=f,outline=INK if w else None,width=round(w*3))
def E(d,x0,y0,x1,y1,f,w=3): d.ellipse((x0*3,y0*3,x1*3,y1*3),fill=f,outline=INK if w else None,width=round(w*3))
def tone(s,k): c=C(s) if isinstance(s,str) else s; return tuple(int(min(255,v*k)) for v in c[:3])+(255,)
def poly(im,pts,col,w=2.4):   # onto a finished piece, at 3x
    o=Image.new('RGBA',(im.width*3,im.height*3),(0,0,0,0)); d=ImageDraw.Draw(o); d.polygon([(x*3,y*3) for x,y in pts],fill=col)
    if w: d.line([(x*3,y*3) for x,y in list(pts)+[pts[0],pts[1]]],fill=INK,width=int(w*3),joint='curve')
    im.alpha_composite(done(o))
def meta(sets):   # other people write this file too: read and write it in one breath
    M=json.load(open(D+'parts.json'))
    for s,d in sets.items(): M.setdefault(s,{}).update(d)
    json.dump(M,open(D+'parts.json','w'),indent=1)
def write(s,n,im): os.makedirs(D+s,exist_ok=True); im.save(D+f'{s}/{n}.png',optimize=True)
BAYS=('bay_plain','bay_window','bay_door','bay_window2','bay_plain2','end_l','end_r')
ROOFS=('roof_l','roof_m1','roof_m2','roof_m3','roof_r')
def load(s,n): return np.asarray(Image.open(D+f'{s}/{n}.png').convert('RGBA')).astype(np.float32)
# ------------------------------------------------------------------ walls: plaster, wood, window light and base in other materials
def walls(name,plaster,wood,light,stone,after=None):
    M=json.load(open(D+'parts.json'))['tile']; out={}
    for n in BAYS:
        a=load('tile',n); h=hsv(a); v=lum(a); y=np.arange(a.shape[0])[:,None]*np.ones((1,a.shape[1])); X=np.arange(a.shape[1])[None,:]*np.ones((a.shape[0],1))
        ink=v<44; glow=(h[...,0]>22)&(h[...,0]<48)&(h[...,1]>44)&(h[...,2]>205)&(y<200)&(('window' in n)&(X>46)&(X<130)&(y>46)|('door' in n)&(X>16)&(X<160)); base=(y>202)&(h[...,1]<62)&~ink
        w=(h[...,0]<28)&(h[...,1]>62)&(h[...,2]>27)&(h[...,2]<176)&~glow; p=~w&~glow&~base&~ink&(h[...,0]<60)&(y>14)
        q=a[...,:3].copy()
        for m,r in ((p,plaster),(w,wood),(glow,light),(base,stone)):
            k=soft(m); q=q*(1-k)+ramp(v,r)*k
        q[:26]*=.55; a[...,:3]=q; im=Image.fromarray(a.clip(0,255).astype('uint8'))
        if after: im=after(n,im)
        write(name,n,im); out[n]=M[n]
    meta({name:out})
def mended(n,im):   # Qingxu, Lower Ring: bare bricks and a nailed plank where the plaster fell off
    r=np.random.default_rng(len(n)+7)
    if n in('bay_plain','bay_plain2'):
        x,y=(20,60) if n=='bay_plain' else (92,96); w,h=66,40; edge=[(x,y+6),(x+14,y),(x+34,y+4),(x+w-6,y-2),(x+w,y+16),(x+w-8,y+h),(x+30,y+h-5),(x+8,y+h+2)]
        o=Image.new('RGBA',im.size,(0,0,0,0)); poly(o,edge,C('a9775c'),0); oa=np.asarray(o).copy(); m=oa[...,3]>120
        for j in range(5):
            yy=y+j*9
            for i in range(-1,6):
                xx=x+i*16+(j%2)*8; 
                if 0<=yy<im.height: oa[max(0,yy):yy+2,:][m[max(0,yy):yy+2,:]]=(96,62,48,255)
                xx=int(xx)
                if 0<=xx<im.width-2: sub=m[yy:yy+9,xx:xx+2]; oa[yy:yy+9,xx:xx+2][sub]=(96,62,48,255)
        o=Image.fromarray(oa); im.alpha_composite(o); poly(im,edge,(0,0,0,0),1.6)
    if n=='bay_plain2':
        for (x0,y0,x1,y1) in ((18,58,112,46),(14,84,90,92)):
            poly(im,[(x0,y0),(x1,y1),(x1+1,y1+13),(x0+1,y0+13)],C('9a7450'),2.2)
            for x,yy in ((x0+6,y0+6),(x1-6,y1+7)): poly(im,[(x-1.5,yy-1.5),(x+1.5,yy-1.5),(x+1.5,yy+1.5),(x-1.5,yy+1.5)],C('3a3030'),0)
    if n=='bay_window2':   # one pane is paper, glued over a hole
        poly(im,[(62,84),(88,82),(90,106),(63,108)],C('efe6cf'),1.6)
    return im
def all_walls():
    walls('xu',[(90,'8f9078'),(170,'cfc9ab'),(240,'ece6cc')],[(30,'2c2a20'),(70,'5a4a34'),(140,'8d7350'),(176,'a98d66')],[(170,'e8c670'),(245,'ffeeb0')],[(60,'5b5f58'),(150,'8f958c'),(220,'b8bdb0')],mended)
    walls('ji',[(90,'9fb0c2'),(170,'dbe5ee'),(240,'fbfdff')],[(30,'1c2a48'),(70,'34568c'),(140,'5f8cc4'),(176,'8fb4dc')],[(170,'9fd2f0'),(245,'e8fbff')],[(60,'8b98a8'),(150,'c6d0da'),(220,'eef3f7')])
    walls('sha',[(90,'1d1a22'),(170,'37313c'),(240,'4a434f')],[(30,'1a0c10'),(70,'4a141a'),(140,'8a1f22'),(176,'b23430')],[(170,'f0602c'),(245,'ffb45a')],[(60,'1b181d'),(150,'3b3640'),(220,'5a5460')])
    walls('bao',[(90,'2c1626'),(170,'4c2236'),(240,'682c40')],[(30,'5a3410'),(70,'9a6418'),(140,'e0a42c'),(176,'f8d060')],[(170,'ffc650'),(245,'fff2b8')],[(60,'3b3350'),(150,'6d6488'),(220,'968cae')])
    walls('low',[(90,'2c3a40'),(170,'4c6066'),(240,'647a7c')],[(30,'181c20'),(70,'33343a'),(140,'544e4c'),(176,'6c625a')],[(170,'d89a48'),(245,'f8d488')],[(60,'22282e'),(150,'42505a'),(220,'5c6c74')],mended)
# ------------------------------------------------------------------ roofs
def roofs(name,tiles,after=None):
    M=json.load(open(D+'parts.json'))['tile']; out={}
    for n in ROOFS:
        a=load('tile',n); v=lum(a); k=soft((v>40)&(a[...,3]>10),.5); a[...,:3]=a[...,:3]*(1-k)+ramp(v,tiles)*k; im=Image.fromarray(a.clip(0,255).astype('uint8'))
        if after: im=after(n,im)
        write(name,n,im); out[n]=M[n]
    meta({name:out})
def old_tiles(n,im):   # Qingxu: moss, planks and straw where the tiles are missing
    a=np.asarray(im).astype(np.float32).copy(); r=np.random.default_rng(sum(map(ord,n))); f=nd.gaussian_filter(r.normal(0,1,a.shape[:2]),(5,11)); f/=f.std(); y=np.linspace(0,1,a.shape[0])[:,None]; x=np.arange(a.shape[1])[None,:]; f=f-2.5*np.exp(-(np.minimum(x,a.shape[1]-1-x)/9.)**2)*(1 if '_m' in n else .5)
    m=soft((f>2.0-1.15*np.clip((y-.45)/.55,0,1)),.7)*(a[...,3:]>200); v=lum(a)[...,None]/100; a[...,:3]=a[...,:3]*(1-m)+np.array((116,150,72))*np.clip(v,.15,1.15)*m; im=Image.fromarray(a.clip(0,255).astype('uint8'))
    if n=='roof_m2':
        for i,(x,y0,w) in enumerate(((44,150,30),(75,146,28),(104,152,30))): poly(im,[(x,y0),(x+w,y0),(x+w+2,y0+86+(i%2)*8),(x-1,y0+84-(i%2)*6)],tone('a07a52',.92+.1*i),2.2); poly(im,[(x+6,y0+12),(x+9,y0+12),(x+9,y0+15),(x+6,y0+15)],C('30282a'),0); poly(im,[(x+w-9,y0+68),(x+w-6,y0+68),(x+w-6,y0+71),(x+w-9,y0+71)],C('30282a'),0)
    if n=='roof_m3':
        q=[(30,236),(44,228),(70,232),(96,224),(120,234),(128,262),(118,292),(92,300),(62,294),(38,300),(26,270)]; poly(im,q,C('cda95e'),2.2)
        o=ImageDraw.Draw(im)
        for i in range(16): x=34+i*5.6; o.line((x,238+(i%3)*4,x-2,286-(i%4)*5),fill=(150,112,52,255),width=2)
    return im
def low_tiles(n,im):   # Lower Ring: boards and cloth on black tiles
    if n=='roof_m1': poly(im,[(20,170),(150,160),(156,236),(24,250)],C('5a4c46'),2.4); poly(im,[(22,194),(152,184),(152,188),(22,198)],C('2b2528'),0); poly(im,[(24,220),(154,210),(154,214),(24,224)],C('2b2528'),0)
    if n=='roof_m3': poly(im,[(36,214),(120,200),(140,250),(128,300),(60,306),(28,268)],C('46606a'),2.4); poly(im,[(60,222),(66,220),(74,296),(68,298)],C('35505a'),0)
    return im
def all_roofs():
    roofs('xu',[(40,'1f3328'),(80,'3c5c48'),(110,'5b8060'),(160,'88a884')],old_tiles)
    roofs('ji',[(40,'10275c'),(80,'1f4fa8'),(110,'3578d6'),(160,'9cc8f4')])
    roofs('sha',[(40,'0d0b10'),(80,'201c26'),(110,'332c3a'),(160,'7a2c34')])
    roofs('bao',[(40,'4a2408'),(80,'a05e14'),(110,'d8922a'),(160,'ffd878')])
    roofs('low',[(40,'101418'),(80,'222b33'),(110,'38444e'),(160,'5a6a74')],low_tiles)
if __name__=='__main__':
    w=sys.argv[1] if len(sys.argv)>1 else 'all'
    if w in('all','walls'): all_walls()
    if w in('all','roofs'): all_roofs()
    if w in('all','pieces'):
        import sects7_pieces; sects7_pieces.main()
