# Guide for Qinghe City's ground picture (L2), without the buildings you click. Same view as Willow Ferry: the back street
# at y 590 and the front street at y 945 of the 1920x1080 stage. Run from the repo root.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
W,H=1216,832; K=1216/1920.; p=lambda pts:[(x*K,y*K+74) for x,y in pts]; R=np.random.default_rng(11); INK=(44,42,44)
im=Image.new('RGB',(W,H),(214,226,228)); d=ImageDraw.Draw(im)
d.polygon(p([(-50,150),(240,60),(520,140),(760,20),(1040,120),(1300,50),(1600,130),(1820,40),(2000,120),(2000,300),(-50,300)]),fill=(168,190,200))
d.polygon(p([(-50,210),(300,150),(700,205),(1100,150),(1500,210),(2000,160),(2000,320),(-50,320)]),fill=(134,162,164))
def roof(x,y,w,h,c,wall=(226,216,196)):   # a far house: a wall and a curved tile roof
    d.rectangle(p([(x-w*.4,y)])+p([(x+w*.4,y+h*1.1)]),fill=wall,outline=INK); d.polygon(p([(x-w*.3,y-h),(x+w*.3,y-h),(x+w*.42,y-h*.35),(x+w*.6,y+h*.12),(x-w*.6,y+h*.12),(x-w*.42,y-h*.35)]),fill=c,outline=INK); d.line(p([(x-w*.33,y-h),(x+w*.33,y-h)]),fill=(70,78,92),width=4)
T=[(98,114,134),(112,124,138),(88,104,124),(122,112,108)]
for x in range(20,1960,118): roof(x+R.integers(-24,24),262+R.integers(-22,14),R.integers(120,170),R.integers(40,58),T[R.integers(0,4)])
for y,w in ((232,190),(160,150),(96,112)): roof(1010,y,w,44,(98,114,134),(170,96,72))     # the drum tower, a landmark
WALL=(164,160,152); d.rectangle(p([(-50,306)])+p([(1970,404)]),fill=WALL,outline=INK)                       # inner city wall
for x in range(-40,1960,46): d.rectangle(p([(x,286)])+p([(x+27,308)]),fill=WALL,outline=INK)
for y in range(326,404,20): d.line(p([(-50,y),(1970,y)]),fill=(140,136,130),width=1)
for i in range(260): x,y=R.integers(-20,1940),306+20*R.integers(0,5); d.line(p([(x,y),(x,y+20)]),fill=(140,136,130),width=1)
d.polygon(p([(-50,404),(2000,404),(2000,482),(-50,482)]),fill=(108,158,168))                                # canal
for i in range(50): x,y=R.integers(0,1920),R.integers(412,472); d.line(p([(x,y),(x+R.integers(40,110),y)]),fill=(166,204,208),width=2)
STONE=(186,180,168); JOINT=(150,144,134); GRASS=(132,156,92)
d.rectangle(p([(-50,480)])+p([(1970,504)]),fill=(170,166,158),outline=INK)                                 # canal edge
d.rectangle(p([(-50,504)])+p([(1970,1300)]),fill=GRASS)
def paved(poly,x0,x1,y0,y1,rows):   # flagstones inside a street
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon(p(poly),fill=255); t=Image.new('RGB',(W,H),STONE); q=ImageDraw.Draw(t); ys=np.linspace(y0,y1,rows+1)
    for a,b in zip(ys[:-1],ys[1:]):
        q.line(p([(x0,a),(x1,a)]),fill=JOINT,width=2); x=x0+R.integers(0,60)
        while x<x1:
            n=x+R.integers(74,130); v=int(R.integers(-9,9)); q.rectangle(p([(x,a+2)])+p([(n-3,b-2)]),fill=tuple(c+v for c in STONE)); q.line(p([(n,a),(n,b)]),fill=JOINT,width=2); x=n
    im.paste(t,(0,0),m); d.line(p(poly+[poly[0]]),fill=(116,112,104),width=4)
paved([(1010,650),(1200,650),(1240,920),(980,920)],960,1260,650,920,8)
paved([(-60,524),(1980,524),(1980,672),(-60,672)],-60,1980,524,672,4)
paved([(-60,896),(1980,896),(1980,1060),(-60,1060)],-60,1980,896,1060,4)
for i in range(520):   # grass
    x,y=R.integers(0,1920),R.integers(676,1190); X,Y=p([(x,y)])[0]
    if 0<=X<W-8 and 12<=Y<H and im.getpixel((int(X),int(Y)))==GRASS: [d.line([(X+a,Y),(X+a*1.6,Y-10)],fill=(98,126,64),width=2) for a in (-4,0,4)]
d.polygon(p([(120,500),(150,404),(300,404),(330,500)]),fill=(178,172,162),outline=INK)                      # a small stone bridge to the wall's water gate
for x0,x1 in ((120,150),(330,300)): d.line(p([(x0,484),(x1,392)]),fill=(120,114,106),width=8)
d.pieslice(p([(168,300)])+p([(282,470)]),180,360,fill=(70,62,60),outline=INK)
def tree(x,y,s):   # round-crowned scholar trees in stone rings
    d.ellipse(p([(x-54*s,y-14*s)])+p([(x+54*s,y+16*s)]),fill=(170,166,158),outline=INK); d.polygon(p([(x-14*s,y),(x-9*s,y-170*s),(x+12*s,y-170*s),(x+18*s,y)]),fill=(98,78,60),outline=INK)
    for i in range(44): a=R.uniform(0,6.28); r=R.uniform(0,1)**.5; cx,cy=x+np.cos(a)*r*128*s,y-(250+np.sin(a)*r*88)*s; c=[(96,132,70),(114,150,80),(82,116,62),(134,166,92)][min(3,int(R.uniform(0,4)))]; d.ellipse(p([(cx-40*s,cy-27*s)])+p([(cx+40*s,cy+27*s)]),fill=c)
tree(40,560,1.0); tree(1500,548,.8); tree(1880,640,1.2)
im.filter(ImageFilter.GaussianBlur(.8)).save('art/raw/guides/town_qinghe.png')
