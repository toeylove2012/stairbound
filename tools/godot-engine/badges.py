# Nine painted badges (Gemini, 2 Jan 2027) cut out of one sheet on magenta: python3 tools/godot-engine/badges.py <sheet.jpg>  ->  art/badge_hp.webp, art/el9_*.webp
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
a = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float); H, W, _ = a.shape
key = (np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) > 90
lab, n = nd.label(key); out = np.isin(lab, np.setdiff1d(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]], [0]))  # only the ground that touches the edge: garnet and violet stay
body = nd.binary_erosion(~out, iterations=4)
al = np.clip(nd.gaussian_filter(body.astype(float), 1.2), 0, 1); rgb = a.copy()
idx = nd.distance_transform_edt(~nd.binary_erosion(body, iterations=5), return_distances=False, return_indices=True); edge = ~nd.binary_erosion(body, iterations=5); rgb[edge] = a[idx[0][edge], idx[1][edge]]  # the rim takes its colour from inside, no magenta left
im = Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype('uint8'), 'RGBA')
if len(sys.argv) > 2 and sys.argv[2] == 'three':  # third sheet: mana, attack, the count of a pile, the crossed swords of the meeting page
    for k, box, h in [('badge_mana2', (0, 0, W // 2, H // 2), 192), ('badge_atk2', (W // 2, 0, W, H // 2), 192), ('badge_count', (0, H // 2, W // 2, H), 90), ('badge_duel', (W // 2, H // 2, W, H), 340)]:
        c = im.crop(box); c = c.crop(c.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()); s = h / c.height; c = c.resize((round(c.width * s), h), Image.LANCZOS)
        if k == 'badge_mana2': # the stone a little lighter: mana must be found at a glance
            q = np.asarray(c).astype(float); m = np.clip((q[..., 2:3] - q[..., 0:1]) / 40, 0, 1); q[..., :3] = q[..., :3] * (1 - m) + m * (q[..., :3] * [1.0, 1.42, 1.36] + [0, 6, 10]); c = Image.fromarray(q.clip(0, 255).astype('uint8'), 'RGBA')
        c.save(f'apps/godot-client/art/{k}.webp', quality=94, method=6); print(k, c.size)
    sys.exit()
if len(sys.argv) > 2:  # second sheet: blood, armour, name plaque (a ruby did not read as blood: the owner, 2 Jan 2027)
    for k, box, h in [('badge_hp', (0, 0, W // 2, int(H * .62)), 196), ('badge_armor', (W // 2, 0, W, int(H * .62)), 190), ('kit/plaque', (0, int(H * .62), W, H), 60)]:
        c = im.crop(box); c = c.crop(c.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()); s = h / c.height; c = c.resize((round(c.width * s), h), Image.LANCZOS); c.save(f'apps/godot-client/art/{k}.webp', quality=95, method=6); print(k, c.size)
    sys.exit()
for i, k in enumerate([None] + ['el9_' + e for e in 'fire water wind earth lightning wood holy shadow'.split()]):
    if k is None: continue
    x, y = i % 3 * W // 3, i // 3 * H // 3; c = im.crop((x, y, x + W // 3, y + H // 3)); c = c.crop(c.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox())
    s = 190 / c.height if i == 0 else 176 / max(c.size); c = c.resize((round(c.width * s), round(c.height * s)), Image.LANCZOS); c.save(f'apps/godot-client/art/{k}.webp', quality=94, method=6); print(k, c.size)
