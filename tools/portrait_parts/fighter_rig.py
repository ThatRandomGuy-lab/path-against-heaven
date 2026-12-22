# Clean cut-out of a painted fighting figure (DESIGN/18): parts follow the drawn seams, every joint has a rounded
# overlap, limbs tuck UNDER sleeves, cuffs and collar, and the body behind the arm and hand is rebuilt.
# Usage: fighter_rig.py <figure.json> <out_dir>   (figure.json: source, pivots, polygons; see figures/)
import json, os, sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
J=json.load(open(sys.argv[1])); OUT=sys.argv[2]; os.makedirs(OUT,exist_ok=True)
im=Image.open(J['source']).convert('RGB'); W,H=im.size; yy,xx=np.mgrid[0:H,0:W]; INK=(20,18,26)
d=ImageDraw.Draw(im)
for p in J.get('paint',[]): d.polygon([tuple(q) for q in p['poly']],fill=tuple(p['fill']))
for l in J.get('lines',[]): d.line([tuple(q) for q in l['pts']],fill=INK,width=l.get('w',5),joint='curve')
A=np.asarray(im).astype(float)
def poly(*ps):
    m=Image.new('L',(W,H),0); q=ImageDraw.Draw(m)
    for p in ps: q.polygon([tuple(c) for c in p],fill=255)
    return np.asarray(m)>0
disc=lambda p,r:(xx-p[0])**2+(yy-p[1])**2<=r*r
# ---- figure mask: backdrop reached from the border, enclosed pockets, floor shadow
ref=A[4,4]; near=np.abs(A-ref).max(2)<16; lab,_=nd.label(near); ids=np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]); bg=np.isin(lab,ids[ids>0])
z=nd.sum(near,lab,range(1,lab.max()+1)); flat=nd.uniform_filter(np.ptp(A,axis=2),7)<9
for i in 1+np.where(z>220)[0]:
    m=lab==i
    if flat[m].mean()>.8: bg|=m
sh=(yy>J['shadow_y'])&(A.min(2)>118)&(np.ptp(A,axis=2)<40)&(A[...,2]>=A[...,0]); lab2,_=nd.label(sh); zz=nd.sum(sh,lab2,range(1,lab2.max()+1)); bg|=np.isin(lab2,1+np.where(zz>400)[0])
strand=(poly(*J['strands']))&(A.min(2)>150)&(np.ptp(A,axis=2)<46)&~poly(*J['skin_area']); bg|=nd.binary_dilation(strand,iterations=1)&poly(*J['strands'])&~poly(*J['skin_area'])
bg|=poly(*J.get('erase',[])) if J.get('erase') else False
if J.get('erase_pale'): bg|=nd.binary_dilation(poly(*J['erase_pale'])&(A.min(2)>140),iterations=2)&poly(*J['erase_pale'])
fig=~nd.binary_dilation(bg,iterations=1)
fig=nd.binary_opening(fig,iterations=1); L3,_=nd.label(fig); s3=nd.sum(fig,L3,range(1,L3.max()+1)); fig=np.isin(L3,1+np.where(s3>60)[0])
P={k:tuple(v) for k,v in J['pivots'].items()}; M=J['masks']
arm=poly(M['arm'])&fig; hand=poly(M['hand'])&fig&~poly(M['cuff']); cuff=(poly(M['arm'])|poly(M['cuff']))&fig&~hand
back=poly(M['back_arm'])&fig
ghost=nd.binary_dilation(poly(M['hand']),iterations=J.get('hand_ghost',9))&fig&~cuff&~poly(M['apron'])   # the fist's outline on the hip
body=fig&~cuff&~hand&~back&~ghost
# ---- rebuild what the arm and hand hid
B=A.copy(); jade=np.array(J['robe_dark'],float); cloth=np.array(J['cloth'],float)
under=(nd.binary_dilation(body&(yy<J['belt_y']),iterations=13)&cuff&(yy<J['under_y'])); B[under]=jade
hip=(hand|cuff|ghost)&(poly(M['hip'])|(ghost&poly(M['leg_front'])&(xx<J['hip_edge']))); B[hip]=cloth; body2=body|under|hip
rim=body2&~nd.binary_erosion(body2,iterations=4)&(under|hip); B[rim]=INK
def keep(m,src): r=np.zeros((H,W,4)); r[...,:3]=src; r[...,3]=np.where(m,255,0); return r
parts={}
def add(n,m,src,parent,zi,**k): parts[n]=dict(img=keep(m,src),parent=parent,z=zi,**k)
def limb(m,src,joint,r,above,fill=None):
    """the part of limb m on one side of the joint, plus a round cap of the limb around the joint"""
    n=np.array(above,float); side=((xx-joint[0])*n[0]+(yy-joint[1])*n[1])>0
    return m&(side|disc(joint,r))
