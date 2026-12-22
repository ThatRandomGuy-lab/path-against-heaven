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
    def __init__(s,path,fix=None,tol=42):
        im=Image.open(path).convert('RGB'); 
        if fix: im=fix(im)
        s.a=np.asarray(im).astype(np.float32); bg=np.median(s.a[20:120,10:90].reshape(-1,3),0)
        dist=np.abs(s.a-bg).max(2); lab,c=nd.label(dist<tol); sz=nd.sum(dist<tol,lab,range(1,c+1)); back=np.isin(lab,1+np.where(sz>12)[0])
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
def fill(a,hole,ok,s=7):
    """Paint the hole with the nearest good colour, smoothed."""
    iy,ix=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True); f=a[iy,ix]; f=np.dstack([nd.gaussian_filter(f[...,i],s) for i in range(3)]); k=soft(hole)[...,None]; return a*(1-k)+f*k
def to_hair(a,m):
    """One blue for the whole hair, so the game's recolouring sees no patches: shine (m) and greenish blue become plain blue."""
    h,sa,v=hsv(a); green=np.clip((.5-h)/.08,0,1)*(h>.1); w=v*(1-.25*np.where(m,green,0)); c=np.dstack([w*90,w*150,w*255]); k=(m|((h>.40)&(h<.80)&(sa>.15)))[...,None]; return np.where(k,c,a)
G=dict(
 male=dict(ax=434,head=[(434,170),(330,185),(262,250),(236,330),(226,470),(196,540),(206,620),(236,676),(270,716),(327,766),(434,812)],neck=[(434,770),(326,756),(318,860),(434,1090)],chin=806),
 female=dict(ax=424,head=[(424,190),(330,205),(262,260),(236,340),(222,470),(196,500),(206,600),(246,622),(284,694),(350,757),(424,794)],neck=[(424,760),(326,745),(318,840),(424,900)],chin=790))
def edges(p,g,y0,y1,deg):
    """Left and right side of the painted neck between two rows, as smooth lines x(y)."""
    ax=G[g]['ax']; sk=nd.binary_opening(p.skin,iterations=2); out=[]
    for sg in (-1,1):
        ys,xs=[],[]
        for y in range(y0,y1):
            r=sk[y,ax-135:ax+136][::sg] if sg==1 else sk[y,ax-135:ax+136][::-1]; far=np.where(r[135:])[0]   # outward from the middle
            if len(far) and 60<far.max()<128: ys.append(y); xs.append(far.max())
        if len(ys)<6: out.append(np.full(H,97.)); continue
        ys,xs=np.array(ys),np.array(xs,float); ok=np.abs(xs-np.median(xs))<9; c=np.polyfit(ys[ok],xs[ok],deg if ok.sum()>25 else 0); out.append(np.clip(np.polyval(c,np.clip(np.arange(H),ys[ok].min(),ys[ok].max())),80,118))
    return out
