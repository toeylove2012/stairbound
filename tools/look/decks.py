from PIL import Image,ImageFilter,ImageDraw
Z=1.61; im=Image.open('/mnt/user-data/uploads/a64cf294-image.jpg').convert('RGB'); W,H=im.size
up=lambda f:Image.open(f).convert('RGB').resize((W,H),Image.LANCZOS)
lit,bare=up('art/stage.jpg'),up('art/stage_bare.png')
def patch(dst,src,boxes,f=9):
    m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m)
    for b in boxes: d.rectangle([int(v*Z) for v in b],fill=255)
    dst=dst.copy(); dst.paste(src,(0,0),m.filter(ImageFilter.GaussianBlur(f))); return dst
base=patch(im,lit,[(-20,326,134,505),(1168,664,1620,724),(1190,655,1620,920)]); base.save('deck_base.png')
patch(base,bare,[(140,262,226,374),(1380,318,1466,378)],6).save('deck_base2.png')
