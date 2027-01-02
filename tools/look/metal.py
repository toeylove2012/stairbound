# relief renderer: a height field from shapes, lit as worn bronze / iron / enamel, then a light painterly pass
import numpy as np, cv2, subprocess, io, math
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter as G, distance_transform_edt as EDT
from PIL import Image
rng=np.random.default_rng(7)
def fbm(h,w,base=6,oct=6,seed=0,ax=1.0):
    r=np.random.default_rng(seed); o=np.zeros((h,w),np.float32); a=1.0; s=0
    for i in range(oct):
        n=base*2**i; gy=max(2,int(n*h/max(h,w)))+2; gx=max(2,int(n*w/max(h,w)*ax))+2
        o+=a*cv2.resize(r.random((gy,gx)).astype(np.float32),(w,h),interpolation=cv2.INTER_CUBIC); s+=a; a*=.55
    return o/s
def svg(body,w,h,vb):
    s=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb}">{body}</svg>'
    return np.asarray(Image.open(io.BytesIO(subprocess.run(['rsvg-convert'],input=s.encode(),stdout=subprocess.PIPE,check=True).stdout)).convert('RGBA')).astype(np.float32)/255
def path_pts(segs,n=400): # cubic / line segments -> points with arc length
    P=[]
    for s in segs:
        t=np.linspace(0,1,n,endpoint=False)[:,None]; p=[np.array(q,float) for q in s]
        P.append(p[0]*(1-t)+p[1]*t if len(p)==2 else p[0]*(1-t)**3+3*p[1]*t*(1-t)**2+3*p[2]*t*t*(1-t)+p[3]*t**3)
    P.append(np.array([segs[-1][-1]],float)); P=np.concatenate(P); d=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; return P,d
def band(P,S,k,ox,oy,h,w,width): # for every pixel: s along, t across (-1..1)
    yy,xx=np.mgrid[0:h,0:w]; q=np.c_[(xx.ravel()+.5)/k+ox,(yy.ravel()+.5)/k+oy]
    dd,ii=cKDTree(P).query(q); T=np.gradient(P,axis=0); T/=np.hypot(*T.T)[:,None]+1e-9
    v=q-P[ii]; sgn=np.sign(v[:,0]*-T[ii,1]+v[:,1]*T[ii,0]); return S[ii].reshape(h,w),(sgn*dd/(width/2)).reshape(h,w)
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def vine(s,t,L): # leaf tendril relief, 0..1
    u=2*np.pi*s/L; c=.42*np.sin(u); st=np.exp(-((t-c)/.10)**2); o=st
    for k0 in (0,1):
        ph=((s/L-.25-.5*k0)%1)-.5; cs=ph*L; sg=1 if k0==0 else -1
        x=cs/(L*.20); y=(t*sg-.02)/.50; a=.7; xr=x*np.cos(a)-y*np.sin(a); yr=x*np.sin(a)+y*np.cos(a)
        leaf=np.clip(1-(xr**2+(yr*2.1*(1+.5*xr))**2),0,1)**.5*(1-.45*np.exp(-(yr/.07)**2)); o=np.maximum(o,leaf*.95)
    return o
def moulding(s,t,L,wpx): # a cast band: two lips, a channel with a vine, beads on the inner lip
    a=np.abs(t); lip=np.clip(1-((a-.84)/.17)**2,0,1)**.5; body=.42*np.clip(1-a**6,0,1)+.62*lip
    bl=.19*wpx; ph=((s/bl)%1)-.5; 
    beads=np.clip(1-((ph*2.1)**2+((t-.56)/.15)**2),0,1)**.5*.42*(t>0)
    v=vine(s,(t+.12)/.52,L)*.40*(np.abs(t+.12)<.56)
    return np.where(a<1,body+np.maximum(beads,v),0)
