# Cuts the parts of the 12 sect people, the beards and the rank robes (DESIGN/27) out of batch 13b. Run from the repo root.
import sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0,'tools/portrait_parts')
from kit_cut import *
import kit_cut
R='art/raw/batch13b_sect_people/%s_0.jpg'
def own_hair(g,id,f,orn=(),low=800,back=False,**k):
    """Hair with its ornaments: orn = polygons around crowns, pins and flowers. They keep their painted colours."""
    p=Pic(R%f); ax=G[g]['ax']; o=np.zeros((H,W),bool)
    for q in orn: o|=poly(q)
    o&=p.solid&~(p.blue&(p.s>.3)); o=nd.binary_closing(o,iterations=2)&p.solid; keep=p.a.copy(); p.spill&=~dil(o,3); p.hair|=o; p.hair|=dil(o,3)&p.solid
    hold=dil(o,2)
    old=kit_cut.to_hair; kit_cut.to_hair=lambda a,m: np.where((o&~((p.h>.5)&(p.h<.74)&(p.s>.2)))[...,None],keep,old(a,m))
    hair(g,id,p,low=low,back=back,**k); kit_cut.to_hair=old
def beard(id,f,area,grow=3):
    """The blue hair below the nose with its ink lines; the lips stay open."""
    p=Pic(R%f); m=poly(area,434)&p.blue; m=nd.binary_closing(m,iterations=3)&poly(area,434); m=dil(m,grow)&poly(area,434)&p.solid
    lips=((p.h<.12)|(p.h>.95))&(p.s>.12)&(p.v>.5); skin=nd.binary_opening(lips,iterations=2); m&=~skin
    lab,c=nd.label(m); sz=nd.sum(m,lab,range(1,c+1)); m=np.isin(lab,1+np.where(sz>120)[0]); m|=nd.binary_fill_holes(m)&(yy>745)&poly(area,434); a=to_hair(p.a,m&(p.h>.13)&(p.h<.6)&(p.v>.3)&(p.s>.05)); ink=m&(p.v<.33); a=np.where(ink[...,None],p.v[...,None]*np.array((180,190,255)),a)
    write('male','beard_'+id,a,nd.gaussian_filter(m.astype(np.float32),1.1))
C=434; F=424
# where the collar is open (neck and chest show), one line down the left side and up the right
NECK=dict(liu=[(326,700),(330,815),(350,860),(360,905),(348,945),(381,951),(384,1000),(417,1010),(424,1062),(445,1062),(450,1005),(484,1000),(487,950),(507,945),(500,890),(520,850),(534,812),(540,700)],
 zhou=[(316,700),(312,788),(332,806),(380,821),(420,852),(432,912),(436,912),(446,850),(480,822),(530,800),(551,784),(548,700)],
 fang=[(326,700),(332,820),(346,862),(386,922),(431,990),(471,930),(511,870),(531,830),(547,780),(547,700)],
 xiao=[(324,700),(330,870),(346,920),(381,985),(431,1057),(440,1057),(480,985),(515,920),(535,870),(540,700)],
 qin=[(318,700),(331,795),(351,850),(401,980),(431,1032),(436,1032),(460,980),(520,850),(546,790),(548,700)],
 xue=[(330,700),(338,780),(346,850),(371,900),(396,929),(430,936),(470,933),(500,900),(515,850),(528,800),(542,700)],
 ku=[(322,700),(336,790),(361,860),(401,930),(429,978),(436,978),(462,930),(482,900),(520,800),(541,757),(546,700)],
 shen=[(322,700),(320,774),(336,789),(380,804),(410,835),(426,872),(430,872),(441,835),(470,805),(510,785),(523,764),(524,700)],
 chi=[(322,700),(324,775),(346,790),(385,810),(415,850),(425,884),(432,884),(445,840),(480,800),(510,780),(522,760),(524,700)],
 inner_m=[(318,700),(312,770),(330,790),(372,810),(410,850),(432,905),(436,905),(456,850),(500,805),(545,782),(556,765),(552,700)],
 inner_f=[(322,700),(318,770),(332,788),(380,812),(412,850),(424,900),(428,900),(440,850),(472,810),(512,788),(526,768),(524,700)],
 elder=[(318,700),(315,768),(335,784),(380,800),(415,840),(430,884),(438,884),(455,830),(500,795),(545,775),(553,760),(552,700)])
def own_robe(g,id,f,top=780,hairy=.35,under=None,tol=42,neck=None):
    """A robe in its own colours: everything below the neck but the open collar and the hair. under = where robe runs on beneath hair."""
    neck=NECK[neck or id]; p=Pic(R%f,tol=tol); ax=G[g]['ax']; hr=(p.h>.5)&(p.h<.70)&(p.s>hairy)&(p.v>.2)&p.solid if hairy else np.zeros((H,W),bool); hr=nd.binary_opening(hr,iterations=2); hr=dil(hr,3)&(dil(p.v<.4,1)|hr)
    a=p.a
    if under is not None:
        z=poly(under,ax)&dil(hr,3); a=fill(a,z,p.solid&~dil(hr,6)&(yy>800)&~poly(neck),2); hr&=~z
    m=p.solid&(yy>np.where(np.abs(xx-ax)<115,740,top))&~poly(neck)&~hr&~(poly(G[g]['head'],ax)&(yy<800))
    if under is not None: m|=z&(yy>top)
    lab,c=nd.label(nd.binary_erosion(m,iterations=2)); sz=nd.sum(m,lab,range(1,c+1)); m&=dil(np.isin(lab,1+np.where(sz>2500)[0]),4)
    write(g,'robe_'+id,a,soft(m)*np.maximum(p.al,z if under is not None else 0))
