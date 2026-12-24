# Playtest 7, note 1: forehead marks 花钿, scars, a forehead cord 抹额 and earrings, drawn in code over the kit. Run from the repo root.
import sys; sys.path.insert(0,'tools/portrait_parts')
from PIL import Image, ImageDraw, ImageFilter
import math
Z=4; W,H=624,912; K=.75; L=(18,14,20,255)
def new(): o=Image.new('RGBA',(W*Z,H*Z)); return o,ImageDraw.Draw(o)
def P(ax,pts): return [((ax+x)*K*Z,y*K*Z) for x,y in pts]
def curve(pts,n=14):
    q=[pts[0]]+pts+[pts[-1]]; out=[]
    for i in range(1,len(q)-2):
        a,b,c,d=q[i-1:i+3]
        for k in range(n):
            t=k/n; out.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in (0,1)))
    return out+[pts[-1]]
def save(o,g,n): o.resize((W,H),Image.LANCZOS).save('project/art/people/%s/%s.png'%(g,n),optimize=True)
for g,ax,by in (('male',434,430),('female',424,428)):   # by = between the brows
    red=(196,30,42,255)
    o,d=new(); d.ellipse(P(ax,[(-9,by-44),(9,by-24)]),fill=red); save(o,g,'mark_dot')
    o,d=new()
    for s in (-1,0,1): d.polygon(P(ax,curve([(s*15,by-14),(s*15-9,by-30),(s*17-3,by-(66 if s==0 else 48)),(s*15+9,by-30),(s*15,by-14)])),fill=red)
    d.ellipse(P(ax,[(-4,by-10),(4,by-2)]),fill=(226,178,84,255)); save(o,g,'mark_flame')
    o,d=new()
    for s in (-1,1): d.line(P(ax,curve([(s*4,by-8),(s*14,by-34),(s*7,by-62)])),fill=(86,150,206,255),width=5*Z,joint='curve')
    d.polygon(P(ax,[(0,by-52),(6,by-38),(0,by-24),(-6,by-38)]),fill=(180,226,250,255)); save(o,g,'mark_lines')
    def scar(name,pts,w):
        o,d=new(); q=curve(pts); n=len(q)
        for j in range(n-1): k=(1-abs(2*j/n-1)**2)*w*Z*K+1; d.line(P(ax,q[j:j+2]),fill=(158,70,62,220),width=round(k)); d.line(P(ax,[(a-1.5,b) for a,b in q[j:j+2]]),fill=(240,182,166,240),width=max(1,round(k*.4)))
        save(o,g,name)
    scar('mark_scar_eye',[(118,400),(104,470),(100,560),(108,650)],9); scar('mark_scar_cheek',[(-168,600),(-128,626),(-92,664),(-70,690)],8)
    o,d=new(); q=curve([(-200,398),(-126,366),(0,346),(126,366),(200,398)]); d.line(P(ax,q),fill=L,width=15*Z,joint='curve'); d.line(P(ax,q),fill=(236,238,244,255),width=10*Z,joint='curve')
    d.ellipse(P(ax,[(-17,322),(17,366)]),fill=L); d.ellipse(P(ax,[(-13,326),(13,362)]),fill=(92,186,148,255)); d.ellipse(P(ax,[(-7,331),(2,341)]),fill=(214,246,230,255)); save(o,g,'jewel_cord')
o,d=new(); ax=424
for s in (-1,1):
    x=s*203; d.line(P(ax,[(x,606),(x,636)]),fill=(214,168,74,255),width=4*Z); d.ellipse(P(ax,[(x-7,598),(x+7,612)]),fill=(226,182,88,255),outline=L,width=6)
    d.polygon(P(ax,curve([(x,632),(x+13,662),(x,684),(x-13,662),(x,632)])),fill=(88,186,150,255),outline=L); d.ellipse(P(ax,[(x-5,650),(x+1,660)]),fill=(220,248,236,255))
save(o,'female','jewel_earring')
