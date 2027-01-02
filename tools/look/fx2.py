from metal import *
from parts import over,dark,starH,grid
A_='/home/claude/stairbound/apps/web-client/public/assets/'
# --- frozen: a real block of ice grown over the frame, from our painted ice
ice=np.asarray(Image.open(A_+'ow/hd/ice_wall.webp').convert('RGB') if __import__('os').path.exists(A_+'ow/hd/ice_wall.webp') else Image.open(A_+'ow/ice_wall.webp').convert('RGB'))
ih,iw=ice.shape[:2]; c0=ice[int(ih*.42):int(ih*.90),int(iw*.34):int(iw*.66)]
def freeze(k,pad=44,seed=3):
    u=Image.open(f'art/hi_{k}.png'); w,h=u.size; W,H=w+2*pad,h+2*pad; I=np.zeros((H,W,4),np.float32); I[pad:pad+h,pad:pad+w]=np.asarray(u).astype(np.float32)/255; a=I[...,3]; rgb=I[...,:3]
    tx=cv2.resize(c0,(W,H),interpolation=cv2.INTER_CUBIC).astype(np.float32)/255; tl=(tx@np.array([.25,.45,.30])); tl=np.clip((tl-.12)/.78,0,1); tx=np.stack([np.interp(tl,[0,.35,.7,1],q) for q in ([.05,.20,.55,.96],[.14,.47,.82,1.0],[.28,.66,.94,1.0])],-1).astype(np.float32); lum=rgb@np.array([.3,.55,.15]); cold=(rgb*.45+lum[...,None]*.55)*np.array([.72,.98,1.22])*1.05+np.array([.03,.07,.12])
    m=(a>.5); din=EDT(m); dout=EDT(~m); n=fbm(H,W,7,5,seed); n2=fbm(H,W,22,3,seed+2); y,x=np.mgrid[0:H,0:W]
    # shards outward: voronoi cells give straight facets
    r=np.random.default_rng(seed); P=r.random((260,2))*[W,H]; dd,ii=cKDTree(P).query(np.c_[x.ravel(),y.ravel()],k=2); cell=ii[:,0].reshape(H,W); edge=(dd[:,1]-dd[:,0]).reshape(H,W); gr=r.random(260)[cell]; tilt=r.random(260)[cell]
    low=np.clip((y-H*.45)/(H*.4),0,1); reach=3+gr*(10+16*low); sh=((dout<reach)|m).astype(np.float32); shell=cv2.GaussianBlur(sh,(0,0),.8)
    fac=(.72+.55*tilt)[...,None]; icec=np.clip(tx*fac*np.array([.92,1.03,1.10])+.05,0,1); icec+=(np.exp(-(edge/2.0)**2)*(.30*np.clip(1-din/46,0,1)+.05))[...,None]
    k_in=np.clip(1-din/(26+44*low+30*(n-.5)),0,1)**.9; veil=np.clip(.16+.18*(n2-.5)*2,0,.4); al=np.where(m,np.maximum(k_in*.92,veil),.95)
    
    C=np.where(m[...,None],cold*(1-al[...,None])+icec*al[...,None],icec); gl=np.clip(1-np.abs((x*.8+y*.6)-(W*.62))/26,0,1)*.20+np.clip(1-np.abs((x*.8+y*.6)-(W*.78))/9,0,1)*.16; C=C+(gl*m)[...,None]
    rim=np.clip(1-np.abs(EDT(sh>.5)-1.5)/2.2,0,1)*(sh>.5); C=C+rim[...,None]*.38
    # icicles from the lower edge
    A=shell
    for i in range(15):
        cx=pad+14+(w-28)*i/14+r.uniform(-5,5); col=int(np.clip(cx,0,W-1)); ys=np.where(sh[:,col]>.5)[0]; y0=ys.max()-4 if len(ys) else H-pad; L=r.uniform(14,38); wd=r.uniform(4,7.5); t=(y-y0)/L; ww=wd*np.clip(1-t,0,1)**.8; ic=((np.abs(x-cx)<ww)&(t>=0)&(t<1)).astype(np.float32); s=np.clip(1-np.abs((x-cx)/np.maximum(ww,.1)+.3),0,1); cc=np.array([.45,.72,.95])*(.65+.5*s[...,None])+ (s**4)[...,None]*.4; ic=cv2.GaussianBlur(ic,(0,0),.7); C,A=over(C,A,cc,ic)
    C,A=dark(np.clip(C,0,1),A,2.2); Image.fromarray((np.dstack([np.clip(C,0,1),A])*255).astype(np.uint8)).save(f'art/frz_{k}.png')
