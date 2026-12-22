"""Guides for the hidden trousers (batch 9b): wipes arms, panel and belt ends from a fighter painting."""
import json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
S='/tmp/'
sheet=Image.new('RGB',(832*3,1216))
for i,n in enumerate(('m_c1','f_adult','f_youth')):
    j=json.load(open('tools/portrait_parts/figures/%s.json'%n)); im=Image.open(j['source']).convert('RGB'); a=np.asarray(im).astype(int); bg=tuple(a[4,4])
    fig=nd.binary_opening((np.abs(a-a[4,4]).max(2)>24),iterations=2)
    ab=max(p[1] for p in j['masks']['apron']); bb=j['belt_bottom'] if 'belt_bottom' in j else j['belt_y']+60
    # legs just below apron and hand
    hb=max(p[1] for k in('hand','back_arm') for p in j['masks'][k]); y1=int(max(ab,hb))+14
    lab,_=nd.label(fig[y1]); xs=np.where(fig[y1])[0]; L,R=xs.min(),xs.max()
    arm=Image.new('L',im.size); ad=ImageDraw.Draw(arm)
    for k in('arm','cuff','hand','back_arm'): ad.polygon([tuple(p) for p in j['masks'][k]],fill=255)
    am=np.asarray(arm)>0; yb=int(bb); xb=np.where((fig&~am)[yb-12])[0]; wl,wr=xb.min(),xb.max()
    print(n,'belt',yb,wl,wr,'legs',y1,L,R)
    d=ImageDraw.Draw(im); c=tuple(j['cloth']); dk=tuple(int(v*.72) for v in c); ink=(20,18,26)
    # wipe everything between belt and y1, and the hanging arms above it
    d.rectangle((0,yb,832,y1),fill=bg)
    m=np.asarray(arm.filter(__import__('PIL.ImageFilter',fromlist=['x']).MaxFilter(9)))>0
    aa=np.asarray(im).copy(); mm=m&(np.arange(1216)[:,None]>yb-70)&((np.arange(832)[None]<wl)|(np.arange(832)[None]>wr)); aa[mm]=bg; im=Image.fromarray(aa); d=ImageDraw.Draw(im)
    t=np.linspace(0,1,24); e=t**.8
    le=[(wl+(L-wl)*v,yb+(y1-yb)*u) for u,v in zip(t,e)]; hipx=14*np.sin(np.pi*t)
    re=[(wr+(R-wr)*v+h,yb+(y1-yb)*u) for u,v,h in zip(t,e,hipx)]
    d.polygon(le+re[::-1],fill=c); 
    cx=(j['pivots']['thigh_front'][0]+j['pivots']['thigh_back'][0])/2-8; cr=y1+18
    d.polygon([(cx+6,yb+70),(cx+30,y1),(cx+4,cr),(cx-34,y1),(cx-10,yb+110)],fill=dk)
    d.line(le,fill=ink,width=5); d.line(re,fill=ink,width=5); d.line([(cx-6,yb+4),(cx,yb+90),(cx-2,cr)],fill=ink,width=3)
    for q in ((wl+22,yb+8,wl+4,yb+80),(wr-20,yb+8,wr-2,yb+90),(cx+40,yb+6,cx+52,yb+70)): d.line(q,fill=dk,width=6)
    a2=np.asarray(im).copy(); near=np.abs(a2.astype(int)-np.array(bg)).max(2)<14; yy,xx=np.mgrid[0:1216,0:832]
    if n=='m_c1':
        P=Image.new('L',im.size); ImageDraw.Draw(P).polygon([(400,738),(393,770),(390,850),(362,884),(346,918),(480,918),(470,885),(447,828),(418,745)],fill=255); near|=(np.asarray(P)>0)&(a2.min(2)>95)
    if n=='f_adult': near|=(xx>R-2)&(yy>y1)&(yy<y1+110)
    near|=(yy>j['shadow_y'])&(a2.min(2)>150)
    a2[near]=(238,239,243); im=Image.fromarray(a2)
    im.save('art/raw/guides/und_%s.png'%n); sheet.paste(im,(832*i,0))
sheet.crop((0,250,2496,1000)).resize((1660,500)).save(S+'sh/und.jpg',quality=88)
