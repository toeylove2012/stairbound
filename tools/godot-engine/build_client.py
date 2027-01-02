"""Fills apps/godot-client from the parts that both clients share: the rules (js2gd.mjs), the card data, the card pictures.
   python3 tools/godot-engine/build_client.py          needs Pillow and node. The pictures go to pics/ (not in git) as small WebP files named .pic,
   with --pics only the pictures: rules and data are in git (this is what the deploy does)
   because Godot must not import them: a phone unpacks only the ones a match needs, the web version fetches them one by one."""
import json, os, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../..')); OUT = ROOT + '/apps/godot-client'; PUB = ROOT + '/apps/web-client/public'; D = ROOT + '/packages/shared-data/src/'
PICS = '--pics' in sys.argv
if not PICS: subprocess.run(['node', ROOT + '/tools/godot-engine/js2gd.mjs', OUT + '/rules/sb.gd'], check=True)
j = lambda n: json.load(open(D + n, encoding='utf8')); h, q, m = j('heroes.json'), j('quests.json'), j('assets-manifest.json')
key = lambda p: p[len('/assets/'):].rsplit('.', 1)[0]
arts = {k: key(v) for k, v in m['CARD_ARTS'].items()}; faces = {k: key(v) for k, v in m['PORTRAITS'].items()}
tale = json.load(open(ROOT + '/tools/godot-engine/tale.json', encoding='utf8')); arts.update(tale['pics']); faces.update({k: tale['pics'][k] for k in tale['heroes']}) # the first chapter: its few cards and two Heroes live only in this client
if not PICS:
    rar = json.loads(subprocess.run(['node', '--input-type=module', '-e', "import('" + ROOT + "/packages/shared-data/src/index.js').then((m) => console.log(JSON.stringify(Object.fromEntries(Object.entries(m.CARDS).map(([k, c]) => [k, m.getCardRarity(c)])))))"], check=True, capture_output=True, text=True).stdout)
    melee = json.loads(subprocess.run(['node', '--input-type=module', '-e', "import('" + ROOT + "/apps/web-client/src/classic/melee.js').then((m) => console.log(JSON.stringify(m.MELEE)))"], check=True, capture_output=True, text=True).stdout) # what a minion strikes with, from its picture
    econ = json.loads(subprocess.run(['node', '--input-type=module', '-e', "Promise.all([import('" + ROOT + "/packages/shared-data/src/economy.js'), import('" + ROOT + "/packages/game-engine/src/rules.js')]).then(([e, r]) => console.log(JSON.stringify({ pack: e.PACK_COST_GOLD, three: e.THREE_WIN_GOLD, daily: e.DAILY_WIN_GOLD_CAP, drop: e.OVERLORD_DROP_RATE, golden: e.OVERLORD_GOLDEN_RATE, pity: e.PITY_TIMERS, foil: e.GOLDEN_FOIL_RATES, dust: e.ARCANE_DUST, rest_days: r.GAME_RULES.TOWER_RUN_COOLDOWN_DAYS })))"], check=True, capture_output=True, text=True).stdout)
    thai = json.loads(subprocess.run(['node', ROOT + '/tools/godot-engine/thai.mjs'], check=True, capture_output=True, text=True).stdout); cards = j('cards.json') # the web game makes this Thai while it runs; here it is written into the data
    lessons = thai.pop('lessons'); tale = thai.pop('tale')
    for k, t in thai.pop('cards').items(): cards[k]['textTH'] = t
    for k, t in thai.pop('powers').items(): a, b = k.split('.'); h['HEROES'][a][b]['textTH'] = t
    for k, t in thai.pop('bosses').items(): h['HEROES'][k]['p2DescTH'] = t
    cards.update(tale['cards']); h['HEROES'].update(tale['heroes']); rar.update({k: 'common' for k in tale['cards']})
    from PIL import Image; import numpy as np # how much daylight a picture has: shaders/night.gdshaderinc makes it night
    def day(k):
        f = f'{PUB}/assets/{k}.webp'
        if not os.path.exists(f): return 0
        a = np.asarray(Image.open(f).convert('RGB').resize((64, 64))).astype(float) / 255 @ np.array([.3, .59, .11]); t = min(1, max(0, (.5 * a.mean() + .5 * a[:26].mean() - .27) / .23)); return round(t * t * (3 - 2 * t), 2)
    days = {k: day(k) for k in sorted(set(arts.values()))}; days = {k: v for k, v in days.items() if v}
    json.dump({'day': days, 'cut': sorted(f[:-7] for f in os.listdir(PUB + '/assets/bust') if f.endswith('_c.webp')), 'econ': econ, 'tale': {k: tale[k] for k in ('intro', 'scenes', 'last', 'bosses')}, 'thai': thai, 'lessons': lessons, 'kinds': {k.rsplit('.', 1)[0]: v for k, v in j('golden-kinds.json').items()}, 'rarity': rar, 'melee': melee, 'cards': cards, 'heroes': h['HEROES'], 'bosses': h['OVERLORD_BOSSES'], 'quests': q['QUESTS'], 'lodestar': q['LODESTAR_POOLS'], 'decks': j('decks.json'), 'arts': arts, 'faces': faces},
              open(OUT + '/data/game.json', 'w', encoding='utf8'), ensure_ascii=False, separators=(',', ':'))
want = {k: (560, 80) for k in [*arts.values(), *faces.values()]}
for b in ('ember_forge', 'frost_lake', 'market_roof', 'night_garden', 'aldermere', 'the_long_stair', 'candlewick_court'): want[f'ui/load_{b}'], want[f'stage_{b}'] = (1800, 80), (2100, 86)
for f in os.listdir(PUB + '/assets/bust'): want['bust/' + f[:-5]] = (440, 88) # the Heroes at the table, cut out of their portraits
for k in ['ui/scene_hub', 'ui/scene_stair'] + ['ui/night_' + r for r in 'archive landing market terrace dawn out tower yard'.split()]: want[k] = (2100 if 'night_' in k else 1600, 84)
for k in {v.rsplit('/', 1)[-1] for v in arts.values() if not v.startswith('tale/')}: want['motion/' + k] = (224, 92) # golden cards: what flows in each picture
for f in os.listdir(PUB + '/assets/fx'): want['fx/' + f[:-5]] = (2400, 88) # the painted layers of a legend's entrance (entry.gd)
def one(it):
    k, (size, quality) = it; src, dst = f'{PUB}/assets/{k}.webp', f'{OUT}/pics/{k}.pic'
    if not os.path.exists(src): return k
    if os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src): return None
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if k.startswith('fx/'): shutil.copyfile(src, dst); return None # as it is: saved again, the clear parts turn into grey squares
    im = Image.open(src); im = im.convert('RGBA' if im.mode in ('RGBA', 'P', 'LA') else 'RGB'); im.thumbnail((size, size), Image.LANCZOS); im.save(dst, 'WEBP', quality=quality, method=4)
with ThreadPoolExecutor(2) as ex: miss = [x for x in ex.map(one, want.items()) if x]
n = sum(os.path.getsize(os.path.join(a, f)) for a, _, fs in os.walk(OUT + '/pics') for f in fs); print(len(want), 'pictures', n // 1000000, 'MB', 'missing:', miss[:8])
