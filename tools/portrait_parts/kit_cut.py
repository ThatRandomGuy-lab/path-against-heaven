# Cuts the kit's portrait paintings into layers (DESIGN/22, L1.4). Run from the repo root.
# Writes project/art/people/<gender>/<slot>_<id>[_back|_iris].png, all on one 624x912 frame, so they stack without offsets.
import os, sys, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
SRC='art/raw/batch10a_people_kit/%s_0.jpg'; OUT='project/art/people/%s/%s.png'; SIZE=(624,912); H,W=1216,832
yy,xx=np.mgrid[0:H,0:W]; dil=lambda m,n: nd.binary_dilation(m,iterations=n)
def poly(p,mirror=None):
    m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m); d.polygon(p,fill=255)
    if mirror: d.polygon([(2*mirror-x,y) for x,y in p],fill=255)
    return np.asarray(m)>0
def hsv(a): return np.moveaxis(np.asarray(Image.fromarray(a.astype('uint8')).convert('HSV')).astype(np.float32)/255,2,0)
class Pic:
    def __init__(s,path,fix=None):
        im=Image.open(path).convert('RGB'); 
        if fix: im=fix(im)
        s.a=np.asarray(im).astype(np.float32); bg=np.median(s.a[20:120,10:90].reshape(-1,3),0)
        dist=np.abs(s.a-bg).max(2); lab,c=nd.label(dist<42); sz=nd.sum(dist<42,lab,range(1,c+1)); back=np.isin(lab,1+np.where(sz>12)[0])
        near=dil(back,4); al=np.where(back,0,np.where(near,np.clip((dist-26)/130,0,1),1)); q=np.clip(al,.15,1)[...,None]
        s.a=np.where((near&~back)[...,None],np.clip((s.a-(1-q)*bg)/q,0,255),s.a)                       # take the backdrop's colour out of the edge
        g=near&(s.a[...,1]>np.maximum(s.a[...,0],s.a[...,2])); s.a[...,1][g]=np.maximum(s.a[...,0],s.a[...,2])[g]
        s.al=al; s.solid=~back; h,sa,v=hsv(s.a); s.h,s.s,s.v=h,sa,v
        blue=(h>.50)&(h<.74)&(sa>.2)&(v>.12)&s.solid; blue=nd.binary_opening(blue,iterations=1)|(blue&dil(nd.binary_opening(blue,iterations=2),6))
        inside=nd.binary_fill_holes(nd.binary_closing(blue,iterations=12)); shine=inside&s.solid&((h>.13)&(h<.6)&(v>.45)&(sa>.04)); dark=(v<.36)&s.solid&dil(blue,7)
        s.blue=blue; s.hair=blue|dil(shine&~blue,1)&s.solid|dark|(s.solid&(yy<185)); s.spill=s.solid&(sa>.08)&(h>.1)&(h<=.56); s.skin=((h<.12)|(h>.96))&(sa>.17)&s.solid&~s.hair
def write(g,name,a,al):
    os.makedirs(os.path.dirname(OUT%(g,name)),exist_ok=True); al=np.clip(al,0,1); p=np.dstack([a*al[...,None],al*255]).clip(0,255).astype(np.float32)
    ch=[np.asarray(Image.fromarray(p[...,i]).resize(SIZE,Image.LANCZOS)) for i in range(4)]; A=np.clip(ch[3],0,255); k=np.maximum(A,1)/255
    Image.fromarray(np.dstack([np.clip(c/k,0,255) for c in ch[:3]]+[A]).round().astype('uint8')).save(OUT%(g,name),optimize=True)
soft=lambda m: nd.gaussian_filter(m.astype(np.float32),.7)
def fill(a,hole,ok):
    """Paint the hole with the nearest good colour, smoothed."""
    iy,ix=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True); f=a[iy,ix]; f=np.dstack([nd.gaussian_filter(f[...,i],7) for i in range(3)]); k=soft(hole)[...,None]; return a*(1-k)+f*k
def to_hair(a,m):
    v=a.max(2)/255*.75; c=np.dstack([v*90,v*150,v*255]); return np.where(m[...,None],c,a)
G=dict(
 male=dict(ax=434,head=[(434,170),(330,185),(262,250),(236,330),(226,470),(196,540),(206,620),(236,676),(270,716),(327,766),(434,812)],neck=[(434,770),(326,756),(318,860),(434,1090)],chin=806),
 female=dict(ax=424,head=[(424,190),(330,205),(262,260),(236,340),(222,470),(196,500),(206,600),(246,622),(284,694),(350,757),(424,794)],neck=[(424,760),(326,745),(318,840),(424,900)],chin=790))
def face(g,id,p):
    q=G[g]; head=poly(q['head'],q['ax']); neck=poly(q['neck'],q['ax']); hole=dil(p.hair,4)&head&(yy<640)&~poly(EYES[g],q['ax']); ok=p.skin&head&~dil(p.hair,7)&(p.v>.86)
    a=fill(p.a,hole,ok); m=(head&(p.solid|hole)&~(p.hair&~hole))|(neck&p.skin); under=neck&~m; a=fill(a,under,neck&p.skin); write(g,'face_'+id,a,soft(m|neck)*np.maximum(p.al,hole|neck))
    eye=poly(EYES[g],q['ax'])&(yy>480); iris=eye&(p.h>.02)&(p.h<.14)&(p.s>.45)&(p.v>.2); lab,c=nd.label(nd.binary_closing(iris,iterations=2)); sz=nd.sum(iris,lab,range(1,c+1)); big=np.isin(lab,1+np.argsort(sz)[-2:]) if c else iris
    grey=np.repeat((p.a.max(2,keepdims=True)),3,2); write(g,'face_'+id+'_iris',np.clip(grey*1.05,0,255),soft(big&(p.s>.3)))
