from PIL import Image, ImageFilter, ImageChops, ImageEnhance
import numpy as np, sys, os, glob
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..','..')); P=R+'/project/art/scene/'; O=os.path.join(R,'art','raw','one_look')+'/'; os.makedirs(O,exist_ok=True)
W,H=1920,1080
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
    def save(s,n): s.im.save(O+n+'.jpg',quality=93)
