# DESIGN/27: the women's ears were hidden by hair in the paintings and came out broken. This draws one clean pair in the same
# style behind every female face, closes the temples and smooths the jaw line. Works on project/art/people/female/face_*.png;
# may be run again on its own result. Run from the repo root, after kit_cut, kit_cut2 and age_cut.
import glob, sys, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from concurrent.futures import ProcessPoolExecutor
AX=318; H,W=912,624; Z=6; yy,xx=np.mgrid[0:H,0:W]
INK=(34,18,22)
CY=[330,350,385,400,425,457,480,500,525,545]; CX=[186,185,181,181,186,195,207,219,236,252]   # the usual edge of the left cheek
def curve(p,n=16):
    q=[p[0]]+list(p)+[p[-1]]; o=[]
    for i in range(1,len(q)-2):
        a,b,c,d=(np.array(v,float) for v in q[i-1:i+3]); t=(np.arange(n)/n)[:,None]; o+=list(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return [tuple(v) for v in o]+[tuple(p[-1])]
OUT=[(200,366),(188,371),(176,367),(163,364),(152,370),(148,385),(152,405),(160,426),(169,446),(180,457),(192,459),(200,452)]
HELIX=[(156,381),(162,374),(171,379),(178,391),(181,403),(173,396),(164,387)]; CONCHA=[(165,402),(174,404),(181,412),(183,426),(178,437),(170,428),(165,414)]
def ear(skin,right):
    im=Image.new('RGBA',(W*Z,H*Z),tuple(int(v) for v in skin)+(0,)); d=ImageDraw.Draw(im); P=lambda p:[((2*AX-x if right else x)*Z,y*Z) for x,y in curve(p)]; dark=tuple(int(v*k) for v,k in zip(skin,(.8,.63,.62)))
    d.polygon(P(OUT),fill=tuple(int(v) for v in skin)+(255,)); d.polygon(P(HELIX+HELIX[:1]),fill=dark+(255,)); d.polygon(P(CONCHA+CONCHA[:1]),fill=dark+(255,))
    d.line(P([(155,384),(158,376),(166,373),(175,383),(180,397)]),fill=INK+(255,),width=int(1.4*Z),joint='curve'); d.line(P([(163,400),(165,414),(171,430),(180,440)]),fill=INK+(255,),width=int(1.4*Z),joint='curve'); d.line(P(OUT),fill=INK+(255,),width=int(3*Z),joint='curve')
    return np.asarray(im.resize((W,H),Image.LANCZOS)).astype(np.float32)
def edge(a,right,guide=None):
    """Outer side of the painted cheek line, row by row, smoothed: how far it lies from the usual edge. The left side guides the right."""
    v=a[...,:3].max(2); al=a[...,3]; ys=np.arange(392,540); u=(ys-460)/70; usual=nd.gaussian_filter1d(np.interp(ys,CY,CX),6,mode='nearest'); near=np.full(len(ys),-3.) if guide is None else guide; E=[]
    for y,c in zip(ys,usual+near):
        r=np.arange(int(round(c))-8,int(round(c))+9); q=2*AX-r if right else r; ink=(v[y,q]<95)&(al[y,q]>150); E.append(r[np.argmax(ink)] if ink.any() else np.nan)
    d=np.array(E)-usual; ok=~np.isnan(d)&(np.abs(d-near)<(8 if guide is None else 3)); f=np.array([np.median(d[ok])]) if ok.any() else np.array([0.])
    if ok.sum()>25:
        for _ in range(4):
            ok&=np.abs(d-np.polyval(f,u))<3.5
            if ok.sum()<25: break
            f=np.polyfit(u[ok],d[ok],2 if guide is None else 1)
    w=np.polyval(f,u); w=np.clip(w,-13,4) if guide is None else np.clip(w,guide-3,guide+3)
    return ys,usual+w,ok,w
def do(f):
    im=np.asarray(Image.open(f).convert('RGBA')).astype(np.float32); a=im.copy(); base=np.zeros_like(a)
    guide=None
    for right in (False,True):
        X=2*AX-xx if right else xx; ys,E,ok,w=edge(im,right,guide); guide=w if guide is None else guide; c=np.interp(np.arange(H),np.r_[CY[:3],ys],np.r_[[186,185,E[0]],E])[:,None]; cut=c-np.clip((yy-488)*.35,0,30)
        z=(yy>=340)&(yy<518)&(X<cut+1)&(X>c-60); v=im[...,:3].max(2)
        # the temple: loose strands and holes become skin
        t=(yy>=338)&(yy<398)&(X>=c)&(X<np.interp(yy,[338,360,372,398],[203,199,192,187])); good=(im[...,3]>240)&(X>c+4)&(X<c+44)&(yy>330)&(yy<430)&~t&(v>185)&(im[...,0]-im[...,2]>12)
        i=nd.distance_transform_edt(~good,return_distances=False,return_indices=True); a[t]=np.dstack([nd.gaussian_filter(im[...,k][tuple(i)],2.5) for k in range(3)]+[np.full((H,W),255.)])[t]
        s=(X>150)&(X<c-3)&(yy>375)&(yy<450)&(im[...,3]>240)&(v>170); skin=np.median(im[...,:3][s if s.sum()>60 else good],0)
        a[...,3]=np.where(z,a[...,3]*np.clip(X-cut+.9,0,1),a[...,3])       # nothing left of the cheek line
        miss=np.zeros(H); miss[ys]=nd.gaussian_filter1d((~ok).astype(float),1.5); miss[372:471]=1; miss[500:]=0; k=np.clip(1.9-np.abs(X-(c+1.4)),0,1)*np.clip(miss*1.5,0,1)[:,None]; a[...,:3]=a[...,:3]*(1-k[...,None])+np.array(INK)*k[...,None]; a[...,3]=np.maximum(a[...,3],k*255)
        e=ear(skin,right); base=np.where(e[...,3:]>0,e,base)
    k=a[...,3:]/255; b=base[...,3:]/255; o=k+b*(1-k); rgb=(a[...,:3]*k+base[...,:3]*b*(1-k))/np.maximum(o,1e-4); Image.fromarray(np.dstack([rgb,o*255]).clip(0,255).astype('uint8')).save(f,optimize=True); return f
if __name__=='__main__':
    fs=[f for f in sorted(glob.glob('project/art/people/female/face_*.png')) if 'iris' not in f]
    with ProcessPoolExecutor(2) as ex: print(len(list(ex.map(do,fs))),'faces')
