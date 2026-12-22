# Check sheet of the two base heads in several hair colours (DESIGN/21 L1.2). Run from the repo root.
import numpy as np
from PIL import Image
from scipy import ndimage as nd
SRC='art/raw/batch10a_people_kit/%s_0.jpg'
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def look(p,hair,bg):
    a=np.asarray(Image.open(p).convert('RGB')).astype(np.float32); ex=a[...,1]-np.maximum(a[...,0],a[...,2])
    lab,c=nd.label(ex>38); size=nd.sum(ex>38,lab,range(1,c+1)); back=np.isin(lab,1+np.where(size>1500)[0])   # a shine spot is not backdrop
    g=nd.gaussian_filter(nd.binary_dilation(back,iterations=2).astype(np.float32),1.0)
    h=np.asarray(Image.fromarray(a.astype('uint8')).convert('HSV')).astype(np.float32)/255
    k=ss(.5,.53,h[...,0])*(1-ss(.72,.75,h[...,0]))*ss(.2,.32,h[...,1])
    inside=nd.binary_fill_holes(nd.binary_closing(k>.5,iterations=14))&~back; shine=inside&(h[...,0]>.13)&(h[...,0]<.56)&(h[...,1]>.06)&(h[...,2]>.5)
    k=np.maximum(k,nd.gaussian_filter(nd.binary_dilation(shine,iterations=2).astype(np.float32),.7)*inside)
    c=np.clip(np.array(hair)*(.35+1.5*h[...,2:3])*255,0,255); near=nd.binary_dilation(back,iterations=5)
    a[...,1]=np.where(near,np.minimum(a[...,1],np.maximum(a[...,0],a[...,2])),a[...,1])
    a=a*(1-k[...,None])+c*k[...,None]
    return Image.fromarray(np.clip(a*(1-g[...,None])+np.array(bg)*g[...,None],0,255).astype('uint8'))
if __name__=='__main__':
    m,f=SRC%'KIT-m-tied-c',SRC%'KIT-f-tied-1'; A,B=(214,200,176),(196,206,204)
    o=Image.new('RGB',(4*480+30,702),(40,36,34))
    for i,r in enumerate([look(m,(.15,.14,.18),A),look(m,(.36,.22,.14),B),look(f,(.15,.14,.18),A),look(f,(.42,.13,.1),B)]): o.paste(r.resize((480,702),Image.LANCZOS),(i*490,0))
    o.save('DESIGN/shots/kit/base_heads.jpg',quality=90)
