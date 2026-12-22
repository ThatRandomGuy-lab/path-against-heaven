#!/usr/bin/env python3
"""L3.2: a picture of its own for every place, by mix and match (DESIGN/29). No paid art.
A picture = sky + hills + mist + trees + a painted ground in new colours + buildings from the kit + light.
First: OUT=art/raw/plans godot -s res://tests/render_plans.gd  (all buildings as cut-outs).
Usage: python3 tools/places/pictures.py [place ...] [--out folder]; writes project/art/backdrops/<place>.jpg"""
import sys, os, re, json, math, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); A=ROOT+'/project/art/'; PLANS=ROOT+'/art/raw/plans/'
W,H,K=1920,1080,2
INK=(24,20,22,255)
def rgbof(im): return np.asarray(im.convert('RGB')).astype(np.float32)
def hsv(a): return np.asarray(Image.fromarray(a[...,:3].clip(0,255).astype('uint8')).convert('HSV')).astype(int)
def rgb(h): return np.asarray(Image.fromarray(h.clip(0,255).astype('uint8'),'HSV').convert('RGB')).astype(np.float32)
def C(s): return np.array([int(s[i:i+2],16) for i in (0,2,4)],np.float32)
def mixc(a,b,t): return a*(1-t)+b*t
class Pic:
    def __init__(s,seed): s.a=np.zeros((H,W,3),np.float32); s.r=np.random.default_rng(seed); s.glow=np.zeros((H,W,3),np.float32); s.lit=np.zeros((H,W),np.float32)
    # --- far things
    def sky(s,top,low,y=560):
        t=np.clip(np.arange(H)/y,0,1)[:,None,None]**1.1; s.a[:]=C(top)*(1-t)+C(low)*t
    def layer(s,draw,col,mist=None,y0=0,y1=H,shade=None):
        """draw(d) paints a white mask; col at the top fades into mist at y1."""
        im=Image.new('L',(W*K,H*K),0); draw(ImageDraw.Draw(im)); m=np.asarray(im.resize((W,H),Image.BOX)).astype(np.float32)[...,None]/255
        c=np.broadcast_to(C(col),(H,W,3))
        if mist: t=np.clip((np.arange(H)-y0)/(y1-y0),0,1)[:,None,None]; c=c*(1-t)+C(mist)*t
        s.a=s.a*(1-m)+c*m
    def line(s,base,amp,n,sharp,seed):
        r=np.random.default_rng(seed); xs=np.linspace(-80,W+80,n*2+1); ys=[]
        for i,x in enumerate(xs): ys.append(base-(amp*r.uniform(.55,1) if i%2 else amp*r.uniform(0,.3)))
        X=np.arange(-80,W+81,6); Y=np.interp(X,xs,ys); 
        if not sharp: Y=nd.gaussian_filter1d(Y,(xs[1]-xs[0])/6*.42)
        else: Y=nd.gaussian_filter1d(Y,2.2)+np.interp(X,np.arange(-80,W+90,34),r.uniform(-1,1,len(np.arange(-80,W+90,34))))*amp*.045
        return X,Y
    def hills(s,base,amp,n,col,mist,sharp=False,seed=1,to=None,shade=.0):
        X,Y=s.line(base,amp,n,sharp,seed); to=to or base+60
        s.layer(lambda d:d.polygon([(x*K,y*K) for x,y in zip(X,Y)]+[((W+90)*K,H*K),(-90*K,H*K)],fill=255),col,mist,Y.min(),to)
        if shade:   # the side away from the light, in one flat tone
            def dr(d):
                g=np.gradient(Y,X)
                for i in range(1,len(X)-1):
                    if g[i]>.12 and g[i-1]<=.12:
                        j=i
                        while j<len(X)-1 and g[j]>.03: j+=1
                        if (X[j]-X[i])>26:
                            low=max(Y[i:j+1]); p=[(X[k],Y[k]) for k in range(i,j+1)]+[(X[i]+(X[j]-X[i])*.55,low+(low-Y[i])*.25),(X[i]+(X[j]-X[i])*.12,Y[i]+(low-Y[i])*.55)]
                            d.polygon([(x*K,y*K) for x,y in p],fill=int(255*shade))
            dark='%02x%02x%02x'%tuple(int(v) for v in C(col)*.72); s.layer(dr,dark,mist,Y.min(),to)
    def karst(s,xs,base,col,mist,seed=3,green=None):
        """steep stone pillars with flat tops; xs = [(x, width, height)]"""
        r=np.random.default_rng(seed)
        for x,w,h in xs:
            n=9; L=[(x-w*.5*(1-.42*(i/n)**1.5)+r.uniform(-1,1)*w*.05,base-h*i/n) for i in range(n+1)]; Q=[(x+w*.5*(1-.42*(i/n)**1.5)+r.uniform(-1,1)*w*.05,base-h*i/n) for i in range(n+1)]
            top=[(x-w*.2,base-h*1.04),(x-w*.02,base-h*1.09),(x+w*.17,base-h*1.03)]; p=L+top+Q[::-1]
            s.layer(lambda d:d.polygon([(a*K,b*K) for a,b in p],fill=255),col,mist,base-h,base)
            dark='%02x%02x%02x'%tuple(int(v) for v in C(col)*.76); side=[(x+w*.02,base-h*1.09)]+top[2:]+Q[::-1]+[(x+w*.16,base)]+[(x+w*(.06+.1*r.uniform(0,1)),base-h*i/n) for i in range(1,n)]
            s.layer(lambda d:d.polygon([(a*K,b*K) for a,b in side],fill=255),dark,mist,base-h,base)
            if green:
                q=r.uniform(0,6); b=[(x-w*.31+i*w*.62/24,base-h*1.0-w*(.02+.15*math.sin(i/24*math.pi)**.7*(1+.35*math.sin(i*.42+q))+.035*abs(math.sin(i*1.05+q)))) for i in range(25)]; b+=[(x+w*.31-i*w*.62/24,base-h*1.0+w*(.05+.2*abs(math.sin(i*.55+q)))*math.sin(i/24*math.pi)**.35) for i in range(25)]
                s.layer(lambda d:d.polygon([(a*K,c*K) for a,c in b],fill=255),green,mist,base-h*1.1,base)
    def mist(s,y,h,col,alpha=.8,seed=5):
        """flat banks of cloud with round upper edges"""
        r=np.random.default_rng(seed)
        def dr(d):
            x=-100
            while x<W+100:
                w=r.uniform(90,260); k=r.uniform(.35,1); d.ellipse(((x-w*.5)*K,(y-h*.5*k)*K,(x+w)*K,(y+h*.8)*K),fill=255); x+=w*r.uniform(.4,.75)
        im=Image.new('L',(W*K,H*K),0); dr(ImageDraw.Draw(im)); m=np.asarray(im.resize((W,H),Image.BOX)).astype(np.float32)/255; yy=np.arange(H)[:,None]; m*=np.clip((y+h*.8-yy)/(h*.7),0,1)*alpha; m=m[...,None]; s.a=s.a*(1-m)+C(col)*m
    def haze(s,y,h,col,alpha):
        t=np.exp(-((np.arange(H)-y)/h)**2)[:,None,None]*alpha; s.a=s.a*(1-t)+C(col)*t
    def disc(s,x,y,r,col,halo=0,lit=False):
        if lit: yy,xx=np.mgrid[0:H,0:W]; s.lit=np.maximum(s.lit,np.clip(r-np.hypot(xx-x,yy-y)+.5,0,1)); s.moon=(x,y)
        s.layer(lambda d:d.ellipse(((x-r)*K,(y-r)*K,(x+r)*K,(y+r)*K),fill=255),col)
        if halo: yy,xx=np.mgrid[0:H,0:W]; g=np.exp(-(((xx-x)**2+(yy-y)**2)/(halo**2)))[...,None]*.4; s.a=s.a*(1-g)+C(col)*g
    def stars(s,n,y):
        for _ in range(n): x,v=int(s.r.integers(0,W-3)),int(s.r.integers(0,y)); q=int(s.r.integers(1,4)); s.a[v:v+q,x:x+q]=mixc(s.a[v:v+q,x:x+q],C('fff4d8'),.8)
    # --- pieces
    def put(s,im,x,y,z=1.,anchor=None,flip=False,tint=(1,1,1),lit=True,shadow=0):
        """x, y = where the anchor (default: middle of the foot) stands"""
        im=im.convert('RGBA'); ax,ay=anchor or (im.width/2,im.height); w,h=max(1,round(im.width*z)),max(1,round(im.height*z)); im=im.resize((w,h),Image.LANCZOS)
        if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT); ax=im.width/z-ax
        if shadow: s.shadow(x,y,shadow)
        X,Y=round(x-ax*z),round(y-ay*z); q=np.asarray(im).astype(np.float32); x0,y0,x1,y1=max(0,X),max(0,Y),min(W,X+w),min(H,Y+h)
        if x1<=x0 or y1<=y0: return
        q=q[y0-Y:y1-Y,x0-X:x1-X]; k=q[...,3:]/255; c=q[...,:3]*np.array(tint); s.a[y0:y1,x0:x1]=s.a[y0:y1,x0:x1]*(1-k)+c*k
        s.lit[y0:y1,x0:x1]*=(1-k[...,0])
        if lit:   # windows and lanterns shine at night
            hh=hsv(q); m=((hh[...,0]>24)&(hh[...,0]<44)&(hh[...,1]>46)&(hh[...,1]<100)&(hh[...,2]>224)|(hh[...,0]<14)&(hh[...,1]>170)&(hh[...,2]>212))*k[...,0]; s.lit[y0:y1,x0:x1]=np.maximum(s.lit[y0:y1,x0:x1],m)
    def shadow(s,x,y,half):
        p=[(x-half,y-9),(x+half,y-9),(x+half+22,y+4),(x+half-12,y+12),(x-half+30,y+12),(x-half+6,y+2)]
        im=Image.new('L',(W*K,H*K),0); ImageDraw.Draw(im).polygon([(a*K,b*K) for a,b in p],fill=255); m=np.asarray(im.resize((W,H),Image.BOX)).astype(np.float32)[...,None]/255*.3; s.a=s.a*(1-m)+np.array((26,30,14))*m
    def house(s,plan,x,y,z,walls=None,tint=(1,1,1),flip=False):
        im=Image.open(PLANS+plan+'.png'); ax,ay=ANCH[plan]
        if walls: im=walls(im)
        s.put(im,x,y,z,(ax,ay),flip,tint,shadow=min(ax,im.width-ax)*z*.9)
    def fog(s,y0,y1,col,alpha):
        t=(np.clip((np.arange(H)-y0)/(y1-y0),0,1)*alpha)[:,None,None]; s.a=s.a*(1-t)+C(col)*t
    def light(s,mul,lamp='ffd890',glow=.0,lift=(0,0,0)):
        """day into evening or night: everything takes the light's colour, lamps keep theirs and glow"""
        k=nd.gaussian_filter(s.lit,.7)[...,None]; n=s.a*np.array(mul)+np.array(lift); s.a=n*(1-k)+np.minimum(255,s.a*1.06)*k
        if glow: l=s.lit.copy(); l[:330]*=(np.arange(330)>250)[:,None] if hasattr(s,'moon') else 1; g=nd.gaussian_filter(l,26)[...,None]*2.2+nd.gaussian_filter(l,70)[...,None]*2.2; s.a=s.a+C(lamp)*np.minimum(.75,g*glow)
    def fire(s,x,y,z):
        s.put(campfire(),x,y,z,lit=False); yy,xx=np.mgrid[0:H,0:W]; g=np.exp(-(((xx-x)/(230*z))**2+((yy-y+30*z)/(120*z))**2))[...,None]; s.glow+=g*C('ff9a3c')*.42
    def save(s,name,out):
        a=(s.a+s.glow).clip(0,255); a=a+np.random.default_rng(1).normal(0,.8,a.shape); Image.fromarray(a.clip(0,255).astype('uint8')).resize((1600,900),Image.LANCZOS).save('%s/%s.jpg'%(out,name),quality=88,optimize=True)
