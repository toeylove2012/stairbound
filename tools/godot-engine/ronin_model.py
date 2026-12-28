"""The Ronin's body from his painted model sheet (made with Gemini for this game): the paintings are the paint of a real solid.
   python3 tools/godot-engine/ronin_model.py     (paintings: ronin-sheet/) -> art/ronin/*.webp, *.raw   then: godot --headless --path apps/godot-client -- --bake_ronin -> *.res
Units: feet at y = 0, forward +Z, his left +X, S units for one pixel of the sheet."""
import cv2, numpy as np, os, sys
from scipy import ndimage as nd
from PIL import Image
from skimage.measure import marching_cubes
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ronin-sheet'); OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../apps/godot-client/art/ronin'); os.makedirs(OUT, exist_ok=True)
S, CX, CZ, Y0 = 0.000863, 875.5, 930.0, 2222.0
X = lambda px: (np.asarray(px, float) - CX) * S
Y = lambda py: (Y0 - np.asarray(py, float)) * S
Z = lambda px: (CZ - np.asarray(px, float)) * S  # the side view looks to the left
def key(n):
    im = cv2.imread(f'{SRC}/{n}'); lab = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(int); d = np.abs(lab - lab[5:60, 5:60].reshape(-1, 3).mean(0)).sum(2); m = (d > 34).astype(np.uint8)
    k, l, s, _ = cv2.connectedComponentsWithStats(m, 8); m = np.isin(l, [i for i in range(1, k) if s[i, 4] > 1500]).astype(np.uint8); return im, m
def bleed(im, m): # paint runs on past the outline, so that no blue ever shows
    e = cv2.erode(m, np.ones((5, 5), np.uint8)); i = nd.distance_transform_edt(e == 0, return_distances=False, return_indices=True); return im[i[0], i[1]]
front, mf = key('ronin_front.webp'); back, mb = key('ronin_back.webp')
P = lambda t: np.array(t, float)
# ---------- solids: every one is a distance (negative inside)
def smin(a, b, k): h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def rows(x, y, z, T, n=2.3): # a body given by its outline in rows: y, left, right, front, back (pixels of the sheet)
    T = P(sorted(T, key=lambda r: -r[0])); yy = Y(T[:, 0]); f = lambda c: np.interp(y, yy, c)
    x0, x1, zf, zb = f(X(T[:, 1])), f(X(T[:, 2])), f(Z(T[:, 3])), f(Z(T[:, 4])); a, b = (x1 - x0) / 2, (zf - zb) / 2; r = (np.abs((x - (x0 + x1) / 2) / a) ** n + np.abs((z - (zf + zb) / 2) / b) ** n) ** (1 / n)
    return np.maximum((r - 1) * np.minimum(a, b), np.maximum(yy[0] - y, y - yy[-1]))
def bone(x, y, z, L, flat=1.0): # a limb: points (px, py, side px, half width in pixels)
    q = [(X(p[0]), Y(p[1]), Z(p[2]), p[3] * S) for p in L]; d = 9.0
    for a, b in zip(q, q[1:]):
        v = P(b[:3]) - P(a[:3]); w = [x - a[0], y - a[1], z - a[2]]; h = np.clip((w[0] * v[0] + w[1] * v[1] + w[2] * v[2]) / (v @ v), 0, 1)
        d = np.minimum(d, np.sqrt((w[0] - h * v[0]) ** 2 + (w[1] - h * v[1]) ** 2 + ((w[2] - h * v[2]) / flat) ** 2) - (a[3] + (b[3] - a[3]) * h))
    return d
def ball(x, y, z, c, r): c = (X(c[0]), Y(c[1]), Z(c[2])); r = P(r) * S; q = np.sqrt(((x - c[0]) / r[0]) ** 2 + ((y - c[1]) / r[1]) ** 2 + ((z - c[2]) / r[2]) ** 2); return (q - 1) * r.min()
dt = cv2.distanceTransform(mf, cv2.DIST_L2, 5)
def puff(x, y, z, poly, side, fat, most, m=None): # what is drawn inside `poly`, blown up like a cushion
    a = np.zeros_like(mf); cv2.fillPoly(a, [np.int32(poly)], 1); a &= mf; e = cv2.distanceTransform(a, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - a, cv2.DIST_L2, 5)
    e = nd.map_coordinates(cv2.GaussianBlur(e, (0, 0), 3), [Y0 - y / S, x / S + CX], order=1, mode='nearest') * S
    return np.where(e > 0, np.abs(z - Z(side)) - np.minimum(np.sqrt(np.maximum(e, 0)) * fat, most * S), np.maximum(-e, np.abs(z - Z(side)) * 0.5))
