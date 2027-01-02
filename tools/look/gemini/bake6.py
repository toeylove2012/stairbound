# The kit of the night stair: plates of steel and bronze, signs, lanterns (sheets kit1, ico1, ico2, emb; cut by key.py)
import numpy as np,sys,os
from PIL import Image
from key import parts
C='/home/claude/stairbound/apps/godot-client/art/'; os.makedirs(C+'kit',exist_ok=True); os.makedirs(C+'ln',exist_ok=True)
def sheet(n): o=np.load(n+'.npy'); return o,sorted(parts(o),key=lambda s:(round(s[0].start/300),s[1].start))
def cut(o,s,pad=4): a=o[max(0,s[0].start-pad):s[0].stop+pad,max(0,s[1].start-pad):s[1].stop+pad]; return Image.fromarray(a)
def crisp(im): a=np.asarray(im).copy(); al=a[...,3]/255.; a[...,3]=(np.clip((al-.34)/.66,0,1)*255).astype(np.uint8); return Image.fromarray(a)
def fit(im,z): k=z/max(im.size); return im.resize((round(im.size[0]*k),round(im.size[1]*k)),Image.LANCZOS)
def put(im,f): im.save(C+f+'.webp','WEBP',quality=95,method=6); print(f,im.size)
def plates():
    o,_=sheet('kit1'); by={k:cut(o,(slice(y,y+h),slice(x,x+w)),0) for k,(x,y,w,h) in {'panel':(1676,81,943,954),'plate':(105,83,1131,291),'plate_on':(105,442,1131,291),'strip':(104,799,1484,281),'sq_on':(2196,1140,324,311),'sq':(1774,1142,323,307),'bar':(105,1144,1483,305)}.items()}
    for k in ['plate','plate_on']:
        for s,h in [('',146),('_m',92),('_s',62)]: im=by[k]; put(im.resize((round(im.size[0]*h/im.size[1]),h),Image.LANCZOS),'kit/'+k+s)
    put(fit(by['panel'],384),'kit/panel'); put(fit(by['strip'],742),'kit/strip')
    b=by['bar']; w,h=b.size; n=Image.new('RGBA',(380*2+60,h)); n.paste(b.crop((0,0,380,h)),(0,0)); n.paste(b.crop((w-380,0,w,h)),(440,0)); n.paste(b.crop((330,0,390,h)),(380,0)); put(n.resize((round(820*64/h),64),Image.LANCZOS),'kit/slot')
    for k in ['sq','sq_on']: put(fit(by[k],132),'kit/'+k)
def signs():
    for f,names in [('ico1',['shut','lit','five','coin','oil','book','bell','lamp']),('ico2',['dummy','comet','cards','lock','wheel','back','dark','stair'])]:
        o,ps=sheet(f); ps=sorted(ps,key=lambda s:(s[0].start+s[0].stop>o.shape[0],s[1].start)); assert len(ps)==8,(f,len(ps))
        for s,n in zip(ps,names):
            im=cut(o,s); im=crisp(im) if n not in ['comet'] else im
            bb=im.getbbox(); im=im.crop(bb)
            if n in ['shut','lit','five']: put(fit(im,560),'ln/'+n)
            z=max(im.size); q=Image.new('RGBA',(z,z)); q.paste(im,((z-im.size[0])//2,(z-im.size[1])//2)); put(q.resize((168,168),Image.LANCZOS),'kit/ic_'+n)
def emblems():
    o,_=sheet('emb'); H,W=o.shape[:2]; names='swordsman magician thief archer acolyte merchant novice striker ninja gunslinger clockwright glasswright infernal_chef grave_conductor'.split(); big=parts(o,60000); print(len(big)); big=sorted(big,key=lambda s:(int((s[0].start+s[0].stop)/2/(H/3)),s[1].start)); assert len(big)==14
    for s,n in zip(big,names):
        im=crisp(cut(o,s)); z=max(im.size); q=Image.new('RGBA',(z,z)); q.paste(im,((z-im.size[0])//2,(z-im.size[1])//2)); put(q.resize((176,176),Image.LANCZOS),'kit/sign_'+n)
def things():
    o,_=sheet('ico3'); B={'step_on':(914,144,498,538),'step':(189,148,503,532),'go':(1568,201,1019,430),'oilpress':(1872,785,453,637),'flag':(159,806,564,605),'next':(1094,863,500,499)}
    for k,(x,y,w,h) in B.items():
        im=crisp(cut(o,(slice(y,y+h),slice(x,x+w)),2)); im=im.crop(im.getbbox()); z={'go':560,'oilpress':460,'flag':360,'next':120}[k]; put(fit(im,z),'kit/'+k)
for a in sys.argv[1:]: globals()[a]()
