# Name boards, wine banner and the village gate (L2 polish, no Buzz): drawn at 3x and scaled down; the gate's roofs are the
# painted tile roofs of the houses. The writing itself is set by the game (Building "signs"). Run from the repo root.
import json, numpy as np
from PIL import Image, ImageDraw, ImageFilter
D='project/art/buildings/'; K=3; INK=(26,20,18,255); rng=np.random.default_rng(4)
def canvas(w,h): im=Image.new('RGBA',(w*K,h*K),(0,0,0,0)); return im,ImageDraw.Draw(im)
def R(d,x0,y0,x1,y1,f,w=3): d.rectangle((x0*K,y0*K,x1*K,y1*K),fill=f,outline=INK if w else None,width=w*K)
def L(d,p,f=INK,w=2): d.line([(x*K,y*K) for x,y in p],fill=f,width=int(w*K),joint='curve')
def P(d,p,f,w=3): d.polygon([(x*K,y*K) for x,y in p],fill=f); L(d,list(p)+[p[0]],INK,w) if w else None
def done(im): return im.resize((im.width//K,im.height//K),Image.LANCZOS)
def grain(im,box,col,n):
    d=ImageDraw.Draw(im); x0,y0,x1,y1=box
    for _ in range(n): x=rng.uniform(x0,x1-20); y=rng.uniform(y0,y1); L(d,[(x,y),(min(x1,x+rng.uniform(14,46)),y+rng.uniform(-1,1))],col,1)
def plaque(w=168,h=58):
    im,d=canvas(w,h); R(d,2,2,w-3,h-3,(120,74,44,255)); R(d,2,2,w-3,9,(156,102,62,255),0); R(d,10,9,w-11,h-10,(48,30,26,255),2); grain(im,(14,14,w-14,h-14),(66,42,34,255),12)
    for x in (12,w-13):
        for y in (11,h-12): d.ellipse(((x-3)*K,(y-3)*K,(x+3)*K,(y+3)*K),fill=(214,170,84,255),outline=INK,width=K)
    L(d,[(3,3),(w-4,3),(w-4,h-4),(3,h-4),(3,3)],INK,3); return done(im)
def banner(w=96,h=250):
    im,d=canvas(w,h); R(d,4,6,w-6,14,(110,72,46,255),2); d.ellipse((0,3*K,9*K,17*K),fill=(206,164,82,255),outline=INK,width=2*K); c=[(16,14),(w-12,14),(w-14,120),(w-11,h-44),(w-32,h-10),(w//2+2,h-42),(28,h-12),(14,h-44),(17,120)]
    P(d,c,(178,52,40,255)); P(d,[(16,14),(28,14),(29,120),(27,h-26),(14,h-44),(17,120)],(146,38,32,255),0); L(d,[(w-24,24),(w-26,120),(w-23,h-52)],(206,86,64,255),3); L(d,[(24,26),(w-20,26)],(230,190,110,255),2); L(d,c+[c[0]],INK,3); return done(im)
def gate():
    w,h=640,560; im,d=canvas(w,h); cx=w//2; G=h-4; WOOD=(138,62,44,255); SH=(98,42,34,255); HI=(176,92,62,255); BEAM=(116,70,46,255)
    def post(x,top,r):
        R(d,x-r,top,x+r,G-34,WOOD); R(d,x-r+3,top,x-r+3+r*.55,G-34,SH,0); R(d,x+r*.25,top,x+r*.25+4,G-34,HI,0); L(d,[(x-r,top),(x-r,G-34)],INK,3); L(d,[(x+r,top),(x+r,G-34)],INK,3)
        P(d,[(x-r-8,G-34),(x+r+8,G-34),(x+r+12,G-20),(x+r+8,G-10),(x-r-8,G-10),(x-r-12,G-20)],(166,164,162,255)); R(d,x-r-15,G-12,x+r+15,G,(142,140,142,255)); L(d,[(x-r-6,G-27),(x+r+4,G-27)],(204,202,198,255),2)
    for x,t,r in ((74,236,11),(w-74,236,11),(196,170,14),(w-196,170,14)): post(x,t,r)
    def beam(x0,x1,y,t,n):
        R(d,x0,y,x1,y+t,BEAM); R(d,x0+3,y+3,x1-3,y+7,(152,98,64,255),0); L(d,[(x0,y),(x1,y),(x1,y+t),(x0,y+t),(x0,y)],INK,3)
        for i in range(n):   # a row of simple cloud scrolls
            X=x0+(i+.5)*(x1-x0)/n; Y=y+t/2+1; L(d,[(X-13,Y+3),(X-7,Y-4),(X,Y+3),(X+7,Y-4),(X+13,Y+3)],(214,170,84,255),2)
    beam(48,w-48,286,24,14); beam(160,w-160,206,26,8); beam(166,w-166,262,18,0)
    for s in (1,-1):   # braces under the beams
        X=lambda x:cx+s*(x-cx)
        P(d,[(X(182),310),(X(156),310),(X(182),340)],BEAM,2); P(d,[(X(88),310),(X(114),310),(X(88),340)],BEAM,2); P(d,[(X(210),310),(X(248),310),(X(236),320),(X(222),326),(X(210),350)],BEAM,2)
        for x in (92,118,144): P(d,[(X(x-7),286),(X(x+7),286),(X(x+11),268),(X(x-11),268)],(92,54,38,255),2)
    for i in range(9): x=178+i*(w-356)/8; P(d,[(x-8,206),(x+8,206),(x+13,186),(x-13,186)],(92,54,38,255),2)
    R(d,cx-92,212,cx+92,284,(120,74,44,255)); R(d,cx-83,220,cx+83,276,(44,28,26,255),2); L(d,[(cx-78,225),(cx+78,225),(cx+78,271),(cx-78,271),(cx-78,225)],(214,170,84,255),2)
    im=done(im); T={n:Image.open(D+f'tile/{n}.png').convert('RGBA') for n in ('roof_l','roof_r','roof_m1')}
    def roof(mids,k,x,y):
        ps=[T['roof_l']]+[T['roof_m1']]*mids+[T['roof_r']]; W=sum(p.width for p in ps); r=Image.new('RGBA',(W,372)); X=0
        for p in ps: r.paste(p,(X,0)); X+=p.width
        b=r.getbbox(); r=r.crop(b); r=r.resize((int(r.width*k[0]),int(r.height*k[1])),Image.LANCZOS); im.alpha_composite(r,(int(x-r.width/2),int(y-r.height)))
    roof(0,(.32,.30),88,276); roof(0,(.32,.30),w-88,276); roof(1,(.52,.46),cx,196)
    return im
if __name__=='__main__':
    m=json.load(open(D+'parts.json')); v=m['village']
    for n,im,a in (('plaque',plaque(),None),('banner',banner(),(4,10)),('gate',gate(),(320,556))):
        im.save(D+f'village/{n}.png',optimize=True); v[n]=dict(size=list(im.size),anchor=list(a or (im.width//2,im.height//2)))
    json.dump(m,open(D+'parts.json','w'),indent=1)
