# blank card templates out of the owner's picture of five cards
import numpy as np,cv2
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import gaussian_filter as G
SRC=np.asarray(Image.open('/mnt/user-data/uploads/e31f3f45-image.jpg').convert('RGB')).astype(np.float32)/255
W,H=520,720; OX=[20,522,1025,1530,2030]
def crop(i): return SRC[20:740,OX[i]:OX[i]+W].copy()
def rmask(x0,y0,x1,y1,r): 
    m=Image.new('L',(W*4,H*4),0); ImageDraw.Draw(m).rounded_rectangle([x0*4,y0*4,x1*4,y1*4],r*4,fill=255); return np.asarray(m.resize((W,H),Image.LANCZOS)).astype(np.float32)/255
def flat(c,x0,y0,x1,y1,thr=.03,sy=22):
    p=c[y0:y1,x0:x1]; l=p@np.array([.3,.55,.15]); o=np.sort(l,axis=1); k=max(3,int(.22*l.shape[1])); low=np.stack([np.take_along_axis(p[...,i],np.argsort(l,axis=1),1)[:,2:k].mean(1) for i in range(3)],-1); base=np.stack([G(low[:,i],sy,mode='nearest') for i in range(3)],-1)[:,None]*1.06; rng=np.random.default_rng(1); n=cv2.resize(rng.random((9,30)).astype(np.float32),(x1-x0,y1-y0),interpolation=cv2.INTER_CUBIC)-.5; f=cv2.resize(rng.random((60,160)).astype(np.float32),(x1-x0,y1-y0),interpolation=cv2.INTER_CUBIC)-.5; base=base*(1+n[...,None]*.12+f[...,None]*.06)
    d=np.abs(p-base).max(-1); m=(d>thr).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((2,2),np.uint8)); m=cv2.dilate(m,np.ones((13,13),np.uint8)).astype(np.float32); m=G(m,3)[...,None]; c[y0:y1,x0:x1]=p*(1-m)+base*m
def lay(c,x0,y0,x1,y1,src_y0,src_y1): # the spine is the same all the way down
    h=src_y1-src_y0; y=y0; k=0
    while y<y1:
        q=c0[src_y0:src_y1,x0:x1]; q=q[::-1] if k%2 else q; n=min(h,y1-y); c[y:y+n,x0:x1]=q[:n]; y+=n; k+=1
T={}
# --- a minion of the ordinary kind (Ice Wall)
c0=crop(0); c=c0.copy(); lay(c,38,62,131,438,352,420); lay(c,38,438,131,500,352,412); c[40:62,38:131]=c0[40:62,400:493][:,::-1]; c[62:84,38:60]=c0[62:84,471:493][:,::-1]
flat(c,138,456,394,500); flat(c,136,545,466,655); 
al=rmask(38,40,490,704,20); win=rmask(131,62,470,441,1); T['m']=(c,al*(1-win))
# --- a spell (Blazing Sweep): runes on the spine
c0=crop(4); s=c0.copy(); dx=8; 
bx=(44,148,122,250)
k_=c0[262:640,40:118]; s[62:262,40:118]=k_[:200][::-1]
s[40:62,40:140]=c0[40:62,402:502][:,::-1]
m0=T['m'][0]
T['s_raw']=s
# the quiet right half comes from the minion blank, only the spine is the spell's
sp=m0.copy(); r=s[40:704,38:118]; L=lambda a:(a@np.array([.3,.55,.15]))[...,None]
sp[40:704,60:117]=0
strip=s[62:704,60:117]; strip=L(strip); ref=m0[352:420,62:114].mean((0,1)); strip=np.clip(strip/np.median(strip)*ref,0,1); sp[62:704,60:117]=strip
sp[40:62,60:117]=m0[40:62,60:117]; sp[684:704,38:131]=m0[684:704,38:131]; lay_c=m0[352:420]
for y in range(440,690): sp[y,38:60]=m0[352+(y%60),38:60]; sp[y,117:131]=m0[352+(y%60),117:131]
T['s']=(sp,al*(1-win))
# --- a legend (Red-Moon Wolf)
c0=crop(3); g=c0.copy(); lay(g,32,62,126,372,334,366); 
for y in range(372,540): g[y,58:112]=c0[334+(y%32),58:112]
flat(g,142,458,446,498,.04); flat(g,138,526,446,642,.04); flat(g,138,636,428,676,.04)
al3=rmask(30,36,492,708,14); win3=rmask(125,64,468,440,1); bg=np.array([.072,.085,.19]); 
q=np.abs(c0-c0[8:30,200:400].mean((0,1))).max(-1); T['l_wolf']=(g.copy(),al3*(1-win3))
g[600:692,420:464]=g[600:692,372:416]; T['l']=(g,al3*(1-win3))
# --- small parts
def poly(c,pts,pad=0): 
    m=Image.new('L',(W*4,H*4),0); ImageDraw.Draw(m).polygon([(x*4,y*4) for x,y in pts],fill=255); return np.asarray(m.resize((W,H),Image.LANCZOS)).astype(np.float32)/255
