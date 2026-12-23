# The single pieces of sects7.py: bell, fighting ring, cave doors, gates, towers, altar, cages, flags, signs, lamps, shacks.
import json, math, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from signs_gate import canvas, L, P, done, INK
from sects7 import *
OUT={}
def keep(s,n,im,anchor=None): write(s,n,im); OUT.setdefault(s,{})[n]=dict(size=list(im.size),anchor=list(anchor or (im.width//2,im.height-4)))
def M(): return json.load(open(D+'parts.json'))
def row(ws,rs,bays,k,roof=True,wall=True):
    """a row of the kit as one picture; returns (picture, x of the middle, y of the wall line)"""
    m=M(); H=Image.new('RGBA',(len(bays)*176+360,760),(0,0,0,0)); X,Y=180,700
    def put(s,n,x): im=Image.open(D+f'{s}/{n}.png').convert('RGBA'); a=m[s][n]['anchor']; H.alpha_composite(im,(x-a[0],Y-a[1]))
    if wall:
        for i,b in enumerate(bays): put(ws,'bay_'+b,X+i*176)
        put(ws,'end_l',X); put(ws,'end_r',X+len(bays)*176)
    if roof:
        for i in range(len(bays)): put(rs,'roof_l' if i==0 else 'roof_r' if i==len(bays)-1 else f'roof_m{1+i%3}',X+i*176)
    return H.resize((round(H.width*k),round(H.height*k)),Image.LANCZOS),H.width*k/2,Y*k
def tower(ws,rs,tiers,k,shrink=.8,door=True):
    """a pagoda: tiers = bays of each storey from below; of the lower roofs only the eaves show, closed by a ridge"""
    W=int((tiers[0]*176+380)*k); o=Image.new('RGBA',(W,int(560*k*len(tiers)+300*k)),(0,0,0,0)); y=o.height-50*k; kk=k; put=[]
    for i,n in enumerate(tiers):
        b=['window' if j%2 else 'window2' for j in range(n)]
        if i==0 and door: b[n//2]='door'
        im,cx,wy=row(ws,rs,b if n>1 else b+b,kk); sq=.6 if n==1 else 1.
        if n==1: im=im.resize((int(im.width*sq),im.height),Image.LANCZOS); cx=im.width/2
        if i<len(tiers)-1:
            top=int(wy-352*kk); q=np.asarray(im).copy(); q[:top]=0; im=Image.fromarray(q); xs=np.where(q[top+3,:,3]>120)[0]; x0,x1=xs.min(),xs.max(); c=np.median(q[top+4:top+14,x0+20:x1-20,:3].reshape(-1,3),0); poly(im,[(x0-4,top+7),(x0+3,top-5),(x1-3,top-5),(x1+4,top+7)],tuple(int(v) for v in np.minimum(255,c*1.25))+(255,),2.4)
        put.append((im,int(W/2-cx),int(y-wy))); y-=338*kk; kk*=shrink
    for im,x,yy in put[::-1]: o.alpha_composite(im,(max(0,x),max(0,yy)))
    b=o.getbbox(); return o.crop(b)
def recolour(im,f):
    a=np.asarray(im.convert('RGBA')).astype(np.float32).copy(); h=hsv(a); v=lum(a); f(a,h,v); return Image.fromarray(a.clip(0,255).astype('uint8'))
def paint(a,m,pts,v): k=soft(m,.5); a[...,:3]=a[...,:3]*(1-k)+ramp(v,pts)*k
def blue(h,v): return (h[...,0]>128)&(h[...,0]<176)&(h[...,1]>40)&(v>40)
XU=[(40,'1f3328'),(80,'3c5c48'),(110,'5b8060'),(160,'88a884')]; JI=[(40,'10275c'),(80,'1f4fa8'),(110,'3578d6'),(160,'9cc8f4')]; SHA=[(40,'0d0b10'),(80,'201c26'),(110,'332c3a'),(160,'7a2c34')]; BAO=[(40,'4a2408'),(80,'a05e14'),(110,'d8922a'),(160,'ffd878')]
def gates():
    g=Image.open(D+'village/gate.png')
    def dress(roof,wood,stone,gold):
        def f(a,h,v):
            b=blue(h,v); w=((h[...,0]<24)|(h[...,0]>244))&(h[...,1]>95)&(v>40); s=(h[...,1]<26)&(v>90); y=(h[...,0]>20)&(h[...,0]<36)&(h[...,1]>110)&(v>150); paint(a,b,roof,v); paint(a,w&~y,wood,v); paint(a,s,stone,v); paint(a,y,gold,v)
        return recolour(g,f)
    keep('sect','gate_xu',dress(XU,[(50,'3e3a2c'),(80,'6b5f42'),(130,'9a8760')],[(90,'6f756c'),(200,'b4baac')],[(150,'b8a468'),(200,'d8c890')]),(320,556))
    keep('sect','gate_ji',dress(JI,[(50,'8fa2b8'),(80,'d3dde8'),(130,'fbfdff')],[(90,'93a3b4'),(200,'eef3f8')],[(150,'4b83c8'),(200,'8fc0f0')]),(320,556))
    im=dress(SHA,[(50,'140c10'),(80,'2e2028'),(130,'5a3038')],[(90,'26222a'),(200,'5a5460')],[(150,'b02c28'),(200,'e84c38')])
    for x in (74,196,444,566): poly(im,[(x-7,236 if x in(74,566) else 170),(x,(236 if x in(74,566) else 170)-58),(x+7,236 if x in(74,566) else 170)],C('3a3440'),2.2) if False else None
    keep('sect','gate_sha',im,(320,556))
    c=Image.open(D+'city/gate.png')
    def f(a,h,v): paint(a,blue(h,v),BAO,v); paint(a,(h[...,1]<34)&(v>90)&(np.arange(a.shape[0])[:,None]>330),[(90,'3c3458'),(140,'584f7c'),(176,'6f669a'),(210,'9a90c0')],v); paint(a,(h[...,1]<60)&(v>120)&(np.arange(a.shape[0])[:,None]<=330),[(120,'4c2236'),(240,'74304a')],v)
    keep('bao','gate',recolour(c,f),(380,756))
def bell():
    """an old bronze bell under a mended roof"""
    w,h=460,560; im,d=canvas(w,h); G=h-4; cx=w/2; ST=C('9aa094'); SL=C('c2c8b8'); W=C('7d6848'); WD=C('5a4a34')
    P(d,[(34,G),(50,G-34),(w-50,G-34),(w-34,G)],ST); P(d,[(50,G-34),(60,G-50),(w-60,G-50),(w-50,G-34)],SL); L(d,[(60,G-17),(w-60,G-17)],C('747a70'),1.6)
    for x in (92,w-92): R(d,x-10,210,x+10,G-50,W); R(d,x-10,210,x-3,G-50,WD,0); L(d,[(x-10,210),(x-10,G-50)],INK,3)
    R(d,70,222,w-70,246,W); R(d,82,262,w-82,276,WD,2.4)
    B=C('8a7a48'); BL=C('b8a868'); BD=C('5e5434')   # the bell, green with age at the rim
    P(d,[(cx-14,276),(cx+14,276),(cx+10,298),(cx-10,298)],BD,2.4); body=[(cx-54,316),(cx-30,298),(cx+30,298),(cx+54,316),(cx+64,400),(cx+80,440),(cx-80,440),(cx-64,400)]; P(d,body,B); P(d,[(cx+20,298),(cx+30,298),(cx+54,316),(cx+64,400),(cx+80,440),(cx+44,440),(cx+38,400),(cx+32,320)],BD,0); P(d,[(cx-44,318),(cx-30,306),(cx-26,306),(cx-36,322),(cx-46,398),(cx-56,398)],BL,0)
    for y,x in ((330,57),(396,64)): L(d,[(cx-x,y),(cx+x,y)],INK,2)
    for x in (-40,-14,14,40):
        for y in (344,360,376): E(d,cx+x-4,y-4,cx+x+4,y+4,BL,1.4)
    P(d,[(cx-80,440),(cx+80,440),(cx+84,452),(cx-84,452)],C('6f8a62')); L(d,body+[body[0]],INK,3)
    R(d,cx+104,384,cx+208,402,C('a08258')); L(d,[(cx+120,384),(cx+126,276)],C('b8a880'),2.4); L(d,[(cx+190,384),(cx+176,276)],C('b8a880'),2.4)
    im=done(im); r,x,y=row('xu','xu',['plain','plain2'],.62,True,False); r=r.crop(r.getbbox()); r=r.resize((452,int(r.height*452/r.width)),Image.LANCZOS); o=Image.new('RGBA',(w,h),(0,0,0,0)); o.alpha_composite(im); o.alpha_composite(r,(4,236-r.height)); keep('sect','bell',o)
def ring(name,stone,light,dark,cloth,mark):
    """a stone stage for bouts: steps in front, flags at the corners, a drum"""
    w,h=720,300; im,d=canvas(w,h); G=h-4; T=G-86
    P(d,[(64,T-34),(w-64,T-34),(w-16,T),(16,T)],C(light)); 
    for i in range(1,8): t=i/8; L(d,[(64+(w-128)*t,T-34),(16+(w-32)*t,T)],C(stone),1.6)
    L(d,[(42,T-18),(w-42,T-18)],C(stone),1.6)
    R(d,16,T,w-16,G,C(stone)); R(d,16,T,w-16,T+12,C(light),2.4); L(d,[(16,T+48),(w-16,T+48)],C(dark),2)
    for i in range(9): x=60+i*84; L(d,[(x,T+12),(x,T+48)],C(dark),2) if x<w-20 else None; L(d,[(x-40,T+48),(x-40,G)],C(dark),2) if x-40>18 else None
    for i in range(5): y=T+8+i*16; R(d,w/2-70-i*6,y,w/2+70+i*6,y+17,C(light) if i%2==0 else tone(light,.9),2.2)
    for x,s in ((50,1),(w-50,-1)):   # flags
        R(d,x-4,8,x+4,T-10,C('5a4636'),2.2); P(d,[(x,16),(x+s*62,22),(x+s*50,52),(x+s*66,84),(x,88)],C(cloth)); P(d,[(x,70),(x+s*58,68),(x+s*66,84),(x,88)],tone(cloth,.72),0); L(d,[(x,16),(x+s*62,22),(x+s*50,52),(x+s*66,84),(x,88)],INK,2.6); E(d,x+s*28-11,40,x+s*28+11,62,C(mark),2)
    for x in (150,w-176):   # a rack with spears behind the stage
        for i in range(4): R(d,x+i*10,T-128+(i%2)*10,x+i*10+3.4,T-26,C('a07a52'),1.4); P(d,[(x+i*10+1.7,T-150+(i%2)*10),(x+i*10+6,T-130+(i%2)*10),(x+i*10-2.6,T-130+(i%2)*10)],C('d4dbe2'),1.6)
        R(d,x-8,T-70,x+42,T-62,C('6a4c36'),2)
    keep('sect','ring_'+name,done(im),(w//2,h-4))
def cave(name,rock,moss,door,glow,rune):
    """a round stone door in a rock"""
    w,h=560,460; r=np.random.default_rng(len(name)+3); im,d=canvas(w,h); G=h-4; T=[(6,G),(20,G-130),(70,G-236),(96,G-330),(170,G-372),(236,G-440),(320,G-428),(392,G-366),(454,G-330),(486,G-214),(540,G-120),(554,G)]
    P(d,T,C(rock),3.4); P(d,[T[6],T[7],T[8],T[9],T[10],T[11],(452,G),(438,G-150),(410,G-268)],tone(rock,.72),0); P(d,[T[2],T[3],T[4],T[5],(210,G-360),(130,G-300),(96,G-190)],tone(rock,1.16),0)
    for p in (((96,G-330),(130,G-300),(96,G-190),(108,G-120)),((236,G-440),(210,G-360),(130,G-300)),((392,G-366),(410,G-268),(438,G-150),(452,G)),((410,G-268),(470,G-230))): L(d,p,tone(rock,.45),2.2)
    if moss:
        for (x,y,a) in ((250,G-432,70),(150,G-366,46),(440,G-326,40),(84,G-238,30)): P(d,[(x-a,y+16)]+[(x-a+2*a*i/9,y-8-10*math.sin(i*1.3)-6*(i%2)) for i in range(10)]+[(x+a,y+18),(x+a*.5,y+34),(x,y+20),(x-a*.5,y+32)],C(moss),2.2)
    cx,cy,q=280,G-150,118
    P(d,[(cx-q-26,G)]+[(cx-(q+26)*math.cos(t),cy-(q+26)*math.sin(t)) for t in np.linspace(0,math.pi,26)]+[(cx+q+26,G)],tone(rock,1.3),3); 
    for t in np.linspace(.2,math.pi-.2,9): L(d,[(cx-q*math.cos(t),cy-q*math.sin(t)),(cx-(q+26)*math.cos(t),cy-(q+26)*math.sin(t))],tone(rock,.5),2)
    P(d,[(cx-q,G)]+[(cx-q*math.cos(t),cy-q*math.sin(t)) for t in np.linspace(0,math.pi,26)]+[(cx+q,G)],C(door),3); L(d,[(cx,cy-q),(cx,G)],INK,3); 
    for rr in (64,48): E(d,cx-rr,cy-rr-4,cx+rr,cy+rr-4,None,0); d.ellipse(((cx-rr)*3,(cy-rr-4)*3,(cx+rr)*3,(cy+rr-4)*3),outline=C(glow),width=13 if rr==64 else 8)
    for i in range(8): t=i/8*math.tau; L(d,[(cx+22*math.cos(t),cy-4+22*math.sin(t)),(cx+44*math.cos(t),cy-4+44*math.sin(t))],C(glow),4)
    for s in (-1,1): R(d,cx+s*(q+48)-14,G-92,cx+s*(q+48)+14,G,tone(rock,1.2),2.4); P(d,[(cx+s*(q+48)-24,G-92),(cx+s*(q+48)+24,G-92),(cx+s*(q+48),G-122)],tone(rock,.8),2.4); R(d,cx+s*(q+48)-8,G-82,cx+s*(q+48)+8,G-58,C(rune),1.8)
    R(d,cx-q-30,G-12,cx+q+30,G,tone(rock,1.35),2.6); keep('sect','cave_'+name,done(im))
def flags():
    for n,cloth,edge,pole,sign in (('flag_sha','9c1c1e','d8a040','1c181e','2a0c10'),('flag_ji','2f62b8','f4f8ff','9fb0c4','f4f8ff'),('flag_xu','6f9a72','e8e0b8','6a5638','f0ead0')):   # a tall standing banner
        w,h=130,460; im,d=canvas(w,h); G=h-4; R(d,18,8,26,G,C(pole),2.4); R(d,14,18,w-12,26,C(pole),2.4); P(d,[(34,26),(w-16,26),(w-18,300),(w-26,G-70),(78,G-104),(36,G-60),(38,300)],C(cloth)); P(d,[(34,26),(50,26),(52,300),(50,G-76),(36,G-60),(38,300)],tone(cloth,.7),0); L(d,[(56,40),(w-26,40),(w-28,300),(w-34,G-92)],C(edge),3); E(d,64,150,98,184,C(edge),2); L(d,[(34,26),(w-16,26),(w-18,300),(w-26,G-70),(78,G-104),(36,G-60),(38,300),(34,26)],INK,3); R(d,8,G-16,36,G,C(pole),2.4); keep('sect',n,done(im),(22,h-4))
def flame(d,cx,b,q,u,cols):
    def tongue(x,h,w,lean,c,o):
        T=np.linspace(0,1,22); wd=w*1.55*(1-T)**.85*(T+.1)**.4; mid=x+lean*T+np.sin(T*5.2)*w*.2*T; P(d,[(m-v,b-h*t) for m,v,t in zip(mid,wd,T)]+[(m+v,b-h*t) for m,v,t in zip(mid[::-1],wd[::-1],T[::-1])],c,2 if o else 0)
    for k,c in zip((1,.68,.38),cols):
        for x,h,w,l in((-.55,.58,.5,-.35),(.6,.66,.48,.3),(0,1,.8,.1)): tongue(cx+x*u*k**.4,q*h*k,u*w*k,l*u,C(c),k==1)
        if k==1:
            for x,h,w,l in((-.55,.58,.5,-.35),(.6,.66,.48,.3),(0,1,.8,.1)): tongue(cx+x*u,q*h*.97,u*w*.94,l*u,C(c),False)
FIRE=('e25424','f8a034','ffe896'); BLUE=('3a7ae0','7cc4f8','e8fbff'); BLOOD=('a81820','e84030','ffb070')
def small():
    for n,cols,iron in (('fire',FIRE,'544a4e'),('fire_blue',BLUE,'9fb0c4'),('fire_blood',BLOOD,'221c24')):
        w,h=110,230; im,d=canvas(w,h); G=h-4
        for a in (-26,0,26): P(d,[(52+a*.3,130),(58+a*.3,130),(58+a,G),(51+a,G)],C(iron),2.2)
        flame(d,55,118,110,26,cols); P(d,[(12,106),(98,106),(84,138),(26,138)],C(iron)); L(d,[(20,114),(90,114)],tone(iron,1.7),2); keep('sect',n,done(im))
    w,h=190,470; im,d=canvas(w,h); G=h-6   # an empty cage on a chain
    for y in range(0,196,15): E(d,91,y,99,y+13,(0,0,0,0),0); d.ellipse((90*3,y*3,100*3,(y+14)*3),outline=C('6a6470'),width=8)
    P(d,[(95,186),(30,226),(160,226)],C('3a343e')); R(d,20,226,170,240,C('4a434e')); P(d,[(28,240),(162,240),(162,G-16),(28,G-16)],(20,14,20,120),0)
    for x in range(30,162,18): R(d,x,240,x+6,G-14,C('6e6672'),1.8)
    R(d,20,G-16,170,G,C('4a434e')); keep('sect','cage_hang',done(im),(95,464))
    w,h=230,210; im,d=canvas(w,h); G=h-4; P(d,[(14,18),(w-14,18),(w-14,G-12),(14,G-12)],(18,12,18,130),0)   # a standing cage, its door open
    for x in range(18,w-16,22): 
        if not 96<x<168: R(d,x,18,x+7,G-12,C('6e6672'),2)
    R(d,8,6,w-8,22,C('4a434e')); R(d,8,G-16,w-8,G,C('4a434e')); P(d,[(170,24),(212,38),(212,G+0),(170,G-14)],(34,28,38,255),2.4); [L(d,[(170+q*11,26+q*4),(170+q*11,G-13+q*4)],C('8a828e'),4) for q in range(1,4)]; keep('sect','cage',done(im))
    w,h=90,330; im,d=canvas(w,h); G=h-2; R(d,41,40,49,G,C('b87a3c'),2.4); L(d,[(44,48),(44,G-6)],C('f0b870'),2)   # a lightning rod
    for y,q in ((92,30),(132,22),(168,15)): E(d,45-q,y-7,45+q,y+7,C('d8944a'),2.4); E(d,45-q*.6,y-4,45+q*.6,y+4,C('f8c888'),0)
    E(d,31,20,59,48,C('e8a850')); E(d,36,24,46,34,C('fff0c8'),0); P(d,[(41,22),(45,0),(49,22)],C('e8eef4'),2); keep('sect','rod',done(im),(45,326))
def altar():
    w,h=760,470; im,d=canvas(w,h); G=h-4; S='2c2630'
    for i in range(4):
        q=330-58*i; y=G-54*i; P(d,[(w/2-q-22,y),(w/2+q+22,y),(w/2+q,y-54),(w/2-q,y-54)],tone(S,1+.16*i)); R(d,w/2-q-6,y-62,w/2+q+6,y-50,tone(S,1.7),2.4)
        for x in np.arange(w/2-q+30,w/2+q,64): L(d,[(x,y-44),(x+4,y-4)],tone(S,.6),1.8)
    for i in range(12): y=G-18*i; R(d,w/2-54+i*1.6,y-18,w/2+54-i*1.6,y,tone(S,1.9 if i%2 else 1.6),2)
    y=G-216; P(d,[(w/2-92,y),(w/2+92,y),(w/2+70,y-60),(w/2-70,y-60)],C('3e323c')); R(d,w/2-104,y-78,w/2+104,y-58,C('5c4450')); 
    for x in (-44,0,44): P(d,[(w/2+x,y-52),(w/2+x+13,y-32),(w/2+x,y-12),(w/2+x-13,y-32)],C('e03a30'),2.2)
    flame(d,w/2,y-76,146,46,BLOOD)
    for s in (-1,1): L(d,[(w/2+s*130,y+4),(w/2+s*130,y-84)],INK,13); L(d,[(w/2+s*130,y+4),(w/2+s*130,y-84)],C('4a3c48'),8); flame(d,w/2+s*130,y-82,54,15,BLOOD)
    keep('sect','altar',done(im))
def towers():
    keep('sect','library_ji',tower('ji','ji',[3,3,2],.62,.82))
    t=tower('ji','ji',[2,2,1],.56,.86); o=Image.new('RGBA',(t.width,t.height+190),(0,0,0,0)); rod=Image.open(D+'sect/rod.png').convert('RGBA') if os.path.exists(D+'sect/rod.png') else None; o.alpha_composite(t,(0,190)); r=rod.resize((60,220),Image.LANCZOS); o.alpha_composite(r,(o.width//2-30,0)); o.alpha_composite(t,(0,190)); keep('sect','thunder_ji',o)
    keep('sect','library_sha',tower('sha','sha',[3,2,2],.6,.86)); keep('sect','library_xu',tower('xu','xu',[3,2],.66,.86))
def main():
    gates(); bell(); small(); altar(); flags()
    ring('xu','a3a898','c8ccba','7c8274','6f9a72','f0ead0'); ring('ji','b8c6d6','f2f7fc','8d9fb4','2f62b8','ffffff'); ring('sha','3a333e','554c5a','1e1a22','9c1c1e','1a0c10')
    cave('xu','8f958a','7a9c5c','6a6a58','f0dc96','f8d878'); cave('ji','c4d2e0','8fc0a8','6f8fb8','d8f6ff','a8e4ff'); cave('sha','3e3642',None,'2a1c24','f0502c','ff7038')
    meta(OUT); towers(); meta(OUT)
