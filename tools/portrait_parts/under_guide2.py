"""Second step for figures whose first paint became shorts: borrow the adult trousers, warped, as the guide."""
import json, numpy as np
from PIL import Image
from scipy import ndimage as nd
bgc=np.array([238,239,243.])
load=lambda p: np.asarray(Image.open(p).convert('RGB')).astype(float)
def mask(a,bg):
    near=(np.abs(a-bg).max(2)<22)|((a.min(2)>222)&(np.ptp(a,axis=2)<14)); lab,_=nd.label(near[:1100]); sz=nd.sum(near[:1100],lab,range(1,lab.max()+1))
    b=np.zeros(a.shape[:2],bool); b[:1100]=np.isin(lab,1+np.where(sz>2500)[0]); return ~b
def ext(m,y,lo=150,hi=640):
    x=np.where(m[y,lo:hi])[0]+lo; return x.min(),x.max()
def crotch(m,y0):
    for y in range(y0,900):
        L,R=ext(m,y); r=np.where(~m[y,L:R])[0]
        if len(r)>6: return y,L+int(r.mean())
A=load('art/raw/batch9b_hidden_cloth/UND-f-adult_0.jpg'); Am=mask(A,np.median(A[640:700,20:120],axis=(0,1)))
ac,acx=crotch(Am,640); print('adult crotch',ac,acx,ext(Am,600)); out=[]
for n in ('m_c1','f_youth'):
    g=load('art/raw/guides/und_%s.png'%n); gm=mask(g,bgc); yb=467 if n=='m_c1' else 492
    gc,gcx=crotch(gm,yb+190); print(n,gc,gcx,ext(gm,gc)); ab=492; o=g.copy(); end=gc+46
    T0=ext(gm,yb+60); T1=ext(gm,end+4)
    for y in range(yb,end):
        yi=int(round(ab+(y-yb)*(ac-ab)/(gc-yb) if y<=gc else ac+(y-gc))); L,R=ext(Am,yi)
        if y<yb+60: l,r=ext(gm,y)
        else:
            u=(y-yb-60)/(end+4-yb-60); l=T0[0]+(T1[0]-T0[0])*u; r=T0[1]+(T1[1]-T0[1])*u+14*np.sin(np.pi*u)
        xs=np.arange(int(l),int(r)+1); mid=gcx
        sx=np.where(xs<mid,L+(xs-l)*(acx-L)/(mid-l),acx+(xs-mid)*(R-acx)/(r-mid)); px=A[yi,np.clip(np.round(sx).astype(int),0,831)]
        w=1.0 if y<gc else 1-(y-gc)/46
        row=np.tile(bgc,(832,1)); row[xs]=px; z=slice(150,640); o[y,z]=row[z]*w+g[y,z]*(1-w)
    yy,xx=np.mgrid[0:1216,0:832]; cl=(np.ptp(o,axis=2)<60)&(o.min(2)>70)&(yy>gc-60)&(yy<gc+190)&~((np.abs(o-bgc).max(2)<16)); k=np.clip((yy-gc+60)/60,0,1)[...,None]
    lum=o.mean(2,keepdims=True); tone=lum*np.array([.93,1.01,1.07]); o=np.where(cl[...,None],o*(1-k)+tone*k,o)
    from PIL import ImageDraw
    im=Image.fromarray(o.clip(0,255).astype('uint8')); d=ImageDraw.Draw(im); m2=mask(np.asarray(im).astype(float),bgc)
    pts=[ext(m2,y) for y in range(yb,end+2,8)]
    for side in(0,1): d.line([(p[side],yb+8*i) for i,p in enumerate(pts)],fill=(20,18,26),width=5)
    o=np.asarray(im).astype(float)
    Image.fromarray(o.clip(0,255).astype('uint8')).save('art/raw/guides/und2_%s.png'%n); out.append(o)
Image.fromarray(np.hstack([x[380:1000,150:650] for x in out]).clip(0,255).astype('uint8')).save(('/tmp/u3.jpg'))
p='art/batches/batch9b_hidden_cloth.json'; b=json.load(open(p))
for i,k,n in (('UND-m','UND-m-2','m_c1'),('UND-f-youth','UND-f-youth-2','f_youth')):
    q=dict([x for x in b['jobs'] if x['id']==i][0]); q.update(id=k,init_image='art/raw/guides/und2_%s.png'%n,strength=.42,seed=q['seed']+50); q['neg_extra']+=', shorts, layered shorts, horizontal seam, hem at thigh, epaulettes'; b['jobs']=[x for x in b['jobs'] if x['id']!=k]+[q]
json.dump(b,open(p,'w'),indent=1)
