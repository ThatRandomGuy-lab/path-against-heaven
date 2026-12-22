# Guide sheets for the fighters' hairstyles (L2 art): per body five heads and three pieces of hanging hair on one
# 1216x832 picture, drawn over the approved figure's own head. Coordinates are those of the man's source painting; the
# women's heads sit DY lower. fighter_hair_cut.py uses the same table to cut. Run from the repo root.
import json, numpy as np
from PIL import Image, ImageDraw
K=1.6; CW,CH=304,416; HEAD0=(304,8); BACK0=(384,84)      # scale, cell, top left corner of a head cell and a hanging-hair cell
RIGS=dict(m_c1=0,f_adult=36,f_youth=36)
STYLES=dict(m=['topknot','half_up','short','long_loose','wild'],f=['high_bun','long_loose','side_braid','bun_half','wavy']); BACKS=dict(m=['long','mane',''],f=['long','braid','waves'])
GREEN=(98,214,92); INK=(18,18,28); C=(56,82,156); HI=(108,146,214); DK=(34,52,110); GOLD=(206,168,80); WHITE=(236,236,240)
def cells(rig):
    g=rig[0]; return [('head',s) for s in STYLES[g]]+[('back',s) for s in BACKS[g]]
class Cell:
    def __init__(s,origin,img=None):
        s.o=origin; s.im=img or Image.new('RGB',(CW,CH),GREEN); s.d=ImageDraw.Draw(s.im)
    def p(s,l): return [((x-s.o[0])*K,(y-s.o[1])*K) for x,y in l]
    def shape(s,l,f=C,w=5): q=s.p(l); s.d.polygon(q,fill=f); s.d.line(q+[q[0]],fill=INK,width=w,joint='curve') if w else None
    def lines(s,ls,f=DK,w=4):
        for l in ls: s.d.line(s.p(l),fill=f,width=w,joint='curve')
    def ell(s,cx,cy,a,b,f=C,w=5): (x0,y0),(x1,y1)=s.p([(cx-a,cy-b),(cx+a,cy+b)]); s.d.ellipse((x0,y0,x1,y1),fill=f,outline=INK,width=w)
def head(rig,style):
    dy=RIGS[rig]; J=json.load(open(f'tools/portrait_parts/figures/{rig}.json')); src=Image.open(J['source']).convert('RGB'); o=(HEAD0[0],HEAD0[1]+dy)
    im=src.crop((o[0],o[1],int(o[0]+CW/K),int(o[1]+CH/K))).resize((CW,CH),Image.LANCZOS); a=np.asarray(im).copy()
    full=np.asarray(src).astype(int); ref=full[4,4]
    from scipy import ndimage as nd
    b=np.abs(a.astype(int)-ref).max(2)<22; lab,_=nd.label(b); sz=nd.sum(b,lab,range(1,lab.max()+1)); a[nd.binary_dilation(np.isin(lab,1+np.where(sz>6000)[0]),iterations=2)]=GREEN
    c=Cell((HEAD0[0],HEAD0[1]),Image.fromarray(a)); male=rig[0]=='m'
    # the ponytail and its ring go
    c.d.polygon(c.p([(434,60),(446,8),(500,8),(500,150),(462,150),(462,96),(450,82)]),fill=GREEN)
    if style in('topknot','high_bun','short','side_braid','wild','wavy'):   # no long lock before the face
        c.d.polygon(c.p([(292,96),(342,106),(341,128),(343,150),(338,170),(349,186),(346,226),(292,226)]),fill=GREEN); c.lines([[(346,108),(341,124),(343,146),(346,152)]],INK,4)
    crown=[(344,116),(350,92),(372,72),(404,64),(436,70),(458,90),(468,122),(466,150),(460,172)]
    nape=lambda e:[(446,176),(436,150),(428,122),(420,112),(404,116),(392,110),(376,100),(360,104)]
    if style in('topknot','half_up','high_bun','bun_half'):
        c.shape(crown+nape(0),C); c.lines([[(352,104),(384,84),(426,76)],[(372,102),(404,90),(438,82)],[(410,112),(434,100),(448,86)],[(440,146),(456,120),(454,92)]]); c.lines([[(376,80),(400,74)]],HI,7)
        if style in('topknot','half_up'): c.ell(444,54,23,21); c.lines([[(428,54),(444,42),(460,54)],[(434,62),(446,52)]]); c.shape([(426,68),(458,73),(456,85),(424,80)],WHITE,4)
        else:
            c.ell(442,54,29,24); c.lines([[(420,54),(442,38),(464,54)],[(426,64),(444,50),(460,64)]]); c.lines([[(406,44),(480,66)]],GOLD,7); c.ell(480,66,4,4,(206,60,50),3)
        if style=='high_bun':
            for x,y in ((452,120),(456,142),(450,162)): c.ell(x,y,15,12)
    if style in('half_up','bun_half'): c.shape([(388,108),(398,130),(396,170),(402,196),(410,170),(410,128),(404,110)]); c.shape([(436,120),(468,120),(476,160),(478,206),(440,206),(436,160)])
    if style=='short':
        c.shape([(334,142),(326,120),(340,92),(364,70),(398,56),(424,60),(440,52),(446,66),(470,72),(464,86),(482,104),(470,116),(484,140),(468,144),(472,168),(456,160),(450,182),(440,156),(428,124),(414,112),(404,130),(394,112),(380,134),(370,112),(352,138),(348,120)])
        c.lines([[(400,66),(372,90),(358,120)],[(430,72),(410,92),(396,116)],[(450,88),(446,120),(450,150)]]); c.lines([[(380,78),(410,68)]],HI,7)
    if style=='wild':
        c.shape([(332,152),(318,132),(330,112),(318,98),(344,86),(344,66),(372,66),(384,46),(406,58),(430,40),(438,62),(466,58),(464,82),(488,96),(474,112),(492,138),(474,146),(486,178),(466,176),(468,206),(446,190),(436,204),(430,170),(424,130),(412,114),(402,134),(392,114),(378,138),(368,114),(350,142),(346,122)])
        c.lines([[(398,64),(368,90),(350,122)],[(432,66),(410,92),(394,118)],[(458,82),(446,120),(456,176)]]); c.lines([[(376,82),(408,70)]],HI,7)
    if style in('long_loose','wavy'):
        w=8 if style=='wavy' else 0
        c.shape([(346,118),(338,142) if style=='wavy' else (334,150),(342,104),(352,82),(380,62-w),(412,56-w),(444,66-w),(468,92),(480+w,130),(482+w,170),(484+w,212),(440,214),(428,206),(414,212),(400,206),(404-w,170),(396,140),(384,116),(364,106)])
        c.lines([[(410,66),(384,86),(362,106)],[(430,70),(418,110),(420,200)],[(452,84),(446,130),(448,206)],[(400,100),(408,140),(412,196)]]); c.lines([[(384,78),(424,68)]],HI,7)
    if style=='side_braid':
        c.shape([(338,136),(340,104),(354,80),(382,62),(414,58),(444,68),(466,94),(474,130),(470,170),(476,206),(446,208),(440,170),(430,134),(416,116),(402,132),(388,114),(372,130),(360,112),(346,134)])
        c.lines([[(414,66),(384,88),(364,112)],[(438,76),(420,100),(404,122)],[(454,96),(452,140),(462,196)]]); c.lines([[(384,78),(424,68)]],HI,7)
    return c.im
