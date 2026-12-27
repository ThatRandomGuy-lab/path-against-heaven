#!/usr/bin/env python3
"""V2 (DESIGN/43): the picture of every place that is not a clickable town, put together from the scene kit; no paid art.
python3 tools/places/wild.py [place ...] writes project/art/backdrops/<place>.jpg (still) and the moving air of each place into
project/data/air.json (leaves, mist, embers: PlaceView layers, shown in front)."""
from PIL import Image, ImageFilter, ImageChops, ImageEnhance
import numpy as np, sys, os, json
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..')); P=R+'/project/art/scene/'; O=R+'/project/art/backdrops/'
W,H=1920,1080
AIR={}
def load(n):
    f=P+n+'.png'; f=f if os.path.exists(f) else P+n+'.jpg'; return Image.open(f).convert('RGBA')
class C:
    def __init__(s,sky,tint=(1,1,1),crop=None):
        im=load(sky); k=max(W/im.width,H/im.height); im=im.resize((int(im.width*k)+1,int(im.height*k)+1),Image.LANCZOS)
        s.im=im.crop((0,0,W,H)).convert('RGB'); s.mul(tint)
    def mul(s,t): s.im=Image.fromarray(np.clip(np.asarray(s.im,np.float32)*np.array(t),0,255).astype(np.uint8))
    def put(s,n,x,foot,h=None,w=None,tint=(1,1,1),add=0,a=1.0,flip=False,haze=None,shade=0.0,fade=0,blur=0,shadow=False,rim=None,rot=0,side=0):
        """x = middle, foot = lower edge"""
        im=load(n)
        if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        if h and w: im=im.resize((int(w),int(h)),Image.LANCZOS)
        elif h: im=im.resize((max(1,int(im.width*h/im.height)),int(h)),Image.LANCZOS)
        elif w: im=im.resize((int(w),max(1,int(im.height*w/im.width))),Image.LANCZOS)
        if rot: im=im.rotate(rot,Image.BICUBIC,expand=True)
        if blur: im=im.filter(ImageFilter.GaussianBlur(blur))
        A=np.asarray(im,np.float32).copy(); c=A[...,:3]*np.array(tint,np.float32)
        if haze: col,k=haze; c=c*(1-k)+np.array(col,np.float32)*k
        yy=np.linspace(0,1,im.height)[:,None]
        if shade: c*= (1-shade*yy)[...,None]
        if rim:   # light edge on one side
            al=A[...,3]; e=np.clip(al-np.roll(al,-5 if rim[1]>0 else 5,axis=1),0,255)/255; c=c+e[...,None]*np.array(rim[0],np.float32)
        al=A[...,3]*a
        if side:
            xx=np.linspace(0,1,im.width); al=al*np.clip(np.minimum(xx,1-xx)/side,0,1)[None,:]
            y2=np.linspace(1,0,im.height); al=al*np.clip(y2/.14,0,1)[:,None]
        if fade: 
            al=al*np.clip(np.linspace(0,im.height/fade,im.height),0,1)[:,None]
        out=np.dstack([np.clip(c,0,255),np.clip(al,0,255)]).astype(np.uint8); im=Image.fromarray(out,'RGBA')
        X,Y=int(x-im.width/2),int(foot-im.height)
        if shadow: s.put('fx_shadow',x+im.width*0.05,foot+im.width*0.08,w=im.width*1.1,h=im.width*0.18,a=0.8)
        if add:
            l=Image.new('RGB',(W,H)); l.paste(im.convert('RGB'),(X,Y),im); s.im=ImageChops.add(s.im,Image.fromarray((np.asarray(l,np.float32)*add).clip(0,255).astype(np.uint8)))
        else: s.im.paste(im,(X,Y),im)
        return s
    def grade(s,sat=1.05,con=1.04,vig=0.35,vc=(10,16,34)):
        s.im=ImageEnhance.Contrast(ImageEnhance.Color(s.im).enhance(sat)).enhance(con)
        y,x=np.mgrid[0:H,0:W]; d=np.hypot((x/W-.5),(y/H-.5)*1.05); k=(np.clip((d-.34)/.4,0,1)**1.4*vig)[...,None]
        s.im=Image.fromarray((np.asarray(s.im,np.float32)*(1-k)+np.array(vc)*k).clip(0,255).astype(np.uint8))
    def save(s,n): s.im.save(O+n+'.jpg',quality=90)

def forest_edge():
    c=C('sky_day',(.8,1,.8))
    c.put('far_forest',960,800,w=1920,h=1010,tint=(1.02,1.02,.9))
    c.put('fx_haze',960,860,w=1920,h=420,a=.28,tint=(.95,1,.75))
    c.put('ground_grass',960,1090,w=2060,h=470,tint=(.72,.82,.70),fade=70)
    c.put('fx_shadow',960,1120,w=2300,h=330,a=.45)
    c.put('obj_tree_pine',1600,850,h=560,shade=.25,shadow=True,tint=(.95,1,.9))
    c.put('obj_rock',420,850,h=130,tint=(.72,.80,.72),shade=.3)
    c.put('obj_herb',1210,835,h=95)
    c.put('fx_rays',760,1000,h=1150,w=1900,add=.42,tint=(1,.93,.62),rot=-14)
    c.put('fx_glow',700,560,w=1300,h=1000,add=.26,tint=(1,.92,.55))
    c.put('obj_tree_broad',90,1130,h=1240,tint=(.50,.60,.55),shade=.45,rim=((90,95,40),1))
    c.put('obj_tree_broad',1880,1160,h=1200,flip=True,tint=(.42,.54,.52),shade=.45,rim=((90,95,40),-1))
    c.put('obj_reeds',420,1130,h=250,tint=(.45,.6,.45)); c.put('obj_reeds',1560,1140,h=230,tint=(.40,.55,.42),flip=True)
    c.grade(1.08,1.06,.42,(6,24,26)); c.save('forest_edge')