MIR = lambda L: [(1751 - p[0],) + tuple(p[1:]) for p in L]
ARM = [(652, 600, 965, 92), (585, 720, 975, 88), (520, 850, 985, 78), (478, 930, 985, 72), (425, 1010, 980, 63), (380, 1090, 975, 55), (338, 1165, 965, 44)]
LEG = [(780, 1180, 900, 95), (752, 1330, 905, 106), (715, 1480, 920, 106), (702, 1600, 935, 104), (700, 1700, 945, 100), (700, 1755, 950, 88)]
SHAFT = [(698, 1790, 950, 96), (693, 1850, 950, 96), (690, 1900, 950, 76), (690, 1980, 950, 70), (680, 2060, 950, 62), (672, 2110, 955, 60)]
TRUNK = [(1230, 690, 1061, 742, 1020), (1100, 662, 1089, 728, 1022), (1040, 676, 1075, 735, 1012), (985, 680, 1071, 738, 1008), (920, 672, 1079, 732, 1020), (850, 668, 1083, 728, 1038), (760, 664, 1087, 726, 1052), (680, 652, 1099, 736, 1062), (610, 640, 1111, 752, 1068), (560, 668, 1083, 768, 1062), (520, 712, 1039, 780, 1048)]
SCARF = [(655, 818, 932, 748, 900), (610, 745, 1006, 738, 1046), (560, 726, 1025, 742, 1062), (510, 748, 1003, 742, 1040), (470, 768, 983, 744, 1010), (430, 778, 973, 742, 985), (405, 784, 967, 738, 970)]
HEAD = [(455, 790, 961, 748, 960), (410, 778, 973, 730, 968), (350, 772, 979, 728, 975), (300, 774, 977, 738, 978), (255, 795, 956, 756, 960), (228, 826, 925, 800, 925)]
def solid(x, y, z):
    d = rows(x, y, z, TRUNK, 2.5); d = smin(d, rows(x, y, z, SCARF, 2.2), 0.012); d = smin(d, rows(x, y, z, HEAD, 2.2), 0.010); d = np.minimum(d, ball(x, y, z, (877, 205, 972), (46, 52, 46)))
    for f in (lambda L: L, MIR):
        d = smin(d, bone(x, y, z, f(ARM)), 0.016); d = np.minimum(d, bone(x, y, z, f(LEG))); d = smin(d, bone(x, y, z, f(SHAFT)), 0.008)
        d = smin(d, bone(x, y, z, f([(668, 2140, 990, 52), (655, 2160, 930, 56), (628, 2178, 850, 50), (615, 2186, 800, 40)]), 1.0), 0.02)
    d = np.minimum(d, puff(x, y, z, [(250, 1150), (420, 1130), (420, 1350), (250, 1350)], 955, 0.20, 34)); d = np.minimum(d, puff(x, y, z, MIR([(250, 1150), (420, 1130), (420, 1350), (250, 1350)]), 955, 0.20, 34))
    return np.maximum(d, -y + 0.002)