for k in ('dog','knight','wolf','ghoul','orc'): freeze(k)
# --- thorns: two iron brambles wound about the frame
def rr(x0,y0,x1,y1,r):
    q=.5523*r; return [[(x0,y0+r),(x0,y0+r-q),(x0+r-q,y0),(x0+r,y0)],[(x0+r,y0),(x1-r,y0)],[(x1-r,y0),(x1-r+q,y0),(x1,y0+r-q),(x1,y0+r)],[(x1,y0+r),(x1,y1-r)],[(x1,y1-r),(x1,y1-r+q),(x1-r+q,y1),(x1-r,y1)],[(x1-r,y1),(x0+r,y1)],[(x0+r,y1),(x0+r-q,y1),(x0,y1-r+q),(x0,y1-r)],[(x0,y1-r),(x0,y0+r)]]
def thorns(W=270,H=310,k=5):
    h,w=H*k,W*k; P,S=path_pts(rr(42,42,W-42,H-42,16),260); tot=S[-1]; s,t=band(P,S,k,0,0,h,w,2); t=t # t in px/1 -> units of 1px (width 2 => half=1)
    C=np.zeros((h,w,3),np.float32); A=np.zeros((h,w),np.float32); n=fbm(h,w,20,4,3)
    BR=((.02,.018,.022),(.10,.085,.085),(.25,.20,.19),(.72,.60,.50)); N=5; L=tot/N
    # thorns first, outward (and a few inward)
    M=np.zeros((h,w),np.float32); Hh=np.zeros((h,w),np.float32); T=np.gradient(P,axis=0); T/=np.hypot(*T.T)[:,None]+1e-9; cen=np.array([W/2,H/2]); y,x=grid(h,w); X=x/k; Y=y/k; r=np.random.default_rng(5); cnt=58
    for i in range(cnt):
        j=int(len(P)*(i+.5*r.random())/cnt)%len(P); p=P[j]; nn=np.array([T[j][1],-T[j][0]]); 
        if nn@(p-cen)<0: nn=-nn
        sgn=1 if i%5 else -1; ln=r.uniform(18,36) if sgn>0 else 12; d=nn*sgn+T[j]*r.uniform(.25,.7)*(1 if i%2 else -1); d/=np.hypot(*d); o=p+nn*sgn*2; u=(X-o[0])*d[0]+(Y-o[1])*d[1]; v=-(X-o[0])*d[1]+(Y-o[1])*d[0]; v=v-.010*u*u*(1 if i%2 else -1); q=np.clip(u/ln,0,1); hw=5.4*(1-q)**1.25; ins=(np.abs(v)<hw)&(u>-3)&(u<ln); z=np.sqrt(np.clip(hw**2-v**2,0,None)); Hh=np.where(ins,np.maximum(Hh,z*k*.9),Hh); M=np.maximum(M,ins.astype(np.float32))
    ct=shade(Hh+(n-.5)*6,M,((.03,.02,.025),(.20,.15,.14),(.52,.42,.36),(1,.92,.80)),12*k,.5,5,wear=1.3); ct=ct*(1+.0); A=cv2.GaussianBlur(M,(0,0),1.0); C=ct
    for ph,sg in ((0,1),(np.pi,-1)):
        off=np.sin(2*np.pi*s/L+ph)*6.4; rad=4.6+1.1*np.sin(s*.11+ph); dv=t-off; z=np.sqrt(np.clip(rad**2-dv**2,0,None)); lift=3*np.cos(2*np.pi*s/L+ph); m=(np.abs(dv)<rad).astype(np.float32); cc=paint(shade(z*k+(n-.5)*14+(fbm(h,w,70,3,int(8+sg),.3)-.5)*12,m,BR,10*k,.8,7),m)
        front=(lift>0) if sg==1 else (lift>=0); sh=cv2.GaussianBlur(m,(0,0),5); C=C*(1-.45*np.clip(sh,0,1)[...,None]*A[...,None]); mm=cv2.GaussianBlur(m,(0,0),.9); C,A=over(C,A,cc,mm)
    C,A=dark(C,A,4); out('thorns2',C,A,2)
