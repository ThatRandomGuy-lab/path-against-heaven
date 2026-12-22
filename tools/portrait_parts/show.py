import sys; sys.path.insert(0,'tools/portrait_parts')
from assemble import *
hp,hh,hb=[hair(D%n) for n in ('M-pony-p2','F-half-p2','F-braid-p2')]
bg=[(196,206,204),(214,200,184),(188,196,214)]
S=[(D%'M-face-c',None,hp,'black',bg[0]),(D%'M-face-c',None,hp,'silver',bg[1]),(D%'M-face-b',None,hp,'red',bg[2]),(D%'F-face-a',None,hh,'black',bg[0]),(D%'F-face-c',D%'F-robe2-p2',hh,'silver',bg[1]),(D%'F-face-c',None,hb,'red',bg[2]),(D%'F-face-a',D%'F-robe2-p2',hb,'black',bg[0]),(D%'F-bald-p1',D%'F-robe2-p2',hh,'violet',bg[1])]
ims=[make(*s) for s in S]; h=640; w=int(W*h/H); s=Image.new('RGB',((w+6)*4,(h+6)*2),(20,20,20))
for i,im in enumerate(ims): s.paste(im.resize((w,h),Image.LANCZOS),(i%4*(w+6),i//4*(h+6)))
s.save('art/raw/mix_and_match.jpg',quality=90); print(s.size)
