import sys; sys.argv=['x']
src=open('tools/portrait_parts/guides.py').read().split("cap=[(104,215)")[0]
exec(src)
import numpy as np
KEY=(0,230,60)
def keyed(im):
    """swap the grey backdrop for the key colour"""
    a=np.asarray(im).astype(int); ref=np.array(bg); m=(np.abs(a-ref).max(2)<26)
    from scipy import ndimage as nd
    lab,_=nd.label(m); ids=np.unique(np.r_[lab[0],lab[:,0],lab[:,-1]]); m=np.isin(lab,ids[ids>0]); m=nd.binary_dilation(m,iterations=2)
    a[m]=KEY; return Image.fromarray(a.astype('uint8'))
cap=[(104,215),(92,150),(105,95),(145,62),(195,52),(246,62),(287,95),(300,150),(287,215)]
bangs=[(272,200),(266,160),(250,196),(238,152),(215,192),(196,150),(172,198),(158,152),(138,204),(128,160),(119,205)]
white=((236,236,240),(200,205,215),(245,245,248)); c=clean()
def bald(im):
    d=ImageDraw.Draw(im); sk=[(119,235),(110,180),(108,140),(122,98),(155,72),(195,64),(236,72),(269,98),(283,140),(281,180),(272,235)]
    top=[p for p in sk if p[1]<=180]; d.polygon(P(top+[(262,205),(255,150),(195,150),(136,150),(130,205)]),fill=skin); d.line(P(sk),fill=ink,width=5)
    d.polygon(P([(262,205),(281,180),(276,120),(262,100),(268,150)]),fill=(232,190,165)); return im
# hair above the base's own cap must go first: repaint the area over the skull with the backdrop
def noscalp(im):
    d=ImageDraw.Draw(im); d.rectangle((60*k,0,330*k,150*k),fill=bg); return im
G='art/raw/guides/'
if __name__=='__main__':
    keyed(bald(robe(noscalp(c.copy()),*white))).save(G+'m_bald.png')
    keyed(hair(robe(noscalp(c.copy()),*white),(52,74,140),(130,170,230),None,cap+bangs,[[(170,62),(150,24),(215,10),(300,34),(345,110),(350,230),(322,340),(312,200),(290,110),(235,55)]])).save(G+'m_ponytail_key.png')