def thundercloud_cliffs():
    c=C('sky_storm',(1.15,1.0,1.45))
    c.put('fx_glow',1180,800,w=1900,h=1200,add=.40,tint=(.62,.55,1))
    c.put('far_peaks',1500,900,w=1300,tint=(.58,.54,.92),haze=((92,88,160),.30))
    c.put('far_karst',560,860,w=1500,tint=(.55,.55,.85),haze=((86,84,150),.45),side=.1)
    c.put('fx_lightning',1120,800,h=860,add=1.0,tint=(1,.92,1)); c.put('fx_glow',1120,640,w=800,h=900,add=.55,tint=(.72,.6,1))
    c.put('fx_lightning',640,620,h=640,flip=True,add=.8,tint=(.9,.8,1)); c.put('fx_glow',640,500,w=520,h=620,add=.32,tint=(.7,.6,1))
    c.put('far_clouds',1150,1000,w=1300,h=420,tint=(.62,.58,.92),side=.18); c.put('far_clouds',380,960,w=1200,h=400,tint=(.50,.48,.82),side=.18,flip=True)
    c.put('far_clouds',1700,1010,w=1200,h=440,tint=(.52,.48,.84),side=.18,flip=True)
    c.put('obj_crag',1700,1040,h=760,tint=(.50,.50,.80),shade=.25,flip=True,rim=((90,90,160),1))
    c.put('ground_cliff',560,1150,w=1560,tint=(1.3,1.25,1.5),rim=((70,70,120),-1))
    c.put('obj_tree_pine',330,960,h=760,tint=(.62,.68,.95),shade=.2,rim=((90,90,160),-1))
    c.put('obj_pillar_broken',800,900,h=230,tint=(.66,.66,.98),shadow=True); c.put('obj_crystal',1010,960,h=100,tint=(.9,.95,1.2)); c.put('fx_glow',1010,1020,w=300,h=250,add=.5,tint=(.4,.6,1))
    c.put('far_clouds',1500,1230,w=1300,h=420,tint=(.46,.43,.78),side=.18); c.put('far_clouds',250,1260,w=1100,h=340,tint=(.40,.38,.70),side=.18,flip=True)
    c.put('fx_mist',960,1080,w=2100,h=420,a=.45,tint=(.8,.8,1.1))
    c.grade(1.10,1.12,.42,(8,6,30)); c.save('thundercloud_cliffs')
def xuanji_sect():
    c=C('sky_dawn',(1.06,1.0,.98))
    c.put('fx_glow',1100,900,w=1900,h=1300,add=.34,tint=(1,.82,.55))
    c.put('far_peaks',420,800,w=1350,haze=((214,196,214),.42)); c.put('far_peaks',1600,790,w=1250,flip=True,haze=((222,200,210),.5))
    c.put('far_clouds',250,830,w=1100,h=420,side=.15,haze=((255,226,214),.35)); c.put('far_clouds',1720,820,w=1100,h=420,side=.15,flip=True,haze=((255,226,214),.35))
    c.put('obj_isle',1560,560,h=1) if 0 else None
    c.put('obj_palace',960,740,h=690,tint=(1.06,1.0,.95),haze=((255,224,196),.10))
    c.put('obj_hall',360,800,w=430,tint=(.95,.95,1.0),haze=((236,206,206),.26)); c.put('obj_hall',1580,800,w=430,flip=True,tint=(.95,.95,1.0),haze=((236,206,206),.26))
    c.put('obj_tree_gold',660,830,h=230); c.put('obj_tree_gold',1290,825,h=220,flip=True)
    c.put('far_clouds',560,930,w=1300,h=360,haze=((255,232,222),.3),side=.15); c.put('far_clouds',1430,940,w=1300,h=360,flip=True,haze=((255,232,222),.3),side=.15)
    c.put('ground_stone',960,1130,w=2200,h=330,tint=(1.02,.95,.92),fade=20)
    c.put('obj_rail',340,915,w=820,tint=(1,.94,.92)); c.put('obj_rail',1580,915,w=820,tint=(1,.94,.92),flip=True)
    c.put('obj_gate_stone',960,1010,h=470,tint=(1.0,.94,.92),shadow=True)
    c.put('obj_statue_xuanji',560,1010,h=360,shadow=True); c.put('obj_statue_xuanji',1360,1010,h=360,flip=True,shadow=True)
    c.put('obj_tree_gold',110,1060,h=620,shade=.25,tint=(.95,.88,.85)); c.put('obj_tree_gold',1830,1070,h=640,flip=True,shade=.25,tint=(.92,.85,.84))
    c.put('fx_rays',1000,1050,h=1200,w=1900,add=.26,tint=(1,.86,.6),rot=10)
    c.put('fx_mist',960,960,w=2200,h=300,a=.45,tint=(1.1,1.0,.96))
    c.grade(1.05,1.05,.30,(40,20,46)); c.save('xuanji_sect')