def back(style):
    c=Cell(BACK0)
    if style=='long':
        c.shape([(424,96),(470,92),(494,120),(504,180),(508,250),(500,310),(488,340),(476,312),(466,338),(454,300),(444,322),(436,270),(430,200),(422,140)]); c.lines([[(440,104),(450,180),(458,290)],[(458,100),(474,180),(480,300)],[(478,110),(492,200),(492,300)]]); c.lines([[(436,130),(446,190)]],HI,7)
    if style=='mane':
        c.shape([(420,96),(472,92),(496,116),(490,136),(512,160),(498,176),(518,204),(500,212),(508,240),(484,230),(478,256),(462,232),(446,250),(440,220),(424,226),(428,190),(414,180),(424,150)]); c.lines([[(440,104),(444,160),(440,214)],[(460,102),(470,160),(466,226)],[(476,112),(490,160),(488,222)]]); c.lines([[(432,130),(438,176)]],HI,7)
    if style=='braid':
        y=108
        c.shape([(424,96),(468,94),(478,118),(462,134),(436,134),(422,118)])
        for i in range(7):
            w=22-i*1.6; x=452+i*3; c.shape([(x-w,y+14),(x,y+4),(x+w,y+14),(x+w-4,y+34),(x,y+44),(x-w+4,y+34)]); c.lines([[(x-w+4,y+16),(x+4,y+38)]]); y+=25
        c.shape([(462,y+8),(484,y+8),(484,y+18),(462,y+18)],WHITE,4); c.shape([(462,y+18),(484,y+18),(482,y+38),(474,y+52),(466,y+38)])
    if style=='waves':
        c.shape([(420,96),(474,92),(506,122),(500,152),(520,186),(508,220),(526,256),(508,290),(514,316),(486,332),(470,306),(452,328),(436,296),(446,262),(426,232),(438,196),(418,166),(426,132)]); c.lines([[(440,104),(436,150),(456,196),(446,240),(462,290)],[(462,102),(466,150),(484,196),(474,240),(492,300)]]); c.lines([[(432,130),(432,150),(448,186)]],HI,7)
    return c.im
if __name__=='__main__':
    for rig in RIGS:
        sh=Image.new('RGB',(4*CW,2*CH),GREEN)
        for i,(k,s) in enumerate(cells(rig)):
            if s: sh.paste(head(rig,s) if k=='head' else back(s),(i%4*CW,i//4*CH))
        sh.save(f'art/raw/guides/fhair_{rig}.png')
