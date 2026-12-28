# The frames the heroes stand in, one per board and side, in that board's own stone or gold: public/assets/ui/board/hero_<board>_<side>.webp
# The openings are the ones of apps/web-client/src/classic/heroSlot.js (SLOT and arch: keep `outline` the same shape as arch()).
# Everything comes from one distance field: height -> light from the top left, dark painted outlines, joints, a shadow on the table and one on the picture.
import re, sys, numpy as np, cv2
from PIL import Image
S = 3; M = 34                                             # picture pixels per stage unit; border round the opening
SRC = open('apps/web-client/src/classic/heroSlot.js', encoding='utf8').read()
SLOT = {k: [tuple(map(int, x)) for x in re.findall(r'\[(\d+), (\d+), (\d+), (\d+)\]', v)] for k, v in re.findall(r'(board_\w+): \[(.*)\]', SRC)}
STYLE = {
    'aldermere': dict(kind='round', lit=(228, 214, 184), mid=(194, 177, 147), low=(134, 117, 101), ink=(74, 58, 50), bead=((246, 214, 140), (188, 138, 66), (96, 60, 30)), B=17, joints=11, moss=1),
    'the_long_stair': dict(kind='octa', lit=(190, 182, 170), mid=(142, 134, 130), low=(88, 82, 88), ink=(44, 38, 44), bead=((236, 196, 120), (170, 122, 62), (80, 52, 34)), B=17, joints=0, moss=0),
    'candlewick_court': dict(kind='court', lit=(250, 214, 134), mid=(196, 140, 66), low=(104, 64, 36), ink=(44, 26, 24), bead=((255, 230, 160), (206, 150, 72), (92, 54, 30)), B=15, joints=0, moss=0)}

def outline(w, h, kind):
    if kind == 'round':
        ry = 70; a = np.linspace(np.pi, 0, 90); return [(0, h)] + [(w / 2 + w / 2 * np.cos(t), ry - ry * np.sin(t)) for t in a] + [(w, h)]
    if kind == 'octa':
        c = 36; return [(0, h), (0, c), (c, 0), (w - c, 0), (w, c), (w, h)]
    p = [((1 - t) ** 2 * 0 + 2 * t * (1 - t) * w / 2 + t * t * w, (1 - t) ** 2 * 20 + 2 * t * (1 - t) * -20 + t * t * 20) for t in np.linspace(0, 1, 40)]
    return [(0, h)] + p + [(w, h)]

