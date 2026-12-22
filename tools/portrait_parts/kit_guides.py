# Guides for the people kit's portrait parts, drawn on the approved base heads (DESIGN/22). Run from the repo root.
import numpy as np
from PIL import Image, ImageDraw
SRC='art/raw/batch10a_people_kit/%s_0.jpg'; G='art/raw/guides/kit_%s.png'
INK=(22,20,30); C=(52,120,190); HI=(120,190,235); DK=(30,74,132)
def base(n):
    im=Image.open(SRC%n).convert('RGB'); return im,im.getpixel((20,40)),ImageDraw.Draw(im)
def shape(d,p,f=C,w=6): d.polygon(p,fill=f); d.line(p+[p[0]],fill=INK,width=w,joint='curve')
def strands(d,ls,f=DK,w=5):
    for l in ls: d.line(l,fill=f,width=w,joint='curve')
def behind(im,poly,bg,f=DK,low=None):
    """Hair that hangs behind: only the backdrop is covered, never the person."""
    a=np.asarray(im).astype(int); back=np.abs(a-np.array(bg)).max(2)<34
    m=Image.new('L',im.size,0); ImageDraw.Draw(m).polygon(poly,fill=255); o=np.asarray(im).copy(); o[back&(np.asarray(m)>0)]=f; return Image.fromarray(o)
def man(n='KIT-m-tied-c'):
    im,bg,d=base(n); CLOTH=(229,228,222)
    for s in (1,-1):   # the two buns at the nape go; the pale sheet behind the shoulders becomes the robe
        X=lambda x:434+s*(x-434)
        d.polygon([(X(626),674),(X(720),640),(X(720),800),(X(546),806),(X(543),766),(X(598),716)],fill=bg)
        d.line([(X(626),674),(X(598),716),(X(543),766)],fill=INK,width=5)
        d.polygon([(X(562),836),(X(666),864),(X(840),948),(X(840),1060),(X(740),1010),(X(630),940)],fill=CLOTH)
        d.line([(X(556),832),(X(666),864),(X(840),948)],fill=INK,width=6)
    o=np.asarray(im).copy(); q=o.astype(int); blue=(q[...,2]-q[...,0]>25)&(q[...,2]>=q[...,1]-12); blue[:664]=False; blue[800:]=False; o[blue]=bg   # what is left of the buns
    im=Image.fromarray(o); d=ImageDraw.Draw(im)
    for s in (1,-1): d.polygon([(434+s*x,y) for x,y in ((200,684),(176,722),(120,772),(114,798),(262,800),(262,684))],fill=bg)
    return im,bg
def m_plain(): im,_=man(); im.save(G%'m_plain')
def m_half():
    im,bg=man(); im=behind(im,[(190,330),(150,560),(120,800),(90,1010),(200,1040),(660,1040),(780,1010),(745,800),(715,560),(676,330)],bg); d=ImageDraw.Draw(im)
    shape(d,[(212,330),(188,480),(180,640),(196,800),(222,880),(236,790),(226,640),(236,480),(262,372)]); shape(d,[(656,330),(680,480),(688,640),(672,800),(648,880),(634,790),(642,640),(632,480),(606,372)])
    strands(d,[[(212,400),(200,560),(208,760)],[(656,400),(668,560),(660,760)]]); im.save(G%'m_half')
def m_short():
    im,bg=man(); d=ImageDraw.Draw(im); d.polygon([(290,0),(580,0),(590,176),(434,148),(280,176)],fill=bg)
    shape(d,[(196,560),(176,420),(196,280),(250,190),(330,136),(434,118),(540,134),(620,190),(676,280),(694,420),(672,560),(650,470),(634,390),(600,330),(560,440),(530,340),(486,452),(450,336),(400,456),(366,340),(316,440),(280,336),(240,390),(222,470)])
    for t in ([(230,215),(170,190),(205,280)],[(330,140),(300,84),(390,124)],[(470,120),(520,70),(545,140)],[(630,200),(706,190),(676,290)]): shape(d,t)
    shape(d,[(290,190),(434,160),(580,190),(520,206),(434,196),(350,206)],HI,1); im.save(G%'m_short')
