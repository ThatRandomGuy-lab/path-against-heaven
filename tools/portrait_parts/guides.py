# Rough guide shapes for portrait parts (DESIGN/18). Run from the repo root; needs the base picture in art/raw.
from PIL import Image, ImageDraw, ImageFilter
B=Image.open('art/raw/batch8b_lock_base/BASE-m-0_0.jpg').convert('RGB'); W,H=B.size; k=H/560
P=lambda pts:[(x*k,y*k) for x,y in pts]
bg=B.getpixel((30,300)); skin=(250,224,200); shade=(190,130,115); ink=(22,20,30)
def clean():
    """Face kept; long hair, collar and cloak removed: plain neck and a plain robe body."""
    im=B.copy(); d=ImageDraw.Draw(im)
    d.rectangle((0,340*k,W,H),fill=bg); d.rectangle((0,140*k,98*k,H),fill=bg); d.rectangle((292*k,140*k,W,H),fill=bg)
    d.polygon(P([(98,145),(131,145),(131,268),(150,318),(150,350),(98,350)]),fill=bg); d.polygon(P([(292,145),(260,145),(260,268),(240,318),(240,350),(292,350)]),fill=bg)
    for s in (1,-1):   # cheeks and ears where the strands were
        X=lambda x:195.5+s*(x-195.5)
        d.polygon(P([(X(131),150),(X(120),190),(X(119),240),(X(134),285),(X(150),315),(X(165),322),(X(150),200)]),fill=skin)
        d.line(P([(X(120),190),(X(119),240),(X(134),285),(X(155),318)]),fill=ink,width=5)
        d.ellipse((min(X(104),X(122))*k,203*k,max(X(104),X(122))*k,252*k),fill=skin,outline=ink,width=4)
    d.polygon(P([(131,152),(150,122),(240,122),(260,152),(260,200),(131,200)]),fill=skin)
    fm=Image.new('L',im.size,0); ImageDraw.Draw(fm).polygon(P([(139,150),(252,150),(252,262),(236,300),(195,338),(155,300),(139,262)]),fill=255); im.paste(B,(0,0),fm)
    d.polygon(P([(152,318),(240,318),(240,385),(262,400),(130,400),(152,385)]),fill=skin); d.polygon(P([(152,322),(195,344),(240,322),(240,352),(195,372),(152,352)]),fill=shade); d.polygon(P([(130,398),(262,398),(240,425),(195,440),(150,425)]),fill=skin)
    return im
def robe(im,main,trim,inner,pads=None):
    d=ImageDraw.Draw(im)
    d.polygon(P([(150,372),(95,398),(25,425),(0,470),(0,560),(383,560),(383,470),(366,425),(296,398),(241,372),(195,470)]),fill=main,outline=ink)
    d.polygon(P([(150,384),(195,420),(241,384),(250,378),(212,560),(180,560),(141,378)]),fill=inner)
    for s in (1,-1):
        X=lambda x:195.5+s*(x-195.5)
        d.polygon(P([(X(141),370),(X(120),385),(X(180),560),(X(212),560)]),fill=trim); d.line(P([(X(141),370),(X(212),560)]),fill=ink,width=5); d.line(P([(X(120),385),(X(180),560)]),fill=ink,width=5)
        if pads: d.polygon(P([(X(95),396),(X(20),415),(X(-10),470),(X(40),480),(X(88),440)]),fill=pads); d.line(P([(X(95),396),(X(20),415),(X(-10),470),(X(40),480),(X(88),440),(X(95),396)]),fill=ink,width=6)
    return im
def hair(im,col,hi,back,locks,extra=()):
    face=im.copy(); d=ImageDraw.Draw(im)
    if back:
        d.polygon(P(back),fill=tuple(int(c*.6) for c in col)); m=Image.new('L',im.size,0); q=ImageDraw.Draw(m)
        q.polygon(P([(119,150),(272,150),(272,240),(240,318),(240,375),(300,398),(383,430),(383,560),(0,560),(0,430),(92,398),(152,375),(152,318),(119,240)]),fill=255); im.paste(face,(0,0),m); d=ImageDraw.Draw(im)
    for e in extra: d.polygon(P(e),fill=col); d.line(P(e+[e[0]]),fill=ink,width=5)
    d.polygon(P(locks),fill=col); d.line(P(locks+[locks[0]]),fill=ink,width=5)
    d.polygon(P([(140,95),(170,82),(222,82),(252,95),(235,106),(205,98),(160,106)]),fill=hi); return im
cap=[(104,215),(92,150),(105,95),(145,62),(195,52),(246,62),(287,95),(300,150),(287,215)]
bangs=[(272,200),(266,160),(250,196),(238,152),(215,192),(196,150),(172,198),(158,152),(138,204),(128,160),(119,205)]
part=[(272,235),(262,170),(235,135),(197,118),(160,135),(130,170),(119,235)]
c=clean(); G='art/raw/guides/'
white=((236,236,240),(200,205,215),(245,245,248))
hair(robe(c.copy(),*white),(60,48,44),(130,100,85),None,cap+bangs,[[(80,120),(95,90),(110,110)],[(312,120),(296,90),(280,110)]]).save(G+'hair_short.png')
hair(robe(c.copy(),*white),(34,48,84),(95,140,200),None,cap+bangs,[[(170,62),(150,20),(215,5),(300,30),(345,110),(350,230),(320,330),(312,200),(290,110),(235,55)]]).save(G+'hair_ponytail.png')
hair(robe(c.copy(),*white),(214,218,228),(250,250,255),[(80,120),(60,300),(40,520),(110,560),(290,560),(350,520),(330,300),(312,120)],cap[:0]+[(104,300),(92,150),(105,95),(145,62),(195,52),(246,62),(287,95),(300,150),(287,300)]+part).save(G+'hair_silver.png')
tight=[(108,205),(97,150),(108,98),(145,66),(195,56),(246,66),(284,98),(295,150),(283,205),(268,150),(235,138),(196,150),(156,138),(123,150)]
for n,a in {'robe_xuanji':((70,150,125),(235,240,235),(250,250,245)),'robe_xuesha':((120,18,30),(25,22,28),(60,10,18),(45,45,55))}.items():
    hair(robe(c.copy(),*a),(48,50,66),(110,120,160),None,tight,[[(180,58),(176,34),(195,24),(215,34),(211,58)]]).save(G+n+'.png')