def noise(H, W, cell, seed, oct=4):
    g = np.random.default_rng(seed); o = np.zeros((H, W), np.float32); amp = 1; t = 0
    for i in range(oct):
        n = max(2, int(max(H, W) / cell * 2 ** i)); o += amp * cv2.resize(g.random((n, n)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC); t += amp; amp *= .55
    return o / t
ss = lambda a, b, v: (lambda q: q * q * (3 - 2 * q))(np.clip((v - a) / (b - a), 0, 1))
mix = lambda a, b, k: a + (b - a) * k[..., None]
col = lambda c: np.array(c, np.float32) / 255

def frame(board, side, w, h):
    st = STYLE[board]; W, H = (w + 2 * M) * S, (h + 2 * M) * S; pts = (np.array(outline(w, h, st['kind'])) + M) * S; gold = st['kind'] == 'court'; B = st['B']
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.round(pts * 16).astype(np.int32)], 255, cv2.LINE_AA, 4); inside = m > 127
    d = (cv2.distanceTransform((~inside).astype(np.uint8), cv2.DIST_L2, 5) - cv2.distanceTransform(inside.astype(np.uint8), cv2.DIST_L2, 5)) / S  # stage units, > 0 on the frame
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); ux, uy = x / S - M, y / S - M; n1, n2 = noise(H, W, 60, 3 + side), noise(H, W, 14, 9 + side)
    sill = np.maximum(np.maximum(-9 - ux, ux - w - 9), np.maximum(h - 2 - uy, uy - h - 13)) if not gold else np.full((H, W), 99., np.float32)  # a stone sill under the picture
    dw = d + (n1 - .5) * (0 if gold else 1.5); on = (d > 0) & ((dw < B) | (sill < 0)); body = np.where(sill < 0, np.maximum(4.6 + np.minimum(-sill, 6), 0), dw)
    # --- height
    z = np.zeros((H, W), np.float32)
    if gold:
        z += 2.6 * np.sqrt(np.clip(1 - ((d - 3.4) / 3.4) ** 2, 0, 1)) + 1.8 * np.sqrt(np.clip(1 - ((d - 11) / 4) ** 2, 0, 1)) + 1.0 * ss(6.6, 7.6, d) * (1 - ss(14, 15, d))
        z -= .9 * np.exp(-((d - 7.0) / .5) ** 2)
    else:
        z += 1.9 * np.sqrt(np.clip(1 - ((d - 2.1) / 2.1) ** 2, 0, 1)) * (sill >= 0) + 3.2 * ss(4.6, 7.4, dw) * (1 - ss(B - 3.4, B + .2, dw)) * (sill >= 0) + (sill < 0) * 3.6 * ss(0, 3.2, -sill)
        z += (n2 - .5) * .45 + (n1 - .5) * .6
    ang = np.arctan2(uy - 70, ux - w / 2); joint = np.zeros((H, W), np.float32); stone = np.zeros((H, W), np.float32)
    if st['joints']:                                      # wedge stones round the arch, blocks down the sides
        k = (ang + np.pi) / np.pi * st['joints']; jl = 85.; top = uy < 70; idx = np.where(top, np.floor(k), 40 + np.floor((uy - 70) / 33) + 7 * (ux > w / 2)); dj = np.where(top, np.abs(k - np.round(k)) * np.pi / st['joints'] * np.hypot(ux - w / 2, uy - 70), np.abs((uy - 70) / 33 - np.round((uy - 70) / 33)) * 33)
        stone = np.random.default_rng(5).random(200)[idx.astype(int) % 200].astype(np.float32); joint = (1 - ss(.35, 1.15, dj)) * ss(4.4, 5.4, dw) * (sill >= 0)
    if st['kind'] == 'octa':                              # a carved meander, as on the platform
        c = np.where(np.abs(ux - w / 2) > w / 2, uy, np.where(uy < 0, ux, uy)); f = np.mod(c + 3, 15.); b2 = ((dw > 8.2) & (dw < 9.4)) | ((dw > 12) & (dw < 13.2)); key = ((b2 & (f < 11)) | ((np.abs(f - 11) < .7) & (dw > 8.2) & (dw < 13.2)) | ((np.abs(f - 1) < .7) & (dw > 8.2) & (dw < 11))) & (sill >= 0); joint = cv2.GaussianBlur(key.astype(np.float32), (0, 0), .9)
    z -= joint * (1.5 if st['joints'] else 1.1); z = cv2.GaussianBlur(z, (0, 0), 1.0)
    gy, gx = np.gradient(z, 1 / S); nz = 1 / np.sqrt(gx * gx + gy * gy + 1); L = np.array([-.52, -.66, .54]); lam = np.clip((-gx * L[0] - gy * L[1] + L[2]) * nz, 0, 1.2)
    # --- paint: three tones that melt into each other, as on the boards
    t = np.clip(lam * 1.02 + (n1 - .5) * .09 + (stone - .5) * .20, 0, 1); lit, mid, low = map(col, (st['lit'], st['mid'], st['low'])); c = mix(np.broadcast_to(low, (H, W, 3)), mid, ss(.12, .50, t)); c = mix(c, lit, ss(.52, .88, t))
    if not gold:
        be = [col(v) for v in st['bead']]; bc = mix(np.broadcast_to(be[2], (H, W, 3)), be[1], ss(.15, .5, lam)); bc = mix(bc, be[0], ss(.60, .95, lam)); c = mix(c, bc, (1 - ss(3.9, 4.3, d)) * (sill >= 0))
        c *= (1 - .10 * ss(.55, .75, n2) + .05 * ss(.6, .3, n2))[..., None]
    else:
        c = mix(c, col((255, 246, 206)), ss(.93, 1.02, lam) * .85)
    c = mix(c, col(st['ink']), np.clip(joint * (.80 if st['joints'] else .62), 0, 1))
    if not gold: c = mix(c, col(st['ink']), np.exp(-((d - 4.6) / .55) ** 2) * .85 * (sill >= 0))
    if st['moss']: mo = ss(.60, .74, noise(H, W, 40, 21 + side)) * ss(h - 60, h - 5, uy) * ss(5, 7, dw); c = mix(c, col((126, 138, 70)) * (.7 + .5 * lam)[..., None], mo * .62)
    a = on.astype(np.float32); e = np.where(sill < 0, -sill, np.minimum(B - dw, 99)); e = np.where(d < 1.0, np.minimum(e, 9), e); c = mix(c, col(st['ink']), (1 - ss(.5, 1.7, e)) * .95)
    c = mix(c, col(st['ink']) * .5, (1 - ss(0, .9, d)))
    a = cv2.GaussianBlur(a, (0, 0), .7) * (d > -.4)
    # --- the keystone of the painted arch, and the finial of the painted gold frame
    if st['kind'] != 'octa':
        top = -(B * .5) - (0 if gold else 1); q = np.abs(ux - w / 2) * (1.0 if gold else .92) + np.abs(uy - top) * .82; r = 12.5; f = r - q; zz = np.clip(f, 0, 4) - 1.3 * np.exp(-((f - 5.6) / .7) ** 2); zz = cv2.GaussianBlur(zz.astype(np.float32), (0, 0), .9); gy, gx = np.gradient(zz, 1 / S); nz = 1 / np.sqrt(gx * gx + gy * gy + 1); l2 = np.clip((-gx * L[0] - gy * L[1] + L[2]) * nz, 0, 1.1)
        be = [col(v) for v in st['bead']] if gold else [lit, mid, low]; k = mix(np.broadcast_to(be[2], (H, W, 3)), be[1], ss(.12, .5, l2)); k = mix(k, be[0], ss(.55, .92, l2)); k = mix(k, col(st['ink']), (1 - ss(.5, 1.6, f)) * .95); on2 = cv2.GaussianBlur((f > 0).astype(np.float32), (0, 0), .7); c = mix(c, k, on2); a = np.maximum(a, on2)
    # --- shadows: on the table, and of the frame on the picture
    solid = cv2.GaussianBlur((a > .5).astype(np.float32), (0, 0), 1); whole = np.maximum(solid, inside.astype(np.float32)); sh = cv2.GaussianBlur(np.roll(np.roll(whole, int(7 * S), 0), int(4 * S), 1), (0, 0), 5.0 * S) * .62 + cv2.GaussianBlur(whole, (0, 0), 1.6 * S) * .45; sh = np.clip(sh, 0, .82) * (1 - inside)
    ins = cv2.GaussianBlur(np.roll(np.roll(1 - inside.astype(np.float32), int(5 * S), 0), int(3 * S), 1), (0, 0), 3.2 * S) * .80 * inside
    al = a + (1 - a) * np.maximum(sh, ins); rgb = c * (a / np.maximum(al, 1e-4))[..., None] + col((16, 9, 14)) * (1 - a / np.maximum(al, 1e-4))[..., None]
    fade = np.minimum(np.minimum(x, W - 1 - x), np.minimum(y, H - 1 - y)) / (8 * S); al = al * np.clip(fade, 0, 1)
    out = np.dstack([np.clip(rgb, 0, 1), np.clip(al, 0, 1)]); out = cv2.resize(out, ((w + 2 * M) * 2, (h + 2 * M) * 2), interpolation=cv2.INTER_AREA); return Image.fromarray((out * 255).astype(np.uint8), 'RGBA')

if __name__ == '__main__':
    for key, v in SLOT.items():
        b = key.replace('board_', '').replace('_pc', '')
        for i, (l, r, t, bo) in enumerate(v): frame(b, i, r - l, bo - t).save(f'apps/web-client/public/assets/ui/board/hero_{key[6:]}_{"foe" if i == 0 else "me"}.webp', quality=90, method=6)
    print('ok', len(SLOT) * 2)
