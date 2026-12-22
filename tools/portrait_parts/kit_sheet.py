# Check sheet: every face with every hair and robe, as the game stacks them (DESIGN/22). OUT = picture path.
import os, sys, numpy as np
from PIL import Image
D='project/art/people/%s/%s.png'; smooth=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def load(g,n): 
    p=D%(g,n); return np.asarray(Image.open(p)).astype(np.float32) if os.path.exists(p) else None
def tint(a,hair=None,mul=None):
    h=np.asarray(Image.fromarray(a[...,:3].astype('uint8')).convert('HSV')).astype(np.float32)/255; o=a.copy()
    if hair is not None: k=(smooth(.5,.53,h[...,0])*(1-smooth(.74,.77,h[...,0]))*smooth(.06,.14,h[...,1]))[...,None]; o[...,:3]=a[...,:3]*(1-k)+np.clip(np.array(hair)*(.25+1.15*h[...,2:3]),0,1)*255*k
    if mul is not None: o[...,:3]*=np.array(mul)
    return o
def stack(g,face,hair,robe,hc=(.15,.14,.18),skin=(1,1,1),cloth=(1,1,1),eye=(.5,.35,.2),bg=(206,196,178)):
    o=np.ones((912,624,3),np.float32)*np.array(bg)
    for l in (tint(load(g,f'hair_{hair}_back'),hc) if load(g,f'hair_{hair}_back') is not None else None,tint(load(g,'face_'+face),mul=skin),tint(load(g,f'face_{face}_iris'),mul=eye),tint(load(g,'robe_'+robe),mul=cloth),tint(load(g,'hair_'+hair),hc)):
        if l is not None: k=l[...,3:]/255; o=o*(1-k)+l[...,:3]*k
    return Image.fromarray(o.clip(0,255).astype('uint8'))
if __name__=='__main__':
    K=dict(male=(('calm','rough','aged'),('topknot','half_up','short')),female=(('calm','proud','aged'),('high_bun','long_loose','side_braid'))); HC=[(.15,.14,.18),(.36,.22,.14),(.74,.74,.77),(.42,.13,.1)]; w=312; h=456
    sh=Image.new('RGB',(9*w,4*h)); 
    for gi,g in enumerate(K):
        for ri,r in enumerate(('village','disciple')):
            for i in range(9):
                f,hr=K[g][0][i//3],K[g][1][i%3]; c=HC[2] if f=='aged' else HC[[0,1,3][(i+ri)%3]]
                sh.paste(stack(g,f,hr,r,c,cloth=(.80,.86,.95) if r=='village' and i%2 else (1,1,1),skin=[(1,1,1),(.97,.9,.83),(.9,.79,.68)][(i+ri+gi)%3]).resize((w,h),Image.LANCZOS),(i*w,(gi*2+ri)*h))
    sh.save(os.environ.get('OUT','DESIGN/shots/kit/portraits_36.jpg'),quality=90)
