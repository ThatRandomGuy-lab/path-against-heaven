# Guides for the older looks (DESIGN/26): age lines drawn over each painted young adult face, so the same person ages and
# the lines meet when the game fades between them. Run from the repo root.
import sys
sys.path.insert(0,'tools/portrait_parts')
from PIL import Image, ImageDraw, ImageFilter
from kit_cut import clean_stern
from kit_cut2 import calm_mouth
from kit_guides2 import warp
A='art/raw/batch10a_people_kit/%s_0.jpg'; B='art/raw/batch11a_people_kit2/%s_0.jpg'; G='art/raw/guides/'
FACES={('male','calm'):(G+'kit_m_plain.png',None),('male','rough'):(A%'KITP-m-rugged-2',clean_stern),('male','sharp'):(B%'KIT2-m-sharp-2',calm_mouth),('male','gentle'):(B%'KIT2-m-gentle',None),
 ('female','calm'):(A%'KIT-f-tied-1',None),('female','proud'):(A%'KITP-f-sharp',None),('female','gentle'):(B%'KIT2-f-gentle',None),('female','plain'):(B%'KIT2-f-plain',None)}
AX={'male':(434,530,606,698),'female':(424,526,600,690)}   # middle, eyes, nose, mouth
STAGES={'mature':1,'middle':2,'old':3}
def lines(im,g,k):
    cx,ey,no,mo=AX[g]; big=im.resize((im.width*2,im.height*2)); lay=Image.new('RGBA',big.size,(0,0,0,0)); d=ImageDraw.Draw(lay); f=1 if g=='male' else .8
    def L(p,w,a):   # tapered strokes, mirrored
        for s in (1,-1): d.line([((cx+s*x)*2,y*2) for x,y in p],fill=(126,70,54,int(255*a)),width=int(w*2),joint='curve')
    L([(40,no-4),(52,no+20),(62,no+(38 if k==1 else 56))],3*f if k==1 else 4*f,.55 if k==1 else .8)                      # from nose to mouth
    L([(66,ey+38),(96,ey+48),(126,ey+42)],2.5*f,.4 if k==1 else .75)                                                    # under the eyes
    if k>=2:
        L([(160,ey-6),(184,ey-16)],3*f,.7); L([(162,ey+6),(186,ey+8)],3*f,.7)                                           # corners of the eyes
        for y,w in ((ey-168,84),(ey-140,104))+(((ey-196,60),) if k==3 else ()): L([(0,y),(w*.6,y-3),(w,y+5)],3*f,.6)     # forehead
        L([(12,ey-84),(9,ey-60)],3*f,.6)
    if k==3:
        L([(66,ey+58),(100,ey+68),(132,ey+58)],3*f,.7); L([(158,ey+20),(178,ey+30)],3*f,.7)
        L([(168,no+4),(142,no+44),(112,mo+4)],5*f,.7); L([(72,mo+12),(76,mo+44)],4*f,.75); L([(24,mo-34),(26,mo-18)],2*f,.5)
        L([(26,ey-62),(90,ey-88),(150,ey-68)],15*f,0)
    out=Image.alpha_composite(big.convert('RGBA'),lay.filter(ImageFilter.GaussianBlur(1.2))).convert('RGB').resize(im.size,Image.LANCZOS); return out
if __name__=='__main__':
    for (g,n),(p,fix) in FACES.items():
        im=Image.open(p).convert('RGB'); im=fix(im) if fix else im
        if n in ('sharp','gentle','plain') : warp(im.copy(),AX[g][0],AX[g][1],806 if g=='male' else 790,24,.05,.14).save(G+f'age_{g[0]}_{n}_youth.png')   # their youth version is still missing
        for st,k in STAGES.items(): lines(im.copy(),g,k).save(G+f'age_{g[0]}_{n}_{st}.png')
    # repaints: a middle-aged face from the painted mature one, so it can only get older
    from glob import glob
    for n in ('proud','gentle','plain'):
        f=glob(f'art/raw/batch12*/AGE-f-{n}-mature_0.jpg')
        if f: lines(Image.open(f[0]).convert('RGB'),'female',2).save(G+f'age_f_{n}_middle2.png')
