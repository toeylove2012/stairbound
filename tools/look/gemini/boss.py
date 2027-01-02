import sys,numpy as np
from PIL import Image
from scipy import ndimage as nd
from key import key
# a sheet of 3 x 2: every figure centred in a square of its own
sh,names=sys.argv[1],sys.argv[2].split(','); o=key(Image.open(sh)); H,W=o.shape[:2]; lab,n=nd.label(nd.binary_closing(o[...,3]>60,iterations=4)); T=Image.new('RGB',(1500,1000),(70,74,110))
ob=nd.find_objects(lab); big=[i for i,s in enumerate(ob) if (lab[s]==i+1).sum()>40000]; print(len(big))
cells=[[] for _ in names]
for i,s in enumerate(ob):
    if (lab[s]==i+1).sum()<300: continue
    cy,cx=(s[0].start+s[0].stop)/2,(s[1].start+s[1].stop)/2; cells[int(cy//(H/2))*3+int(cx//(W/3))].append(i+1)
for k,(ids,nm) in enumerate(zip(cells,names)):
    m=np.isin(lab,ids); ys,xs=np.where(m); a=o.copy(); a[...,3]=np.where(m,a[...,3],0); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; c=Image.fromarray(a[y0:y1,x0:x1]); w,h=c.size; z=max(w,h); z=int(max(h*1.02,w*1.0)); S=Image.new('RGBA',(z,z)); S.paste(c,((z-w)//2,z-h)); S=S.resize((512,512),Image.LANCZOS); S.save(f'bust_{nm}.png'); t=S.resize((500,500)); T.paste(t,((k%3)*500,(k//3)*500),t); print(nm,w,h)
T.save('/tmp/gm/a.jpg',quality=86)
