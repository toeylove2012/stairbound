"""The funny clip ("นี่คือเกมการ์ด ธรรมดาๆ"): python3 tools/promo/clip.py [--case = the 70 s film "คดีประตูหาย"] <dir with sea/lamps/door/wolf.avi> <out.mp4> [tall|wide] [--still frame,frame | --sound]
Shots come from test/clip.gd (--clip_shot=...), pictures and voices from the game. One list (SHOTS) says everything; times are frames, 30 a second."""
import subprocess, sys, os, json, numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../..")); G = ROOT + "/apps/godot-client/"; ART = ROOT + "/apps/web-client/public/assets/"
SRC, OUT, MODE = sys.argv[1], sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else "tall"); TALL = MODE == "tall"; TAG = MODE + ("_case" if "--case" in sys.argv else "_game" if "--game" in sys.argv else ""); FPS = 30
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
JUST = SHOTS
def hd(n): return ART + "ow/hd/%s.webp" % n
DOOR, LICH, NIGHT, BREAD, UGA, WISP = (hd(x) for x in ("vault_doorman", "thorn_lich", "blade_of_nightfall", "elder_sourdough", "warchief_ugarth", "candle_wisp"))
# "คดีประตูหาย": a detective film about a missing gate; everybody speaks his own lines of the game. `say` = [(at, voice, gain)], `hit` = [(at, sound, gain)], `hush` = no music in this shot
CASE = [
 dict(film=("sea", 66, 262, 10, 0), hush=1, cap=[(0, 40, "นี่คือเกมการ์ด ธรรมดาๆ", ""), (40, 72, "แค่วางการ์ดเบาๆ", ""), (168, 206, "เบามาก", "")]),
 dict(pic=(TUR, [960, 720, 1400], [930, 640, 1250], 62), hit=[(0, "sfx/bell_toll.mp3", .5)], cap=[(6, 62, "เกมนี้มีปัญหาเดียว ประตูเมืองหาย", "")]),
 dict(pic=(TUR, [800, 590, 820], [790, 590, 700], 76), say=[(4, "boss_general_stoneback_meet", 1.25)], cap=[(0, 76, "“ไม่ให้ใครผ่าน ฉันสัญญาไว้แล้ว”", "ผู้เสียหาย")]),
 dict(pic=(TUR, [960, 330, 640], [960, 320, 560], 50), hush=1, cap=[(6, 50, "แบกมาทั้งเมือง ลืมประตู", "")]),
 dict(pic=(DOOR, [960, 620, 1200], [960, 480, 900], 104), hit=[(0, "sfx/knock.mp3", .8)], say=[(16, "clk_vault_doorman/play_th", 1.15)], cap=[(0, 104, "“บัตรเชิญล่ะ ไม่มีเหรอ งั้นรอข้างนอก!”", "ผู้ต้องสงสัย 1")]),
 dict(pic=(DOOR, [960, 300, 420], [960, 300, 380], 40), hush=1, cap=[(4, 40, "มีประตูของตัวเองแล้ว ตัดออก", "")]),
 dict(pic=(BREAD, [960, 740, 1380], [960, 690, 1080], 116), hit=[(0, "sfx/knock.mp3", .8)], say=[(14, "chf_elder_sourdough/play_th", 1.15)], cap=[(0, 116, "“ข้าหมักมาหลายร้อยปี แล้วก็ยังฟูขึ้นได้อีก!”", "ผู้ต้องสงสัย 2")]),
 dict(pic=(BREAD, [960, 590, 520], [960, 590, 480], 44), hush=1, cap=[(8, 44, "ไม่ได้ถาม", "")]),
 dict(pic=(UGA, [960, 620, 1240], [960, 560, 980], 122), hit=[(0, "sfx/knock.mp3", .8)], say=[(12, "boss_warchief_ugarth_meet", 1.15)], cap=[(0, 66, "“ข้าพามาสามร้อยคน”", "ผู้ต้องสงสัย 3"), (66, 122, "“แล้วเจ้าล่ะ พามากี่คน”", "ผู้ต้องสงสัย 3")]),
 dict(film=("three", 100, 190, 0, 0), hush=1, cap=[(56, 90, "หนึ่ง", "")]),
 dict(pic=(WISP, [960, 760, 1300], [960, 800, 900], 74), cap=[(0, 74, "มียั่วยุ ศัตรูต้องตีตัวนี้ก่อน", "สาระ")]),
 dict(film=("lamps", 100, 272, 0, 0), cap=[(0, 62, "เลขบนโคม = มานาที่ต้องจ่าย", "แทรกสาระ"), (64, 114, "จ่ายไม่ไหว โคมดับ", "แทรกสาระ"), (120, 172, "เหมือนเราตอนสิ้นเดือน", "")]),
 dict(film=("wolf", 84, 200, 0, 0), cap=[(0, 40, "ในที่เกิดเหตุมีหมาป่า 1 ตัว", "พยาน"), (62, 116, "ปากไม่ว่าง", "")]),
 dict(pic=(LICH, [840, 560, 1060], [800, 420, 720], 108), say=[(6, "boss_thorn_lich_meet", 1.2)], cap=[(0, 52, "“ฉันไปถึงยอดมาแล้ว”", "พยาน"), (52, 108, "“ประตูไม่เปิดหรอก กลับไปเถอะ”", "พยาน")]),
 dict(pic=(NIGHT, [960, 700, 1300], [960, 480, 900], 120), say=[(6, "boss_blade_of_nightfall_lit", 1.2)], cap=[(0, 54, "“ครบทุกคนเลย งั้นเชิญ”", "พยานอีกคน"), (54, 120, "“ประตูไม่เคยล็อกอยู่แล้ว”", "พยานอีกคน")]),
 dict(pic=(NIGHT, [960, 330, 460], [960, 330, 420], 44), hush=1, cap=[(6, 44, "ตกลงกันก่อนไหม", "")]),
 dict(pic=(TUR, [800, 590, 760], [790, 590, 640], 118), say=[(4, "boss_general_stoneback_lit", 1.25)], cap=[(0, 54, "“เมืองนั้นไม่มีแล้วใช่ไหม”", "ผู้เสียหาย"), (54, 118, "“งั้นฉันวางประตูลงได้แล้วสินะ”", "ผู้เสียหาย")]),
 dict(pic=(TUR, [800, 560, 470], [800, 560, 440], 46), hush=1, cap=[(8, 46, "ลุงวางไว้ตรงไหนนะ", "")]),
 dict(pic=(ORC, [980, 260, 460], [980, 260, 400], 44), hush=1, cap=[]),
 dict(pic=(ORC, [960, 700, 1400], [900, 690, 1200], 62), hush=1, say=[(2, "sw_orc_warrior/play_th", 1.2)], cap=[(0, 62, "“เจอประตู ตอนนี้เป็นโล่”", "")]),
 dict(film=("knock", 92, 142, 0, 0), hush=1, cap=[(14, 50, "“ก๊อกๆ!”", "")]),
 dict(pic=(ORC, [560, 760, 1060], [560, 560, 420], 52), hush=1, hit=[(0, "sfx/knock.mp3", 1.0)], cap=[(0, 52, "งั้นประตูเมือง อยู่กับ", "สรุปคดี")]),
]
# the 69 s film of 2 Jan 2027, 22:40: only the running game, a narrator (tools/promo/voice), the music that knows who is losing. `cam` = [(frame, cx, cy, height)] in pixels of the film
GAME = [
 dict(film=("sea", 66, 268, 24, 0), say=[(3, "n1*1.1", 1.0), (67, "n2", 1.0), (193, "n3", 1.0)], cap=[(0, 64, "นี่คือเกมการ์ด ธรรมดาๆ", ""), (66, 100, "แค่วางการ์ดเบาๆ", ""), (190, 226, "เบามาก", "")]),
 dict(film=("lamps", 100, 276, 0, 0), cam=[(0, 960, 540, 1080), (176, 960, 680, 800)], say=[(2, "n4", 1.0), (116, "n5", 1.0)], cap=[(0, 60, "เลขบนโคม คือมานา", "สาระ"), (60, 114, "จ่ายไม่ไหว โคมดับ", "สาระ"), (130, 176, "เหมือนผมตอนสิ้นเดือน", "")]),
 dict(film=("orc", 70, 277, 0, 0), say=[(1, "n6", 1.0), (101, "n7", 1.0)], cap=[(0, 42, "ตัวนี้เจอประตู", ""), (44, 97, "“เจอประตู ตอนนี้เป็นโล่”", ""), (100, 140, "มีเหตุผลมาก", ""), (162, 207, "“ก๊อกๆ!”", "")]),
 dict(film=("lead", 102, 985, 0, 0), cam=[(0, 960, 330, 560), (58, 960, 350, 620), (70, 960, 690, 420), (124, 960, 690, 380), (136, 940, 540, 1080), (150, 730, 540, 1080), (250, 730, 540, 1080), (290, 960, 540, 1080), (360, 960, 560, 940), (372, 960, 540, 1080), (722, 960, 540, 1080), (742, 1434, 540, 1080), (836, 1434, 540, 1080), (850, 960, 540, 1080)],
  say=[(3, "boss_warchief_ugarth_meet", 1.3), (126, "n8", 1.15), (258, "n9", 1.15), (310, "n10", 1.35), (492, "n11", 1.25)],
  cap=[(0, 62, "“ข้าพามาสามร้อยคน”", ""), (62, 104, "“แล้วเจ้าล่ะ พามากี่คน”", ""), (106, 126, "หนึ่ง", ""), (130, 186, "ในเกมมีตัวเลขลับ ชื่อ lead()", "สาระ"), (186, 254, "มันรู้ตลอด ว่าใครกำลังแพ้", "สาระ"), (262, 306, "ตอนนี้คือผม", ""), (311, 366, "เพลงก็รู้นะ ฟังดีๆ", ""), (492, 540, "อ้าว พลิกเฉย", ""), (726, 782, "เทียนปิดเกม", "")]),
 dict(film=("wolf", 66, 215, 0, 0), say=[(1, "n12", 1.0), (88, "n13", 1.25)], cap=[(0, 60, "หมาป่าตัวนี้ ไม่กัดคนครับ", ""), (88, 128, "กัดแต่พระจันทร์", "")]),
 dict(film=("ronin", 150, 388, 0, 0), say=[(52, "n14a", 1.25), (160, "n14b", 1.0), (211, "n15", 1.05)], cap=[(50, 110, "ท่านี้ตัดจอขาดครึ่ง", ""), (160, 206, "จอคุณยังดีอยู่ใช่ไหมครับ", ""), (212, 238, "อ้อ ในเกมมีอยู่ตัวนึง", "")]),
 dict(film=("you", 2, 25, 0, 56), mute=1, cam=[(0, 486, 540, 1080), (16, 486, 540, 1080), (34, 1434, 540, 1080), (79, 1470, 500, 560)], cap=[(8, 79, "มันบอกว่าเคยเจอคุณแล้ว", "")]),
 dict(film=("mirror", 95, 199, 0, 0), say=[(1, "boss_doppelganger_meet", 1.3), (62, "n16", 1.15)], cap=[(0, 60, "“ช้าจัง ฉันรออยู่ตรงนี้ ตั้งแต่ครั้งที่แล้ว”", ""), (62, 104, "เดี๋ยวนะ คุณเคยเล่นแล้วเห", "")]),
]
if "--case" in sys.argv: SHOTS = CASE
if "--game" in sys.argv: SHOTS = GAME
def n_of(s): return s["pic"][3] if "pic" in s else s["film"][2] - s["film"][1] + s["film"][3] + s["film"][4]
AT = []; t = 0
for s in SHOTS: AT.append(t); t += n_of(s)
TOTAL = t
def sec(i, f=0): return (AT[i] + f) / FPS
VO = json.load(open(G + "data/lines.json")); TL = json.load(open(G + "data/tale_lines.json"))
# sound: (file, when, gain, from, how long or None, fade out)
SOUND = [] if SHOTS is not JUST else [
 (G + "music/menu.mp3", 0, 0.34, 4.0, sec(0, 84), 0.25), (G + "music/air_the_long_stair.mp3", 0, 0.5, 0, sec(1), 0.1),
 (G + "music/hero_gambit.mp3", sec(1), 0.38, 24.0, sec(6, 50) - sec(1), 0.05),
 (G + "sfx/knock.mp3", sec(3), 0.9, 0, None, 0), (G + "sfx/clash.mp3", sec(4), 0.5, 0, None, 0), (G + "lines/%s.mp3" % VO["sw_orc_warrior"]["play_th"], sec(5, 2), 1.0, 0, None, 0),
 (G + "music/air_the_long_stair.mp3", sec(7), 0.9, 6, sec(9) - sec(7), 0.05), (G + "lines/%s.mp3" % TL["boss_general_stoneback_lit"]["th"][0], sec(8, 2), 1.25, 0, None, 0),
 (G + "sfx/knock.mp3", sec(10), 1.0, 0, None, 0), (G + "music/hero_iron_banner.mp3", sec(10, 6), 0.55, 62.0, None, 0)]

