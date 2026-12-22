# Cuts the second round of portrait paintings (L2 art) with the same rules as kit_cut.py. Run from the repo root.
import sys
from functools import partial
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0,'tools/portrait_parts')
from kit_cut import *
R='art/raw/batch11a_people_kit2/%s_0.jpg'
def calm_mouth(im):
    a=np.asarray(im).astype(int); d=ImageDraw.Draw(im); d.polygon([(372,676),(496,676),(500,716),(434,728),(370,716)],fill=tuple(a[668,434]))
    d.line([(394,698),(434,696),(476,698)],fill=(60,32,30),width=4,joint='curve'); d.line([(418,722),(450,722)],fill=(214,160,140),width=3); return im
def ticks(ls,im):
    """Paints loose hairs over with the skin next to them."""
    a=np.asarray(im).astype(int); d=ImageDraw.Draw(im)
    for x0,y0,x1,y1 in ls: d.line([(x0,y0),(x1,y1)],fill=tuple(int(v) for v in a[y0,x0+16]),width=13)
    return im
FACES=[('male','calm_youth','KIT2-m-youth-calm',None),('male','rough_youth','KIT2-m-youth-stern',partial(ticks,[(301,398,303,434),(551,404,533,434)])),('female','calm_youth','KIT2-f-youth-calm',None),('female','proud_youth','KIT2-f-youth-proud',partial(ticks,[(300,408,281,452)])),
 ('male','sharp','KIT2-m-sharp-2',calm_mouth),('male','gentle','KIT2-m-gentle',partial(ears,'art/raw/batch12b_ageing_men/AGE-m-gentle-middle_0.jpg')),('female','gentle','KIT2-f-gentle',None),('female','plain','KIT2-f-plain',None)]
HAIR=[('male','high_tail','KIT2-m-high',1000,'tail'),('male','long_loose','KIT2-m-loose',1216,'long'),('male','wild','KIT2-m-wild-2',1000,'long',255,True),
 ('female','high_tail','KIT2-f-high',1216,'tail'),('female','bun_half','KIT2-f-bunhalf',1216,'long'),('female','wavy','KIT2-f-wavy',1216,'long')]
def do(t):
    if len(t)==4: g,i,f,fix=t; face(g,i,Pic(R%f,fix),smooth='youth' in i or f=='KIT2-f-gentle')
    else: g,i,f,low,back=t[:5]; hair(g,i,Pic(R%f),low=low,back=back,**(dict(wide=t[5],tidy=t[6]) if len(t)>5 else {}))
if __name__=='__main__':
    with ProcessPoolExecutor(2) as ex: list(ex.map(do,FACES+HAIR))