EYES=dict(male=[(262,478),(400,478),(400,590),(262,590)],female=[(245,468),(400,468),(400,580),(245,580)])
def hair(g,id,p,extra=None,ends=None,low=800,back=False):
    a=to_hair(p.a,p.spill&(p.v>.3)&(yy<low)); m=p.hair&(yy<low)
    if extra: m|=poly(extra)&p.solid
    if ends is not None:   # painted metal caps become pointed tips
        cap,tip=ends; m&=~cap; m|=tip; a=to_hair(a,tip&~p.blue)
    lab,c=nd.label(m); sz=nd.sum(m,lab,range(1,c+1)); m=np.isin(lab,1+np.where(sz>120)[0]); write(g,'hair_'+id,a,soft(m)*np.maximum(p.al,ends[1] if ends is not None else 0))
    if not back: return
    # behind the shoulders the same hair runs on, so any robe can cover its end
    b=np.zeros_like(a); al=np.zeros((H,W),np.float32); ax=G[g]['ax']
    for x in range(W):
        if abs(x-ax)<95: continue
        ys=np.where(p.blue[640:1000,x])[0]
        if len(ys)<40: continue
        y=640+ys.max()-8; b[y-30:min(H,y+150),x]=np.array([34,66,112]); al[y-30:min(H,y+150),x]=1
    if al.any(): al[:760]=0; write(g,'hair_'+id+'_back',b,nd.gaussian_filter(al,1))
def robe(g,id,p,sat=.2):
    q=G[g]; top=np.where(np.abs(xx-q['ax'])<110,q['chin']-(20 if g=='female' else 0),q['chin']-50); sk=nd.binary_opening((((p.h<.11)|(p.h>.95))&(p.s>sat)&(p.v>.35)&p.solid),iterations=2)
    m=p.solid&(yy>top)&~sk&~poly(q['head'],q['ax']); lab,c=nd.label(nd.binary_erosion(m,iterations=2)); sz=nd.sum(m,lab,range(1,c+1)); m&=dil(np.isin(lab,1+np.where(sz>2500)[0]),4)
    m=nd.binary_fill_holes(np.pad(m,((0,1),(1,1)),constant_values=0)|np.pad(np.zeros_like(m),((0,1),(1,1)),constant_values=0))[:-1,1:-1]&p.solid|(poly(q['neck'],q['ax'])&m)
    write(g,'robe_'+id,p.a,soft(m)*p.al)
def clean_stern(im):
    d=ImageDraw.Draw(im); a=np.asarray(im).astype(int); sk=tuple(a[640,434]); d.polygon([(384,728),(480,728),(476,790),(434,798),(392,790)],fill=(250,229,211))
    for x in (376,497): d.ellipse((x-24,686,x+24,734),fill=(250,229,211))
    d.line([(368,700),(384,695),(434,697),(488,695),(506,701)],fill=(40,24,24),width=4); return im
def grey_brows(im):
    a=np.asarray(im).astype(np.float32); v=a.max(2); m=soft((v<120)&poly([(262,415),(420,415),(420,474),(262,474)],434))[...,None]; return Image.fromarray((a*(1-m)+(a*.45+105)*m).clip(0,255).astype('uint8'))
if __name__=='__main__':
    m,f='male','female'
    face(m,'calm',Pic('art/raw/guides/kit_m_plain.png')); face(m,'rough',Pic(SRC%'KITP-m-rugged-2',clean_stern)); face(m,'aged',Pic(SRC%'KITP-m-old',grey_brows))
    face(f,'calm',Pic(SRC%'KIT-f-tied-1')); face(f,'proud',Pic(SRC%'KITP-f-sharp')); face(f,'aged',Pic(SRC%'KITP-f-old'))
    hair(m,'topknot',Pic(SRC%'KITP-m-robe')); hair(m,'half_up',Pic(SRC%'KITP-m-half'),low=1000,back=True); hair(m,'short',Pic(SRC%'KITP-m-short-2'))
    hair(f,'high_bun',Pic(SRC%'KITP-f-robe')); hair(f,'long_loose',Pic(SRC%'KITP-f-long'),low=1216,back=True,ends=(yy>1132,poly([(158,1128),(230,1128),(214,1172),(186,1206),(170,1170)])|poly([(622,1128),(696,1128),(684,1170),(666,1206),(640,1172)])))
    hair(f,'side_braid',Pic(SRC%'KITP-f-braid'),extra=[(604,606),(712,606),(716,694),(610,694)],low=1216,ends=(yy>1104,poly([(592,1100),(638,1100),(634,1150),(612,1196),(598,1150)])))
    robe(m,'disciple',Pic(SRC%'KITP-m-robe')); robe(m,'village',Pic(SRC%'KITP-m-old')); robe(f,'disciple',Pic(SRC%'KITP-f-robe')); robe(f,'village',Pic(SRC%'KITP-f-old'))