def air(place,*l): AIR[place]=list(l)
def leaves(tint=(1,1,1),a=.9): return {"p":"fx_leaves","at":[960,1080],"s":[2.4,1.3],"a":a,"move":"fall","grade":{"tint":list(tint)}}
def mist(y=780,tint=(1,1,1),a=.4,s=1.8): return {"p":"fx_mist","at":[960,y],"s":s,"a":a,"move":"drift","grade":{"tint":list(tint)}}
def embers(tint=(1,1,1),a=.9): return {"p":"fx_embers","at":[960,1080],"s":[2.4,1.1],"a":a,"add":True,"move":"rise","grade":{"tint":list(tint)}}
def glow(x,y,s,tint,a=.5,move="flicker"): return {"p":"fx_glow","at":[x,y],"s":s,"a":a,"add":True,"move":move,"grade":{"tint":list(tint)}}
def snow(a=.8): return {"p":"fx_snow","at":[960,1080],"s":[2.2,1.12],"a":a,"move":"fall"}
def rays(a=.25,tint=(1,.92,.7),x=900): return {"p":"fx_rays","at":[x,1000],"s":[2.0,1.2],"a":a,"add":True,"move":"pulse","grade":{"tint":list(tint)}}
def foreground(part, at, scale, alpha, tint, amount, speed, flip=False):
    layer = {"p": part, "at": at, "s": scale, "a": alpha, "air": True, "move": "sway",
             "amount": amount, "speed": speed, "grade": {"tint": tint}}
    if flip:
        layer["flip"] = True
    return layer
def frame(c,l,r,tint,rim=(90,95,40),hl=1200,hr=1180):   # two dark trees that frame the view
    c.put(l,70,1140,h=hl,tint=tint,shade=.45,rim=(rim,1)); c.put(r,1880,1160,h=hr,flip=True,tint=tint,shade=.45,rim=(rim,-1))
def qinghe_outskirts():
    c=C('sky_day',(1.02,1.0,.98)); c.put('far_karst',900,660,w=2100,haze=((200,220,240),.55)); c.put('far_hills',960,860,w=2100,h=520,tint=(1,1,.95),haze=((200,225,215),.18))
    c.put('fx_haze',960,800,w=1920,h=260,a=.4); c.put('ground_field',960,1240,w=1960,h=800,fade=90,tint=(.98,.98,.92))
    c.put('obj_hut',330,800,w=430,shadow=True); c.put('obj_house',1500,790,w=400,flip=True,shadow=True); c.put('obj_stakes',760,800,w=260,tint=(.85,.8,.75)); c.put('obj_cart',1200,850,w=260,shadow=True)
    c.put('obj_willow_green',1840,1080,h=1240,shade=.3); c.put('obj_tree_broad',60,1090,h=980,shade=.4,tint=(.7,.8,.7),rim=((90,95,40),1)); c.put('fx_glow',1250,560,w=1500,h=1000,add=.2,tint=(1,.9,.6)); c.grade(1.05,1.05,.32,(16,30,20)); c.save('qinghe_outskirts')
    air('qinghe_outskirts',rays(.2),mist(760,(1,1,.95),.3),leaves((1,.95,.5)))
def iron_tusk_hills():
    c=C('sky_gold',(1.0,.95,.95)); c.put('far_mountain',1420,760,w=1300,haze=((235,190,130),.35)); c.put('far_peaks',420,740,w=1200,tint=(1.0,.82,.68),haze=((235,190,130),.5))
    c.put('far_hills',960,900,w=2100,h=460,tint=(1.5,.92,.55),haze=((230,180,110),.2)); c.put('fx_haze',960,840,w=1920,h=280,a=.35,tint=(1,.85,.6)); c.put('ground_grass',960,1120,w=2060,h=470,tint=(1.55,.92,.62),fade=80)
    c.put('obj_crag',330,900,h=520,shadow=True,tint=(1.05,.95,.85)); c.put('obj_tree_gold',640,850,h=330,shadow=True); c.put('obj_tree_larch',1330,840,h=360,shadow=True); c.put('obj_tree_maple',1560,900,h=420,shadow=True); c.put('obj_rock',1130,930,h=130,tint=(1,.92,.8)); c.put('obj_bones',760,980,w=230,shadow=True)
    frame(c,'obj_tree_gold','obj_tree_maple',(.62,.5,.46),(120,80,30),1080,980); c.grade(1.05,1.06,.36,(50,20,10)); c.save('iron_tusk_hills')
    air('iron_tusk_hills',rays(.25,(1,.8,.5)),mist(840,(1,.9,.7),.3),leaves((1,.7,.35)))
