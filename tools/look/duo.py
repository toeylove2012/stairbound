from metal import *
from parts import rimmed,over,dark,starH,grid
AMB=((.05,.012,.015),(.22,.045,.05),(.44,.10,.09),(1,.72,.5))
def sword(h,w,k,cx,cy,a,C,A,z=1.0):
    y,x=grid(h,w); X=(x/k-cx)/z; Y=(y/k-cy)/z; c,s=np.cos(a),np.sin(a); u=X*c+Y*s; v=-X*s+Y*c
    wv=np.where(-u>8,4.8*np.clip((23+u)/15,0,1),4.8); mb=((np.abs(v)<wv)&(u<9)&(u>-23)).astype(np.float32); hb=np.clip(1-np.abs(v)/np.maximum(wv,.1),0,1)*5*k*z; cb=shade(hb,mb,'moon',20,.3,40)
    gm=(((np.abs(u-10)<2.2)&(np.abs(v)<10))|((np.abs(v)<2)&(u>10)&(u<20))|(np.hypot(u-21,v)<3.4)).astype(np.float32); cg=shade(np.minimum(EDT(gm>.5),9)*.9,gm,'gold',14,.4,41); cb,mb=over(cb,mb,cg,gm)
    sh=np.clip(G(mb,7)*1.1,0,1); C=C*(1-.6*sh[...,None]); return over(C,A,cb,G(mb,.7))
def fire(h,w,k,cx,cy,H,C,A):
    i=Image.open('art/lamp.png'); hh=int(H*k); i=np.asarray(i.resize((int(i.width*hh/i.height),hh),Image.LANCZOS)).astype(np.float32)/255; y0=int(cy*k-hh/2); x0=int(cx*k-i.shape[1]/2); c=np.zeros_like(C); a=np.zeros_like(A); c[y0:y0+i.shape[0],x0:x0+i.shape[1]]=i[...,:3]; a[y0:y0+i.shape[0],x0:x0+i.shape[1]]=i[...,3]; g=np.clip(G(a,9)*.8,0,1); C=C+g[...,None]*np.array([.50,.24,.06])*.45; return over(C,A,c,a)
def duo(name,W,H,split,sw,fl,k=5):
    c=H*.42; m=svg(f'<path d="M3 {H/2} {c+3} 3H{W-c-3}L{W-3} {H/2} {W-c-3} {H-3}H{c+3}Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; y,x=grid(H*k,W*k); X=x/k; Y=y/k; n=fbm(H*k,W*k,8,4,7); rim=H*.095*k
    sx=split+(H/2-Y)*.35 if split is not None else None
    def inn(ci,d):
        a=ramp(np.clip(.42+.25*(1-Y/H)+(n-.5)*.35,0,1),'enamel'); b=ramp(np.clip(.44+.25*(1-Y/H)+(n-.5)*.35,0,1),AMB)
        if split is None: return b if fl else a
        t=np.clip((X-sx)*k+.5,0,1)[...,None]; return a*(1-t)+b*t
    (C,A),d=rimmed(m,0,rim,'bronze','enamel',inner=inn)
    if split is not None:
        q=np.abs(X-sx)/(H*.035); mm=np.clip((1-q)*H*.035*k+.5,0,1)*m; C,A=over(C,A,shade(np.clip(1-q*q,0,1)**.5*H*.03*k,mm,'gold',H*.07*k,.4,12),mm)
    if sw is not None: C,A=sword(H*k,W*k,k,sw,H*.50,np.pi/4,C,A,H/100*1.25)
    if fl is not None: C,A=fire(H*k,W*k,k,fl,H*.49,H*.86,C,A)
    C,A=dark(C,A,2.5); out(name,C,A,2)
if __name__=="__main__": duo('duo',170,52,82,24,106); duo('hp',96,52,None,None,26); duo('hpbig',140,60,None,None,34)

if __name__=="__main__": duo('atk',96,52,None,24,None)

def bar(name,W,H,taunt=0,k=5):
    m=svg(f'<path d="M12 2H{W-12}L{W-2} {H/2} {W-12} {H-2}H12L2 {H/2}Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; y,x=grid(H*k,W*k); v=y/(H*k); n=fbm(H*k,W*k,8,4,7)
    def inn(ci,d):
        t=np.clip((x/k-W/2-(H/2-y/k)*.3)*k+.5,0,1)[...,None]; q=np.clip(.30+.26*(1-v)+(n-.5)*.16,0,1); return ramp(q,'enamel')*1.1*(1-t)+ramp(q,AMB)*t
    (C,A),d_=rimmed(m,0,H*.055*k,'moon' if taunt else 'iron','iron',inner=inn); X=x/k; q=np.clip((.8-np.abs(X-W/2-(H/2-y/k)*.3))*k+.5,0,1)*m; C=C*(1-.8*q[...,None])+np.array([.62,.68,.82])*.8*q[...,None]; C,A=dark(C,A,2); out(name,C,A,2)
if __name__=="__main__": bar('bar',132,42); bar('bar_t',148,48,1); bar('bar_h',150,50)

def orb(name,on,k=6,S=60):
    y,x=grid(S*k,S*k); r=np.hypot(x-S*k/2,y-S*k/2)/k; m=np.clip((27-r)*k+.5,0,1); hh=np.clip(1-((r-23.5)/3.6)**2,0,1)**.5*3.4*k; c=shade(hh,m,'bronze' if on else 'iron',7*k,.5,6); g=np.clip((20.2-r)*k+.5,0,1); n=fbm(S*k,S*k,6,4,5); X=(x/k-S/2)/20; Y=(y/k-S/2)/20; b=np.clip(1-(X**2+Y**2),0,1)**.5
    t=.30+.42*np.clip(Y*.8+.35,0,1)*b+(n-.5)*.22 if on else .10+.10*b+(n-.5)*.08; ram=np.array([(.02,.05,.16),(.06,.22,.55),(.20,.55,.95),(.72,.92,1),(1,1,1)]) if on else np.array([(.02,.03,.07),(.05,.07,.15),(.12,.15,.27),(.3,.34,.5),(.5,.55,.7)])
    ci=np.stack([np.interp(np.clip(t,0,1),np.linspace(0,1,5),ram[:,i]) for i in range(3)],-1); sm_,hs=starH(S*k,S*k,S*k/2,S*k/2,14*k,3.6*k,4,5*k); gl=G(sm_,2.2*k)
    if on: ci=ci+gl[...,None]*np.array([.30,.55,.75])*.9+sm_[...,None]*.75
    else: ci=ci*(1-.35*sm_[...,None])
    ci+=(np.exp(-(((X+.32)/.30)**2+((Y+.50)/.16)**2))*(.55 if on else .16))[...,None]; ci*=(1-.45*np.exp(-np.clip(20.2-r,0,99)/2.2))[...,None]; C,A=over(c,m,np.clip(ci,0,1),g); C,A=dark(C,A,3); out(name,C,A,2)
if __name__=="__main__": orb('orb',1); orb('orb_off',0)
