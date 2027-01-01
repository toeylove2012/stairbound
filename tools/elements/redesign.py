import math,re,os
from PIL import Image
import numpy as np
exec(open('el3.py').read().split("css+=")[0])
# ---- frames made of the element
M={'fire':['#120302','#4a0d04','#a8300a','#ff8a2a','#fff0a0'],'water':['#020a1e','#0a2c66','#1f6fc4','#7fd0ff','#f2fcff'],'wood':['#0b0602','#3a2210','#74481f','#b98a4a','#f0dca0'],'earth':['#0e0a07','#3b3028','#77675a','#b5a48f','#f2e8d6'],'bolt':['#0a0a14','#2b2b45','#6a6a86','#ffd21a','#fffde0'],'wind':['#03110f','#0f4a45','#3a9c90','#a6f0e0','#ffffff'],'holy':['#2a1c06','#8a6420','#d9b25a','#fff0c0','#ffffff'],'shadow':['#05020c','#1f0f3c','#4b2690','#a066ff','#f0dcff']}
fr=np.array(Image.open('frame.webp').convert('RGBA')).astype(float)
L=(fr[...,:3]@[.3,.59,.11]); a_=fr[...,3]>40; lo,hi=np.percentile(L[a_],[2,98]); L=np.clip((L-lo)/(hi-lo),0,1)
for k,v in M.items():
    c=np.array([[int(x[i:i+2],16) for i in(1,3,5)] for x in v]); t=L*4; i=np.minimum(t.astype(int),3); f=(t-i)[...,None]; o=c[i]*(1-f)+c[i+1]*f
    Image.fromarray(np.dstack([o,fr[...,3]]).astype('uint8')).save(f'fr_{k}.png')
# ---- cut stones: every element has a shape of its own
S={'fire':'<path d="M52 6c5 15 25 25 25 50 0 20-13 34-28 34S20 77 20 58c0-12 6-20 12-28 1 8 5 12 9 13C40 28 44 16 52 6z"/>','water':'<path d="M50 6c11 20 31 35 31 56 0 18-14 32-31 32S19 80 19 62C19 41 39 26 50 6z"/>','wood':'<path d="M88 10C50 8 14 26 14 62c0 6 1 12 4 17l-8 13 9 5 8-12c5 3 11 4 17 4C80 88 92 50 88 10z"/>','earth':'<path d="M30 12 68 8l24 28-6 36-28 20-34-6L8 52z"/>','bolt':'<path d="M64 4 18 56h23L28 96l54-56H57z"/>','wind':'<path id="w" d="M50 50C40 30 50 8 74 8c-6 6-6 12 0 18 10 12-4 28-24 24z"/><path d="M50 50C40 30 50 8 74 8c-6 6-6 12 0 18 10 12-4 28-24 24z" transform="rotate(120 50 50)"/><path d="M50 50C40 30 50 8 74 8c-6 6-6 12 0 18 10 12-4 28-24 24z" transform="rotate(240 50 50)"/>','holy':'<path d="M50 2l11 28 27-18-18 27 28 11-28 11 18 27-27-18-11 28-11-28-27 18 18-27L2 50l28-11-18-27 27 18z"/>','shadow':'<path d="M66 6A45 45 0 1 0 94 66 38 38 0 0 1 66 6z"/>'}
FA={'earth':'M30 12 44 40 68 8M44 40 92 36M44 40 58 92M44 40 8 52M44 40 86 72','fire':'M52 6 46 52 20 58M46 52 77 56M46 52 49 90','water':'M50 6 42 52 19 62M42 52 81 62M42 52 50 94','wood':'M88 10 44 54 18 79M44 54 40 22M44 54 78 58','bolt':'M64 4 44 52 18 56M44 52 82 40M44 52 28 96','wind':'','holy':'M2 50 98 50M50 2 50 98M12 12 88 88M88 12 12 88','shadow':'M66 6 40 50 22 80M40 50 94 66M40 50 22 26'}
G2={'fire':('#8c1400','#ff5a14','#ffd76a'),'water':('#062a86','#2089ff','#b6ecff'),'wood':('#0d4a10','#3fae2a','#d3ff9a'),'earth':('#4a2a12','#b0733a','#ffdfa8'),'bolt':('#b06a00','#ffd21a','#fffff0'),'wind':('#0a5f58','#2fd3bd','#eafffa'),'holy':('#b98324','#ffe9ae','#ffffff'),'shadow':('#25084f','#8138ee','#e2c4ff')}
q=0
def gem(k,s,glow=0,style=''):
    global q; q+=1; a,b,c=G2[k]; p=S[k].replace('id="w"','')
    return f'''<svg width="{s}" height="{s}" viewBox="-10 -10 120 120" style="overflow:visible;{f'filter:drop-shadow(0 0 {glow}px {b}) drop-shadow(0 0 {glow/2}px {b});' if glow else 'filter:drop-shadow(0 3px 3px #0009);'}{style}"><defs><linearGradient id="a{q}" x1=".2" y1="0" x2=".7" y2="1"><stop offset="0" stop-color="{c}"/><stop offset=".42" stop-color="{b}"/><stop offset="1" stop-color="{a}"/></linearGradient><linearGradient id="b{q}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff0be"/><stop offset=".45" stop-color="#c98a35"/><stop offset="1" stop-color="#6b3a10"/></linearGradient><clipPath id="c{q}">{p}</clipPath></defs><g stroke-linejoin="round"><g fill="#120804" stroke="#120804" stroke-width="19">{p}</g><g fill="url(#b{q})" stroke="url(#b{q})" stroke-width="13">{p}</g><g fill="#1a0c04" stroke="#1a0c04" stroke-width="3">{p}</g><g fill="url(#a{q})">{p}</g><g clip-path="url(#c{q})"><path d="{FA[k]}" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="2.4"/><ellipse cx="34" cy="26" rx="34" ry="24" fill="#fff" opacity=".28"/><path d="M0 100L100 60V110H0z" fill="#000" opacity=".16"/></g></g></svg>'''
