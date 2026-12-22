# Guide for a town's ground picture (DESIGN/21 L1.7): Willow Ferry without its buildings. The game shows the middle
# 1216x684 of the painting at 1920x1080, so stage coordinates are converted with p(). Run from the repo root.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
W,H=1216,832; K=1216/1920.; p=lambda pts:[(x*K,y*K+74) for x,y in pts]; R=np.random.default_rng(5)
im=Image.new('RGB',(W,H),(206,222,226)); d=ImageDraw.Draw(im); INK=(40,44,46)
d.polygon(p([(-50,150),(200,40),(420,120),(640,-10),(900,110),(1180,20),(1450,120),(1700,10),(2000,130),(2000,260),(-50,260)]),fill=(158,184,194))
d.polygon(p([(-50,200),(300,120),(620,190),(980,130),(1360,195),(1740,120),(2000,190),(2000,270),(-50,270)]),fill=(122,154,150))
d.polygon(p([(-50,236),(2000,232),(2000,280),(-50,280)]),fill=(96,132,96))                                            # far bank
d.polygon(p([(-50,262),(2000,258),(2000,420),(1500,404),(1000,416),(500,404),(-50,470)]),fill=(112,164,178))            # river
for i in range(60):
    x,y=R.integers(0,1920),R.integers(280,400); d.line(p([(x,y),(x+R.integers(40,120),y)]),fill=(170,206,212),width=3)
d.polygon(p([(-50,470),(500,404),(1000,416),(1500,404),(2000,420),(2000,1300),(-50,1300)]),fill=(128,156,84))           # near bank
d.line(p([(-50,470),(500,404),(1000,416),(1500,404),(2000,420)]),fill=(92,104,62),width=8)
road=(196,170,124)
d.polygon(p([(60,470),(200,452),(330,560),(900,574),(1500,566),(2000,580),(2000,664),(1480,660),(1130,668),(1090,900),(1300,914),(2000,930),(2000,1040),(1200,1030),(600,1036),(-50,1020),(-50,920),(500,922),(940,912),(960,664),(300,650),(180,600)]),fill=road)
for i in range(420):                                                                                                    # tufts and pebbles
    x,y=R.integers(0,1920),R.integers(440,1160); X,Y=p([(x,y)])[0]
    if 0<=X<W and 0<=Y<H:
        c=im.getpixel((int(X),int(Y)))
        if c==road: d.ellipse((X-3,Y-2,X+3,Y+2),fill=(168,142,100))
        elif c[1]>c[0]: d.line([(X-4,Y),(X-6,Y-9)],fill=(92,122,58),width=2); d.line([(X,Y),(X,Y-12)],fill=(100,132,62),width=2); d.line([(X+4,Y),(X+7,Y-9)],fill=(92,122,58),width=2)
d.polygon(p([(60,300),(150,300),(196,476),(70,480)]),fill=(140,102,66),outline=INK)                                     # pier
for y in range(312,476,16): d.line(p([(62,y),(150+(y-300)*.26,y)]),fill=(96,66,42),width=2)
for x,y in ((60,300),(150,300),(66,390),(172,390)): d.rectangle(p([(x-7,y-34),(x+7,y+14)])[0]+p([(x-7,y-34),(x+7,y+14)])[1],fill=(92,62,40),outline=INK)
d.polygon(p([(196,330),(440,330),(410,378),(230,378)]),fill=(122,82,52),outline=INK); d.polygon(p([(262,328),(280,270),(364,270),(382,328)]),fill=(190,156,98),outline=INK)   # ferry boat
def willow(x,y,s):
    d.polygon(p([(x-16*s,y),(x-10*s,y-190*s),(x+14*s,y-190*s),(x+20*s,y)]),fill=(96,76,56),outline=INK)
    for i in range(60):
        a=R.uniform(-1,1); cx=x+a*150*s; top=y-(300-90*abs(a)**2)*s; ln=R.uniform(120,210)*s; c=[(110,148,70),(92,130,62),(132,168,82)][R.integers(0,3)]
        d.line(p([(cx,top),(cx+8*a*s,top+ln/2),(cx+4*a*s,top+ln)]),fill=c,width=int(9*s))
willow(30,560,1.0); willow(1420,500,.8); willow(1840,640,1.2); willow(60,1130,1.1)
im.filter(ImageFilter.GaussianBlur(1)).save('art/raw/guides/town_willow.png')