def spirit_spring():
    c=C('sky_dawn',(.8,.98,1.05)); c.put('far_karst',960,700,w=2000,haze=((190,226,232),.35)); c.put('far_forest',960,830,w=1960,h=560,tint=(.75,1.05,1.05),haze=((170,226,220),.25),fade=160)
    c.put('fx_fall',960,800,w=170,h=620,a=.85); c.put('obj_crag',760,820,h=640,tint=(.8,.95,1)); c.put('obj_crag',1170,830,h=680,flip=True,tint=(.75,.92,1)); c.put('fx_mist',960,860,w=1100,h=260,a=.9)
    c.put('ground_water',960,1150,w=2100,h=360,fade=50,tint=(.8,1.02,1.0)); c.put('ground_grass',160,1240,w=900,h=420,side=.3,tint=(.6,.85,.75)); c.put('ground_grass',1760,1240,w=900,h=420,side=.3,flip=True,tint=(.6,.85,.75))
    c.put('obj_lotus',760,990,w=150); c.put('obj_lotus',1110,1040,w=190,flip=True); c.put('obj_lotus',930,935,w=90); c.put('obj_herb',330,970,h=200); c.put('obj_crystal',1520,980,h=150); c.put('obj_plum_white',1660,1010,h=560,flip=True,shade=.2)
    c.put('fx_glow',960,1080,w=1500,h=700,add=.42,tint=(.45,.95,1)); frame(c,'obj_tree_broad','obj_tree_pine',(.42,.58,.6),(60,110,110)); c.grade(1.08,1.05,.4,(4,26,36)); c.save('spirit_spring')
    air('spirit_spring',glow(960,1060,3.0,(.4,.9,1),.35,"pulse"),mist(900,(.85,1,1),.6),{"p":"fx_stars","at":[960,1060],"s":1.6,"a":.6,"add":True,"move":"twinkle","grade":{"tint":[.6,1,1]}},leaves((1.6,1.0,1.2),.7))
    AIR['spirit_spring'] += [
        foreground("obj_lotus", [240, 1025], 1.15, .75, [.70, .96, .91], .30, .45),
        foreground("obj_lotus", [1690, 1080], 1.38, .85, [.67, .90, .78], .35, .56, flip=True),
    ]
def deep_forest():
    c=C('sky_night',(.8,1,1)); c.put('far_forest',960,860,w=2000,h=1060,tint=(.34,.52,.58)); c.put('fx_haze',960,840,w=1920,h=420,a=.24,tint=(.4,.8,.8)); c.put('ground_grass',960,1120,w=2100,h=460,tint=(.34,.50,.50),fade=80)
    c.put('obj_burrow',1330,900,w=430,tint=(.9,1,.95)); c.put('fx_glow',1330,1000,w=800,h=640,add=.4,tint=(.3,1,.6)); c.put('obj_trunk',640,900,h=900,tint=(.8,.95,1)); c.put('obj_trunk',820,840,h=820,tint=(.7,.9,1)); c.put('obj_trunk',1600,880,h=900,tint=(.7,.9,1))
    c.put('obj_bones',560,980,w=260,tint=(.72,.82,.86),shadow=True); c.put('obj_herb',960,900,h=130); c.put('fx_glow',960,940,w=360,h=300,add=.4,tint=(.3,1,1)); frame(c,'obj_tree_broad','obj_tree_broad',(.26,.36,.4),(30,80,80),1300,1280); c.grade(1.05,1.08,.5,(2,12,20)); c.save('deep_forest')
    air('deep_forest',glow(1330,960,1.4,(.3,1,.5),.4,"pulse"),mist(860,(.6,.95,.95),.45),{"p":"fx_stars","at":[960,1000],"s":1.6,"a":.7,"add":True,"move":"twinkle","grade":{"tint":[.7,1,.5]}})
def beast_garden():
    c=C('sky_day',(1,1,1.02)); c.put('far_karst',900,700,w=2100,haze=((214,228,240),.4)); c.put('far_forest',960,860,w=1960,h=420,tint=(1,1.05,.95),fade=140,haze=((210,235,220),.2)); c.put('ground_grass',960,1120,w=2100,h=440,fade=70,tint=(.95,1,.95))
    c.put('obj_gate_stone',960,900,h=440,shadow=True); c.put('obj_rail',480,890,w=640); c.put('obj_rail',1440,890,w=640,flip=True); c.put('obj_tree_plum',330,900,w=460); c.put('obj_plum_white',1560,900,h=430); c.put('obj_cage',1240,1000,h=210,shadow=True); c.put('obj_stele',700,960,h=250,shadow=True); c.put('obj_crystal',560,1010,h=110); c.put('obj_herb',1420,1010,h=130)
    c.put('fx_glow',960,620,w=1600,h=1000,add=.22,tint=(1,.92,.7)); frame(c,'obj_plum_white','obj_tree_pine',(.62,.6,.66),(110,80,90),1000,1100); c.grade(1.05,1.04,.3,(20,30,30)); c.save('beast_garden')
    air('beast_garden',rays(.2),mist(880,(1,1,1),.3),leaves((1.8,1.1,1.3)))