# ---------- what stands out from the body, drawn on the sheet: polygon, height in pixels
REL = [([(545, 565), (610, 520), (690, 480), (722, 500), (748, 612), (706, 640), (640, 690), (606, 650), (575, 612)], 30), ([(505, 688), (560, 640), (600, 650), (640, 690), (596, 740), (545, 726)], 22), ([(482, 760), (520, 720), (596, 740), (566, 802), (520, 788)], 20),
       ([(1000, 645), (1040, 535), (1075, 520), (1180, 570), (1172, 598), (1108, 690)], 26), ([(1110, 690), (1172, 600), (1215, 690), (1265, 760), (1180, 802)], 18),
       ([(605, 1140), (640, 1095), (705, 1110), (720, 1160), (705, 1290), (650, 1290), (573, 1245)], 70), ([(1028, 1230), (1060, 1140), (1055, 1110), (1130, 1120), (1120, 1180), (1175, 1260), (1165, 1310), (1110, 1340), (1040, 1310)], 78),
       ([(672, 995), (1078, 995), (1078, 1045), (672, 1045)], 14), ([(950, 1040), (998, 1040), (1000, 1380), (985, 1412), (958, 1380)], 34), ([(740, 640), (790, 620), (1080, 930), (1070, 960), (940, 860)], 13), ([(800, 700), (850, 710), (905, 830), (880, 840), (780, 740)], 18),
       ([(395, 890), (430, 875), (460, 930), (520, 990), (420, 1090), (380, 1160), (330, 1150), (300, 1110)], 12), ([(1356, 890), (1321, 875), (1291, 930), (1231, 990), (1331, 1090), (1371, 1160), (1421, 1150), (1451, 1110)], 12),
       ([(600, 1760), (795, 1760), (800, 1870), (690, 1890), (585, 1860)], 10), ([(1151, 1760), (956, 1760), (951, 1870), (1061, 1890), (1166, 1860)], 10)]
hf = np.zeros(mf.shape, np.float32)
for p, h in REL: a = np.zeros(mf.shape, np.uint8); cv2.fillPoly(a, [np.int32(p)], 1); hf = np.maximum(hf, a * float(h))
hf = cv2.GaussianBlur(hf, (0, 0), 5); lum = cv2.cvtColor(front, cv2.COLOR_BGR2GRAY).astype(np.float32); lumb = cv2.cvtColor(back, cv2.COLOR_BGR2GRAY).astype(np.float32)
fine = lambda l: np.clip(cv2.GaussianBlur(l, (0, 0), 4) - cv2.GaussianBlur(l, (0, 0), 22), -34, 34) * 0.16 # light strokes stand out, dark ones lie deep
Hf, Hb = hf + fine(lum), hf[:, ::-1][:, :] * 0; Hb = np.roll(hf[:, ::-1], 0, 1) + fine(lumb)
# ---------- the bones: name, from, to. Two of them move a point
J = {'hip': (875.5, 1130, 890), 'chest': (875.5, 900, 890), 'neck': (875.5, 470, 880), 'rs': (652, 600, 965), 're': (490, 915, 985), 'rw': (338, 1165, 965), 'rl': (775, 1180, 905), 'rk': (702, 1610, 938), 'ra': (675, 2105, 955)}
def weights(V, part):
    n = len(V); A = np.zeros(n); B = np.zeros(n); W = np.zeros(n); y = V[:, 1]; ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1)); pt = lambda k: P((X(J[k][0]), Y(J[k][1]), Z(J[k][2])))
    # trunk: 0 hip, 1 chest, 2 head
    A[:] = 0; B[:] = 1; W[:] = ss(Y(1040), Y(860), y); up = y > Y(620); A[up] = 1; B[up] = 2; W[up] = ss(Y(520), Y(420), y[up])
    for side, o in ((-1, 6), (1, 3)): # his right arm: 6 7 8, his left arm: 3 4 5
        q = V * P((-side, 1, 1)); s, e, w = pt('rs'), pt('re'), pt('rw'); m = part == ('R' if side < 0 else 'L')
        u = ((q - s) @ (e - s)) / ((e - s) @ (e - s)); v = ((q - e) @ (w - e)) / ((w - e) @ (w - e)); a = m & (v < -0.0 + 0.0) | m & (u < 0.8)
        k = m & (u < 0.55); A[k] = 1; B[k] = o; W[k] = ss(-0.34, 0.16, u[k]); k = m & (u >= 0.55) & (v < 0.5); A[k] = o; B[k] = o + 1; W[k] = ss(-0.26, 0.24, v[k]); k = m & (u >= 0.55) & (v >= 0.5); A[k] = o + 1; B[k] = o + 2; W[k] = ss(0.86, 1.06, v[k])
        h, kn, an = pt('rl'), pt('rk'), pt('ra'); m = part == ('r' if side < 0 else 'l'); o2 = 12 if side < 0 else 9
        k = m & (y > h[1] - 0.16); A[k] = 0; B[k] = o2; W[k] = ss(h[1] + 0.05, h[1] - 0.14, y[k]); k = m & (y <= h[1] - 0.16) & (y > 0.30); A[k] = o2; B[k] = o2 + 1; W[k] = ss(kn[1] + 0.15, kn[1] - 0.13, y[k]); k = m & (y <= 0.30); A[k] = o2 + 1; B[k] = o2 + 2; W[k] = ss(an[1] + 0.05, an[1] - 0.03, y[k])
    return A, B, W
