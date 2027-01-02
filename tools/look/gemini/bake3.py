import numpy as np
from PIL import Image
from bake1 import sv,G
u=np.load('ui2.npy')
for n,(x,y,w,h),s in (('st/sword',(42,305,596,169),(360,102)),('st/axe',(822,56,372,664),(185,330)),('ui/bell',(1437,85,487,600),(276,340)),('ui/bell_off',(2108,85,488,600),(276,340)),('ui/secret',(53,1046,565,179),(180,57)),('ui/medal',(726,850,565,570),(240,242)),('ui/bar_loc',(1392,949,577,373),(220,142)),('ui/deck',(2091,870,522,540),(150,155))): sv(u[y:y+h,x:x+w],G+n+'.webp',s)
