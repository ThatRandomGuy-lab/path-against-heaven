# Female fighting figure (DESIGN/18): slims the repainted male figure around its spine, keeping the pose, and maps
# the rig's cuts and pivots through the same warp, so all animations fit. Run from the repo root.
import json, copy, sys, numpy as np
from PIL import Image
SRC='art/raw/batch8e_fighter_test/FIG-m-p1b_0.jpg'
Y =[0,   60, 200, 235, 300, 400, 455, 520, 620, 700, 860, 1000,1216]   # source rows
F =[.94, .94,.92, .80, .78, .74, .76, .86, .90, .88, .86, .86, .88]     # width kept at that row
A =[430, 430,425, 425, 420, 412, 410, 405, 405, 405, 405, 400, 400]     # spine x at that row
# two builds: 'youth' (ages 15-17, slender) and 'adult' (18+, fuller figure). Both wear the same closed robe.
BUILD=sys.argv[1] if len(sys.argv)>1 else 'adult'
if BUILD=='adult': F=[.94,.94,.92,.84,.86,.78,.76,.94,1.0,.97,.90,.86,.88]
SY=.965; FOOT=1185                                                     # a little shorter, feet stay on the ground
f=lambda y:np.interp(y,Y,F); ax=lambda y:np.interp(y,Y,A)
def fwd(x,y): return (ax(y)+(x-ax(y))*f(y), FOOT-(FOOT-y)*SY)
def warp(im):
    a=np.asarray(im.convert('RGB')).astype(np.float32); H,W=a.shape[:2]; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    sy=np.clip(FOOT-(FOOT-yy)/SY,0,H-1.001); sx=ax(sy)+(xx-ax(sy))/f(sy)
    out=(sx<0)|(sx>W-1.001); sx=np.clip(sx,0,W-1.001); x0=sx.astype(int); y0=sy.astype(int); u=(sx-x0)[...,None]; v=(sy-y0)[...,None]
    r=(a[y0,x0]*(1-u)+a[y0,x0+1]*u)*(1-v)+(a[y0+1,x0]*(1-u)+a[y0+1,x0+1]*u)*v; r[out]=a[4,4]; return Image.fromarray(r.astype('uint8'))
def rig(j):
    j=copy.deepcopy(j); m=lambda p:[round(c) for c in fwd(*p)]
    for p in j['parts'].values():
        if 'poly' in p: p['poly']=[m(q) for q in p['poly']]
        old=p['pivot']; p['pivot']=m(old)
        if 'offset' in p: p['offset']=[round(p['offset'][0]*.80),p['offset'][1]]
        if 'attach' in p: p['attach']['at']=m(p['attach']['at'])
    j['clear']=[[m(q) for q in c] for c in j.get('clear',[])]; return j
if __name__=='__main__':
    warp(Image.open(SRC)).save('art/raw/guides/fighter_f_%s.png'%BUILD)
