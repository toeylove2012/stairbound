# A new song for a match: its tempo, its great moments and the loops that sound alike at both ends.
#   python3 tools/audio/songs.py hero_new          the strongest tempos (say the one that fits; AI songs keep a whole number)
#   python3 tools/audio/songs.py hero_new 140      then: fine tempo, steps up in level (choose `drop`), loops of whole bars (choose `from`, `to`)
# Beats found here lie about 0.07 s late (the window of the measure); OFF takes that away.
import subprocess,numpy as np,re,sys
SR=11025;H=110;r=SR/H
def load(f): return np.frombuffer(subprocess.run(['ffmpeg','-v','quiet','-i',f'apps/godot-client/music/{f}.mp3','-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout,np.float32)
def feat(x):
    n=(len(x)-512)//H; i=np.arange(n)[:,None]*H+np.arange(512); S=np.log1p(20*np.abs(np.fft.rfft(x[i]*np.hanning(512),axis=1)))
    return S[:,:160]
def loud(f):
    o=subprocess.run(['ffmpeg','-hide_banner','-i',f'apps/godot-client/music/{f}.mp3','-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True).stderr; return re.findall(r'I:\s+(-?[\d.]+) LUFS',o)[-1],re.findall(r'Peak:\s+(-?[\d.]+)',o)[-1]
def bpm(S,a,b):
    o=np.maximum(np.diff(S,axis=0),0).sum(1); t=(np.arange(len(o))+1)*H/SR+256/SR; m=(t>a)&(t<b); o=o-np.convolve(o,np.ones(101)/101,'same'); B=np.arange(70,190,.02); p=np.array([abs((o[m]*np.exp(2j*np.pi*t[m]*q/60)).sum()) for q in B]); return B,p,o,t,m
def like(F,a,b,w=3.0,back=None):
    n=int(w*r); i=int(a*r); j=int(b*r); h=n//2
    if i-h<0 or j-h<0: h=min(i,j)
    e=min(n-h,len(F)-j,len(F)-i); A=F[i-h:i+e];C=F[j-h:j+e]; 
    if h+e<int(1.2*r): return None
    A=A-A.mean(0);C=C-C.mean(0); return float((A*C).sum()/np.sqrt((A*A).sum()*(C*C).sum()))
if len(sys.argv) == 2:
    x = load(sys.argv[1]); B, p, *_ = bpm(feat(x), 5, len(x) / SR - 5)
    for _i in range(5): k = p.argmax(); print('%.2f' % B[k], round(float(p[k] / p.max()), 2)); p = np.where(abs(B - B[k]) < 2, 0, p)
    sys.exit()
OFF=0.072
for f, b0 in [(sys.argv[1], float(sys.argv[2]))]:
    x=load(f); S=feat(x); L=len(x)/SR; o=np.maximum(np.diff(S,axis=0),0).sum(1); t=(np.arange(len(o))+1)*H/SR+256/SR; o=o-np.convolve(o,np.ones(101)/101,'same'); m=(t>5)&(t<L-6)
    B=np.arange(b0-.15,b0+.15,.002); p=np.array([abs((o[m]*np.exp(2j*np.pi*t[m]*q/60)).sum()) for q in B]); q=B[p.argmax()]; q=round(q) if abs(q-round(q))<.03 else q; be=60/q; z=(o[m]*np.exp(2j*np.pi*t[m]/be)).sum(); ph=(np.angle(z)/(2*np.pi)*be-OFF)%be
    n=int((L-ph)/be); g=ph+np.arange(n)*be; e=np.convolve(x**2,np.ones(int(.4*SR))/int(.4*SR),'same'); lv=lambda a,b: 10*np.log10(e[int(max(0,a)*SR):int(min(L,b)*SR)].mean()+1e-9)
    print(f"== {f} {L:.1f}s bpm {q:.3f} beat {be:.4f} phase {ph:.3f}")
    # great moments: a step up in level that stays, on a beat
    d=[(lv(a+.1,a+5)-lv(a-2.0,a-.1), a, lv(a,a+8)) for a in g if 6<a<L-35]; d.sort(reverse=True); out=[]
    for s,a,l in d:
        if all(abs(a-c[1])>6 for c in out) and l>-19: out.append((round(s,1),round(a,2),round(l,1)))
        if len(out)>=7: break
    print('  steps up (dB, at, level after):',out)
    # loops: whole bars, 4 s windows alike; vectorised by beat
    w=int(2.0*r); idx=[int(a*r) for a in g]; W={}
    for i,j in enumerate(idx):
        if j-w>=0 and j+w<len(S): A=S[j-w:j+w]; A=(A-S.mean(0)).ravel().astype(np.float32); W[i]=A/np.linalg.norm(A)
    ks=sorted(W); M=np.stack([W[k] for k in ks]); G=M@M.T; best=[]
    for i,a in enumerate(ks):
        for j,c in enumerate(ks):
            if (c-a)%4==0 and (c-a)*be>=44: best.append((float(G[i,j]),a,c))
    best.sort(reverse=True); shown=[]
    for s,a,c in best:
        if all(abs(g[a]-u[1])>4 or abs(g[c]-u[2])>4 for u in shown): shown.append((round(s,3),round(float(g[a]),3),round(float(g[c]),3),(c-a)//4, round(lv(g[c]-2,g[c]),1), round(lv(g[a],g[a]+2),1)))
        if len(shown)>=9: break
    print('  loops (like, from, to, bars, level out, level in):'); [print('    ',u) for u in shown]
    print('  level each 6 s:',[round(lv(a,a+6)) for a in np.arange(0,L-6,6)])
