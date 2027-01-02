import numpy as np, colorsys
from PIL import Image
from bake1 import sv,G,M
u=np.load('ui1.npy'); cr=lambda b: u[b[1]:b[1]+b[3],b[0]:b[0]+b[2]].copy()
bar=cr((41,304,590,233)); bt=cr((700,268,615,305))
def hue(a,side,cut,h,s,v=1.0):
    im=a.astype(np.float32)/255; H,W=im.shape[:2]; yy,xx=np.mgrid[0:H,0:W]; line=cut[0]+(cut[1]-cut[0])*yy/H; z=(xx<line) if side=='l' else (xx>=line)
    hsv=np.asarray(Image.fromarray(a[...,:3]).convert('HSV')).astype(np.float32); sat=(hsv[...,1]>95)&z
    hsv2=hsv.copy(); hsv2[...,0]=h; hsv2[...,1]=np.clip(hsv[...,1]*s,0,255); hsv2[...,2]=np.clip(hsv[...,2]*v,0,255)
    rgb=np.asarray(Image.fromarray(hsv2.astype(np.uint8),'HSV').convert('RGB')); k=np.clip((hsv[...,1]-80)/50,0,1)[...,None]*z[...,None]; o=a.copy(); o[...,:3]=(a[...,:3]*(1-k)+rgb*k); return o
for n,a,c,size in (('bar',bar,(345,250),(300,118)),('bar_t',bt,(375,240),(312,155))):
    p=hue(a,'l',c,82,1.0,1.05); l=hue(a,'r',c,232,1.0,1.12); pl=hue(p,'r',c,232,1.0,1.12)
    for k,x in (('',a),('_p',p),('_l',l),('_pl',pl)): sv(x,G+f'ui/{n}{k}.webp',size)
sv(cr((1380,278,604,285)),G+'ui/bar_h.webp',(330,156)); sv(cr((2052,301,600,238)),G+'ui/name.webp',(400,159))
sv(cr((72,846,529,545)),G+'ui/orb.webp',(150,154)); sv(cr((743,846,530,544)),G+'ui/orb_off.webp',(150,154)); sv(cr((1385,823,591,594)),G+'cd/star.webp',(220,221)); sv(cr((2056,822,594,596)),G+'ui/talis.webp',(300,301))
im=Image.open(M+'smoke.png').convert('RGBA'); sv(im,G+'st/smoke.webp',(200,240))
