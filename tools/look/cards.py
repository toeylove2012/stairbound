from metal import *
from parts import rimmed,over,dark,starH,grid,smooth
import json,sys
LEA={'swordsman':((.05,.01,.012),(.26,.05,.045),(.50,.13,.09),(.95,.62,.45)),'magician':((.015,.02,.06),(.07,.13,.34),(.17,.28,.60),(.70,.82,1)),'neutral':((.025,.022,.04),(.16,.14,.22),(.34,.31,.42),(.85,.80,.9)),'archer':((.01,.03,.015),(.07,.18,.08),(.18,.36,.15),(.7,.9,.6))}
INK=((.010,.013,.035),(.045,.06,.15),(.10,.13,.28),(.45,.55,.85))
k=4; W,H=300,438
def card(name,cl,leg=0):
    h,w=H*k,W*k; y,x=grid(h,w); X=x/k; Y=y/k; n=fbm(h,w,30,4,3); n2=fbm(h,w,120,2,4)
    C=np.zeros((h,w,3),np.float32); A=np.zeros((h,w),np.float32); R=svg(f'<rect x="3" y="3" width="294" height="432" rx="20" fill="#fff"/>',w,h,f'0 0 {W} {H}')[...,3]
    # ink panel, its upper edge climbs like a stair
    st=np.select([X<132,X<176,X<220],[268,257,246],235); p=R*np.clip((Y-st)*k+.5,0,1)*(X>56); ci=shade((n-.5)*10+(n2-.5)*5,p,INK,60,.5,11,spec=.10,flat=1)*1.0; ci*=(1+.35*np.exp(-((Y-st)/30)**2))[...,None]; C,A=over(C,A,ci,p*.97)
    d=np.minimum.reduce([np.where(X<132,np.abs(Y-268),np.where(X<176,np.abs(Y-257),np.where(X<220,np.abs(Y-246),np.abs(Y-235))))]+[np.where((Y>y0)&(Y<y1),np.abs(X-x0),99) for x0,y0,y1 in ((132,257,268),(176,246,257),(220,235,246))]); m=np.clip((2.2-d)*k+.5,0,1)*R*(X>58); cb=shade(np.clip(1-(d/2.2)**2,0,1)**.5*9,m,'gold',18,.4,12); C,A=over(C,A,cb,m)
    # leather spine with raised bands
    sp=R*(X<60); u=np.clip((X-3)/57,0,1); hh=np.sin(np.pi*np.clip(u*.9+.1,0,1))*26+(n-.5)*6+(fbm(h,w,70,2,8)-.5)*4.5; bands=(74,196,232,312)
    for b in bands: hh+=20*np.clip(1-((Y-b)/5.5)**2,0,1)**.5
    cs=paint(shade(hh,sp,LEA[cl],60,.7,13,spec=.35),sp,3); 
    for b in bands:
        for o in (-9,9): g=np.clip((.9-np.abs(Y-b-o))*k+.5,0,1)*sp; cs=cs*(1-.85*g[...,None])+ramp(np.clip(.62+(n-.5)*.8,0,1),'gold')*.85*g[...,None]
    cs*=(1-.45*np.clip((X-50)/10,0,1))[...,None]; C,A=over(C,A,cs,sp)
    # rims
    P,S=path_pts([[(60,4),(60,434)]],600); s,t=band(P,S,k,0,0,h,w,8); m=np.clip((1-np.abs(t))*4*k+.5,0,1)*R; C,A=over(C,A,shade(moulding(s,t,14,8)*8*k*.34,m,'gold' if leg else 'bronze',8*k,.5,5),m)
    r=17; q=.5523*r; a,b,c_,d_=7,7,293,431
    segs=[[(a,b+r),(a,b+r-q),(a+r-q,b),(a+r,b)],[(a+r,b),(c_-r,b)],[(c_-r,b),(c_-r+q,b),(c_,b+r-q),(c_,b+r)],[(c_,b+r),(c_,d_-r)],[(c_,d_-r),(c_,d_-r+q),(c_-r+q,d_),(c_-r,d_)],[(c_-r,d_),(a+r,d_)],[(a+r,d_),(a+r-q,d_),(a,d_-r+q),(a,d_-r)],[(a,d_-r),(a,b+r)]]
    wd=14 if leg else 11; P,S=path_pts(segs); s,t=band(P,S,k,0,0,h,w,wd); m=np.clip((1-np.abs(t))*wd*k/2+.5,0,1); C,A=over(C,A,paint(shade(moulding(s,-t,22,wd)*wd*k*.34,m,'gold' if leg else 'bronze',wd*k,.5,6),m),m)
    if leg:
        for (cx,cy,rr) in ((180,15,17),(287,425,14)):
            m,hs=starH(h,w,cx*k,cy*k,rr*k,rr*k*.4,4,rr*k*.5); cm=shade(hs,m,'gold',rr*k,.3,7); C,A=over(np.zeros_like(C)+.02,np.clip(G(m,5)*1.1,0,1)*.7*(1-0*m),C,A) if 0 else (C,A); C,A=over(C,A,cm,m)
    C,A=dark(C,A,4); out(name,C,A,2)