PAL={'bronze':((.055,.03,.03),(.36,.20,.085),(.80,.54,.25),(1.0,.90,.66)),'gold':((.10,.05,.02),(.52,.32,.10),(.95,.70,.30),(1.0,.95,.74)),
 'iron':((.02,.025,.05),(.13,.16,.26),(.36,.42,.56),(.86,.92,1.0)),'moon':((.10,.13,.28),(.42,.50,.74),(.84,.90,1.0),(1,1,1)),'dull':((.02,.03,.07),(.09,.12,.25),(.20,.25,.43),(.44,.52,.74)),'enamel':((.02,.03,.09),(.06,.09,.25),(.13,.19,.44),(.55,.66,1.0))}
def ramp(v,pal): 
    c=np.array(PAL[pal] if isinstance(pal,str) else pal); x=np.array([0,.34,.72,1.0]); return np.stack([np.interp(v,x,c[:,i]) for i in range(3)],-1)
def shade(H,A,pal,px,rough=.5,seed=1,key=(-.45,-.75,.62),wear=1.0,spec=1.0,flat=0):
    # H in px of height; A alpha
    h,w=H.shape; n1=fbm(h,w,10,6,seed); n2=fbm(h,w,60,3,seed+1); H=H+(n1-.5)*px*.012*rough*2+(n2-.5)*px*.006*rough*2
    gx=cv2.Sobel(H.astype(np.float32),cv2.CV_32F,1,0,ksize=3)/8; gy=cv2.Sobel(H.astype(np.float32),cv2.CV_32F,0,1,ksize=3)/8
    N=np.dstack([-gx,-gy,np.full_like(gx,1.0)]); N/=np.linalg.norm(N,axis=2,keepdims=True)
    K=np.array(key)/np.linalg.norm(key); d=np.clip(N@K,0,1); F=np.array([.55,.6,.45]); F=F/np.linalg.norm(F); fl=np.clip(N@F,0,1)
    V=np.array([0,0,1]); hv=(K+V)/np.linalg.norm(K+V); sp=np.clip(N@hv,0,1); sp1=sp**(22/rough)*.75; sp2=sp**(120)*.9
    env=.5+.5*np.sin(N[...,1]*-4.2+N[...,0]*1.6+.6) # a striped sky in the metal
    cav=np.clip((G(H,px*.05)-H)/(px*.035),-1,1); occ=np.clip((G(H,px*.16)-H)/(px*.12),0,1)
    v=.10+.56*d+.20*env*(1-flat)+(n1-.5)*.30-.26*np.clip(cav,0,1)-.30*occ+.20*wear*np.clip(-cav,0,1)
    c=ramp(np.clip(v,0,1),pal); tint=np.array([.10,.16,.34])*fl[...,None]*.38*(1-d[...,None]); c=c*(1+.0)+tint
    c+=spec*(sp1+sp2)[...,None]*np.array([1,.90,.70])*.55
    ver=np.clip((n1-.56)*5,0,1)*np.clip(cav*1.4+occ,0,1); c=c*(1-ver[...,None]*.45)+np.array([.10,.24,.24])*ver[...,None]*.45
    return np.clip(c,0,1)
def paint(c,A,s=3): # soft brush
    u=(np.clip(c,0,1)*255).astype(np.uint8); u=cv2.edgePreservingFilter(u,flags=1,sigma_s=s,sigma_r=.16); return .62*u.astype(np.float32)/255+.38*c
def out(name,c,A,down=2,it=True):
    c=np.clip(c,0,1); im=np.dstack([c*A[...,None],A]); h,w=A.shape; im=cv2.resize(im.astype(np.float32),(w//down,h//down),interpolation=cv2.INTER_AREA); a=im[...,3:]; rgb=np.where(a>1e-4,im[...,:3]/np.maximum(a,1e-4),0)
    Image.fromarray((np.dstack([rgb,a]).clip(0,1)*255).round().astype(np.uint8)).save(f'art/{name}.png')
def over(c,A,c2,A2): a=A2+A*(1-A2); return np.where(a[...,None]>1e-5,(c2*A2[...,None]+c*(A*(1-A2))[...,None])/np.maximum(a,1e-5)[...,None],0),a
