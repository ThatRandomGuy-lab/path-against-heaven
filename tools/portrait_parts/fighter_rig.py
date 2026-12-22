# Clean cut-out of a painted fighting figure (DESIGN/18): parts follow the drawn seams, every joint has a rounded
# overlap, limbs tuck UNDER sleeves, cuffs and collar, and the body behind the arm and hand is rebuilt.
# Every cut that can turn into view is rounded around its joint (shoulder, hip, knee) and hidden cloth is
# inpainted from its neighbours, so no corner or flat block shows when a limb swings.
# rig.json also gets the data the player needs: boot sole points (foot planting), fist centre, resting head tilt, two_hand (two-handed spear).
# figure.json: "belt_edge" = lower belt edge (two points); "under" = painting of the same figure in the same pose with
# panel, tassels and arms removed (path, top row, crotch row, split line between the legs, cuff lines, optional
# "clean"/"erase" polygons). Seat, thighs, cuffs and boots come from it, so later robes use the same method.
# Ends with a self-check of both shoulders against the source painting; exit 1 if it fails.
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
strand=(poly(*J['strands']))&(A.min(2)>150)&(np.ptp(A,axis=2)<46)&(A[...,0]-A[...,2]<12)&~poly(*J['skin_area']); bg|=nd.binary_dilation(strand,iterations=1)&poly(*J['strands'])&~poly(*J['skin_area'])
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
def inpaint(C,hole,known,sig=16):
    """fill `hole` from the nearest `known` pixel, softened, so no flat block shows"""
    idx=nd.distance_transform_edt(~known,return_distances=False,return_indices=True); R=C.copy(); R[hole]=C[idx[0],idx[1]][hole]
    w=nd.gaussian_filter((hole|known).astype(float),sig); S=np.stack([nd.gaussian_filter(R[...,c]*(hole|known),sig)/np.maximum(w,1e-3) for c in range(3)],2)
    out=C.copy(); out[hole]=S[hole]; return out
def cel(C,hole,known,sampling,size=9):
    """fill `hole` the way the art is painted: hard-edged tones carried on from the same column or row, no blur"""
    idx=nd.distance_transform_edt(~known,sampling=sampling,return_distances=False,return_indices=True); R=C.copy(); R[hole]=C[idx[0],idx[1]][hole]
    M_=np.stack([nd.median_filter(R[...,c],size) for c in range(3)],2); out=C.copy(); out[hole]=M_[hole]; return out
ell=lambda c,a,b:((xx-c[0])/a)**2+((yy-c[1])/b)**2<=1
B=A.copy(); jade=np.array(J['robe_dark'],float); cloth=np.array(J['cloth'],float)
under=(nd.binary_dilation(body&(yy<J['belt_y']),iterations=13)&cuff&(yy<J['under_y'])); B[under]=jade
hip=(hand|cuff|ghost)&(poly(M['hip'])|(ghost&poly(M['leg_front'])&(xx<J['hip_edge']))); B[hip]=cloth; body2=body|under|hip
pale=body2&(np.abs(B-cloth).max(2)<34)&~hip   # painted trouser cloth, the source for every trouser patch
# shaded trouser cloth as painted around the patch (light, cool, not the jade robe or skin)
shade=body2&~nd.binary_dilation(hip,iterations=2)&~poly(M['apron'])&(yy>J['belt_bottom'])&(B.sum(2)>300)&(B[...,2]>=B[...,0])&(B[...,1]-B[...,0]<30)
if hip.any(): B=inpaint(B,hip,shade)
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
from scipy.spatial import ConvexHull
def hull(m):
    ys_,xs_=np.where(m); q=np.c_[xs_,ys_]; h=ConvexHull(q); return poly([tuple(q[k]) for k in h.vertices])
