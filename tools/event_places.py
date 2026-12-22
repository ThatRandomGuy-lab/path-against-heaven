# DESIGN/27: event places without people. Shrinks the paintings of batch 13a, cleans two of them, and cuts the pieces that
# project/data/places.json mixes into other places. Run from the repo root: python3 tools/event_places.py
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from concurrent.futures import ProcessPoolExecutor
RAW='art/raw/batch13a_event_places/SC-%s_0.jpg'; EV='project/art/events/ev_%s.jpg'; PC='project/art/pieces/%s.png'
SAME='ambush_bandits ambush_toll black_seed blood_tithe bone_digger elder_test exam_qingxu exam_xuanji ferry_toll hermit_chess hunters_tale mission_escort old_grave open_thief outer_exam pickpocket pleasure_house puppet_offer raid_village red_silk'.split()
pic=lambda f:Image.open(RAW%f).convert('RGB')
def mask(size,poly,holes=(),soft=.8):
    z=4; m=Image.new('L',(size[0]*z,size[1]*z)); d=ImageDraw.Draw(m); d.polygon([(x*z,y*z) for x,y in poly],fill=255)
    for h in holes: d.polygon([(x*z,y*z) for x,y in h],fill=0)
    return m.resize(size,Image.LANCZOS).filter(ImageFilter.GaussianBlur(soft))
def cut(name,f,poly,holes=(),mirror=None,k=1.0):
    a=pic(f); a.putalpha(mask(a.size,poly,holes)); xs=[p[0] for p in poly]; ys=[p[1] for p in poly]; a=a.crop((min(xs)-(2 if mirror is None else 0),max(min(ys)-2,0),max(xs)+2,max(ys)+2))
    if mirror is not None:
        o=Image.new('RGBA',(a.width*2,a.height)); o.paste(a,(a.width,0)); o.paste(a.transpose(Image.FLIP_LEFT_RIGHT),(0,0)); a=o
    if k!=1: a=a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS)
    a.save(PC%name,optimize=True)
def cage():
    """A wooden slave cage in the same flat style: posts with a lit side, dark lines."""
    z=3; W,H=300,330; o=Image.new('RGBA',(W*z,H*z)); d=ImageDraw.Draw(o); L=(34,20,16,255); A=(142,92,54,255); B=(96,58,38,255); C=(176,122,72,255)
    def bar(x0,y0,x1,y1,w,up=True):
        x0,y0,x1,y1,w=[v*z for v in (x0,y0,x1,y1,w)]
        if up: d.polygon([(x0-w/2,y0),(x0+w/2,y0),(x1+w/2,y1),(x1-w/2,y1)],fill=A,outline=L,width=2*z); d.polygon([(x0,y0+z),(x0+w/2-z,y0+z),(x1+w/2-z,y1-z),(x1,y1-z)],fill=B); d.line((x0-w/4,y0+2*z,x1-w/4,y1-2*z),fill=C,width=2*z)
        else: d.polygon([(x0,y0-w/2),(x1,y1-w/2),(x1,y1+w/2),(x0,y0+w/2)],fill=A,outline=L,width=2*z); d.polygon([(x0+z,y0),(x1-z,y1),(x1-z,y1+w/2-z),(x0+z,y0+w/2-z)],fill=B); d.line((x0+2*z,y0-w/4,x1-2*z,y1-w/4),fill=C,width=2*z)
    d.rectangle((22*z,40*z,278*z,300*z),fill=(20,12,14,150))
    for x in range(66,260,42): bar(x,46,x,296,9)            # the bars behind
    d.rectangle((22*z,40*z,278*z,300*z),fill=(16,8,12,90))
    for x in range(46,270,35): bar(x,40,x,304,13)
    bar(8,172,292,172,13,False); bar(4,36,296,36,20,False); bar(2,306,298,306,24,False)
    for x in (20,280): bar(x,16,x,326,24)
    for x in (20,280):
        for y in (36,172,306): d.line(((x-15)*z,(y-9)*z,(x+15)*z,(y+9)*z),fill=(206,170,116,255),width=4*z); d.line(((x-15)*z,(y+9)*z,(x+15)*z,(y-9)*z),fill=(206,170,116,255),width=4*z)
    o.resize((W,H),Image.LANCZOS).save(PC%'cage',optimize=True)
