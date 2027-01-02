# the rooms of the night stair, 21:9, from Gemini's paintings
import sys
from PIL import Image
U='/mnt/user-data/uploads/Downloads/Gemini_Generated_Image_'; O='/home/claude/stairbound/apps/web-client/public/assets/ui/'
# out=ef211ca434d3e2f3 tower=728e1703a4e0f4b5 yard=0361fa4019bb3dfe
R={'archive':'a1eda5b80e220f19','landing':'c80e0602d3225e8a','market':'6a7e856bfb479afa','terrace':'e2b2f1f53ed66d79','dawn':'8441df0f641ab700'}
for a in sys.argv[1:]: k,v=a.split('='); R[k]=v
for k,v in R.items(): im=Image.open(U+v+'.jpeg').convert('RGB'); h=round(im.size[0]*9/21); y=(im.size[1]-h)//2; im=im.crop((0,max(0,y),im.size[0],max(0,y)+min(h,im.size[1]))).resize((2100,900),Image.LANCZOS); im.save(O+f'night_{k}.webp','WEBP',quality=88,method=6); print(k,im.size)
