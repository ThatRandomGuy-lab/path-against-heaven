# Second-pass guides (DESIGN/21 L1.5): shadows, wear, a lattice door and straw go into the guide, because the painter
# keeps what it is given and adds little by itself. Also the sheet of small pieces. Run from the repo root.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from guide_house import *
R=np.random.default_rng(3); INKC=INK
def shade(im):
    a=np.asarray(im).astype(np.float32); g=(a[...,1]-np.maximum(a[...,0],a[...,2]))>60; yy,xx=np.mgrid[0:H,0:W]; m=np.ones((H,W),np.float32)
    wall=(yy>EAVE)&(yy<WALL_B); m[wall]=(.62+.38*np.clip((yy-EAVE-10)/95.,0,1))[wall]            # shadow under the eaves
    roof=(yy>RIDGE+8)&(yy<=EAVE); m[roof]=(1.12-.34*(yy-RIDGE)/(EAVE-RIDGE))[roof]
    base=(yy>=WALL_B); m[base]=.92
    n=np.asarray(Image.fromarray((R.random((H//16,W//16))*255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(np.float32)/255
    m*=.9+.2*n; out=a*m[...,None]; out[...,2]+=(1-np.clip(m,0,1))*26; out[g]=GREEN
    return Image.fromarray(np.clip(out,0,255).astype('uint8'))
def door(d,c):
    m=W//2; d.rectangle((m-74,WALL_T+28,m+74,WALL_B),fill=c['wood'],outline=INKC,width=4)
    for s in (-1,1):
        x0,x1=sorted((m+s*3,m+s*68)); d.rectangle((x0,WALL_T+34,x1,WALL_B),fill=c['wood'],outline=c['dark'],width=5)
        d.rectangle((x0+9,WALL_T+44,x1-9,WALL_T+134),fill=(250,226,170),outline=c['dark'],width=4)
        for x in range(x0+20,x1-10,12): d.line((x,WALL_T+46,x,WALL_T+132),fill=c['dark'],width=3)
        for y in (WALL_T+66,WALL_T+89,WALL_T+112): d.line((x0+10,y,x1-10,y),fill=c['dark'],width=3)
        d.rectangle((x0+10,WALL_T+148,x1-10,WALL_B-14),outline=c['dark'],width=4)
def village():
    im=Image.open('art/raw/batch10b_buildings/HOUSE-village-1_0.jpg').convert('RGB'); door(ImageDraw.Draw(im),STYLES['village']); return shade(im)
def thatch():
    im=Image.open('art/raw/batch10b_buildings/HOUSE-thatch-0_0.jpg').convert('RGB'); d=ImageDraw.Draw(im); L,Rr=X0-OVER,X0+BAY*N+OVER
    roof=[(L-4,EAVE+2),(L+30,EAVE-60),(L+HIP-34,RIDGE+46),(L+HIP+6,RIDGE-8),(L+HIP+40,RIDGE-26),(Rr-HIP-40,RIDGE-26),(Rr-HIP-6,RIDGE-8),(Rr-HIP+34,RIDGE+46),(Rr-30,EAVE-60),(Rr+4,EAVE+2)]
    d.rectangle((0,0,W,WALL_T+4),fill=GREEN); d.polygon(roof,fill=(204,164,92)); q=Image.new('L',(W,H),0); ImageDraw.Draw(q).polygon(roof,fill=255)
    t=Image.new('RGB',(W,H),(204,164,92)); e=ImageDraw.Draw(t); cx=W/2
    for row in range(5):                                                                              # five overlapping layers of straw
        y0=RIDGE-26+row*56; y1=y0+74
        for x in range(L-20,Rr+20,5):
            j=R.integers(-12,12); f=max(0,abs(x-cx)-BAY*2.2)/BAY*np.sign(x-cx)*22; col=[(228,192,120),(204,164,92),(170,130,68),(140,104,56),(214,178,104)][R.integers(0,5)]
            e.line((x,y0,x+f+R.integers(-3,4),y1+j),fill=col,width=4)
        for x in range(L-20,Rr+20,9): e.line((x,y1-6,x+2,y1+R.integers(2,12)),fill=(112,80,42),width=4)
    im.paste(t,(0,0),q); d.line(roof+[roof[0]],fill=INKC,width=6); d.rectangle((L+HIP+34,RIDGE-34,Rr-HIP-34,RIDGE-6),fill=(150,112,62),outline=INKC,width=4)
    for x in range(L+HIP+70,Rr-HIP-40,90): d.line((x-14,RIDGE-34,x+14,RIDGE-6),fill=(84,56,32),width=6); d.line((x+14,RIDGE-34,x-14,RIDGE-6),fill=(84,56,32),width=6)
    for x in range(L,Rr,7): d.line((x,EAVE-4,x+1,EAVE+R.integers(4,16)),fill=(150,112,58),width=4)
    door(d,STYLES['thatch']); return shade(im)
def props():
    im=Image.new('RGB',(W,H),GREEN); d=ImageDraw.Draw(im); w,dk,st,tl=(112,72,46),(58,36,26),(150,146,140),(92,104,122)
    def box(x0,y0,x1,y1,f,k=5): d.rectangle((x0,y0,x1,y1),fill=f,outline=INKC,width=k)
    for x in (70,170,370,470): box(x,250,x+30,560,w); box(x-12,548,x+42,580,st)                        # village gate
    box(60,220,512,256,w); box(150,150,420,180,w); box(215,176,355,250,(60,44,40)); 
    d.polygon([(130,152),(170,84),(400,84),(440,152)],fill=tl,outline=INKC); d.polygon([(22,222),(60,176),(140,176),(140,222)],fill=tl,outline=INKC); d.polygon([(550,222),(512,176),(432,176),(432,222)],fill=tl,outline=INKC)
    for x in range(610,910,58): box(x,420,x+18,580,w,4)                                               # fence, one bay repeats
    box(600,450,920,466,w,4); box(600,520,920,536,w,4)
    box(690,90,706,130,dk,3); d.ellipse((640,120,756,240),fill=(196,40,36),outline=INKC,width=5); box(672,110,724,126,(214,170,80),3); box(672,234,724,250,(214,170,80),3); d.line((698,250,698,300),fill=(214,170,80),width=8)   # lantern
    box(820,110,1010,130,w,4); d.line((850,130,850,160),fill=INKC,width=4); d.line((980,130,980,160),fill=INKC,width=4); box(832,158,998,250,(146,96,56)); box(848,174,982,234,(166,114,68),3)   # hanging sign, left blank
    d.ellipse((980,480,1170,540),fill=st,outline=INKC,width=5); box(980,510,1170,590,st); d.ellipse((1000,490,1150,530),fill=(30,40,56),outline=INKC,width=4)   # well
    box(990,330,1008,510,w,4); box(1142,330,1160,510,w,4); d.polygon([(962,340),(1010,280),(1140,280),(1188,340)],fill=(196,156,90),outline=INKC); box(1000,380,1150,396,dk,3)
    for x,y,f in ((70,660,(150,100,60)),(170,660,(130,86,52))): d.ellipse((x,y,x+84,y+130),fill=f,outline=INKC,width=5); d.line((x+4,y+42,x+80,y+42),fill=dk,width=6); d.line((x+4,y+88,x+80,y+88),fill=dk,width=6)   # barrels
    box(310,690,560,712,w); box(330,712,352,790,w,4); box(518,712,540,790,w,4)                          # bench
    d.polygon([(640,780),(660,690),(860,690),(880,780)],fill=(186,150,96),outline=INKC); d.line((650,735,870,735),fill=dk,width=5)   # basket
    box(950,690,1130,790,(140,92,56)); d.line((950,740,1130,740),fill=INKC,width=4); d.line((1040,690,1040,790),fill=INKC,width=4)   # crate
    return shade_soft(im)
def shade_soft(im):
    a=np.asarray(im).astype(np.float32); g=(a[...,1]-np.maximum(a[...,0],a[...,2]))>60; n=np.asarray(Image.fromarray((R.random((H//14,W//14))*255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(np.float32)/255
    a*=(.84+.3*n)[...,None]; a[g]=GREEN; return Image.fromarray(np.clip(a,0,255).astype('uint8'))
if __name__=='__main__':
    village().save('art/raw/guides/house2_village.png'); thatch().save('art/raw/guides/house2_thatch.png'); props().save('art/raw/guides/village_props.png')
