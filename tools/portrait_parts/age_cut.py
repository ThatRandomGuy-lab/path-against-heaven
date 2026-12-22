# Cuts the older looks and the missing youth faces (DESIGN/26) out of their paintings. Usage: age_cut.py [m_calm_old ...]
import sys, glob, os
sys.path.insert(0,'tools/portrait_parts')
from concurrent.futures import ProcessPoolExecutor
from kit_cut import *
PICK={'f_proud_middle':'AGE-f-proud-middle-3','f_gentle_middle':'AGE-f-gentle-middle-3','f_plain_middle':'AGE-f-plain-middle-3','f_plain_old':'AGE-f-plain-old-3'}   # face -> painting, where a repaint replaced the first one
def find(k):
    g,n,st=k.split('_'); f=PICK.get(k,f'AGE-{g}-{n}-{st}'); return glob.glob(f'art/raw/batch12*/{f}_0.jpg')[0]
def brows(im):
    """Old faces have grey eyebrows: the dark strokes above the eyes become light."""
    a=np.asarray(im).astype(np.float32); m=np.zeros(a.shape[:2],bool); m[392:486,236:404]=1; m[392:486,464:634]=1; v=a.max(2); d=m&(v<120)
    lab,c=nd.label(nd.binary_closing(d,iterations=2)); sz=nd.sum(d,lab,range(1,c+1)); big=np.isin(lab,1+np.where(sz>500)[0])&d; k=nd.gaussian_filter(big.astype(np.float32),1)[...,None]
    grey=np.repeat((118+v*.75)[...,None],3,2)*np.array((1,1,1.02)); return Image.fromarray((a*(1-k)+grey*k).clip(0,255).astype('uint8'))
# thin painted hairs and lines that do not belong: strokes through them, wiped with the colour beside them
WIPE={'m_gentle_youth':[[(550,300),(562,340),(574,385),(577,415),(573,445),(566,470),(558,490)],[(234,560),(240,582),(252,600),(270,614),(300,624)],[(630,560),(622,585),(606,608),(586,618),(568,624)]],
 'f_gentle_mature':[[(355,328),(352,352),(357,380),(368,398),(384,410)]],
 'f_plain_youth':[[(382,342),(368,368),(362,400),(368,430),(392,470)],[(458,342),(468,370),(469,398),(463,424),(446,452)],[(628,532),(620,570),(606,598),(580,618),(545,634)],[(264,590),(284,616),(308,636)]],
 'm_sharp_mature':[[(446,436),(455,424),(474,404),(496,394),(522,388)],[(589,385),(594,430)]]}
HALF={'m_sharp_youth':94,'m_gentle_youth':94}   # half the width of the neck, where the collar has the colour of skin
def brown(im):
    """One old woman was painted with green eyes: brown like all the others, or the cutter does not find them."""
    a=np.asarray(im).astype(np.float32); m=np.zeros(a.shape[:2],bool)
    for x in IRIS['female'][1]: m|=(xx-x)**2+(yy-IRIS['female'][0])**2<26**2
    v=a.max(2); g=m&(a[...,1]>a[...,0]+8)&(v>45); k=nd.gaussian_filter(g.astype(np.float32),.8)[...,None]; b=np.dstack([v*1.25,v*.72,v*.42]); return Image.fromarray((a*(1-k)+b*k).clip(0,255).astype('uint8'))
def wipe(im,lines):
    d=Image.new('L',im.size,0)
    for l in lines: ImageDraw.Draw(d).line(l,fill=255,width=13)
    m=np.asarray(d)>0; a=np.asarray(im).astype(np.float32); v=a.max(2); med=nd.median_filter(v,size=25); thin=dil(m&((med-v>10)|(a[...,2]>a[...,0])),2)&dil(m,2)
    ok=~thin; return Image.fromarray(fill(a,thin,ok,1.5).clip(0,255).astype('uint8'))
def do(k):
    g,n,st=k.split('_'); face({'m':'male','f':'female'}[g],f'{n}_{st}',Pic(find(k),(lambda im: wipe(im,WIPE[k])) if k in WIPE else (lambda im: ears(find('m_gentle_middle'),im)) if k=='m_gentle_mature' else brown if k=='f_calm_old' else brows if st=='old' and g=='m' else None),smooth=st=='youth',half=HALF.get(k)); return k
if __name__=='__main__':
    ks=sys.argv[1:] or [f'{g}_{n}_{st}' for g,ns in (('m',('calm','rough','sharp','gentle')),('f',('calm','proud','gentle','plain'))) for n in ns for st in ('mature','middle','old')]+['m_sharp_youth','m_gentle_youth','f_gentle_youth','f_plain_youth']
    with ProcessPoolExecutor(3) as ex: print(len(list(ex.map(do,ks))),'faces cut')
