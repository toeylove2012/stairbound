"""The funny clip ("นี่คือเกมการ์ด ธรรมดาๆ"): python3 tools/promo/clip.py <dir with sea/lamps/door/wolf.avi> <out.mp4> [tall|wide] [--still frame,frame | --sound]
Shots come from test/clip.gd (--clip_shot=...), pictures and voices from the game. One list (SHOTS) says everything; times are frames, 30 a second."""
import subprocess, sys, os, json, numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../..")); G = ROOT + "/apps/godot-client/"; ART = ROOT + "/apps/web-client/public/assets/"
SRC, OUT, MODE = sys.argv[1], sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else "tall"); TALL = MODE == "tall"; FPS = 30
W, H = (1080, 1920) if TALL else (1920, 1080)
BOX = (0, 360, 1080, 1200) if TALL else (0, 0, 1920, 1080) # where the game stands in the picture
ORC, TUR = ART + "ow/hd/orc_warrior.webp", ART + "ow/hd/general_stoneback.webp"
# film: (file, first, last, hold first n, hold last n) | picture: (file, [cx, cy, height] from, to, frames); captions: (from, to, text, kind)
SHOTS = [
 dict(film=("sea", 66, 262, 10, 0), cap=[(0, 40, "นี่คือเกมการ์ด ธรรมดาๆ", ""), (40, 72, "แค่วางการ์ดเบาๆ", ""), (168, 206, "เบามาก", "")]),
 dict(film=("lamps", 100, 272, 0, 0), cap=[(0, 62, "เลขบนโคม = มานาที่ต้องจ่าย", "สาระ"), (64, 114, "จ่ายไม่ไหว โคมดับ", "สาระ"), (120, 172, "เหมือนเราตอนสิ้นเดือน", "")]),
 dict(pic=(ORC, [960, 700, 1400], [960, 690, 1290], 50), cap=[(4, 50, "นี่คือ Doorshield Orc", "")]),
 dict(pic=(ORC, [560, 760, 1060], [560, 760, 1000], 36), cap=[(0, 36, "โล่ = ประตู", "")]),
 dict(pic=(ORC, [1270, 840, 560], [1270, 850, 500], 42), cap=[(0, 42, "อาวุธ = ทัพพี", "")]),
 dict(film=("door", 92, 168, 0, 0), cap=[(0, 76, "ศัตรูต้องตีตัวนี้ก่อน", "สาระ")]),
 dict(film=("wolf", 74, 232, 0, 0), cap=[(0, 46, "หมาป่าตัวนี้ไม่กัดคนนะ", ""), (68, 104, "กัดแต่พระจันทร์", ""), (114, 158, "เพื่อนทุกตัวได้ +2/+1", "สาระ")]),
 dict(pic=(TUR, [960, 720, 1400], [860, 640, 1150], 54), cap=[(4, 54, "ส่วนเต่าตัวนี้ เฝ้าประตูเมือง", "")]),
 dict(pic=(TUR, [800, 590, 760], [790, 590, 640], 116), cap=[(2, 52, "“เมืองนั้นไม่มีแล้วใช่ไหม”", ""), (52, 116, "“งั้นฉันวางประตูลงได้แล้วสินะ”", "")]),
 dict(pic=(ORC, [980, 260, 460], [980, 260, 400], 50), cap=[(20, 50, "เดี๋ยวนะ", "")]),
 dict(pic=(ORC, [560, 760, 1060], [560, 560, 420], 44), cap=[(0, 44, "งั้นประตูบานนั้น มันคือ", "")]),
]
def n_of(s): return s["pic"][3] if "pic" in s else s["film"][2] - s["film"][1] + s["film"][3] + s["film"][4]
AT = []; t = 0
for s in SHOTS: AT.append(t); t += n_of(s)
TOTAL = t
def sec(i, f=0): return (AT[i] + f) / FPS
VO = json.load(open(G + "data/lines.json")); TL = json.load(open(G + "data/tale_lines.json"))
# sound: (file, when, gain, from, how long or None, fade out)
SOUND = [
 (G + "music/menu.mp3", 0, 0.34, 4.0, sec(0, 84), 0.25), (G + "music/air_the_long_stair.mp3", 0, 0.5, 0, sec(1), 0.1),
 (G + "music/hero_gambit.mp3", sec(1), 0.38, 24.0, sec(6, 50) - sec(1), 0.05),
 (G + "sfx/knock.mp3", sec(3), 0.9, 0, None, 0), (G + "sfx/clash.mp3", sec(4), 0.5, 0, None, 0), (G + "lines/%s.mp3" % VO["sw_orc_warrior"]["play_th"], sec(5, 2), 1.0, 0, None, 0),
 (G + "music/air_the_long_stair.mp3", sec(7), 0.9, 6, sec(9) - sec(7), 0.05), (G + "lines/%s.mp3" % TL["boss_general_stoneback_lit"]["th"][0], sec(8, 2), 1.25, 0, None, 0),
 (G + "sfx/knock.mp3", sec(10), 1.0, 0, None, 0), (G + "music/hero_iron_banner.mp3", sec(10, 6), 0.55, 62.0, None, 0)]

