# Guides for the village clothes of the fighters (L2 art): the approved figure in its own pose, with embroidery, metal and
# wrist guards taken off and a crossed collar, cloth sash and wrist wraps drawn on. Cloth stays teal, so the game can
# give it any colour. Trousers and boots are untouched. Run from the repo root; writes art/raw/guides/fvill_<rig>.png.
import json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
INK=(20,18,26); SASH=(122,88,60); SASHD=(84,58,40); WRAP=(206,190,160); WRAPD=(158,140,112); CREAM=(232,224,204)
R=dict(
 m_c1=dict(front=[(392,232),(426,252),(388,330),(376,436),(318,436),(326,300)],belt=[(318,434),(484,438),(499,508),(284,502)],near=[(446,208),(430,240),(392,300),(352,360),(330,434)],far=[(398,232),(380,262),(362,300)],wrap=520,back=505),
 f_adult=dict(front=[(394,262),(434,288),(410,424),(338,424),(336,296)],belt=[(318,452),(478,452),(484,492),(312,494)],near=[(446,244),(432,274),(398,320),(362,380),(346,452)],far=[(400,268),(384,292),(368,330)],wrap=522,back=530),
 f_youth=dict(front=[(392,262),(428,286),(404,428),(330,428),(334,296)],belt=[(318,462),(474,466),(478,520),(302,512)],near=[(446,244),(430,274),(394,322),(358,386),(338,462)],far=[(398,268),(382,292),(366,330)],wrap=522,back=530))
def make(rig):
    J=json.load(open(f'tools/portrait_parts/figures/{rig}.json')); c=R[rig]; im=Image.open(J['source']).convert('RGB'); W,H=im.size; a=np.asarray(im).astype(np.float32); yy,xx=np.mgrid[0:H,0:W]
    def poly(*ps):
        m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m)
        for p in ps: d.polygon([tuple(q) for q in p],fill=255)
        return np.asarray(m)>0
    h,s,v=np.moveaxis(np.asarray(im.convert('HSV')).astype(np.float32)/255,2,0); M=J['masks']; bg=np.abs(a-a[4,4]).max(2)<18; lab,_=nd.label(bg); sz=nd.sum(bg,lab,range(1,lab.max()+1)); bg=np.isin(lab,1+np.where(sz>1500)[0]); fig=~bg
    teal=(h>.4)&(h<.52)&(s>.38)&(v<.7)&(v>.2); top=J['pivots']['arm_up_front'][1]-50
    cloth=(poly(M['arm'],M['apron'])|((yy>top)&(yy<J['belt_y']+6)&(xx>270)&(xx<600)))&fig&(yy<720); inner=nd.binary_erosion(fig,iterations=6)
    light=((v>.5)&(s<.42))|((h>.38)&(h<.55)&(v>.68)); hole=cloth&inner&nd.binary_dilation(light,iterations=3)&~poly(M['hand']); hole|=poly(c['front'])&inner&~teal; hole|=poly(M['apron'])&inner&~teal
    ok=teal&~nd.binary_dilation(light,iterations=4)&cloth; iy,ix=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True); a[hole]=a[iy,ix][hole]
    big=nd.binary_dilation(hole,iterations=5)&cloth&inner; dark=nd.uniform_filter((v<.24).astype(np.float32),5)>.5   # calm, larger tones; only two of them
    t=nd.gaussian_filter(np.where(cloth&inner,a.sum(2),0),9)/np.maximum(nd.gaussian_filter((cloth&inner).astype(np.float32),9),1e-3); lo,hi=(np.median(a[ok&(a.sum(2)<np.median(a[ok].sum(1)))],0),np.median(a[ok&(a.sum(2)>=np.median(a[ok].sum(1)))],0)); two=np.where((t>(lo.sum()*.6+hi.sum()*.4))[...,None],hi,lo); keep=big&~(dark&~hole); a[keep]=two[keep]
    wraps=[(poly(M['cuff'])|poly(M['arm']))&(yy>c['wrap'])&~poly(M['hand']),poly(M['back_arm'])&(yy>c['back'])&(yy<J['pivots']['hand_front'][1]-2)]
    for w in wraps: w=nd.binary_erosion(w&fig,iterations=4); a[w]=WRAP
    im=Image.fromarray(a.clip(0,255).astype('uint8')); d=ImageDraw.Draw(im)
    for w in wraps:
        ys=np.where((w&fig).any(1))[0]
        for y in range(ys.min()+12,ys.max(),19):
            x=np.where((w&fig)[y])[0]
            if len(x)>14: d.line([(x.min()+4,y-6),(x.max()-4,y+8)],fill=WRAPD,width=4)
    ap=[tuple(p) for p in M['apron']]; d.line(ap[1:]+[ap[0]],fill=INK,width=6,joint='curve')
    b=[tuple(p) for p in c['belt']]; d.polygon(b,fill=SASH); d.line(b+[b[0]],fill=INK,width=6,joint='curve'); (x0,y0),(x1,y1),(x2,y2),(x3,y3)=b
    for t in (.3,.6,.82): d.line([(x0+(x3-x0)*t+8,y0+(y3-y0)*t),((x0+x1)/2,(y0+y3)/2+(t-.5)*46+8),(x1+(x2-x1)*t-8,y1+(y2-y1)*t-6)],fill=SASHD,width=4,joint='curve')
    kx,ky=x0+38,(y0+y3)//2+8
    for dx,l in ((-6,120),(26,150)): t=[(kx+dx-8,ky),(kx+dx+10,ky),(kx+dx+16,ky+l),(kx+dx-12,ky+l-8)]; d.polygon(t,fill=SASH); d.line(t+[t[0]],fill=INK,width=5,joint='curve'); d.line([(kx+dx+2,ky+14),(kx+dx+3,ky+l-14)],fill=SASHD,width=3)
    d.ellipse((kx-20,ky-17,kx+36,ky+19),fill=SASH,outline=INK,width=5)
    for l,w in ((c['far'],17),(c['near'],20)): d.line(l,fill=INK,width=w+9,joint='curve'); d.line(l,fill=CREAM,width=w,joint='curve')
    im.save(f'art/raw/guides/fvill_{rig}.png')
if __name__=='__main__': [make(r) for r in R]
