# Run from the project folder. The stove plate as a height map -> plate.png (normal rg, light and dark b) and plate_p.png (polish). It covers 10 x 10 units.
import numpy as np
from PIL import Image
from numpy.random import default_rng
import cv2
N=2048;R=4.3;rng=default_rng(11)
y,x=np.mgrid[0:N,0:N].astype(np.float32);x=(x+.5)/N*10-5;y=(y+.5)/N*10-5;r=np.hypot(x,y);a=np.arctan2(y,x);k=r/R
def noise(cell,oct=4,seed=0):
    g=default_rng(seed);o=np.zeros((N,N),np.float32);amp=1;t=0
    for i in range(oct):
        n=int(10/cell*2**i)+2;o+=amp*cv2.resize(g.random((n,n)).astype(np.float32),(N,N),interpolation=cv2.INTER_CUBIC);t+=amp;amp*=.55
    return o/t
def ss(e0,e1,v): v=np.clip((v-e0)/(e1-e0),0,1);return v*v*(3-2*v)
wob=(noise(.5,3,1)-.5)*.05
rings=[0,.17,.31,.47,.64,.80,.925];cuts=[1,8,12,18,24,32];h=np.zeros((N,N),np.float32);tone=np.full((N,N),.5,np.float32);edge=np.full((N,N),9.,np.float32)
for i in range(6):
    m=(k>=rings[i])&(k<rings[i+1]);n=cuts[i];ph=(a/(2*np.pi)+.5+.5/n*(i%2)+wob*.02)*n;c=np.floor(ph);f=ph-c;arc=np.minimum(f,1-f)*2*np.pi*r/n if n>1 else 9
    e=np.minimum(np.minimum(r-rings[i]*R,rings[i+1]*R-r),arc);ids=(c.astype(int)%n)+i*50;lv=default_rng(5).random(400).astype(np.float32)
    tx=default_rng(6).random(400).astype(np.float32)-.5;ty=default_rng(7).random(400).astype(np.float32)-.5
    h=np.where(m,.05*lv[ids]+.012*(tx[ids]*x+ty[ids]*y),h);tone=np.where(m,.38+.34*default_rng(8).random(400).astype(np.float32)[ids],tone);edge=np.where(m,e,edge)
chip=noise(.35,4,2);gap=.030+.05*ss(.56,.75,chip)                       # chipped edges
h+=.075*ss(gap*.4,gap*1.9,edge)                                          # tiles stand above their joints, with a worn shoulder
h+=(noise(.9,5,3)-.5)*.05+(noise(.10,3,4)-.5)*.022                        # hammered, pitted
pit=ss(.70,.80,noise(.16,2,9));h-=pit*.018
# cracks and scratches
cr=np.zeros((N,N),np.float32)
for i in range(46):
    p=rng.uniform(-3.6,3.6,2);d=rng.uniform(0,6.28);pts=[p.copy()]
    for j in range(rng.integers(6,18)): d+=rng.normal(0,.42);p=p+np.array([np.cos(d),np.sin(d)])*.16;pts.append(p.copy())
    cv2.polylines(cr,[((np.array(pts)+5)/10*N*8).astype(np.int32)],False,1.,int(rng.integers(1,4)),cv2.LINE_AA,3)
for i in range(420):
    p=rng.uniform(-4.2,4.2,2);d=np.arctan2(p[1],p[0])+np.pi/2+rng.normal(0,.35);q=p+np.array([np.cos(d),np.sin(d)])*rng.uniform(.15,1.1)
    cv2.line(cr,tuple(((p+5)/10*N*8).astype(int)),tuple(((q+5)/10*N*8).astype(int)),float(rng.uniform(.15,.4)),1,cv2.LINE_AA,3)
cr=cv2.GaussianBlur(cr,(0,0),1.1)*(k<.92);h-=cr*.035
# rim: a raised ring with bolts and notches
rim=ss(.925,.94,k)*(1-ss(.985,1.0,k));h=np.where(k>.925,.05+.16*rim+(noise(.4,4,13)-.5)*.04,h);b=(a/(2*np.pi)+.5)*40;fb=(b-np.floor(b)-.5)*2*np.pi*r/40;db=np.hypot(fb,r-.962*R);h+=.05*(1-ss(.055,.075,db))*(1-.4*ss(.0,.03,.03-np.abs(fb)))*(k>.93)
b8=(a/(2*np.pi)+.5)*8;f8=np.abs(b8-np.round(b8))*2*np.pi*r/8;h-=.10*(1-ss(.05,.09,f8))*(k>.925)*(k<1)
h=cv2.GaussianBlur(h,(0,0),1.3)
gy,gx=np.gradient(h,10/N);s=1.15;nx,ny=-gx*s,-gy*s;l=np.sqrt(nx*nx+ny*ny+1);nx/=l;ny/=l
ao=np.clip(.5+(h-cv2.GaussianBlur(h,(0,0),26))*9,0,1);light=np.clip(tone*(.55+.75*ao)*(1-.55*np.clip(cr,0,1))*(1-.10*pit)+.12*rim,0,1)
pol=np.clip(ss(.45,.75,noise(.6,4,21))*.6+ss(.06,.0,np.abs(edge-gap*2.2))*.7*(k<.925)+.45*rim-.5*pit,0,1) # worn bright shoulders
o=np.dstack([nx*.5+.5,ny*.5+.5,light,pol]);o=cv2.resize(o,(1024,1024),interpolation=cv2.INTER_AREA);A=(np.clip(o,0,1)*255).astype(np.uint8)
Image.fromarray(A[...,:3]).save('art/plate.png');Image.fromarray(A[...,3]).save('art/plate_p.png')
import os;print([os.path.getsize('art/'+f) for f in('plate.png','plate_p.png')])