def orn(k): # what grows out of the frame, behind it
    o='';H={'fire':(9,-150,-30,34),'wood':(9,-152,-28,31),'earth':(9,-150,-30,30),'water':(9,-150,-30,28),'bolt':(7,-146,-34,40),'wind':(7,-150,-36,34),'holy':(11,-155,-25,32),'shadow':(9,-150,-30,32)}[k]; n,a0,a1,z=H; a,b,c=G2[k]
    sh={'fire':'<path d="M50 0C64 30 82 48 78 78 74 100 26 100 22 78 18 58 40 40 50 0z"/>','wood':'<path d="M50 0C84 26 84 66 50 100 16 66 16 26 50 0z"/><path d="M50 10V96" stroke="#0d3a0c" stroke-width="5"/>','earth':'<path d="M50 0 80 40 72 100H26L16 48z"/><path d="M50 0 46 46 72 100 80 40z" fill="#0004"/>','water':'<path d="M50 0c10 26 30 44 30 66 0 20-14 34-30 34S20 86 20 66C20 44 40 26 50 0z"/>','bolt':'<path d="M60 0 26 52h20L36 100h28l6-34 12-26H56z"/>','wind':'<path d="M30 100C20 50 40 10 90 0 70 20 90 40 70 60 60 74 50 80 48 100z"/>','holy':'<path d="M50 0 70 100H30z"/>','shadow':'<path d="M20 100C20 50 40 20 78 0 60 40 80 60 70 100z"/>'}[k]
    for i in range(n):
        t=math.radians(a0+(a1-a0)*i/(n-1)); s=z*(1.12 if i%2==0 else .78); x,y=56*math.cos(t),72*math.sin(t); r=math.degrees(math.atan2(math.sin(t)/76,math.cos(t)/60))+90
        if k=='fire': r*=.55
        o+=f'<g transform="translate({x:.1f} {y:.1f}) rotate({r:.1f}) scale({s/100:.3f}) translate(-50 -86)" fill="url(#o{k})" stroke="#120804" stroke-width="7" stroke-linejoin="round">{sh}</g>'
    return f'<defs><linearGradient id="o{k}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c}"/><stop offset=".5" stop-color="{b}"/><stop offset="1" stop-color="{a}"/></linearGradient></defs>'+o