if SHOTS is CASE:
    def voice(k): return G + "lines/%s.mp3" % (VO[k.split("/")[0]][k.split("/")[1]] if "/" in k else TL[k]["th"][0])
    SOUND = [(G + "music/menu.mp3", 0, 0.34, 4.0, sec(0, 84), 0.25), (G + "music/air_the_long_stair.mp3", 0, 0.5, 0, sec(1), 0.1), (G + "music/air_night_garden.mp3", sec(1), 0.35, 0, 29.0, 0.5), (G + "music/air_night_garden.mp3", sec(1) + 29, 0.35, 0, sec(18) - sec(1) - 29, 0.1)]
    pos = 24.0 # the music of the case goes on where the last joke stopped it
    i = 1
    while i < len(SHOTS):
        if SHOTS[i].get("hush"): i += 1; continue
        j = i
        while j < len(SHOTS) and not SHOTS[j].get("hush"): j += 1
        n = (AT[j] if j < len(SHOTS) else TOTAL) / FPS - sec(i); SOUND.append((G + "music/hero_gambit.mp3", sec(i), 0.30, pos, n, 0.04)); pos += n; i = j
    for i, s in enumerate(SHOTS):
        SOUND += [(voice(k), sec(i, a), g, 0, None, 0) for a, k, g in s.get("say", [])] + [(G + f, sec(i, a), g, 0, None, 0) for a, f, g in s.get("hit", [])]
    SOUND.append((G + "music/hero_iron_banner.mp3", sec(len(SHOTS) - 1, 6), 0.55, 62.0, None, 0))

