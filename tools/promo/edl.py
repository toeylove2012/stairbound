import subprocess,sys
from PIL import Image,ImageDraw,ImageFont
F=sys.argv[1]; P='/tmp/promo/'
# piece, first frame, last frame, enlargement
E=[('ronin',205,262,1.0),('play',72,235,1.0),('play',268,366,1.0),('parry',60,112,1.0),('dodge',61,106,1.3),('flambe',165,200,1.0),('flambe',352,412,1.0),('prism',283,350,1.12),('ronin',127,402,1.0),('logo',78,283,1.0)]
T=[0.0]
for n,a,b,z in E: T.append(T[-1]+(b-a)/30)
print([round(t,2) for t in T])
C=[(0.25,T[1]-0.05,'เขาชักดาบ… แค่ครั้งเดียว'),(T[1]+0.3,T[1]+3.3,'การ์ดทุกใบ มีท่าของตัวเอง'),(T[1]+4.0,T[3]-0.4,'เรียกราชาไฟ เผาทั้งกระดาน'),(T[3]+0.1,T[4]-0.05,'ตีมา… ปัดกลับ'),(T[4]+0.05,T[5]-0.05,'ยิงมา… ก็หลบ'),(T[5]+0.2,T[8]-0.1,'14 ฮีโร่  14 วิธีชนะ'),(T[8]+0.3,T[8]+2.6,'ศัตรูเต็มกระดาน?'),(T[8]+3.3,T[8]+5.6,'เรียกเขา')]
f=ImageFont.truetype(F,80,layout_engine=ImageFont.Layout.RAQM); inp=[]; g=[]
for i,(n,a,b,z) in enumerate(E):
    inp+=['-ss',f'{a/30:.4f}','-t',f'{(b-a)/30:.4f}','-i',f'{P}{n}.avi']; crop=f',crop=iw/{z}:ih/{z}:(iw-ow)/2:(ih-oh)*0.35,scale=1920:1080:flags=lanczos' if z!=1 else ''
    d=(b-a)/30; g.append(f'[{i}:v]setpts=PTS-STARTPTS,fps=30{crop},setsar=1,format=yuv420p[v{i}];[{i}:a]asetpts=PTS-STARTPTS,afade=t=in:d=0.03,afade=t=out:st={d-0.06:.3f}:d=0.06,aresample=48000[a{i}]')
g.append(''.join(f'[v{i}][a{i}]' for i in range(len(E)))+f'concat=n={len(E)}:v=1:a=1[v][fx]'); last='v'; k=len(E)
for j,(s,e,t) in enumerate(C):
    im=Image.new('RGBA',(1920,150)); d=ImageDraw.Draw(im); d.text((960,72),t,font=f,anchor='mm',fill=(255,240,208,255),stroke_width=7,stroke_fill=(18,8,4,235)); im.save(f'{P}c{j}.png')
    inp+=['-loop','1','-framerate','30','-t',f'{e-s:.3f}','-i',f'{P}c{j}.png']; g.append(f'[{k}:v]format=rgba,fade=t=in:d=0.12:alpha=1,fade=t=out:st={e-s-0.15:.3f}:d=0.15:alpha=1,setpts=PTS+{s:.3f}/TB[c{j}];[{last}][c{j}]overlay=0:890:eof_action=pass[o{j}]'); last=f'o{j}'; k+=1
hit=T[8]+(float(sys.argv[2])-127)/30; end=T[-1]
inp+=['-ss',sys.argv[3],'-t',f'{end:.3f}','-i','/home/claude/stairbound/apps/godot-client/music/boss.mp3']
vol=f"if(lt(t,{T[1]:.2f}),0.12,if(lt(t,{T[8]:.2f}),0.42,if(lt(t,{hit-0.5:.2f}),0.20,if(lt(t,{hit:.2f}),0,if(lt(t,{T[9]:.2f}),0.42,if(lt(t,{T[9]+0.5:.2f}),0.05,0.45))))))"
g.append(f"[{k}:a]aresample=48000,volume='{vol}':eval=frame,afade=t=out:st={end-1.6:.2f}:d=1.6[mu];[fx]volume=1.0[f];[f][mu]amix=inputs=2:normalize=0,loudnorm=I=-15:TP=-1.5:LRA=11,aresample=48000[a]")
g.append(f'[{last}]fade=t=out:st={end-0.5:.2f}:d=0.5[vv]')
r=['ffmpeg','-v','error','-y']+inp+['-filter_complex',';'.join(g),'-map','[vv]','-map','[a]','-r','30','-c:v','libx264','-preset','medium','-crf','23','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',P+'out.tmp.mp4']
if subprocess.run(r).returncode==0: subprocess.run(['mv',P+'out.tmp.mp4',P+'out.mp4'])
print('captions',[(round(s,2),round(e,2),t) for s,e,t in C],'hit',round(hit,2),'end',round(end,2))
