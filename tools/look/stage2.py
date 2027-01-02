# the stage from our own paintings: the long stair board, its centre rebuilt as four steps, night, real painted lanterns
from metal import fbm
import numpy as np, cv2
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter as G
A='/home/claude/stairbound/apps/web-client/public/assets/'
S=np.asarray(Image.open(A+'board_the_long_stair_pc.webp').convert('RGB').crop((250,0,1850,900))).astype(np.float32)/255; C=S.copy(); V=np.asarray(Image.open(A+'board_the_long_stair_v2.webp').convert('RGB').crop((250,0,1850,900))).astype(np.float32)/255
def put(src,x,y,flip=0,f=5,gain=1.0):
    p=src[:,::-1] if flip else src; h,w=p.shape[:2]; m=np.ones((h,w),np.float32); r=np.arange(w); m*=np.clip(np.minimum(r,w-1-r)/f,0,1)[None]; q=np.arange(h); m*=np.clip(np.minimum(q,h-1-q)/f,0,1)[:,None]; C[y:y+h,x:x+w]=C[y:y+h,x:x+w]*(1-m[...,None])+p*gain*m[...,None]
# top: the pedestal goes, rail and sky go on
a=S[0:200,452:640]; put(a,636,0,1,8); put(a,800,0,0,8); 
post=S[40:140,606:662]; put(post,772,40,0,4)
# both landings: plain slabs, laid in rows from four clean pieces
Q=[V[598:742,345:532],V[598:742,1072:1280],V[490:596,374:540],V[490:596,1068:1236]]
REF=np.array([.44,.43,.45],np.float32)
Q=[np.clip(q/np.maximum(np.stack([G(q[...,i],34) for i in range(3)],-1),.05)*(REF*np.array(g)),0,1) for q,g in zip(Q,([1,1,1],[.95,.96,1.0],[1.04,1.02,1.0],[.99,.98,.99]))]
def lay(y,hh,x0,x1,seq,g=1.0):
    x=x0; i=0
    while x<x1:
        q,fl=seq[i%len(seq)]; p=Q[q][:hh]; p=p[:,::-1] if fl else p; w=min(p.shape[1],x1-x); 
        if w<24: break
        put(p[:,:w] if not fl else p[:,:w],x,y,0,4,g); C[y:y+p.shape[0],max(x-1,0):x+2]*=.62; x+=w-4; i+=1
lay(206,106,332,1284,[(2,0),(3,1),(2,1),(3,0),(3,1),(2,0)]); lay(308,58,318,1290,[(0,0),(1,1),(1,0),(0,1),(1,0)])
lay(484,106,300,1312,[(3,0),(2,1),(2,0),(3,1),(3,0),(2,1),(3,1)]); lay(586,60,300,1312,[(1,1),(0,0),(1,0),(0,1),(1,1)])
Image.fromarray((C.clip(0,1)*255).astype(np.uint8)).save('/tmp/gm/b.jpg',quality=90)
# four steps from the painted rail slabs (treads) and the dark course under them (risers)
tread=[V[829:858,284:560],V[829:858,1040:1320]]; dark=[V[768:804,334:640],V[768:804,960:1284]]
Y=[362,390,420,452,486]; x0,x1=168,1432
for i in range(4):
    y0,y1=Y[i],Y[i+1]; H=y1-y0; hr=int(H*.46); ht=H-hr; x=x0-40-i*70; k=i
    row=np.zeros((H,1900,3),np.float32); px=0
    while px<1760:
        t=tread[k%2]; d=dark[(k+1)%2]; t=t[:,::-1] if k%3==0 else t; w=t.shape[1]; w=min(w,1900-px)
        row[hr:,px:px+w]=cv2.resize(t,(t.shape[1],ht),interpolation=cv2.INTER_AREA)[:,:w]*np.linspace(.86,.60,ht)[:,None,None]; row[hr:hr+2,px:px+w]*=1.28; dd=cv2.resize(d,(t.shape[1],hr),interpolation=cv2.INTER_AREA)[:,:w]; row[:hr,px:px+w]=dd*np.linspace(.30,.72,hr)[:,None,None]; px+=w-1; k+=1
    o=-x+x0; seg=row[:,o:o+x1-x0]; C[y0:y1,x0:x1]=seg
    sh=min(10,C.shape[0]-y1); C[y1:y1+sh,x0:x1]*=np.linspace(.62 if i==3 else 1,1,sh)[:,None,None]
C[352:362,x0:x1]*=np.linspace(1,1.12,10)[:,None,None]
# cheeks at both ends: painted newel posts
p=S[44:138,606:668]
for x in (136,1376):
    q=cv2.resize(p,(92,150),interpolation=cv2.INTER_CUBIC)*np.linspace(1.0,.72,150)[:,None,None]; y=350; sh=np.zeros((900,1600),np.float32); sh[y+30:y+158,x+10:x+116]=1; sh=G(sh,9); C*=(1-.5*sh)[...,None]; C[y:y+150,x:x+92]=q