def cloudmist_town():
    c=C('sky_dawn',(1,1,1.02)); c.put('far_karst',960,640,w=2000,haze=((226,224,236),.4)); c.put('far_clouds',300,720,w=1100,h=380,side=.15); c.put('far_clouds',1600,740,w=1200,h=400,side=.15,flip=True)
    c.put('obj_palace',960,690,h=430,haze=((230,222,232),.3)); c.put('obj_hall',420,850,w=640,shadow=True); c.put('obj_hall',1510,850,w=640,flip=True,shadow=True); c.put('obj_pavilion',960,830,w=330,shadow=True); c.put('ground_stone',960,1130,w=2200,h=330,fade=20,tint=(1,.98,1))
    c.put('obj_stall',640,930,w=300,shadow=True); c.put('obj_stall',1290,935,w=300,flip=True,shadow=True); c.put('obj_lamp_stone',830,960,h=190,shadow=True); c.put('obj_lamp_stone',1090,960,h=190,shadow=True); c.put('obj_tree_pine',110,1080,h=880,shade=.3,tint=(.8,.85,.9)); c.put('obj_plum_white',1800,1080,h=720,flip=True,shade=.25); c.put('fx_glow',960,760,w=1700,h=900,add=.24,tint=(1,.8,.6)); c.grade(1.04,1.04,.28,(40,24,44)); c.save('cloudmist_town')
    air('cloudmist_town',glow(830,860,.6,(1,.7,.35)),glow(1090,860,.6,(1,.7,.35)),mist(700,(1,1,1),.6),mist(1000,(1,1,1),.35),leaves((1.7,1.1,1.3),.7))
def rockfall_ravine():
    c=C('sky_snow',(.86,.9,.96)); c.put('far_peaks',960,760,w=1500,tint=(.8,.8,.86),haze=((190,196,206),.45)); c.put('fx_haze',960,820,w=1920,h=380,a=.5,tint=(.85,.88,.94))
    for x,h,f in ((250,980,0),(560,760,1),(1420,800,0),(1700,1040,1)): c.put('obj_crag',x,900,h=h,flip=bool(f),tint=(.74,.74,.8),shade=.2,rim=((60,60,70),1 if x<900 else -1))
    c.put('ground_stone',960,1140,w=2300,h=380,fade=60,tint=(.72,.72,.76)); c.put('obj_rock',620,960,h=230,tint=(.8,.8,.86),shadow=True); c.put('obj_rock',1320,980,h=270,flip=True,tint=(.76,.76,.82),shadow=True); c.put('obj_rock',960,890,h=120,tint=(.8,.8,.86)); c.put('obj_wreck',980,1010,w=330,shadow=True); c.put('obj_bones',760,1040,w=180,shadow=True); c.put('obj_tree_bare',1560,960,h=380,shadow=True)
    c.put('obj_cliff_side',60,1100,h=1200,tint=(.42,.42,.5)); c.put('obj_cliff_side',1870,1100,h=1200,flip=True,tint=(.38,.38,.46)); c.grade(.95,1.1,.42,(14,16,26)); c.save('rockfall_ravine')
    air('rockfall_ravine',mist(840,(.9,.93,1),.5),mist(1020,(.9,.93,1),.3),leaves((.9,.85,.8),.5))
def hermits_peak():
    c=C('sky_snow',(.95,1.02,1.1)); c.put('far_peaks',420,840,w=1500,haze=((210,226,244),.3)); c.put('far_peaks',1560,860,w=1500,flip=True,haze=((210,226,244),.2)); c.put('far_clouds',960,930,w=1900,h=420,side=.12)
    c.put('ground_snow',960,1160,w=2200,h=420,fade=60); c.put('obj_hut',1240,890,w=480,shadow=True,tint=(.94,.97,1.05)); c.put('obj_goboard',860,960,w=170,shadow=True); c.put('obj_tree_pine',480,960,h=700,tint=(.8,.92,1.02),shadow=True,rim=((90,110,130),-1)); c.put('obj_plum_white',1610,960,h=440,shadow=True); c.put('obj_rock',240,980,h=200,tint=(.9,.97,1.08)); c.put('obj_lamp_stone',1010,950,h=180,shadow=True)
    c.put('obj_slope_snow',160,1120,w=900,tint=(.8,.88,1)); c.put('fx_glow',1240,880,w=700,h=500,add=.3,tint=(1,.7,.35)); c.grade(1.02,1.05,.32,(16,28,56)); c.save('hermits_peak')
    air('hermits_peak',glow(1010,860,.6,(1,.7,.35)),mist(900,(1,1,1),.6),snow())
