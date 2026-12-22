#!/usr/bin/env python3
"""DESIGN/28 d: pictures for the events of Qinghe City, from the same kit as the places (tools/places/pictures.py). No paid art.
An event picture stands upright (680x948): the middle of a wide one is cut out. People stand in front of its lower half.
Usage: python3 tools/places/events.py [name ...] [--out folder]; writes project/art/events/ev_<name>.jpg"""
import sys, os, json, math, numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import pictures as P
from pictures import *
X0,X1=573,1347   # the part of the wide picture that is kept

def cut(p,name,out):
    a=(p.a+p.glow).clip(0,255); im=Image.fromarray(a.astype('uint8')).crop((X0,0,X1,H)).resize((680,948),Image.LANCZOS); im.save('%s/ev_%s.jpg'%(out,name),quality=90,optimize=True)

def city_gate(p):   # the gate of Qinghe City at noon, with the road in front
    p.sky('7fb0c4','e2ecdc'); p.hills(330,170,6,'7fa7a6','cfe0d4',seed=3); p.hills(420,120,7,'5d8f7c','b9d3bd',seed=5); p.mist(430,60,'eef4ea',.7,3)
    ground(p,'qinghe_city',520); p.a[520:]=np.roll(p.a[520:],-163,1); p.house('c_house2',640,556,.62); p.house('c_house',1300,556,.6)
    p.house('c_gate',960,700,1.02); p.put(arch('city/stall_red'),620,760,.9,shadow=80); p.put(arch('city/stall_blue'),1310,760,.9,flip=True,shadow=80)

def blocks(p,x0,x1,y0,y1,h,col,seed,neat=False):   # a wall of big squared stones, flat colours
    r=np.random.default_rng(seed); im=Image.new('RGBA',(W*K,H*K),(0,0,0,0)); d=ImageDraw.Draw(im); y=y0; n=0
    while y<y1:
        x=x0 if neat else x0-r.uniform(0,120)
        while x<x1:
            w=min(r.uniform(120,230),x1-x if neat else 999); k=r.uniform(.86,1.08); d.rectangle((x*K,y*K,(x+w)*K,(y+h)*K),fill=tc(col,k),outline=(22,20,26,255),width=4)
            d.line(((x+6)*K,(y+5)*K,(x+w-8)*K,(y+5)*K),fill=tc(col,k*1.16),width=5); x+=w
        y+=h; n+=1
    p.put(im.resize((W,H),Image.LANCZOS),W/2,H,1,lit=False)

def city_cells(p):   # dry stone, a window as wide as a hand, straw
    blocks(p,480,1450,-20,760,92,'6d6f7a',4); p.layer(lambda d:d.rectangle((480*K,740*K,1450*K,H*K),fill=255),'4c4a50')
    for i in range(7): y=760+i*i*7; p.layer(lambda d:d.line((480*K,y*K,1450*K,y*K),fill=255,width=3),'2c2a30')
    im,d=canvas(200,250); d.rectangle((0,0,600,750),fill=(24,22,28,255)); d.rectangle((36,36,564,714),fill=tc('cfe2ea')); d.polygon([(36,560),(200,470),(360,540),(564,450),(564,714),(36,714)],fill=tc('8fb0b4'))
    for x in (150,300,450): d.rectangle((x-15,36,x+15,714),fill=(40,38,46,255)); d.line((x-8,40,x-8,710),fill=(96,94,106,255),width=6)
    p.put(done(im),1010,390,1.1,lit=False)
    beam=np.zeros((H,W),np.float32); q=Image.new('L',(W,H),0); ImageDraw.Draw(q).polygon([(910,120),(1110,120),(1010,980),(610,980)],fill=255); beam=nd.gaussian_filter(np.asarray(q).astype(np.float32)/255,9)[...,None]*np.linspace(.34,.12,H)[:,None,None]
    p.light((.62,.62,.74)); p.a=p.a*(1-beam)+C('dfeef2')*beam
    r=np.random.default_rng(8)
    def straw(d):
        for _ in range(420): x,y=r.normal(960,210),r.uniform(850,1000); a=r.uniform(-.5,.5); l=r.uniform(30,80); d.line((x*K,y*K,(x+l*math.cos(a))*K,(y+l*math.sin(a)*.5)*K),fill=255,width=5)
    p.layer(straw,'a8905a')
    im,d=canvas(90,260)   # a chain on the wall
    for i in range(6): d.ellipse((90+(i%2)*14,20+i*110,170-(i%2)*14,140+i*110),outline=(20,18,22,255),width=26); d.ellipse((94+(i%2)*14,24+i*110,166-(i%2)*14,136+i*110),outline=(104,102,112,255),width=14)
    p.put(done(im),700,430,1.1,lit=False)