# ---- shoulder. The sleeve turns on the largest disc that fits inside the painted sleeve, so its round top looks the
# same at every angle and never rises above the painted shoulder; the shoulder itself stays on the chest as painted.
sp0=P['arm_up_front']; dt=nd.distance_transform_edt(cuff)
score=np.where((np.abs(xx-sp0[0])<=24)&(yy>=sp0[1]-6)&(yy<=sp0[1]+34),dt-.12*np.abs(yy-sp0[1]),-1)
py,px=[int(v) for v in np.unravel_index(score.argmax(),score.shape)]; SR=int(dt[py,px]); P['arm_up_front']=(px,py)
wy=J['waist_y']; (ex0,ey0),(ex1,ey1)=J['belt_edge']
crest=cuff&(yy<py+4)
row=np.where((cuff|body)[py])[0]; sr=row.max()
bez=lambda a,b,c:[tuple((1-t)**2*np.array(a)+2*t*(1-t)*np.array(b)+t*t*np.array(c)) for t in np.linspace(0,1,24)]
curve=bez((sr-1,py),(sr-3,py+(wy-py)*.45),(ex1-4,wy))
behind=poly(curve+[(px-50,wy),(px-50,py)])
under_arm=behind&cuff&~crest; B[crest]=A[crest]; near_robe=body&disc((px-SR,py+SR*2),SR*2)&(A[...,1]>A[...,0]+30)   # the robe tone right beside the arm
B[under_arm|(under&behind)]=np.median(A[near_robe],axis=0) if near_robe.sum()>50 else np.array(J['robe_mid'],float)
B[under_arm&~nd.binary_erosion(behind,iterations=4)&(xx>px)]=INK
chest=((body2&~(cuff&~behind))|crest|under_arm)&~hair&~head&(yy<wy)
# ---- lower body from the "under" painting: the same figure in the same pose with front panel, tassels and arms
# removed (same canvas, boots align), so seat, thighs and cuffs are painted cloth, never patched.
U_=J['under']; uim=Image.open(U_['path']).convert('RGB'); ud=ImageDraw.Draw(uim)
for l in U_.get('erase',[]): ud.polygon([tuple(q) for q in l],fill=tuple(int(v) for v in np.asarray(uim)[4,4]))
U=np.asarray(uim).astype(float)
nr=np.abs(U-U[4,4]).max(2)<16; la,_=nd.label(nr); ids_=np.unique(np.r_[la[0],la[-1],la[:,0],la[:,-1]]); ubg=np.isin(la,ids_[ids_>0])
zz_=nd.sum(nr,la,range(1,la.max()+1)); flat_=nd.uniform_filter(np.ptp(U,axis=2),7)<9
for k_ in 1+np.where(zz_>220)[0]:
    if flat_[la==k_].mean()>.8: ubg|=la==k_
fu=~nd.binary_dilation(ubg,iterations=1); fu=nd.binary_opening(fu,iterations=1)
for poly_ in U_.get('clean',[]):   # small extras in the painting (sash end, pocket line): repainted from the cloth beside them
    h_=poly(poly_)&fu; cloth_=fu&(U.sum(2)>260)&(U[...,2]>=U[...,0])&(U[...,1]-U[...,0]<34)
    U=cel(U,h_,cloth_&~nd.binary_dilation(poly(poly_),iterations=3),(12,1),5)