def build(res, name):
    lo, hi = P((-0.56, -0.02, -0.30)), P((0.56, 1.80, 0.32)); ax = [np.arange(a, b, res) for a, b in zip(lo, hi)]; g = np.meshgrid(*ax, indexing='ij'); D = solid(*g).astype(np.float32); V, F, _, _ = marching_cubes(nd.gaussian_filter(D, 0.6), 0.0, spacing=(res,) * 3); V += lo; F = F[:, ::-1]
    def normals(V):
        n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); N = np.zeros_like(V)
        for i in range(3): np.add.at(N, F[:, i], n)
        return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    N = normals(V); c = V.mean(0); N *= np.sign(((V - c) * N).sum(1).mean()); px = V[:, 0] / S + CX; py = Y0 - V[:, 1] / S; pbx = CX * 2 - px
    hF = nd.map_coordinates(Hf, [py, px], order=1, mode='nearest'); hB = nd.map_coordinates(Hb, [py, pbx], order=1, mode='nearest'); w = np.clip(N[:, 2] * 2.2 + 0.5, 0, 1); amt = np.clip(np.abs(N[:, 2]) * 1.6, 0.25, 1); V2 = V + N * ((hF * w + hB * (1 - w)) * S * amt)[:, None]
    # which part a point belongs to, decided on the undisplaced solid
    d = {'T': np.minimum(rows(*V.T, TRUNK, 2.5), np.minimum(rows(*V.T, SCARF, 2.2), rows(*V.T, HEAD, 2.2))) - 0.012, 'R': bone(*V.T, ARM + [(320, 1330, 955, 50)]), 'L': bone(*V.T, MIR(ARM + [(320, 1330, 955, 50)])), 'r': bone(*V.T, LEG + SHAFT + [(615, 2186, 800, 40)]), 'l': bone(*V.T, MIR(LEG + SHAFT + [(615, 2186, 800, 40)]))}
    k = list(d); part = np.array(k)[np.argmin(np.stack([d[i] for i in k]), 0)]; A, B, W = weights(V, part); N2 = normals(V2); N2 *= np.sign((N2 * N).sum(1).mean())
    # how much sky a point sees: the solid itself is asked
    ao = np.ones(len(V))
    for i, h in enumerate((0.02, 0.05, 0.10, 0.17)):
        q = (V2 + N2 * h - lo) / res; ao -= np.clip(h - nd.map_coordinates(D, q.T, order=1, mode='nearest'), 0, h) / h * (0.34, 0.26, 0.2, 0.14)[i]
    skin = (py > 1165) & np.isin(part, ['R', 'L']); r = np.zeros((len(V), 16), np.float32); r[:, 0:3] = V2; r[:, 3:6] = N2; h_, w_ = mf.shape; r[:, 6] = np.where(w > 0.5, px, pbx) / w_; r[:, 7] = py / h_; r[:, 8] = np.clip(ao, 0, 1); r[:, 9] = w; r[:, 10] = np.select([skin, part == 'r', part == 'l'], [0.3, 0.6, 0.6], 0.0); r[:, 11] = np.select([part == 'R', part == 'L'], [0.4, 0.4], 0.0); r[:, 12] = A; r[:, 13] = B; r[:, 14] = W; r[:, 15] = 0
    r[:, 10] = np.where(np.isin(part, ['r', 'l']), 0.6, r[:, 10]); r[:, 11] = 0; return V2, F, r
