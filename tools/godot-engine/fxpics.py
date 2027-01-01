# Painted layers of the great effects (entry.gd), from pictures on pure black: python3 tools/godot-engine/fxpics.py <folder with the pngs> [film.mp4]
# They go to apps/web-client/public/assets/fx/<name>.webp; build_client.py makes the .pic of each. A film becomes one sheet, 5 pictures wide, 6 high, quick at the start and slow at the end.
import os, subprocess, sys, tempfile
import numpy as np
from PIL import Image
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../apps/web-client/public/assets/fx/'); os.makedirs(OUT, exist_ok=True)
def black(im): a = np.asarray(im.convert('RGB')).astype(np.float32) / 255; l = a.max(2, keepdims=True); return a * np.clip((l - .03) / .06, 0, 1) # black is black
def save(a, n, q=86): im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)); im.save(OUT + n + '.webp', 'WEBP', quality=q, method=6); print(n, im.size, os.path.getsize(OUT + n + '.webp') // 1000, 'kB')
def body(src, n, size, grow=9, veil=(), whole=False, bright=False): # a thing, not a light: it gets an edge of its own (dark wood must hide what is behind it)
    from PIL import ImageFilter
    a = black(Image.open(src)); m = Image.fromarray(((a.max(2) > .055) * 255).astype(np.uint8)); ys, xs = np.where(np.asarray(m) > 0); box = (0, 0, a.shape[1], a.shape[0]) if whole else (max(0, xs.min() - 12), max(0, ys.min() - 12), xs.max() + 12, ys.max() + 12); m = m.resize((m.size[0] // 2, m.size[1] // 2))
    m = m.filter(ImageFilter.MaxFilter(grow)).filter(ImageFilter.MinFilter(grow)).filter(ImageFilter.GaussianBlur(4)).resize((a.shape[1], a.shape[0])); l = np.clip(a.max(2) / .16, 0, 1); k = np.asarray(m).astype(np.float32) / 255
    near = np.asarray(Image.fromarray((l * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(10))).astype(np.float32) / 255; al = k * np.clip(near * 3.2 - .9, 0, 1) # wisps stay thin
    if bright: al = np.clip((a.max(2) - .14) / .30, 0, 1)
    for x, y, r in veil: # mist over a place that a game for everybody does not show
        h, w = a.shape[:2]; yy, xx = np.mgrid[0:h, 0:w]; q = np.clip(1.25 - np.hypot((xx - x * w) / (r * w), (yy - y * h) / (r * 1.25 * w)), 0, 1)[..., None] ** .6; f = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(34))).astype(np.float32) / 255; a = a * (1 - q) + (f * .8 + np.array([.10, .34, .30])) * q
    im = Image.fromarray((np.dstack([a, al]) * 255).astype(np.uint8), 'RGBA').crop(box); im.thumbnail((size, size), Image.LANCZOS); im.save(OUT + n + '.webp', 'WEBP', quality=90, method=6, exact=True); print(n, im.size, os.path.getsize(OUT + n + '.webp') // 1000, 'kB')
def feather(h, w, t, s, b): y = np.linspace(0, 1, h)[:, None]; x = np.linspace(0, 1, w)[None]; f = lambda v, e: np.clip(v / e, 0, 1) if e else 1; return (f(x, s) * f(1 - x, s) * f(y, t) * f(1 - y, b))[..., None]
def still(src, n, size, trim=True):
    im = Image.open(src); a = black(im); m = a.max(2) > .05
    if trim: ys, xs = np.where(m); p = 12; a = a[max(0, ys.min() - p):ys.max() + p, max(0, xs.min() - p):xs.max() + p]
    im = Image.fromarray((a * 255).astype(np.uint8)); im.thumbnail((size, size), Image.LANCZOS); save(np.asarray(im).astype(np.float32) / 255, n)
def film(src, n, times, cx, w, cell=(480, 350), cols=5):
    d = tempfile.mkdtemp(); subprocess.run(['ffmpeg', '-v', 'error', '-i', src, d + '/%04d.png'], check=True); fs = sorted(os.listdir(d)); rows = (len(times) + cols - 1) // cols; S = np.zeros((rows * cell[1], cols * cell[0], 3), np.float32)
    for i, t in enumerate(times):
        im = Image.open(f'{d}/{fs[min(len(fs) - 1, int(t * 24))]}').convert('RGB'); im = im.crop((cx - w // 2, 0, cx + w // 2, im.size[1])).resize(cell, Image.LANCZOS); a = black(im) * feather(cell[1], cell[0], .04, .07, .03); y, x = divmod(i, cols); S[y * cell[1]:(y + 1) * cell[1], x * cell[0]:(x + 1) * cell[0]] = a
    save(S, n, 82)
def living(src, n, times, box, cell, cols, q=84, bright=False, sides=(.15, .15), clean=None, thin=.07): # a film of a THING: every picture gets an edge of its own; box = left, top, right, bottom in the film; sides: how far it fades out left and right; clean(time, picture) paints mistakes of the film black; thin: what is darker counts as empty
    from PIL import ImageFilter
    d = tempfile.mkdtemp(); subprocess.run(['ffmpeg', '-v', 'error', '-i', src, d + '/%04d.png'], check=True); fs = sorted(os.listdir(d)); rows = (len(times) + cols - 1) // cols; S = np.zeros((rows * cell[1], cols * cell[0], 4), np.float32); fe = (feather(cell[1], cell[0], .03, 0, .07) * np.clip(np.linspace(0, 1, cell[0]) / sides[0], 0, 1)[None, :, None] * np.clip(np.linspace(1, 0, cell[0]) / sides[1], 0, 1)[None, :, None]) ** 1.3
    for i, t in enumerate(times):
        im = Image.open(f'{d}/{fs[min(len(fs) - 1, int(t * 24))]}').convert('RGB'); (clean(t, im) if clean else None); a = black(im.crop(box).resize(cell, Image.LANCZOS)) * fe; l = a.max(2); m = Image.fromarray(((l > thin) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.6))
        near = np.asarray(Image.fromarray((np.clip(l / .16, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))).astype(np.float32) / 255; al = np.asarray(m).astype(np.float32) / 255 * np.clip(near * 3.0 - .8, 0, 1); al = np.clip((l - .14) / .30, 0, 1) if bright else al; y, x = divmod(i, cols); S[y * cell[1]:(y + 1) * cell[1], x * cell[0]:(x + 1) * cell[0]] = np.dstack([a, al * fe[..., 0]]) # bright: a thing of light has no dark parts, its edge lies close
    im = Image.fromarray((np.clip(S, 0, 1) * 255).astype(np.uint8), 'RGBA'); im.save(OUT + n + '.webp', 'WEBP', quality=q, method=6, exact=True); print(n, im.size, os.path.getsize(OUT + n + '.webp') // 1000, 'kB')
def creature(src, n, times, box, cell, cols, q=84, sides=(.15, .15), clean=None, dark=7, hole=900, glow=.74, bowl=False): # like living(), for somebody with dark fur, ash or black armour: whatever is a little brighter than the empty film belongs to him, small holes are closed, and coloured glow stays light (glow: how colourful something dim must be to count as light)
    import cv2; from scipy import ndimage as nd
    d = tempfile.mkdtemp(); subprocess.run(['ffmpeg', '-v', 'error', '-i', src, d + '/%04d.png'], check=True); fs = sorted(os.listdir(d)); rows = (len(times) + cols - 1) // cols; S = np.zeros((rows * cell[1], cols * cell[0], 4), np.float32)
    fe = (feather(cell[1], cell[0], .03, 0, .05) * np.clip(np.linspace(0, 1, cell[0]) / sides[0], 0, 1)[None, :, None] * np.clip(np.linspace(1, 0, cell[0]) / sides[1], 0, 1)[None, :, None]) ** 1.2
    if bowl: yy, xx = np.mgrid[0:cell[1], 0:cell[0]]; yy = yy / cell[1]; xx = xx / cell[0]; fe = fe * np.where(yy > .5, np.clip((1 - ((xx - .5) / .5) ** 2 - ((yy - .5) / .49) ** 2) / .4, 0, 1), 1)[..., None] # bowl: the lower half runs out round, or a cloud at the edge of the film is a box
    for i, t in enumerate(times):
        im = Image.open(f'{d}/{fs[min(len(fs) - 1, int(t * 24))]}').convert('RGB'); (clean(t, im) if clean else None); a = np.asarray(im.crop(box)).astype(np.float32); mx = a.max(2); sat = (mx - a.min(2)) / np.maximum(mx, 1); g = cv2.GaussianBlur(mx, (0, 0), 1.2)
        light = np.clip((sat - glow) / .15, 0, 1) * np.clip((150 - g) / 50, 0, 1); light = cv2.GaussianBlur(light, (0, 0), 2); own = ((g > dark) & (light < .5)).astype(np.uint8); own = cv2.morphologyEx(own, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13)))
        lab, k = nd.label(own == 0); size = np.bincount(lab.ravel()); own = own | ((size[lab] < hole) & (lab > 0)); lab, k = nd.label(own); size = np.bincount(lab.ravel()); own = own & ((size[lab] > 160) | (mx > 90)); body_ = np.clip(cv2.GaussianBlur(cv2.erode(own.astype(np.float32), np.ones((3, 3))), (0, 0), 1.3), 0, 1)
        lit = np.clip((mx / 255 - .10) / .45, 0, 1) * .8; al = np.maximum(body_ * (1 - light), lit); c = np.maximum(a - 3, 0) / 255 * 255 / 252; c = c * np.clip(al * 3 + np.clip(mx / 255 - .03, 0, 1) * 8, 0, 1)[..., None]; z = cv2.resize(np.dstack([c, al]), cell, interpolation=cv2.INTER_AREA); y, x = divmod(i, cols); S[y * cell[1]:(y + 1) * cell[1], x * cell[0]:(x + 1) * cell[0]] = z * fe
    im = Image.fromarray((np.clip(S, 0, 1) * 255).astype(np.uint8), 'RGBA'); im.save(OUT + n + '.webp', 'WEBP', quality=q, method=6, exact=True); print(n, im.size, os.path.getsize(OUT + n + '.webp') // 1000, 'kB')
SHIP = [.30, .45, .58, .70, .80, .90, 1.0, 1.08, 1.16, 1.25, 1.34, 1.45, 1.58, 1.72, 1.9, 2.1, 2.35, 2.6, 2.9, 3.2, 5.6, 5.9, 6.15, 6.4, 6.6, 6.8, 6.95, 7.08, 7.2, 7.3, 7.4, 7.5, 7.62, 7.75, 7.9, 8.08, 8.28, 8.5, 8.75, 9.05, 9.4, 9.8] # living(film, 'sea_ride', SHIP, (0, 0, 720, 1120), (360, 560), 7)
WINGS = [1.2, 1.4, 1.55, 1.7, 1.85, 1.95, 2.0, 2.05, 2.1, 2.15, 2.2, 2.25, 2.3, 2.35, 2.42, 2.5, 2.6, 2.75, 3.0, 3.4, 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.8, 5.9, 6.0, 6.1, 6.2, 6.3, 6.45, 6.6, 8.35, 8.6, 8.8, 8.95, 9.1, 9.25, 9.45] # (0, 0, 1280, 580), (580, 263), 7
GENERAL = [0.0, .6, 1.0, 1.15, 1.25, 1.33, 1.4, 1.5, 1.7, 1.85, 2.0, 2.12, 2.22, 2.33, 2.42, 2.55, 2.7, 2.9, 4.25, 4.4, 4.55, 4.7, 4.85, 5.9, 6.1, 6.3, 6.5, 6.7, 6.9, 7.05, 7.15, 7.25, 7.33, 7.42, 7.55, 7.8, 8.05, 8.3, 8.5, 8.7, 8.9, 9.1] # (70, 0, 1130, 720), (500, 340), 7
DOORS = [0.0, .5, 1.0, 1.33, 1.6, 1.8, 1.95, 2.05, 2.12, 2.2, 2.28, 2.36, 2.45, 2.55, 2.67, 2.8, 3.0, 3.2, 3.5, 3.8, 4.1, 4.4, 4.8, 5.2, 5.6, 6.0, 6.4, 6.7, 6.85, 7.0, 7.15, 7.33, 7.5, 7.7, 7.9, 8.1, 8.3, 8.5, 8.7, 8.95, 9.2, 9.5] # (90, 0, 1130, 720), (500, 346), 7
WOLF = [.2, .7, 1.0, 1.1, 1.2, 1.3, 1.45, 1.7, 1.95, 2.05, 2.14, 2.24, 2.33, 2.42, 2.5, 2.62, 2.78, 3.0, 3.25, 3.5, 4.0, 4.7, 4.85, 4.95, 5.05, 5.2, 5.35, 5.5, 5.62, 5.78, 6.0, 6.4, 7.1, 7.35, 7.55, 7.72, 7.88, 8.05, 8.25, 8.5, 8.8, 9.2] # (30, 0, 1130, 720), (500, 327), 7, creature, sides=(.10, .05), clean=wolf_eyes
def wolf_eyes(t, im): # the film had a second pair of eyes that hung in the air
    if .9 < t < 2.2: im.paste((0, 0, 0), (544, 268, 580 if t > 2.0 else 612, 350))
    if .9 < t < 1.6: im.paste((0, 0, 0), (612, 268, 728 if t > 1.4 else 745, 350))
WYRM = [0, .5, .85, .98, 1.04, 1.1, 1.17, 1.25, 1.35, 1.5, 1.7, 1.95, 2.2, 2.5, 2.75, 3.0, 3.25, 3.5, 3.75, 4.0, 4.25, 4.5, 4.75, 5.0, 5.12, 5.25, 5.37, 5.45, 5.52, 5.65, 5.9, 6.2, 6.5, 6.95, 7.2, 7.45, 7.7, 8.0, 8.3, 8.6, 9.0, 9.4] # (0, 0, 1130, 720), (500, 318), 7, creature, sides=(.10, .08), dark=60
ASH = [.3, .6, .9, 1.15, 1.35, 1.5, 1.75, 2.0, 2.2, 2.4, 2.7, 3.0, 3.2, 3.38, 3.45, 3.55, 3.7, 3.9, 4.1, 4.35, 4.6, 4.85, 5.05, 5.2, 5.35, 5.5, 5.62, 5.72, 5.82, 5.92, 6.0, 6.1, 6.25, 6.5, 6.9, 7.2, 7.5, 7.8, 8.1, 8.4, 8.7, 9.0] # (110, 0, 1130, 720), (500, 353), 7, creature, sides=(.12, .12), dark=15, bowl=True
WASP = [.3, .6, .85, 1.1, 1.25, 1.4, 1.55, 1.7, 1.85, 2.0, 2.2, 2.4, 2.55, 2.64, 2.7, 2.76, 2.88, 3.05, 3.3, 3.55, 3.8, 4.05, 4.3, 4.6, 4.9, 5.2, 5.5, 5.9, 6.2, 6.4, 6.5, 6.6, 6.7, 6.8, 6.9, 7.0, 7.15, 7.3, 7.5, 7.7, 7.95, 8.3] # (110, 0, 1130, 720), (500, 353), 7, creature, sides=(.06, .06), dark=12
BLAST = [.3, .4, .5, .6, .7, .8, .9, 1.0, 1.1, 1.25, 1.4, 1.55, 1.7, 1.9, 2.1, 2.35, 2.6, 2.9, 3.2, 3.5, 3.8, 4.1, 4.5, 4.9, 5.3, 5.7, 6.1, 6.5, 6.9, 7.4]
if __name__ == '__main__':
    d = sys.argv[1].rstrip('/') + '/'; body(d + 'ghostship.png', 'sea_ship', 1300, veil=[(0.278, 0.440, .045)]); still(d + 'compass.png', 'sea_compass', 900); still(d + 'swirl.png', 'sea_swirl', 900, False); still(d + 'crown.png', 'sea_crown', 1000); still(d + 'wave.png', 'sea_wave', 1400)
    if len(sys.argv) > 2: film(sys.argv[2], 'sea_burst', [.08, .2, .32, .45, .6, .75, .95, 1.2, 1.45, 1.7, 1.9, 2.1, 2.3, 2.5, 2.75, 3.0, 3.3, 3.7, 4.2, 4.7, 5.1, 5.4, 5.7, 6.0, 6.3, 6.6, 6.9, 7.2, 7.6, 8.2], 640, 990)
