# Spoken lines of minions: takes what Gemini (or anybody) delivers, a zip or a folder, and makes it ready for the game.
#   python3 tools/audio/lines.py pack.zip [pack2.zip ...]     take in; says what it did not understand
#   python3 tools/audio/lines.py --check                      which minions have lines, which miss one
# File names: <card id>_<play|attack|death>[_th].(mp3|wav|ogg|m4a|flac), e.g. lord_captain_drownbeard_play.mp3; the card's name does too (captain_drownbeard_play). No _th = English.
# Each file: silence off both ends, mono, under 80 Hz away, all equally loud, at most MOST seconds (soft end), and a name with its own fingerprint: a new take never lies under an old name (browsers keep old files).
# The story (vo_tale.tsv): <file>[_th].mp3, e.g. tale_intro1, boss_osiris_meet_th; table data/tale_lines.json, key -> en / th -> [file, seconds].
# The table data/lines.json is what the game reads (`line` in game.gd). On the web the files lie beside the package (site/lines/) and come when a card is drawn.
import hashlib, json, os, re, shutil, subprocess, sys, tempfile, zipfile
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../..')) + '/'; APP = ROOT + 'apps/godot-client/'; OUT = APP + 'lines/'; TABLE = APP + 'data/lines.json'; TALE = APP + 'data/tale_lines.json'
R = 44100; MOST = {'play': 5.5, 'attack': 3.0, 'death': 4.0}
STORY = [l.split('\t')[0] for l in open(ROOT + 'tools/audio/vo_tale.tsv', encoding='utf8').read().split('\n')[1:] if l]
KIND = {'play': 'play', 'arrival': 'play', 'summon': 'play', 'battlecry': 'play', 'enter': 'play', 'attack': 'attack', 'atk': 'attack', 'strike': 'attack', 'death': 'death', 'die': 'death', 'dies': 'death', 'deathrattle': 'death'}
CARDS = {k: c for k, c in json.load(open(APP + 'data/game.json', encoding='utf8'))['cards'].items() if c['type'] == 'minion'}
slug = lambda t: re.sub(r'[^a-z0-9]+', '_', t.lower().replace("'", '')).strip('_')
NAMES = {}
for k, c in CARDS.items():
    for s in {slug(c['name']), slug(c['name'].split(',')[0]), slug(re.sub(r'^The ', '', c['name'])), k.split('_', 1)[1]}: NAMES.setdefault(s, set()).add(k)
def who(stem):
    m = re.fullmatch(r'(?:\d+_)?(.+?)_(' + '|'.join(KIND) + r')(?:_(?:line|voice|vo|final|fx|\d+))*(?:_(th|en))?', slug(stem))
    if not m: return None
    ids = [m[1]] if m[1] in CARDS else sorted(NAMES.get(m[1], []))
    if len(ids) > 1 and len({CARDS[i]['name'] for i in ids}) > 1: return None # two different cards could be meant
    return (ids, KIND[m[2]] + ('_th' if m[3] == 'th' else '')) if ids else None
def told(stem): # a sentence of the story
    q = slug(stem); th = q.endswith('_th'); q = re.sub(r'_(th|en)$', '', q); return (q, 'th' if th else 'en') if q in STORY else None