if SHOTS is GAME:
    V = ROOT + "/tools/promo/voice/"
    SOUND = [(G + "music/menu.mp3", 0, 0.30, 4.0, sec(0, 92), 0.25), (G + "music/air_the_long_stair.mp3", 0, 0.45, 0, sec(1), 0.1), (G + "music/hero_gambit.mp3", sec(1), 0.32, 24.0, sec(2, 100) - sec(1), 0.05), (G + "music/hero_gambit.mp3", sec(2, 142), 0.32, 30.0, sec(3) - sec(2, 142), 0.05),
        (G + "music/hero_gambit.mp3", sec(4), 0.28, 36.0, sec(4, 62) - sec(4), 0.05), (G + "music/air_frost_lake.mp3", sec(6), 0.9, 3, None, 0)]
    for i, s in enumerate(SHOTS):
        for a, k, g in s.get("say", []): SOUND.append(((V + k.split("*")[0] + ".mp3") if k[0] == "n" and k[1].isdigit() else G + "lines/%s.mp3" % TL[k]["th"][0], sec(i, a), g, 0, None, 0))

def captions():
    from playwright.sync_api import sync_playwright
    d = os.path.join(SRC, "cap"); os.makedirs(d, exist_ok=True); size = (78 if SHOTS is not JUST else 82) if TALL else 74
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox", "--disable-background-networking"]); g = b.new_page(viewport=dict(width=W, height=H))
        def draw(name, body): g.set_content("""<style>@font-face{font-family:L;src:url(data:font/otf;base64,%s)}*{margin:0}body{width:%dpx;height:%dpx;font:700 %dpx/1.28 L;color:#fff;text-align:center;position:relative}
.c{position:absolute;left:40px;right:40px;%s;-webkit-text-stroke:14px #07080d;paint-order:stroke fill;text-wrap:balance}.w{white-space:nowrap}.k{display:inline-block;white-space:nowrap;-webkit-text-stroke:0;background:#ffc24a;color:#1b1206;border-radius:14px;padding:0 24px;margin-right:22px;font-size:.78em}
.l{position:absolute;left:0;right:0;top:1584px;font-size:44px;color:#ffdf9c;line-height:1.35}.l small{display:block;font-size:32px;color:#d8d3c6}</style>%s""" % (F, W, H, size, "bottom:%dpx" % (H - 338) if TALL else "bottom:58px", body)); g.evaluate("document.fonts.ready"); g.screenshot(path=f"{d}/{name}.png", omit_background=True)
        import base64; F = base64.b64encode(open(G + "art/Loma-Bold.otf", "rb").read()).decode()
        for i, s in enumerate(SHOTS):
            for j, (a, z, t, k) in enumerate(s["cap"]): draw(f"{TAG}_{i}_{j}", '<div class=c>%s%s</div>' % ("<span class=k>%s</span>%s" % (k, "<br>" if TALL and SHOTS is not JUST else "") if k else "", " ".join("<span class=w>%s</span>" % w for w in t.split(" "))))
        draw(TAG + "_link", '<div class=l>Stairbound · เล่นฟรีบนเว็บ<small>toeylove2012.github.io/stairbound</small></div>' if TALL else ""); b.close()
    return lambda n: Image.open(f"{d}/{TAG}_{n}.png").convert("RGBA")

