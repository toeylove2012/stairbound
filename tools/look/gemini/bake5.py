import os,glob,numpy as np
from PIL import Image
from scipy import ndimage as nd
W='/home/claude/stairbound/apps/web-client/public/assets/'; os.makedirs(W+'bust',exist_ok=True)
B='aldermere the_long_stair candlewick_court ember_forge frost_lake market_roof night_garden'.split()
for b in B:
    p=f'/home/claude/gem/stage_{b}.jpg'; p=p if os.path.exists(p) else '/home/claude/gem/stage_the_long_stair.jpg'
    Image.open(p).convert('RGB').resize((2100,900),Image.LANCZOS).save(W+f'stage_{b}.webp',quality=88,method=6)
for p in glob.glob('/home/claude/mock/art/b_*.png'):
    n=os.path.basename(p)[2:-4]; q=f'/home/claude/gem/bust_{n}.png'; im=Image.open(q if os.path.exists(q) else p).convert('RGBA'); a=np.asarray(im).copy(); lab,k=nd.label(a[...,3]>40)
    if k>1: sz=nd.sum(a[...,3]>40,lab,range(1,k+1)); keep=np.isin(lab,[i+1 for i,z in enumerate(sz) if z>sz.max()*.012]); a[...,3]=np.where(keep,a[...,3],0)
    Image.fromarray(a).resize((440,440),Image.LANCZOS).save(W+f'bust/{n}.webp',quality=90,method=6)
