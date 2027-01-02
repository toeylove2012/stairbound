# sheets of things that fly (4 x 2, magenta ground) -> apps/godot-client/art/fly/<name>.webp, upright, pointing up: python3 fly.py sheet.jpeg name1,name2,...
import sys
from PIL import Image
from key import key,parts
OUT='/home/claude/stairbound/apps/godot-client/art/fly/'
o=key(Image.open(sys.argv[1])); ps=parts(o,8000); H=o.shape[0]; ps.sort(key=lambda s:((s[0].start+s[0].stop)/2>H/2,s[1].start)); names=sys.argv[2].split(','); print(o.shape,len(ps)); assert len(ps)==len(names)
for s,n in zip(ps,names):
    im=Image.fromarray(o[s]); im.thumbnail((256,256),Image.LANCZOS); c=Image.new('RGBA',(im.width+4,im.height+4)); c.paste(im,(2,2)); c.save(OUT+n+'.webp','WEBP',quality=92,method=6); print(n,c.size)
