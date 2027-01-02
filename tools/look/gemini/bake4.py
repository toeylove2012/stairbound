import numpy as np
from key import parts
from bake1 import sv,G
o=np.load('parts.npy'); ps=parts(o,8000); ps.sort(key=lambda s:(s[0].start>700,s[1].start)); print(len(ps))
for s,n in zip(ps,['atk','hp','dur','scroll','gem_common','gem_rare','gem_epic','gem_legend']):
    a=o[s]; h,w=a.shape[:2]; k=(272/w) if n in('atk','hp','dur') else (210/h if n=='scroll' else 110/h); sv(a,G+f'cd/{n}.webp',(round(w*k),round(h*k))); print(n,round(w*k),round(h*k))
