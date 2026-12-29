#!/usr/bin/env python3
"""Mixes the taps and the element impacts of the Godot client out of sounds that are already ours (apps/godot-client/sfx).
Run: python3 tools/godot-engine/mix_sfx.py   then let Godot import them. A changed sound needs a NEW name (players keep the old file)."""
import os, subprocess
D = os.path.join(os.path.dirname(__file__), '../../apps/godot-client/sfx/')
# name: (seconds, peak, [(file, gain, speed, filter, delay in ms)])
# ms: = a piece of the owner's set "magic_spells_split" (29 Dec 2026: "put them in"). WHERE IT COMES FROM IS NOT CONFIRMED: before a release ask him, or run this with MS empty to be back on our own sounds only.
MS = os.environ.get('MS', '')  # folder with the 17 files; not in this repository
MIX = {
 'tap': (0.13, 0.42, [('knock', 1.0, 1.35, 'lowpass=f=1500', 0), ('click', 0.16, 0.8, 'lowpass=f=2600', 0)]),
 'el_fire': (1.10, 0.82, [('ms:07_fire_ice_crackle_spell@1.92', 1.0, 1.0, 'highpass=f=75', 0), ('fire_burst', 0.75, 0.92, 'highpass=f=120', 0), ('hit_body', 0.4, 0.85, 'lowpass=f=900', 0)]),
 'el_water': (0.95, 0.76, [('ms:04_crystal_shimmer_chime@0.17', 1.0, 1.0, 'highpass=f=90', 0), ('hit_body2', 0.6, 1.12, 'highpass=f=260', 0), ('metal_break', 0.22, 1.35, 'highpass=f=1200,lowpass=f=6500', 25)]),
 'el_wind': (0.90, 0.76, [('ms:14_wind_vortex_whoosh@1.86', 1.0, 1.0, 'highpass=f=130', 0), ('slash_wind', 0.6, 1.12, 'highpass=f=200', 0), ('hit_body3', 0.4, 1.2, 'highpass=f=150', 20)]),
 'el_holy': (1.20, 0.74, [('ms:12_bell_chime_buff@0.17', 1.0, 1.0, 'highpass=f=110', 0), ('burst_light', 0.4, 1.15, 'highpass=f=120', 0), ('hit_body', 0.4, 1.1, 'lowpass=f=1600', 0)]),
 'el_shadow': (1.10, 0.82, [('ms:06_dark_energy_burst@0.14', 1.0, 1.0, 'highpass=f=90', 0), ('hush', 0.7, 0.75, 'highpass=f=150,lowpass=f=2400', 15), ('hit_body', 0.4, 0.7, 'highpass=f=110', 0)]),
 'el_clock': (0.90, 0.76, [('ms:13_magic_gong_hit@0.15', 1.0, 1.0, 'highpass=f=110', 0), ('latch', 0.5, 0.85, 'lowpass=f=5000', 0), ('knock', 0.4, 0.8, 'anull', 90)]),
 'el_none': (0.95, 0.78, [('ms:03_magic_whoosh_impact_1@0.67', 1.0, 1.0, 'highpass=f=85', 0), ('hit_body', 0.55, 1.0, 'highpass=f=100', 0)]),
 'el_big': (1.40, 0.80, [('ms:11_earth_shatter_spell@1.98', 1.0, 1.0, 'highpass=f=70', 0), ('shock_debris', 0.5, 1.0, 'highpass=f=100', 0)]),
 'cast_out': (0.55, 0.60, [('ms:05_quick_spell_cast_1@0.16', 1.0, 1.0, 'highpass=f=140', 0), ('slash_wind', 0.45, 1.0, 'highpass=f=250', 0)]),
 'mend': (1.10, 0.60, [('ms:15_sparkle_cast_hit@0.15', 1.0, 1.0, 'highpass=f=130', 0), ('glint', 0.25, 0.9, 'lowpass=f=7000', 60)]),
}
for k, (sec, peak, parts) in MIX.items():
    a, f = [], []
    if not MS: parts = [q for q in parts if not q[0].startswith('ms:')]
    for i, (n, g, s, flt, ms) in enumerate(parts):
        a += ['-ss', n.split('@')[1], '-i', os.path.join(MS, n[3:].split('@')[0] + '.mp3')] if n.startswith('ms:') else ['-i', f'{D}{n}.mp3']; f.append(f'[{i}:a]aformat=channel_layouts=mono,aresample=44100,asetrate={int(44100 * s)},aresample=44100,{flt},volume={g},adelay={ms}[p{i}]')
    f.append(''.join(f'[p{i}]' for i in range(len(parts))) + f'amix=inputs={len(parts)}:normalize=0,atrim=0:{sec},afade=t=in:d=0.003,afade=t=out:st={sec * 0.45:.3f}:d={sec * 0.55:.3f}[o]'); g = ';'.join(f)
    out = subprocess.run(['ffmpeg', '-nostdin', '-hide_banner', *a, '-filter_complex', g + ';[o]volumedetect[v]', '-map', '[v]', '-f', 'null', '-'], capture_output=True, text=True).stderr
    top = float(out.split('max_volume: ')[1].split(' dB')[0]); import math; up = 20 * math.log10(peak) - top
    subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', *a, '-filter_complex', g + f';[o]volume={up:.2f}dB[v]', '-map', '[v]', '-c:a', 'libmp3lame', '-b:a', '128k', f'{D}{k}.mp3'], check=True); print(k, sec, f'{up:+.1f} dB')