# ---------------------------------------------------------------- drawn pieces, 3x and smaller
def canvas(w,h): im=Image.new('RGBA',(w*3,h*3),(0,0,0,0)); return im,ImageDraw.Draw(im)
def done(im): return im.resize((im.width//3,im.height//3),Image.LANCZOS)
def poly(d,p,f,w=2.2):
    d.polygon([(x*3,y*3) for x,y in p],fill=f)
    if w: d.line([(x*3,y*3) for x,y in list(p)+[p[0],p[1]]],fill=INK,width=int(w*3),joint='curve')
def tc(h,k=1.): return tuple(int(min(255,v*k)) for v in C(h))+(255,)
def pine(h=420,col='3f7a62',seed=1,trunk='5a4334'):
    r=np.random.default_rng(seed); w=int(h*.52); im,d=canvas(w,h); c=w/2; n=7; poly(d,[(c-h*.018,h*.3),(c+h*.018,h*.3),(c+h*.032,h-3),(c-h*.032,h-3)],tc(trunk))
    for i in range(n-1,-1,-1):
        y0=h*(.02+.115*i); y1=y0+h*(.17+.012*i); half=w*(.13+.056*i)*r.uniform(.92,1.05); m=6; low=[]
        for k in range(m+1):
            x=c-half+2*half*k/m; dip=(abs(k-m/2)/(m/2))*h*.012; low.append((x,y1+dip-(0 if k%2==0 else h*.026)+r.uniform(-2,2)))
        p=[(c,y0)]+[(c+half*.34,y0+(y1-y0)*.55)]+low[::-1]+[(c-half*.34,y0+(y1-y0)*.55)]; poly(d,p,tc(col),2)
        sh=[(c+half*.05,y0+4)]+[(c+half*.32,y0+(y1-y0)*.56)]+[q for q in low[::-1] if q[0]>c+half*.1]+[(c+half*.16,y0+(y1-y0)*.7)]; poly(d,sh,tc(col,.72),0)
    return done(im)
def blob(d,x,y,rx,ry,f,r,n=11,w=2.4):
    p=[]
    for i in range(n*4):
        t=i/(n*4)*math.tau; k=1+.075*abs(math.sin(t*n/2)); p.append((x+rx*k*math.cos(t),y+ry*k*math.sin(t)))
    poly(d,p,f,w)
def tree(h=360,col='5f9a4a',seed=1,trunk='5d4636',wide=.95):
    r=np.random.default_rng(seed); w=int(h*wide); im,d=canvas(w,h); c=w/2
    poly(d,[(c-h*.03,h*.5),(c+h*.03,h*.5),(c+h*.035,h*.86),(c+h*.075,h-3),(c-h*.075,h-3),(c-h*.035,h*.86)],tc(trunk)); poly(d,[(c+h*.004,h*.5),(c+h*.03,h*.5),(c+h*.035,h*.86),(c+h*.07,h-4),(c+h*.02,h-4)],tc(trunk,.72),0)
    B=[(c-w*.24,h*.42,w*.24,h*.17),(c+w*.24,h*.42,w*.24,h*.17),(c,h*.5,w*.27,h*.13),(c-w*.13,h*.25,w*.25,h*.18),(c+w*.15,h*.25,w*.23,h*.17)]
    for x,y,rx,ry in B: blob(d,x,y,rx,ry,tc(col),r)
    for x,y,rx,ry in B: blob(d,x,y,rx*.97,ry*.97,tc(col),r,w=0)
    for x,y,rx,ry in B: blob(d,x+rx*.12,y+ry*.42,rx*.76,ry*.5,tc(col,.74),r,9,0)
    for x,y,rx,ry in B: blob(d,x-rx*.2,y-ry*.34,rx*.5,ry*.36,tc(col,1.18),r,7,0)
    return done(im)
def oldpine(h=520,col='4f8468',trunk='6a4a38'):
    w=int(h*1.35); im,d=canvas(w,h); P=[(.5,1.),(.47,.82),(.42,.66),(.44,.5),(.52,.38),(.5,.24)]; t=[.042,.03,.026,.022,.016,.01]
    def limb(P,t,c):
        A=[((x-u)*w,y*h) for (x,y),u in zip(P,t)]; B=[((x+u)*w,y*h) for (x,y),u in zip(P,t)]; poly(d,A+B[::-1],tc(c)); poly(d,[(a[0]*.35+b[0]*.65,a[1]) for a,b in zip(A,B)]+B[::-1],tc(c,.7),0)
    limb([(.42,.64),(.3,.56),(.2,.52)],[.014,.01,.006],trunk); limb([(.44,.5),(.6,.5),(.74,.45)],[.014,.01,.006],trunk); limb([(.51,.4),(.38,.34),(.3,.32)],[.01,.008,.005],trunk); limb(P,t,trunk)
    r=np.random.default_rng(2)
    for x,y,rx,ry in((.2,.5,.17,.055),(.76,.43,.19,.06),(.3,.3,.18,.06),(.68,.24,.17,.055),(.48,.14,.21,.075)):
        B=[(x+rx*q,y+abs(q)*.018,rx*.42,ry*(1-.25*abs(q))) for q in(-.62,-.2,.22,.62)]
        for a,b,u,v in B: blob(d,a*w,b*h,u*w,v*h,tc(col),r,9,2.4)
        for a,b,u,v in B: blob(d,a*w,b*h,u*w*.97,v*h*.97,tc(col),r,9,0)
        blob(d,(x+rx*.08)*w,(y+ry*.42)*h,rx*w*.84,ry*h*.42,tc(col,.7),r,13,0); blob(d,(x-rx*.16)*w,(y-ry*.36)*h,rx*w*.56,ry*h*.3,tc(col,1.2),r,9,0)
    return done(im)
def bare(h=380,col='3a3036',seed=1,leaf=None):
    r=np.random.default_rng(seed); w=int(h*1.5); im,d=canvas(w,h); tips=[]
    def br(x,y,a,l,t,n):
        x2,y2=x+l*math.cos(a),y-l*math.sin(a); nx,ny=math.sin(a),math.cos(a); poly(d,[(x-nx*t,y-ny*t),(x+nx*t,y+ny*t),(x2+nx*t*.62,y2+ny*t*.62),(x2-nx*t*.62,y2-ny*t*.62)],tc(col),1.4); d.ellipse(((x2-t*.62)*3,(y2-t*.62)*3,(x2+t*.62)*3,(y2+t*.62)*3),fill=tc(col))
        if n==0: tips.append((x2,y2)); return
        for k in range(2 if n!=2 else 3): br(x2,y2,a+(-1)**k*r.uniform(.22,.62)+(0 if k<2 else r.uniform(-.2,.2)),l*r.uniform(.62,.82),t*.6,n-1)
    br(w/2,h-4,math.pi/2+r.uniform(-.12,.12),h*.3,h*.03,4)
    if leaf:
        for x,y in tips: blob(d,x,y,h*.05,h*.035,tc(leaf,r.uniform(.8,1.15)),r,6,1.2)
    return done(im)
def bamboo(h=460,col='6fa253',seed=1):
    r=np.random.default_rng(seed); w=int(h*.5); im,d=canvas(w,h)
    for i in range(6):
        x=w*(.2+.12*i); b=r.uniform(-14,14); n=8; t=4.2; top=h*r.uniform(.02,.16); P=[(x+b*(1-k/n)**2,top+(h-top-2)*k/n) for k in range(n+1)]; c=tc(col,r.uniform(.78,1.08))
        poly(d,[(a-t*.7,y) for a,y in P]+[(a+t,y) for a,y in P[::-1]],c,1.6)
        for a,y in P[1:-1]: d.line(((a-t)*3,y*3,(a+t)*3,y*3),fill=INK,width=5)
        for k in range(1,6):
            a,y=P[k]
            for q in range(3): s=r.choice([-1,1]); l=r.uniform(26,46); an=r.uniform(.1,.7); poly(d,[(a,y),(a+s*l*.5*math.cos(an)+2,y+l*.5*math.sin(an)-4),(a+s*l*math.cos(an),y+l*math.sin(an)),(a+s*l*.5*math.cos(an)-2,y+l*.5*math.sin(an)+4)],tc(col,r.uniform(.85,1.15)),1)
    return done(im)
def rock(w=220,h=150,col='9a958e',seed=1):
    r=np.random.default_rng(seed); im,d=canvas(w,h); T=[(w*.03,h-3),(w*.09,h*r.uniform(.45,.6)),(w*.3,h*r.uniform(.1,.25)),(w*.55,h*r.uniform(.02,.1)),(w*.8,h*r.uniform(.2,.36)),(w*.95,h*r.uniform(.55,.7)),(w*.98,h-3)]
    poly(d,T,tc(col)); m=(w*r.uniform(.42,.56),h*r.uniform(.4,.5)); poly(d,[T[3],T[4],T[5],T[6],(w*.62,h-3),m],tc(col,.72),0); poly(d,[T[1],T[2],T[3],m,(w*.24,h*.6)],tc(col,1.13),0); d.line([(q[0]*3,q[1]*3) for q in (T[2],m,(w*.62,h-3))],fill=tc(col,.45),width=5); return done(im)
def spire(h=420,col='c98d4e',seed=1):
    r=np.random.default_rng(seed); w=int(h*.36); im,d=canvas(w,h); n=7; L=[(w*(.06+.26*i/n+r.uniform(-.03,.03)),h-3-(h-14)*i/n) for i in range(n+1)]; Q=[(w*(.94-.3*i/n+r.uniform(-.03,.03)),h-3-(h-14)*(i/n)*.97) for i in range(n+1)]
    poly(d,L+Q[::-1],tc(col)); poly(d,[(w*.5,h*.03)]+Q[::-1]+[(w*.62,h-3),(w*.52,h*.6),(w*.58,h*.35)],tc(col,.72),0)
    for i in range(1,n): y=h-3-(h-14)*i/n; d.line((L[i][0]*3+8,y*3,(L[i][0]+w*r.uniform(.15,.4))*3,(y-r.uniform(2,9))*3),fill=tc(col,.55),width=5)
    return done(im)
def tent(w=300,h=190,col='b08a58'):
    im,d=canvas(w,h); poly(d,[(w*.36,8),(w*.98,h*.8),(w*.6,h-4),(w*.3,h-4)],tc(col,.74)); poly(d,[(w*.36,8),(w*.6,h-4),(w*.02,h-4)],tc(col)); poly(d,[(w*.36,16),(w*.42,h-4),(w*.24,h-4)],(44,32,28,255)); d.line((w*.36*3,2,w*.36*3,h*3-12),fill=INK,width=9); poly(d,[(w*.36,16),(w*.24,h-4),(w*.17,h-4)],tc(col,1.18),1.6); return done(im)
def campfire(w=150,h=140):
    im,d=canvas(w,h)
    for x,a in((40,18),(110,-18),(74,0)): poly(d,[(x-34,h-20+a*.4),(x+34,h-20-a*.4),(x+34,h-9-a*.4),(x-34,h-9+a*.4)],(104,70,44,255))
    flame(d,75,h-18,h-26,40); return done(im)
def flame(d,cx,b,q,u):
    def tongue(x,h,w,lean,c,o):
        T=np.linspace(0,1,22); wd=w*1.55*(1-T)**.85*(T+.1)**.4; mid=x+lean*T+np.sin(T*5.2)*w*.2*T; poly(d,[(m-v,b-h*t) for m,v,t in zip(mid,wd,T)]+[(m+v,b-h*t) for m,v,t in zip(mid[::-1],wd[::-1],T[::-1])],c,2 if o else 0)
    for k,c in((1,(226,84,36,255)),(.68,(248,160,52,255)),(.38,(255,232,150,255))):
        for x,h,w,l in((-.55,.58,.5,-.35),(.6,.66,.48,.3),(0,1,.8,.1)): tongue(cx+x*u*k**.4,q*h*k,u*w*k,l*u,c,k==1)
        if k==1:
            for x,h,w,l in((-.55,.58,.5,-.35),(.6,.66,.48,.3),(0,1,.8,.1)): tongue(cx+x*u,q*h*.97,u*w*.94,l*u,c,False)
def frame(w=170,h=180):   # a hide stretched to dry
    im,d=canvas(w,h)
    for x in(16,w-26): poly(d,[(x,6),(x+10,6),(x+10,h-3),(x,h-3)],(116,80,50,255))
    for y in(16,h-52): poly(d,[(4,y),(w-4,y),(w-4,y+9),(4,y+9)],(136,96,60,255))
    poly(d,[(40,34),(60,30),(w*.5,40),(w-60,30),(w-40,36),(w-50,h*.42),(w-40,h-66),(w*.62,h-74),(w*.5,h-62),(w*.38,h-74),(40,h-66),(50,h*.42)],(178,140,100,255)); return done(im)
def cage(w=170,h=170):
    im,d=canvas(w,h); poly(d,[(8,12),(w-8,12),(w-8,h-8),(8,h-8)],(40,34,40,110),0)
    for x in range(14,w-12,20): poly(d,[(x,16),(x+6,16),(x+6,h-10),(x,h-10)],(92,84,88,255),1.6)
    for y in(6,h-20): poly(d,[(4,y),(w-4,y),(w-4,y+14),(4,y+14)],(96,66,48,255))
    return done(im)
def brazier(w=90,h=170):
    im,d=canvas(w,h)
    for a in(-24,0,24): poly(d,[(43+a*.3,92),(48+a*.3,92),(48+a,h-4),(42+a,h-4)],(70,62,66,255),1.6)
    flame(d,45,82,76,21)
    poly(d,[(10,72),(80,72),(68,98),(22,98)],(84,74,78,255)); return done(im)
def board(w=150,h=120):   # a stone Go board on a rock
    im,d=canvas(w,h); poly(d,[(26,56),(w-26,56),(w-14,h-4),(14,h-4)],(132,128,122,255)); poly(d,[(28,18),(w-28,18),(w-6,58),(6,58)],(196,188,170,255))
    for i in range(1,7):
        t=i/7; d.line(((28+(w-56)*t)*3,54,(6+(w-12)*t)*3,174),fill=(90,80,70,255),width=4); y=18+40*t; e=22*t; d.line(((28-e)*3,y*3,(w-28+e)*3,y*3),fill=(90,80,70,255),width=4)
    for x,y,c in((58,32,20),(72,40,240),(92,34,20),(86,50,240),(50,48,240)): d.ellipse(((x-5)*3,(y-3)*3,(x+5)*3,(y+3)*3),fill=(c,c,c,255),outline=INK,width=3)
    return done(im)
def lotus(w=150,h=46,col='6d9a5c'):
    im,d=canvas(w,h)
    for x,y,r in((30,26,24),(78,20,28),(122,29,22)): poly(d,[(x+r*math.cos(t),y+r*.45*math.sin(t)) for t in np.linspace(.5,6,16)]+[(x,y)],tc(col),1.6)
    for q in(-14,-7,0,7,14): poly(d,[(78+q*.4,18),(78+q-4,8),(78+q,0),(78+q+4,8)],(244,208,220,255),1.2)
    return done(im)
def reeds(h=170,col='8f9a58',seed=1,top='8a5a3a'):
    r=np.random.default_rng(seed); w=130; im,d=canvas(w,h)
    for i in range(13): x=18+i*7.6; b=r.uniform(-20,20); t=h*r.uniform(.05,.5); poly(d,[(x-3,h-2),(x+3,h-2),(x+b,t)],tc(col,r.uniform(.75,1.15)),1.2)
    for i in range(4): x=30+i*22; t=h*r.uniform(.04,.2); d.line((x*3,(h-3)*3,(x+4)*3,t*3),fill=tc(col,.7),width=6); poly(d,[(x+1,t),(x+8,t),(x+7,t+30),(x+1,t+30)],tc(top),1.5)
    return done(im)
def arch(im): return Image.open(A+'buildings/'+im+'.png')
# walls in other materials
def roof(col):   # the gate's blue tiles in another colour; col = (hue, saturation factor, value factor)
    def f(im):
        q=np.asarray(im.convert('RGBA')).copy(); h=hsv(q.astype(np.float32)); b=(h[...,0]>120)&(h[...,0]<176)&(h[...,1]>40); h[b,0]=col[0]; h[b,1]=np.minimum(255,h[b,1]*col[1]); h[b,2]=np.minimum(255,h[b,2]*col[2]); q[...,:3]=rgb(h); return Image.fromarray(q)
    return f
def _walls(im,f):
    q=np.asarray(im.convert('RGBA')).copy(); h=hsv(q.astype(np.float32)); red=((h[...,0]<13)|(h[...,0]>246))&(h[...,1]>105)&(h[...,2]>70); pale=(h[...,1]<56)&(h[...,2]>120); o=h.copy(); f(o,h,red,pale); q[...,:3]=rgb(o); return Image.fromarray(q)
def jade(im):   # red wood becomes jade; lanterns stay
    def f(o,h,red,pale): r=red&(h[...,2]<206); o[r,0]=112; o[r,1]=(h[r,1]*.52).astype(int); o[r,2]=np.minimum(255,h[r,2]*1.06+16); o[pale,2]=np.minimum(255,h[pale,2]*1.05+6)
    return _walls(im,f)
def blood(im):   # white plaster becomes dark red stone
    def f(o,h,red,pale): o[pale,0]=2; o[pale,1]=118; o[pale,2]=(h[pale,2]*.5).astype(int); r=red&(h[...,2]<206); o[r,1]=np.minimum(255,h[r,1]*1.05); o[r,2]=(h[r,2]*.62).astype(int)
    return _walls(im,f)
def damp(im):   # old, grey-green, neglected
    def f(o,h,red,pale): k=((h[...,2]<240)|(h[...,1]<40))&~(red&(h[...,2]>205)); o[k,1]=(h[k,1]*.5).astype(int); o[k,2]=(h[k,2]*.78).astype(int)
    return _walls(im,f)
# painted grounds in other colours: lawn = (hue, saturation factor, value factor), stone = rgb factors
def source(src):
    if src=='dirt':   # two dirt roads and grass, flat colours (an unused village painting), mirrored, rows stretched to our layout
        im=Image.open(ROOT+'/art/raw/batch10c_willow_ferry/TOWN-willow-0_0.jpg').convert('RGB'); k=im.width/950; im=im.crop((round(182*k),0,im.width,im.height)).transpose(Image.FLIP_LEFT_RIGHT); im=im.resize((W,round(im.height*W/im.width)),Image.LANCZOS); a=rgbof(im); f=a.shape[0]/650
        return nd.map_coordinates(a,[np.interp(np.arange(H),[0,505,640,880,1012,1080],[300*f,337*f,386*f,512*f,573*f,604*f])[:,None,None]*np.ones((1,W,3)),np.arange(W)[None,:,None]*np.ones((H,1,3)),np.arange(3)[None,None,:]*np.ones((H,W,1))],order=1)
    g=rgbof(Image.open(A+'towns/'+src+'.jpg'))
    if src=='qinghe_city':   # without the trees on the back street
        c=g[503:668,120:1400]; g[503:668]=np.concatenate([c,c[:,::-1]],1)[:,:W]
    return g
def ground(p,src,y,lawn=None,stone=(1,1,1)):
    g=source(src); h=hsv(g); m=(h[...,0]>34)&(h[...,0]<112)&(h[...,1]>50); m=nd.binary_closing(np.pad(m,4,mode='edge'),iterations=1)[4:-4,4:-4]; k=nd.gaussian_filter(m.astype(np.float32),.8)[...,None]
    q=h.copy()
    if lawn: q[...,0]=lawn[0]; q[...,1]=np.minimum(255,h[...,1]*lawn[1]); q[...,2]=np.minimum(255,h[...,2]*lawn[2]+(lawn[3] if len(lawn)>3 else 0))
    o=g*np.array(stone)*(1-k)+rgb(q)*k; p.a[y:]=o[y:]; p.lit[y:]=0
ANCH={}
def many(p,fn,xs,y,z,**kw):
    for i,x in enumerate(xs): p.put(fn(seed=i%4+1,**kw),x,y+((i*37)%9),z*(.88+.24*((i*53)%10)/10),flip=bool(i%2),lit=False)
def rope(p,x0,x1,y,n,z=.34,sag=46):
    """lanterns on a rope between two poles"""
    f=lambda t:y+4*sag*t*(1-t); P=[(x0+(x1-x0)*t,f(t)) for t in np.linspace(0,1,40)]; p.layer(lambda d:d.line([(a*K,b*K) for a,b in P],fill=255,width=6),'2a2024')
    for k in range(n): t=(k+.5)/n; p.put(arch('village/lantern'),x0+(x1-x0)*t,f(t)+207*z-3,z)
def poles(p,xs,y0,y1):
    for x in xs: p.layer(lambda d:d.rectangle(((x-5)*K,y0*K,(x+5)*K,y1*K),fill=255),'3a2a26')
def cliff(p,side,xt,xb,col,mist,seed,y0=-10,y1=640):
    """a rock wall closing one side of the picture, in flat facets"""
    r=np.random.default_rng(seed); n=11; E=[(xt+(xb-xt)*i/n+r.uniform(-34,34),y0+(y1-y0)*i/n) for i in range(n+1)]; o=0 if side<0 else W; far=[(o,y1),(o,y0)]
    p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in E+far],fill=255),col,mist,y0,y1+160)
    for k,(f0,f1,c) in enumerate(((.0,.24,.68),(.36,.5,1.12),(.62,.74,.78),(.86,1.0,.9))):
        q=[]; w=[]
        for x,y in E: d0=(o-x); q.append((x+d0*(f0+r.uniform(-.05,.05)*(k>0)),y)); w.append((x+d0*(f1+r.uniform(-.06,.06)),y))
        p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in q+w[::-1]],fill=255),'%02x%02x%02x'%tuple(int(min(255,v*c)) for v in C(col)),mist,y0,y1+160)
    p.layer(lambda d:d.line([(a*K,b*K) for a,b in E],fill=255,width=7),'%02x%02x%02x'%tuple(int(v*.34) for v in C(col)),mist,y0,y1+200)
