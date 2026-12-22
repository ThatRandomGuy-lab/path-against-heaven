# Cuts the painted houses and the sheet of small pieces into kit parts (DESIGN/21 L1.5). Run from the repo root.
# Writes project/art/buildings/<set>/<part>.png and parts.json (size and anchor of every part, in painting px).
import sys, os, json, numpy as np
sys.path.insert(0,'tools/building_parts')
from PIL import Image
from scipy import ndimage as nd
from guide_house import *
SRC='art/raw/batch10b_buildings/%s_0.jpg'; OUT='project/art/buildings'
def key(path,speck=260):
    a=np.asarray(Image.open(path).convert('RGB')).astype(np.float32); ex=a[...,1]-np.maximum(a[...,0],a[...,2])
    bg=ex>70; lab,c=nd.label(bg); s=nd.sum(bg,lab,range(1,c+1)); big=np.isin(lab,1+np.where(s>speck)[0])      # moss on a stone is not backdrop
    al=1-np.clip(nd.gaussian_filter(nd.binary_dilation(big,iterations=1).astype(np.float32),.8),0,1)
    near=nd.binary_dilation(big,iterations=4); lim=np.maximum(a[...,0],a[...,2]); a[...,1]=np.where(near,np.minimum(a[...,1],lim+2),a[...,1])
    return np.dstack([a,al*255]).astype('uint8')
meta={}
def save(st,name,a,x0,y0,x1,y1,ax,ay):
    os.makedirs(f'{OUT}/{st}',exist_ok=True); x0,y0=max(x0,0),max(y0,0); im=Image.fromarray(a[y0:y1,x0:x1]); im.save(f'{OUT}/{st}/{name}.png')
    meta.setdefault(st,{})[name]=dict(size=list(im.size),anchor=[ax-x0,ay-y0])
def house(st,wallsrc,roofsrc):
    a=key(SRC%wallsrc).copy(); x1=X0+BAY*N; top=WALL_T-6; low=BASE_B+16
    for i,k in enumerate(['plain','window','door','window2','plain2']): save(st,'bay_'+k,a,X0+BAY*i,top,X0+BAY*(i+1),low,X0+BAY*i,WALL_B)
    save(st,'end_l',a,X0-34,top,X0,low,X0,WALL_B); save(st,'end_r',a,x1,top,x1+34,low,x1,WALL_B)
    r=key(SRC%roofsrc).copy(); cut=EAVE+16; rr=r.copy(); rr[cut:]=0
    save(st,'roof_l',rr,X0-OVER-20,130,X0+BAY,cut,X0,WALL_B)
    for i in (1,2,3): save(st,'roof_m%d'%i,rr,X0+BAY*i,130,X0+BAY*(i+1),cut,X0+BAY*i,WALL_B)
    save(st,'roof_r',rr,x1-BAY,130,x1+OVER+20,cut,x1-BAY,WALL_B)
def props():
    a=key(SRC%'PROPS-village-0',12); m=nd.binary_dilation(a[...,3]>100,iterations=3); lab,c=nd.label(m); names={'gate':(270,420),'lantern':(698,180),'sign':(914,200),'fence':(760,500),'well':(1075,540),'barrel':(112,725),'bench':(435,700),'crate':(1040,740)}
    for n,(x,y) in names.items():
        iy,ix=nd.distance_transform_edt(lab==0,return_distances=False,return_indices=True)[:,y,x]; l=lab[iy,ix]; sl=nd.find_objects(lab)[l-1]; b=a.copy(); b[lab!=l]=0
        if n=='barrel':   # it came out lantern red: old wood instead
            h=np.asarray(Image.fromarray(b[...,:3]).convert('HSV')).copy(); red=(h[...,1]>120)&((h[...,0]<20)|(h[...,0]>240)); h[...,0][red]=18; h[...,1][red]=(h[...,1][red]*.55).astype('uint8'); h[...,2][red]=(h[...,2][red]*.72).astype('uint8'); b[...,:3]=np.asarray(Image.fromarray(h,'HSV').convert('RGB'))
        y0,y1,x0,x1=sl[0].start,sl[0].stop,sl[1].start,sl[1].stop; hang=n in('lantern','sign')
        save('village',n,b,x0,y0,x1,y1,(x0+x1)//2,y0+3 if hang else y1-4)
house('tile','HOUSE2-village-1','HOUSE2-village-1'); house('thatch','HOUSE2-thatch-1','HOUSE2-thatch-0'); props()
json.dump(meta,open(f'{OUT}/parts.json','w'),indent=1); print({k:list(v) for k,v in meta.items()})
