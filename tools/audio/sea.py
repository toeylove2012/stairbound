# Water for the Captain's entrance, mixed from real recordings: "Essentials Series" by Nox Sound (CC0). python3 tools/audio/sea.py <folder of the pack>
import glob, os, subprocess, sys
import numpy as np
R = 44100; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../apps/godot-client/sfx/')
def rd(n, pitch=1.0, af=''):
    f = glob.glob(sys.argv[1] + '/**/' + n + '.wav', recursive=True)[0]; x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', f, '-af', ('%s,' % af if af else '') + 'asetrate=48000*%f,aresample=%d' % (pitch, R) if pitch != 1.0 else (af or 'anull'), '-ac', '1', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32).copy(); return x
def cut(x, lead=.03): # from its first loud moment
    e = np.sqrt(np.convolve(x ** 2, np.ones(441) / 441, 'same')); i = max(0, int(np.argmax(e > e.max() * .8) - lead * R)); return x[i:] / max(1e-6, abs(x).max())
def mix(n, parts, long, top, fade=.5):
    y = np.zeros(int(long * R), np.float32)
    for x, v, at in parts: a = int(at * R); k = min(len(x), len(y) - a); y[a:a + k] += x[:k] * v
    f = int(fade * R); y[-f:] *= np.linspace(1, 0, f) ** 2; y[:80] *= np.linspace(0, 1, 80); y = np.tanh(y / abs(y).max() * 1.5) / np.tanh(1.5) * top
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-b:a', '96k', OUT + n + '.mp3'], input=y.astype(np.float32).tobytes()); print(n, long)
def crash(x, long): # the strongest wave in a long recording
    w = R // 5; e = np.array([np.sqrt((x[i:i + w] ** 2).mean()) for i in range(0, len(x) - int(long * R), w)]); d = np.diff(e); i = int(np.argmax(d)) * w; return x[i:i + int(long * R)] / abs(x[i:i + int(long * R)]).max()
big = [cut(rd('Footsteps_Water_Jump_Big_0%d' % i, p)) for i, p in ((1, .62), (2, .8), (3, 1.0))]; light = [cut(rd('Footsteps_Water_Jump_Light_0%d' % i, p)) for i, p in ((1, .8), (2, .7), (3, .55))]
wave = rd('Ambiance_Sea_Strong_Vik_Big_Waves_Loop_Stereo'); close = rd('Ambiance_Sea_Strong_Vik_Close_Loop_Stereo_01'); dull = rd('Ambiance_Sea_Strong_Vik_Close_Loop_Stereo_01', .6, 'lowpass=f=500')
env = lambda n, a, d: np.minimum(np.arange(n) / (a * R), 1) * np.exp(-np.maximum(0, np.arange(n) / R - a) / d)
c1 = crash(wave, 2.4); c2 = crash(close, 3.2)
mix('sea_plop', [(light[1], 1.0, 0), (light[2], .5, .05)], .8, .7)
mix('sea_breach', [(big[0], 1.0, 0), (big[1], .8, .015), (big[2], .5, .04), (c1 * env(len(c1), .05, .7), .9, 0)], 1.9, .95)
mix('sea_crash', [(big[1], .7, 0), (big[0], .8, .02), (c2 * env(len(c2), .08, .9), 1.0, .02)], 2.8, .9, 1.0)
mix('sea_sink', [(light[2], .7, 0), (light[1], .4, .28), (dull[:3 * R] / abs(dull[:3 * R]).max() * env(len(dull[:3 * R]), .5, .9), 1.0, 0)], 2.4, .8, .9)
