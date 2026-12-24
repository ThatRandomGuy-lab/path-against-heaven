# Cuts the hairstyles and clothes of playtest 7 (batch17a) with the rules of kit_cut.py. Run from the repo root: [names ...]
import sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0,'tools/portrait_parts')
from kit_cut import *
R='art/raw/batch17a_hair_clothes/%s_0.jpg'; M,F='male','female'
box=lambda a,b,c,d:[(a,b),(c,b),(c,d),(a,d)]
# gender, id, painting, back, ornaments that are not blue
HAIR=[(M,'low_tail','HR-m-low_tail-0',False,[box(584,690,700,816)]),(M,'side_braid','HR-m-side_braid-1',False,[box(596,1090,690,1216)]),(M,'war_braids','HR-m-war_braids-1','long',[box(176,860,240,930),box(630,860,694,930)]),
 (M,'crown_knot','HR-m-crown_knot-1',False,[box(310,0,560,150)]),(M,'jade_crown','HR-m-jade_crown-1','long',[box(330,0,540,150)]),(M,'wolf_tail','HR-m-wolf_tail-1',False,[]),(M,'half_shaved','HR-m-half_shaved-1',False,[]),
 (M,'headband','HR-m-headband-1','tail',[[(206,310),(434,270),(660,310),(664,408),(434,366),(206,408)]]),
 (F,'twin_loops','HR-f-twin_loops-1','long',[box(370,60,480,180)]),(F,'long_braid','HR-f-long_braid-1',False,[box(130,1090,290,1216)]),(F,'crown_braid','HR-f-crown_braid-1','long',[]),(F,'wild','HR-f-wild-1','long',[]),
 (F,'cloud_bun','HR-f-cloud_bun-1',False,[box(190,40,300,200),box(550,40,660,200),box(300,90,550,190)]),(F,'flower_bun','HR-f-flower_bun-1',False,[box(590,400,730,570)]),(F,'low_ribbon','HR-f-low_ribbon-0',False,[box(566,640,740,800)])]
ROBE=[(M,'wanderer','RB-m-wanderer-1'),(M,'hunter','RB-m-hunter-1'),(M,'merchant','RB-m-merchant-0'),(M,'scholar','RB-m-scholar-1'),(M,'fighter','RB-m-fighter-0'),
 (F,'wanderer','RB-f-wanderer-1'),(F,'hunter','RB-f-hunter-1'),(F,'merchant','RB-f-merchant-0'),(F,'scholar','RB-f-scholar-1'),(F,'fighter','RB-f-fighter-0')]
def robe4(g,id,p):
    """Skin is only looked for at the throat, hair only above the collar: leather, gold and dark borders stay whole."""
    q=G[g]; ax=q['ax']; chin=q['chin']; near=np.abs(xx-ax)<118; skin=((p.h<.12)|(p.h>.95))&(p.s>.13)&(p.v>.42)&(np.abs(p.a[...,0]-p.a[...,2])>26)
    throat=near&(yy<chin+(150 if g=='male' else 70)); sk=nd.binary_opening(skin&throat,iterations=2); lab,c=nd.label(sk)
    if c: keep=[i for i in range(1,c+1) if nd.minimum(yy,lab,i)<chin+20]; sk=np.isin(lab,keep)   # skin hangs together with the neck; a gold collar does not
    if id=='merchant': sk&=~((p.s>.42)&(p.h>.08)&(p.h<.17))
    m=p.solid&(yy>chin-46)&~dil(sk,1)&~poly(q['head'],ax)&~(p.blue&(yy<chin+26)&(p.s>.42)); m&=~(near&(yy<chin+4))|(np.abs(xx-ax)>72)
    lab,c=nd.label(nd.binary_erosion(m,iterations=2)); sz=nd.sum(m,lab,range(1,c+1)); m&=dil(np.isin(lab,1+np.where(sz>2500)[0]),4); k=np.pad(m,((0,12),(12,12)),mode='edge'); m=dil(nd.binary_opening(k,iterations=4),3)[:-12,12:-12]&m
    write(g,'robe_'+id,p.a,soft(m)*p.al)
def do(t):
    if len(t)==3: robe4(t[0],t[1],Pic(R%t[2])); return
    g,i,f,back,ex=t; p=Pic(R%f)
    if ex:
        m=np.zeros((H,W),bool)
        for e in ex: m|=poly(e)
        p.hair=p.hair|(m&p.solid&~(p.skin&((p.s<.5)|(p.v>.93)&(p.s<.6)))&~((p.h<.13)&(p.s>.07)&(p.s<.5)&(p.v>.72)&(i=='headband')))
    hair(g,i,p,low=1216,back=back)
if __name__=='__main__':
    w=sys.argv[1:]
    with ProcessPoolExecutor(3) as ex: list(ex.map(do,[t for t in HAIR+ROBE if not w or t[1] in w]))
