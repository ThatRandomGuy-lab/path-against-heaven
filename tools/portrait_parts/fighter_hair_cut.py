# Cuts the painted hair sheets (fighter_hair_guide.py) into heads and hanging hair for every human rig, disciple's robe and
# village clothes alike, and writes them into rig.json as "hair". Run from the repo root: fighter_hair_cut.py <rigs dir>
import json, os, sys, numpy as np
sys.path.insert(0,'tools/portrait_parts')
from fighter_hair_guide import *
from scipy import ndimage as nd
OUT=sys.argv[1] if len(sys.argv)>1 else 'project/art/rigs'; SRC='art/raw/batch11b_fighters/FHAIR-%s_0.jpg'; W,H=832,1216
HANG=dict(half_up='long',long_loose='long',wild='mane',side_braid='braid',bun_half='long',wavy='waves')
MOVE=dict(long=(-4,24),mane=(-6,30),braid=(10,72),waves=(-6,24)); TOP=dict(long=(150,178),mane=(150,176),braid=(186,198),waves=(150,178))   # shift on the figure; rows where the hair fades in under the head
def key(c):
    """green backdrop to alpha, green light taken off the edge"""
    a=np.asarray(c).astype(np.float32); ex=a[...,1]-np.maximum(a[...,0],a[...,2]); bgc=np.median(a[ex>70],0); d=np.abs(a-bgc).max(2); lab,_=nd.label((ex>45)&(d<70)); sz=nd.sum(np.ones_like(ex),lab,range(1,lab.max()+1)); back=np.isin(lab,1+np.where(sz>60)[0])
    soft=nd.binary_dilation(back,iterations=3); al=np.where(back,0,np.where(soft,np.clip(1-(ex-8)/60,0,1),1)); m=soft|nd.binary_dilation(back,iterations=6); a[...,1]=np.where(m,np.minimum(a[...,1],np.maximum(a[...,0],a[...,2])),a[...,1]); return a,al
def blues(a):
    """purple light in the hair becomes hair blue, or the game could not recolour it"""
    im=np.asarray(Image.fromarray(a.clip(0,255).astype('uint8')).convert('HSV')).copy(); h=im[...,0]; m=(h>172)&(h<236)&(im[...,1]>48)&(im[...,2]<215); im[...,0]=np.where(m,158,h); im[...,1]=np.where(m,np.maximum(im[...,1],150),im[...,1])
    return np.where(m[...,None],np.asarray(Image.fromarray(im,'HSV').convert('RGB')).astype(np.float32),a)
def follow(c,edge,t0,rows=74):
    """hanging hair starts as wide as the head's own hair and widens on the way down"""
    o=c.copy()
    for y in range(t0-4,t0+rows):
        xs=np.where(c[y,:,3]>90)[0]
        if len(xs)<8: continue
        l,rr=xs[0],xs[-1]; t=np.clip((y-t0)/rows,0,1); t=t*t*(3-2*t); want=min(rr,edge+(rr-edge)*t); k=(want-l)/(rr-l); x=np.arange(W); q=l+(x-l)/max(k,.2)
        for i in range(4): o[y,:,i]=np.where(x<l-6,c[y,:,i],np.interp(q,x,c[y,:,i]))
    return o
def put(a,al,o):
    """cell -> figure coordinates at the rig's own size"""
    w,h=int(CW/K),int(CH/K); p=np.dstack([a*al[...,None],al*255]).clip(0,255).astype('uint8'); q=np.asarray(Image.fromarray(p,'RGBA').convert('RGBa') if 0 else Image.merge('RGBA',[Image.fromarray(p[...,i]).resize((w,h),Image.LANCZOS) for i in range(4)])).astype(np.float32)
    A=q[...,3:]/255; rgb=np.where(A>.02,q[...,:3]/np.maximum(A,.02),0).clip(0,255); C=np.zeros((H+200,W+200,4),np.float32); x,y=o; C[y+100:y+100+h,x+100:x+100+w]=np.dstack([rgb,A*255]); return C[100:100+H,100:100+W]