def hexa(c,y0,y1): return poly(c,[(17,(y0+y1)/2),(34,y0),(134,y0),(151,(y0+y1)/2),(134,y1),(34,y1)])
c0=crop(0)
for n,y0,y1 in (('atk',160,229),('hp',241,308)):
    p=c0.copy(); col=p[:,84:87].mean(1,keepdims=True); p[y0+9:y1-9,86:132]=col[y0+9:y1-9]; a=hexa(p,y0,y1); Image.fromarray((np.dstack([p,a])[y0-2:y1+2,15:153]*255).clip(0,255).astype(np.uint8)).save(f'art/c_{n}.png')
c4=crop(4); a=poly(c4,[(83,150),(122,172),(122,229),(83,251),(43,229),(43,172)]); Image.fromarray((np.dstack([c4,a])[148:253,41:124]*255).clip(0,255).astype(np.uint8)).save('art/c_scroll.png')
for n,i,(x,y) in (('common',0,(87,451)),('rare',2,(88,427)),('legend',3,(84,410))):
    q=crop(i); yy,xx=np.mgrid[0:H,0:W]; r=np.abs(xx-x)/20+np.abs(yy-y)/22; a=np.clip((1.0-r)*9,0,1); Image.fromarray((np.dstack([q,a])[y-26:y+27,x-24:x+25]*255).clip(0,255).astype(np.uint8)).save(f'art/c_gem_{n}.png')
# the epic gem: the silver one in violet
q=np.asarray(Image.open('art/c_gem_common.png')).astype(np.float32)/255; l=(q[...,:3]@np.array([.3,.55,.15]))[...,None]; q[...,:3]=np.clip(np.concatenate([l*1.0,l*.62,l*1.25],-1),0,1); Image.fromarray((q*255).astype(np.uint8)).save('art/c_gem_epic.png')
# --- one colour for each class
COL={'neutral':(.36,.31,.47),'swordsman':(.50,.27,.16),'magician':(.20,.38,.60),'archer':(.24,.42,.22),'thief':(.42,.22,.52),'acolyte':(.62,.54,.34),'merchant':(.58,.40,.16),'novice':(.36,.44,.48),'striker':(.60,.24,.20),'ninja':(.24,.27,.34),'gunslinger':(.46,.36,.28),'clockwright':(.52,.42,.22),'glasswright':(.20,.50,.52),'infernal_chef':(.62,.28,.12),'grave_conductor':(.28,.40,.36)}
def tint(c,col):
    l=c@np.array([.3,.55,.15]); ref=.335; t=l/ref; col=np.array(col); o=np.where(t[...,None]<1,col*t[...,None]**1.05,col+(np.array([1,.97,.92])-col)*np.clip((t[...,None]-1)/2.2,0,1)); return np.clip(o,0,1)
def save(n,c,a): Image.fromarray((np.dstack([c,a]).clip(0,1)*255).round().astype(np.uint8)).save(f'art/{n}.png')
for k,col in COL.items():
    for kind in 'ms': c,a=T[kind]; save(f'ct_{kind}_{k}',c*.15+tint(c,col)*.85 if k=='magician' else tint(c,col),a)
# the legend keeps its gold, only the cloth of the spine and the panels turns
c,a=T['l']; w_,_=T['l_wolf']
for k,col in COL.items():
    for nm,src in (('l',c),)+((('lw',w_),) if k=='neutral' else ()):
        mx,mn=src.max(-1),src.min(-1); gold=np.clip((src[...,0]-src[...,2])*6+.1,0,1); blue=1-G(gold,1); t=tint(src*1.5,np.array(col)*.62); o=src*(1-blue[...,None])+t*blue[...,None] if k!='neutral' else src; save(f'ct_{nm}_{k}',o,a)
S=Image.new('RGB',(2080,1440),(18,22,48))
for i,n in enumerate(['ct_m_magician','ct_m_swordsman','ct_s_swordsman','ct_s_infernal_chef','ct_lw_neutral','ct_l_magician','ct_m_archer','ct_m_ninja']): p=Image.open(f'art/{n}.png'); S.paste(p,((i%4)*520,(i//4)*720),p)
S.resize((1560,1080)).save('/tmp/gm/a.jpg',quality=90)

q=np.asarray(Image.open('art/c_gem_common.png')).astype(np.float32)/255; l=(q[...,:3]@np.array([.3,.55,.15]))[...,None]; q[...,:3]=np.clip(np.concatenate([l*.50,l*.92,l*1.35],-1),0,1); Image.fromarray((q*255).astype(np.uint8)).save('art/c_gem_rare.png')
b=Image.open('art/c_scroll.png').convert('RGBA'); a=np.asarray(b).astype(np.float32); yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]; m=np.clip(29-np.maximum(np.abs(xx-42),np.abs(yy-52)*.95),0,3)/3; col=a[18:24,30:54,:3].mean((0,1)); a[...,:3]=a[...,:3]*(1-m[...,None])+col*m[...,None]; b=Image.fromarray(a.astype(np.uint8)); ic=Image.open('/home/claude/stairbound/apps/godot-client/art/kit/icon_sword.webp').convert('RGBA'); ic.thumbnail((56,56)); b.alpha_composite(ic,(42-ic.width//2,52-ic.height//2)); b.save('art/c_weapon.png')
