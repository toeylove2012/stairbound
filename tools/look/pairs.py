from PIL import Image,ImageDraw,ImageFont
import os
O='out/'; B='/tmp/gm/'; F='/home/claude/stairbound/apps/godot-client/art/Loma-Bold.otf'; os.makedirs('/home/claude/out/look',exist_ok=True)
f=ImageFont.truetype(F,40,layout_engine=ImageFont.Layout.RAQM); g=ImageFont.truetype(F,28,layout_engine=ImageFont.Layout.RAQM)
P=[('1 หน้าสู้','match',B+'m00.jpg','match','มินเนี่ยนอยู่ในโคม เลือดคือเปลวไฟ มานาคือดาว สู้กันบนขั้นบันได กดกระดิ่งจบเทิร์น'),('2 มือแรก','hand','/tmp/gb/m00.jpg','mull','การ์ดยืนบนขั้นบันได ใบที่ไม่เอา แสงจะดับ'),('3 การ์ดและเด็ค','deck',B+'06_deck.jpg','deck','เด็คกลายเป็นชั้นหนังสือ การ์ดหนึ่งใบคือหนังสือหนึ่งเล่ม'),('4 เปิดซอง','packs',B+'13_cards_up.jpg','parcel','ซองกลายเป็นโคมลอย แขวนเรียงบนสาย'),('5 ร้านค้า','shop',B+'10_stall.jpg','stall','ขายโคม ไม่ใช่ซองฟอยล์'),('6 เลือกเด็คและคู่ต่อสู้','play',B+'14_play.jpg','play','คนที่ยังไม่ปลดล็อก คือโคมที่ยังดับ'),('7 ตัวนี้เล่นยังไง','hero','/tmp/gb/02_play.jpg','heroPage',''),('8 คราฟต์การ์ด','craft',B+'07_press.jpg','press',''),('9 ห้องฝึก','training',B+'03_hall.jpg','hall','บทเรียนเรียงขึ้นบันไดทีละขั้น'),('10 เมนูหลัก','menu',B+'00_menu.jpg','menu','ภาพเดิม เปลี่ยนแค่ปุ่ม'),('11 หน้าชนะ','victory',B+'19_defeat.jpg','win','ชนะแล้วโคมของคู่ต่อสู้ติดอีกครั้ง')]
for i,(t,n,a,b,note) in enumerate(P):
    im=Image.new('RGB',(1600,1974),(14,18,40)); d=ImageDraw.Draw(im)
    for y,l,p,c in ((0,'ก่อน',a,(170,176,200)),(987,'หลัง',O+b+'.png',(255,205,110))):
        d.text((30,y+43),f'{l}  ·  {t}',font=f,fill=c,anchor='lm')
        if y and note: d.text((1570,y+43),note,font=g,fill=(225,228,240),anchor='rm')
        im.paste(Image.open(p).convert('RGB').resize((1600,900),Image.LANCZOS),(0,y+86))
    im.save(f'/home/claude/out/look/{i+1:02d}_{n}.jpg',quality=90)
m=Image.open(B+'m00.jpg').convert('RGB'); o=lambda p:Image.open(p).convert('RGB').resize((1600,900),Image.LANCZOS); hp=o('/tmp/gb/02_play.jpg'); me=o(B+'00_menu.jpg'); pl=o(B+'14_play.jpg')
s=Image.new('RGB',(1600,900),(17,22,46))
def put(im,box,x,y,h): c=im.crop(box); s.paste(c.resize((int(c.width*h/c.height),h),Image.LANCZOS),(x,y))
put(hp,(520,385,825,815),60,70,590); put(m,(880,260,1060,470),530,110,380); put(m,(690,640,1135,830),890,110,215); put(m,(1470,750,1600,900),1420,110,190); put(m,(1365,400,1535,480),1110,400,130); put(me,(1140,710,1590,880),560,690,160); put(pl,(886,232,1156,312),1080,710,100)
s.save('before_parts.png')
im=Image.new('RGB',(1600,1974),(14,18,40)); d=ImageDraw.Draw(im)
for y,l,p,c in ((0,'ก่อน','before_parts.png',(170,176,200)),(987,'หลัง',O+'parts.png',(255,205,110))): d.text((30,y+43),f'{l}  ·  ชิ้นส่วนทุกชิ้น ดูใกล้ๆ',font=f,fill=c,anchor='lm'); im.paste(Image.open(p).convert('RGB'),(0,y+86))
im.save('/home/claude/out/look/00_parts.jpg',quality=90)
