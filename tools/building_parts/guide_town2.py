# Second guide for Willow Ferry: weeping willows, a pier and the lane drawn over the first painting.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
im=Image.open('art/raw/batch10c_willow_ferry/TOWN-willow-1_0.jpg').convert('RGB'); k=1216/900; R=np.random.default_rng(8); d=ImageDraw.Draw(im); q=lambda *v:[(x*k,y*k) for x,y in v]
src=im.copy()
def patch(x0,x1,shift):   # clear a tree with the ground, river and hills beside it
    box=[int(v*k) for v in (x0,60,x1,376)]; w=box[2]-box[0]; s=int(shift*k); im.paste(src.crop((box[0]+s,box[1],box[2]+s,box[3])),box[:2])
patch(586,742,-175); patch(790,900,-330)
road=(196,168,116); d.polygon(q((474,366),(560,366),(604,488),(486,488)),fill=road)                                   # the lane between the two streets
for i in range(90): x,y=R.integers(480,590),R.integers(368,486); d.line(q((x,y),(x+R.integers(6,24),y)),fill=(176,144,94),width=2)
d.polygon(q((112,222),(152,222),(196,322),(118,322)),fill=(134,98,64),outline=(50,38,28))                              # pier
for i in range(11): y=226+i*9; d.line(q((112+i*.6,y),(153+i*4,y)),fill=(92,66,42),width=3)
for x,y in ((112,222),(152,222),(115,276),(176,276)): d.rectangle(q((x-3,y-15))+q((x+3,y+9)),fill=(84,58,38),outline=(40,30,22))
d.polygon(q((166,214),(292,214),(276,236),(182,236)),fill=(104,70,46),outline=(40,30,24)); d.chord(q((196,184))[0]+q((264,244))[0],180,360,fill=(190,158,100),outline=(60,44,28)); d.line(q((280,214),(300,160)),fill=(70,50,34),width=4)   # ferry
def willow(x,y,s):
    d.polygon(q((x-9*s,y),(x-5*s,y-70*s),(x-22*s,y-112*s),(x,y-92*s),(x+24*s,y-116*s),(x+8*s,y-70*s),(x+11*s,y)),fill=(92,74,56),outline=(46,36,28))
    for i in range(int(240*s)):
        a=R.uniform(-1,1); cx=x+a*72*s; top=y-(150-46*abs(a)**2.2-R.uniform(0,26))*s; ln=R.uniform(60,118)*s*(.75+.25*abs(a)); c=[(122,164,74),(98,140,62),(148,186,92),(80,118,56)][R.integers(0,4)]
        d.line(q((cx,top),(cx+7*a*s,top+ln*.4),(cx+9*a*s,top+ln)),fill=c,width=max(2,int(3.4*s)))
willow(24,348,1.25); willow(664,352,1.05); willow(862,372,1.3)
im.filter(ImageFilter.GaussianBlur(.6)).save('art/raw/guides/town_willow2.png')