def xuesha_sect():
    c=C('sky_blood',(1.1,1,1)); c.put('fx_glow',960,760,w=2000,h=1300,add=.3,tint=(1,.25,.15)); c.put('far_mountain',400,780,w=1300,tint=(.55,.3,.34)); c.put('far_mountain',1540,790,w=1300,flip=True,tint=(.5,.26,.3)); c.put('obj_fort',960,800,h=640,tint=(1.05,.9,.9)); c.put('obj_ruin',420,860,w=640,tint=(.9,.7,.7)); c.put('obj_ruin',1500,860,w=640,flip=True,tint=(.9,.7,.7))
    c.put('ground_cave',960,1140,w=2300,h=380,fade=40,tint=(1.1,.62,.62)); c.put('obj_stairs',960,1000,w=560,tint=(1.2,.8,.8)); c.put('obj_statue_xuanji',1,1,h=2) if 0 else None
    for x in (560,1360): c.put('obj_basin',x,1000,w=230,shadow=True); c.put('fx_flame',x,900,h=190); c.put('fx_glow',x,1000,w=600,h=500,add=.45,tint=(1,.4,.15))
    c.put('obj_banner',330,980,h=620,tint=(.8,.8,.8)); c.put('obj_banner',1590,980,h=620,tint=(.8,.8,.8)); c.put('obj_tree_bare',90,1100,h=900,tint=(.5,.3,.34)); c.put('obj_tree_bare',1840,1100,h=940,flip=True,tint=(.5,.3,.34)); c.grade(1.05,1.12,.46,(20,0,6)); c.save('xuesha_sect')
    air('xuesha_sect',glow(560,1000,1.0,(1,.4,.15)),glow(1360,1000,1.0,(1,.4,.15)),mist(960,(.9,.4,.4),.35),embers())
def blood_pens():
    c=C('sky_blood',(1,1,1)); c.put('far_mountain',1300,780,w=1500,tint=(.42,.24,.28)); c.put('fx_haze',960,840,w=1920,h=360,a=.3,tint=(.8,.25,.2)); c.put('ground_mud',960,1130,w=2200,h=470,fade=60,tint=(1.15,1,1))
    for x,h,f in ((360,420,0),(1010,360,1),(1560,430,0)): c.put('obj_cage',x,900,h=h,flip=bool(f),tint=(.72,.56,.54),shadow=True)
    c.put('obj_stakes',690,960,w=420,tint=(.6,.45,.42)); c.put('obj_stakes',1290,960,w=360,tint=(.6,.45,.42),flip=True); c.put('obj_bones',760,1030,w=280,tint=(1,.86,.82),shadow=True); c.put('obj_basin',1180,1050,w=240,shadow=True); c.put('fx_flame',1180,960,h=170); c.put('fx_glow',1180,1060,w=800,h=600,add=.4,tint=(1,.4,.16)); c.put('obj_crag_red',120,1060,h=620,tint=(.55,.4,.42)); c.put('obj_tree_bare',1810,1090,h=900,tint=(.42,.26,.3)); c.grade(1.05,1.12,.48,(18,0,6)); c.save('blood_pens')
    air('blood_pens',glow(1180,1050,1.3,(1,.4,.15)),mist(940,(.8,.35,.35),.4),embers())
def puppet_village():
    c=C('sky_night',(1,1,1.05)); c.put('obj_boat_small',1,1,h=2) if 0 else None; c.put('fx_moon',1460,330,h=230,tint=(1,.96,.9)); c.put('fx_glow',1460,560,w=900,h=800,add=.35,tint=(.7,.75,1)); c.put('far_forest',960,820,w=2000,h=640,tint=(.26,.32,.46),fade=160); c.put('fx_haze',960,820,w=1920,h=340,a=.28,tint=(.6,.68,.95)); c.put('ground_earth',960,1130,w=2100,h=440,fade=60,tint=(.42,.42,.58))
    c.put('obj_house',430,860,w=520,tint=(.62,.64,.82),shadow=True); c.put('obj_hut',1470,870,w=540,tint=(.6,.6,.78),flip=True,shadow=True); c.put('obj_well',960,860,h=170,tint=(.6,.62,.8),shadow=True)
    for x,h,f in ((760,400,0),(1120,360,1),(1700,470,1),(210,440,0)): c.put('obj_puppet',x,960 if x!=1700 else 1030,h=h,flip=bool(f),tint=(.82,.72,.84),shadow=True)
    c.put('obj_tree_bare',60,1110,h=1050,tint=(.3,.3,.46)); c.put('obj_tree_bare',1870,1120,h=1080,flip=True,tint=(.3,.3,.46)); c.grade(1.0,1.08,.46,(6,6,22)); c.save('puppet_village')
    air('puppet_village',glow(430,880,.9,(1,.6,.25),.35),glow(1470,890,.9,(1,.6,.25),.35),mist(920,(.7,.78,1),.6),mist(1050,(.7,.78,1),.4))
def mistvenom_marsh():
    c=C('sky_storm',(.8,1.05,.85)); c.put('far_forest',960,800,w=2000,h=640,tint=(.38,.52,.42),fade=160,haze=((90,120,96),.35)); c.put('fx_haze',960,840,w=1920,h=420,a=.42,tint=(.62,.86,.6)); c.put('ground_marsh',960,1180,w=2200,h=600,fade=90,tint=(.72,.95,.72)); c.put('obj_bridge',960,1100,w=620,tint=(.55,.62,.55))
    c.put('obj_tree_bare',420,880,h=560,tint=(.6,.75,.65)); c.put('obj_tree_bare',1490,890,h=600,flip=True,tint=(.6,.75,.65)); c.put('obj_reeds',660,950,h=260,tint=(.6,.7,.55)); c.put('obj_reeds',1270,960,h=280,flip=True,tint=(.6,.7,.55)); c.put('obj_bones',400,1000,w=260,tint=(.78,.88,.72),shadow=True); c.put('obj_wreck',1560,1010,w=300,tint=(.7,.8,.7)); c.put('obj_lotus',1240,1050,w=120,tint=(.9,1,.8)); c.put('fx_glow',960,980,w=1300,h=700,add=.22,tint=(.4,1,.4))
    c.put('obj_tree_bare',60,1130,h=1150,tint=(.24,.32,.28)); c.put('obj_reeds',250,1130,h=420,tint=(.28,.38,.3)); c.put('obj_reeds',1740,1140,h=460,flip=True,tint=(.26,.36,.3)); c.grade(1.0,1.08,.46,(4,16,10)); c.save('mistvenom_marsh')
    air('mistvenom_marsh',mist(820,(.7,1,.65),.7),mist(960,(.7,1,.65),.6),mist(1080,(.6,.95,.6),.5),{"p":"fx_stars","at":[960,1040],"s":1.6,"a":.6,"add":True,"move":"twinkle","grade":{"tint":[.6,1,.4]}})