def cut(x, cam, k): # one frame of a film, seen by the camera
    q = [c for c in cam if c[0] <= k][-1]; r = next((c for c in cam if c[0] > k), q); u = 0.0 if r is q else (k - q[0]) / (r[0] - q[0]); u = u * u * (3 - 2 * u); cx, cy, h = (q[j] + (r[j] - q[j]) * u for j in (1, 2, 3))
    w = h * BOX[2] / BOX[3]; x0 = min(max(cx - w / 2, 0), 1920 - w); y0 = min(max(cy - h / 2, 0), 1080 - h); return np.asarray(Image.fromarray(x).resize((BOX[2], BOX[3]), Image.BICUBIC, box=(x0, y0, x0 + w, y0 + h)))
def whole(name, a, z):
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-i", f"{SRC}/{name}.avi", "-vf", f"trim=start_frame={a}:end_frame={z},setpts=PTS-STARTPTS", "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE); n = 1920 * 1080 * 3
    while (b := p.stdout.read(n)) and len(b) == n: yield np.frombuffer(b, np.uint8).reshape(1080, 1920, 3)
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
            cam = s.get("cam"); i0 = AT[i]
            def gen(name=name, a=a, z=z, cam=cam, i0=i0):
                last = None; j = 0
                def out(x):
                    nonlocal j; j += 1
                    if cam is None: return x
                    return cut(x, cam, j - 1) if only is None or i0 + j - 1 in only else x
                for k, x in enumerate((whole if cam else read)(name, a, z)):
                    for _ in range(1 + (h0 if k == 0 else 0)): yield out(x)
                    last = x
                for _ in range(h1): yield out(last)
            g = gen()
        for k, x in enumerate(g):
            if only is None or f in only:
                o = base.copy(); o.paste(Image.fromarray(x), (BOX[0], BOX[1]))
                for a, z, c in ready:
                    if a <= k < z: o.paste(c, (0, 0), c)
                yield f, o
            f += 1
    assert f == TOTAL, (f, TOTAL)

