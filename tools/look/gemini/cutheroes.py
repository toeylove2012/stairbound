import json,cv2,numpy as np
from PIL import Image
from cut2 import cut
A='/home/claude/stairbound/apps/web-client/public/assets/'
F=json.load(open('/home/claude/stairbound/apps/godot-client/data/game.json'))['faces']
ks=sorted(set(F.values())); n=len(ks); cols=10; S=Image.new('RGB',(cols*180,((n+cols-1)//cols)*200),(92,86,122))
from PIL import ImageDraw
d=ImageDraw.Draw(S)
for i,p in enumerate(ks):
    im=np.asarray(Image.open(A+p+'.webp').convert('RGB').resize((512,512),Image.LANCZOS))
    a=cut(im,(14,4,484,506),[(0,0,60,90),(452,0,512,90)],[(205,110,310,300),(150,380,370,505)]); m=(a>.5).mean()
    Image.fromarray(np.dstack([im,(a*255).astype(np.uint8)])).save('art/b_'+p.split('/')[-1]+'.png'); j=Image.open('art/b_'+p.split('/')[-1]+'.png').resize((180,180)); x,y=(i%cols)*180,(i//cols)*200; S.paste(j,(x,y),j); d.text((x+3,y+182),p.split('/')[-1].replace('hero_','')+' %.2f'%m,fill='white')
S.save('/tmp/gm/a.jpg',quality=88); print(n)
