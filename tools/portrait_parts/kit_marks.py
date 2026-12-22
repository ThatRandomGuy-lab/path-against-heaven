# DESIGN/27: things worn on or seen in the face, drawn in code over the kit (624x912): a cloth over mouth and nose, a lacquered
# mask, an eye patch, a drinker's nose, claw scars. Run from the repo root.
from PIL import Image, ImageDraw, ImageFilter
Z=4; W,H=624,912; K=.75
def new(): o=Image.new('RGBA',(W*Z,H*Z)); return o,ImageDraw.Draw(o)
def P(ax,pts): return [((ax+x)*K*Z,y*K*Z) for x,y in pts]
def both(ax,half): return P(ax,half+[(-x,y) for x,y in reversed(half)])
def curve(pts,n=14):   # Catmull-Rom through the points
    q=[pts[0]]+pts+[pts[-1]]; out=[]
    for i in range(1,len(q)-2):
        a,b,c,d=q[i-1:i+3]
        for k in range(n):
            t=k/n; out.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in (0,1)))
    return out+[pts[-1]]
def save(o,g,n): o.resize((W,H),Image.LANCZOS).save(f'project/art/people/{g}/mark_{n}.png',optimize=True)
L=(18,14,20,255)
for g,ax,chin,jw in (('male',434,806,1.0),('female',424,790,.93)):
    dy=chin-806; s=lambda pts:[(x*jw,y+dy) for x,y in pts]
    # cloth (white, so that code can colour it)
    o,d=new(); half=curve(s([(0,632),(60,640),(120,656),(172,668),(168,700),(150,742),(112,790),(70,826),(40,868),(0,900)])); d.polygon(both(ax,half),fill=(222,222,228,255)); ln=P(ax,half); lm=P(ax,[(-x,y) for x,y in half])
    for sg in (1,-1):
        for a in ([(150,676),(90,700),(40,712)],[(158,712),(110,742),(56,752)],[(118,782),(80,790),(36,786)],[(40,860),(26,830),(10,800)]): d.line(P(ax,[(sg*x,y) for x,y in curve(s(a))]),fill=(150,150,164,255),width=3*Z,joint='curve')
        d.polygon(P(ax,[(sg*x,y) for x,y in curve(s([(172,668),(168,700),(150,742),(112,790),(70,826),(40,868),(52,810),(100,760),(140,716)]))]),fill=(176,176,190,255))
    for q in (ln,lm): d.line(q,fill=L,width=4*Z,joint='curve')
    save(o,g,'veil')
    # lacquered mask: red, gold brows, slits for the eyes
    o,d=new(); half=curve(s([(0,420),(90,432),(150,480),(172,560),(166,650),(136,730),(84,790),(0,812)])); d.polygon(both(ax,half),fill=(176,26,24,255))
    d.polygon(P(ax,curve(s([(0,420),(90,432),(150,480),(172,560),(166,650),(136,730),(84,790),(0,812),(60,740),(110,640),(112,540),(70,470)]))),fill=(128,14,20,255))
    for sg in (1,-1):
        F=lambda pts:P(ax,[(sg*x,y) for x,y in curve(s(pts))])
        d.polygon(F([(34,592),(80,570),(136,574),(128,596),(84,606),(40,604)]),fill=(8,4,8,255)); d.line(F([(28,556),(76,528),(146,536)]),fill=(214,164,70,255),width=9*Z,joint='curve'); d.line(F([(60,664),(110,650),(120,610)]),fill=(214,164,70,255),width=4*Z,joint='curve')
        d.line(P(ax,[(sg*x,y) for x,y in half]),fill=L,width=5*Z,joint='curve')
    d.polygon(P(ax,s([(0,640),(18,672),(0,684),(-18,672)])),fill=(120,12,18,255)); d.line(P(ax,curve(s([(-66,712),(-30,730),(0,734),(30,730),(66,712)]))),fill=(8,4,8,255),width=8*Z,joint='curve'); d.ellipse(P(ax,s([(-14,470),(14,498)])),fill=(214,164,70,255))
    save(o,g,'mask')
    o,d=new(); e=s([(74,592)])[0]; d.line(P(ax,curve(s([(-150,470),(0,526),(76,574),(176,640)]))),fill=L,width=9*Z,joint='curve'); d.polygon(P(ax,curve(s([(26,566),(78,552),(132,566),(130,606),(80,640),(32,606),(26,566)]))),fill=(44,34,36,255),outline=L); d.line(P(ax,curve(s([(36,572),(78,560),(122,572)]))),fill=(88,72,72,255),width=3*Z); save(o,g,'patch')
o,d=new(); d.ellipse(P(434,[(-44,612),(44,684)]),fill=(206,52,44,150)); d.ellipse(P(434,[(-150,630),(-60,690)]),fill=(214,80,66,60)); d.ellipse(P(434,[(60,630),(150,690)]),fill=(214,80,66,60)); o=o.filter(ImageFilter.GaussianBlur(11*Z)); save(o,'male','red_nose')
o,d=new()
for i in range(3):
    x=58+i*34; pts=curve([(x+22,520+i*10),(x+8,590),(x-6,650),(x-22,700-i*8)]); n=len(pts)
    for j in range(n-1): w=(1-abs(2*j/n-1)**2)*9*Z*K+1; d.line(P(434,pts[j:j+2]),fill=(150,58,52,235),width=round(w)); d.line(P(434,[(a-1.5,b) for a,b in pts[j:j+2]]),fill=(238,176,160,255),width=max(round(w*.35),1))
save(o,'male','claws')