# ---------- cloth, hat and sword: sheets and rods. Every point: place, normal, uv, (sky, front, matter, wind), (bone, bone, share, along)
M_SKIRT, M_CLOAK, M_LEG, M_HAT, M_ROD, M_STEEL = 0.15, 0.45, 0.6, 0.75, 0.9, 1.0; HANG = 15
def grid(nu, nv, f, out=True): # f(u 0..1, v 0..1) -> place, uv, (sky, front, matter, wind), (a, b, share, along)
    u, v = np.meshgrid(np.linspace(0, 1, nu), np.linspace(0, 1, nv), indexing='ij'); p, uv, c, x = (q if isinstance(q, np.ndarray) else np.stack([np.broadcast_to(np.asarray(e, float), u.shape) for e in q], 2) for q in f(u, v)); du = np.gradient(p, axis=0); dv = np.gradient(p, axis=1); n = np.cross(du, dv); n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9)
    if (n * (p - P([0, 0.9, 0]))).sum(2).mean() < 0 and out: n = -n # the painted side looks away from him
    r = np.concatenate([p, n, uv, c, x], 2).reshape(-1, 16).astype(np.float32); i = np.arange(nu * nv).reshape(nu, nv); a, b, c_, d = i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel(), i[:-1, 1:].ravel(); return r, np.concatenate([np.stack([a, b, c_], 1), np.stack([a, c_, d], 1)])
st = lambda *a: a; ss = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
def skirt(u, v):
    g = u * 2 * np.pi; py = 1120 + v * 720; T = P([(1120, 215, 735, 1010), (1200, 232, 700, 1062), (1300, 268, 684, 1092), (1450, 305, 668, 1135), (1600, 345, 652, 1165), (1700, 378, 645, 1188), (1840, 398, 640, 1200)]); a, zf, zb = (np.interp(py, T[:, 0], T[:, k]) for k in (1, 2, 3)); f = 1 + (0.055 * np.sin(g * 9 + 1) + 0.035 * np.sin(g * 17)) * ss(0.05, 0.8, v)
    s, c = np.sin(g), np.cos(g); sx = np.sign(s) * np.abs(s) ** 0.9; sz = np.sign(c) * np.abs(c) ** 0.9; x = a * sx * f * S; z = ((zf + zb) / -2 + CZ) * S + (zb - zf) / 2 * sz * f * S; px = x / S + CX; w = np.where(c >= 0, 1.0, 0.0)
    left = ss(-0.10, 0.10, x); lean = 0.55 * ss(0.05, 0.75, v); return st(x, Y(py), z), st(np.where(c >= 0, px, CX * 2 - px) / mf.shape[1], py / mf.shape[0]), st(0.55 + 0.45 * v, w, M_SKIRT, 0.30 * v * v), st(0, np.where(left > 0.5, 9, 12), lean * np.abs(left - 0.5) * 2, v)
def cloak(u, v): # it lies over both shoulders and falls behind him; its folds come from the neck
    q = (u - 0.5) * 2; g = q * 2.02; y0 = Y(500) - 0.02 * np.cos(g); drop = 1.12 - 0.26 * np.abs(q) ** 2.2; rx = 0.12 + 0.235 * ss(0, 0.17, v) + 0.17 * ss(0.15, 1, v); rz = 0.115 + 0.075 * ss(0, 0.16, v) + 0.27 * v ** 1.3
    y = y0 - drop * (0.055 * ss(0, 0.17, v) * 1.0 + 0.945 * np.clip((v - 0.07) / 0.93, 0, 1) ** 1.12); k = ss(0.12, 0.85, v); f = 1 + k * (0.085 * np.sin(q * 15.5 + 0.6) + 0.05 * np.sin(q * 27 + 2.0)); x = np.sin(g) * rx * f; z = -np.cos(g) * rz * f - 0.02 - 0.05 * k
    rad = -q * 1.33; far = np.interp(rad, HEM[0], HEM[1]); a = NECK[0] + np.sin(rad) * 120; b = NECK[1] + 8; uv = st((a + np.sin(rad) * (far - 60) * v) / HEM[2][1], (b + np.cos(rad) * (far - 10) * v) / HEM[2][0]); return st(x, y, z), uv, st(0.72 + 0.28 * np.sin(q * 15.5 + 0.6) * k, 0, M_CLOAK, 1.0 * ss(0.10, 1, v) ** 1.6), st(1, HANG, ss(0.10, 0.42, v), v)