def trim(c): ys,xs=np.where(c[...,3]>6); return xs.min(),ys.min(),xs.max()+1,ys.max()+1
def save(c,path): b=trim(c); Image.fromarray(c[b[1]:b[3],b[0]:b[2]].round().astype('uint8'),'RGBA').save(path,optimize=True); return dict(origin=[int(b[0]),int(b[1])],size=[int(b[2]-b[0]),int(b[3]-b[1])])
def run(rig):
    dy=RIGS[rig]; sh=Image.open(SRC%rig).convert('RGB'); J=json.load(open(f'tools/portrait_parts/figures/{rig}.json')); line=Image.new('L',(W,H),0); ImageDraw.Draw(line).polygon([tuple(p) for p in J['masks']['head']],fill=255); above=np.asarray(line)>0; yy,xx=np.mgrid[0:H,0:W]
    above|=(yy<J['pivots']['head'][1]-30); P={}
    for i,(k,st) in enumerate(cells(rig)):
        if not st: continue
        a,al=key(sh.crop((i%4*CW,i//4*CH,i%4*CW+CW,i//4*CH+CH))); o=(HEAD0[0],HEAD0[1]+dy) if k=='head' else (BACK0[0]+MOVE[st][0],BACK0[1]+dy+MOVE[st][1])
        if k=='head':
            hs=np.asarray(Image.fromarray(a.astype('uint8')).convert('HSV')).astype(np.float32)/255; ear=(hs[...,0]>.06)&(hs[...,0]<.15)&(hs[...,1]>.5)&(hs[...,2]>.6)
            if rig=='f_youth': ear[:CH//3]=False; ear=nd.binary_dilation(ear,iterations=3); a[ear]=(250,222,208)   # no earrings
        a=blues(a); c=put(a,al,o); hh=np.asarray(Image.fromarray(c[...,:3].astype('uint8')).convert('HSV')).astype(np.float32)/255; blue=(hh[...,0]>.55)&(hh[...,0]<.75)&(hh[...,1]>.25)
        if k=='head': blue=nd.binary_dilation(blue,iterations=3)&(xx>395); c[...,3]*=(above|blue); thin=c[...,3]>60; crown=yy<J['pivots']['head'][1]-128; n=0 if 'bun' in st or 'knot' in st or st=='half_up' else 5 if rig=='f_youth' else 2; c[...,3]*=~crown|nd.binary_dilation(nd.binary_opening(np.pad(thin,8,mode='edge'),iterations=n) if n else np.pad(thin,8),iterations=n+1)[8:-8,8:-8]
        lab,n=nd.label(c[...,3]>20); s=nd.sum(c[...,3]>20,lab,range(1,n+1)); c[...,3]*=np.isin(lab,1+np.where(s>s.max()*.1)[0]); P[(k,st)]=c
    for name in (rig,rig+'_village'):
        d=f'{OUT}/{name}'; R=json.load(open(d+'/rig.json')); h=R['parts']['head']; own=np.zeros((H,W,4),np.float32); im=np.asarray(Image.open(d+'/head.png').convert('RGBA')); ox,oy=h['origin']; own[max(oy,0):oy+im.shape[0],ox:ox+im.shape[1]]=im[max(-oy,0):]
        jv=np.asarray(line)>0; neck=own.copy(); neck[...,3]*=~nd.binary_erosion(jv|(yy<h['pivot'][1]-30),iterations=3); os.makedirs(d+'/hair',exist_ok=True); R['hair']={}
        for st in STYLES[rig[0]]:
            c=P[('head',st)].copy(); q=np.asarray(Image.fromarray(c[...,:3].astype('uint8')).convert('HSV')); qo=np.asarray(Image.fromarray(own[...,:3].astype('uint8')).convert('HSV')); hb=lambda v: (v[...,0]>140)&(v[...,0]<192)&(v[...,1]>64)
            py=h['pivot'][1]; throat=(yy>py-8-(xx-390)*.5)&(xx>380)&(xx<480)&~nd.binary_dilation(hb(q)&(c[...,3]>60),iterations=2)&(own[...,3]>200)&~nd.binary_dilation(hb(qo),iterations=2); c=np.where(throat[...,None],own,c)   # every outfit keeps its own neck and collar
            A=c[...,3:]/255; B=neck[...,3:]/255; o=A+B*(1-A); rgb=(c[...,:3]*A+neck[...,:3]*B*(1-A))/np.maximum(o,1e-3); 
            if 'village' in name and rig!='f_youth':   # open collars: nothing of the uniform's collar may stay on the throat
                z=(yy>py-14-(xx-390)*.5)&(xx>384)&(xx<476)&(yy<py+40); hv=np.asarray(Image.fromarray(rgb.clip(0,255).astype('uint8')).convert('HSV')); skin=((hv[...,0]<20)|(hv[...,0]>245))&(hv[...,1]>18)&(hv[...,1]<130)&(hv[...,2]>185); hair=nd.binary_dilation(nd.binary_opening(hb(hv)&(hv[...,2]>66),iterations=1),iterations=2)
                z&=~hair&(o[...,0]>.05); tone=np.percentile(rgb[z&skin&(yy<py-4)],45,axis=0); w=nd.gaussian_filter(z.astype(np.float32),.8)[...,None]*z[...,None]; rgb=rgb*(1-w)+tone*w   # one calm tone
            e=dict(head=save(np.dstack([rgb,o*255]),f'{d}/hair/{st}.png'),back=None)
            if st in HANG:
                k=HANG[st]; t=TOP[k][0]+dy; edge=np.where(P[('head',st)][t+6:t+20,:,3].max(0)>120)[0].max(); b=P[('back',k)]; b=b.copy() if k=='braid' else follow(b,edge,t); b[...,3]*=np.clip((yy-t)/(TOP[k][1]-TOP[k][0]),0,1)
                e['back']=dict(pivot=[452,t+6],**save(b,f'{d}/hair/{st}_back.png'))
            R['hair'][st]=e
        json.dump(R,open(d+'/rig.json','w'),indent=1)
if __name__=='__main__': [run(r) for r in RIGS]
