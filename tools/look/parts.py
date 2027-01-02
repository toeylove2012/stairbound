from metal import *
import sys
from scipy.interpolate import PchipInterpolator as PI
def smooth(x,xs,ys): return np.where((x<xs[0])|(x>xs[-1]),0,PI(xs,ys)(np.clip(x,xs[0],xs[-1]))).astype(np.float32)
def grid(h,w): return np.mgrid[0:h,0:w].astype(np.float32)
def flame(name,hot,seed,W=400,H=560):
    y,x=grid(H,W); u=(x-W/2)/(W/2); v=1-y/H # v 0 bottom 1 top
    r=np.random.default_rng(seed); n=fbm(H,W,5,4,seed); n2=fbm(H,W,11,4,seed+3)
    sway=(n-.5)*1.5*np.clip(v-.25,0,1)**1.1+.10*np.sin(v*6+seed)*v; U=u+sway
    def tongue(c,base,top,wd,p=1.5): 
        q=np.clip((v-base)/(top-base),0,1); wdt=wd*1.72*np.clip(q,0,1)**.46*np.clip(1-q,0,1)**.78; d=np.abs(U-c*(.3+q))/np.maximum(wdt,1e-3); return np.where((v>base)&(v<top),np.clip(1-d**p,0,1),0)
    I=np.maximum.reduce([tongue(0,.02,.98,.92),tongue(-.62,.05,.74,.42)*.96,tongue(.66,.05,.66,.40)*.94,tongue(.16,.1,.86,.44)*.9]); I=G(I,2.2)
    I=np.clip(I+(n2-.5)*.38*np.clip(I*3,0,1)*np.clip(v*1.4,0.1,1),0,1); core=np.clip(tongue(.02,.03,.60,.56),0,1); core=G(core,7)
    A=sm(.02,.30,I); T=np.clip(.16+.58*I**.8+.42*core*I-.20*np.clip(v-.55,0,1)-.16*np.exp(-((v-.26)/.17)**2-(u/.5)**2),0,1)
    ram=np.array([(.16,.015,.01),(.52,.06,.015),(.90,.28,.03),(1,.56,.08),(1,.83,.32),(1,.97,.78)]) if hot else np.array([(.07,.01,.015),(.26,.025,.02),(.52,.07,.03),(.78,.18,.05),(.95,.42,.14),(1,.72,.4)])
    c=np.stack([np.interp(T,np.linspace(0,1,6),ram[:,i]) for i in range(3)],-1); f=fbm(H,W,30,3,seed+9); c*=(1+.22*(f-.5))[...,None]
    A=A*.99; out(name+'_only',c,A,1) if 1 else 0; yy=(y/H); X=x-W/2; pr=smooth(yy,[.885,.90,.935,.965,.985,.999],[.33,.345,.25,.12,.10,.17])*W; m=np.clip(pr-np.abs(X)+.5,0,1)*(yy>.885); Z=np.sqrt(np.clip(pr**2-X**2,0,None))*.6+np.clip(1-((yy-.90)/.012)**2,0,1)**.5*10
    cb=paint(shade(Z,m,'bronze',40,.5,71),m,2); cb*=(1+.55*np.exp(-((yy-.885)/.03)**2))[...,None]; c,A=over(c,A,cb,m); c,A=over(np.zeros_like(c)+np.array([.10,.02,.01]),np.clip(G(A,5)*.8,0,1)*.8,c,A); out(name,c,A,1)
if __name__=='__main__': flame('flame',1,4); flame('flame_low',0,12)
def rimmed(m,px,rim,pal,inpal,seed=3,rough=.5,inner=None,infl=.25):
    d=EDT(m>.5); q=d/rim; HH=np.interp(q,[0,.12,.3,.45,.6,.8,.92,1.0,1.08],[0,.7,1,.72,.5,.75,.72,.2,.0])*rim*.5; A=m; C=paint(shade(HH,A,pal,rim*1.6,rough,seed),A,2)
    ins=np.clip(d-rim,0,1); HI=np.minimum(d-rim,rim*.5)*infl; ci=paint(shade(np.maximum(HI,0),ins,inpal,rim*2,.5,seed+5,flat=.8,spec=.5),ins,2); 
    if inner: ci=inner(ci,d-rim)
    sh=np.exp(-np.clip(d-rim,0,1e9)/(rim*.7))[...,None]; ci=ci*(1-.55*sh); return over(C,A,ci,ins),d