HAIR=[('male','liu_knot','PP-liu',(),760,False),
 ('male','zhou_crown','PP-zhou',([(330,50),(530,50),(560,170),(300,170)],),1000,'tail'),
 ('male','fang_cap','PP-fang-2',([(320,0),(545,0),(560,185),(310,185)],),760,False),
 ('male','xiao_crown','PP-xiao',([(300,0),(570,0),(560,195),(310,195)],[(140,330),(215,330),(215,470),(140,470)],[(620,330),(700,330),(700,470),(620,470)]),1000,'long'),
 ('male','qin_long','PP-qin',([(300,108),(570,108),(570,180),(300,180)],),1000,'long'),
 ('male','xue_mane','PP-xuelang-5',(),760,False),
 ('male','ku_thorns','PP-kurong',([(140,100),(740,100),(740,400),(640,400),(600,320),(270,320),(230,400),(140,400)],),1000,'long'),
 ('female','shen_bun','PP-shen',([(110,70),(330,70),(330,180),(110,180)],[(500,70),(640,70),(640,180),(500,180)]),760,False),
 ('female','bai_pins','PP-bai',([(300,50),(600,50),(600,190),(300,190)],[(225,220),(310,220),(310,380),(225,380)]),1216,'long'),
 ('female','mei_bun','PP-mei-2',(),760,False),
 ('female','chi_lilies','PP-chiyao-2',([(230,20),(600,20),(600,150),(230,150)],[(130,240),(300,240),(300,480),(130,480)]),1216,'long'),
 ('female','suwan_braid','PP-suwan',(),1216,False)]
ROBES=[('male','liu','PP-liu'),('male','zhou','PP-zhou'),('male','fang','PP-fang-2',dict(hairy=0,top=800)),('male','xiao','PP-xiao'),('male','qin','PP-qin-2',dict(top=770)),('male','xue','PP-xuelang-2',dict(top=740)),('male','ku','PP-kurong-2',dict(under=[(434,780),(300,790),(150,880),(60,960),(60,1216),(434,1216)])),
 ('female','shen','PP-shen'),('female','bai','PP-bai'),('female','mei','PP-mei-2'),('female','chi','PP-chiyao-2')]+[({'m':'male','f':'female'}[g],r,f'RB-{r}-{g}',dict(hairy=0,tol=22,top=800 if g=='m' else 790,neck='elder' if g=='m' and r=='elder' else 'inner_'+g)) for r in ('servant','inner','elder') for g in 'mf']
B=[('full','BD-full-2',[(C,640),(C-60,664),(C-110,640),(C-150,560),(C-180,590),(C-190,720),(C-150,860),(C-60,930),(C,940)]),
 ('long','BD-long-2',[(C,640),(C-60,664),(C-110,640),(C-150,560),(C-180,590),(C-190,720),(C-150,900),(C-60,1190),(C,1200)]),
 ('goatee','BD-goatee',[(C,650),(C-95,650),(C-95,735),(C-70,900),(C,910)]),
 ('moustache','BD-moustache',[(C,650),(C-110,650),(C-110,745),(C,745)]),
 ('fang','PP-fang-2',[(C,650),(C-120,650),(C-120,735),(C-70,900),(C,910)])]
def do(t):
    k,a=t
    if k=='h': own_hair(a[0],a[1],a[2],a[3],a[4],a[5])
    elif k=='r': (own_robe if a[1] in NECK or len(a)>3 else lambda g,i,f: robe(g,i,Pic(R%f)))(*a[:3],**(a[3] if len(a)>3 else {}))
    else: beard(*a)
    return 1
def plain_edge():
    """The left edge of the men's disciple robe shows a white fold: it becomes cloth, so that the shoulder can run on."""
    f='project/art/people/male/robe_disciple.png'; im=np.asarray(Image.open(f)).copy(); a=im.astype(np.float32); z=np.zeros(a.shape[:2],bool); z[:,:70]=True
    s=a[...,:3].max(2)-a[...,:3].min(2); w=z&(a[...,3]>0)&(s<30)&(a[...,:3].min(2)>120); w=dil(nd.binary_opening(w,iterations=1),4)&z&(a[...,3]>0)&(np.arange(a.shape[0])[:,None]>712)
    if w.sum()>50: im[...,:3]=fill(a[...,:3],w,(a[...,3]>200)&~w&(s>40),2).clip(0,255).astype('uint8'); Image.fromarray(im).save(f,optimize=True); print('white fold',w.sum())
if __name__=='__main__':
    plain_edge()
    only=set(sys.argv[1:]); T=[t for t in [('h',a) for a in HAIR]+[('r',a) for a in ROBES]+[('b',a) for a in B] if not only or t[1][1 if t[0]!='b' else 0] in only]
    with ProcessPoolExecutor(4) as ex: print(sum(ex.map(do,T)),'parts cut')
