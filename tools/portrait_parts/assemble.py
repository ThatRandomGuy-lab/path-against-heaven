import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as nd
D='art/raw/batch8d_parts_pilot2/%s_0.jpg'
L=lambda p:np.asarray(Image.open(p).convert('RGB')).astype(np.float32)
H,W=1216,832; k=H/560; yy,xx=np.mgrid[0:H,0:W]
def hsv(a): return np.asarray(Image.fromarray(a.astype('uint8')).convert('HSV')).astype(int)
def green(a): return (a[...,1]-np.maximum(a[...,0],a[...,2]))>38
def soft(m,r=1.0): return np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(np.float32)/255
def despill(a): b=a.copy(); lim=np.maximum(a[...,0],a[...,2]); b[...,1]=np.minimum(a[...,1],lim+4); return b
def hair(p,drop=None):
    a=L(p); h=hsv(a); fg=~green(a); blue=(h[...,0]>118)&(h[...,0]<186)&(h[...,1]>60)&fg
    lab,c=nd.label(nd.binary_closing(blue,iterations=2)); s=nd.sum(blue,lab,range(1,c+1)); core=np.isin(lab,1+np.where(s>1500)[0])
    dark=(a.max(2)<110)&fg&nd.binary_dilation(core,iterations=6)
    m=nd.binary_closing(core|dark,iterations=2)&fg; eye=(yy>196*k)&(yy<250*k)&(xx>138*k)&(xx<250*k)
    m&=~(eye&~nd.binary_opening(core,iterations=3)); 
    if drop: m&=~drop
    holes=nd.binary_fill_holes(m)&~m; lab,c=nd.label(holes); z=nd.sum(holes,lab,range(1,c+1)) if c else []
    m|=np.isin(lab,1+np.where(np.array(z)<2600)[0])&fg   # shine spots inside the hair
    m=nd.binary_erosion(m,iterations=1); l=despill(a)@np.array([.3,.59,.11]); lo,hi=np.percentile(l[m],[1,99.6]); return despill(a),soft(m),np.clip((l-lo)/(hi-lo),0,1)
RAMP={'black':[(12,12,18),(40,40,54),(74,76,96),(200,208,230)],'silver':[(74,76,96),(178,182,200),(226,230,240),(255,255,255)],'red':[(35,6,10),(122,20,28),(186,44,44),(255,196,165)],'brown':[(24,14,12),(80,50,38),(130,88,64),(240,205,170)],'gold':[(70,40,12),(186,124,46),(232,184,92),(255,248,210)],'violet':[(28,14,44),(82,48,122),(134,92,180),(225,200,255)]}
def tint(l,n): c=RAMP[n]; xs=[0,.35,.7,1]; return np.dstack([np.interp(l,xs,[q[i] for q in c]) for i in range(3)])
over=lambda b,f,m:b*(1-m[...,None])+f*m[...,None]
def body(face,robe=None,neck=372):
    a=L(face)
    if robe is not None:
        r=L(robe); m=soft((yy>neck*k)&~green(r),1.5) ; g=green(r)&(yy>neck*k); a=over(a,r,m); a[g]=r[g]
    return a
eyes={'m':L('art/raw/batch8c_parts_pilot/PART-m-EYE-gold_0.jpg')}
def make(face,robe,h,col,bgc):
    b=body(face,robe); g=green(b); al=1-soft(g,1.0); base=over(np.broadcast_to(np.array(bgc,np.float32),b.shape),despill(b),al)
    a,m,l=h; return Image.fromarray(np.clip(over(base,tint(l,col) if col else a,m),0,255).astype('uint8'))