def plateau(p,x0,x1,y,col,seed,h=520):
    """a flat rock in the sky"""
    r=np.random.default_rng(seed); n=12; top=[(x0+(x1-x0)*i/n,y+(26 if i in(0,n) else r.uniform(-7,7))) for i in range(n+1)]; low=[(x1-(x1-x0)*i/n,y+150+r.uniform(-16,16)-(90 if i in(0,n) else 0)) for i in range(n+1)]
    base=[(x1-30,y+h),(x0+60,y+h)]; p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in top+low[:1]+base+low[-1:]],fill=255),'%02x%02x%02x'%tuple(int(v*.66) for v in C(col)))
    for i in range(0,n,2): q=[low[i],low[i+1],(low[i+1][0]+r.uniform(-20,20),y+h),(low[i][0]+r.uniform(-30,10),y+h)]; k=r.choice([.54,.78]); p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in q],fill=255),'%02x%02x%02x'%tuple(int(v*k) for v in C(col)))
    p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in top+low],fill=255),col); p.layer(lambda d:d.line([(a*K,b*K) for a,b in top+low+top[:1]],fill=255,width=6),'%02x%02x%02x'%tuple(int(v*.36) for v in C(col)))
    for _ in range(12): x,v=r.uniform(x0+80,x1-120),r.uniform(y+24,y+128); p.layer(lambda d:d.line([(x*K,v*K),((x+r.uniform(30,90))*K,(v+r.uniform(-6,6))*K)],fill=150,width=4),'%02x%02x%02x'%tuple(int(q*.55) for q in C(col)))
