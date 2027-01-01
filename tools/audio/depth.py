# Depth of sound (GEMINI.md 2ci): python3 tools/audio/depth.py <NOX "Essentials Series" folder> <folder of Olex Mazur's card pack> <folder with our own films from Gemini>
# What lies under a card when it lands (surf_*), many takes of everything that is heard often (pick, put, draw ...), the answer of the place to a blow (tail_<board>_low/mid/high), the air of the place (music/air_<board>.mp3) and the small far things in it (far_*).
# Everything starts from a recording. Only the ROOM is computed: early reflections and a decay, laid over recordings.
import glob, os, subprocess, sys
import numpy as np
from scipy.signal import fftconvolve, butter, sosfilt
APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../apps/godot-client/'); R = 44100; rng = np.random.default_rng(7)
def rd(f, ch=1, a=0.0, n=None):
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(a)] + (['-t', str(n)] if n else []) + ['-i', f, '-ac', str(ch), '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32); return x.reshape(-1, ch).astype(np.float64)
def wr(x, out, kb): x = np.asarray(x, np.float32); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', str(x.shape[1]), '-i', '-', '-b:a', '%dk' % kb, APP + out + '.mp3'], input=x.tobytes(), check=True)
def cut(x, tail=.03, thr=.02): # starts with its first sound, ends when it is silent
    e = np.abs(x).max(1); i = np.where(e > thr * e.max())[0]; a = max(0, i[0] - 60); b = min(len(x), i[-1] + int(.02 * R)); x = x[a:b].copy(); n = min(len(x), int(tail * R)); x[-n:] *= np.linspace(1, 0, n)[:, None]; return x
def loud(x, top=-16.0): # by the loudest 50 ms, peaks held below 0.9
    m = (x ** 2).mean(1); n = min(len(m), int(.05 * R)); r = np.sqrt(np.convolve(m, np.ones(n) / n, 'valid').max() + 1e-12); y = x * 10 ** (top / 20) / r; p = np.abs(y).max(); return y * min(1.0, .9 / p)
def f(x, lo=None, hi=None): # cut below lo, above hi
    if lo: x = sosfilt(butter(2, lo, 'high', fs=R, output='sos'), x, axis=0)
    if hi: x = sosfilt(butter(2, hi, 'low', fs=R, output='sos'), x, axis=0)
    return x
N = lambda p: sorted(glob.glob(sys.argv[1].rstrip('/') + '/**/' + p, recursive=True)); O = lambda p: sorted(glob.glob(sys.argv[2].rstrip('/') + '/**/' + p, recursive=True)); own = lambda n: rd(APP + 'sfx/' + n + '.mp3')
# rooms: seconds it rings, how bright, early echoes [seconds, strength], wet colour
ROOM = {'aldermere': [1.0, 5200, [[.021, .6], [.043, .45], [.13, .30]]], 'the_long_stair': [2.3, 3800, [[.055, .35], [.26, .42], [.52, .22]]], 'candlewick_court': [1.9, 4200, [[.014, .7], [.027, .6], [.049, .5], [.081, .4]]],
        'ember_forge': [1.5, 6500, [[.009, .8], [.017, .7], [.031, .6], [.058, .4]]], 'frost_lake': [2.8, 9000, [[.034, .4], [.19, .35], [.41, .25]]], 'market_roof': [.55, 5000, [[.017, .6], [.088, .35]]], 'night_garden': [.8, 4000, [[.024, .6], [.051, .4], [.082, .3]]]}
def ir(t, hi, early):
    n = int(t * R * 1.15); k = np.arange(n) / R; L = []
    for c in range(2):
        w = rng.standard_normal(n); w = .75 * f(w[:, None], 180, hi)[:, 0] * 10 ** (-3 * k / t) + .25 * f(w[:, None], 180, hi * 2)[:, 0] * 10 ** (-3 * k / (t * .35)); w *= np.clip(k / .03, 0, 1) * .05
        for s, g in early: i = int((s + rng.uniform(-.0025, .0025) + .0015 * c) * R); w[i] += g * rng.uniform(.7, 1.0); w[i + 7] -= g * .3
        L.append(w)
    return np.stack(L, 1)
def wet(x, room): h = ir(*ROOM[room]); return np.stack([fftconvolve(x[:, 0], h[:, c]) for c in range(2)], 1)
def loop(x, t, x_=2.0): # a bed that has no seam: its end flows into its beginning; a short recording goes round more than once
    n = int(t * R); m = int(x_ * R)
    while len(x) < n + m: k = np.linspace(0, 1, m)[:, None]; x = np.vstack([x[:-m], x[-m:] * np.sqrt(1 - k) + x[:m] * np.sqrt(k), x[m:]])
    y = x[:n].copy(); k = np.linspace(0, 1, m)[:, None]; y[:m] = x[:m] * np.sqrt(k) + x[n:n + m] * np.sqrt(1 - k); return y
def bed(x, db): r = np.sqrt((x ** 2).mean()); return x * 10 ** (db / 20) / (r + 1e-9)
def main():
    F_ = sys.argv[3].rstrip('/') + '/'
    s = APP + 'sfx/'; done = []
    def put(n, x, kb=96, top=-16.0): wr(loud(cut(x), top), 'sfx/' + n, kb); done.append(n)
    surf = {'rock': '*Rock_Jump_Land*.wav', 'tile': '*Tile_Jump_Land*.wav', 'wood': '*Footsteps_Wood_Jump*.wav', 'metal': '*MetalV1_Jump_Land*.wav', 'ice': '*Land_Snow_Hard*.wav', 'gravel': '*Gravel_Frozen*.wav', 'grass': '*Grass_Jump_Land*.wav'}
    for m, p in surf.items():
        for i, q in enumerate(N(p)[:4]): put(f'surf_{m}_{i + 1}', f(rd(q), 50))
    take = {'pick': 'GP_Select_*', 'put': 'GP_PutDown_*', 'draw': 'GP_Draw_[1-4]*', 'gone': 'GP_Discard_*', 'shuffle': 'GP_Shuffle*', 'ui_click': 'UI_Click_*', 'ui_metal': 'UI_Metal_*', 'ui_tick': 'UI_Select_*', 'up_atk': 'GP_Attack_Up_[12]*', 'up_hp': 'GP_Armor_Up_*', 'down_atk': 'GP_Attack_Down_*', 'down_hp': 'GP_Armor_Down_*', 'turn_mine': 'GP_Begin_Turn*', 'turn_theirs': 'GP_End_Turn*', 'body': 'GP_Damage_*'}
    for n, p in take.items():
        for i, q in enumerate(O(p + '.wav') or O(p)): put(f'{n}_{i + 1}', rd(q, 1))
    low = np.vstack([own('slam')[:int(.5 * R)]]); mid = own('hit_body')[:int(.3 * R)]; high = own('clash_finish')[:int(.45 * R)]
    for r in ROOM:
        for k, x in {'low': f(low, None, 900), 'mid': mid, 'high': f(high, 500)}.items(): wr(loud(cut(wet(x, r), .25, .006), -17), f'sfx/tail_{r}_{k}', 96); done.append(f'tail_{r}_{k}')
    amb = lambda n, a=2.0: rd(N('*' + n + '*.wav')[0], 2, a if 'Fire' not in n else 0.0, 40); T = 30.0
    def mix(n, *parts): y = sum(bed(loop(f(x, lo, hi), T), db) for x, db, lo, hi in parts); y = y / max(1, np.abs(y).max() / .9); wr(y, f'music/air_{n}', 96); done.append('air_' + n)
    mix('night_garden', (amb('Ambiance_Night_'), -30, 150, 4200), (amb('Stream_Calm'), -38, 160, 900), (amb('Wind_Forest'), -34, 80, 2600))
    mix('ember_forge', (amb('Fire_Big'), -27, 40, None), (amb('Firecamp_Medium')[:, ::-1], -32, 300, None), (amb('Cave_Deep'), -34, None, 400))
    mix('frost_lake', (amb('Wind_Calm'), -27, 60, None), (amb('Cave_Drips'), -33, 300, None), (amb('Cave_Deep'), -36, None, 300))
    mix('the_long_stair', (amb('Wind_Calm', 9), -26, 40, None), (amb('Wind_Forest', 7), -35, 200, None), (amb('Cave_Deep'), -35, None, 250))
    mix('candlewick_court', (amb('Cave_Deep', 5), -32, None, 700), (amb('Firecamp_Small'), -33, 400, None))
    mix('aldermere', (amb('Stream_Calm'), -34, 120, 1700), (amb('Forest_Birds'), -31, 400, None), (amb('Wind_Calm', 4), -36, 60, None))
    mix('market_roof', (amb('Wind_Calm', 6), -32, 90, None), (amb('Forest_Birds', 6), -33, 600, None))
    # small things far away: the clearest single sounds in the nature recordings
    def singles(n, src, m, t, lo, gap=1.0, top=-20.0):
        x = f(rd(N('*' + src + '*.wav')[0]), lo); e = np.sqrt(np.convolve(x[:, 0] ** 2, np.ones(1100) / 1100, 'same')); e = e / (np.median(e) + 1e-9); got = []
        while len(got) < m:
            i = int(e.argmax())
            if e[i] < 1.5: break
            a = max(0, i - int(.12 * t * R)); y = x[a:a + int(t * R)].copy(); k = int(.08 * t * R); y[:k // 3] *= np.linspace(0, 1, k // 3)[:, None]; y[-k * 4:] *= np.linspace(1, 0, k * 4)[:, None]; got.append(y); e[max(0, i - int(gap * R)):i + int((t + gap) * R)] = 0
        for i, y in enumerate(got): put(f'far_{n}_{i + 1}', y, 80, top)
    singles('drip', 'Cave_Drips', 4, .7, 500); singles('pop', 'Firecamp_Medium', 4, .35, 400, .2); singles('bird', 'Forest_Birds', 4, 1.3, 1200); singles('gust', 'Wind_Forest', 3, 3.0, 120); singles('night', 'Ambiance_Night_', 3, 1.6, 300)
    put('far_door_1', rd(N('*Door_Wood_Open*')[0]), 80, -20); put('key_1', rd(N('*Key_Insertion*')[0]), 96, -18)
    c = f(rd(N('*Cloth_Coat_PickUp*')[0]), 90); e = np.convolve(np.abs(c[:, 0]), np.ones(2205) / 2205, 'same'); j = 0
    while j < 4: i = int(e.argmax()); put(f'cloth_{j + 1}', c[max(0, i - 9000):i + 13000] * np.hanning(22000 if i >= 9000 else i + 13000)[:len(c[max(0, i - 9000):i + 13000]), None], 96, -20); e[max(0, i - 40000):i + 40000] = 0; j += 1
    # the parts of a blow: the air that is drawn in before it (a recording turned round, cut off 15 ms before), the crack, the ring that hangs on
    for i, n in enumerate(['clash_finish', 'cut_ring', 'slash_ring']):
        x = f(own(n), 700); x = x[:int(.34 * R)][::-1] * np.linspace(0, 1, min(len(x), int(.34 * R)))[:, None] ** 2.2; x = x[-int(.24 * R):]; x[-60:] *= np.linspace(1, 0, 60)[:, None]; wr(loud(x, -18), f'sfx/suck_{i + 1}', 96); done.append(f'suck_{i + 1}')
        y = f(own(n), 1800, 6000); a = int(np.abs(y[:, 0]).argmax()) + 900; y = y[a:a + int(.95 * R)]; y = y * np.exp(-np.arange(len(y)) / R / .35)[:, None]; y[:300] *= np.linspace(0, 1, 300)[:, None]; put(f'ring_{i + 1}', y, 96, -22)
    for i, n in enumerate(['clash_heavy', 'clash_parry', 'metal_break']): x = own(n); a = max(0, int(np.abs(x[:, 0]).argmax()) - 90); x = f(x[a:a + int(.05 * R)], 300); x = x + 1.1 * f(x, 2400, 5200); x[-900:] *= np.linspace(1, 0, 900)[:, None]; wr(loud(x, -12), f'sfx/crack_{i + 1}', 128); done.append(f'crack_{i + 1}'); y = f(x, 1200); y = y + 1.6 * f(y, 3000, 6000); wr(loud(y, -9), f'sfx/snap_{i + 1}', 128); done.append(f'snap_{i + 1}') # snap: only what a phone can play
    # the hollow before the great blow: all that is bright is gone, only something deep is left and it grows. A little warmth above it, or a phone plays nothing
    # It does not stop like a switch: what is bright is closed like a lid (wind whose top goes from 16000 down to 250 Hz), a rough breath lies on the deep tone, and the last 70 ms are nearly nothing.
    x = np.vstack([own('quake_far')] * 2)[int(.4 * R):int(1.9 * R)]; lo = f(f(x, 40), None, 110); lo = lo / np.abs(lo).max(); warm = f(np.tanh(lo * 3.2), 110, 320); rough = f(rd(F_ + 'breath_beast_1.wav')[int(.3 * R):], 140, 900); rough = np.vstack([rough] * 3)[:len(x)] / np.abs(rough).max(); wind = np.vstack([rd(N('*Wind_Forest*.wav')[0], 1, 8, 3)])[:len(x)]; wind = f(wind, 200) / np.abs(wind).max()
    for i, d in enumerate([.34, .62, 1.0]):
        n = int(d * R); t = np.linspace(0, 1, n)[:, None]; w = np.zeros((n, 1)); b = 24
        for q in range(b): a0, a1 = q * n // b, (q + 1) * n // b; hi = 16000 * (250 / 16000) ** min(1, q / b / .72); w[a0:a1] = f(wind[:n], None, max(260, hi))[a0:a1]
        z = (.62 * lo[-n:] + .6 * warm[-n:] + .20 * rough[:n]) * (.25 + .75 * t ** 1.5) + .55 * w * (1 - t) ** .6; k = int(.03 * R); z[:k] *= np.linspace(0, 1, k)[:, None]; e = int(.07 * R); z[-e:] *= np.linspace(1, .10, e)[:, None] ** 1.5; wr(loud(z, -14), f'sfx/deep_{i + 1}', 112); done.append(f'deep_{i + 1}')
    # pulled until it is taut: the door that opens slowly, cut in pieces
    x = f(rd(N('*Door_Wood_Open*')[0]), 250); e = np.convolve(np.abs(x[:, 0]), np.ones(900) / 900, 'same')
    for i in range(5): j = int(np.clip(e.argmax(), 2600, len(x) - 5300)); z = x[j - 2600:j + 5200] * np.hanning(7800)[:, None]; put(f'creak_{i + 1}', z, 96, -19); e[max(0, j - 4200):j + 4200] = 0
    # a short deep punch: the first 120 ms of the drop, nothing that hangs on
    x = own('sub_drop'); a = int(np.abs(x[:, 0]).argmax()); a = max(0, a - 1500); z = f(x[a:a + int(.16 * R)], 32, 160).copy(); z = np.tanh(z / np.abs(z).max() * 2.2); z[-3000:] *= np.linspace(1, 0, 3000)[:, None]; wr(loud(z, -9), 'sfx/punch_1', 112); done.append('punch_1')
    # what Gemini could make with its voice model, and the sound that our own entrance films came with [film, from, seconds]
    F = sys.argv[3].rstrip('/') + '/'
    for n in ['breath_beast', 'crowd']: [put(f'far_{n.replace("breath_", "")}_{i}', rd(F + f'{n}_{i}.wav', 1), 80, -20) for i in (1, 2, 3)]
    for n, (v, a, t) in {'wolf_bite': ('wolf', 2.28, 1.3), 'wolf_howl': ('wolf', 4.95, 2.3), 'wolf_smoke': ('wolf', 7.35, 1.8), 'wyrm_up': ('wyrm', 1.0, 1.9), 'wyrm_breath': ('wyrm', 5.15, 2.1), 'wyrm_dive': ('wyrm', 8.1, 1.5), 'ash_whirl': ('ash', 1.9, 1.3), 'ash_open': ('ash', 3.38, 1.9), 'ash_clap': ('ash', 5.9, 1.3), 'ash_fall': ('ash', 6.9, 2.0),
            'wasp_come': ('wasp', .9, 1.1), 'wasp_open': ('wasp', 2.6, 2.0), 'wasp_go': ('wasp', 6.5, 2.0), 'stone_fist': ('gen', 1.25, .9), 'stone_fist2': ('gen', 2.25, .9), 'stone_roar': ('gen', 4.9, 2.1), 'stone_stamp': ('gen', 7.28, 1.6), 'dawn_door': ('door', 1.95, 2.2)}.items():
        x = rd(F + v + '.mp4', 2, a, t); m = int(.3 * R); x[-m:] *= np.linspace(1, 0, m)[:, None]; x[:200] *= np.linspace(0, 1, 200)[:, None]; wr(loud(x, -14), 'sfx/own_' + n, 112); done.append('own_' + n)
    k = sum(os.path.getsize(APP + ('music/' if d.startswith('air_') else 'sfx/') + d + '.mp3') for d in done) // 1000; print(len(done), 'files', k, 'kB')
main()
