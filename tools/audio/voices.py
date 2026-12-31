# A sample to listen to: how minions land and fall, mixed as the game does it (volume - 5 dB, the pitch, the seconds later).
#   godot ... -- --voice --out=/dir ; python3 tools/audio/voices.py /dir/voices.json out.mp3 id id ...
import json, subprocess, sys
import numpy as np
R = 44100; V = json.load(open(sys.argv[1])); SFX = 'apps/godot-client/sfx/%s.mp3'; cache = {}
def load(n, pitch):
    x = cache.setdefault(n, np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', SFX % n, '-ac', '1', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32))
    return np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x)
def mix(out, l, at):
    for n, v, p, late in l:
        x = load(n, p) * v * 10 ** (-5 / 20); i = int((at + late) * R); out[i:i + len(x)] += x[:len(out) - i]
if __name__ == '__main__':
    ids = sys.argv[3:]; out = np.zeros(int(R * (len(ids) * 3.6 + 1)))
    for i, k in enumerate(ids): mix(out, V[k]['land'], i * 3.6 + 0.2); mix(out, V[k]['fall'], i * 3.6 + 2.0)
    print('peak %.2f' % np.abs(out).max()); out = np.clip(out, -0.89, 0.89).astype(np.float32)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-b:a', '160k', sys.argv[2]], input=out.tobytes(), check=True)