hair=poly(M['hair_back'])&body2; head=(poly(M['head'])&body2&~hair)
neck=poly(M['neck'])&~head; hb=B.copy(); hb[neck]=J['neck']; head2=head|neck
tie=disc(P['hair_back'],J['hair_r'])&poly(M['head'])&body2; hair|=tie&(xx>P['hair_back'][0]-4); hair=nd.binary_dilation(hair,iterations=9)&body2&poly(*J['strands'])   # tucked under the head piece
chest=body2&~hair&~head&(yy<J['waist_y']); pel=body2&~chest&~hair&~head&(yy>J['waist_y']-26)&(yy<J['hip_y']+10)
chest_b=chest
pel|=body2&~head&~hair&(yy>=J['waist_y']-26)&(yy<J['waist_y'])
legs=body2&(yy>J['hip_y']-70); fl=legs&poly(M['leg_front']); bl=legs&poly(M['leg_back'])&~fl
ap=poly(M['apron'])&body2; pb=B.copy(); pb[ap&(yy>J['belt_bottom'])]=cloth*.80
hf0,hb0=P['thigh_front'],P['thigh_back']; low=(yy>J['hip_round_y'])&~ap; pel&=~(low&~(disc(hf0,J['hip_r'])|disc(hb0,J['hip_r'])))
kf,kb,hf,hbk=P['shin_front'],P['shin_back'],P['thigh_front'],P['thigh_back']
add('pelvis',pel,pb,None,0)
add('chest',chest_b,B,'pelvis',4)
add('head',head2,hb,'chest',3)
add('hair_back',hair,B,'head',2)
sp,el,wr=P['arm_up_front'],P['arm_lo_front'],P['hand_front']
def arm_set(sfx,off,dark,par,zs,**k):
    up=cuff&((yy<el[1])|disc(el,J['elbow_r'])); lo=cuff&((yy>el[1]-2)|disc(el,J['elbow_r']))
    hnd=nd.binary_dilation(hand,iterations=1)&(hand|cuff); hx=hand|(disc(wr,J['wrist_r'])&poly(M['cuff'])&fig); hh=A.copy(); wrist=hx&~hand; hh[wrist]=J['skin']
    for n,m,src,pa,zi in (('arm_up_'+sfx,up,A,par,zs[0]),('arm_lo_'+sfx,lo,A,'arm_up_'+sfx,zs[1]),('hand_'+sfx,hx,hh,'arm_lo_'+sfx,zs[2])):
        add(n,m,src*dark,pa,zi,off=off); 
arm_set('front',(0,0),1.0,'chest',(7,6,5))
arm_set('back',tuple(J['back_offset']),.74,'pelvis',(-1,-2,-3))
parts['arm_up_back']['attach']={'to':'chest','at':[sp[0]+J['back_offset'][0],sp[1]+J['back_offset'][1]]}
lb=B.copy(); lb[ap]=cloth*.86
def leg(m,k,h,r,cy):
    th=m&(yy<cy)&((yy>h[1])|disc(h,r)); boot=body2&m&(yy>cy-34); bs=lb.copy(); bs[boot&(yy<cy)]=(26,24,30)
    slim=boot&((yy>=cy)|(np.abs(xx-k[0])<J['boot_half'])); return th,slim,bs
tf,sf,bf=leg(fl,kf,hf,J['hip_r'],J['cuff_front_y']); tb,sb,bb=leg(bl,kb,hbk,J['hip_r'],J['cuff_back_y'])
add('thigh_front',tf,lb,'pelvis',1); add('shin_front',sf,bf,'thigh_front',0)
add('thigh_back',tb,lb*.9,'pelvis',-2); add('shin_back',sb,bb*.92,'thigh_back',-3)
add('apron',ap&(yy>J['belt_bottom']-4)&~poly(M['tassel']),B,'pelvis',2); ta=poly(M['tassel'])&body2
ab=B.copy(); f=ta&(yy>J['belt_bottom']-4); ab[f]=J['robe_mid']; parts['apron']['img']=keep(ap&(yy>J['belt_bottom']-4),ab)
tm=ta&((B.min(2)>112)|(B.max(2)<34)); tm=nd.binary_closing(tm,iterations=1); add('sash_tail',tm,B,'pelvis',3)
out={}
for n,p in parts.items():
    m0=p['img'][...,3]>0; lb0,c0=nd.label(m0); z0=nd.sum(m0,lb0,range(1,c0+1)); p['img'][...,3]*=np.isin(lb0,1+np.where(z0>=max(z0)*(.12 if n!='sash_tail' else .02))[0])   # no crumbs
    off=p.get('off',(0,0)); a=p['img']; al=Image.fromarray(a[...,3].astype('uint8')).filter(ImageFilter.GaussianBlur(.9)); a[...,3]=np.minimum(np.asarray(al).astype(float)*1.35,255)
    # colour under the soft edge comes from the nearest part pixel, never from the backdrop
    solid=p['img'][...,3]>250; idx=nd.distance_transform_edt(~solid,return_distances=False,return_indices=True); a[...,:3]=a[...,:3][idx[0],idx[1]]
    ys,xs=np.where(a[...,3]>4); x0,x1,y0,y1=xs.min()-2,xs.max()+3,ys.min()-2,ys.max()+3; x0,y0=max(0,x0),max(0,y0)
    Image.fromarray(np.clip(a[y0:y1,x0:x1],0,255).astype('uint8'),'RGBA').save(os.path.join(OUT,n+'.png'))
    base=n.replace('_back','_front') if n.startswith(('arm','hand')) else n; pv=P[base]
    q=dict(parent=p['parent'],z=p['z'],pivot=[pv[0]+off[0],pv[1]+off[1]],origin=[int(x0)+off[0],int(y0)+off[1]],size=[int(x1-x0),int(y1-y0)])
    if 'attach' in p: q['attach']=p['attach']
    out[n]=q
json.dump(dict(name=J['name'],facing='left',parts=out),open(os.path.join(OUT,'rig.json'),'w'),indent=1); print('wrote',len(out),'parts')
