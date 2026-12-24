# More cuts of clothes (playtest 7, note 1; DESIGN/57 §2). Fully covered, painted in pale cloth: the game gives the colour. Run from the repo root.
import sys
sys.path.insert(0,'tools/portrait_parts')
from kit_guides3 import *
P1,P2,P3,FUR,LEA=(226,224,216),(186,182,172),(150,144,134),(206,196,180),(120,86,60)
def start(g):
    if g=='m': im,bg=man(); return im,ImageDraw.Draw(im),434,112,872
    im,bg,_=base('KIT-f-tied-1'); return im,ImageDraw.Draw(im),424,100,850
def body(d,ax,n,t,f=P1):
    for s in (1,-1):
        X=lambda x:ax+s*x; shape(d,[(X(0),1216),(X(0),t+120),(X(n-6),t-60),(X(n+46),t-26),(X(n+170),t+16),(X(n+300),t+84),(X(n+360),t+240),(X(n+360),1216)],f); strands(d,[[(X(n+150),t+150),(X(n+120),1216)],[(X(n+250),t+190),(X(n+230),1216)]],P2)
def cross(d,ax,n,t,col,w=46,inner=WHITE):
    """Crossed collar 交领, the left side over the right one, closed at the throat."""
    shape(d,[(ax-n,t-56),(ax-n-10,t+4),(ax,t+130),(ax+n+10,t+4),(ax+n,t-56),(ax,t+70)],inner,5)
    shape(d,[(ax-n-4,t-60),(ax-n-w,t-34),(ax+30,1216),(ax+30+w*1.6,1216),(ax-10,t+110)],col,6); shape(d,[(ax+n+4,t-60),(ax+n+w,t-34),(ax-60,1216),(ax-60-w*1.6,1216),(ax+10,t+96)],col,6)
def wanderer(g):   # long outer robe with a travelling cape and a scarf
    im,d,ax,n,t=start(g); body(d,ax,n,t); cross(d,ax,n,t,P2,40)
    for s in (1,-1):
        X=lambda x:ax+s*x; shape(d,[(X(n+10),t-30),(X(n+120),t-14),(X(n+290),t+66),(X(n+372),t+230),(X(n+372),1216),(X(n+190),1216),(X(n+120),t+190)],P3)
    shape(d,[(ax-n-40,t-54),(ax-n-60,t+26),(ax-60,t+96),(ax+60,t+96),(ax+n+60,t+26),(ax+n+40,t-54),(ax+n-6,t-66),(ax+50,t+14),(ax-50,t+14),(ax-n+6,t-66)],P2); strands(d,[[(ax-n-30,t+4),(ax,t+66),(ax+n+30,t+4)]],P3); shape(d,[(ax+70,t+80),(ax+130,t+60),(ax+150,t+250),(ax+96,t+270)],P2); im.save(G%(g+'_wanderer'))
def hunter(g):   # fur collar, leather strap
    im,d,ax,n,t=start(g); body(d,ax,n,t,P2); cross(d,ax,n,t,P3,36); import math
    for s in (1,-1):
        q=[(n-4,t-70),(n+60,t-50),(n+190,t+4),(n+250,t+60),(n+230,t+120),(n+150,t+90),(n+60,t+70),(40,t+150),(20,t+110),(n-20,t+10)]; r=[]
        for a,b in zip(q,q[1:]+q[:1]):
            for k in range(4):
                x=a[0]+(b[0]-a[0])*k/4; y=a[1]+(b[1]-a[1])*k/4; r.append((ax+s*(x+(9 if k%2 else -7)),y+(12 if k%2 else -8)))
        shape(d,r,FUR,5)
    d.line([(ax-n-250,t+110),(ax+n+60,1216)],fill=INK,width=46); d.line([(ax-n-250,t+110),(ax+n+60,1216)],fill=LEA,width=34); im.save(G%(g+'_hunter'))
def merchant(g):   # round collar 圆领袍 with a rich border
    im,d,ax,n,t=start(g); body(d,ax,n,t); shape(d,[(ax-n-6,t-64),(ax-n-22,t-10),(ax-70,t+62),(ax,t+84),(ax+70,t+62),(ax+n+22,t-10),(ax+n+6,t-64),(ax+n-14,t-20),(ax+50,t+26),(ax,t+40),(ax-50,t+26),(ax-n+14,t-20)],GOLD,6)
    shape(d,[(ax+60,t+60),(ax+n+18,t+10),(ax+n+66,t+60),(ax+n+80,1216),(ax+n+30,1216),(ax+n+20,t+100)],GOLD,6)
    for y in (t+90,t+190,t+290): d.ellipse((ax+n+28,y-13,ax+n+56,y+15),fill=JADE,outline=INK,width=4)
    for x,y in ((-150,1060),(-30,1120),(-250,1140)): d.ellipse((ax+x-50,y-50,ax+x+50,y+50),outline=P2,width=7); d.ellipse((ax+x-24,y-24,ax+x+24,y+24),outline=P2,width=6)
    im.save(G%(g+'_merchant'))
def scholar(g):   # Daoist robe 道袍 with broad dark borders
    im,d,ax,n,t=start(g); body(d,ax,n,t); cross(d,ax,n,t,(74,78,96),62)
    for s in (1,-1): X=lambda x:ax+s*x; strands(d,[[(X(n+90),t+40),(X(n+70),1216)]],P2)
    im.save(G%(g+'_scholar'))
def fighter(g):   # fitted 劲装 with shoulder guards
    im,d,ax,n,t=start(g); body(d,ax,n,t,P2); cross(d,ax,n,t,(74,78,96),34,P2)
    for s in (1,-1):
        X=lambda x:ax+s*x
        for k in range(3): shape(d,[(X(n+110+k*36),t+6+k*52),(X(n+290+k*22),t+64+k*62),(X(n+350+k*8),t+150+k*70),(X(n+150+k*30),t+80+k*66)][::-1],P3 if k%2 else (96,98,112),6)
    d.line([(ax-n-120,t+30),(ax+n+90,1216)],fill=INK,width=30); d.line([(ax-n-120,t+30),(ax+n+90,1216)],fill=LEA,width=20); im.save(G%(g+'_fighter'))
R3=['wanderer','hunter','merchant','scholar','fighter']
if __name__=='__main__':
    for g in 'mf':
        for r in R3: globals()[r](g)
