# magenta sheets -> separate pictures with clean alpha
import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
def key(im):
    a=np.asarray(im.convert('RGB')).astype(np.float32); r,g,b=a[...,0],a[...,1],a[...,2]
    m=np.minimum(r,b)-g                       # how magenta
    bg=np.median(a[(m>200)],0); B=min(bg[0],bg[2])-bg[1]
    al=1-np.clip((m-28)/(B-60),0,1); al=np.where(al>.94,1,al); al[al<.05]=0
    c=(a-(1-al)[...,None]*bg)/np.maximum(al,.06)[...,None]
    edge=nd.uniform_filter((al<.99).astype(np.float32),7)>0
    lim=c[...,1]+np.where(edge,6,999); c[...,0]=np.where((m>0)&edge,np.minimum(c[...,0],np.maximum(lim,c[...,1])),c[...,0]); c[...,2]=np.where((m>0)&edge,np.minimum(c[...,2],np.maximum(lim+18,c[...,1])),c[...,2])
    return np.dstack([np.clip(c,0,255),al*255]).astype(np.uint8)
def parts(o,least=20000):
    lab,n=nd.label(nd.binary_closing(o[...,3]>60,iterations=3)); out=[]
    for i,s in enumerate(nd.find_objects(lab)):
        if (lab[s]==i+1).sum()>=least: out.append(s)
    return out
if __name__=='__main__':
    im=Image.open(sys.argv[1]); o=key(im); ps=parts(o); print(im.size,[(s[1].start,s[0].start,s[1].stop-s[1].start,s[0].stop-s[0].start) for s in ps])
    np.save(sys.argv[2]+'.npy',o); bg=Image.new('RGBA',im.size,(70,74,110,255)); bg.alpha_composite(Image.fromarray(o)); bg.convert('RGB').resize((1600,int(1600*im.size[1]/im.size[0]))).save('/tmp/gm/a.jpg',quality=88)