def face(g,id,p,smooth=False,half=None):
    """smooth = also wipe thin lines off the forehead (young faces; old ones keep their wrinkles)."""
    q=G[g]; ax=q['ax']; man=g=='male'; head=poly(q['head'],ax); eyes=poly(EYES[g],ax); r,b=p.a[...,0],p.a[...,2]
    # the eyes' shine has the backdrop's green in it, or is a hole: make it white
    e=eyes&(yy>478); gl=e&((p.al<1)|((p.h>.15)&(p.h<.62)&(p.s>.05)&(p.v>.3))); v=np.where(p.al<.5,.93,p.v)*255; p.a=np.where(gl[...,None],np.dstack([v,v,v]),p.a); p.al=np.where(e,1,p.al); solid=p.solid|e
    inner=nd.binary_erosion(head&solid,iterations=9)
    strand=inner&~eyes&(yy>230)&(yy<680)&(b>r-6)&(p.v>.42)&((p.s>.14)&(not man)|(yy<405)|(yy>480))|inner&(np.abs(xx-ax)>70)&(yy>230)&(yy<(396 if man else 412))&(p.v<.62)&~p.hair   # loose strands over the skin
    ink=poly([(ax-122,424),(ax-26,424),(ax-26,500),(ax-122,500)],ax) if man else np.zeros_like(head); strand&=~ink   # a man's brows are blue-black ink, not hair
    skin=nd.binary_opening(p.skin,iterations=3); edge=(p.v<.42)&solid&~((p.s>.35)&(p.h>.5)&(p.h<.74)&(p.v>.24))&dil(skin,6)&(yy>500); hh=p.hair&~ink&~(edge&(np.abs(xx-ax)>60))   # the line around ears and jaw is ink, also where hair hangs behind it
    if smooth: strand|=inner&(yy>225)&(yy<(398 if man else 420))&(nd.median_filter(p.v,size=21)-p.v>.018)
    hole=dil(hh,4)&head&(yy<640)&~eyes&~(edge&(yy>560))|dil(strand,4)&head&~eyes; ok=p.skin&head&~dil(p.hair|strand,7)&(p.v>.86)
    ref=np.median(p.a[330:390,ax-40:ax+40].reshape(-1,3),0); plain=head&solid&~dil(p.hair|strand,7)&(np.abs(p.a-ref).max(2)<12); ok=plain if smooth else ok|plain   # the middle of the forehead is the skin colour
    side=(np.abs(xx-ax)>146)&(yy>490); ear=hole&side; near=head&solid&side&~dil(p.hair|strand,2)   # over the ears: the colour right beside the strand
    a=fill(p.a,hole&~ear,ok); a=fill(a,ear,near,1.6) if near.any() else a
    a=np.where((edge&~eyes&(yy>560))[...,None],p.v[...,None]*np.array((255,215,215)),a)   # ink without the hair's blue
    m=head&(solid|hole)&~(hh&~hole); m&=dil(nd.binary_opening(m,iterations=5),3)|(yy<560)
    lab,c=nd.label(m); m=lab==1+np.argmax(nd.sum(m,lab,range(1,c+1)))
    # the neck: painted inside its two sides, a clean line along them, plain skin where a collar opens
    y0=q['chin']-(40 if man else 38); L,R=edges(p,g,y0,890 if man else 772,1); d=np.where(xx<ax,L[:,None]-(ax-xx),R[:,None]-(xx-ax)) if half is None else half-np.abs(xx-ax); low=yy>(880 if man else 850)
    body=(yy>q['chin']-62)&(yy<=1090)&((d>0)|low&poly([(ax,860),(ax-125,860),(ax,1092)],ax)&(d>-20))&~m; line=(yy>q['chin']-62)&(d<=0)&(d>-5.5)&(yy<930)&~m
    shade=np.median(a[(body&p.skin&(yy>q['chin']+(30 if man else 12))&(yy<q['chin']+(74 if man else 34)))],0) if (body&p.skin).any() else ref*.7
    good=body&p.skin&~dil(p.hair,3); n=fill(a,body&~(p.skin|(p.v<.45)&solid&~p.hair&(np.abs(d)>9)),good,3)
    lit=nd.gaussian_filter((yy>(995 if man else 990)-((xx-ax)/100.)**2*75).astype(np.float32),.8)[...,None]; plainneck=shade*(1-lit)+ref*lit; t=np.clip((yy-(872 if man else 800))/34.,0,1)[...,None]; n=n*(1-t)+plainneck*t
    a=np.where(body[...,None],n,a); a=np.where(line[...,None],np.array((38,20,20)),a); al=np.maximum(soft(m)*np.maximum(p.al,hole|edge),np.maximum(soft(body|m&(yy>q['chin']-70)),soft(line|body|m)*(yy>q['chin']-62))); write(g,'face_'+id,a,al)
    eye=poly(EYES[g],q['ax'])&(yy>480); iris=eye&(p.h>.02)&(p.h<.14)&(p.s>.45)&(p.v>.2); lab,c=nd.label(nd.binary_closing(iris,iterations=2)); sz=nd.sum(iris,lab,range(1,c+1)); mid=nd.center_of_mass(iris,lab,range(1,c+1)); sz=[z if abs(cy-IRIS[g][0])<22 and min(abs(cx-e) for e in IRIS[g][1])<22 else 0 for z,(cy,cx) in zip(sz,mid)]; big=np.isin(lab,1+np.argsort(sz)[-2:]) if c else iris   # not the shade under the brow
    grey=np.repeat((p.a.max(2,keepdims=True)),3,2); write(g,'face_'+id+'_iris',np.clip(grey*1.05,0,255),soft(big&(p.s>.3)))
