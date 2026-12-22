# Guide for the building kit (DESIGN/21 L1.5): one straight-front house, drawn flat with no perspective, so it can be
# cut at its posts into bays and roof pieces that fit in any order. Run from the repo root.
import sys
from PIL import Image, ImageDraw
W,H=1216,832; GREEN=(30,215,60)
BAY=176; N=5; X0=(W-BAY*N)//2; WALL_T,WALL_B,BASE_B=470,690,728; EAVE,RIDGE=486,214; OVER=92; HIP=150
STYLES={'village':dict(wall=(236,226,206),wood=(104,66,42),dark=(58,36,26),tile=(92,104,122),line=(52,60,74),stone=(150,146,140),ridge=(66,74,90)),
        'thatch':dict(wall=(214,190,152),wood=(120,82,50),dark=(70,46,30),tile=(196,160,98),line=(140,104,56),stone=(140,132,122),ridge=(150,112,62))}
INK=(24,20,24)
def house(style):
    c=STYLES[style]; im=Image.new('RGB',(W,H),GREEN); d=ImageDraw.Draw(im); x1=X0+BAY*N
    d.rectangle((X0-26,WALL_B,x1+26,BASE_B),fill=c['stone'],outline=INK,width=4)
    for x in range(X0-26,x1+26,64): d.line((x,WALL_B,x,BASE_B),fill=(110,106,102),width=3)
    d.rectangle((X0,WALL_T,x1,WALL_B),fill=c['wall'],outline=INK,width=4)
    kinds=['plain','window','door','window','plain']
    for i,k in enumerate(kinds):
        a=X0+BAY*i; m=a+BAY//2
        d.rectangle((a,WALL_B-46,a+BAY,WALL_B),fill=c['wood'],outline=INK,width=3)
        if k=='window':
            d.rectangle((m-52,WALL_T+58,m+52,WALL_B-62),fill=(250,232,190),outline=c['dark'],width=9)
            for j in range(-2,3): d.line((m+j*20,WALL_T+62,m+j*20,WALL_B-66),fill=c['dark'],width=4)
            for y in (WALL_T+88,WALL_T+124): d.line((m-50,y,m+50,y),fill=c['dark'],width=4)
        if k=='door':
            d.rectangle((m-66,WALL_T+34,m+66,WALL_B),fill=c['wood'],outline=c['dark'],width=10); d.line((m,WALL_T+36,m,WALL_B),fill=INK,width=5)
            for s in (-1,1):
                d.rectangle((m+s*33-22,WALL_T+58,m+s*33+22,WALL_T+124),fill=(250,232,190),outline=c['dark'],width=5); d.ellipse((m+s*12-5,WALL_T+140,m+s*12+5,WALL_T+150),fill=(210,170,80),outline=INK)
            d.rectangle((m-80,WALL_B,m+80,BASE_B+10),fill=(176,172,164),outline=INK,width=4); d.line((m-80,WALL_B+22,m+80,WALL_B+22),fill=INK,width=3)
    for i in range(N+1):
        a=X0+BAY*i; d.rectangle((a-11,WALL_T,a+11,WALL_B),fill=c['wood'],outline=INK,width=4)
    d.rectangle((X0-14,WALL_T,x1+14,WALL_T+26),fill=c['wood'],outline=INK,width=4)
    # roof: straight up-and-down tile rows in the middle, sloping hips at both ends
    L,R=X0-OVER,x1+OVER
    roof=[(L-6,EAVE-26),(L+40,EAVE),(R-40,EAVE),(R+6,EAVE-26),(R-HIP+30,RIDGE+60),(R-HIP,RIDGE),(L+HIP,RIDGE),(L+HIP-30,RIDGE+60)]
    d.polygon(roof,fill=c['tile']); 
    for x in range(X0+58,x1-50,22): d.line((x,RIDGE,x,EAVE),fill=c['line'],width=4)
    for i in range(1,7):
        t=i/7; d.line((L+HIP-(HIP-30)*0*t+0,RIDGE+4,L+HIP-(HIP+0)*t*1.0+10,EAVE-6),fill=c['line'],width=4); d.line((R-HIP,RIDGE+4,R-HIP+HIP*t-10,EAVE-6),fill=c['line'],width=4)
    if style=='village':
        for y in range(RIDGE+34,EAVE,34): d.line((L+HIP-(y-RIDGE)/(EAVE-RIDGE)*HIP*.8,y,R-HIP+(y-RIDGE)/(EAVE-RIDGE)*HIP*.8,y),fill=c['line'],width=2)
    d.line(roof+[roof[0]],fill=INK,width=6)
    d.rectangle((L+40,EAVE-14,R-40,EAVE+4),fill=c['ridge'],outline=INK,width=3)
    d.rectangle((L+HIP-12,RIDGE-18,R-HIP+12,RIDGE+10),fill=c['ridge'],outline=INK,width=5)
    for s,x in ((-1,L+HIP-12),(1,R-HIP+12)): d.polygon([(x,RIDGE+10),(x,RIDGE-18),(x+s*22,RIDGE-46),(x+s*20,RIDGE-6)],fill=c['ridge'],outline=INK)
    return im
if __name__=='__main__':
    for s in STYLES: house(s).save('art/raw/guides/house_%s.png'%s)