thorns()
# --- cleave: a pair of steel crescents let into the sides of the frame
def axe(k=6,W=96,H=190):
    h,w=H*k,W*k; y,x=grid(h,w); X=x/k; Y=y/k-H/2
    q_=np.clip((X-18)/66,0,1.3); hh_=15+68*q_**1.9; xo=90-15*(Y/80)**2; m=((X>14)&(X<xo)&(np.abs(Y)<hh_)&(np.abs(Y)<86)).astype(np.float32); o=X-xo; i=hh_-np.abs(Y); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((5,5),np.uint8)); do=-o; n=fbm(h,w,16,4,9); bev=np.clip(do/13,0,1); hh=(bev*13+np.clip(i/6,0,1)*3+(do>13)*1.5)*k*.55+(n-.5)*6+np.clip(1-np.abs(do-19)/1.2,0,1)*-5
    br=fbm(h,w,60,2,4,.2); c=paint(shade(hh,m,'moon',16*k,.35,11),m,2); c*=(.80+.28*np.clip(1-do/16,0,1))[...,None]*(1+(br-.5)*.18)[...,None]; dk=np.clip((do-13)/2,0,1); c=c*(1-.34*dk[...,None]); C,A=c,cv2.GaussianBlur(m,(0,0),1.1)
    # bronze clasp
    cl=(np.abs(Y)<30)&(X>14)&(X<50-np.abs(Y)*.45); cm=cl.astype(np.float32); d=EDT(cm>.5); hc=np.interp(d/k,[0,1.5,3.5,5,8],[0,3,2,3.4,3])*k+(n-.5)*7; cc=paint(shade(hc,cm,'bronze',14*k,.5,6),cm,2); C,A=over(C,A,cc,cv2.GaussianBlur(cm,(0,0),1)); 
    for yy in (-17,17): q=np.clip(1-((X-24)**2+(Y-yy)**2)/12,0,1)**.5; qm=(q>0).astype(np.float32); C,A=over(C,A,shade(q*10,qm,'gold',20,.4,3),qm)
    C,A=dark(C,A,4); out('axe',C,A,2)
axe()
# --- parry: one long sword held across the foot of the frame
def sword(k=6,W=290,H=64):
    h,w=H*k,W*k; y,x=grid(h,w); X=x/k; Y=y/k-H/2; n=fbm(h,w,18,4,9,2); br=fbm(h,w,80,2,4,3)
    tip=282; hw=np.clip((tip-X)/26,0,1)**.75*9.2; m=((X>74)&(np.abs(Y)<hw)).astype(np.float32); z=(1-np.abs(Y)/np.maximum(hw,.1)).clip(0,1)*9*k*.55-np.clip(1-np.abs(Y)/1.9,0,1)*9*(X<236)+(n-.5)*3; c=paint(shade(z,m,'moon',12*k,.3,11),m,2); c*=(1.02+(br-.5)*.14)[...,None]; C,A=c,cv2.GaussianBlur(m,(0,0),1)
    def add(mask,hh,pal,px,rough=.5):
        nonlocal C,A; mm=mask.astype(np.float32); cc=paint(shade(hh+(n-.5)*6,mm,pal,px,rough,6),mm,2); s=cv2.GaussianBlur(mm,(0,0),7); C=C*(1-.5*s[...,None]*(1-mm[...,None])); C,A=over(C,A,cc,cv2.GaussianBlur(mm,(0,0),1))
    gx=X-71-.004*Y**2*0; gw=4.6+.10*np.abs(Y); add((np.abs(X-71+.006*Y**2)<gw)&(np.abs(Y)<27),np.sqrt(np.clip(gw**2-(X-71+.006*Y**2)**2,0,None))*k*.8,'gold',9*k)
    add((np.hypot(X-71+.006*26**2,np.abs(Y)-26)<5.4),np.sqrt(np.clip(5.4**2-(X-71+.006*26**2)**2-(np.abs(Y)-26)**2,0,None))*k*.8,'gold',9*k)
    add((X>24)&(X<67)&(np.abs(Y)<5.6),np.sqrt(np.clip(5.6**2-Y**2,0,None))*k*.8+np.sin((X+Y*.7)*1.5)*5,((.04,.015,.015),(.22,.07,.05),(.44,.16,.10),(.8,.5,.35)),10*k,.7)
    add(np.hypot(X-17,Y)<10,np.sqrt(np.clip(100-(X-17)**2-Y**2,0,None))*k*.7,'gold',12*k)
    st,hs=starH(h,w,17*k,h/2,7*k,2.4*k,4,4*k); C,A=over(C,A,shade(hs,st,'moon',12*k,.3,7),st)
    C,A=dark(C,A,4); out('guard',C,A,2)
sword()
S=Image.new('RGBA',(1800,1000),(70,66,100,255)); X=10
for f,y in (('frz_dog',0),('frz_ghoul',0),('thorns2',0),('axe',0)):
    i=Image.open(f'art/{f}.png'); i.thumbnail((460,520)); S.alpha_composite(i,(X,10)); X+=i.width+6
i=Image.open('art/guard.png'); S.alpha_composite(i,(20,620)); S.convert('RGB').save('/tmp/gm/a.jpg',quality=90)
