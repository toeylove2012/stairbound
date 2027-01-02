# pieces of the old background that stayed on five cut-out portraits: cut away by hand, in 440 x 440
import sys
from PIL import Image,ImageDraw,ImageFilter,ImageChops
B='/home/claude/stairbound/apps/web-client/public/assets/bust/'
CUT={'hero_knight':[[(236,18),(240,37),(258,44),(274,57),(284,75),(292,92),(303,106),(307,120),(304,131),(314,140),(315,152),(309,160),(330,161),(344,167),(350,181),(368,186),(384,202),(393,222),(399,236),(425,236),(425,18)],[(128,98),(171,106),(172,125),(165,140),(162,152),(160,165),(150,174),(128,174)]],
 'hero_crusader':[[(70,50),(160,50),(171,95),(171,122),(178,143),(178,158),(165,161),(155,152),(143,166),(139,177),(112,186),(96,199),(85,218),(70,218)],[(268,105),(264,135),(256,152),(258,162),(270,158),(288,155),(297,146),(315,145),(315,105)]],
 'rakta_ember_tiger':[[(302,0),(300,99),(322,107),(342,124),(357,148),(365,168),(371,188),(374,208),(379,226),(440,226),(440,0)]],
 'red_moon_wolf':[[(238,88),(240,93),(252,104),(258,113),(262,126),(268,136),(280,136),(280,88)]]}
def trim(k,src,dst):
    im=Image.open(src+k+'.webp').convert('RGBA'); m=Image.new('L',(1760,1760),255); d=ImageDraw.Draw(m)
    for p in CUT[k]: d.polygon([(x*4,y*4) for x,y in p],fill=0)
    m=m.resize((440,440),Image.LANCZOS).filter(ImageFilter.GaussianBlur(.8)); im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); im.save(dst+k+'.webp','WEBP',quality=92,method=6)
if __name__=='__main__':
    for k in CUT: trim(k,B,sys.argv[1] if len(sys.argv)>1 else B)
