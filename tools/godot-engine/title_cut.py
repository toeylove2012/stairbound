"""Cuts the painted name (art/logo_stairbound.webp) into its ten letters, each with its own step, for the opening (title.gd). python3 tools/godot-engine/title_cut.py
   Between two letters the knife looks for the way with the least paint. Also makes the glow round the name and the picture the engine shows while it starts (the crest alone)."""
import os, json
import numpy as np
from PIL import Image, ImageFilter
D = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../apps/godot-client/art')); im = Image.open(D + '/logo_stairbound.webp').convert('RGBA'); a = np.array(im); al = a[..., 3].astype(float); H, W = al.shape
mids = [70, 190, 312, 424, 530, 664, 786, 913, 1044, 1178]; cuts = [np.zeros(H, int)]
for l, r in zip(mids, mids[1:]):
    lo, hi = l + 25, r - 25; c = al[:, lo:hi] + 1 + abs(np.arange(lo, hi) - (l + r) / 2)[None] * .15; d = c.copy()
    for y in range(1, H): p = np.pad(d[y - 1], 1, constant_values=1e9); d[y] += np.minimum(np.minimum(p[:-2], p[1:-1]), p[2:])
    x = int(d[-1].argmin()); s = [x]
    for y in range(H - 2, -1, -1): k = [q for q in (x - 1, x, x + 1) if 0 <= q < hi - lo]; x = min(k, key=lambda q: d[y][q]); s.append(x)
    cuts.append(np.array(s[::-1]) + lo)
cuts.append(np.full(H, W)); out = []
X = np.arange(W)[None].repeat(H, 0)
for i in range(10):
    m = (X >= cuts[i][:, None]) & (X < cuts[i + 1][:, None]); b = a.copy(); b[..., 3] = np.where(m, a[..., 3], 0); ys, xs = np.where(b[..., 3] > 8); box = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)
    Image.fromarray(b).crop(box).save(f'{D}/title/letter_{i}.webp', quality=95, method=6); col = al[:, mids[i]] > 128; out.append([*box])
print(json.dumps(out))
P = 90; g = Image.new('L', (W + 2 * P, H + 2 * P)); g.paste(im.split()[3], (P, P)); s = np.array(g.filter(ImageFilter.GaussianBlur(9))).astype(float) * .55 + np.array(g.filter(ImageFilter.GaussianBlur(30))).astype(float) * .75; s = np.clip(s, 0, 255).astype('uint8')
Image.fromarray(s).resize(((W + 2 * P) // 2, (H + 2 * P) // 2)).convert('RGB').save(D + '/title/glow.webp', quality=90)
b = Image.open(D + '/boot.png').convert('RGB'); n = np.array(b).astype(float); bg = np.array(b.crop((0, 0, 1600, 900))).astype(float); dark = np.array([10, 13, 26.]) # the crest alone, a little bigger, in the middle
c = np.array(b.crop((655, 160, 945, 450)).resize((360, 360), Image.LANCZOS)).astype(float); yy, xx = np.mgrid[0:900, 0:1600]; r = np.hypot((xx - 800) / 620, (yy - 450) / 360); o = dark[None, None] + np.clip(1 - r, 0, 1)[..., None] ** 1.6 * np.array([44, 30, 22.])
R = np.hypot(np.arange(360)[None] - 179.5, np.arange(360)[:, None] - 179.5); m = np.clip((164 - R) / 2.0, 0, 1)[..., None]; o[270:630, 620:980] = o[270:630, 620:980] * (1 - m) + c * m
Image.fromarray(o.clip(0, 255).astype('uint8')).save(D + '/boot_v2.png', optimize=True)