def hat(u, v):
    g = u * 2 * np.pi; R = 0.485; r = v * 1.07; t = P([(0, 0.0), (0.08, 0.030), (0.45, 0.178), (0.50, 0.186), (1.0, 0.335), (1.07, 0.348)]); h = np.interp(r, t[:, 0], t[:, 1]) - 0.006 * np.sin(g * 5 + 1) * r - 0.010 * np.sin(g * 2 + 0.4) * r * r; l = np.interp(r, [0.44, 0.47, 0.52], [0.0, 0.012, 0.0])
    x, z = np.sin(g) * r * R, np.cos(g) * r * R; return st(x, 1.915 - h + l, z + 0.012), st(0.5 + np.sin(g) * r * 0.5 / 1.07, 0.5 + np.cos(g) * r * 0.5 / 1.07), st(1.0, 0, M_HAT, 0), st(2, 2, 0, v)
def rod(n, xs, flat, at, ax, up, k, x0, bones, fat=1.0): # a painted thing seen from the side, given a thickness
    im, m = key(n); H = m.shape; ax = ax / np.linalg.norm(ax); up = up - ax * (up @ ax); up /= np.linalg.norm(up); sd = np.cross(ax, up); q = []
    for x in xs: w = np.where(m[slice(*x[1]), int(x[0])])[0] + x[1][0]; q.append((x[0], w.min(), w.max()) if len(w) else (x[0], q[-1][1], q[-1][2]))
    q = P(q)
    def f(u, v):
        c = np.interp(u, np.linspace(0, 1, len(q)), q[:, 0]); a, b = np.interp(c, q[:, 0], q[:, 1]) + 1, np.interp(c, q[:, 0], q[:, 2]) - 1; g = v * 2 * np.pi; y = (a + b) / 2 - (b - a) / 2 * np.cos(g); s = (b - a) / 2 * np.sin(g) * flat(c); e = np.where((u < 1e-6) | (u > 1 - 1e-6), 0.02, 1.0) * fat; mid = (a + b) / 2; p0 = y; y = mid + (y - mid) * e
        ref = q[0, 3] if q.shape[1] > 3 else YC; p = P(at) + ((c - x0) * k)[..., None] * ax + ((ref - y) * k)[..., None] * up + (s * k * e)[..., None] * sd; return p, st(c / H[1], (mid + (p0 - mid) * 0.9) / H[0]), st(1.0, 0, bones[1], 0), st(bones[0], bones[0], 0, u)
    return grid(len(q), 15, f, False)
def join(L):
    n = 0; R, F = [], []
    for r, f in L: R.append(r); F.append(f + n); n += len(r)
    return np.concatenate(R), np.concatenate(F)
def write(name, r, F):
    with open(f'{OUT}/{name}.raw', 'wb') as f: f.write(np.int32([len(r), F.size]).tobytes()); f.write(r.astype(np.float32).tobytes()); f.write(F.astype(np.int32).tobytes())
    print(name, len(r), 'points', len(F), 'triangles')
# which pixels of the sheet are the torn strips of the skirt (the rest there is trousers); the back is the front seen from the other side
STRIPS = [[(500, 1100), (770, 1100), (745, 1290), (722, 1350), (702, 1440), (688, 1432), (660, 1470), (640, 1522), (628, 1530), (600, 1592), (585, 1636), (574, 1612), (552, 1650), (532, 1700), (522, 1790), (512, 1826), (490, 1800), (495, 1735)],
          [(755, 1100), (1010, 1100), (1000, 1420), (998, 1608), (986, 1598), (960, 1604), (940, 1636), (905, 1640), (890, 1690), (880, 1760), (866, 1752), (856, 1690), (838, 1656), (826, 1590), (800, 1570), (793, 1600), (786, 1530), (774, 1440), (766, 1470), (764, 1340)],
          [(995, 1100), (1250, 1100), (1250, 1820), (1238, 1800), (1212, 1700), (1180, 1660), (1150, 1590), (1130, 1562), (1072, 1552), (1062, 1576), (1036, 1510), (1003, 1430)]]