def altar():
    """The black monolith without its writing: each row of the strip runs on from the stone beside it."""
    a=np.asarray(pic('realm_altar')).astype(np.float32); o=a.copy(); H=a.shape[0]
    for y in range(0,560):
        x0,x1=int(383-(y/560)*8),int(468+(y/560)*8); l=a[max(0,y-2):y+3,x0-12:x0-4].mean((0,1)); r=a[max(0,y-2):y+3,x1+4:x1+12].mean((0,1)); t=np.linspace(0,1,x1-x0)[:,None]; o[y,x0:x1]=l*(1-t)+r*t+18*np.exp(-((t-.5)/.22)**2)*np.array((1,.12,.08))*(.4+y/560)
    s=np.asarray(Image.fromarray(o.clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(3))).astype(np.float32); m=np.zeros(a.shape[:2],np.float32); m[0:560,376:476]=1; m=np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.GaussianBlur(4))).astype(np.float32)[...,None]/255
    return Image.fromarray((o*(1-m)+s*m).clip(0,255).astype('uint8'))
def ledger():
    """The lamp goes: its wall is painted again from the pattern on the left (the wall is the same on both sides) and the
    plain wall beside it; the thin gold rail runs on. The box keeps its place."""
    im=pic('qingxu_ledger'); a=np.asarray(im).astype(np.float32); o=a.copy(); ax=536
    for y in range(230,500):
        x=np.arange(615,701); o[y,615:701]=a[y,2*ax-x]
        r=np.median(a[max(y-4,0):y+5,764:771],(0,1)); l=r*(1.03,1.03,1.05); t=np.linspace(0,1,64)[:,None]; o[y,694:700]=l; o[y,700:764]=l*(1-t)+r*t
        o[y,733:737]=o[y,733:737]*.45+np.array((176,120,50))*.55
    m=mask(im.size,[(622,236),(762,236),(762,474),(706,474),(706,452),(692,441),(618,441)],soft=2.5); return Image.composite(Image.fromarray(o.clip(0,255).astype('uint8')),im,m)
def save(im,name): im.resize((680,994),Image.LANCZOS).save(EV%name,quality=88)
def job(t):
    k,*a=t
    if k=='same': save(pic(a[0]),a[0])
    elif k=='take': save(pic(a[1]),a[0])
    elif k=='crop': im=pic(a[0]); w,h=im.size; save(im.crop((round(w*.03),0,round(w*.97),round(h*.94))),a[0])
    elif k=='altar': save(altar(),'realm_altar')
    elif k=='ledger': save(ledger(),'qingxu_ledger')
    elif k=='cage': cage()
    else: cut(*a[:3],**a[3])
P=[('cut','arch','exam_qingxu',[(291,862),(298,856),(308,853),(308,775),(312,771),(333,770),(333,668),(318,658),(316,636),(325,628),(318,620),(298,606),(302,602),(318,600),(318,592),(300,572),(325,588),(355,587),(380,568),(405,560),(418,560),(425,548),(433,534),(441,548),(450,560),(470,564),(492,572),(510,588),(540,588),(563,572),(548,600),(566,602),(560,612),(546,618),(540,632),(548,636),(546,658),(537,668),(535,771),(560,772),(562,853),(575,857),(578,885),(512,892),(512,900),(350,900),(346,886),(291,886)],
   dict(holes=[[(379,861),(379,690),(384,686),(384,677),(396,676),(400,660),(412,658),(418,646),(430,642),(440,646),(452,656),(462,660),(468,672),(486,676),(488,688),(489,861)]])),
 ('cut','lantern','raid_cages',[(23,577),(30,580),(30,592),(48,596),(60,602),(60,616),(75,624),(95,650),(110,685),(110,700),(95,728),(75,745),(58,755),(52,758),(52,776),(40,782),(23,784)],dict(mirror=23)),
 ('cut','baskets','raid_village',[(128,955),(150,948),(153,935),(200,920),(256,930),(257,945),(243,1015),(232,1028),(206,1036),(200,1068),(180,1076),(128,1076)],{}),
 ('cut','candle','qingxu_ledger',[(213,355),(219,368),(217,377),(221,382),(221,442),(233,446),(229,455),(218,462),(222,478),(202,478),(206,462),(196,452),(196,445),(206,441),(206,382),(209,377),(206,368)],{}),
 ('cut','banner','exam_xuesha',[(130,0),(164,0),(164,322),(152,330),(152,372),(142,372),(142,330),(130,322)],{}),
 ('cage',),('altar',),('ledger',),('crop','bounty_hunters'),('take','raid_road','raid_road-2'),('take','village_boars','village_boars-2')]+[('same',f) for f in SAME]
if __name__=='__main__':
    with ProcessPoolExecutor(4) as ex: print(len(list(ex.map(job,P))),'pictures')