def ancient_shrine():
    c=C('sky_dusk',(.82,.78,1)); c.put('far_karst',960,700,w=2000,tint=(.7,.6,.85),haze=((150,110,170),.35)); c.put('far_forest',960,850,w=1960,h=520,tint=(.45,.5,.62),fade=150); c.put('ground_stone',960,1140,w=2200,h=390,fade=60,tint=(.72,.7,.86)); c.put('obj_shrine',960,880,h=520,tint=(.86,.82,.98),shadow=True); c.put('obj_stele',610,930,h=370,tint=(.8,.8,.95),shadow=True); c.put('obj_stele',1310,930,h=370,flip=True,tint=(.8,.8,.95),shadow=True)
    c.put('obj_pillar_broken',400,960,h=420,tint=(.72,.72,.9),shadow=True); c.put('obj_pillar_broken',1530,970,h=360,flip=True,tint=(.72,.72,.9),shadow=True); c.put('obj_censer',960,1000,h=170,shadow=True); c.put('fx_rune',960,1150,w=900,h=250,add=.5,tint=(.5,.75,1)); c.put('fx_glow',960,1080,w=1100,h=700,add=.3,tint=(.45,.65,1)); frame(c,'obj_tree_pine','obj_tree_maple',(.4,.36,.52),(80,60,110)); c.grade(1.04,1.08,.42,(14,6,34)); c.save('ancient_shrine')
    air('ancient_shrine',{"p":"fx_rune","at":[960,1150],"s":[1.0,.28],"a":.4,"add":True,"move":"pulse","grade":{"tint":[.5,.75,1]}},mist(920,(.85,.8,1),.45),leaves((1.2,.6,.5),.8))
def fallen_abode():
    c=C('wall_cave',(.8,.85,1.15)); c.put('fx_glow',960,760,w=1500,h=1100,add=.42,tint=(.4,.65,1)); c.put('obj_gate_ice',960,850,h=600); c.put('fx_beam',760,1000,w=620,h=1050,add=.3,tint=(.7,.85,1)); c.put('ground_cave',960,1140,w=2300,h=380,fade=60,tint=(.95,1.05,1.35))
    for x,h,f in ((520,330,0),(1380,300,1),(1640,430,0),(270,420,1)): c.put('obj_crystal',x,930,h=h,flip=bool(f)); c.put('fx_glow',x,980,w=h*2,h=h*1.7,add=.32,tint=(.3,.6,1))
    c.put('obj_sword',760,980,h=240,shadow=True); c.put('obj_bones',1190,1010,w=230,tint=(.85,.92,1.08),shadow=True); c.put('obj_cliff_side',50,1100,h=1200,tint=(.25,.28,.45)); c.put('obj_cliff_side',1880,1100,h=1200,flip=True,tint=(.25,.28,.45)); c.grade(1.05,1.1,.46,(2,6,28)); c.save('fallen_abode')
    air('fallen_abode',glow(960,860,2.2,(.35,.6,1),.4,"pulse"),mist(980,(.75,.88,1),.5),{"p":"fx_stars","at":[960,980],"s":1.6,"a":.8,"add":True,"move":"twinkle","grade":{"tint":[.6,.85,1]}})
def blood_altar():
    c=C('wall_cave',(1.05,.6,.62)); c.put('fx_glow',960,800,w=1700,h=1200,add=.42,tint=(1,.2,.12)); c.put('ground_mud',960,1130,w=2200,h=430,fade=50,tint=(1.1,1,1)); c.put('obj_stairs',960,960,w=760,tint=(1,.6,.6)); c.put('obj_altar',960,820,h=420,tint=(1,.68,.68)); c.put('fx_rune',960,600,h=430,add=.7,tint=(1,.25,.2))
    for x in (480,1440): c.put('obj_basin',x,960,w=300,shadow=True); c.put('fx_flame',x,850,h=260); c.put('fx_glow',x,980,w=760,h=640,add=.42,tint=(1,.4,.15))
    c.put('obj_bones',700,1030,w=260,tint=(1,.86,.82),shadow=True); c.put('obj_pillar_broken',210,1000,h=760,tint=(.6,.4,.42)); c.put('obj_pillar_broken',1720,1000,h=760,flip=True,tint=(.6,.4,.42)); c.grade(1.05,1.12,.5,(16,0,4)); c.save('blood_altar')
    air('blood_altar',glow(480,960,1.2,(1,.4,.15)),glow(1440,960,1.2,(1,.4,.15)),{"p":"fx_rune","at":[960,600],"s":.48,"a":.5,"add":True,"move":"pulse","grade":{"tint":[1,.25,.2]}},mist(1000,(.9,.35,.35),.4),embers())