for cl in LEA: card('card_'+cl,cl)
card('card_legend','neutral',1)
HOT=((.20,.09,.03),(.56,.32,.10),(.84,.58,.24),(1,.90,.62))
def plaque(w,h,hot,k=2):
    c=16; m=svg(f'<path d="M3 {h/2} {c+3} 3H{w-c-3}L{w-3} {h/2} {w-c-3} {h-3}H{c+3}Z" fill="#fff"/>',w*k,h*k,f'0 0 {w} {h}')[...,3]; y,x=grid(h*k,w*k); v=y/(h*k); u=x/(w*k); rim=max(6,min(10,h*.10))*k
    def inn(ci,d):
        n=fbm(h*k,w*k,8,4,7)
        if hot:
            br=fbm(h*k,w*k,70,2,9,.12); gd=np.clip(1-np.abs(d-5*k)/(1.1*k),0,1); q=ramp(np.clip(.50+.34*np.exp(-((v-.24)/.20)**2)-.10*np.exp(-((v-.62)/.16)**2)+.10*np.exp(-((v-.92)/.12)**2)+(n-.5)*.14+(br-.5)*.05,0,1),HOT); return q*(1-.62*gd[...,None])
        t=.34+.30*(1-v)+(n-.5)*.35; return ramp(np.clip(t,0,1),INK)*1.5
    (C,A),d=rimmed(m,0,rim,'gold' if hot else 'bronze','enamel',inner=inn)
    for cx in (3+c*.45,w-3-c*.45):
        sm_,hs=starH(h*k,w*k,cx*k,h*k/2,min(15,h*.24)*k,min(15,h*.24)*k*.38,4,min(15,h*.24)*k*.5); C,A=over(C,A,shade(hs,sm_,'gold',14*k,.3,8),sm_)
    C,A=dark(C,A,2); out(f'btn_{int(hot)}_{w}x{h}',C,A,1)
