# Voices of effort, pain and death for minions who are people, cut from "Super Dialogue Audio Pack v1" by Dillon Becker (CC BY 4.0: he is named on the credits page and in CREDITS.md).
#   python3 tools/audio/people.py "/path/Super Dialogue Audio Pack v1/Step 2 - Audio Files"
# Cut: silence off both ends, at most 1.15 s with a soft end, everything under 90 Hz away, all equally loud. Chosen by length and by a low, calm pitch; shouts are left out (some are screams of horror).
import glob, os, subprocess, sys
import numpy as np
R = 44100; SRC = sys.argv[1]; OUT = 'apps/godot-client/sfx/'
KIND = {'go': ('9 - Grunting', 'grunting'), 'ow': ('7 - Damage', 'damage'), 'end': ('8 - Death', 'death')}
TAKE = {'alex': {'go': [1, 2, 3], 'ow': [1, 8, 5], 'end': [2, 3, 9]}, 'ian': {'go': [2, 5, 6], 'ow': [2, 5, 10], 'end': [1, 5, 2]}, 'sean': {'go': [1, 2, 7], 'ow': [1, 2, 6], 'end': [6, 5, 4]},
        'karen': {'go': [1, 2, 6], 'ow': [2, 4, 9], 'end': [4, 9, 3]}, 'meghan': {'go': [1, 2, 6], 'ow': [1, 3, 4], 'end': [1, 3, 5]}}
for who, k in TAKE.items():
    for kind, l in k.items():
        for i, n in enumerate(l):
            f = glob.glob(f'{SRC}/{KIND[kind][0]}/*/*/{KIND[kind][1]}_{n}_{who}.*')[0]
            x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', f, '-af', 'highpass=f=90', '-ac', '1', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32)
            e = np.sqrt(np.convolve(x ** 2, np.ones(1323) / 1323, 'same')); on = np.where(e > e.max() * .07)[0]; a, b = max(0, on[0] - 200), min(len(x), on[-1] + 900); cut = b - a > 1.15 * R; b = min(b, a + int(1.15 * R)); y = x[a:b].copy()
            n_ = int((.35 if cut else .03) * R); y[-n_:] *= np.linspace(1, 0, n_) ** 1.5; y[:90] *= np.linspace(0, 1, 90)
            y *= .2 / np.sqrt(np.convolve(y ** 2, np.ones(4410) / 4410, 'same')).max(); y = np.tanh(y / .85) * .85
            p = f'{OUT}vo_{who}_{kind}{i + 1}.mp3'; subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-b:a', '80k', p], input=y.astype(np.float32).tobytes(), check=True)
            print(os.path.basename(p), '%.2f s peak %.2f' % (len(y) / R, abs(y).max()))
