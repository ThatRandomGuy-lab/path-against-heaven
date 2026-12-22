# Fighting-figure guide (DESIGN/18): recolours the rig's source picture in place, so the pose and the rig's cuts
# stay valid. Run from the repo root; writes art/raw/guides/fighter_xuanji.png.
import numpy as np
from PIL import Image, ImageDraw
im=Image.open('art/raw/batch0/RIG-M-inner_0.jpg').convert('RGB'); W,H=im.size
BG=(240,240,243); ink=(22,20,30)
def poly(*ps):
    m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m)
    for p in ps: d.polygon(p,fill=255)
    return np.asarray(m)>0
a=np.asarray(im).astype(float); mx,mn=a.max(2),a.min(2); lum=a@np.array([.3,.59,.11])
bgm=(mn>222)&(mx-mn<14); skin=(a[...,0]-a[...,2]>28)&(a[...,0]>95)
def tint(m,cols,lo,hi):
    l=np.clip((lum-lo)/(hi-lo),0,1); xs=np.linspace(0,1,len(cols))
    for i in range(3): a[...,i]=np.where(m,np.interp(l,xs,[c[i] for c in cols]),a[...,i])
jade=[(14,44,40),(38,112,96),(74,162,138),(120,200,176)]; cream=[(120,122,130),(190,190,196),(232,232,236)]; blue=[(14,18,44),(40,58,120),(60,86,160),(150,190,240)]
arm=poly([(455,215),(610,225),(612,430),(560,560),(500,560),(520,420),(455,320)],[(300,235),(350,235),(330,440),(290,560),(262,575),(255,540),(300,400)])
tint(arm&skin,jade,60,235)
tint(poly([(500,535),(566,535),(556,588),(498,588)],[(250,560),(292,560),(290,592),(250,592)])&skin,[(20,18,24),(60,56,66)],60,235)
tint(poly([(295,185),(520,185),(520,432),(295,432)])&~bgm&~skin&(lum>75),jade,60,215)
tint(poly([(285,500),(445,500),(445,690),(285,690)])&~bgm&~skin&(lum>75)&(lum<205),jade,60,215)
tint(poly([(235,560),(610,560),(610,905),(235,905)])&~bgm&~skin&(lum>38)&~poly([(285,500),(445,500),(445,690),(285,690)]),cream,38,140)
hair=poly([(290,25),(470,5),(530,110),(530,232),(440,215),(420,190),(300,200)])&(lum<95)&~bgm
tint(hair,blue,8,95)
im=Image.fromarray(a.astype('uint8')); d=ImageDraw.Draw(im)
d.polygon([(446,150),(480,120),(534,150),(536,222),(505,222),(470,200)],fill=BG)      # loose back hair gives way
pony=[(436,62),(470,34),(530,34),(590,70),(632,132),(652,212),(628,196),(600,152),(560,116),(512,96),(456,92)]
d.polygon(pony,fill=blue[1]); d.line(pony+[pony[0]],fill=ink,width=4); d.line([(470,56),(540,66),(600,118),(636,180)],fill=blue[3],width=5)
d.rectangle((428,58,448,92),fill=(230,230,235),outline=ink,width=3)
d.line([(392,212),(352,300),(330,430)],fill=(240,240,240),width=13); d.line([(384,212),(344,300),(322,430)],fill=ink,width=3); d.line([(400,214),(360,300),(338,430)],fill=ink,width=3)
d.polygon([(130,1120),(700,1120),(700,1216),(130,1216)],outline=None) if False else None
im.save('art/raw/guides/fighter_xuanji.png')