def line_y(pts): return np.interp(np.arange(W),[q[0] for q in pts],[q[1] for q in pts])[None,:]
split=np.interp(np.arange(H),[q[1] for q in U_['split']],[q[0] for q in U_['split']])[:,None]
cuff_n,cuff_f=line_y(U_['cuff_near']),line_y(U_['cuff_far'])
T=fu&(yy>=U_['top'])&(yy<np.where(xx>=split,cuff_n,cuff_f)+5)
high=yy<U_['crotch']-20   # the legs overlap only above the crotch; below it each keeps to itself
T_near,T_far=T&(xx>=split-np.where(high,30,2)),T&(xx<split+np.where(high,40,2))
hf,hbk=P['thigh_front'],P['thigh_back']
Rn=int((np.where(T[hf[1]])[0].max()-hf[0])*U_.get('hip_round',.74)); Rf=int((hbk[0]-np.where(T[hbk[1]])[0].min())*U_.get('hip_round',.74))
low=55   # below this the thigh is exactly as painted; above, it narrows onto the round hip joint
dn,df=disc(hf,Rn),disc(hbk,Rf)
thigh_n=(T_near&(yy>=hf[1]+low))|(hull(dn|(T_near&(yy>=hf[1]+low)&(yy<hf[1]+low+6)))&T&(yy<hf[1]+low+6))
thigh_f=(T_far&(yy>=hbk[1]+low))|(hull(df|(T_far&(yy>=hbk[1]+low)&(yy<hbk[1]+low+6)))&T&(yy<hbk[1]+low+6))
# no pointed tip of inseam cloth at the crotch: it would hang out as a spike when the legs open
rr=26; se=(np.mgrid[-rr:rr+1,-rr:rr+1]**2).sum(0)<=rr*rr
def blunt(m,inner): o=nd.binary_opening(m,structure=se); return m&(o|~(inner&(yy<U_['crotch']+130)))
thigh_f=blunt(thigh_f,xx>hbk[0]); thigh_n=blunt(thigh_n,xx<hf[0])
belt_line=ey0+(ey1-ey0)*(xx-ex0)/float(ex1-ex0)
# the seat: one convex shape from the belt down around both hip joints, so it never sticks out behind a swung thigh
corners=np.zeros_like(fig)
for cx_,cy_ in ((np.where(T[max(ey0,U_['top']+4)])[0].min()+8,ey0-8),(np.where(T[max(ey1,U_['top']+4)])[0].max()-6,ey1-8)): corners|=disc((int(cx_),cy_),3)
seat=hull(corners|disc(hf,Rn)|disc(hbk,Rf))&T&(yy<=U_['crotch']+10)
band=(yy>=wy-26)&(yy<belt_line)&(xx>=ex0)&(xx<=ex1+10)   # waist and belt, rebuilt behind the arm and hand
trim=band&~fig&nd.binary_closing(fig&band,iterations=8); B[trim]=A[trim]   # white belt trim lost with the backdrop
belt_hole=band&(cuff|hand|ghost); B=cel(B,belt_hole,band&body&~ghost,(20,1),5)
painted=body&~ghost&~hip
robe=painted&(B[...,1]>B[...,0]+28)&(B[...,1]<200)&(yy>=belt_line)&(yy<U_['top']+150)&~poly(M['leg_front'])&~T
top_=((painted|under)&(yy>=wy-26)&(yy<belt_line))|belt_hole|trim
pel=top_|(seat&(yy>=belt_line))|robe
# ---- one smooth back line from armpit to belt, then the seat runs out from under the belt in a curve
xs_=np.arange(W)[None,:]*np.ones((H,1),int)
def right_of(m,y): return int(xs_[y][m[y]].max())
bx=int(np.median([right_of(top_&(xx<=ex1+12),y) for y in range(wy+8,int(ey1)-12) if (top_&(xx<=ex1+12))[y].any()]))
by=int(round(ey1))   # lower belt edge at the back
line_=bez((sr-1,py),(sr-2,py+(wy-py)*.55),(bx,wy+4))+[(bx,by+2)]
ys_=np.arange(py,by+1); xl=np.interp(ys_,[q[1] for q in line_],[q[0] for q in line_])
edge_x=np.full(H,W+1.0); edge_x[ys_]=xl
inside=(xx>px-50)&(xx<=edge_x[:,None])&(yy>=py)&(yy<=by)
beyond=(xx>edge_x[:,None])&(yy>=py)&(yy<belt_line)
new_c=inside&(yy<wy)&~chest&~hair&~head; chest=(chest|new_c)&~beyond
B[new_c]=np.median(B[under_arm],axis=0) if under_arm.any() else jade
new_p=inside&(yy>=wy-26)&(yy<belt_line)&~pel; B=cel(B,new_p,pel&(yy>=wy-26)&(yy<belt_line)&(xx>bx-60),(20,1),5)
pel=(pel|new_p)&~beyond
ink_=Image.new('L',(W,H),0); ImageDraw.Draw(ink_).line(line_,fill=255,width=11,joint='curve')
stroke=(np.asarray(ink_)>0)&(xx>edge_x[:,None]-5)&(xx<=edge_x[:,None])&(yy>=py)&(yy<belt_line)
B[stroke&(chest|pel)]=INK
# seat: from the belt's own width out to the painted hip
y2=by+95; x2=right_of(seat,y2); slope=(right_of(seat,y2+50)-x2)/50.0
flare=bez((bx-2,by-4),(max(bx,x2-slope*48),by+46),(x2,y2))
fx=np.interp(np.arange(H),[q[1] for q in flare],[q[0] for q in flare])[:,None]
over=(xx>fx)&(yy>=by-4)&(yy<y2)&(xx>hf[0])
under_belt=(xx>bx)&(yy>=wy)&(yy<by-4)
seat&=~over; pel&=~(over|under_belt)
# the waist top leans inward, so no corner stays behind when the chest bends over it
lean_x=bx-(wy+4-yy)*.45
pel&=~((yy<wy+4)&(yy>=wy-30)&(xx>lean_x))
B[pel&(yy<wy+4)&(yy>=wy-30)&(xx>lean_x-5)]=INK
# thin hooks left on the chest front where the far arm was cut out
rr=9; dk=(np.mgrid[-rr:rr+1,-rr:rr+1]**2).sum(0)<=rr*rr
front=(xx<px-SR-40)&(yy>py)
chest&=nd.binary_opening(chest,structure=dk)|~front
if J.get('front_trim'):   # front edge of the shirt: what is left of this line is the far sleeve's leftover
    ft=[tuple(q) for q in J['front_trim']]; cut_=poly([(ft[0][0]-90,ft[0][1])]+ft+[(ft[-1][0]-90,ft[-1][1])])
    chest&=~cut_; pel&=~cut_
    ink_=Image.new('L',(W,H),0); ImageDraw.Draw(ink_).line(ft,fill=255,width=9,joint='curve'); B[(np.asarray(ink_)>0)&~cut_&(chest|pel)]=INK
