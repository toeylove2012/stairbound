import cv2,numpy as np,json
from PIL import Image
A='/home/claude/stairbound/apps/web-client/public/assets/'; D=json.load(open('data.json')); C=D['cards']
# id: rect, background hints, figure hints (640 x 480)
R={'sw_orc_warrior':((60,10,420,452),[(478,0,640,480),(455,362,640,480),(0,464,640,480),(0,0,238,92),(340,0,640,104),(232,0,262,70),(300,400,360,450)],[(250,80,380,330),(120,170,210,400),(240,385,286,440),(372,385,425,436)]),
'neu_kobold_archer':((120,8,370,452),[(365,0,640,112),(436,0,640,258),(470,0,640,480),(344,122,360,176),(0,0,170,60)],[(215,60,300,190),(190,330,460,410),(250,230,330,290)]),
'sw_haunted_armor':((150,5,330,470),[(130,300,238,480),(405,210,520,480),(0,0,170,60),(400,0,520,110),(309,410,322,450),(0,0,235,150)],[(270,100,380,260),(300,40,350,90),(268,330,298,440),(336,330,368,450)]),
'mg_clocktower_witch':((120,55,420,385),[(100,40,205,180),(425,50,560,190),(405,330,560,470),(120,380,240,470),(0,0,110,480),(320,395,420,480)],[(290,160,360,290),(300,70,340,110)]),
'lord_red_moon_wolf':((20,40,540,425),[(120,294,176,316),(338,318,384,360),(0,0,100,150),(0,150,92,300),(420,0,640,110),(560,0,640,480),(440,330,470,380)],[(150,180,230,260),(300,130,420,230),(70,410,500,440)]),
'neu_ghoul':((120,20,360,445),[(480,140,640,480),(404,262,640,480),(374,300,404,480),(330,0,640,70),(0,0,190,150),(0,0,140,480)],[(250,120,330,260),(424,180,452,236),(300,40,340,90)]),
'mg_ice_wall':((130,25,420,445),[(90,80,212,330),(446,150,640,345),(0,0,300,64),(330,0,640,56),(0,0,200,120),(420,0,640,140)],[(270,120,400,400)])}
def cut(img,rect,bg,fg,it=7,blur=1.1):
    b=cv2.cvtColor(img,cv2.COLOR_RGB2BGR); m=np.zeros(b.shape[:2],np.uint8); u,v=np.zeros((1,65)),np.zeros((1,65)); cv2.grabCut(b,m,rect,u,v,it,cv2.GC_INIT_WITH_RECT)
    for (x0,y0,x1,y1) in bg: m[y0:y1,x0:x1]=0
    for (x0,y0,x1,y1) in fg: m[y0:y1,x0:x1]=1
    u,v=np.zeros((1,65)),np.zeros((1,65)); cv2.grabCut(b,m,None,u,v,it,cv2.GC_INIT_WITH_MASK)
    a=((m==1)|(m==3)).astype(np.uint8); a=cv2.morphologyEx(a,cv2.MORPH_OPEN,np.ones((4,4),np.uint8)); n,lb,st,_=cv2.connectedComponentsWithStats(a); a=(lb==1+np.argmax(st[1:,4])).astype(np.uint8); a=cv2.erode(a,np.ones((2,2),np.uint8)).astype(np.float32); return cv2.GaussianBlur(a,(0,0),blur)
if __name__=='__main__':
    S=Image.new('RGB',(1800,1100),(90,84,120)); x=y=0
    for k,(r,bg,fg) in R.items():
        im=np.asarray(Image.open(A+C[k]['art']+'.webp').convert('RGB').resize((640,480),Image.LANCZOS)); a=cut(im,r,bg,fg); i=Image.fromarray(np.dstack([im,(a*255).astype(np.uint8)])); bb=i.getchannel('A').point(lambda v:255*(v>20)).getbbox(); i=i.crop(bb); i.save(f'art/cut_{k}.png'); j=i.copy(); j.thumbnail((440,350)); S.paste(j,(x,y),j); x+=450
        if x>=1800: x=0; y+=360
    for h,rect,bg,fg in (('swordsman',(20,4,470,506),[(0,0,60,120),(440,0,512,150)],[(200,80,320,300),(140,330,400,500),(392,300,452,385)]),('magician',(20,4,470,506),[(0,0,100,120),(420,0,512,160),(170,0,345,60),(142,140,186,225),(366,120,500,182)],[(200,80,320,300),(150,330,380,500)])):
        im=np.asarray(Image.open(A+D['faces'][h]+'.webp').convert('RGB').resize((512,512))); a=cut(im,rect,bg,fg); i=Image.fromarray(np.dstack([im,(a*255).astype(np.uint8)])); i.save(f'art/bust_{h}.png'); j=i.copy(); j.thumbnail((380,380)); S.paste(j,(x,720),j); x=(x+450)%1800
    S.save('/tmp/gm/a.jpg',quality=88)