def wanbao_city():
    c=C('sky_dusk',(1,.95,1)); c.put('fx_glow',960,640,w=2000,h=1100,add=.24,tint=(1,.62,.3)); c.put('far_mountain',300,640,w=1000,tint=(.8,.6,.7),haze=((210,140,140),.35)); c.put('obj_palace',960,680,h=560,tint=(1,.9,.88),haze=((230,150,120),.15)); c.put('obj_hall',360,800,w=760,tint=(1,.88,.86)); c.put('obj_hall',1560,800,w=760,flip=True,tint=(1,.88,.86)); c.put('ground_water',960,1150,w=2100,h=480,fade=40,tint=(1.05,.68,.66)); c.put('fx_mist',960,820,w=1500,h=230,a=.8,tint=(.9,.55,.6)); c.put('ground_wood',960,1190,w=900,h=330,tint=(.8,.7,.7))
    c.put('obj_junk_red',420,1000,h=430,tint=(.95,.88,.88)); c.put('obj_junk_cream',1500,1010,h=440,flip=True,tint=(.95,.88,.88)); c.put('obj_boat',1130,900,w=260,tint=(.9,.8,.8)); c.put('obj_lamp_stone',640,1070,h=230); c.put('obj_lamp_stone',1280,1070,h=230)
    for x in (640,1280): c.put('fx_glow',x,1050,w=460,h=460,add=.5,tint=(1,.6,.25))
    c.grade(1.05,1.05,.36,(36,8,30)); c.save('wanbao_city'); air('wanbao_city',glow(640,960,.8,(1,.6,.25)),glow(1280,960,.8,(1,.6,.25)),glow(960,620,1.4,(1,.6,.3),.25),mist(820,(1,.8,.75),.35),embers((1,.8,.5),.6))
def willow_woods():
    c=C('sky_day',(.95,1.02,.95)); c.put('far_forest',960,800,w=1960,h=820,tint=(1,1.05,.85)); c.put('fx_haze',960,820,w=1920,h=360,a=.35,tint=(1,1,.8)); c.put('ground_grass',960,1120,w=2080,h=480,fade=80,tint=(.95,1,.85)); c.put('obj_willow_green',420,960,h=1100); c.put('obj_willow_green',1480,930,h=1060,flip=True); c.put('obj_rock',1180,900,h=130); c.put('obj_reeds',760,930,h=210); c.put('obj_log',1330,980,w=230,shadow=True); frame(c,'obj_willow_green','obj_tree_broad',(.42,.55,.4),(90,110,40),1300,1200); c.grade(1.05,1.05,.36,(10,28,14)); c.save('willow_woods')
    air('willow_woods',rays(.25),mist(840,(1,1,.9),.35),leaves((1,1,.5)))
    AIR['willow_woods'] += [
        foreground("obj_reeds", [65, 1120], .37, .92, [.62, .83, .60], .58, .58),
        foreground("obj_reeds", [1840, 1140], .42, .85, [.62, .80, .56], .55, .68, flip=True),
    ]
AIR['forest_edge']=[rays(.2),mist(860,(.95,1,.9),.3),leaves((1,1,.45))]
AIR['thundercloud_cliffs']=[mist(1000,(.75,.7,1),.6),{"p":"fx_lightning","at":[1120,800],"s":.86,"a":.8,"add":True,"move":"flicker","amount":2.0,"grade":{"tint":[1,.92,1]}},mist(1080,(.7,.68,1),.4)]
AIR['thundercloud_cliffs'].append({
    "p": "far_clouds", "at": [1470, 1100], "s": [1.15, .36], "a": .19, "flip": True,
    "move": "drift", "amount": .45, "speed": .54, "grade": {"tint": [.54, .63, .92]},
})
AIR['xuanji_sect']=[rays(.2,(1,.86,.6)),mist(930,(1,.98,1),.45),leaves((1,.8,.3))]
ALL=[qinghe_outskirts,iron_tusk_hills,forest_edge,spirit_spring,deep_forest,xuanji_sect,beast_garden,cloudmist_town,rockfall_ravine,thundercloud_cliffs,hermits_peak,xuesha_sect,blood_pens,puppet_village,mistvenom_marsh,ancient_shrine,fallen_abode,blood_altar,wanbao_city,willow_woods]
if __name__=='__main__':
    want=sys.argv[1:]
    for f in ALL:
        if not want or f.__name__ in want: f(); print(f.__name__,flush=True)
    p=R+'/project/data/air.json'; old=json.load(open(p)) if os.path.exists(p) else {}   # run without names writes every air; parts in parallel keep what is there
    old.update({k:v for k,v in AIR.items() if not want or k in want}); json.dump(old,open(p,'w'),indent=0,sort_keys=True)