pb=B.copy(); below=seat&(yy>=belt_line); pb[below]=U[below]
edge=below&~nd.binary_erosion(pel,iterations=4)&(xx>hf[0])&(yy<=hf[1]); pb[edge]=INK   # the back line; no ink across cloth
Un=U.copy(); Un[thigh_n&~nd.binary_erosion(thigh_n,iterations=4)&(xx>hf[0]+Rn*.4)&(yy<hf[1]+low)]=INK   # the thigh carries the back line with it
add('pelvis',pel,pb,None,0)
add('chest',chest,B,'pelvis',4)
add('head',head2,hb,'chest',3)
add('hair_back',hair,B,'head',2)
sp,el,wr=P['arm_up_front'],P['arm_lo_front'],P['hand_front']
def arm_set(sfx,off,dark,par,zs,**k):
    up=(cuff&(yy>=sp[1])&((yy<el[1])|disc(el,J['elbow_r'])))|(disc(sp,SR)&cuff); lo=cuff&((yy>el[1]-2)|disc(el,J['elbow_r']))
    C=A
    hnd=nd.binary_dilation(hand,iterations=1)&(hand|cuff); hx=hand|(disc(wr,J['wrist_r'])&poly(M['cuff'])&fig); hh=A.copy(); wrist=hx&~hand; hh[wrist]=J['skin']
    for n,m,src,pa,zi in (('arm_up_'+sfx,up,C,par,zs[0]),('arm_lo_'+sfx,lo,A,'arm_up_'+sfx,zs[1]),('hand_'+sfx,hx,hh,'arm_lo_'+sfx,zs[2])):
        add(n,m,src*(dark if not n.startswith('hand') else min(1.0,dark+.16)),pa,zi,off=off)
arm_set('front',(0,0),1.0,'chest',(7,6,5))
arm_set('back',tuple(J['back_offset']),.78,'pelvis',(-1,-2,-3))
parts['arm_up_back']['attach']={'to':'chest','at':[sp[0]+J['back_offset'][0],sp[1]+J['back_offset'][1]]}
kf,kb=P['shin_front'],P['shin_back']
def boot_of(k,side,line):
    # boot from the under painting, with a round black top that hides inside the trouser cuff
    low_=fu&side&(yy>=line-3)&(yy<H)&~((yy>J['shadow_y'])&(U.min(2)>118)&(np.ptp(U,axis=2)<40))
    xs_=int(np.mean(np.where(low_[int(line[0,int(k[0])])+10])[0][[0,-1]])); row_=np.where(low_[int(line[0,xs_])+10])[0]
    cx_,cy_,a_=(row_.min()+row_.max())/2.0,int(line[0,xs_])+8,(row_.max()-row_.min())/2.0-4
    cap_=ell((cx_,cy_),a_,30)&(yy<cy_)&~low_; bs=U.copy(); bs[cap_]=(26,24,30)
    return low_|cap_,bs
