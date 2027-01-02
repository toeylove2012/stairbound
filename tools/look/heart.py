from metal import *
from parts import rimmed,over,dark,grid
from duo import AMB
k=5;W,H=96,52; c=H*.42; m=svg(f'<path d="M3 {H/2} {c+3} 3H{W-c-3}L{W-3} {H/2} {W-c-3} {H-3}H{c+3}Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; y,x=grid(H*k,W*k); n=fbm(H*k,W*k,8,4,7)
(C,A),d=rimmed(m,0,H*.095*k,'bronze','enamel',inner=lambda ci,d:ramp(np.clip(.44+.25*(1-y/(H*k))+(n-.5)*.35,0,1),AMB))
h=svg('<path d="M25 38C12 29 13 15 20 15 23 15 25 18 25 20 25 18 27 15 30 15 37 15 38 29 25 38Z" fill="#fff"/>',W*k,H*k,f'0 0 {W} {H}')[...,3]; q=EDT(h>.5); hh=np.sqrt(np.clip(1-(1-np.clip(q/(4.6*k),0,1))**2,0,1))*4.6*k*.8; s=np.clip(G(h,6),0,1); C=C*(1-.55*s[...,None]); C,A=over(C,A,shade(hh,h,'gold',9*k,.3,5),G(h,.7)); C,A=dark(C,A,2.5); out('hp',C,A,2)
