# what a card costs and what I have to spend are the same thing: lantern light. The star of the cost gets a warm heart, its rays plain steel.
import numpy as np
from PIL import Image
C='/home/claude/stairbound/apps/godot-client/art/cd/'
a=np.asarray(Image.open(C+'star.webp').convert('RGBA')).astype(np.float32); H,W=a.shape[:2]; y,x=np.mgrid[:H,:W]; cy=cx=120.; r=np.hypot(x-cx,y-cy)
g=a[...,:3].mean(2,keepdims=True); rays=g*0.72+a[...,:3]*0.28; rays=rays*np.array([.96,.98,1.03])
t=np.clip(r/56,0,1)[...,None]; n=(a[...,:3]-np.array([6,18,80])).mean(2,keepdims=True)*0.5
heart=np.array([214,112,22])*(1-t)**1.2+np.array([112,44,8])*(1-(1-t)**1.2)+n
blue=(a[...,2]>a[...,0]+8)&(r<59); k=np.clip((60-r)/2,0,1)[...,None]*(a[...,2:3]>a[...,0:1]-6)
ring=(a[...,0]>a[...,2]+20)[...,None]; out=np.where(ring,a[...,:3],rays); out=out*(1-k)+heart*k
Image.fromarray(np.dstack([np.clip(out,0,255),a[...,3]]).astype(np.uint8)).save(C+'cost.webp','WEBP',quality=96,method=6)