def captions():
    from playwright.sync_api import sync_playwright
    d = os.path.join(SRC, "cap"); os.makedirs(d, exist_ok=True); size = 82 if TALL else 74
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox", "--disable-background-networking"]); g = b.new_page(viewport=dict(width=W, height=H))
        def draw(name, body): g.set_content("""<style>@font-face{font-family:L;src:url(data:font/otf;base64,%s)}*{margin:0}body{width:%dpx;height:%dpx;font:700 %dpx/1.28 L;color:#fff;text-align:center;position:relative}
.c{position:absolute;left:40px;right:40px;%s;-webkit-text-stroke:14px #07080d;paint-order:stroke fill;text-wrap:balance}.k{display:inline-block;-webkit-text-stroke:0;background:#ffc24a;color:#1b1206;border-radius:14px;padding:0 24px;margin-right:22px;font-size:.78em}
.l{position:absolute;left:0;right:0;top:1584px;font-size:44px;color:#ffdf9c;line-height:1.35}.l small{display:block;font-size:32px;color:#d8d3c6}</style>%s""" % (F, W, H, size, "bottom:%dpx" % (H - 338) if TALL else "bottom:58px", body)); g.evaluate("document.fonts.ready"); g.screenshot(path=f"{d}/{name}.png", omit_background=True)
        import base64; F = base64.b64encode(open(G + "art/Loma-Bold.otf", "rb").read()).decode()
        for i, s in enumerate(SHOTS):
            for j, (a, z, t, k) in enumerate(s["cap"]): draw(f"{MODE}_{i}_{j}", '<div class=c>%s%s</div>' % ("<span class=k>%s</span>" % k if k else "", t))
        draw(MODE + "_link", '<div class=l>Stairbound · เล่นฟรีบนเว็บ<small>toeylove2012.github.io/stairbound</small></div>' if TALL else ""); b.close()
    return lambda n: Image.open(f"{d}/{MODE}_{n}.png").convert("RGBA")

def read(name, a, z): # frames a..z of a shot, already cut to the box
    cw = 1080 * BOX[2] // BOX[3]; cw -= cw % 2
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-i", f"{SRC}/{name}.avi", "-vf", f"trim=start_frame={a}:end_frame={z},setpts=PTS-STARTPTS,crop={min(cw, 1920)}:1080,scale={BOX[2]}:{BOX[3]}:flags=lanczos", "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE); n = BOX[2] * BOX[3] * 3
    while (b := p.stdout.read(n)) and len(b) == n: yield np.frombuffer(b, np.uint8).reshape(BOX[3], BOX[2], 3)