IRIS=dict(male=(540,(332,535)),female=(542,(329,517)))   # where the pupils are
EYES=dict(male=[(262,478),(400,478),(400,590),(262,590)],female=[(245,468),(400,468),(400,580),(245,580)])
def hair(g,id,p,extra=None,ends=None,low=800,back=False,wide=999,tidy=False):
    a=to_hair(p.a,p.spill&(p.v>.3)&(yy<low)); m=p.hair&(yy<low)
    if extra: m|=poly(extra)&p.solid
    if ends is not None:   # painted metal caps become pointed tips
        cap,tip=ends; m&=~cap; m|=tip; a=to_hair(a,tip&~p.blue)
    m&=dil(nd.binary_opening(m,iterations=3 if tidy else 2),3); m=nd.gaussian_filter(m.astype(np.float32),1.4)>.5   # no single flying hairs, no frayed edge
    lab,c=nd.label(m); n=range(1,c+1); sz=nd.sum(m,lab,n); top=nd.minimum(yy,lab,n); m=np.isin(lab,1+np.where((sz>120)&((np.array(top)<560)|(sz>6000)))[0])   # nor tufts that hang on nothing
    write(g,'hair_'+id,a,soft(m)*np.maximum(p.al,ends[1] if ends is not None else 0))
    if not back: return
    # behind the shoulders the same hair runs on, so any robe can cover its end
    # back: 'long' = a full curtain, also behind jaw and neck; 'tail' = only the far columns that really hang down
    b=np.zeros_like(a); b[:]=(34,66,112); al=np.zeros((H,W),np.float32); ax=G[g]['ax']; col=[]
    for x in range(W):
        if abs(x-ax)<(95 if back!='tail' else 215) or abs(x-ax)>wide: continue
        ys=np.where(p.blue[640:1000,x])[0]
        if len(ys)<(40 if back!='tail' else 150): continue
        y=640+ys.max()-8; col.append(x); al[y-30:min(H,y+150),x]=1
    al[:760]=0
    if back!='tail':
        solid=m&(yy>430)&(yy<900)
        for y in range(470,900):
            xs=np.where(solid[y])[0]; l=xs[xs<ax-60]; r=xs[xs>ax+60]
            if len(l) and len(r): al[y,l.max()-6:r.min()+7]=1
    if al.any(): write(g,'hair_'+id+'_back',b,nd.gaussian_filter(al,1))
OPEN=dict(village=[(320,700),(327,866),(345,900),(370,955),(402,1012),(434,1063),(468,1002),(500,950),(522,908),(540,872),(548,700)])   # where a man's collar is open: no painted chest stays in the robe
def robe(g,id,p,sat=.2):
    q=G[g]; top=np.where(np.abs(xx-q['ax'])<110,q['chin']-(20 if g=='female' else 0),q['chin']-50); sk=nd.binary_opening((((p.h<.11)|(p.h>.95))&(p.s>sat)&(p.v>.35)&p.solid),iterations=2)
    m=p.solid&(yy>top)&~sk&~poly(q['head'],q['ax'])&~p.blue; lab,c=nd.label(nd.binary_erosion(m,iterations=2)); sz=nd.sum(m,lab,range(1,c+1)); m&=dil(np.isin(lab,1+np.where(sz>2500)[0]),4)
    m=nd.binary_fill_holes(np.pad(m,((0,1),(1,1)),constant_values=0)|np.pad(np.zeros_like(m),((0,1),(1,1)),constant_values=0))[:-1,1:-1]&p.solid|(poly(q['neck'],q['ax'])&m)
    if g=='male' and id in OPEN: m&=~poly(OPEN[id])
    k=np.pad(m,((0,12),(12,12)),mode='edge'); m=dil(nd.binary_opening(k,iterations=5),4)[:-12,12:-12]&m   # no rest of the neck's outline above the collar
    write(g,'robe_'+id,p.a,soft(m)*p.al)
def clean_stern(im):
    d=ImageDraw.Draw(im); a=np.asarray(im).astype(int); sk=tuple(a[640,434]); d.polygon([(384,728),(480,728),(476,790),(434,798),(392,790)],fill=(250,229,211))
    for x in (376,497): d.ellipse((x-24,686,x+24,734),fill=(250,229,211))
    d.line([(368,700),(384,695),(434,697),(488,695),(506,701)],fill=(40,24,24),width=4); return im
def ears(other,im,ax=434):
    """Takes the ears from another painting of the same face, where no loose strand crosses them."""
    b=np.asarray(Image.open(other).convert('RGB')).astype(np.float32); m=nd.gaussian_filter(((np.abs(xx-ax)>150)&(yy>500)&(yy<715)).astype(np.float32),3)[...,None]
    return Image.fromarray((np.asarray(im)*(1-m)+b*m).clip(0,255).astype('uint8'))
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