g0=S[640:724,430:590]; put(g0,628,640,0,8); put(g0,776,640,1,8); put(S[640:724,430:470],930,640,0,8)
# night
yy,xx=np.mgrid[0:900,0:1600].astype(np.float32); lum=C@np.array([.3,.55,.15]); N=C*.42+lum[...,None]*.58; lane=np.exp(-(((xx-800)/620)**4))*np.maximum(np.exp(-((yy-285)/95)**4),np.exp(-((yy-575)/105)**4)); night=N*np.array([.36,.45,.80])*(.90+.22*lane[...,None])
L=np.zeros((900,1600),np.float32)
def light(x,y,r,p,sq=1.35): global L; d=np.hypot(xx-x,(yy-y)*sq)/r; L+=p/(1+3*d*d)*np.clip(1.5-d*.5,0,1)
for x,y,r,p in ((174,318,300,1.25),(1436,318,300,1.25),(66,736,170,.9),(800,270,430,.40),(800,610,520,.58),(1460,200,220,.35)): light(x,y,r,p)
warm=C*np.array([1.16,.80,.50]); out=night+warm*L[...,None]*.86
cy=np.clip((C[...,2]-C[...,0])*3-.25,0,1)*(xx>1150)*(yy<300); out+=cy[...,None]*C*np.array([.1,.45,.5])
v=np.clip(1.08-((xx-800)/1060)**2*.42-((yy-450)/700)**2*.35,0,1); out*=v[...,None]
mist=fbm(900,1600,4,5,3)*np.exp(-((yy-150)/70)**2)*.13; out=out*(1-mist[...,None])+np.array([.36,.40,.72])*mist[...,None]
st=np.exp(-((yy-424)/52)**4)*((xx>228)&(xx<1376)); b2=np.stack([G(out[...,i],1.2) for i in range(3)],-1); mu=np.stack([G(out[...,i],26) for i in range(3)],-1); out=out*(1-st[...,None])+(mu*.78+(b2-mu)*.50)*st[...,None]; im=Image.fromarray((np.clip(out,0,1)**.95*255).astype(np.uint8))
# a real painted lantern, cut from the picture of the three lanterns, its light turned to amber
T=cv2.cvtColor(np.asarray(Image.open(A+'tale/three.webp').convert('RGB')),cv2.COLOR_RGB2BGR); x0,y0,x1,y1=136,322,352,758; t=T[y0:y1,x0:x1].copy(); h,w=t.shape[:2]
m=np.zeros((h,w),np.uint8); cv2.grabCut(t,m,(8,4,w-16,h-10),np.zeros((1,65)),np.zeros((1,65)),9,cv2.GC_INIT_WITH_RECT); a=((m==1)|(m==3)).astype(np.uint8); n_,lb,st,_=cv2.connectedComponentsWithStats(a); a=(lb==1+np.argmax(st[1:,4])).astype(np.uint8); cs,_=cv2.findContours(a,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); a=np.zeros_like(a); cv2.drawContours(a,cs,-1,1,-1); al=cv2.GaussianBlur(cv2.erode(a,np.ones((3,3),np.uint8)).astype(np.float32),(0,0),1.0)
r=t[...,::-1].astype(np.float32)/255; mx=r.max(-1); mn=r.min(-1); red=np.clip((r[...,0]-r[...,1])*2.2,0,1); L2=mx; am=np.stack([np.clip(L2*1.12,0,1),np.clip(L2**1.5*.86,0,1),np.clip(L2**3*.50,0,1)],-1); mt=np.stack([L2*.92,L2*.70,L2*.45],-1); o=am*red[...,None]+mt*(1-red[...,None])
Image.fromarray((np.dstack([o,al]).clip(0,1)*255).astype(np.uint8)).save('art/lamp.png')
def lamp(x,y,hh):
    i=Image.open('art/lamp.png'); i=i.resize((int(i.width*hh/i.height),hh),Image.LANCZOS); d=np.hypot(xx-x,yy-(y-hh*.42)); gl=(np.exp(-d/(hh*.50))*.80)[...,None]*np.array([1,.56,.20]); a=np.asarray(im).astype(np.float32)/255; z=Image.fromarray(((1-(1-a)*(1-np.clip(gl,0,1)))*255).astype(np.uint8)); z.paste(i,(int(x-i.width/2),int(y-hh)),i); return z
for x,y,hh in ((182,372,104),(1422,374,84),(800,62,54),(638,62,54),(972,62,54)): im=lamp(x,y,hh)
im.save('art/stage.jpg',quality=95); im.save('/tmp/gm/a.jpg',quality=90)