def take(src, kind):
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', src, '-af', 'highpass=f=80', '-ac', '1', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32)
    if len(x) < R * .1: return None, 'no sound in it'
    e = np.sqrt(np.convolve(x ** 2, np.ones(1323) / 1323, 'same')); on = np.where(e > e.max() * .03)[0]
    if e.max() < .003: return None, 'nearly silent'
    a, b = max(0, on[0] - 400), min(len(x), on[-1] + 2600); top = int((14 if kind == 'tale' else MOST[kind[:-3] if kind.endswith('_th') else kind]) * R); long_ = b - a > top; note = 'was %.1f s, cut' % ((b - a) / R) if long_ else ''; b = min(b, a + top); y = x[a:b].copy(); n = min(len(y) // 3, int((.5 if long_ else .05) * R)); y[-n:] *= np.linspace(1, 0, n) ** 1.5
    if (abs(x) > .995).sum() > 200: note += ' distorted at the source'
    w = np.sqrt(np.convolve(y ** 2, np.ones(17640) / 17640, 'same')); y *= .16 / w.max(); return (np.tanh(y / .8) * .8).astype(np.float32), note
def main():
    T = json.load(open(TABLE)) if os.path.exists(TABLE) else {}; S = json.load(open(TALE)) if os.path.exists(TALE) else {}
    if '--check' in sys.argv:
        bad = [f for l in T.values() for f in l.values() if not os.path.exists(OUT + f + '.mp3')]; full = [k for k in CARDS if all(q in T.get(k, {}) for q in MOST)]
        th = [l.split('\t')[1] for l in open(ROOT + 'tools/audio/vo_script_th.tsv', encoding='utf8').read().split('\n')[1:] if l]; no = [k + '_' + q for k in th for q in MOST if q + '_th' not in T.get(k, {})]; print('story missing:', ', '.join(k + '_' + q for k in STORY for q in ('en', 'th') if q not in S.get(k, {})) or 'none'); print('Thai missing:', len(no), ', '.join(no[:40]))
        print('minions %d, with all three lines %d, with some %d, files missing %d' % (len(CARDS), len(full), len(T) - len([k for k in full if k in T]), len(bad)))
        for k in T: l = [q for q in MOST if q not in T[k]]; print('  ', k, 'misses', ', '.join(l)) if l else None
        return
    tmp = tempfile.mkdtemp(); files = []
    for i, p in enumerate(a for a in sys.argv[1:] if not a.startswith('--')):
        d = p
        if p.endswith('.zip'): d = '%s/%d' % (tmp, i); zipfile.ZipFile(p).extractall(d)
        files += [os.path.join(b, f) for b, _, l in os.walk(d) if '__MACOSX' not in b for f in sorted(l) if re.search(r'\.(mp3|wav|ogg|m4a|flac)$', f, re.I) and not f.startswith('.')]
    new, strange = 0, []; os.makedirs(OUT, exist_ok=True)
    for f in files:
        t = told(os.path.splitext(os.path.basename(f))[0])
        if t:
            y, note = take(f, 'tale')
            if y is None: strange.append(os.path.basename(f) + ': ' + note); continue
            name = '%s_%s_%s' % (*t, hashlib.sha1(y.tobytes()).hexdigest()[:6]); old = S.get(t[0], {}).get(t[1], [''])[0]; subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-b:a', '64k', OUT + name + '.mp3'], input=y.tobytes(), check=True); S.setdefault(t[0], {})[t[1]] = [name, round(len(y) / R, 2)]; new += 1; print('%-52s %.1f s %s' % (name, len(y) / R, note))
            if old and old != name: [os.remove(OUT + old + q) for q in ('.mp3', '.mp3.import') if os.path.exists(OUT + old + q)]
            continue
        w = who(os.path.splitext(os.path.basename(f))[0])
        if not w: strange.append(os.path.basename(f) + ': whose line?'); continue
        y, note = take(f, w[1])
        if y is None: strange.append(os.path.basename(f) + ': ' + note); continue
        name = '%s_%s_%s' % (w[0][0], w[1], hashlib.sha1(y.tobytes()).hexdigest()[:6]); old = T.get(w[0][0], {}).get(w[1]); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-b:a', '64k', OUT + name + '.mp3'], input=y.tobytes(), check=True); new += 1
        for k in w[0]: T.setdefault(k, {})[w[1]] = name
        print('%-52s %.1f s %s' % (name, len(y) / R, note))
        if old and old != name and not any(old in l.values() for l in T.values()): [os.remove(OUT + old + q) for q in ('.mp3', '.mp3.import') if os.path.exists(OUT + old + q)]
    if S: json.dump({k: S[k] for k in STORY if k in S}, open(TALE, 'w', encoding='utf8'), indent=1)
    json.dump(dict(sorted(T.items())), open(TABLE, 'w', encoding='utf8'), indent=1); shutil.rmtree(tmp); print('taken in', new, 'of', len(files)); [print('  NOT UNDERSTOOD', s) for s in strange]
if __name__ == '__main__': main()