def floor(k): # what lies on the ground under him
    a,b,c=G2[k]
    if k=='water': return ''.join(f'<ellipse cx="0" cy="62" rx="{r}" ry="{r*.42}" fill="{f}" stroke="{s}" stroke-width="3" opacity="{o}"/>' for r,f,s,o in((104,'#1c7dff','#c8f0ff',.72),(82,'none','#d8f6ff',.8),(60,'none','#d8f6ff',.6)))
    return f'<ellipse cx="0" cy="62" rx="104" ry="44" fill="{b}" stroke="{c}" stroke-width="3" opacity=".7"/>'
def u(pic,w,atk,hp,frame='',behind='',own='',top_='',coat_='',extra=''):
    z=w/200; f=f'fr_{frame}.png' if frame else 'frame.webp'
    im=lambda src,x,y,ww,hh,st='':f'<img src="{src}" style="position:absolute;left:{100+x-ww/2}px;top:{120+y-hh/2}px;width:{ww}px;height:{hh}px;{st}">'
    num=lambda t,x,y:f'<div style="position:absolute;left:{100+x-30}px;top:{120+y-21}px;width:60px;font-size:31px;line-height:42px;color:#fff;-webkit-text-stroke:5px #120804;paint-order:stroke fill">{t}</div>'
    g=lambda s,x,y,ww:f'<div style="position:absolute;left:{100+x-ww/2}px;top:{120+y-ww/2}px;line-height:0">{s}</div>'
    co=f'<div style="position:absolute;left:{100-84.9}px;top:{120-95.8}px;transform:scale(.3125);transform-origin:0 0">{coat_}</div>' if coat_ else ''
    return f'<div style="width:{w}px;height:{240*z:.0f}px;margin:auto"><div style="position:relative;width:200px;height:240px;transform:scale({z});transform-origin:0 0;text-align:center"><svg style="position:absolute;left:0;top:0;overflow:visible" width="200" height="240" viewBox="-100 -120 200 240">{behind}</svg><div style="position:absolute;left:{100-48}px;top:{120-65}px;width:97px;height:134px;border-radius:50%;background:#111 url({pic}.webp) 50% 50%/auto 104%"></div>{co}{im(f,0,0,134,168,"filter:drop-shadow(4px 8px 3px #0007)")}{im("badge_atk2.webp",-47,62,56,56)}{im("badge_hp.webp",48,60,50,56)}{num(atk,-46,60)}{num(hp,48,61)}{g(gem(own,44),0,-80,44) if own else ""}{g(gem(top_,58,14),0,-86,58) if top_ else ""}{extra}</div></div>'
