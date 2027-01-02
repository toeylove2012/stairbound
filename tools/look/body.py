from metal import *
from parts import rimmed,over,dark,starH,grid
import sys; sys.argv=["x"]
from cards import plaque
TH={'ice':(((.03,.08,.16),(.20,.42,.62),(.55,.80,.95),(1,1,1)),((.012,.03,.06),(.05,.12,.22),(.12,.25,.40),(.5,.75,.95))),
'crypt':(((.03,.02,.015),(.19,.13,.09),(.42,.31,.21),(.92,.78,.55)),((.012,.012,.012),(.065,.055,.05),(.15,.12,.10),(.6,.5,.4))),
'iron':('iron',((.012,.014,.022),(.06,.065,.09),(.14,.15,.20),(.55,.6,.75))),
'legend':('bronze',((.02,.010,.016),(.10,.045,.065),(.22,.10,.13),(.8,.5,.5))),
'ember':(((.05,.012,.01),(.34,.09,.05),(.66,.24,.12),(1,.80,.55)),((.022,.008,.010),(.12,.03,.035),(.25,.07,.07),(.8,.45,.35)))}
def body(name,rim,ink,W=300,H=462,k=4):
    m=svg(f'<path d="M24 3H{W-24}L{W-3} 24V{H-30}L{W-24} {H-9}H24L3 {H-30}V24Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; y,x=grid(H*k,W*k); n=fbm(H*k,W*k,9,5,7); n2=fbm(H*k,W*k,120,2,4); v=y/(H*k)
    def inn(ci,d): c=ramp(np.clip(.34+(n-.5)*.45+(n2-.5)*.18+.10*(v>.6)*(1-v),0,1),ink); g=np.clip(1-np.abs(d-5*k)/(.8*k),0,1); return c*(1-.5*g[...,None])+ramp(np.clip(.7+(n-.5)*.5,0,1),rim)*.5*g[...,None]
    (C,A),d=rimmed(m,0,8.5*k,rim,'enamel',inner=inn,rough=.6)
    for (cx,cy) in ((13,H-19),(W-13,H-19)):
        q=np.clip(1-((x/k-cx)**2+(y/k-cy)**2)/16,0,1)**.5; qm=(q>0).astype(np.float32); C,A=over(C,A,shade(q*3*k,qm,rim,5*k,.4,3),qm)
    C,A=dark(C,A,4); out('body_'+name,C,A,2)
for n,(r,i) in TH.items(): body(n,r,i)
plaque(276,50,0)
# our own painting inside his iron window
W_='/home/claude/stairbound/apps/web-client/public/assets/ow/hd/'
def window(name,art,cx=.5,tone=None,zoom=1.0):
    f=np.asarray(Image.open('art/hi_wolf.png')).astype(np.float32)/255; h,w=f.shape[:2]; a=Image.open(art).convert('RGB'); x0,y0,x1,y1=33,46,296,352; r=(x1-x0)/(y1-y0); ah=a.height/zoom; aw=ah*r; l=min(max(a.width*cx-aw/2,0),a.width-aw); t=(a.height-ah)*.25; c=np.asarray(a.crop((int(l),int(t),int(l+aw),int(t+ah))).resize((x1-x0,y1-y0),Image.LANCZOS)).astype(np.float32)/255
    m=np.zeros((h,w),np.float32); m[y0:y1,x0:x1]=1; y,x=np.mgrid[0:h,0:w]
    for (sx,sy,sr) in ((20,34,42),(306,34,42),(20,362,42),(306,362,42),(163,34,27)): m*=np.clip((np.abs(x-sx)+np.abs(y-sy))-sr*1.12,0,1)
    m=cv2.GaussianBlur(m,(0,0),.9); I=np.zeros((h,w,3),np.float32); I[y0:y1,x0:x1]=c; din=np.zeros((h,w)); din=np.minimum.reduce([x-x0,x1-x,y-y0,y1-y]); I*=np.clip(.45+din/22,0,1)[...,None]; g=f[...,:3].copy()
    if tone is not None: L=g@np.array([.3,.55,.15]); g=np.clip(L[...,None]*np.array(tone),0,1)
    o=g*(1-m[...,None])+I*m[...,None]; Image.fromarray((np.dstack([o,f[...,3]]).clip(0,1)*255).astype(np.uint8)).save(f'art/win_{name}.png')
window('wolf',W_+'red_moon_wolf.webp',.36); window('sweep',W_+'blazing_sweep.webp',.5,(1.75,.92,.62)); window('stone',W_+'general_stoneback.webp',.5)
