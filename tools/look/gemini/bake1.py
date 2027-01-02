import numpy as np, os
from PIL import Image
R='/home/claude/stairbound/apps/'; G=R+'godot-client/art/'; W=R+'web-client/public/assets/'
for d in ('cd','st','ui'): os.makedirs(G+d,exist_ok=True)
def sv(a,p,size=None,q=93):
    im=a if isinstance(a,Image.Image) else Image.fromarray(a)
    if size: im=im.resize(size,Image.LANCZOS)
    im.save(p,quality=q,method=6)
c=np.load('cards.npy')
for n,(x,y,w,h) in {'minion':(50,270,607,975),'spell':(710,270,608,975),'weapon':(1370,270,607,975),'legend':(2024,261,622,989)}.items(): sv(c[y:y+h,x:x+w],G+f'cd/{n}.webp',(604,960))
o=np.load('orn.npy')
for n,(x,y,w,h) in {'thorns':(313,47,588,711),'reborn':(1078,59,564,690),'frozen':(1829,56,566,700),'silenced':(324,809,568,685),'bleed':(1923,876,377,554),'taunt':(1067,792,586,710)}.items(): sv(o[y:y+h,x:x+w],G+f'st/{n}.webp',(round(w*330/h),330))
M='/home/claude/mock/art/'
for a,b in {'c_atk':'atk','c_hp':'hp','c_scroll':'scroll','star':'star'}.items(): print(b,Image.open(M+a+'.png').size); sv(Image.open(M+a+'.png').convert('RGBA'),G+f'cd/{b}.webp')
for r in ('common','rare','epic','legend'): im=Image.open(M+f'c_gem_{r}.png').convert('RGBA'); print(r,im.size); sv(im,G+f'cd/gem_{r}.webp')
for a in ('axe','guard','smoke','bar','bar_t','bar_h','orb','orb_off','talis','bell'): print(a,Image.open(M+a+'.png').size)