def city_wall_night(p):   # on the wall between the harbour and the river gate
    p.sky('141b38','35487a',620); p.stars(90,330); p.disc(1130,170,58,'fff3cf',150,True); p.hills(420,150,6,'22305a','3a4d80',seed=7); p.hills(500,90,8,'1c2848','33457a',seed=9)
    p.layer(lambda d:d.rectangle((0,505*K,W*K,620*K),fill=255),'2e4274','42598e',505,620)
    def glints(d):
        r=np.random.default_rng(3)
        for _ in range(60): x,y=r.normal(1130,90+0),r.uniform(515,610); d.line((x*K,y*K,(x+r.uniform(14,60))*K,y*K),fill=230,width=4)
    p.layer(glints,'f4e6bc')
    for x,z,f in ((640,.42,0),(1240,.4,1),(930,.34,0)): p.house('c_house2' if f else 'c_house',x,640,z,tint=(.36,.42,.66),flip=bool(f))
    blocks(p,480,1450,700,1090,64,'565d78',6)
    for i in range(8): x=500+i*136; blocks(p,x,x+80,626,700,37,'5e6684',20+i,True); p.a[620:1080,:480]=p.a[620:1080,480:481]; 
    im,d=canvas(150,520); d.rectangle((60,30,96,1560),fill=tc('4a3a34'),outline=INK,width=7); d.rectangle((40,60,400,90),fill=tc('4a3a34'),outline=INK,width=7); d.line((385,90,385,200),fill=INK,width=8); p.put(done(im),700,860,1.1,lit=False)
    p.put(Image.open(A+'pieces/lantern.png'),764,494,.62); p.light((.9,.92,1.02),'ffd890',.5)

def river_road(p):   # reeds on both sides of the salt road, half a day upriver
    p.sky('9fc0c4','f0e6cc'); p.disc(1160,210,46,'fff2c8',160); p.hills(400,150,6,'8fb0a4','d6e0cc',seed=11); p.hills(470,80,8,'6f9a80','c2d4b4',seed=12); p.mist(470,50,'f2f2e2',.7,4)
    p.layer(lambda d:d.rectangle((0,490*K,W*K,640*K),fill=255),'86b0b4','b4d0c8',490,640)
    ground(p,'dirt',600,(46,.9,.95)); many(p,bare,[560,1370],560,1.0,col='4a3a34')
    many(p,reeds,list(range(560,1380,58)),640,.8); many(p,reeds,[560,620,680,740,1190,1260,1330],820,1.5)
    im,d=canvas(900,60); d.line([(i*9,60+70*math.sin(i/300*math.pi)) for i in range(301)],fill=(24,20,22,255),width=26); d.line([(i*9,60+70*math.sin(i/300*math.pi)) for i in range(301)],fill=tc('b89a68'),width=15); p.put(done(im),970,700,.75,lit=False)

def river_wall(p):   # the harbour, with the crane and the pile of stones
    town(p,'qinghe_city','harbour'); q=p.a.copy(); f=1.5; im=Image.fromarray(q.clip(0,255).astype('uint8')).crop((800,60,1320,785)).resize((774,1080),Image.LANCZOS); p.a[:,X0:X1]=rgbof(im)
    p.put(arch('city/crane'),1190,700,1.0,shadow=60); r=np.random.default_rng(5)
    for i,(x,y) in enumerate(((650,720),(760,735),(700,660),(860,748),(610,745))): p.put(rock(190,130,'a7a29a',i+1),x,y,1.0,lit=False)

def _street(p):   # the East Market, looked at from between the stalls
    p.sky('86b6c6','e8e6d2'); p.hills(330,140,6,'86aaa6','d2e0d2',seed=13); p.mist(400,50,'f0f2e6',.7,3)
    ground(p,'qinghe_city',560); p.a[560:]=np.roll(p.a[560:],-163,1); p.house('c_tavern',760,640,.74); p.house('c_store',1290,650,.7)
    p.put(arch('city/stall_red'),700,800,1.35,shadow=120,lit=False); p.put(arch('city/stall_blue'),1250,806,1.35,flip=True,shadow=120,lit=False)

def city_market(p): _street(p); p.light((1.02,1.,.95))

def city_market_night(p):
    _street(p); p.light((.3,.36,.62),'ffc870',.42); p.disc(1180,120,38,'fff3cf',120)

EVENTS={f.__name__:f for f in (city_gate,city_cells,city_wall_night,river_road,river_wall,city_market,city_market_night)}
if __name__=='__main__':
    out=A+'events'; av=sys.argv[1:]
    if '--out' in av: i=av.index('--out'); out=av[i+1]; del av[i:i+2]
    P.ANCH.update(json.load(open(P.PLANS+'anchors.json'))); os.makedirs(out,exist_ok=True)
    for n in av or EVENTS:
        p=Pic(sum(map(ord,n))); EVENTS[n](p); cut(p,n,out); print(n)
