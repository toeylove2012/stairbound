from metal import *
def frame(name,segs,W,H,ox,oy,width,k,L,foot=None,shut=None,star_at=None):
    w,h=int(W*k),int(H*k); P,S=path_pts(segs); s,t=band(P,S,k,ox,oy,h,w,width); wp=width*k
    A=np.clip((1-np.abs(t))*wp/2+.5,0,1); HH=moulding(s*1.0,t,L,width)*wp*.34
    C=paint(shade(HH,A,'bronze',wp,.55,3),A); 
    if shut:
        for i,poly in enumerate(shut):
            m=svg(f'<path d="{poly}" fill="#fff"/>',w,h,f'{ox} {oy} {W} {H}')[...,3]; d=EDT(m>.5); px=wp*1.2
            yy,xx=np.mgrid[0:h,0:w]; x=xx/k+ox; y=yy/k+oy; hh=np.clip(d/(px*.16),0,1)**.6*px*.16
            for by in (100,172): hh+=px*.10*sm(9,7,np.abs(y-by))*(d>px*.05)
            for by in (100,172):
                for bx in ((-16,-4) if i==0 else (144,156)): hh+=px*.13*np.clip(1-((x-bx)**2+(y-by)**2)/9,0,1)**.5
            ham=fbm(h,w,26,2,11+i); hh+=(ham-.5)*px*.16
            cs=paint(shade(hh,m,'iron',px,.8,21+i),m); C,A=over(cs,m,C,A) if 1 else (C,A)
    if foot:
        m=svg(f'<path d="{foot}" fill="#fff"/>',w,h,f'{ox} {oy} {W} {H}')[...,3]; yy=(np.mgrid[0:h,0:w][0]/k+oy); y0=float(foot.split('H')[0].split()[-1]); q=(yy-y0)/20
        prof=np.interp(q,[0,.1,.22,.34,.5,.66,.78,.9,1.0],[.2,.9,1,.55,.35,.55,.95,.85,.1]); d=EDT(m>.5); hh=prof*wp*.34*np.clip(d/(wp*.08),0,1)**.5
        xx=(np.mgrid[0:h,0:w][1]/k+ox); hh+=wp*.10*np.clip(1-((((xx/7.0)%1)-.5)*2.2)**2-((q-.5)/.15)**2,0,1)**.5
        cf=paint(shade(hh,m,'bronze',wp,.55,9),m); C,A=over(C,A,cf,m)
    if star_at:
        for (sx,sy,sr) in star_at:
            yy,xx=np.mgrid[0:h,0:w]; X=(xx/k+ox-sx)/sr; Y=(yy/k+oy-sy)/sr; r=np.hypot(X,Y); th=np.arctan2(Y,X); e=np.abs(((th/(np.pi/4))%1)-.5)*2; R=1-.52*(1-np.abs(e))**.9 if 0 else .42+.58*np.abs(np.cos(th*2))**6
            m=np.clip((R-r)*sr*k+.5,0,1); hh=np.clip(R-r,0,1)*sr*k*.9; cf=shade(hh,m,'gold',sr*k,.3,5); C,A=over(C,A,cf,m)
    dark=np.clip(G(A,k*1.3)*1.35,0,1); C,A=over(np.zeros_like(C)+np.array([.035,.02,.03]),dark,C,A)
    out(name,C,A,2)
U=[[(8,196),(8,84)],[(8,84),(8,44),(56,30),(70,4)],[(70,4),(84,30),(132,44),(132,84)],[(132,84),(132,196)]]
frame('unit',U,200,262,-30,-30,15,8,26,foot='M-4 190H144L132 212H8Z')
frame('unit_t',U,200,262,-30,-30,15,8,26,foot='M-4 190H144L132 212H8Z',shut=['M6 76-26 90V184L6 202Z','M134 76 166 90V184L134 202Z'])
HU=[[(6,286),(6,110)],[(6,110),(6,50),(94,30),(110,4)],[(110,4),(126,30),(214,50),(214,110)],[(214,110),(214,286)],[(214,286),(6,286)]]
frame('hero',HU,256,330,-18,-16,20,6,36,star_at=[(110,14,15),(8,110,10),(212,110,10)])
MU=[[(8,168),(8,84)],[(8,84),(8,44),(56,30),(70,4)],[(70,4),(84,30),(132,44),(132,84)],[(132,84),(132,168)],[(132,168),(8,168)]]
frame('mini',MU,160,192,-10,-10,14,6,26)