R = 48000
def heard(f): return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-vn", "-ar", str(R), "-ac", "2", "-f", "f32le", "-"], stdout=subprocess.PIPE, check=True).stdout, np.float32).reshape(-1, 2)
def sound(path): # laid sample by sample: amix of ffmpeg lost parts of a second
    out = np.zeros((int(TOTAL / FPS * R), 2), np.float32)
    def lay(x, at, g, fade=0.0):
        x = x * g; n = int(0.004 * R)
        if len(x) > 2 * n: x[:n] *= np.linspace(0, 1, n)[:, None]; m = max(n, int(fade * R)); x[-m:] *= np.linspace(1, 0, m)[:, None]
        a = int(at * R); x = x[:max(0, len(out) - a)]; out[a:a + len(x)] += x
    for i, s in enumerate(SHOTS):
        if "film" in s and not s.get("mute"): n, a, z, h0, _ = s["film"]; x = heard(f"{SRC}/{n}.avi")[int(a / FPS * R):int(z / FPS * R)]; lay(x, sec(i) + h0 / FPS, 1.0)
    for f, at, g, fr, n, fade in SOUND: x = heard(f)[int(fr * R):int((fr + n) * R) if n else None]; lay(x, at, g, fade)
    raw = path + ".f32"; out.tofile(raw)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "2", "-i", raw, "-af", "volume=1.6,alimiter=limit=0.89:level=0", path], check=True); os.remove(raw)

if "--still" in sys.argv:
    want = {int(x) for x in sys.argv[sys.argv.index("--still") + 1].split(",")}
    for f, o in frames(want): o.save(f"{SRC}/s/{TAG}_{f:04d}.jpg", quality=88)
elif "--sound" in sys.argv: # only the sound again, the pictures stay
    sound(OUT + ".wav"); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", OUT, "-i", OUT + ".wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", OUT + ".part.mp4"], check=True); os.replace(OUT + ".part.mp4", OUT); os.remove(OUT + ".wav")
else:
    print("frames", TOTAL, "seconds", TOTAL / FPS); wav = OUT + ".wav"; sound(wav); tmp = OUT + ".part.mp4"
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", wav, "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-crf", "21", "-preset", "veryfast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", tmp], stdin=subprocess.PIPE)
    for _, o in frames(): p.stdin.write(o.tobytes())
    p.stdin.close(); assert p.wait() == 0; os.replace(tmp, OUT); os.remove(wav)