sf,bf=boot_of(kf,xx>=split,cuff_n); sb,bb=boot_of(kb,xx<split,cuff_f)
# the thighs lie over the seat (which is only backing cloth) and under the belt's panel; the boots tuck under the cuffs
add('thigh_front',thigh_n,Un,'pelvis',1); add('shin_front',sf,bf,'thigh_front',-2)
add('thigh_back',thigh_f,U,'pelvis',0); add('shin_back',sb,bb*.92,'thigh_back',-4)
ap=poly(M['apron'])&body2
add('apron',ap&(yy>=belt_line)&~poly(M['tassel']),B,'pelvis',2); ta=poly(M['tassel'])&body2
teal=(B[...,1]>B[...,0]+28)&(B[...,2]>B[...,1]*.72)&(B[...,2]<B[...,1]*1.08)
tm=nd.binary_closing(ta&~teal&(yy>J['belt_bottom']-4),iterations=2); tm=nd.binary_opening(tm,iterations=1)|(tm&(B.max(2)<70))
patch=nd.binary_dilation(tm|(ap&hip),iterations=3)&ap&(yy>=belt_line)
ab=cel(B,patch,ap&teal&~patch,(30,1),7)
parts['apron']['img']=keep(ap&(yy>=belt_line),ab)
add('sash_tail',tm,B,'pelvis',3)
out={}
for n,p in parts.items():
    m0=p['img'][...,3]>0; lb0,c0=nd.label(m0); z0=nd.sum(m0,lb0,range(1,c0+1)); p['img'][...,3]*=np.isin(lb0,1+np.where(z0>=max(z0)*(1.0 if n=='pelvis' or n.startswith(('thigh','shin')) else .12 if n!='sash_tail' else .02))[0])   # no crumbs
    off=p.get('off',(0,0)); a=p['img']; al=Image.fromarray(a[...,3].astype('uint8')).filter(ImageFilter.GaussianBlur(.9)); a[...,3]=np.minimum(np.asarray(al).astype(float)*1.35,255)
    # colour under the soft edge comes from the nearest part pixel, never from the backdrop
    solid=p['img'][...,3]>250; idx=nd.distance_transform_edt(~solid,return_distances=False,return_indices=True); a[...,:3]=a[...,:3][idx[0],idx[1]]
    ys,xs=np.where(a[...,3]>4); x0,x1,y0,y1=xs.min()-2,xs.max()+3,ys.min()-2,ys.max()+3; x0,y0=max(0,x0),max(0,y0)
    Image.fromarray(np.clip(a[y0:y1,x0:x1],0,255).astype('uint8'),'RGBA').save(os.path.join(OUT,n+'.png'))
    base=n.replace('_back','_front') if n.startswith(('arm','hand')) else n; pv=P[base]
    q=dict(parent=p['parent'],z=p['z'],pivot=[pv[0]+off[0],pv[1]+off[1]],origin=[int(x0)+off[0],int(y0)+off[1]],size=[int(x1-x0),int(y1-y0)])
    if 'attach' in p: q['attach']=p['attach']
    out[n]=q
for n in ('shin_front','shin_back'):   # boot sole: toe and heel, in source pixels
    a=np.asarray(Image.open(os.path.join(OUT,n+'.png')))[...,3]>128; o=out[n]['origin']; ys,xs=np.where(a); low=ys>ys.max()-22
    toe,heel=xs[low].min()+6,xs[low].max()-6
    out[n]['sole']=[[int(o[0]+x),int(o[1]+ys[low][np.abs(xs[low]-x)<8].max())] for x in (toe,heel)]
extra=dict(fist=J['fist'],rest=J.get('rest',{}),two_hand=J.get('two_hand',False))
json.dump(dict(name=J['name'],facing='left',**extra,parts=out),open(os.path.join(OUT,'rig.json'),'w'),indent=1); print('wrote',len(out),'parts')
# ---- self-check: assembled at rest, both shoulders must be the painted ones (no puff above the outline, no notch)
def placed(n):
    m=np.zeros((H,W),bool); a=np.asarray(Image.open(os.path.join(OUT,n+'.png')))[...,3]>128; x,y=out[n]['origin']; m[y:y+a.shape[0],x:x+a.shape[1]]=a; return m
rest=np.zeros((H,W),bool)
for n in out:
    if n not in ('arm_up_back','arm_lo_back','hand_back'): rest|=placed(n)
box=(np.abs(xx-px)<=SR+60)&(yy<py+40)&(yy>py-SR-60)&~poly(*J['strands'])   # hair is not the shoulder
cols=[x for x in np.unique(xx[box]) if (fig&box)[:,x].any()]
top=lambda m,x:int(np.argmax(m[:,x])) if m[:,x].any() else H
rise=max(top(fig&box,x)-top(rest&box,x) for x in cols)
notch=max(top(rest&box,x)-top(fig&box,x) for x in cols)
holes=int(nd.binary_opening(fig&box&~rest,iterations=3).sum())
far=int(np.where(placed('arm_up_back').any(1))[0][0])-int(np.where(placed('arm_up_front').any(1))[0][0])
ok=rise<=2 and notch<=6 and holes==0 and far>=0
print('shoulder check %s: rise %d px (max 2), notch %d px (max 6), holes %d px, far shoulder %d px below near'%('OK' if ok else 'FAIL',rise,notch,holes,far))
if os.environ.get('RIG_DEBUG'):
    m=np.asarray(im).copy(); m[fig&box&~rest]=(255,0,255); Image.fromarray(m[int(py-SR-70):int(py+50),int(px-SR-70):int(px+SR+70)]).resize((600,int(600*(SR+120+SR)/(2*SR+140))),0).save(os.environ['RIG_DEBUG'])
    print([(int(x),top(fig&box,x),top(rest&box,x)) for x in cols if abs(top(rest&box,x)-top(fig&box,x))>2][:40],px,py,SR)
if not ok: sys.exit(1)
