#!/usr/bin/env python3
"""Gives a painted card frame another colour: python3 tools/tint_frames.py
All class frames are the same painting in other colours, so what differs between four of them is the coloured stone; gold, ribbon and parchment stay untouched.
Writes frame_<class>_v2.webp (a new name: browsers keep a picture by name for good). Used by cardSkin.js (V2) and apps/godot-client/card.gd (FRAME_V2)."""
import os, numpy as np
from PIL import Image, ImageFilter
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../apps/web-client/public/assets/frames/')
NEW = {'merchant': ((196, 142, 40), 1.15), 'gunslinger': ((150, 152, 164), 1.12), 'striker': ((224, 96, 28), 1.1), 'ninja': ((58, 66, 92), .75), 'grave_conductor': ((34, 140, 112), .95), 'clockwright': ((120, 66, 168), 1.0)}  # colour, how bright
get = lambda k: np.asarray(Image.open(f'{D}frame_{k}.webp').convert('RGBA')).astype(np.float32)
four = np.stack([get(k)[..., :3] for k in ('archer', 'swordsman', 'magician', 'novice')])
m = np.clip(((four.max(0) - four.min(0)).max(-1) - 10) / 26, 0, 1)
m = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1))).astype(np.float32)[..., None] / 255
lum = (four * np.array([.3, .55, .15])).sum(-1).mean(0)[..., None] / 255
for k, (c, g) in NEW.items():
    b, c, l = get(k), np.array(c, np.float32) / 255, np.clip(lum * g, 0, 1)
    t = np.where(l < .5, c * l * 2, 1 - (1 - c) * (1 - l) * 1.8) * 255; b[..., :3] = b[..., :3] * (1 - m) + t * m
    Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).save(f'{D}frame_{k}_v2.webp', quality=86, method=6, alpha_quality=92)