orb=''.join(f'<div style="position:absolute;left:{100+x-s/2}px;top:{120+y-s/2}px;line-height:0">{gem("water",s,9)}</div>' for x,y,s in((-70,-46,34),(74,-24,30),(-76,14,24)))
floorbg='background:radial-gradient(circle at 50% 40%,#cbb999,#8d7a5e);border-radius:26px;'
css+='.t{font-size:32px}.s{font-size:26px;color:#d8c6a6;line-height:1.4}.h{font-size:42px;color:#ffd778;margin-top:46px}'
b='<h1>ธาตุ ออกแบบใหม่หมด</h1><div class=sub>เลิกใช้เหรียญกลม เปลี่ยนเป็นอัญมณี จำได้จากรูปทรง</div><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:22px 0;padding:34px 60px 0">'
for k in E: b+=f'<div>{gem(k,150)}<div class=n>{E[k][0]}</div></div>'
b+='</div><div class=h>3 แนวใหม่</div><div style="padding:22px 40px 0;display:grid;gap:24px">'
K='kobold_archer'
rows=[('1. กรอบคือธาตุ','ตัวธาตุไฟ กรอบเป็นไฟทั้งอัน ไม่มีไอคอน','เห็นอัญมณีบนหัว = ติดมาเสมอ','#8dff7a','✓ แนะนำ',u(K,250,3,3,'fire',orn('fire')),u(K,250,3,3,'fire',orn('fire'),'','water',coat('water'))),
('2. พื้นใต้เท้า','ธาตุตัวเองเป็นอัญมณีฝังบนหัว','ธาตุที่ติดมานองอยู่บนพื้น ไม่บังรูปเลย','#ffd778','',u(K,250,3,3,'','','fire'),u(K,250,3,3,'',floor('water'),'fire')),
('3. ลูกแก้วโคจร','ธาตุตัวเองเป็นอัญมณีฝังบนหัว','ธาตุที่ติดมาหมุนรอบตัว สวยแต่รกตอนเต็มกระดาน','#ffd778','',u(K,250,3,3,'','','fire'),u(K,250,3,3,'','','fire','','',orb))]
for t,s1,s2,c,v,x,y in rows: b+=f'<div class=box style="border-color:{c};padding:18px 18px 20px"><div style="display:flex;justify-content:center;gap:20px;font-size:38px;color:{c}"><span>{t}</span><span>{v}</span></div><div style="display:grid;grid-template-columns:1fr 1fr;gap:18px;margin-top:12px"><div style="{floorbg}padding:16px 0 4px">{x}</div><div style="{floorbg}padding:16px 0 4px">{y}</div></div><div style="display:grid;grid-template-columns:1fr 1fr;gap:18px;margin-top:10px"><div><div class=t>ปกติ</div><div class=s>{s1}</div></div><div><div class=t>โดนน้ำ</div><div class=s>{s2}</div></div></div></div>'
b+='</div>'; page('p4',2500,b)
b='<h1>แนว 1: กรอบคือธาตุ</h1><div class=sub>ดูกรอบก็รู้ว่าธาตุอะไร ไม่ต้องหาไอคอน</div><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:20px 14px;padding:34px 30px 0">'
P={'fire':('kobold_archer',3,3),'wood':('herb_garden_golem',2,5),'wind':('pantry_raven',3,4),'earth':('stalactite_golem',3,6),'bolt':('storm_wraith',4,3),'water':('ice_colossus',3,7),'holy':('orc_warrior',2,3),'shadow':('haunted_archer',3,2)}
for k,(p,a,h) in P.items():
    if not os.path.exists(p+'.webp'): p='chf_'+p if os.path.exists('chf_'+p+'.webp') else 'orc_warrior'
    P[k]=(p,a,h); b+=f'<div><div style="{floorbg}padding:14px 0 2px">{u(p,232,a,h,k,orn(k))}</div><div class=t style="margin-top:8px">{E[k][0]}</div></div>'
b+=f'</div><div class=h>บนกระดานจริง</div><div style="position:relative;width:1020px;height:560px;margin:22px auto 0;overflow:hidden;border-radius:22px;border:2px solid #8a6231;background:url(board.webp) -540px -195px">'
def at(x,y,h): return f'<div style="position:absolute;left:{x-110}px;top:{y-132}px">{h}</div>'
def un(k,t=''): p,a,h=P[k]; return u(p,220,a,h,k,orn(k),'',t,coat(t) if t else '')
b+=at(330,150,un('shadow'))+at(510,150,un('fire','water'))+at(690,150,un('earth'))+at(240,410,un('wood'))+at(420,410,un('wind','fire'))+at(600,410,un('water','bolt'))+at(780,410,u('orc_warrior',220,2,3))
b+='</div><div class=s style="margin-top:20px">ตัวที่มีอัญมณีบนหัว 3 ตัว คือตัวที่มีธาตุติดมา · ตัวขวาล่างไม่มีธาตุ กรอบธรรมดา</div>'
page('p5',1750,b)