HOLES = [[(806, 1480), (822, 1505), (826, 1545), (808, 1546)], [(960, 1546), (974, 1562), (968, 1590), (956, 1592)], [(1108, 1512), (1114, 1546), (1104, 1546)]]
def strips(m):
    a = np.zeros_like(m)
    for q in STRIPS: cv2.fillPoly(a, [np.int32(q)], 1)
    for q in HOLES: cv2.fillPoly(a, [np.int32(q)], 0)
    return a
def paint(name, im, alpha, size, q=90): a = cv2.resize(np.dstack([im, (alpha * 255).astype(np.uint8)]), size, interpolation=cv2.INTER_AREA); Image.fromarray(cv2.cvtColor(a, cv2.COLOR_BGRA2RGBA)).save(f'{OUT}/{name}.webp', quality=q, method=6, exact=True) # exact: the paint under the transparent parts stays
def crop(n, size, pad=0): im, m = key(n); ys, xs = np.where(m); return im, m, xs.min(), xs.max(), ys.min(), ys.max()
YC = 0.0
NECK = (1178, 345); cm = key('cloak_back.webp'); HEM = [np.linspace(-1.4, 1.4, 57), [], cm[1].shape] # how far the cloth reaches in every direction from the neck
for a in HEM[0]: k = [q for q in range(0, 1400, 4) if cm[1][min(1751, int(NECK[1] + np.cos(a) * q)), np.clip(int(NECK[0] + np.sin(a) * q), 0, 2335)]]; HEM[1].append(max(k))
HEM[1] = nd.maximum_filter1d(P(HEM[1]), 7); HEM[1] = nd.gaussian_filter1d(HEM[1], 2)
if __name__ == '__main__':
    sm = strips(mf); paint('front', bleed(front, mf), sm & mf, (960, 1280)); paint('back', bleed(back, mb), sm[:, ::-1] & mb, (960, 1280))
    if os.path.exists(f'{SRC}/ronin_legs.webp'): im, m = key('ronin_legs.webp'); paint('legs', bleed(im, m)[1000:], m[1000:], (720, 550))
    im, m, x0, x1, y0, y1 = crop('hat_top.webp', 0); c = ((x0 + x1) // 2, (y0 + y1) // 2); h = 865; g = lambda a: a[c[1] - h:c[1] + h, c[0] - h:c[0] + h]; paint('hat', g(bleed(im, m)), g(m), (768, 768))
    paint('cloak', bleed(*cm), cm[1], (1168, 876), 88)
    im, m = key('katana.webp'); paint('katana', bleed(im, m), m, (1024, 576))
    _, F, r = build(0.0105, 'body'); lowV, lowF, lowr = build(0.026, 'body_low')
    YC = 1010.0; sheath = lambda n: rod('katana.webp', [(x, (900, 1112)) for x in np.linspace(633, 2574, n)], lambda c: 0.62 + 0 * c, (0.165, 1.03, 0.155), P((0.52, -0.33, -0.79)), P((0.1, 1.0, 0.1)), 0.00048, 633, (16, M_ROD), 1.12)
    body = [(r, F), grid(73, 17, skirt), grid(81, 27, cloak), grid(73, 25, hat), sheath(40)]; write('body', *join(body)); write('body_low', *join([(lowr, lowF), grid(37, 7, skirt), grid(33, 11, cloak), grid(37, 7, hat), sheath(8)]))
    YC = 590.0; gd = lambda c: np.where((c > 762) & (c < 822), 1.0, np.where(c < 762, 0.72, np.where(c < 890, 0.4, 0.16)))
    sw = rod('katana.webp', [(x, (430, 730)) for x in np.concatenate([np.linspace(148, 758, 26), np.linspace(764, 822, 8), np.linspace(826, 2572, 60)])], gd, (0, 0, 0), P((0, 0, 1)), P((0, 1, 0)), 0.0005, 822, (0, M_STEEL), 1.12); write('sword', *sw)