def dark(C,A,k): D=np.clip(G(A,k)*1.4,0,1); return over(np.zeros_like(C)+np.array([.03,.02,.035]),D,C,A)
def starH(h,w,cx,cy,R,r,n,peak):
    y,x=grid(h,w); X=x-cx; Y=y-cy; rho=np.hypot(X,Y); th=np.arctan2(X,-Y); a=np.pi/n; f=np.abs(((th+a)%(2*a))-a); ca,sa=np.cos(a),np.sin(a)
    # edge from (R,0) to (r ca, r sa)
    ex,ey=r*ca-R,r*sa; nx,ny=ey,-ex; rr=R*nx/(np.cos(f)*nx+np.sin(f)*ny); return np.clip((rr-rho)+.5,0,1),np.clip(1-rho/rr,0,1)*peak
def star(name,pal,disc,S=480):
    m1,h1=starH(S,S,S/2,S/2,S*.47,S*.20,4,S*.20); m,hh=starH(S,S,S/2,S/2,S*.47,S*.27,8,S*.17); C=shade(hh,m,pal,S*.10,.35,31); C=paint(C,m,2); y,x=grid(S,S); r=np.hypot(x-S/2,y-S/2)/(S/2)
    dm=np.clip((.50-r)*S/2+.5,0,1); rg=np.clip(1-((r-.50)/.055)**2,0,1)**.5*S*.03; im=np.clip((.55-r)*S/2+.5,0,1); cr=shade(rg,im,'gold' if disc else 'dull',S*.05,.4,8); ci=shade((1-r*r)*S*.05,dm,'enamel',S*.2,.4,9,flat=.8,spec=.6)*(1-.35*r[...,None]); cr,_=over(cr,im,ci,np.clip((.46-r)*S/2+.5,0,1)); C,A=over(C,m,cr,im) if disc else (C,m); C,A=dark(C,A,3); out(name,C,A,2)
if __name__=='__main__': star('star','moon',1); star('star_plain','moon',0); star('star_off','dull',0)
def bell(S=700):
    y,x=grid(S,S); cx=S/2; yy=y/S; prof=smooth(yy,[.19,.205,.24,.30,.40,.52,.62,.70,.76,.80,.825,.84],[0,.10,.155,.185,.20,.215,.245,.295,.36,.40,.405,.385])*S; X=x-cx; m=np.clip(prof-np.abs(X)+.5,0,1)*(yy>.19)*(yy<.84); Z=np.sqrt(np.clip(prof**2-X**2,0,None)); th=np.arcsin(np.clip(X/np.maximum(prof,1),-1,1)); s=th*S*.24
    H=Z*.62; t=(yy-.68)/.045; H+=vine(s+S,t,S*.11)*(np.abs(t)<1)*S*.014; 
    for yb,a in ((.625,.010),(.735,.010),(.80,.016),(.27,.008)): H+=np.clip(1-((yy-yb)/.009)**2,0,1)**.5*S*a
    C=paint(shade(H,m,'bronze',S*.11,.45,14),m,2); r=np.hypot(X,(yy-.115)*S); R,w=S*.062,S*.02; rm=np.clip(w-np.abs(r-R)+.5,0,1); cr=shade(np.clip(w*w-(r-R)**2,0,None)**.5,rm,'bronze',S*.04,.4,15); nk=((np.abs(X)<S*.018)&(yy>.17)&(yy<.215)).astype(np.float32); cr2=shade(np.sqrt(np.clip((S*.02)**2-X**2,0,None)),nk,'bronze',S*.04,.4,16); C,A=over(C,m,cr2,nk); C,A=over(C,A,cr,rm)
    r2=np.hypot(X,(yy-.865)*S); cm=np.clip(S*.042-r2+.5,0,1); cc=shade(np.sqrt(np.clip((S*.042)**2-r2**2,0,None)),cm,'bronze',S*.06,.4,17); C,A=over(cc,cm,C,A); C,A=dark(C,A,3); out('bell',C,A,2)
