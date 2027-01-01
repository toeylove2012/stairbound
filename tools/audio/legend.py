# The music of a legend (entry.gd): python3 tools/audio/legend.py <card id> <enter file> <leave file> [second of the great note in the file, 1.0]
# The bars before the great note are drawn back so that it strikes, and it lies exactly at 1.0 s. Stereo, loudness alike for all. Table: data/lines.json, "enter" and "leave".
import hashlib, json, os, subprocess, sys
import numpy as np
APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../apps/godot-client/'); T = APP + 'data/lines.json'; R = 44100
def rd(f): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', f, '-ac', '2', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32).reshape(-1, 2).copy()
def even(x, top): w = np.sqrt(np.convolve((x ** 2).mean(1), np.ones(R // 2) / (R // 2), 'same')).max(); y = x * top / w; return np.tanh(y / .9) * .9
def put(k, kind, x):
    b = json.load(open(T, encoding='utf8')); n = '%s_%s_%s' % (k, kind, hashlib.sha1(x.astype(np.float32).tobytes()).hexdigest()[:6]); old = b.setdefault(k, {}).get(kind)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', '-', '-b:a', '128k', APP + 'lines/' + n + '.mp3'], input=x.astype(np.float32).tobytes(), check=True); b[k][kind] = n
    if old and old != n: [os.path.exists(APP + 'lines/' + old + q) and os.remove(APP + 'lines/' + old + q) for q in ('.mp3', '.mp3.import')]
    json.dump(b, open(T, 'w', encoding='utf8'), indent=1); print(n, '%.1f s' % (len(x) / R))
k, a, z = sys.argv[1:4]; hit = float(sys.argv[4]) if len(sys.argv) > 4 else 1.0
x = rd(a); s = int((hit - 1.0) * R); x = x[s:] if s >= 0 else np.vstack([np.zeros((-s, 2), np.float32), x]); t = np.arange(len(x)) / R
g = np.where(t < .93, .16 + .34 * np.clip(t / .93, 0, 1) ** 1.5, np.where(t < .985, .5 * np.clip((.985 - t) / .055, 0, 1) + .05, 1.0 + .35 * np.exp(-np.maximum(0, t - .985) / .22))) # it swells, holds its breath, strikes
put(k, 'enter', even(x * g[:, None], .20)); put(k, 'leave', even(rd(z), .18))