def pool(p,x,y,rx,ry,col,rim='6f6a62',shine='ffffff'):
    def el(k,dy=0): return [((x+rx*k*(1+.05*math.sin(3*t+x))*math.cos(t))*K,(y+dy+ry*k*(1+.06*math.sin(2*t+y))*math.sin(t))*K) for t in np.linspace(0,math.tau,60)]
    p.layer(lambda d:d.polygon(el(1.07,3),fill=255),rim); p.layer(lambda d:d.polygon(el(1),fill=255),col); dark='%02x%02x%02x'%tuple(int(v*.78) for v in C(col)); p.layer(lambda d:d.polygon([q for q in el(1)[31:]]+[(a,b+ry*.34*K) for a,b in el(1)[31:]][::-1],fill=200),dark)
    for a,b,w in((-.4,.3,.3),(.2,.05,.24),(.35,.5,.22),(-.1,-.25,.18)): p.layer(lambda d:d.line([((x+rx*a)*K,(y+ry*b)*K),((x+rx*(a+w))*K,(y+ry*b)*K)],fill=170,width=6),shine)
def bolt(p,x,y0,y1,seed):
    r=np.random.default_rng(seed); P=[(x,y0)]
    while P[-1][1]<y1: P.append((P[-1][0]+r.uniform(-46,46),P[-1][1]+r.uniform(26,54)))
    br=P[len(P)//2]; Q=[br]+[(br[0]+34*i+r.uniform(-12,12),br[1]+34*i) for i in range(1,4)]
    im=Image.new('L',(W*K,H*K),0); d=ImageDraw.Draw(im); d.line([(a*K,b*K) for a,b in P],fill=255,width=11,joint='curve'); d.line([(a*K,b*K) for a,b in Q],fill=255,width=6,joint='curve'); m=np.asarray(im.resize((W,H),Image.BOX)).astype(np.float32)/255
    p.glow+=nd.gaussian_filter(m,24)[...,None]*C('b8a8ff')*2.6; p.a=p.a*(1-m[...,None])+C('fffbe8')*m[...,None]
def trunks(p,xs,y,w,col,seed):   # giant trees whose crowns are above the picture
    r=np.random.default_rng(seed)
    for x in xs:
        u=w*r.uniform(.75,1.25); L=[(x-u*.5+r.uniform(-6,6),-10),(x-u*.46,y*.5),(x-u*.56,y*.82),(x-u*1.05,y+r.uniform(0,16))]; Q=[(x+u*.5+r.uniform(-6,6),-10),(x+u*.45,y*.5),(x+u*.58,y*.82),(x+u*1.1,y+r.uniform(0,16))]
        p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in L+[(x-u*.3,y-10),(x,y+8),(x+u*.35,y-8)]+Q[::-1]],fill=255),col); p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in [(x+u*.12,-10),(x+u*.06,y*.5),(x+u*.16,y*.84),(x+u*.3,y-8)]+Q[::-1]],fill=255),'%02x%02x%02x'%tuple(int(v*.7) for v in C(col)))
        for o in(-.28,-.1,.24): p.layer(lambda d:d.line([((x+u*o)*K,r.uniform(20,y*.4)*K),((x+u*o+4)*K,r.uniform(y*.5,y*.8)*K)],fill=140,width=5),'%02x%02x%02x'%tuple(int(v*.5) for v in C(col)))
