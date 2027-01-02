# the same six portraits, now on magenta (Gemini): the new OUTLINE on the OLD picture, so no face changes. python3 recut.py magenta.jpeg cut1.jpg name1,...,name6 outdir
import os,sys,cv2,numpy as np
from PIL import Image
from scipy import ndimage as nd
from key import key
new=Image.open(sys.argv[1]).convert('RGB'); old=Image.open(sys.argv[2]).convert('RGB'); names=sys.argv[3].split(','); out=sys.argv[4]
N=700; new=new.resize((N*3,N*2),Image.LANCZOS); old=old.resize((N*3,N*2),Image.LANCZOS); K=key(new); sheet=Image.new('RGB',(6*330,3*330),(96,104,140))
for i,n in enumerate(names):
    x,y=(i%3)*N,(i//3)*N; k=K[y:y+N,x:x+N]; o=np.asarray(old)[y:y+N,x:x+N]; a=k[...,3].astype(np.float32)/255
    g1=cv2.cvtColor(k[...,:3],cv2.COLOR_RGB2GRAY); g2=cv2.cvtColor(o,cv2.COLOR_RGB2GRAY); W=np.eye(2,3,dtype=np.float32); m=(nd.binary_erosion(a>.9,iterations=6)*255).astype(np.uint8); cc=0
    try: cc,W=cv2.findTransformECC(g1,g2,W,cv2.MOTION_AFFINE,(3,200,1e-6),m,5)
    except cv2.error as e: print(n,'no match')
    w=cv2.warpAffine(o,W,(N,N),flags=cv2.INTER_CUBIC+cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REPLICATE)
    d=nd.gaussian_filter(np.abs(w.astype(np.float32)-k[...,:3]).mean(-1),6); inner=nd.binary_erosion(a>.9,iterations=5)
    mix=np.clip((d-22)/16,0,1); mix=np.where(inner,mix,np.maximum(mix,.0)); soft=np.clip(nd.distance_transform_edt(a>.9)/7,0,1); t=(soft*(1-mix))[...,None] # the old picture inside, the new one at the rim and where the two do not agree
    c=w*t+k[...,:3]*(1-t); r=np.dstack([np.clip(c,0,255),a*255]).astype(np.uint8); lab,z=nd.label(a>.3)
    if z>1: s=nd.sum(a>.3,lab,range(1,z+1)); drop=np.isin(lab,[j+1 for j in range(z) if s[j]<60]); r[...,3][drop]=0
    r[...,3][r[...,3]<10]=0; Image.fromarray(r).save(f'{out}/{n}.png'); B='/home/claude/stairbound/apps/web-client/public/assets/bust/'; Image.fromarray(r).resize((440,440),Image.LANCZOS).save(B+n+'_c.webp','WEBP',quality=92,method=6); os.path.exists(B+n+'.webp') and os.remove(B+n+'.webp'); print(n,round(cc,3),np.round(W,3).tolist(),'old inside %.0f%%'%(100*(t[...,0][inner]).mean()))
    for j,im in enumerate([Image.fromarray(o).convert('RGBA'),Image.fromarray(k),Image.fromarray(r)]): im=im.resize((330,330),Image.LANCZOS); sheet.paste(im,(i*330,j*330),im)
sheet.save('/tmp/recut.jpg',quality=90)
