# One clean pair of women's ears for every face (DESIGN/22): the median of all paintings, with the loose strand painted out by hand.
# Writes art/raw/guides/ears_female.png. Run from the repo root before kit_cut.py.
import sys, glob
sys.path.insert(0,'tools/portrait_parts')
from kit_cut import *
Z=4   # painted at four times the size
def patch(im,x0,strand,skin,lines):
    """strand = [(points, width)] to remove, in raw pixels; skin = the colour that replaces it; lines = [(points, width, colour)] to draw again."""
    b=(x0,440,x0+130,680); c=im.crop(b).resize((130*Z,240*Z),Image.LANCZOS); a=np.asarray(c).astype(np.float32); t=lambda P:[((x-x0)*Z,(y-440)*Z) for x,y in P]
    m=Image.new('L',c.size,0)
    for P,w in strand: ImageDraw.Draw(m).line(t(P),fill=255,width=round(w*Z),joint='curve')
    m=np.asarray(m)>0; v=a.max(2)/255; r=a[...,0]-a[...,2]; ok=~nd.binary_dilation(m,iterations=2)&(v>.72)&(r>25)
    iy,ix=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True); f=np.dstack([nd.gaussian_filter(a[iy,ix][...,i],5) for i in range(3)]); k=nd.gaussian_filter(m.astype(np.float32),1.2)[...,None]; a=a*(1-k)+f*k
    c=Image.fromarray(a.clip(0,255).astype('uint8')); d=ImageDraw.Draw(c)
    for P,w,col in lines:
        q=np.array(t(P),float); s=np.linspace(0,len(q)-1,120); from scipy.interpolate import CubicSpline; cs=CubicSpline(range(len(q)),q)(s)
        for i,(x,y) in enumerate(cs): e=min(i,119-i)/14; R=w*Z/2*min(1,.55+.45*e); d.ellipse((x-R,y-R,x+R,y+R),fill=col)
    im.paste(c.resize((130,240),Image.LANCZOS),b[:2]); return im
if __name__=='__main__':
    fs=[f for b in ('batch10a_people_kit','batch11a_people_kit2','batch12a_ageing_test','batch12c_ageing_women','batch12d_ageing_repaints') for f in glob.glob(f'art/raw/{b}/*-f-*_0.jpg')]
    fs=[f for f in fs if not any(b in f for b in ('base','tied-0','braid','long','bunhalf','high','wavy'))]   # all with the ears free
    im=Image.fromarray(np.median(np.stack([np.asarray(Image.open(f).convert('RGB')) for f in fs]),0).astype('uint8')); INK=(28,16,18); BR=(70,30,28)
    L=lambda P:[(184+x/3,440+y/3) for x,y in P]; R=lambda P:[(539+(x-375)/3,440+y/3) for x,y in P]
    im=patch(im,184,[(L([(176,296),(163,345),(146,392),(128,440),(116,478)]),8.5)],None,[(L([(86,384),(108,418),(130,452),(152,486),(176,512)]),3,INK),(L([(139,300),(134,345),(134,372),(160,400),(204,440)]),2.2,BR)])
    im=patch(im,536,[(R([(560,290),(578,338),(598,385),(616,432),(628,474)]),8.5)],None,[(R([(668,352),(648,392),(626,428),(602,466),(578,502)]),3,INK),(R([(592,290),(594,330),(584,366),(566,400),(546,438)]),2.2,BR)])
    im.save('art/raw/guides/ears_female.png')
