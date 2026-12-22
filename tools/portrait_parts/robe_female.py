import sys; sys.path.insert(0,'tools/portrait_parts')
from keyed_female import *
im=fbase(); a=np.asarray(im).astype(int); yy,xx=np.mgrid[0:im.height,0:im.width]
b=(np.abs(a-np.array([238,238,242])).max(2)<6)&(yy>365*k); t=(np.abs(a-np.array([200,206,216])).max(2)<6)&(yy>365*k)
a[b]=(130,20,34); a[t]=(28,24,32); im=Image.fromarray(a.astype('uint8')); d=ImageDraw.Draw(im)
d.polygon(P([(158,392),(222,392),(C,470)]),fill=(238,232,230)); d.line(P([(158,392),(C,470),(222,392)]),fill=ink,width=4)
for s in (1,-1):
    X=lambda x:C+s*(x-C); d.polygon(P([(X(20),440),(X(80),408),(X(92),420),(X(40),470),(X(6),520)]),fill=(196,150,60))
im.save(G+'f_robe_xuesha.png')
