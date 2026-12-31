# Every cut to listen to: run-up, great moment, then the place where the song goes round (to -> from). python3 tools/audio/songs_sample.py out.mp3
import json, re, subprocess, sys
import numpy as np
R = 44100; g = open('apps/godot-client/game.gd', encoding='utf8').read(); i = g.index('const TRACKS := ') + 16; d = 0; k = i
while True:
    d += {'{': 1, '}': -1}.get(g[k], 0); k += 1
    if d == 0: break
T = json.loads(g[i:k]); out = []; at = 0
beep = np.zeros((int(R * .9), 2), np.float32)
for n, t in T.items():
    if t['file'] in ('hero', 'turn') and '--old' not in sys.argv and t['file'] == 'hero': continue
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', f"apps/godot-client/music/{t['file']}.mp3", '-ac', '2', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32).reshape(-1, 2)
    c = t.get('hero') or t.get('turn') or t.get('boss') or t.get('menu'); s = lambda a, b: x[int(max(0, a) * R):int(b * R)].copy()
    f = lambda y, a, b: (y.__setitem__(slice(0, int(a * R)), y[:int(a * R)] * np.linspace(0, 1, int(a * R))[:, None]), y.__setitem__(slice(-int(b * R), None), y[-int(b * R):] * np.linspace(1, 0, int(b * R))[:, None]), y)[2]
    a = f(s(c['drop'] - 3, c['drop'] + 5), .2, .5); b = np.concatenate([s(c['to'] - 4, c['to']), s(c['from'], c['from'] + 4)]); b = f(b, .3, .8)
    print('%d:%02d %s' % (at // 60, at % 60, n)); y = np.concatenate([a, beep[:int(R * .3)], b, beep]); out.append(y); at += len(y) / R
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', '-', '-b:a', '128k', sys.argv[1]], input=np.concatenate(out).tobytes(), check=True)