if __name__=='__main__': bell()
def plate(): # the foot plate with the blade
    W,H,k=150,100,5; m=svg('<path d="M5 50 30 15H120L145 50 120 85H30Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; (C,A),d=rimmed(m,0,9*k,'bronze','enamel')
    y,x=grid(H*k,W*k); X=x/k; Y=y/k; a=np.pi/4; u=((X-40)+(Y-50))*.7071; v=((X-40)-(Y-50))*.7071 # sword along u
    bl=np.clip(1-np.abs(v)/(4.6*np.clip((18-np.abs(u*0+0))/18,0,1)+1e-3),0,1); wv=np.where(-u>8,4.8*np.clip((23+u)/15,0,1),4.8); mb=((np.abs(v)<wv)&(u<9)&(u>-23)).astype(np.float32); hb=np.clip(1-np.abs(v)/np.maximum(wv,.1),0,1)*5*k
    cb=shade(hb,mb,'moon',20,.3,40); gm=(((np.abs(u-10)<2.2)&(np.abs(v)<10))|((np.abs(v)<2)&(u>10)&(u<20))|(np.hypot(u-21,v)<3.4)).astype(np.float32); cg=shade(np.minimum(EDT(gm>.5),9)*.9,gm,'gold',14,.4,41); cb,mb=over(cb,mb,cg,gm); sh=np.clip(G(mb,7)*1.1,0,1); C=C*(1-.6*(sh*(d>9*k))[...,None]); C,A=over(C,A,cb,G(mb,.7)); C,A=dark(C,A,2.5); out('plate',C,A,2)
if __name__=='__main__': plate()
def shield():
    W,H,k=70,80,8; m=svg('<path d="M5 6H65V58L35 75 5 58Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; (C,A),d=rimmed(m,0,7*k,'bronze','iron',infl=.5); C,A=dark(C,A,3); out('armor',C,A,2)
if __name__=='__main__': shield()
def diamond():
    k=6; W=150; P,S=path_pts([[(75,10),(140,75)],[(140,75),(75,140)],[(75,140),(10,75)],[(10,75),(75,10)]]); s,t=band(P,S,k,0,0,W*k,W*k,11); A=np.clip((1-np.abs(t))*11*k/2+.5,0,1); HH=moulding(s,t,18,11)*11*k*.34; C=paint(shade(HH,A,'bronze',11*k,.5,6),A)
    for (x0,y0) in ((75,10),(140,75),(75,140),(10,75)):
        m,h=starH(W*k,W*k,x0*k,y0*k,10*k,4*k,4,5*k); c=shade(h,m,'gold',20,.3,7); C,A=over(C,A,c,m)
    C,A=dark(C,A,3); out('talis',C,A,2)
if __name__=='__main__': diamond()
def lantern(name,lit=1,W=500,H=680):
    y,x=grid(H,W); v=y/H; prof=smooth(v,[.01,.03,.07,.14,.24,.36,.5,.65,.8,.9],[.0,.18,.31,.41,.465,.475,.455,.41,.35,.31])*W; X=x-W/2; m=np.clip(prof-np.abs(X)+.5,0,1)*(v<.9)
    th=np.arcsin(np.clip(X/np.maximum(prof,1),-1,1)); ribs=np.abs((((th/np.pi+.5)*7)%1)-.5)*2; pleat=.5+.5*np.cos(th*14); n=fbm(H,W,8,5,61); fib=fbm(H,W,90,2,62,.25)
    g=np.exp(-(((v-.80)/.34)**2+(X/W/.34)**2)); g2=np.exp(-(((v-.86)/.13)**2+(X/W/.17)**2)); T=.40+.50*g+.28*g2+(n-.5)*.16+(fib-.5)*.05-.10*(1-np.cos(th))-.05*pleat; T-=.20*np.exp(-((1-ribs)/.05)**2); hoop=sum(np.exp(-(((v-a)-(.018*np.cos(th)))/.004)**2) for a in (.30,.56)); T-=.14*hoop
    ram=np.array([(.10,.02,.03),(.36,.09,.04),(.72,.26,.06),(.97,.55,.16),(1,.80,.42),(1,.97,.82)]); c=np.stack([np.interp(np.clip(T,0,1),np.linspace(0,1,6),ram[:,i]) for i in range(3)],-1); c*=np.clip(1-.55*(np.abs(X)/np.maximum(prof,1))**6,0,1)[...,None]
    bm=((np.abs(X)<.325*W)&(v>.885)&(v<.94)).astype(np.float32); Z=np.sqrt(np.clip((.33*W)**2-X**2,0,None))*.5+np.clip(1-((v-.912)/.027)**2,0,1)**.5*12+vine(X+W,(v-.912)/.02,46)*5*(np.abs(v-.912)<.02); cb=paint(shade(Z,bm,'bronze',30,.5,63),bm,2); cb=cb*(1+.5*np.exp(-(X/W/.2)**2)[...,None]*np.array([1,.6,.2])); C,A=over(c,m,cb,bm); C,A=dark(C,A,2); out(name,C,A,1)
if __name__=='__main__': lantern('lantern')