def frames(only=None):
    from PIL import ImageFilter, ImageEnhance
    cap = captions(); base = Image.new("RGB", (W, H), (8, 9, 14))
    if TALL:
        sky = Image.open(ART + "stage_the_long_stair.webp").convert("RGB"); k = H / sky.height; sky = sky.resize((int(sky.width * k), H)); x = (sky.width - W) // 2
        base = ImageEnhance.Brightness(sky.crop((x, 0, x + W, H)).filter(ImageFilter.GaussianBlur(26))).enhance(0.34); base.paste(cap("link"), (0, 0), cap("link"))
    f = 0
    for i, s in enumerate(SHOTS):
        ready = [(a, z, cap(f"{i}_{j}")) for j, (a, z, _, _) in enumerate(s["cap"])]
        if "pic" in s:
            im = Image.open(s["pic"][0]).convert("RGB"); _, p, q, n = s["pic"]
            def gen():
                for k in range(n):
                    if only is not None and AT[i] + k not in only: yield None; continue
                    u = k / max(1, n - 1); cx, cy, h = (p[c] + (q[c] - p[c]) * u for c in range(3)); w = h * BOX[2] / BOX[3]
                    if w > im.width: h *= im.width / w; w = im.width
                    x = min(max(cx - w / 2, 0), im.width - w); y = min(max(cy - h / 2, 0), im.height - h); yield np.asarray(im.resize((BOX[2], BOX[3]), Image.BICUBIC, box=(x, y, x + w, y + h)))
            g = gen()
        else:
            name, a, z, h0, h1 = s["film"]
            def gen():
                last = None
                for k, x in enumerate(read(name, a, z)):
                    for _ in range(1 + (h0 if k == 0 else 0)): yield x
                    last = x
                for _ in range(h1): yield last
            g = gen()
        for k, x in enumerate(g):
            if only is None or f in only:
                o = base.copy(); o.paste(Image.fromarray(x), (BOX[0], BOX[1]))
                for a, z, c in ready:
                    if a <= k < z: o.paste(c, (0, 0), c)
                yield f, o
            f += 1
    assert f == TOTAL, (f, TOTAL)

def sound(path):
    inp, fl = [], []; k = 0
    for i, s in enumerate(SHOTS):
        if "film" in s: n, a, z, h0, _ = s["film"]; inp += ["-i", f"{SRC}/{n}.avi"]; fl.append(f"[{k}:a]atrim={a/FPS}:{z/FPS},asetpts=PTS-STARTPTS,aresample=48000,aformat=channel_layouts=stereo,adelay={int((sec(i)+h0/FPS)*1000)}:all=1[a{k}]"); k += 1
    for f, at, g, fr, n, out in SOUND:
        inp += ["-i", f]; cut = f"atrim={fr}:{fr+n}" if n else f"atrim={fr}"; fade = f",afade=t=out:st={max(0,n-out)}:d={out}" if n and out else ""
        fl.append(f"[{k}:a]{cut},asetpts=PTS-STARTPTS,aresample=48000,aformat=channel_layouts=stereo,volume={g}{fade},adelay={int(at*1000)}:all=1[a{k}]"); k += 1
    mix = "".join(f"[a{j}]" for j in range(k)) + f"amix=inputs={k}:normalize=0:duration=longest,atrim=0:{TOTAL/FPS},volume=1.6,alimiter=limit=0.89:level=0[m]"
    subprocess.run(["ffmpeg", "-v", "error", "-y", *inp, "-filter_complex", ";".join(fl + [mix]), "-map", "[m]", path], check=True)

if "--still" in sys.argv:
    want = {int(x) for x in sys.argv[sys.argv.index("--still") + 1].split(",")}
    for f, o in frames(want): o.save(f"{SRC}/s/{MODE}_{f:04d}.jpg", quality=88)
elif "--sound" in sys.argv: # only the sound again, the pictures stay
    sound(OUT + ".wav"); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", OUT, "-i", OUT + ".wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", OUT + ".part.mp4"], check=True); os.replace(OUT + ".part.mp4", OUT); os.remove(OUT + ".wav")
else:
    print("frames", TOTAL, "seconds", TOTAL / FPS); wav = OUT + ".wav"; sound(wav); tmp = OUT + ".part.mp4"
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", wav, "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-crf", "19", "-preset", "veryfast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", tmp], stdin=subprocess.PIPE)
    for _, o in frames(): p.stdin.write(o.tobytes())
    p.stdin.close(); assert p.wait() == 0; os.replace(tmp, OUT); os.remove(wav)
