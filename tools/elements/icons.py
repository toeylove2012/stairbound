exec(open('el.py').read().split('css=')[0])
N={'bolt':'lightning'}
open('icons.html','w').write('<style>body{margin:0;background:transparent}div{position:absolute;line-height:0}</style>'+''.join(f'<div style="left:{i*180}px;top:0">{medal(k,168)}</div>' for i,k in enumerate(E)))