def rays(p,n,col,alpha,seed):
    r=np.random.default_rng(seed)
    for _ in range(n): x,w,l=r.uniform(200,1700),r.uniform(40,130),r.uniform(520,760); p.layer(lambda d:d.polygon([(x*K,-10*K),((x+w)*K,-10*K),((x+w-120)*K,l*K),((x-190)*K,l*K)],fill=int(255*alpha)),col)
def bushes(p,y,col,seed,n=16,h=70,gap=None):
    r=np.random.default_rng(seed)
    for i in range(n):
        w=int(r.uniform(110,220)); im,d=canvas(w,h); f=tc(col,r.uniform(.86,1.1)); B=[(w*t,h*.62,w*.24,h*r.uniform(.3,.42)) for t in(.26,.5,.75)]
        for b in B: blob(d,*b,f,r,9,2)
        for b in B: blob(d,*b,f,r,9,0)
        for a,b,u,v in B: blob(d,a+3,b+v*.5,u*.75,v*.5,tc(col,.7),r,7,0)
        x,v=40+i*(1840/n)+r.uniform(-30,30),y+r.uniform(-4,10)
        if not gap or not gap[0]<x<gap[1]: p.put(im.resize((w,h),Image.LANCZOS),x,v,lit=False)
# ================================================================ the places
RED=roof((2,.9,.55)); GOLD=roof((30,1.0,1.08)); BLACK=roof((250,.35,.6))
def qingxu_sect(p):   # a small, poor, righteous sect on a terraced hill with herb gardens
    p.sky('9fcbd6','eef3e4'); p.disc(1560,150,46,'fff6da',190); p.hills(420,230,5,'8fb7bb','dfeae2',True,4,520,.8); p.mist(400,90,'f2f6ee',.75,2)
    for i in range(7):   # the herb terraces climb the hill behind
        cx,rx,top=700-14*i,1000-118*i,516-30*i; G=lambda t:(cx+rx*math.copysign(abs(math.cos(t))**.8,math.cos(t))*(1+.02*math.sin(5*t+i)),top+46-46*math.sin(t)**.55-9*math.sin(3*t+i)*math.sin(t)); T=[G(k/80*math.pi) for k in range(81)]
        p.layer(lambda d:d.polygon([(a*K,b*K) for a,b in T]+[((cx-rx)*K,(top+80)*K),((cx+rx)*K,(top+80)*K)],fill=255),['86b468','9cc476','74a562','b3cc80'][i%4],'cfe0b8',top-20,top+170); p.layer(lambda d:d.line([(a*K,b*K) for a,b in T],fill=255,width=6),'4c7446')
        for k in range(14,67,2): a,b=G(k/80*math.pi); p.layer(lambda d:d.ellipse(((a-9)*K,(b+8)*K,(a+9)*K,(b+18)*K),fill=235),['5f9450','d6b0d0','5f9450','e2d078'][(i+k//8)%4])
    many(p,pine,(30,120,1500,1610,1770,1890),514,.72,col='3f7a62'); p.mist(500,34,'f4f7ee',.5,8)
    ground(p,'qinghe_upper',503,(70,.8,1.02),(1.0,1.0,.98)); p.house('q_hall',1110,640,.56); p.house('q_rooms',420,606,.46); p.house('q_side',1690,606,.42)
    many(p,pine,(700,1440),660,.6,col='3f7a62'); p.house('q_gate',1130,952,.8); p.house('q_herb',420,944,.64)
    for x,c in((770,'7fae62'),(850,'a9c46a')): p.put(reeds(90,c,x,'d8a8c8'),x,900,.9,lit=False)
    p.put(rock(200,130,'a7a39a',3),1560,925,.8,lit=False); p.put(pine(420,'3f7a62',5),1720,955,1.05,lit=False); p.put(pine(420,'4a8a68',3),1850,965,.86,lit=False)
def xuanji_sect(p):   # jade halls on cloud-wrapped peaks
    p.sky('7fb6e0','fdf1d6'); p.disc(560,130,58,'fffbe6',260); p.karst([(120,150,330),(400,110,250),(660,150,330),(1420,180,420),(1660,130,300),(1850,190,360)],560,'a9bfca','eef0ea',7,'9cc0b4'); p.mist(450,120,'ffffff',.85,3); p.karst([(250,230,250),(700,140,190),(1560,250,270)],600,'83a2ae','e8eeec',11,'74a892')
    for x,y in((250,316),(1560,296)): p.house('x_rooms',x,y+14,.16,jade)
    p.mist(500,130,'fffdf6',.95,6); p.mist(560,120,'ffffff',.95,12)
    ground(p,'qinghe_upper',503,(82,.62,1.1),(1.1,1.08,1.0)); p.mist(516,34,'ffffff',.7,21); p.house('x_hall',1110,640,.5,jade); p.house('x_rooms',1740,606,.4,jade)
    p.house('x_gate',1130,952,.8,GOLD); p.house('x_side',400,950,.6,jade); p.put(tree(360,'e9b552',2),1590,948,.86,lit=False); p.put(tree(360,'d99a45',4),1800,962,1.05,lit=False); p.put(tree(330,'e9b552',3),800,944,.62,lit=False); p.put(tree(330,'d99a45',5),640,650,.55,lit=False); p.mist(1050,60,'ffffff',.65,15); p.light((1.03,1.0,.95))
def xuesha_sect(p):   # red stone halls over the blood marsh
    p.sky('2a1622','b2443a'); p.disc(1480,190,74,'f2b08a',300,True); p.hills(470,300,4,'4a2230','a8443c',True,13,560,.8); p.hills(500,170,6,'381a26','8c3834',True,17,570,.6); p.mist(500,70,'c8584a',.5,4)
    many(p,bare,(60,210,1500,1660,1850),530,.8,col='2a1a22'); ground(p,'qinghe_upper',503,(3,.95,.55),(.66,.5,.5)); p.house('b_hall',1110,640,.54,blood); p.house('b_rooms',330,610,.46,blood); p.house('b_rooms',1730,610,.42,blood)
    p.house('b_gate',1130,952,.8,lambda im:RED(blood(im))); p.house('b_side',370,948,.62,blood); p.put(cage(),720,948,.85,lit=False); p.put(cage(),820,956,.7,lit=False)
    for x in(930,1330): p.put(brazier(),x,956,.95,lit=True)
    p.put(bare(420,'2a1a22',7),1590,955,1.0,lit=False); p.put(bare(420,'2a1a22',9),1800,965,1.15,lit=False)
    for x in(860,1360): p.put(brazier(),x,646,.55,lit=True)
    p.light((.86,.7,.74),'ff7a4a',.45); p.haze(1040,80,'8c2f2c',.4)
def cloudmist_town(p):   # a tribute town at the foot of the sect mountains
    p.sky('b3cfd9','f3efe2'); p.karst([(180,190,390),(470,140,280),(1380,230,400),(1700,180,340)],560,'9fb4ba','ecefe8',21,'8fb0a0'); p.house('x_rooms',1380,162,.15,jade); p.mist(440,130,'ffffff',.9,5); p.hills(500,120,5,'7ba292','dde7da',False,23,560,.5); p.mist(505,70,'ffffff',.8,9)
    for i,x in enumerate(range(60,1900,176)): p.house(['c_house','c_house2'][i%2],x,520+(i%2)*8,.21,None,(.9,.96,.98))
    p.mist(520,46,'ffffff',.55,14); ground(p,'qinghe_city',503,(72,.72,.98),(.95,.97,.98)); p.house('m_inn',330,600,.5); p.house('m_shop',830,600,.48); p.house('c_house2',1330,600,.48); p.house('c_house',1720,600,.46)
    p.house('m_gate',1130,950,.8,roof((112,.8,.95))); p.house('c_house',340,950,.62)
    for n,x in(('city/stall_red',680),('city/stall_blue',870)): p.put(arch(n),x,944,.8)
    p.put(pine(420,'4a7f6c',2),1530,950,.95,lit=False); p.put(pine(420,'3f7362',4),1680,962,1.12,lit=False); p.put(rock(230,150,'9da3a2',5),1820,958,.9,lit=False); p.mist(660,34,'ffffff',.35,30); p.mist(1050,70,'ffffff',.7,17); p.light((.98,1.0,1.02))
def puppet_village(p):   # empty-eyed villagers keep the stalls
    p.sky('352c45','a07a80'); p.disc(400,150,50,'f4e6cc',240,True); p.hills(480,150,6,'4c3f55','977880',True,31,560,.6); p.mist(490,80,'a88a94',.6,3); many(p,bare,(110,560,1040,1300,1480,1890),530,.72,col='342a38')
    ground(p,'dirt',505,(40,.42,.62),(.72,.62,.66)); p.haze(505,34,'a88a94',.7); p.house('p_tavern',330,620,.52,damp); p.house('p_hut',820,618,.46,damp); p.house('p_hut',1700,618,.5,damp)
    p.house('p_market',1520,950,.68,damp); p.house('p_hut',350,950,.66,damp)
    for x,z in((670,.9),(790,.8)): p.put(cage(),x,944,z,lit=False)
    p.put(arch('city/stall_red'),985,934,.8,tint=(.72,.66,.7)); p.put(bare(420,'342a38',5),1270,650,.8,lit=False)
    p.light((.74,.68,.84),'ff9a5a',.5); p.mist(690,40,'9a86a0',.35,8); p.mist(1040,90,'9a86a0',.55,11)
def wanbao_city(p):   # the lawless free city at night
    p.sky('141a38','6a4a78'); p.stars(170,330); p.disc(1560,130,50,'fff2cc',240,True); p.hills(470,150,5,'2c2f58','5e4a7a',False,41,540,.5)
    r=np.random.default_rng(4)
    for row,(y,z,n) in enumerate(((452,.17,13),(500,.23,10))):
        for i in range(n): p.house(['x_rooms','w_inn','c_auction','m_inn','x_rooms','c_moon'][int(r.integers(0,6))],60+i*(1900/n)+r.uniform(-20,20),y+r.uniform(-6,6),z*r.uniform(.85,1.1),None,(.8,.78,.92))
    gold=(1.42,1.2,.82); ground(p,'qinghe_city',503,(82,.6,.7),(.9,.86,.94)); p.house('w_tower',1110,640,.54,None,gold); p.house('w_inn',300,602,.5); p.house('w_bounty',1720,602,.5)
    p.house('c_auction',330,950,.6,None,gold); p.house('c_moon',1620,950,.6)
    for n,x in(('city/stall_red',800),('city/stall_blue',1000),('city/stall_red',1230)): p.put(arch(n),x,944,.82)
    poles(p,(690,1330),640,944); rope(p,690,1330,652,6)
    p.light((.58,.54,.84),'ffc060',.55,(4,2,14))
def hunters_camp(p):   # tents and a smoky fire at the forest's edge
    p.sky('d9b088','f8e2ba'); p.hills(420,190,4,'9a8f78','ecd2a4',True,51,540,.6); many(p,pine,range(-20,1960,74),524,.66,col='7f9670'); p.haze(500,70,'f4d8a8',.55); many(p,pine,range(20,1960,131),540,.98,col='56795a')
    ground(p,'dirt',505,(48,.72,.84),(1.02,.94,.84)); bushes(p,520,'5d7f4e',3,18,64)
    p.house('h_lodge',430,640,.58); p.put(tent(),880,632,.85,lit=False); p.put(tent(300,190,'9a7f62'),1420,634,.9,flip=True,lit=False); p.put(tent(300,190,'8c9468'),1720,628,.8,lit=False)
    for x in range(1330,1960,146): p.put(arch('village/fence'),x,706,.46,lit=False)
    p.put(pine(480,'41684c',2),130,960,1.2,lit=False); p.put(frame(),420,930,1.0,lit=False); p.put(frame(),600,944,.92,lit=False); p.put(arch('city/rack'),780,930,.9,lit=False); p.put(arch('village/barrel'),1500,935,.7,lit=False); p.put(arch('village/crate'),1620,940,.75,lit=False); p.put(pine(480,'41684c',4),1820,975,1.25,lit=False)
    p.put(arch('village/bench'),980,945,.6,lit=False); p.put(arch('village/bench'),1330,945,.6,lit=False); p.fire(1155,945,1.25); p.light((1.0,.92,.84))
# ---------------------------------------------------------------- the wild places
def iron_tusk_hills(p):   # dry ochre hills
    p.sky('9cc4d0','fbe9c0'); p.disc(420,170,54,'fff4cc',240); p.hills(450,220,4,'d0a468','f2dcaa',True,61,560,.8); p.hills(500,150,5,'bc8a50','e8c88e',True,63,580,.7)
    for x,z,k in((260,.62,1),(330,.44,2),(1500,.7,3),(1590,.5,4),(1690,.62,2)): p.put(spire(420,'c98d4e',k),x,536,z,lit=False)
    ground(p,'dirt',505,(31,.78,1.06),(1.05,.93,.76)); many(p,tree,(80,700,1330,1830),560,.5,col='b8823c',trunk='6a4a34')
    for x,y,z,k in((330,800,1.0,1),(1530,820,1.2,3),(1700,850,.8,4),(840,640,.5,2),(1330,640,.6,5)): p.put(rock(240,160,'b08a5e',k),x,y,z,lit=False)
    p.put(spire(420,'c98d4e',5),150,960,1.35,lit=False); p.put(spire(420,'b87c42',6),1810,970,1.5,lit=False); p.put(tree(330,'c8743a',2,'6a4a34'),560,930,.8,lit=False); p.put(reeds(140,'c2a052',3,'8a5a3a'),1300,930,.8,lit=False)
def forest_edge(p):   # the outer woods of the hundred-beast forest
    p.sky('a9d3cf','eef4d6'); p.hills(400,190,4,'8fb8a4','dcead2',True,71,520,.6); many(p,pine,range(-20,1960,82),520,.8,col='83aa8c'); p.haze(490,80,'cfe2c0',.6); bushes(p,518,'7fa678',31,22,120); many(p,tree,range(-40,1980,150),540,1.05,col='6a9c58',trunk='54443a'); many(p,pine,range(60,1980,236),552,1.15,col='4c7d5a')
    ground(p,'dirt',505,(62,.86,.86),(.98,.95,.86)); bushes(p,524,'5a8a4c',5,20,72)
    p.put(tree(420,'5c9150',5,'4d3d34'),170,952,1.7,lit=False); p.put(tree(420,'548748',3,'4d3d34'),1790,968,1.9,lit=False); p.put(rock(220,140,'8d9486',2),480,930,.8,lit=False); p.put(rock(200,130,'8d9486',4),1420,905,.7,lit=False); p.put(reeds(130,'78a050',2,'c8b060'),620,930,.8,lit=False); rays(p,4,'fffbd8',.13,3)
def deep_forest(p):   # trees older than sects
    p.sky('20403e','6fa08a',600); p.haze(420,160,'9cc8a8',.5); trunks(p,(120,330,620,820,1010,1290,1480,1760),540,44,'4a6c62',5); p.haze(470,120,'8cbca0',.5); trunks(p,(60,470,1160,1620,1880),580,84,'34504a',9)
    ground(p,'dirt',560,(86,.7,.5),(.5,.54,.46)); bushes(p,575,'2f5a48',7,17,84); trunks(p,(250,1500),800,170,'2a3f3c',13); bushes(p,820,'2c5442',15,9,96); rays(p,5,'d8f4c8',.12,9)
    for x,y in((520,700),(760,860),(1180,760),(1340,930),(900,640),(1720,900),(380,960)): p.glow+=np.exp(-((np.mgrid[0:H,0:W][1]-x)**2+(np.mgrid[0:H,0:W][0]-y)**2)/90)[...,None]*C('b8ffd0')
    p.put(rock(300,190,'4c625c',3),1700,985,1.1,lit=False); p.put(reeds(190,'3f7052',4,'6a5a48'),560,985,1.0,lit=False)
def beast_garden(p):   # a walled valley for young beasts
    p.sky('8fc4e2','f6f2da'); p.karst([(150,200,360),(520,130,250),(1430,160,320),(1760,240,400)],560,'9db8bc','ebf0e6',81,'86b29a'); p.mist(470,110,'ffffff',.85,3); p.hills(505,110,5,'86b27c','d8e8c8',False,83,560,.5)
    ground(p,'dirt',505,(66,.8,1.04),(1.04,1.0,.9)); w=source('qinghe_upper')[636:764]; p.a[440:544]=rgbof(Image.fromarray(np.concatenate([w[:,120:980],w[:,120:980][:,::-1],w[:,120:320]],1).clip(0,255).astype('uint8')).resize((W,104),Image.LANCZOS)); bushes(p,556,'6ea45c',5,18,60)
    p.house('x_gate',1125,640,.56,GOLD)
    for x,k,c in((230,1,'f0b8c4'),(560,2,'8cc06a'),(1560,3,'f0b8c4'),(1830,4,'8cc06a')): p.put(tree(360,c,k),x,640,.8,lit=False)
    for x in list(range(70,960,148))+list(range(1330,1960,148)): p.put(arch('village/fence'),x,720,.47,lit=False)
    pool(p,520,820,230,42,'6cb8c8','8a8f72'); p.put(lotus(),470,824,.9,lit=False); p.put(lotus(),600,842,.7,lit=False); p.put(reeds(150,'7aa858',3),310,838,.9,lit=False); p.put(arch('village/barrel'),1480,930,.6,lit=False); p.put(arch('village/crate'),1600,935,.7,lit=False); p.put(tree(420,'f2bcc8',5),1800,965,1.2,lit=False)
def rockfall_ravine(p):   # a narrow gorge of falling stone
    p.sky('b8cdd2','ece6d4'); p.karst([(860,170,360),(1090,220,420)],560,'aab4b2','e4e2d6',91,'9ab09c'); p.mist(470,110,'f4f0e4',.8,5); cliff(p,-1,640,520,'a09584','d8d0bc',3); cliff(p,1,1240,1400,'978c7c','d8d0bc',4); p.haze(560,60,'e4dcc8',.5)
    ground(p,'dirt',545,(38,.42,.8),(.86,.86,.82)); cliff(p,-1,330,250,'857a6c','b0a692',7,-10,700); cliff(p,1,1590,1690,'7d7264','b0a692',8,-10,720)
    for x,y,z,k in((420,690,1.0,1),(610,640,.7,2),(1420,660,.9,3),(1290,620,.5,4),(780,840,1.0,5),(1500,900,1.6,6),(340,960,1.7,7),(1240,940,.6,2),(980,700,.4,3)): p.shadow(x,y,100*z); p.put(rock(230,170,'a59a8a',k),x,y,z,lit=False)
    p.put(pine(420,'5a7d62',2),150,720,.6,lit=False); p.put(pine(420,'5a7d62',5),1800,700,.7,lit=False)
    for x,y,z in((960,240,.24),(1040,330,.18),(900,390,.15)): p.put(rock(230,170,'8f8576',5),x,y,z,lit=False)
def thundercloud_cliffs(p):   # above the clouds, where the lightning falls
    p.sky('2e3654','8f8cae'); p.mist(120,150,'454c6e',.95,2); p.mist(60,120,'353c5c',.95,7); bolt(p,560,110,420,4); bolt(p,1500,120,470,9); p.karst([(240,170,330),(620,120,240),(1330,150,300),(1700,220,400)],640,'5d6484','a6a4c0',95,'566a74'); p.mist(610,130,'b4b4cc',.92,5); p.mist(700,150,'c8c8da',.95,11)
    plateau(p,330,1640,740,'8d90a4',3); p.put(pine(440,'3e5e60',3),520,800,1.05,lit=False); p.put(rock(280,190,'7c8098',2),1430,850,1.0,lit=False); p.put(rock(220,150,'7c8098',4),1250,790,.7,lit=False); p.put(spire(420,'757990',2),760,790,.6,lit=False); p.put(bare(320,'3a3c50',4),980,800,.7,lit=False); p.mist(1010,120,'c8c8da',.9,14)
def mistvenom_marsh(p):   # the poisoned edge of the blood marsh
    p.sky('55685a','c2cf9a'); p.disc(1450,180,50,'eef4c0',220); p.hills(470,110,6,'5f7a62','a6b888',False,101,560,.4); p.mist(480,90,'b4c890',.6,3); many(p,bare,(70,260,640,900,1330,1580,1850),548,.85,col='3c4638',leaf='6a7f4e'); p.haze(520,60,'b0c48c',.6)
    ground(p,'dirt',505,(56,.7,.66),(.62,.68,.52))
    for x,y,a,b in((420,640,300,40),(1500,650,330,44),(760,860,360,58),(1660,900,300,60),(150,920,220,44)): pool(p,x,y,a,b,'5f8a62','4a5a40','d4f0a8')
    for x,y,z in((380,642,.9),(1450,654,1.0),(1600,640,.7),(700,868,1.4),(880,850,1.0),(1640,912,1.4)): p.put(lotus(col='6f9a56'),x,y,z,lit=False)
    for x,y,z,k in((170,660,.8,1),(660,650,.7,2),(1250,660,.8,3),(480,930,1.3,4),(1100,950,1.2,5),(1420,960,1.4,1),(1850,980,1.5,2)): p.put(reeds(190,'7f8f4e',k,'7a5236'),x,y,z,lit=False)
    p.put(bare(440,'343c32',6,'627a48'),1770,820,1.2,lit=False); p.mist(720,60,'b4cc88',.4,9); p.mist(1050,110,'a8c47c',.55,12); p.light((.95,1.0,.88))
def blood_pens(p):   # pits where the sect breeds beasts
    p.sky('381a24','b8503c'); p.hills(470,240,5,'52262e','a8483a',True,111,560,.7); p.mist(500,70,'c0604a',.5,4); many(p,bare,(90,1560,1840),540,.8,col='2a1a22'); ground(p,'dirt',505,(4,.6,.44),(.62,.44,.42))
    p.house('b_rooms',330,616,.48,blood); p.house('b_rooms',1700,616,.44,blood)
    for x,y,a,b in((620,820,250,46),(1510,830,280,50)): pool(p,x,y,a,b,'3a1418','6a4a44','a04038')
    for x in list(range(400,900,148))+list(range(1280,1800,148)): p.put(arch('village/fence'),x,770,.47,lit=False,tint=(.62,.5,.5))
    for x in list(range(400,900,148))+list(range(1280,1800,148)): p.put(arch('village/fence'),x,896,.5,lit=False,tint=(.7,.56,.56))
    for x,z in((820,.8),(930,.7)): p.put(cage(),x,632,z,lit=False)
    for x,y,z in((1010,650,.6),(1230,650,.6),(960,960,1.0),(1220,960,1.0)): p.put(brazier(),x,y,z)
    p.put(bare(420,'2a1a22',7),170,960,1.1,lit=False); p.light((.88,.74,.78),'ff7a4a',.45); p.haze(1050,70,'8c2f2c',.4)
def hermits_peak(p):   # an old pine and a stone Go board
    p.sky('86b8de','fbead0'); p.disc(1440,240,62,'fff8dc',280); p.karst([(170,140,280),(430,100,200),(1650,170,320),(1840,110,220)],640,'a9bccb','f0eee6',121,'9cbcb0'); p.mist(590,130,'ffffff',.95,5); p.mist(700,150,'fffaf0',.97,11)
    plateau(p,380,1560,750,'b4aea2',6); p.put(oldpine(),720,816,1.3,lit=False); p.put(board(),1080,862,1.15,lit=False)
    for x,z,k in((950,.42,1),(1220,.44,3)): p.put(rock(200,120,'a49e94',k),x,872,z,lit=False)
    p.put(rock(260,180,'a49e94',4),1430,850,.8,lit=False); p.put(pine(420,'4a7c66',4),1360,800,.6,lit=False); p.mist(1010,120,'ffffff',.92,14)
def spirit_spring(p):   # some years it runs with spirit qi
    p.sky('5f9c94','d4ecd0'); p.haze(420,150,'d8f4dc',.6); trunks(p,(90,330,640,1290,1560,1830),540,56,'5f8276',7); p.haze(480,90,'c8ead0',.5); many(p,tree,(180,500,820,1130,1430,1720),560,.9,col='5b9672',trunk='43524a'); ground(p,'dirt',520,(80,.7,.8),(.8,.88,.8)); bushes(p,536,'4c8a68',5,19,72)
    p.put(rock(420,260,'8a9a94',2),960,690,1.5,lit=False); p.layer(lambda d:d.polygon([(v*K if i%2==0 else v*K) for i,v in enumerate((930,430,975,430,990,560,1000,730,900,730,915,560))],fill=235),'c8fbff'); p.layer(lambda d:d.line([(955*K,436*K),(950*K,724*K)],fill=255,width=8),'ffffff')
    pool(p,960,800,470,96,'5fd0cc','7c8a80'); yy,xx=np.mgrid[0:H,0:W]; p.glow+=np.exp(-(((xx-960)/520)**2+((yy-780)/130)**2))[...,None]*C('58e8e0')*.34
    for x,y,z in((720,812,1.1),(1180,830,1.2),(1260,790,.8)): p.put(lotus(col='6ab08a'),x,y,z,lit=False)
    for x,y,z,k in((470,850,.9,1),(1440,850,1.0,3),(620,912,.6,4),(1310,915,.7,5)): p.put(rock(220,140,'84948c',k),x,y,z,lit=False)
    p.put(trunk_tree(),190,1000,1.0,lit=False); p.put(reeds(180,'5fa070',3,'c8c890'),1560,900,1.1,lit=False); p.put(reeds(180,'5fa070',2,'c8c890'),370,900,1.0,lit=False); rays(p,4,'f0fff0',.12,4)
def trunk_tree(): return tree(520,'4f8c68',4,'3e4a44',1.1)
def qinghe_outskirts(p):   # a rented hut on the edge of the rice fields
    p.sky('a4d0de','f4f0d8'); p.disc(380,160,48,'fff6d4',200); p.hills(420,180,5,'94b8b4','e0eadc',True,131,520,.7); p.hills(480,90,6,'7fa884','d4e2c4',False,133,540,.4)
    for i,x in enumerate(range(1240,1900,96)): p.house(['c_house','c_house2'][i%2],x,470+(i%2)*5,.1,None,(.92,.97,1.0))
    ground(p,'dirt',470,(64,.82,1.04),(1.03,1.0,.92))
    for i in range(4):   # wet rice fields behind
        y=470+i*20; p.layer(lambda d:d.polygon([((60+i*16)*K,y*K),((900-i*10)*K,y*K),((930-i*10)*K,(y+17)*K),((30+i*16)*K,(y+17)*K)],fill=255),['a8d4cc','9cc87a','b0d8d0','8fbf6c'][i]); p.layer(lambda d:d.line([((60+i*16)*K,y*K),((900-i*10)*K,y*K)],fill=255,width=5),'6a8a50')
    p.house('home',620,650,.7); p.put(arch('village/well'),1000,640,.55,lit=False)
    for x in list(range(1330,1960,148)): p.put(arch('village/fence'),x,660,.47,lit=False)
    p.put(tree(380,'74a852',3),1560,644,.9,lit=False); p.put(tree(420,'6a9e4e',2),1770,960,1.4,lit=False); p.put(bamboo(480),160,950,1.1,lit=False); p.put(bamboo(480,seed=4),320,962,.95,lit=False)
    for x in range(480,980,92): p.put(reeds(120,'9cc06a',x,'d8c070'),x,860,.62,lit=False)
    p.put(arch('village/barrel'),1360,930,.6,lit=False)
def willow_woods(p):   # the woods behind Willow Ferry, with boar tracks
    p.sky('aed6d4','f0f4da'); p.hills(400,160,5,'98bcae','dfead6',True,141,520,.5); many(p,tree,range(-30,1960,128),524,.8,col='8cb678',trunk='6a5a4a'); p.haze(490,80,'e8f2d6',.5); many(p,tree,range(30,1960,196),545,1.15,col='6fa256',trunk='5a4a3e')
    ground(p,'dirt',505,(64,.86,.96),(1.0,.97,.88)); bushes(p,522,'68994e',9,19,66); p.put(tree(420,'639a4c',5),200,955,1.6,lit=False); p.put(tree(420,'5c9148',2),1760,965,1.7,lit=False); p.put(rock(210,140,'95988a',3),700,900,.8,lit=False); bushes(p,884,'5f8f4a',21,5,84)
    for x,y in((960,770),(1010,800),(1060,762),(1105,806),(1150,775),(1200,812)):   # tracks
        p.layer(lambda d:[d.ellipse(((x+o)*K,(y)*K,(x+o+11)*K,(y+19)*K),fill=220) for o in(0,15)],'6a4e34')
    p.put(reeds(130,'82a850',2,'c8b060'),1330,860,.9,lit=False)
# ---------------------------------------------------------------- the secret realms
def moss(im):
    """old grey stone with patches of moss, most of it on the roof edges and near the ground; no light in the windows"""
    def f(o,h,red,pale): o[...,1]=(h[...,1]*.34).astype(int); o[...,2]=(h[...,2]*.86).astype(int); o[pale,0]=40; o[pale,1]=26; o[pale,2]=(h[pale,2]*.8).astype(int); w=(h[...,0]>22)&(h[...,0]<44)&(h[...,1]>46)&(h[...,1]<175)&(h[...,2]>195); o[w,0]=112; o[w,1]=60; o[w,2]=(h[w,2]*.3).astype(int)
    im=_walls(im,f); q=np.asarray(im).astype(np.float32).copy(); r=np.random.default_rng(6); n=nd.gaussian_filter(r.normal(0,1,q.shape[:2]),(7,15)); n/=n.std(); m2=nd.gaussian_filter(r.normal(0,1,q.shape[:2]),3); n+=m2/m2.std()*.35
    y=np.arange(q.shape[0])[:,None]/q.shape[0]; m=nd.gaussian_filter((n>1.05-1.5*np.clip((y-.74)/.26,0,1)-.55*(y<.5)).astype(np.float32),.8)[...,None]; v=q[...,:3].mean(-1,keepdims=True)/150; q[...,:3]=q[...,:3]*(1-m)+np.array((104,146,72))*np.clip(v,.12,1.25)*m; return Image.fromarray(q.clip(0,255).astype('uint8'))
def ancient_shrine(p):   # moss-eaten steps climb to a shrine no village claims
    p.sky('5c8478','e4eccb'); p.haze(400,160,'e4f2d2',.55); trunks(p,(120,380,700,1500,1790),530,60,'7a9488',151); p.haze(480,90,'cfe2c0',.5); bushes(p,520,'6d9468',31,20,110); many(p,tree,(40,250,520,1680,1900),550,1.2,col='5c8f58',trunk='4a4a40')
    ground(p,'qinghe_upper',503,(66,.8,.74),(.86,.89,.8)); r=np.random.default_rng(5)
    for _ in range(46):   # moss on the old stones
        x,y=r.uniform(0,W),r.choice([r.uniform(520,640),r.uniform(905,1030)]); w=r.uniform(30,120); p.layer(lambda d:d.ellipse(((x-w)*K,(y-w*.12)*K,(x+w)*K,(y+w*.12)*K),fill=130),'6f9250')
    p.house('x_rooms',1110,640,.66,moss)
    for x in(800,1420): p.put(pillar(),x,646,.9,lit=False)
    trunks(p,(230,1740),770,120,'4c5a4c',157); bushes(p,784,'507f48',11,10,92,(980,1290))
    for x in(930,1330): p.put(pillar(170,True),x,770,.95,lit=False)
    p.put(rock(320,200,'8b9384',3),1500,970,1.0,lit=False); p.put(rock(260,170,'8b9384',5),520,960,.9,lit=False); p.put(reeds(130,'78a050',2,'c8b060'),690,930,.8,lit=False); rays(p,5,'fffbdc',.16,5)
def pillar(h=210,broken=False):
    im,d=canvas(70,h); poly(d,[(8,h-22),(62,h-22),(66,h-4),(4,h-4)],tc('8f9488')); t=[(16,34),(30,20),(40,38),(54,26)] if broken else [(16,30),(54,30)]; poly(d,t+[(56,h-22),(14,h-22)],tc('a3a698')); poly(d,[(40,t[-1][1]+8),(54,t[-1][1]),(56,h-22),(42,h-22)],tc('a3a698',.72),0)
    if not broken: poly(d,[(6,14),(64,14),(58,32),(12,32)],tc('8f9488'))
    for x,y,a in((24,h*.5,12),(34,h*.74,15),(22,h*.86,11)): d.ellipse(((x-a)*3,(y-a*.6)*3,(x+a)*3,(y+a*.6)*3),fill=(104,146,72,255))
    return done(im)
def fallen_abode(p):   # a rockslide half-buried the mouth of an old cave abode
    p.sky('7f98b0','dfe2de'); p.karst([(900,190,380),(1120,150,300)],560,'a2aeb6','dfe2dc',161); p.mist(480,110,'eef0ec',.85,3); cliff(p,-1,560,430,'7f8790','b8bcb8',5); cliff(p,1,1300,1220,'757d88','a8aeb0',6,-10,690)
    ground(p,'dirt',545,(74,.42,.72),(.78,.82,.84)); im,d=canvas(420,470)   # the door
    poly(d,[(10,466),(10,150),(60,60),(140,14),(280,14),(360,60),(410,150),(410,466)],(148,152,158,255),3); poly(d,[(56,466),(56,170),(96,96),(160,60),(260,60),(324,96),(364,170),(364,466)],(96,100,110,255),2.4); poly(d,[(74,466),(74,180),(110,112),(168,78),(209,78),(209,466)],(70,92,104,255),2.4); poly(d,[(211,466),(211,78),(252,78),(310,112),(346,180),(346,466)],(62,82,94,255),2.4)
    for q in(130,150,172): d.ellipse(((210-q*.42)*3,(250-q*.42)*3,(210+q*.42)*3,(250+q*.42)*3),outline=(150,236,240,255),width=6)
    for t in range(8): a=t/8*math.tau; d.line(((210+44*math.cos(a))*3,(250+44*math.sin(a))*3,(210+70*math.cos(a))*3,(250+70*math.sin(a))*3),fill=(150,236,240,255),width=8)
    p.put(done(im),1560,700,.98,lit=False); yy,xx=np.mgrid[0:H,0:W]; p.glow+=np.exp(-(((xx-1560)/170)**2+((yy-480)/170)**2))[...,None]*C('60d8e0')*.42
    for x,y,z,k in((1340,720,1.2,1),(1790,740,1.5,3),(1450,790,.9,4),(1690,800,.8,5),(1240,850,.7,2),(420,730,1.0,6),(560,900,1.3,7),(1580,960,1.4,1)): p.shadow(x,y,100*z); p.put(rock(230,170,'8f969c',k),x,y,z,lit=False)
    p.put(pine(440,'4f7468',3),260,760,.9,lit=False); p.put(pine(440,'4f7468',5),130,960,1.3,lit=False); p.mist(1050,70,'e4e8e6',.6,9)
def blood_altar(p):   # red mist pools over a sunken altar
    p.sky('1c1018','8a2c30'); p.disc(960,190,86,'f09078',320,True); p.hills(470,280,4,'3a1822','8c3034',True,171,560,.7); many(p,bare,(80,260,440,1480,1660,1840),540,1.0,col='22141c'); p.mist(500,90,'a83c3c',.6,4); ground(p,'qinghe_upper',560,(2,.95,.42),(.52,.36,.38))
    for i in range(5):   # the stepped altar
        w=560-84*i; y=720-46*i; p.layer(lambda d:d.polygon([((960-w)*K,y*K),((960+w)*K,y*K),((960+w-26)*K,(y-46)*K),((960-w+26)*K,(y-46)*K)],fill=255),['54323a','5e3840'][i%2]); p.layer(lambda d:d.rectangle(((960-w+26)*K,(y-50)*K,(960+w-26)*K,(y-43)*K),fill=255),'8a5258')
    p.layer(lambda d:d.rectangle((850*K,410*K,1070*K,492*K),fill=255),'3c2028'); p.layer(lambda d:d.rectangle((834*K,398*K,1086*K,416*K),fill=255),'96585c'); im,d=canvas(200,190); flame(d,100,180,170,48); p.put(im.resize((200,190),Image.LANCZOS),960,404,.95)
    for x,y,z in((640,640,.8),(1280,640,.8),(420,760,1.0),(1500,760,1.0)): p.put(brazier(),x,y,z)
    for s_ in(-1,1): p.put(bare(440,'22141c',7+s_),960+s_*760,960,1.2,flip=s_>0,lit=False)
    pool(p,960,850,420,56,'7a1820','4a2a30','e07060'); p.mist(780,50,'a83c40',.3,8); p.light((.9,.74,.8),'ff6a48',.5); p.mist(1050,110,'8c2c34',.6,12)
# ---------------------------------------------------------------- the two towns as still pictures (cards, event scenes)
def town(p,loc,district=None):
    s=open(ROOT+'/project/scripts/core/town.gd').read(); i=s.index('"%s": {'%loc); 
    if district: i=s.index('"%s": {"name"'%district,i)
    t=s[i:i+2600]; p.a[:]=rgbof(Image.open(A+'towns/'+re.search(r'res://art/towns/([a-z_]+)\.jpg',t).group(1)+'.jpg')); sp=t[t.index('"spots"'):]; sp=sp[:sp.index(']],')+2]
    for _,plan,x,y,z in re.findall(r'\["(\w+)", "(\w+)", (\d+), (\d+), ([\d.]+)\]',sp): p.house(plan,float(x),float(y),float(z))
def willow_ferry(p): town(p,'willow_ferry')
def qinghe_city(p):
    town(p,'qinghe_city','market'); p.put(arch('city/stall_red'),1346,936,.86); p.put(arch('city/stall_blue'),1096,936,.8)
PLACES={f.__name__:f for f in (qingxu_sect,xuanji_sect,xuesha_sect,cloudmist_town,puppet_village,wanbao_city,hunters_camp,iron_tusk_hills,forest_edge,deep_forest,beast_garden,rockfall_ravine,thundercloud_cliffs,
    mistvenom_marsh,blood_pens,hermits_peak,spirit_spring,qinghe_outskirts,willow_woods,ancient_shrine,fallen_abode,blood_altar,willow_ferry,qinghe_city)}
if __name__=='__main__':
    out=A+'backdrops'; av=sys.argv[1:]
    if '--out' in av: i=av.index('--out'); out=av[i+1]; del av[i:i+2]
    ANCH.update(json.load(open(PLANS+'anchors.json'))); os.makedirs(out,exist_ok=True)
    for n in av or PLACES:
        p=Pic(sum(map(ord,n))); PLACES[n](p); p.save(n,out); print(n)
