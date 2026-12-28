import glob,io,os
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
def f(p):
    n=os.path.getsize(p)
    if n<60000: return 0
    i=Image.open(p)
    if getattr(i,'is_animated',False): return 0
    b=io.BytesIO(); i.save(b,'WEBP',quality=82,method=4)
    if b.tell()<n*.85: open(p,'wb').write(b.getvalue()); return n-b.tell()
    return 0
if __name__=='__main__':
    L=glob.glob('/tmp/play/www/assets/ow/**/*.webp',recursive=True);print(len(L),Image.open(L[0]).size)
    with ProcessPoolExecutor(2) as e: print(sum(e.map(f,L,chunksize=8))/1e6,'MB saved')
