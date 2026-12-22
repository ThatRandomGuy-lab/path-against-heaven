import sys; sys.path.insert(0,'tools/portrait_parts')
from keyed_male import *
F=Image.open('art/raw/batch8d_parts_pilot2/BASE-f-0_0.jpg').convert('RGB'); fsk=(252,228,212); C=190
def mir(pts): return pts+[(2*C-x,y) for x,y in reversed(pts)]
face=mir([(C,340),(168,330),(140,298),(122,262),(117,225),(117,185),(122,150),(150,138),(C,134)])
def fbase():
    im=Image.new('RGB',F.size,KEY); d=ImageDraw.Draw(im)
    d.polygon(P(mir([(C,560),(-10,560),(-10,470),(20,425),(90,398),(148,372),(C,372)])),fill=(238,238,242),outline=ink)   # robe
    d.polygon(P(mir([(C,440),(160,400),(150,385),(152,318),(C,318)])),fill=fsk); d.polygon(P(mir([(C,372),(152,345),(152,312),(C,312)])),fill=(205,150,135))
    for s in (1,-1):
        X=lambda x:C+s*(x-C)
        d.polygon(P([(X(148),370),(X(126),384),(X(176),560),(X(210),560)]),fill=(200,206,216)); d.line(P([(X(148),370),(X(210),560)]),fill=ink,width=4); d.line(P([(X(126),384),(X(176),560)]),fill=ink,width=4)
        d.ellipse((min(X(102),X(120))*k,205*k,max(X(102),X(120))*k,252*k),fill=fsk,outline=ink,width=4)
    sk=mir([(C,340),(168,330),(140,298),(122,262),(115,225),(108,180),(108,140),(124,96),(154,70),(C,62)])
    d.polygon(P(sk),fill=fsk); d.line(P(sk+[sk[0]]),fill=ink,width=4)
    m=Image.new('L',im.size,0); ImageDraw.Draw(m).polygon(P(mir([(C,336),(168,326),(142,296),(127,262),(124,225),(124,192),(130,170),(C,160)])),fill=255); im.paste(F,(0,0),m.filter(ImageFilter.GaussianBlur(3))); return im
def fh(col,hi,back,front,extra=()):
    im=fbase(); f=im.copy(); d=ImageDraw.Draw(im); dk=tuple(int(c*.62) for c in col)
    if back:
        d.polygon(P(back),fill=dk); d.line(P(back+[back[0]]),fill=ink,width=4)
        m=Image.new('L',im.size,0); q=ImageDraw.Draw(m); q.polygon(P(mir([(C,560),(-10,560),(-10,470),(20,425),(90,398),(148,372),(152,320),(C,320)])),fill=255); q.polygon(P(mir([(C,340),(140,298),(117,225),(108,140),(C,62)])),fill=255); im.paste(f,(0,0),m); d=ImageDraw.Draw(im)
    for e in extra: d.polygon(P(e),fill=col); d.line(P(e+[e[0]]),fill=ink,width=4)
    d.polygon(P(front),fill=col); d.line(P(front+[front[0]]),fill=ink,width=4)
    d.polygon(P(mir([(C,92),(150,96),(140,108),(C,104)])),fill=hi); return im
blue=((52,74,140),(130,170,230))
capo=[(100,250),(90,160),(104,96),(146,58),(C,48),(234,58),(276,96),(290,160),(280,250)]
fbase().save(G+'f_bald.png')
fh(*blue,[(92,130),(70,260),(58,430),(50,560),(330,560),(322,430),(310,260),(288,130)],capo+[(262,225),(254,170),(228,140),(C,122),(152,140),(126,170),(118,225)],[mir([(C,14),(168,20),(158,42),(170,58),(C,60)])]).save(G+'f_halfup.png')
fh(*blue,None,capo+[(266,205),(258,165),(246,200),(232,160),(212,196),(192,156),(170,198),(152,162),(138,204),(126,168),(114,210)],[[(276,110),(320,150),(335,240),(322,350),(300,440),(280,480),(276,420),(288,320),(284,220),(270,150)]]).save(G+'f_sidebraid.png')
