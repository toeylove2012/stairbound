# A ring of light painted on black -> art/state/<name>.webp with its own light as alpha and a breath of dark under it, so that it is seen on pale stone: python3 tools/godot-engine/ring.py <picture> <name>
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
a = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float) / 255; l = a.max(2); b = l > 0.35; lab, n = nd.label(nd.binary_dilation(b, iterations=6)); big = lab == 1 + np.argmax(nd.sum(b, lab, range(1, n + 1)))
ys, xs = np.where(big & b); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max(); w, h = x1 - x0, y1 - y0; px, py = int(w * .17), int(h * .13)  # room for the glow
a = np.pad(a, ((py, py), (px, px), (0, 0)))[y0:y1 + 2 * py, x0:x1 + 2 * px]; l = np.clip((a.max(2) - 0.035) * 1.35, 0, 1); rgb = np.clip(a / np.maximum(a.max(2), 1e-3)[..., None] * np.clip(a.max(2) * 1.1 + 0.12, 0, 1)[..., None], 0, 1)
d = np.clip(nd.gaussian_filter(l, w * .018) * 1.1, 0, .62); dark = np.array([.05, .15, .14]); o = l + d * (1 - l); c = (rgb * l[..., None] + dark * (d * (1 - l))[..., None]) / np.maximum(o, 1e-3)[..., None]
im = Image.fromarray((np.dstack([c, o]) * 255).clip(0, 255).astype('uint8'), 'RGBA').resize((432, 504), Image.LANCZOS); im.save(f'apps/godot-client/art/state/{sys.argv[2]}.webp', quality=92, method=6); print(im.size, w, h)