def f_clean():
    """Only the head itself stays: the bun, the rolled sides and the loose strands go."""
    im,bg,d=base('KIT-f-tied-1'); half=[(424,146),(518,158),(600,212),(648,330),(652,470),(640,604),(602,618),(566,690),(500,752),(528,766),(546,800)]
    keep=Image.new('L',im.size,0); ImageDraw.Draw(keep).polygon(half+[(848-x,y) for x,y in half[::-1]],fill=255); o=np.asarray(im).copy(); k=np.asarray(keep)>0; k[800:]=True
    o[~k]=bg; return Image.fromarray(o),bg
def f_plain(): base('KIT-f-tied-1')[0].save(G%'f_plain')
def f_long():
    im,bg=f_clean(); im=behind(im,[(200,240),(130,520),(110,800),(90,1216),(760,1216),(740,800),(715,520),(645,240)],bg); d=ImageDraw.Draw(im)
    shape(d,[(424,150),(330,160),(240,215),(190,320),(160,520),(140,760),(130,1000),(160,1150),(230,1160),(262,1000),(244,800),(226,640),(236,500),(270,410),(350,340),(424,250)])
    shape(d,[(424,150),(518,160),(606,215),(658,320),(688,520),(708,760),(718,1000),(690,1150),(618,1160),(586,1000),(604,800),(622,640),(612,500),(578,410),(498,340),(424,250)])
    strands(d,[[(400,190),(280,290),(210,480),(190,760),(186,1080)],[(448,190),(568,290),(638,480),(658,760),(662,1080)],[(380,240),(270,360),(222,520)],[(468,240),(578,360),(626,520)]]); im.save(G%'f_long')
def f_braid():
    im,bg=f_clean(); d=ImageDraw.Draw(im)
    shape(d,[(200,620),(180,440),(206,300),(270,205),(350,160),(424,148),(500,160),(580,205),(642,300),(668,440),(650,620),(622,540),(606,430),(566,350),(500,420),(452,340),(408,424),(356,344),(300,420),(262,380),(236,450),(224,540)])
    y=640; x=652
    for i in range(8):
        w=54-i*3; shape(d,[(x-w,y),(x,y-26),(x+w,y),(x+w-10,y+50),(x,y+74),(x-w+10,y+50)]); d.line([(x-w+8,y+6),(x+8,y+60)],fill=DK,width=5); y+=60; x-=5
    d.rectangle((x-24,y-4,x+30,y+22),fill=(236,236,240),outline=INK,width=4); shape(d,[(x-26,y+22),(x+30,y+22),(x+16,y+96),(x-4,y+70),(x-18,y+92)])
    shape(d,[(300,210),(424,184),(548,210),(500,224),(424,214),(348,224)],HI,1); im.save(G%'f_braid')
T,TD,W=(46,140,124),(26,92,84),(232,236,234)
def robe(im,bg,cx,neck,top,out):
    d=ImageDraw.Draw(im)
    for s in (1,-1):
        X=lambda x:cx+s*x
        shape(d,[(X(0),1216),(X(0),top+120),(X(neck-6),top-60),(X(neck+46),top-26),(X(neck+170),top+16),(X(neck+300),top+84),(X(neck+360),top+240),(X(neck+360),1216)],T)
        strands(d,[[(X(neck+150),top+150),(X(neck+120),1216)],[(X(neck+250),top+190),(X(neck+230),1216)]],TD)
    shape(d,[(cx-neck,top-54),(cx-neck-14,top+10),(cx-34,top+130),(cx,top+170),(cx+34,top+130),(cx+neck+14,top+10),(cx+neck,top-54),(cx+22,top+70),(cx,top+92),(cx-22,top+70)],TD)          # high collar
    shape(d,[(cx-14,top+130),(cx+14,top+130),(cx+14,1216),(cx-14,1216)],W,4); d.line([(cx-neck-6,top-20),(cx-30,top+110)],fill=W,width=9); d.line([(cx+neck+6,top-20),(cx+30,top+110)],fill=W,width=9)
    for y in (top+180,top+270): d.line([(cx-70,y),(cx+70,y)],fill=INK,width=10); d.ellipse((cx-13,y-13,cx+13,y+13),fill=INK)
    im.save(G%out)
if __name__=='__main__':
    m_plain(); m_half(); m_short(); f_plain(); f_long(); f_braid()
    im,bg=man(); robe(im,bg,434,112,872,'m_robe'); im,bg,_=base('KIT-f-tied-1'); robe(im,bg,424,100,850,'f_robe')