def panel(w,h,on,k=2):
    hh,ww=h*k,w*k; y,x=grid(hh,ww); X=x/k; Y=y/k; n=fbm(hh,ww,6,5,17); n2=fbm(hh,ww,150,2,18); m=np.ones((hh,ww),np.float32); c=shade((n-.5)*14+(n2-.5)*4,m,INK,50,.5,11,spec=.08,flat=1)*1.15; r=np.random.default_rng(w*7+h)
    for i in range(int(w*h/5200)+4): sx,sy=r.random()*w,r.random()*h; q=np.exp(-(((X-sx)**2+(Y-sy)**2)/(1.1+r.random()*1.4)**2)); c+=q[...,None]*np.array([.5,.6,.95])*.35
    f=8 if on else 6; P,S=path_pts([[(5,5),(w-5,5)],[(w-5,5),(w-5,h-5)],[(w-5,h-5),(5,h-5)],[(5,h-5),(5,5)]],500); s,t=band(P,S,k,0,0,hh,ww,f); mb=np.clip((1-np.abs(t))*f*k/2+.5,0,1); ins=np.exp(-np.clip(np.minimum.reduce([X,Y,w-X,h-Y])-9,0,999)/14); c*=(1-.45*ins)[...,None]
    C,A=over(c,m*.95,shade(moulding(s,-t,16,f)*f*k*.36,mb,'gold' if on else 'bronze',f*k,.5,6),mb); C,A=over(C,A,C,mb)
    for (cx,cy) in ((6,6),(w-6,6),(6,h-6),(w-6,h-6)): sm_,hs=starH(hh,ww,cx*k,cy*k,15*k,5.4*k,4,7*k); C,A=over(C,A,shade(hs,sm_,'gold',14*k,.3,8),sm_)
    for cy in (6,h-6): sm_,hs=starH(hh,ww,w/2*k,cy*k,18*k,6*k,8,8*k); C,A=over(C,A,shade(hs,sm_,'moon',14*k,.3,8),sm_)
    C,A=dark(C,A,2); out(f'pane_{int(on)}_{w}x{h}',C,A,1)
def book(cl,w,h,k=3):
    hh,ww=h*k,w*k; y,x=grid(hh,ww); Y=y/k; u=x/ww; n=fbm(hh,ww,12,4,3); m=svg(f'<path d="M2 {h-1}V10Q2 2 10 2H{w-10}Q{w-2} 2 {w-2} 10V{h-1}Z" fill="#fff"/>',ww,hh,f'0 0 {w} {h}')[...,3]; H_=np.sin(np.pi*u)*w*.34*k+(n-.5)*12; B=(52,64,h-34,h-22)
    for b in B: H_+=9*np.clip(1-((Y-b)/3.2)**2,0,1)**.5
    C=paint(shade(H_,m,LEA[cl],40,.6,13,spec=.35),m,2)
    for b in (46,70,h-40,h-16): g=np.clip((.8-np.abs(Y-b))*k+.5,0,1)*m; C=C*(1-.8*g[...,None])+ramp(np.clip(.62+(n-.5)*.8,0,1),'gold')*.8*g[...,None]
    C,A=dark(C,m,2); out(f'book_{cl}_{w}x{h}',C,A,1)
def flat(cl,w,h,k=3): # a book lying down, its back to the reader
    hh,ww=h*k,w*k; y,x=grid(hh,ww); X=x/k; v=y/hh; n=fbm(hh,ww,14,4,3); m=svg(f'<path d="M8 2H{w-8}Q{w-2} 2 {w-2} 8V{h-8}Q{w-2} {h-2} {w-8} {h-2}H8Q2 {h-2} 2 {h-8}V8Q2 2 8 2Z" fill="#fff"/>',ww,hh,f'0 0 {w} {h}')[...,3]; H_=np.sin(np.pi*np.clip(v,0,1))**.8*h*.42*k+(n-.5)*9; B=(58,66,w-52,w-44)
    for b in B: H_+=8*np.clip(1-((X-b)/3.0)**2,0,1)**.5
    C=paint(shade(H_,m,LEA[cl],40,.6,13,spec=.35),m,2)
    for b in (52,72,w-58,w-38): g=np.clip((.9-np.abs(X-b))*k+.5,0,1)*m; C=C*(1-.85*g[...,None])+ramp(np.clip(.62+(n-.5)*.8,0,1),'gold')*.85*g[...,None]
    C,A=dark(C,m,2); out(f'flat_{cl}_{w}x{h}',C,A,1)
for l in open('sizes.txt') if len(sys.argv)>1 else []:
    f,*a=l.split(); {'btn':lambda:plaque(int(a[1]),int(a[2]),int(a[0])),'pane':lambda:panel(int(a[1]),int(a[2]),int(a[0])),'book':lambda:book(a[0],int(a[1]),int(a[2])),'flat':lambda:flat(a[0],int(a[1]),int(a[2]))}[f]()
