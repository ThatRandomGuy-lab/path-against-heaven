# Cleans a painted fighting figure for tools/rig_slice.py: flat backdrop, no floor shadow, pale cloth kept off
# white, key-blue hair recoloured. Usage: fighter_prep.py in.jpg out.png [black|blue] [x,y,x,y,... patch colour from first point]
import sys, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
src,out,col=sys.argv[1:4]; im=Image.open(src).convert('RGB')
for p in sys.argv[4:]:
    v=[float(c) for c in p.split(',')]; c=im.getpixel((int(v[0]),int(v[1]))); ImageDraw.Draw(im).polygon(list(zip(v[2::2],v[3::2])),fill=c)
a=np.asarray(im).astype(float); H,W=a.shape[:2]; yy,xx=np.mgrid[0:H,0:W]; ref=a[4,4]; sat=np.ptp(a,axis=2)
flat=(np.abs(a-ref).max(2)<11)&(nd.uniform_filter(sat,7)<9); lab,c=nd.label(nd.binary_opening(flat)); z=nd.sum(flat,lab,range(1,c+1))
bg=nd.binary_dilation(np.isin(lab,1+np.where(z>150)[0]),iterations=2)
shadow=(yy>1070)&(sat<22)&(a.min(2)>120)
pale=~bg&~shadow&(a.min(2)>105)&(sat<34)&(yy>520); a[pale]*=np.array([.78,.83,.95]); a[bg|shadow]=(244,244,246)
if col=='black':
    h=np.asarray(Image.fromarray(np.clip(a,0,255).astype('uint8')).convert('HSV')).astype(int)
    m=(h[...,0]>140)&(h[...,0]<185)&(h[...,1]>70)&(yy<270); t=np.clip((a@np.array([.3,.59,.11])-15)/175,0,1)
    for i,q in enumerate(zip((12,12,18),(40,40,54),(80,82,104),(200,208,230))): a[...,i]=np.where(m,np.interp(t,[0,.35,.7,1],q),a[...,i])
Image.fromarray(np.clip(a,0,255).astype('uint8')).save(out)
