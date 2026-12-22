# Takes the stray gems off the painted village figures and writes the settings for fighter_rig.py (same cuts, new source).
# Run from the repo root; writes art/raw/guides/fvillage_<rig>.png and tools/portrait_parts/figures/<rig>_village.json.
import json, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
SRC='art/raw/batch11b_fighters/FVILL-%s_0.jpg'; INK=(20,18,26)
TAILS=dict(m_c1=[[328,470],[404,470],[404,632],[328,604]],f_adult=[[334,482],[406,482],[404,642],[334,616]],f_youth=[[334,484],[406,484],[406,650],[334,622]])
def run(rig):
    im=Image.open(SRC%rig).convert('RGB'); W,H=im.size; a=np.asarray(im).astype(np.float32); h,s,v=np.moveaxis(np.asarray(im.convert('HSV')).astype(np.float32)/255,2,0); bg=a[4,4].copy()
    def poly(p):
        m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon([tuple(q) for q in p],fill=255); return np.asarray(m)>0
    teal=(h>.42)&(h<.53)&(s>.3)&(v>.25); skin=((h<.09)|(h>.96))&(s>.1)&(s<.5)&(v>.75); green=(h>.2)&(h<.44)&(s>.3)
    def near(hole,ok): iy,ix=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True); a[hole]=a[iy,ix][hole]
    def flat(hole,ok,edge=2):   # one calm tone, softly joined
        w=nd.gaussian_filter(hole.astype(np.float32),edge)[...,None]; w=np.where(hole[...,None],np.maximum(w,.85),w*0); a[:]=a*(1-w)+np.median(a[ok],0)*w
    if rig=='m_c1':
        leaf=poly([(418,262),(440,246),(484,242),(502,276),(500,304),(446,320),(430,312),(420,290)]); cream=nd.binary_opening((h>.04)&(h<.17)&(s<.25)&(v>.6),iterations=2); leaf&=~nd.binary_dilation(cream,iterations=11); flat(nd.binary_dilation(leaf,iterations=2),teal&~leaf&poly([(430,310),(500,310),(500,350),(430,350)]))
        yel=poly([(336,240),(372,236),(372,262),(362,346),(344,346)])&(h>.06)&(h<.2)&(s>.28); yel=nd.binary_dilation(yel,iterations=3)&poly([(340,240),(367,236),(366,300),(352,342),(344,342)]); flat(yel,teal&~yel&poly([(315,280),(340,280),(340,360),(315,360)]))
        ch=poly([(386,214),(400,200),(438,190),(452,196),(434,214),(420,236),(410,240),(396,232)])&~skin; flat(nd.binary_dilation(ch,iterations=2)&poly([(388,214),(400,202),(438,192),(446,196),(430,214),(418,236),(410,240),(396,232)]),skin&poly([(388,205),(440,170),(440,200),(400,215)]))
        gem=nd.binary_dilation(poly([(262,452),(304,452),(304,542),(262,542)])&green,iterations=4); left=xx_left(W,H,[(292,452),(290,480),(284,510),(278,542)]); a[gem&left]=bg; near(gem&~left,teal&~gem&poly([(280,440),(310,440),(310,560),(275,560)]))
        im=Image.fromarray(a.clip(0,255).astype('uint8')); d=ImageDraw.Draw(im); d.line([(293,456),(289,485),(283,515),(278,545)],fill=INK,width=5,joint='curve')
    elif rig=='f_adult':
        ch=poly([(394,254),(408,242),(440,238),(450,246),(424,266),(416,276),(404,272)])&~skin; flat(nd.binary_dilation(ch,iterations=2)&poly([(398,254),(410,243),(440,239),(446,246),(424,264),(414,276),(405,270)]),skin&poly([(400,215),(440,215),(436,238),(404,242)]))
        a[poly([(478,424),(498,424),(496,482),(488,502),(461,502),(459,472),(466,450)])]=bg; im=Image.fromarray(a.clip(0,255).astype('uint8')); d=ImageDraw.Draw(im); d.line([(464,453),(459,464),(457,474),(458,496)],fill=INK,width=5,joint='curve')
    im.save(f'art/raw/guides/fvillage_{rig}.png'); J=json.load(open(f'tools/portrait_parts/figures/{rig}.json')); J['name']=rig+'_village'; J['source']=f'art/raw/guides/fvillage_{rig}.png'
    J['masks']['tassel']=TAILS[rig]
    json.dump(J,open(f'tools/portrait_parts/figures/{rig}_village.json','w'),indent=1)
def xx_left(W,H,line):
    yy,xx=np.mgrid[0:H,0:W]; ys=[p[1] for p in line]; xs=[p[0] for p in line]; return xx<np.interp(yy,ys,xs)
if __name__=='__main__': [run(r) for r in ('m_c1','f_adult','f_youth')]
