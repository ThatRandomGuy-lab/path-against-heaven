# Finish Qinghe City's ground: our own tiled houses behind the city wall instead of the painted boxes, and no stone pot at
# the canal. Then cut to 1920x1080 for the game. Run from the repo root.
import json, sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
D='project/art/buildings/'; M=json.load(open(D+'parts.json')); R=np.random.default_rng(6)
def part(s,n): return Image.open(D+f'{s}/{n}.png').convert('RGBA')
def house(bays,tint):   # the same way Building.build() puts one together
    n=len(bays); im=Image.new('RGBA',(n*176+320,700)); X=160; Y=640
    def put(s,name,x,t=(1,1,1)):
        p=part(s,name); a=M[s][name]['anchor']
        if t!=(1,1,1): q=np.asarray(p).astype(float); q[...,:3]=(q[...,:3]*t).clip(0,255); p=Image.fromarray(q.astype('uint8'))
        im.alpha_composite(p,(max(0,int(x-a[0])),max(0,int(Y-a[1]))))
    for i,b in enumerate(bays): put('tile','bay_'+b,X+i*176)
    put('tile','end_l',X); put('tile','end_r',X+n*176)
    for i in range(n): put('tile','roof_l' if i==0 else 'roof_r' if i==n-1 else f'roof_m{1+i%3}',X+i*176,tint)
    return im.crop(im.getbbox())
def far(im,k,haze):
    im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS); q=np.asarray(im).astype(float); q[...,:3]=q[...,:3]*(1-haze)+np.array((190,208,212))*haze; return Image.fromarray(q.astype('uint8'))
src=Image.open('art/raw/batch11c_qinghe_city/TOWN-qinghe-0_0.jpg').convert('RGB'); a=np.asarray(src).copy()
hsv=np.asarray(src.convert('HSV')).astype(int); WALL=265
green=(hsv[...,0]>40)&(hsv[...,0]<104)&(hsv[...,1]>70)
lab,_=nd.label(nd.binary_closing(green,iterations=2)); keep=np.zeros(green.shape,bool)
for x,y in ((40,250),(945,270),(1150,260)):   # the three street trees stay in front
    l=lab[y-14:y+14,x-14:x+14]; l=l[l>0]; keep|=lab==np.bincount(l).argmax()
keep=nd.binary_dilation(nd.binary_fill_holes(keep),iterations=2); keep[266:324,117:216]=0   # not the bush in the pot
red=(hsv[...,1]>120)&((hsv[...,0]<14)|(hsv[...,0]>246)); red[:,:560]=0; red[:,740:]=0
tower=np.zeros_like(red); tower[60:WALL,578:722]=1; box=nd.binary_dilation(red,iterations=3); tower&=nd.binary_closing(box|((hsv[...,2]<150)&(np.arange(832)[:,None]<232)),iterations=6)
tower=nd.binary_opening(tower,iterations=2); lb,_=nd.label(tower); tower=lb==lb[200,640]; front=keep|tower
# the skyline: a hazy back row, then a clearer one standing right behind the wall
im=Image.fromarray(a).convert('RGBA'); T=[(1,1,1),(1.2,.96,.8),(.9,1.05,.86),(1,1,1),(.92,.92,.96)]; B=['window','plain','window2','plain2']
sky=im.copy(); sky.paste((104,136,130),(0,226,1216,WALL))   # garden trees between the houses
for k,haze,base,step in ((.135,.52,238,92),(.165,.3,276,112)):
    x=-40
    while x<1230:
        n=int(R.integers(2,5)); h=far(house([B[R.integers(0,4)] for _ in range(n)],T[R.integers(0,5)]),k,haze); sky.alpha_composite(h,(max(0,int(x)),int(base-h.height+R.integers(-7,5)))); x+=h.width*R.uniform(.84,1.02)
sky=np.asarray(sky.convert('RGB')); m=np.zeros(front.shape); m[:WALL]=1; m*=~front; m=nd.gaussian_filter(m.astype(float),.6)[...,None]; m[WALL:]=0
a=(a*(1-m)+sky*m)
# the pot: wall, canal and bank from the clean stretch beside it, up to the tree
if True:
    w=np.zeros(front.shape); w[270:408,78:216]=1; w*=~keep; w=nd.gaussian_filter(w,1.2)[...,None]; b=np.roll(a,-150,axis=1); a=a*(1-w)+b*w
out=Image.fromarray(a.clip(0,255).astype('uint8')); out.save(sys.argv[1]) if len(sys.argv)>1 else None
out.crop((0,74,1216,758)).resize((1920,1080),Image.LANCZOS).save('project/art/towns/qinghe_city.jpg',quality=92)
