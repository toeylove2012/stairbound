#!/usr/bin/env python3
"""Stand-in pictures (public/assets/ow/soon_*.webp) for the art that is still to be painted (tools/new_art.json). A stair in moonlight, one per picture.

    python3 tools/make_soon_art.py        then: python3 tools/make_motion_maps.py && node tools/media_lock.mjs

Every card, Hero Power and portrait that used a picture outside ow/ gets the stand-in, and the old picture leaves with its sharp copy, motion map and clip.
tools/take_new_art.py puts the real picture in later."""
import colorsys, glob, json, os, random
from PIL import Image, ImageChops, ImageDraw, ImageFilter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); PUB = ROOT + '/apps/web-client/public'; S = ROOT + '/packages/shared-data/src'; MAP = ROOT + '/tools/new_art.json'
load = lambda f: json.load(open(f)); man, kinds, art = load(S + '/assets-manifest.json'), load(S + '/golden-kinds.json'), load(MAP)
K = kinds if any(k.endswith('.webp') for k in kinds) else next(v for v in kinds.values() if isinstance(v, dict) and any(k.endswith('.webp') for k in v))
HUE = {'kiln': .56, 'sk': .02, 'clock': .11, 'sl': .74}
def paint(name, hue):
    r = random.Random(name); h = (hue + r.uniform(-.03, .03)) % 1; W, H = 640, 480
    c = lambda s, v: tuple(int(255 * x) for x in colorsys.hsv_to_rgb(h, s, v)); im = Image.new('RGB', (W, H)); d = ImageDraw.Draw(im)
    for y in range(H): d.line([(0, y), (W, y)], fill=c(.62, .10 + .30 * (1 - y / H)))
    mx, my = r.randint(380, 500), r.randint(90, 140); glow = Image.new('RGB', (W, H)); g = ImageDraw.Draw(glow); g.ellipse([mx - 90, my - 90, mx + 90, my + 90], fill=c(.35, .75)); im = ImageChops.screen(im, glow.filter(ImageFilter.GaussianBlur(60)))
    d = ImageDraw.Draw(im); d.ellipse([mx - 38, my - 38, mx + 38, my + 38], fill=(255, 238, 196)); n = r.randint(6, 9); w = (mx + 20) / n; top = my + 46
    for i in range(n): x = i * w; y = H - 40 - (H - 40 - top) * (i + 1) / n; d.rectangle([x, y, W if i == n - 1 else x + w + 1, H], fill=c(.5, .09 + .012 * i)); d.rectangle([x, y, W if i == n - 1 else x + w + 1, y + 6], fill=(214, 164, 84)); d.rectangle([x, y + 6, W if i == n - 1 else x + w + 1, y + 11], fill=(110, 74, 34))
    for _ in range(40): x, y, s = r.randint(0, W), r.randint(0, 260), r.choice((1, 1, 2)); d.ellipse([x, y, x + s, y + s], fill=(230, 214, 180)) if y < top else None
    return im.filter(ImageFilter.GaussianBlur(.7))
n = 0
for f, old in list(art['to'].items()):
    if old.startswith('/assets/ow/'): continue
    b, new = os.path.basename(old), f'/assets/ow/soon_{f[3:-4]}.webp'; paint(f, HUE.get(old.split('/')[2], .6)).save(PUB + new, quality=80, method=6)
    for part in ('CARD_ARTS', 'PORTRAITS'):
        for k, u in man[part].items():
            if u == old and (k not in art.get('keepOld', {}).get(f, [])): man[part][k] = new
    art['to'][f] = new; K[os.path.basename(new)] = K.get(b, 'dust'); n += 1
    if any(u == old for p in ('CARD_ARTS', 'PORTRAITS') for u in man[p].values()): print('still used', old); continue
    K.pop(b, None); d, s = os.path.split(PUB + old)
    for l in ('HD', 'HD_NATIVE'): man[l] = [x for x in man[l] if x != b]
    for p in [PUB + old, f'{d}/hd/{s}', f'{PUB}/assets/motion/{s}', *glob.glob(f'{PUB}/assets/anim/{s[:-5]}.*')]:
        if os.path.exists(p): os.remove(p)
json.dump(man, open(S + '/assets-manifest.json', 'w'), ensure_ascii=False, indent=2); json.dump(kinds, open(S + '/golden-kinds.json', 'w'), ensure_ascii=False, indent=1); json.dump(art, open(MAP, 'w'), ensure_ascii=False, indent=1); print(n, 'stand-ins')
