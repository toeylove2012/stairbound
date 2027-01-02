class_name Vfx
extends Node2D
# What a card looks like when it strikes, is cast or arrives. data/card_fx.json gives every card its own line: a shape, what it is made of, what flies off.
# Here the shapes are built (one mesh per effect); shaders/matter.gdshader makes them fire, ice, steel, shadow ... The measure for all of them is the Nameless Ronin (the owner, 29 Dec):
# light with a white core, the table goes dark round it, black that is black, lines that stay as a thread. A paint with "~" in front is flat paint and an ink line, for the few whose picture is of paper or cloth.
#   "<mark> <paint> <chip> [>thing]"          how a minion or a weapon strikes; >thing: it stays where it is and shoots
#   "<way> <mark> <paint> <chip> [thing]"     damage of a spell, an Arrival, a Hero Power. way: dart arc fall beam sweep pop
#   "@<whom> <thing> <paint>"                 no damage: a sign over whom (target self me mine foe foes deck)
# How hard it looks follows the damage alone (weight): 1-2 a scratch, 3-4 a blow, 5-6 it cracks the ground, 7+ the picture stops.
const WAYS := ["dart", "arc", "fall", "beam", "sweep", "pop"]
const REACH := [58.0, 69.0, 78.0, 85.0]; const SLIM := {"spears": 0.80, "smash": 0.88, "charge": 0.92, "fist": 0.80, "ray": 0.76, "bite": 0.84, "spin": 0.88, "spikes": 0.86, "dive": 0.86, "ghost": 0.95, "cross": 0.88, "dice": 0.95, "flurry": 0.88, "vine": 0.92, "gas": 0.97, "clock": 0.96, "splash": 0.92, "void": 0.84, "ice": 0.88, "bolt": 0.95, "bounce": 0.92, "seal": 0.88, "pillar": 0.95, "sound": 0.90, "thrust": 0.90, "moon": 0.92, "gust": 0.95} # how far a shape may go: it stays off the neighbours
const PAINT := { # ink, deep, middle, light, white
	"steel": "10131c 4a566b 9aa9bd dfe8f2 ffffff", "iron": "0d0c0f 3a3438 7a6f6a c9b9a4 fff3dc", "earth": "1a0f08 5a3a1e 9c6b38 d9a866 fff0cc", "rust": "1c0a04 733014 c25f28 f0a468 fff0dc",
	"fire": "2a0602 b3200a ff6a13 ffc23a fff6d0", "hell": "1d0208 7c0b1d e0282a ff8a4a ffe6c0", "blood": "1c0206 7a0713 d0162a ff5a5a ffe0dc", "ruby": "25020c 93072c ea1f4d ff8aa0 fff0f0", "rose": "2a0818 9a2a5e ef6aa0 ffc1d8 ffffff",
	"water": "04122c 10468f 1f8fd6 8fe6f6 ffffff", "ice": "08203c 2b6fae 6cc6ee c8f3ff ffffff", "glass": "06162e 2352c4 4d8bff a9d2ff ffffff", "spirit": "041f22 12686a 45c4b4 b6fbe6 ffffff", "moon": "0a1024 3d4c86 8ea4dc dfe8ff ffffff",
	"leaf": "06180a 1e5c28 4ea83c b3e06a f8ffd8", "wind": "06231e 14705c 3fbf95 adf3cf ffffff", "jade": "02201a 0b7a55 27d08c a8ffd6 ffffff", "poison": "0a1602 2f6308 74c41a ccf45a fbffd8",
	"storm": "0d0a35 3a2fb0 5f8cff b5dcff ffffff", "volt": "2a1a02 b07a08 ffd023 fff08a ffffff", "holy": "3a2406 b8801c ffcf4f fff0a8 ffffff", "gold": "2a1603 96600c f0a91e ffe070 fffce0", "clock": "1d1004 7a4f16 c9943a f3d58a fffbe6", "cream": "2a1a0c a0703c e8c48a fff0cf ffffff", "bone": "17120c 6b5a42 bfae8a efe4c6 ffffff",
	"shadow": "0c0418 3b1670 7a35c8 c490ff f6e8ff", "arcane": "14032c 5a1ea8 b04bf0 f0a8ff ffffff", "night": "05060f 1b2244 3e4f8c 93a8e0 f0f4ff", "ink": "000000 0a0a0a 26262a d8d8dc ffffff"}
const MATTER := {"steel": 1, "iron": 1, "clock": 1, "gold": 0, "holy": 0, "moon": 0, "volt": 0, "blood": 0, "ruby": 0, "rose": 0, "jade": 0, "hell": 2, "fire": 2, "rust": 2, "ice": 3, "glass": 3, "water": 4, "spirit": 4, "shadow": 5, "night": 5, "ink": 5, "poison": 6, "earth": 7, "cream": 7, "bone": 7, "leaf": 8, "wind": 8, "storm": 9, "arcane": 9}
const SOUND := {"fire": "fire", "hell": "fire", "rust": "fire", "water": "water", "ice": "water", "spirit": "water", "glass": "water", "leaf": "wind", "wind": "wind", "jade": "wind", "storm": "wind", "volt": "wind", "holy": "holy", "gold": "holy", "moon": "holy", "shadow": "shadow", "arcane": "shadow", "night": "shadow", "poison": "shadow", "blood": "shadow", "clock": "clock"}
# things, drawn round 0,0 about 10 wide, looking up; "<paint 0-4>:points", o = circle, s = star, g = cog
const THING := {
	"leaf": "2:0,-10 5,-5 5,2 0,9 -5,2 -5,-5;0:-.5,-7 .5,-7 .5,10 -.5,10", "petal": "2:0,-8 5,-3 3,5 0,8 -3,5 -5,-3;3:0,-6 2,-2 0,3 -2,-2", "feather": "3:0,-10 4,-5 3,4 0,8 -4,3 -4,-4;0:-.4,-8 .4,-8 .5,11 -.5,11",
	"gear": "2:g 8 10 7.4;1:o 0,0 4.6;0:o 0,0 2.4", "coin": "2:o 0,0 9;3:o 0,0 6.6;1:0,-5 3.5,0 0,5 -3.5,0", "note": "2:o -4,6 3.6;2:-1.8,6 -1.8,-9 .4,-9 .4,6;2:.4,-9 7,-4 7,1 .4,-4", "bone": "3:o -7,-2 2.8;3:o -7,2 2.8;3:o 7,-2 2.8;3:o 7,2 2.8;3:-7,-1.8 7,-1.8 7,1.8 -7,1.8",
	"skull": "3:o 0,-2 8;3:-4,4 4,4 4,9 -4,9;0:o -3,-2 2.3;0:o 3,-2 2.3;0:0,1 1.4,4 -1.4,4", "star": "2:s 5 10 4.4;4:s 5 5 2.4", "spark": "4:s 4 10 2.2", "shard": "2:0,-10 4,-2 1,9 -4,1;4:0,-8 1.5,-2 -1,2 -2,0", "snow": "3:s 6 10 2.6;4:o 0,0 2.4",
	"ember": "2:0,-10 4,-3 6,3 3,8 -3,8 -6,3 -3,0 -3,-5;4:0,-3 3,3 1,7 -2,7 -3,3", "drop": "2:0,-10 5,1 4,6 0,9 -4,6 -5,1;4:-2,1 -1,1 -1,5 -3,4", "rock": "2:-8,2 -5,-7 3,-8 8,-1 6,7 -4,8;3:-5,-6 3,-7 1,-1 -5,1", "page": "3:-7,-9 5,-9 7,-6 7,9 -7,9;0:-4,-5 4,-5 4,-4 -4,-4;0:-4,-1 4,-1 4,0 -4,0;0:-4,3 2,3 2,4 -4,4",
	"heart": "2:0,9 -9,-1 -8,-7 -4,-9 0,-5 4,-9 8,-7 9,-1;4:-6,-6 -3,-7 -5,-2", "eye": "3:-10,0 -4,-6 4,-6 10,0 4,6 -4,6;1:o 0,0 4.4;0:o 0,0 2.2", "scale": "2:0,-8 7,-4 5,5 0,9 -5,5 -7,-4;3:0,-6 3,-3 0,3 -3,-3", "crown": "2:-9,6 -10,-5 -4,0 0,-8 4,0 10,-5 9,6;4:o 0,-8 1.8;1:-9,4 9,4 9,7 -9,7",
	"hourglass": "3:-6,-9 6,-9 1,0 6,9 -6,9 -1,0;1:-7,-10 7,-10 7,-7.6 -7,-7.6;1:-7,7.6 7,7.6 7,10 -7,10;2:-3,7 3,7 0,3", "hand": "2:0,-12 2.5,-5 1,0 1,6 -1,6 -1,0 -2.5,-5;2:o 0,7 3;0:o 0,7 1.3", "shuriken": "3:s 4 11 3.4;0:o 0,0 1.8", "knife": "3:0,-12 2.6,-5 2.2,3 -2.2,3 -2.2,-6;4:0,-11 .8,-5 -1,2 -1.8,-5;1:-4,3 4,3 4,4.6 -4,4.6;1:-1.3,4.6 1.3,4.6 1.3,11 -1.3,11",
	"arrow": "3:0,-13 3.4,-6 1,-7 1,8 -1,8 -1,-7 -3.4,-6;2:1,5 4,8 4,12 0,9 -4,12 -4,8 -1,5", "spear": "1:-.9,-5 .9,-5 .9,14 -.9,14;4:0,-16 3,-7 0,-4 -3,-7", "bullet": "2:0,-8 3,-3 3,6 -3,6 -3,-3;4:0,-6 1,-2 -1,4 -2,-2", "flask": "3:-2,-10 2,-10 2,-4 7,5 5,9 -5,9 -7,5 -2,-4;2:-4.4,2 4.4,2 6,6 4,8 -4,8 -6,6;4:o -1,5 1.2",
	"hammer": "1:-1.4,-2 1.4,-2 1.4,12 -1.4,12;3:-9,-10 9,-10 9,-2 -9,-2;4:-8,-9 8,-9 8,-7 -8,-7", "book": "1:-11,-6 0,-4 11,-6 11,7 0,9 -11,7;3:-9,-7 0,-4 0,7 -9,5;4:9,-7 0,-4 0,7 9,5", "dough": "3:-9,3 -7,-4 -2,-6 0,-10 2,-6 7,-4 9,3 6,8 -6,8;0:o -3,1 1.2;0:o 3,1 1.2", "chili": "1:-6,-6 -9,-9 -7,-10 -3,-7;2:-6,-6 -1,-7 4,-2 6,5 8,9 2,7 -4,1",
	"paw": "2:o 0,3 5.4;2:o -6,-3 2.5;2:o -2,-7 2.5;2:o 3,-7 2.5;2:o 7,-3 2.5", "bat": "1:0,-3 4,-7 11,-5 8,-1 9,4 4,1 0,6 -4,1 -9,4 -8,-1 -11,-5 -4,-7;4:o -1.5,-2 .8;4:o 1.5,-2 .8", "moth": "2:0,-3 6,-10 11,-6 8,1 6,8 0,3 -6,8 -8,1 -11,-6 -6,-10;4:o -6,-4 2;4:o 6,-4 2;1:-1,-5 1,-5 1,6 -1,6", "card": "1:-7,-10 7,-10 7,10 -7,10;3:-5.6,-8.6 5.6,-8.6 5.6,8.6 -5.6,8.6;2:0,-5 4,0 0,5 -4,0",
	"bubble": "2:o 0,0 8;3:o -.6,-.6 6;4:o -3,-3 1.8", "moon": "3:3,-10 -4,-8 -8,0 -4,8 3,10 -1,4 -2,0 -1,-4", "sun": "2:s 12 11 7;4:o 0,0 5.4", "candle": "3:-3,-2 3,-2 3,10 -3,10;2:0,-12 3,-6 0,-3 -3,-6;4:0,-9 1.2,-6 0,-4 -1.2,-6", "bell": "1:o 0,8 2.2;2:0,-10 4,-7 6,3 9,6 -9,6 -6,3 -4,-7;4:-2,-6 0,-7 -1,3 -4,3", "mushroom": "3:-3,0 3,0 4,9 -4,9;2:-10,0 -7,-7 0,-10 7,-7 10,0;4:o -4,-4 1.6;4:o 3,-5 1.8",
	"horn": "3:-8,8 -4,8 2,2 5,-9 -2,-3 -8,3", "fang": "4:-4,-9 4,-9 1,9", "fan": "2:0,9 -11,-3 -7,-8 0,-10 7,-8 11,-3;3:0,6 -6,-5 0,-7 6,-5", "shield": "2:-8,-8 0,-10 8,-8 7,3 0,10 -7,3;3:-5,-6 0,-7 0,6 -4,2", "sword": "3:0,-14 2.2,-10 2.2,4 -2.2,4 -2.2,-10;4:0,-13 .4,-9 .4,3 -1.2,3 -1.2,-9;1:-6,4 6,4 6,6 -6,6;1:-1.2,6 1.2,6 1.2,12 -1.2,12",
	"axe": "1:-1.2,-12 1.2,-12 1.2,12 -1.2,12;3:0,-10 9,-12 10,-1 0,-4", "lantern": "1:-5,-7 5,-7 5,-5 -5,-5;3:-4,-5 4,-5 5,6 -5,6;2:0,-3 3,3 0,6 -3,3;1:-6,6 6,6 6,9 -6,9", "bolt": "3:2,-12 -6,1 -1,1 -3,12 6,-3 1,-3 5,-12", "fist": "3:-7,-6 6,-7 8,-2 7,5 -6,6 -8,0;0:-3,-6 -2.4,-6 -2.4,0 -3,0;0:0,-6 .6,-6 .6,0 0,0;0:3,-6 3.6,-6 3.6,0 3,0", "dice": "2:-7,-7 7,-7 7,7 -7,7;4:-5,-5 2,-5 2,-3 -5,-3",
	"lemon": "2:o 0,0 8;4:o 0,0 6;2:-.5,-6 .5,-6 .5,6 -.5,6;2:-6,-.5 6,-.5 6,.5 -6,.5", "drum": "2:-9,-4 9,-4 8,7 -8,7;4:-9,-6 0,-9 9,-6 9,-4 0,-1 -9,-4", "trumpet": "2:-10,-1 2,-2 9,-8 9,8 2,2 -10,1;3:9,-8 11,-8 11,8 9,8", "sheep": "1:-4,6 -2,6 -2,10 -4,10;1:3,6 5,6 5,10 3,10;4:o -4,-1 5;4:o 3,-2 5.4;4:o 0,2 5;1:o -8,-2 3", "boot": "2:-5,-10 3,-10 3,1 10,4 10,8 -5,8;1:-5,6 10,6 10,8 -5,8", "cup": "3:6,-2 10,0 6,4;3:-7,-4 6,-4 5,6 -5,6;2:-6,-3 5,-3 4,0 -5,0",
	"umbrella": "1:-.8,0 .8,0 .8,10 -.8,10;2:-11,1 -7,-7 0,-11 7,-7 11,1 5,-1 0,1 -5,-1;4:o 0,-5 1.8", "egg": "3:0,-10 5,-4 7,3 4,8 -4,8 -7,3 -5,-4;0:-7,0 -3,-2 0,1 3,-2 7,0 3,-.6 0,2.4 -3,-.6", "scarab": "1:o 0,-6 4;2:o 0,2 7;0:-.5,-4 .5,-4 .5,9 -.5,9;4:-4,-1 -2,-2 -3,4 -5,3", "wheel": "1:o 0,0 10;3:o 0,0 7.6;1:-1,-8 1,-8 1,8 -1,8;1:-8,-1 8,-1 8,1 -8,1;2:o 0,0 3", "ball": "1:o 0,0 10;2:o 0,-1 8;3:o -1,-2.4 5.6;4:o -1.6,-3.4 3",
	"sprite": "3:0,-10 3,-3 11,1 3,3 2,9 0,6 -2,9 -3,3 -11,1 -3,-3;4:0,-7 1,-2 0,3 -1,-2", "hex": "2:0,-9 8,-4.5 8,4.5 0,9 -8,4.5 -8,-4.5;3:0,-6 5,-3 5,3 0,6 -5,3 -5,-3", "ham": "3:-1,5 1,5 1,10 3,12 -3,12 -1,10;2:0,-9 7,-6 8,1 3,6 -3,6 -6,0 -5,-6;4:-3,-6 1,-7 -2,0", "pan": "1:-1.2,5 1.2,5 1.2,13 -1.2,13;1:o 0,-3 8;2:o 0,-3 6;3:o -1,-4 3", "mirror": "2:0,-11 6,-7 8,0 6,7 0,11 -6,7 -8,0 -6,-7;3:0,-9 4,-6 6,0 4,6 0,9 -4,6 -6,0 -4,-6;4:-3,-4 0,-6 -2,2 -4,2",
	"prism": "3:0,-10 10,8 -10,8;4:0,-7 2,6 -6,6", "gun": "1:-9,-5 9,-5 9,-1 -2,0 -4,8 -9,8 -7,0 -9,-1;3:-8,-4 8,-4 8,-3 -8,-3", "mine": "1:s 8 11 7;1:o 0,0 7;2:o 0,0 3.6;4:o -1,-1 1.4", "snap": "3:-2.2,4 2.2,4 2.2,-3 0,-1 -2.2,-5;3:3,-6 7,-9 5,-13 1,-9;1:-6,4 6,4 6,6 -6,6;1:-1.2,6 1.2,6 1.2,12 -1.2,12", "shade": "1:0,-10 6,-5 8,9 3,7 0,10 -3,7 -8,9 -6,-5;4:o -2,-3 1.2;4:o 2,-3 1.2",
	"nail": "3:0,-12 1.4,8 -1.4,8;2:-3,8 3,8 3,10 -3,10", "link": "2:0,-10 5,-6 5,0 0,4 -5,0 -5,-6;0:0,-7 2.6,-5 2.6,-1 0,1 -2.6,-1 -2.6,-5;3:0,-1 4,3 4,8 0,11 -4,8 -4,3;0:0,2 1.8,4 1.8,7 0,8 -1.8,7 -1.8,4", "spiral": "2:0,-10 7,-7 10,0 7,7 0,10 -7,7 -9,1 -6,-4 -1,-5 3,-2 3,2 0,4 0,1 -1,-2 -4,-1 -5,2 -3,5 0,7 4,5 6,0 4,-5 0,-7 -5,-7"}
const TURNS := ["shuriken", "coin", "knife", "flask", "gear", "hammer", "axe", "card", "page", "leaf", "petal", "chili", "star", "rock", "shard", "wheel", "snow", "mushroom", "dice", "pan", "hex", "shade", "bubble", "paw", "candle", "sun"] # they tumble as they fly, the others point ahead

# ---------- the list ----------
static var book := {}; static var lines := {}; static var meshes := {}; static var paints := {}
static func of(id: String) -> Dictionary: # {hit, shot, cast, sign}; each may be missing
	if lines.is_empty(): lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/card_fx.json"))
	if book.has(id): return book[id]
	var o := {}; var l: String = lines.get(id, lines.get(id.trim_suffix("_forged"), ""))
	for s in l.split(" | ", false):
		var w := s.split(" ", false)
		if w[0].begins_with("@"): o["sign"] = {"whom": w[0].substr(1), "thing": w[1], "paint": w[2]}
		elif w[0] in WAYS: o["cast"] = {"way": w[0], "mark": w[1], "paint": w[2], "chip": w[3], "thing": w[4] if w.size() > 4 else ""}
		else: o["hit"] = {"mark": w[0], "paint": w[1], "chip": w[2]}; (o.set("shot", w[3].substr(1)) if w.size() > 3 else null)
	book[id] = o; return o
static func paint(n: String) -> Array:
	n = n.trim_prefix("~")
	if not paints.has(n): paints[n] = Array(PAINT.get(n, PAINT.steel).split(" ")).map(func(c): return Color(c))
	return paints[n]
static func plain(d: Dictionary) -> Dictionary: # a card without a line (none today): what its element says
	return {"way": "dart", "mark": "shot", "paint": {"fire": "fire", "water": "water", "wind": "wind", "wood": "leaf", "earth": "earth", "lightning": "volt", "holy": "holy", "shadow": "shadow"}.get(d.get("elem", ""), "cream"), "chip": "spark", "thing": "ball"}
static func weight(dmg: int) -> int: return 0 if dmg <= 2 else 1 if dmg <= 4 else 2 if dmg <= 6 else 3
static func mesh(n: String) -> Dictionary: # points, paints and corners of a thing, once
	if meshes.has(n): return meshes[n]
	var P := PackedVector2Array(); var C := PackedInt32Array(); var I := PackedInt32Array(); var O := []
	var put := func(poly: PackedVector2Array, c: int) -> void:
		var t := Geometry2D.triangulate_polygon(poly); var b := P.size(); P.append_array(poly)
		for i in poly.size(): C.append(c)
		for i in t: I.append(b + i)
		var z := poly.size(); var turn := -1.0 if Geometry2D.is_polygon_clockwise(poly) else 1.0; var e := P.size()
		for i in z: var u := (poly[(i + 1) % z] - poly[i]).normalized(); var v := (poly[i] - poly[(i + z - 1) % z]).normalized(); var o := (u.orthogonal() + v.orthogonal()).normalized() * turn; P.append(poly[i] + o * 0.55); C.append(c + 10) # +10: clear, the soft edge
		for i in z: var j := (i + 1) % z; I.append_array([b + i, e + i, b + j, b + j, e + i, e + j])
	var parts := []
	for s in THING.get(n, THING.spark).split(";"):
		var c := int(s.left(1)); var w := Array(s.substr(2).split(" ", false)); var poly := PackedVector2Array()
		match w[0]:
			"o":
				var q: PackedStringArray = w[1].split(","); var r := float(w[2])
				for i in 14: poly.append(Vector2(float(q[0]), float(q[1])) + Vector2.from_angle(i * TAU / 14.0) * r)
			"s", "g":
				var k := int(w[1])
				if w[0] == "s":
					for i in k * 2: poly.append(Vector2.from_angle(i * PI / k - PI * 0.5) * float(w[2] if i % 2 == 0 else w[3]))
				else:
					for i in k * 4: poly.append(Vector2.from_angle(i * TAU / (k * 4.0)) * float(w[2] if i % 4 < 2 else w[3]))
			_:
				for p in w: var q: PackedStringArray = p.split(","); poly.append(Vector2(float(q[0]), float(q[1])))
		parts.append([poly, c])
	for x in parts: # first the ink under all of it, then the paint
		if x[1] != 0:
			for o in Geometry2D.offset_polygon(x[0], 1.5, Geometry2D.JOIN_ROUND): put.call(o, 0)
	O.resize(P.size()); O.fill(true)
	for x in parts: put.call(x[0], x[1])
	while O.size() < P.size(): O.append(false)
	meshes[n] = {"p": P, "c": C, "i": I, "o": O}; return meshes[n]

# ---------- the brush ----------
class Lay:
	var P := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	var U := PackedVector2Array()
	func rib(a: PackedVector2Array, b: PackedVector2Array, ca: Color, cb: Color) -> void:
		var s := P.size(); var n := a.size()
		for i in n: P.append(a[i]); P.append(b[i]); C.append(ca); C.append(cb)
		for i in n - 1: var k := s + i * 2; I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
const GLOW := 24.0; var matter := -1; var alpha := 1.0; var solid: Node2D; var mat_: ShaderMaterial
var lay := []; var col := []; var t := 0.0; var long := 0.4; var job := Callable(); var reach := 0.0; var pen := 2.4; var rough := 0; var step_ := -1
func _line(L: Lay, P: PackedVector2Array, N: PackedVector2Array, W: PackedFloat32Array, k: float, off: float, more: float, c: Color, soft := false) -> void:
	var a := PackedVector2Array(); var b := PackedVector2Array()
	for i in P.size(): var w := W[i] * k + more * minf(1.0, W[i] * 0.6); var o := N[i] * W[i] * off; a.append(P[i] + o + N[i] * w); b.append(P[i] + o - N[i] * w)
	L.rib(a, b, c, c)
	if soft or k > 0.3: # it runs out in one pixel instead of a stair
		var a2 := PackedVector2Array(); var b2 := PackedVector2Array(); var z := Color(c, 0.0)
		for i in P.size(): a2.append(a[i] + N[i] * 1.3); b2.append(b[i] - N[i] * 1.3)
		L.rib(a, a2, c, z); L.rib(b, b2, c, z)
func stroke(P: PackedVector2Array, W: PackedFloat32Array, hot := 1.0, closed := false) -> void: # one stroke of the brush: ink, three paints, white
	var n := P.size(); var N := PackedVector2Array()
	for i in n: var d := P[mini(i + 1, n - 1)] - P[maxi(i - 1, 0)]; N.append(Vector2(-d.y, d.x).normalized()); reach = maxf(reach, absf(P[i].x) + W[i])
	if closed: N[0] = (N[0] + N[n - 1]).normalized(); N[n - 1] = N[0]
	if matter >= 0:
		var L: Lay = lay[0]; var s := L.P.size(); var id := float(L.C.size() % 61); var fresh := clampf(1.0 - t / 0.07, 0.0, 1.0)
		for i in n:
			var w := maxf(0.6, W[i]); var h := (w + GLOW) / w; var u := id + 0.002 + 0.996 * i / (n - 1.0); var c := Color(w / 128.0, fresh, 0.0, minf(1.0, W[i] / 2.2) * alpha * (0.0 if i == 0 and not closed else 1.0)); var o := N[i] * (w + GLOW)
			L.P.append_array([P[i] + o, P[i], P[i] - o]); L.U.append_array([Vector2(u, h), Vector2(u, 0.0), Vector2(u, -h)]); L.C.append_array([c, c, c])
		for i in n - 1: var k := s + i * 3; L.I.append_array([k, k + 1, k + 3, k + 1, k + 4, k + 3, k + 1, k + 2, k + 4, k + 2, k + 5, k + 4])
		return
	_line(lay[0], P, N, W, 1.0, 0.0, pen, col[0], true); _line(lay[1], P, N, W, 1.0, 0.0, 0.0, col[1]); _line(lay[2], P, N, W, 0.74, -0.24, 0.0, col[2]); _line(lay[3], P, N, W, 0.44, -0.40, 0.0, col[3])
	if hot > 0.0: _line(lay[4], P, N, W, 0.24 * hot, -0.34, 0.0, col[4])
func fan(c: Vector2, R: PackedVector2Array, k := 1, hot := true) -> void: # a filled shape round its middle
	if matter >= 0:
		var L: Lay = lay[0]; var s := L.P.size(); var id := float(L.C.size() % 61); var fresh := clampf(1.0 - t / 0.07, 0.0, 1.0); var n := R.size(); var most := 1.0
		for x in R: most = maxf(most, x.length())
		var a := Color(most / 128.0, fresh, 1.0, minf(1.0, most / 6.0) * alpha); L.P.append(c); L.U.append(Vector2(id + 0.5, 0.0)); L.C.append(a)
		for i in n: var l := maxf(1.0, R[i].length()); L.P.append(c + R[i]); L.U.append(Vector2(id + 0.01 + 0.98 * absf(2.0 * i / n - 1.0), 1.0)); L.C.append(Color(l / 128.0, fresh, 1.0, a.a)); reach = maxf(reach, absf(c.x + R[i].x))
		for i in n: var l := maxf(1.0, R[i].length()); L.P.append(c + R[i] * (l + GLOW) / l); L.U.append(Vector2(id + 0.01 + 0.98 * absf(2.0 * i / n - 1.0), (l + GLOW) / l)); L.C.append(Color(l / 128.0, fresh, 1.0, a.a))
		for i in n: var j := (i + 1) % n; L.I.append_array([s, s + 1 + i, s + 1 + j, s + 1 + i, s + 1 + n + i, s + 1 + j, s + 1 + j, s + 1 + n + i, s + 1 + n + j])
		return
	for q in [[lay[0], 0, 0.0], [lay[k], k, 1.0], [lay[mini(4, k + 1)], mini(4, k + 1), 0.72]] + ([[lay[4], 4, 0.36]] if hot else []):
		var L: Lay = q[0]; var s := L.P.size(); L.P.append(c); L.C.append(col[q[1]]); var n := R.size()
		for i in n: L.P.append(c + (R[i] + R[i].normalized() * pen if q[1] == 0 else R[i] * float(q[2]))); L.C.append(col[q[1]])
		for i in n: L.P.append(L.P[s + 1 + i] + R[i].normalized() * 1.3); L.C.append(Color(col[q[1]], 0.0))
		for i in n: var j := (i + 1) % n; L.I.append_array([s, s + 1 + i, s + 1 + j, s + 1 + i, s + 1 + n + i, s + 1 + j, s + 1 + j, s + 1 + n + i, s + 1 + n + j])
# what flies is PAINTED where we have a painting of it (art/fly/<name>.webp, upright, pointing up; the owner, 2 Jan 2027: the drawn arrow is not our style); the rest is still drawn from THING
static var painted := {}; const LONG := {"arrow": 4.0, "spear": 4.2, "sword": 3.6, "axe": 3.2, "hammer": 3.0, "knife": 3.0, "feather": 2.8, "candle": 2.8, "bullet": 1.9}
static func picture(n: String) -> Texture2D:
	if not painted.has(n): var f := "res://art/fly/%s.webp" % n; painted[n] = load(f) if ResourceLoader.exists(f) else null
	return painted[n]
var shown := [] # [picture, where, how large, tint] of this moment
func _show_painted(c: CanvasItem) -> void:
	for q in shown: c.draw_set_transform_matrix(q[1]); c.draw_texture_rect(q[0], Rect2(-q[2] * 0.5, q[2]), false, q[3])
	if shown.size(): c.draw_set_transform_matrix(Transform2D.IDENTITY)
func thing(n: String, at: Vector2, size: float, turn := 0.0, fade := 1.0, face := 1.0) -> void: # face: how far it has turned away, -1..1
	var pt := picture(n)
	if pt: # a breath of the colour of the spell, and the side that turns away is darker
		var z := pt.get_size(); var h: float = size * LONG.get(n, 2.4); var c := Color.WHITE.lerp(col[3], 0.22); var dim := 0.72 + 0.28 * absf(face); shown.append([pt, Transform2D(turn, Vector2(face if absf(face) > 0.08 else 0.08, 1.0), 0.0, at), z * (h / maxf(z.x, z.y)), Color(c.r * dim * 1.08, c.g * dim * 1.08, c.b * dim * 1.08, fade)]); return
	var m := mesh(n); var L: Lay = lay[5]; var s := L.P.size(); var x := Transform2D(turn, Vector2(size * 0.1 * face, size * 0.1), 0.0, at); var flat_ := matter < 0; var lit := 0.72 + 0.28 * absf(face)
	for i in m.p.size():
		var q: Vector2 = x * m.p[i]; var k: int = m.c[i]; var c: Color = col[k % 10]; L.P.append(q)
		if flat_: L.C.append(Color(c, fade if k < 10 else 0.0)); continue
		if k % 10 == 0: c = c.lerp(col[1], 0.25)
		var h := clampf(0.5 - (q.y - at.y) / (size * 2.2), 0.0, 1.0); L.C.append(Color(c.r * lit * (0.62 + 0.55 * h), c.g * lit * (0.62 + 0.55 * h), c.b * lit * (0.62 + 0.55 * h), 0.0 if k >= 10 else fade * (0.45 if k == 0 and m.o[i] else 1.0)))
	for i in m.i: L.I.append(s + i)
func brush(P: PackedVector2Array, w: float, late := 0.0, quick := 0.09, stay := 0.10, gone := 0.16, hot := 1.0) -> void: # the stroke is pulled along P, stands, and runs out from its beginning
	var a := t - late
	if a < 0.0: return
	var h := 1.0 - pow(1.0 - clampf((a + 0.03) / quick, 0.0, 1.0), 2.0); var b := clampf((a - quick - stay) / gone, 0.0, 1.0)
	if b >= 1.0: return
	var W := PackedFloat32Array(); var n := P.size() - 1
	for i in n + 1: var s := float(i) / n; var u := clampf((s - b) / maxf(0.02, h - b), 0.0, 1.0); W.append(w * pow(sin(PI * u), 0.75) * (1.0 - b * 0.7) * ((0.92 + 0.16 * _r(i + rough * 7)) if matter < 0 else 1.0))
	stroke(P, W, hot * (1.0 - b))
	if matter in [0, 1, 9] and b > 0.0: # like the lines of the Ronin: the light goes, a thread remains a moment
		var T := PackedFloat32Array(); (func(): for i in n + 1: T.append(1.5 * sin(PI * float(i) / n) * (1.0 - b))).call(); stroke(P, T)
func arc(c: Vector2, r: Vector2, a: float, b: float, n := 11, tilt := 0.0) -> PackedVector2Array:
	var P := PackedVector2Array()
	for i in n: var x := lerpf(a, b, float(i) / (n - 1)); P.append(c + Vector2(cos(x) * r.x, sin(x) * r.y).rotated(tilt))
	return P
func over_(r: float, mid: float, wide: float, aside: float, n: int) -> PackedVector2Array: # an arc that goes through the middle of what is struck
	var c := -Vector2(cos(mid), sin(mid)) * r + Vector2(cos(mid), sin(mid)) * aside; var P := arc(c, Vector2(r, r), mid - wide, mid + wide, n)
	if flip < 0: (func(): for i in P.size(): P[i].x = -P[i].x).call()
	return P
func line(a: Vector2, b: Vector2, n := 5, bend := 0.0) -> PackedVector2Array:
	var P := PackedVector2Array(); var o := (b - a).orthogonal() * bend
	for i in n: var s := float(i) / (n - 1); P.append(a.lerp(b, s) + o * sin(PI * s))
	return P
func spike(a: Vector2, b: Vector2, w: float, hot := 1.0) -> void: stroke(PackedVector2Array([a, a.lerp(b, 0.35), a.lerp(b, 0.7), b]), PackedFloat32Array([w, w * 0.8, w * 0.42, 0.0]), hot) # thick at the root, a point at the end
func ring(c: Vector2, r: Vector2, w: float) -> void:
	var P := arc(c, r, 0.0, TAU, 25); var W := PackedFloat32Array(); W.resize(25); W.fill(w); stroke(P, W, 0.6, true)
func star(c: Vector2, n: int, r: float, inner: float, turn := 0.0, k := 1) -> void:
	var R := PackedVector2Array()
	for i in n * 2: R.append(Vector2.from_angle(turn + i * PI / n) * (r * (0.78 + 0.44 * _r(i + 31)) if i % 2 == 0 else r * inner))
	fan(c, R, k)
func blob(c: Vector2, r: float, k := 1) -> void:
	if r > 1.0:
		var R := PackedVector2Array()
		for i in 12: R.append(Vector2.from_angle(i * TAU / 12.0) * r)
		fan(c + Vector2.ZERO, R, k, false)
var salt := 0.0
func _r(i: int) -> float: return fposmod(sin(i * 91.345 + salt * 17.17) * 47453.5453, 1.0) # always the same for the same effect
func g(a: float, b: float) -> float: return clampf((t - a) / (b - a), 0.0, 1.0)
func out(x: float) -> float: return 1.0 - (1.0 - x) * (1.0 - x)
func _process(dt: float) -> void:
	t += dt
	if t >= long: queue_free(); return
	if matter >= 0: queue_redraw(); return
	if int(t * 24.0) != step_: step_ = int(t * 24.0); queue_redraw() # flat paint: 24 pictures a second, like a cartoon
func _draw() -> void:
	if not job.is_valid(): return
	lay = [Lay.new(), Lay.new(), Lay.new(), Lay.new(), Lay.new(), Lay.new()]; rough = int(t * 12.0); shown.clear(); job.call()
	if matter >= 0:
		mat_.set_shader_parameter("t", t); var A_: Lay = lay[0]
		if A_.I.size() > 0: RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), A_.I, A_.P, A_.C, A_.U)
		solid.queue_redraw(); return
	for L in lay:
		if L.I.size() > 0: RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), L.I, L.P, L.C)
	_show_painted(self)
func _draw_solid() -> void:
	if lay.size() > 5 and lay[5].I.size() > 0: RenderingServer.canvas_item_add_triangle_array(solid.get_canvas_item(), lay[5].I, lay[5].P, lay[5].C)
	_show_painted(solid)
static func make(p: Node, at: Vector2, paint_: String, long_: float, z: int, shape := "") -> Vfx:
	var n := Vfx.new(); n.position = at; n.col = paint(paint_); n.long = long_; n.z_index = z; n.salt = randf() * 9.0
	if not paint_.begins_with("~"):
		n.matter = MATTER.get(paint_, 0); var phys: bool = shape in ["cut", "twin", "cross", "moon", "claw", "thrust", "spears", "flurry", "dice", "arrow", "bite", "dive"]
		if phys and (n.matter == 7 or paint_ == "rust"): n.matter = 1 # a blade of bone is still a blade
		n.matter = {"flame": 2, "splash": 4, "ice": 3, "glass": 3, "bolt": 9, "gas": 6 if n.matter == 6 or paint_ == "hell" else 7, "shot": 0 if n.matter == 7 else n.matter}.get(shape, n.matter); n.mat_ = ShaderMaterial.new(); n.mat_.shader = load("res://shaders/matter.gdshader"); n.material = n.mat_; n.solid = Node2D.new(); n.solid.draw.connect(n._draw_solid); n.add_child(n.solid)
		for q in [["mat", n.matter], ["seed", n.salt * 0.11], ["reach", GLOW], ["noise", load("res://art/noise.png")]]: n.mat_.set_shader_parameter(q[0], q[1])
		for i in 5: n.mat_.set_shader_parameter("c%d" % i, n.col[i])
	p.add_child(n); return n

# ---------- the marks: R is how far it reaches, D the way of the blow ----------
var R := 60.0; var D := Vector2(0, -1); var K := 1.0; var chip := ""; var many := 3; var heavy := 0; var flip := 1.0
func mark(kind: String) -> void:
	var e := long - 0.02; var fade := 1.0 - g(e - 0.14, e); var q := D.orthogonal()
	if heavy >= 2: # the ground breaks under it, and it throws a second light behind
		for i in 6: # cracks
			var a := i * TAU / 6.0 + _r(i) * 0.7; var v := Vector2(cos(a), sin(a) * 0.62); var o := v.orthogonal(); var l := R * (0.80 + 0.28 * _r(i + 5)) * out(g(0.0, 0.10)); var w := 5.0 * K * fade
			stroke(PackedVector2Array([v * l * 0.3, v * l * 0.55 + o * 7.0, v * l * 0.78 - o * 6.0, v * l]), PackedFloat32Array([w, w * 0.8, w * 0.5, 0.0]), 0.0)
	if matter >= 0: # sparks: short lines that fly and fall
		for i in 5 + heavy * 5: var v := (D * 0.55 + Vector2.from_angle(_r(i + 200) * TAU)).normalized(); var s := R * (1.6 + 2.2 * _r(i + 230)); var a := t * (0.7 + 0.5 * _r(i + 260)); var at := v * s * (1.0 - exp(-a * 5.0)) * 0.42 + Vector2(0, 260.0 * a * a); var l := v * s * exp(-a * 5.0) * 0.16 + Vector2(0, 30.0 * a); at.x = clampf(at.x, -84.0, 84.0); stroke(PackedVector2Array([at - l, at, at + l]), PackedFloat32Array([0.4, 1.7 * fade, 0.6]))
	match kind:
		"cut": brush(over_(R * 1.5, 0.45, 0.98, 0.0, 13), 14.0 * K)
		"twin":
			for i in 2: brush(over_(R * 1.4, 0.40, 0.92, (i * 2 - 1) * 15.0 * K, 11), 10.0 * K, i * 0.06)
		"cross":
			for i in 2: var s := i * 2.0 - 1.0; brush(line(Vector2(-R * s, -R * 0.95), Vector2(R * s, R * 0.95), 8, 0.10 * s), 11.0 * K, i * 0.07)
			if t > 0.13 and t < 0.24: star(Vector2.ZERO, 4, R * 0.55, 0.22, 0.0, 3)
		"moon": # it goes through him, slanting, never straight over his head
			var v := D.rotated(0.75 * flip); brush(arc(-v * R * 1.22, Vector2(R * 1.35, R * 1.35), v.angle() - 0.95 * flip, v.angle() + 0.95 * flip, 13), 19.0 * K, 0.0, 0.10, 0.08, 0.18)
		"spin":
			for i in 2: brush(arc(Vector2(0, 6), Vector2(R * 1.1, R * 0.52), flip * (i * PI), flip * (i * PI + 3.6), 14, -0.16), 11.0 * K, i * 0.05, 0.13, 0.06)
		"flurry":
			for i in 5 + heavy: var a := i * 2.399 + 0.4; var v := Vector2.from_angle(a); var o := v.orthogonal() * R * 0.42 * (_r(i) - 0.5) * 2.0; brush(line(o - v * R, o + v * R, 6, 0.06), 5.4 * K, i * 0.032, 0.05, 0.05, 0.12)
		"dice":
			for i in 4: var x := (i % 2 * 2 - 1) * R * 0.34; brush(line(Vector2(x, -R), Vector2(x + 6, R), 6) if i < 2 else line(Vector2(-R, x), Vector2(R, x - 6), 6), 5.0 * K, i * 0.04, 0.05, 0.08, 0.12)
		"claw":
			for i in 3: brush(over_(R * 1.7, 0.16, 0.66 if i == 1 else 0.56, (i - 1) * R * 0.50, 10), (9.6 if i == 1 else 7.8) * K, i * 0.025)
		"bite":
			var shut := out(g(0.0, 0.10)); var open := g(0.20, e); var y := lerpf(R * 0.75, 0.0, shut) + open * R * 0.55; var big := 1.0 - open
			for j in [-1.0, 1.0]:
				for i in 4: var x: float = (i - 1.5) * R * 0.46 + j * R * 0.115; spike(Vector2(x, j * (y + R * 0.80 * (1.0 - absf(i - 1.5) * 0.13))), Vector2(x * 0.92, j * (y + R * 0.02) - j * R * 0.16), 13.5 * K * big * (1.0 if i in [1, 2] else 0.8))
				brush(arc(Vector2(0, j * (y + R * 0.10)), Vector2(R * 1.12, R * 0.86), PI + 0.25 if j < 0 else 0.25, TAU - 0.25 if j < 0 else PI - 0.25, 10), 8.0 * K, 0.0, 0.04, 0.12, 0.14, 0.0)
		"smash":
			var p := out(g(0.0, 0.07)) * fade; star(Vector2.ZERO, 9, R * 0.80 * p, 0.55, salt); if t > 0.05: ring(Vector2(0, R * 0.2), Vector2(R, R * 0.55) * lerpf(0.6, 1.15, out(g(0.05, 0.28))), 6.0 * K * fade * (1.0 - g(0.1, 0.34)))
		"fist":
			var p := out(g(0.0, 0.06)) * fade; star(Vector2.ZERO, 11, R * 0.70 * p, 0.42, salt, 2)
			for i in 8: var v := Vector2.from_angle(i * PI / 4.0 + 0.3); var a := lerpf(0.55, 1.0, out(g(0.02, 0.2))); spike(v * R * a, v * R * (a + 0.34 * fade), 4.6 * K * fade, 0.4)
		"thrust": brush(line(-D * R * 1.35, D * R * 1.35, 9), 10.0 * K, 0.0, 0.06, 0.09, 0.14); (ring(D * R * 0.25, Vector2(R * 0.42, R * 0.42) * lerpf(0.4, 1.25, out(g(0.04, 0.24))), 5.0 * K * (1.0 - g(0.06, 0.28))) if t > 0.04 else null)
		"spears":
			for i in 4: var a := (i - 1.5) * 0.34; var v := D.rotated(a); var o := q * (i - 1.5) * R * 0.34; brush(line(o - v * R * 1.1, o + v * R * 0.95, 7), 6.4 * K, i * 0.03, 0.05, 0.09, 0.12)
		"bounce":
			var p := out(g(0.0, 0.16)); ring(Vector2(0, R * 0.35), Vector2(R * (0.5 + 0.5 * p), R * 0.32 * (1.0 - 0.5 * p) + 4), 8.0 * K * fade * (1.0 - p * 0.5))
			for i in 4: var x := (i - 1.5) / 1.5; var y := -sin(PI * minf(1.0, t / e)) * R * (0.95 - absf(x) * 0.3); thing("star", Vector2(x * R * (0.35 + 0.5 * p), y + R * 0.25), 9.0 * K * fade, t * 9.0 + i)
		"charge":
			for i in 3: var c := D * R * (0.75 - i * 0.52) * out(g(0.0, 0.10)); var o := q * R * (0.92 - i * 0.16); brush(PackedVector2Array([c - o - D * R * 0.62, c - o * 0.62 - D * R * 0.24, c - o * 0.26 + D * R * 0.03, c + D * R * 0.12, c + o * 0.26 + D * R * 0.03, c + o * 0.62 - D * R * 0.24, c + o - D * R * 0.62]), (11.5 - i * 2.4) * K, i * 0.03, 0.05, 0.09, 0.14)
			for i in 2: var z := i * 2.0 - 1.0; var p := out(g(0.0, 0.3)); (func(): for k in 3: blob(q * z * R * (0.30 + 0.42 * p + k * 0.13) - D * R * (0.62 + k * 0.10), (11.0 - k * 2.6) * K * g(0.0, 0.05) * (1.0 - g(0.14, e)), 1)).call()
		"dive":
			for s in [-1.0, 1.0]: brush(PackedVector2Array([Vector2(s * R * 1.1, -R * 1.5), Vector2(s * R * 0.85, -R * 0.75), Vector2(s * R * 0.5, -R * 0.15), Vector2(s * R * 0.1, R * 0.45), Vector2(-s * R * 0.35, R * 0.72)]), 10.0 * K, 0.0 if s < 0 else 0.03)
			if t > 0.07: star(Vector2(0, R * 0.3), 7, R * 0.42 * (1.0 - g(0.12, 0.28)), 0.45, salt, 3)
		"ghost":
			for i in 4:
				var x := (i - 1.5) * R * 0.52; var P := PackedVector2Array(); var up := out(g(0.0, 0.3)) * R * 0.45
				for k in 9: P.append(Vector2(x + sin(k * 0.8 + t * 11.0 + i * 1.9) * R * 0.17, R * 0.85 - k * R * 0.20 - up))
				brush(P, (9.0 - absf(i - 1.5) * 1.6) * K, i * 0.03, 0.13, 0.08, 0.16, 0.7)
		"flame":
			var F := PackedVector2Array(); var up := out(g(0.0, 0.11)) * (1.0 - 0.55 * g(e - 0.14, e)); var c := Vector2(0, R * 0.42)
			for i in 15: # five tongues, the middle one highest; the tips lean another way every second picture
				var a := lerpf(-PI + 0.12, -0.12, i / 14.0); var tip := i % 3 == 1; var mid := 1.0 - absf(i - 7.0) / 9.0; F.append(Vector2.from_angle(a + ((_r(i + rough * 3) - 0.5) * 0.34 if tip else 0.0)) * R * up * (((0.72 + 0.95 * mid) * (0.86 + 0.28 * _r(i + rough * 5))) if tip else 0.40 + 0.34 * mid) * Vector2(0.86, 1.0))
			for i in 5: F.append(Vector2.from_angle((i + 0.5) * PI / 5.0) * R * Vector2(0.60, 0.36) * up)
			fan(c, F)
			for i in 3: var x := (i - 1) * 0.62; var y := g(i * 0.04, e); var z := 9.0 * K * sin(PI * y); spike(Vector2(x * R, R * 0.1 - R * 1.25 * y), Vector2(x * R + (_r(i + rough) - 0.5) * 12.0, R * 0.1 - R * 1.25 * y - z * 2.6), z * 0.7)
		"ice":
			for i in 7: var a := -PI * 0.5 + (i - 3) * 0.50; var v := Vector2.from_angle(a); var l := R * (1.18 if i % 2 == 1 else 0.86) * out(g(i % 3 * 0.02, 0.08 + i % 3 * 0.02)); spike(Vector2(0, R * 0.42) + v * R * 0.10, Vector2(0, R * 0.42) + v * l * (1.0 if i != 3 else 1.15), 12.0 * K * fade)
			blob(Vector2(0, R * 0.42), R * 0.24 * fade * g(0.0, 0.06), 3)
		"bolt":
			for j in 3:
				var top := Vector2((_r(j + rough) - 0.5) * R * 0.7, -R * 3.4) if j == 0 else Vector2((j * 2 - 3) * R * 0.95, R * (0.2 + 0.5 * _r(j + rough))); var P := PackedVector2Array(); var n := 9 if j == 0 else 6; var from := top if j == 0 else Vector2(0, -R * 0.35 * j)
				var to := Vector2(0, R * 0.25) if j == 0 else top; var o := (to - from).orthogonal().normalized()
				for i in n: P.append(from.lerp(to, float(i) / (n - 1)) + (o * (_r(i * 3 + j * 11 + rough * 13) - 0.5) * R * (0.62 if j == 0 else 0.36) if i > 0 and i < n - 1 else Vector2.ZERO))
				var W := PackedFloat32Array(); W.resize(n); W.fill((7.6 if j == 0 else 4.4) * K * fade * (1.0 if rough % 2 == 0 else 0.6)); W[n - 1] = 0.0 if j > 0 else W[0]; stroke(P, W)
			star(Vector2(0, R * 0.25), 7, R * 0.56 * fade, 0.36, rough * 0.7, 3)
		"gust":
			for i in 3: var P := PackedVector2Array(); (func(): for k in 12: var a := flip * (k * 0.42 + i * TAU / 3.0 + t * 5.0); P.append(Vector2.from_angle(a) * R * (0.18 + k * 0.078) * Vector2(1.0, 0.82))).call(); brush(P, 8.4 * K, i * 0.03, 0.12, 0.08, 0.16)
		"ray":
			for i in 8: var a := i * PI / 4.0 + t * 0.5; var big := i % 2 == 0; spike(Vector2.ZERO, Vector2.from_angle(a) * R * (1.25 if big else 0.72) * out(g(0.0, 0.08)), (10.0 if big else 6.0) * K * fade)
			ring(Vector2.ZERO, Vector2.ONE * R * lerpf(0.3, 0.86, out(g(0.02, 0.24))), 4.6 * K * fade)
		"pillar":
			var w := R * 0.42 * out(g(0.0, 0.07)) * (1.0 - g(e - 0.16, e)); stroke(PackedVector2Array([Vector2(0, -R * 4.6), Vector2(0, -R * 2.0), Vector2(0, R * 0.3), Vector2(0, R * 0.72)]), PackedFloat32Array([0.0, w * 0.8, w, w * 0.7]), 1.8); ring(Vector2(0, R * 0.66), Vector2(R, R * 0.36) * lerpf(0.5, 1.0, out(g(0.0, 0.2))), 5.0 * K * fade)
		"void":
			var p := out(g(0.0, 0.10)) * (1.0 - g(e - 0.12, e)); for i in 7: var v := Vector2.from_angle(i * TAU / 7.0 - t * 7.0); spike(v * R * 0.45 * p, v.rotated(0.55) * R * 1.12 * p, 11.0 * K * p, 0.0)
			var B := PackedVector2Array(); (func(): for i in 16: B.append(Vector2.from_angle(i * TAU / 16.0) * R * 0.52 * p)).call(); fan(Vector2.ZERO, B, 0, false); ring(Vector2.ZERO, Vector2.ONE * R * 0.56 * p, 3.4 * K)
		"shot":
			star(Vector2.ZERO, 7, R * 0.52 * out(g(0.0, 0.05)) * fade, 0.36, salt, 2)
			for i in 3: var v := D.rotated((i - 1) * 0.5); brush(line(v * R * 0.30, v * R * 1.1, 5), 5.0 * K, 0.02, 0.05, 0.05, 0.12)
			ring(Vector2.ZERO, Vector2.ONE * R * lerpf(0.3, 0.8, out(g(0.0, 0.18))), 3.6 * K * (1.0 - g(0.04, 0.24)))
		"arrow":
			thing("arrow", -D * R * 0.30 + D * sin(t * 60.0) * 3.0 * (1.0 - g(0.0, 0.2)), 27.0 * K, D.angle() + PI * 0.5, fade); star(D * R * 0.05, 6, R * 0.44 * (1.0 - g(0.08, 0.24)), 0.35, salt, 3)
			for s in [-1.0, 1.0]: brush(line(-D * R * 1.35 + q * s * 13.0, D * R * 0.2 + q * s * 13.0, 6), 3.4 * K, 0.0, 0.05, 0.03, 0.12)
		"splash":
			for i in 7: var x := (i - 3) / 3.0; var h := (1.25 - absf(x) * 0.5) * R * sin(PI * clampf(0.16 + t / e * 0.84, 0.0, 1.0)) * (0.8 + 0.4 * _r(i)); var b := Vector2(x * R * 0.46, R * 0.40); spike(b, b + Vector2(x * R * 0.5, -h), 11.0 * K * (1.0 - 0.6 * g(0.2, e)))
			ring(Vector2(0, R * 0.46), Vector2(R * 0.98, R * 0.36) * lerpf(0.45, 1.0, out(g(0.0, 0.26))), 6.4 * K * fade)
			for i in 5: var x := (i - 2) / 2.0; thing("drop", Vector2(x * R * (0.4 + 0.5 * g(0.0, 0.4)), -R * 0.9 * sin(PI * minf(1.0, t / 0.36)) * (0.7 + 0.5 * _r(i + 9))), 7.0 * K * fade, x * 0.5)
		"gas":
			for i in 8: var a := i * 2.399; var p := out(g(i * 0.014, 0.22 + i * 0.014)); blob(Vector2.from_angle(a) * R * (0.18 + 0.075 * i) * p + Vector2(0, -R * 0.35 * g(0.0, e)), R * (0.42 - i * 0.018) * p * (1.0 - g(e - 0.18, e)), 1 + i % 2)
		"vine":
			for i in 3:
				var s := (i % 2) * 2.0 - 1.0; var P := PackedVector2Array(); (func(): for k in 11: P.append(Vector2((i - 1) * R * 0.5 + s * sin(k * 0.62) * R * 0.44, R * 0.95 - k * R * 0.185))).call(); brush(P, 7.4 * K, i * 0.035, 0.14, 0.10, 0.14, 0.3)
				if t > 0.10 + i * 0.035: (func(): for k in [2, 4, 6, 8]: var d: Vector2 = (P[k + 1] - P[k]).orthogonal().normalized() * (1.0 if k % 4 == 0 else -1.0); spike(P[k], P[k] + d * R * 0.26 * fade, 4.4 * K * fade, 0.0)).call()
		"sound":
			for i in 3: var p := out(g(i * 0.05, 0.26 + i * 0.05)); (ring(Vector2.ZERO, Vector2.ONE * R * lerpf(0.15, 1.08, p) * (1.0 + 0.05 * sin(t * 60.0)), 7.4 * K * (1.0 - p) + 1.2) if p > 0.0 and p < 1.0 else null)
			star(Vector2.ZERO, 8, R * 0.34 * (1.0 - g(0.06, 0.2)), 0.5, salt, 3)
		"clock":
			ring(Vector2.ZERO, Vector2.ONE * R * 0.92 * out(g(0.0, 0.08)), 5.0 * K * fade); for i in 12: var v := Vector2.from_angle(i * TAU / 12.0); spike(v * R * 0.86, v * R * 0.66, 3.6 * K * fade, 0.0)
			spike(Vector2.ZERO, Vector2.from_angle(-PI * 0.5 + out(g(0.0, 0.2)) * TAU) * R * 0.74, 6.4 * K * fade); spike(Vector2.ZERO, Vector2.from_angle(-PI * 0.5 + out(g(0.0, 0.2)) * TAU / 3.0) * R * 0.5, 6.4 * K * fade)
		"glass":
			for i in 9: var a := i * TAU / 9.0 + _r(i) * 0.5; var v := Vector2.from_angle(a); var p := out(g(0.0, 0.26)); thing("shard", v * R * (0.22 + 0.72 * p * (0.7 + 0.4 * _r(i + 4))), (13.0 + 9.0 * _r(i + 8)) * K * fade, a + PI * 0.5 + p * (_r(i) - 0.5) * 2.0)
			star(Vector2.ZERO, 6, R * 0.62 * (1.0 - g(0.05, 0.2)), 0.24, salt, 3)
		"spikes":
			for i in 5: var x: float = [0.0, -0.40, 0.42, -0.78, 0.80][i]; var up := out(g(i * 0.02, 0.07 + i * 0.02)) * (1.0 - g(e - 0.12, e)); spike(Vector2(x * R, R * 0.92), Vector2(x * R * 1.22, R * 0.92 - R * (1.95 - absf(x) * 0.95) * up), (17.0 - absf(x) * 6.0) * K)
		"seal":
			var p := out(g(0.0, 0.12)); ring(Vector2.ZERO, Vector2.ONE * R * (1.25 - 0.3 * p), 4.4 * K * fade); ring(Vector2.ZERO, Vector2.ONE * R * 0.62 * p, 3.0 * K * fade)
			for i in 8: brush(line(Vector2.from_angle(i * TAU * 0.375) * R * 0.92, Vector2.from_angle((i + 1) * TAU * 0.375) * R * 0.92, 4), 4.4 * K, i * 0.012, 0.05, 0.14, 0.12)
	_chips()
func _chips() -> void: # what flies off: the thing this card is made of
	if chip == "": return
	for i in many:
		var a := -PI * 0.5 + (i - (many - 1) * 0.5) * (2.7 / maxf(1.0, many - 1)) + (_r(i + 40) - 0.5) * 0.5; var v := Vector2.from_angle(a); var far := R * (0.75 + 0.45 * _r(i + 60)); var p := out(g(0.0, 0.34)); var s := (7.5 + 4.0 * _r(i + 70)) * minf(1.35, K) * (1.0 - g(long - 0.14, long - 0.02))
		thing(chip, v * far * p + Vector2(0, 150.0 * t * t), s, a + PI * 0.5 + t * (6.0 if _r(i + 80) > 0.5 else -6.0) * (1.0 if chip in TURNS else 0.35), 1.0, cos(t * (9.0 + 7.0 * _r(i + 90)) + i) if matter >= 0 and chip in TURNS else 1.0)

# ---------- on the table ----------
static func hit(m: Match, at: Vector2, s: Dictionary, dmg: int, way: Vector2, on_hero := false, small := 1.0) -> Vfx:
	var w := weight(dmg); var n := make(m.fx, at, s.paint, 0.38 + w * 0.06, 16, s.mark); n.heavy = w; n.R = REACH[w] * SLIM.get(s.mark, 1.0) * (1.18 if on_hero else 1.0) * small; n.K = n.R / 58.0; n.D = way if way != Vector2.ZERO else Vector2(0, -1); n.chip = s.chip; n.many = mini(9, 2 + dmg); n.flip = 1.0 if randf() < 0.5 else -1.0; n.job = n.mark.bind(s.mark); dark(m, at, n.col[0], n.R * [2.6, 3.3, 4.2, 5.4][w], [0.40, 0.52, 0.66, 0.80][w], n.long); return n
static func night(m: Match, dmg: int) -> void: # the whole table goes darker for a blink, the more the harder the blow
	var w := weight(dmg); var v := m.get_viewport().get_visible_rect().size; var c := ColorRect.new(); c.color = Color(0.03, 0.015, 0.05, 0.0); c.size = v * 3.0; c.position = Vector2(800, 450) - v * 1.5; # wide enough for every zoom
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.low.add_child(c)
	var q := c.create_tween(); q.tween_property(c, "color:a", [0.16, 0.40, 0.58, 0.74][w], 0.05); q.tween_interval([0.08, 0.14, 0.22, 0.32][w]); q.tween_property(c, "color:a", 0.0, 0.26); q.tween_callback(c.queue_free)
static func dark(m: Match, at: Vector2, c: Color, r: float, much: float, long_: float) -> void: # a pool of night under the minions: only then light looks like light, the boards are pale
	if not is_instance_valid(m.low): return
	var s := Sprite2D.new(); s.texture = m.dot(); s.position = at; s.modulate = Color(c.r * 0.5, c.g * 0.5, c.b * 0.5, 0.0); s.scale = Vector2.ONE * r * 2.0 / 64.0 * 1.25; m.low.add_child(s); var w := s.create_tween(); w.tween_property(s, "modulate:a", much, 0.05); w.tween_interval(long_ * 0.45); w.tween_property(s, "modulate:a", 0.0, 0.30); w.tween_callback(s.queue_free)
static func fly(m: Match, a: Vector2, b: Vector2, s: Dictionary, dmg: int) -> float: # returns when it lands
	var way: String = s.way; var th: String = s.thing; var far := a.distance_to(b); var long_: float = {"dart": clampf(far / 2600.0, 0.13, 0.28), "arc": 0.34, "fall": 0.20, "beam": 0.09, "pop": 0.05, "sweep": 0.24}[way]
	if way in ["pop", "sweep"] or th == "": return long_
	var size := 19.0 + minf(18.0, dmg * 2.6); var n := make(m.fx, Vector2.ZERO, s.paint, long_ + (0.16 if way == "beam" else 0.0), 17, s.mark); n.K = size / 24.0
	if way == "fall": a = b + Vector2(randf_range(-120, 120), -620)
	var top := (a + b) * 0.5 + Vector2(0, -190.0 if way == "arc" else 0.0)
	var where := func(x: float) -> Vector2: return a.lerp(top, x).lerp(top.lerp(b, x), x) if way == "arc" else a.lerp(b, x)
	n.job = func():
		if way == "beam":
			var o := (b - a).normalized(); var w := (7.0 + dmg * 1.5) * (1.0 - n.g(long_, n.long)); n.stroke(n.line(a + o * 40.0, b, 6), PackedFloat32Array([w * 0.4, w, w, w, w, w * 1.2]), 1.6); n.thing(th, a.lerp(b, n.g(0.0, long_)), size, o.angle() + PI * 0.5 if not (th in TURNS) else n.t * 20.0); return
		var x := pow(clampf(n.t / long_, 0.0, 1.0), 1.25); var at: Vector2 = where.call(x); var P := PackedVector2Array(); var W := PackedFloat32Array(); var back := maxf(0.0, x - 0.42)
		for i in 8: P.append(where.call(lerpf(back, x, i / 7.0))); W.append(size * 0.30 * i / 7.0)
		if x > 0.05: n.stroke(P, W, 0.8)
		var ahead: Vector2 = (where.call(minf(1.0, x + 0.04)) as Vector2) - (where.call(maxf(0.0, x - 0.04)) as Vector2); n.thing(th, at, size, n.t * 22.0 if th in TURNS else ahead.angle() + PI * 0.5)
	return long_
static func sweep(m: Match, s: Dictionary, at: Array, dmg: int, from: Vector2) -> void: # one wave along the whole row: it is seen at once that all of them are meant
	var y := 0.0; var x0 := 1e9; var x1 := -1e9
	for p in at: y += p.y / at.size(); x0 = minf(x0, p.x); x1 = maxf(x1, p.x)
	var dir := 1.0 if from.x <= (x0 + x1) * 0.5 + 1.0 else -1.0; var n := make(m.fx, Vector2(0, y), s.paint, 0.42, 15, s.mark); var a := (x0 if dir > 0 else x1) - dir * 190.0; var b := (x1 if dir > 0 else x0) + dir * 190.0; n.K = 1.0 + dmg * 0.06; var hi := 74.0 + dmg * 5.0
	n.job = func():
		var x := lerpf(a, b, n.g(0.0, 0.34)); var f := 1.0 - n.g(0.28, 0.40)
		for i in 3: var P := n.arc(Vector2(x - dir * (hi * 0.7 + i * 34.0), 0), Vector2(hi * 0.9, hi * (1.0 - i * 0.16)), (-1.15 if dir > 0 else PI + 1.15), (1.15 if dir > 0 else PI - 1.15), 11); var W := PackedFloat32Array(); (func(): for k in 11: W.append((17.0 - i * 5.0) * n.K * pow(sin(PI * k / 10.0), 0.8) * f)).call(); n.stroke(P, W)
		if s.thing != "": n.thing(s.thing, Vector2(x + dir * 6.0, 0), (24.0 + dmg * 1.6) * f, n.t * 18.0 * dir if s.thing in TURNS else dir * PI * 0.5)
static func sign_(m: Match, at: Vector2, thing_: String, paint_: String, size := 30.0, late := 0.0) -> void: # nothing is hurt: the thing itself rises over whom it is for, on a ring of light
	var n := make(m.fx, at, paint_, 0.72 + late, 14)
	n.job = func():
		var u := n.t - late
		if u < 0.0: return
		var p := n.out(clampf(u / 0.16, 0.0, 1.0)); var f := 1.0 - clampf((u - 0.52) / 0.18, 0.0, 1.0); var pop := p * (1.0 + 0.22 * sin(PI * clampf(u / 0.24, 0.0, 1.0))) * f
		n.ring(Vector2(0, size * 1.7), Vector2(size * 1.9, size * 0.62) * (0.4 + 0.6 * p), 4.0 * f + 0.4)
		for i in 5: var x := (i - 2) * size * 0.72; var h := size * (0.8 + 0.5 * n._r(i)) * p; var y := size * 1.6 - size * 2.2 * n.out(clampf(u / 0.6, 0.0, 1.0)) * (0.6 + 0.5 * n._r(i + 4)); n.spike(Vector2(x, y + h), Vector2(x, y), 2.8 * f + 0.2, 0.0)
		n.alpha = 0.55 * f
		for i in 8: var a := i * PI / 4.0 + u * 0.8; var c := Vector2(0, -size * 0.55 * n.out(clampf(u / 0.5, 0.0, 1.0))); n.spike(c, c + Vector2.from_angle(a) * size * (1.9 if i % 2 == 0 else 1.35) * p, size * 0.16)
		n.alpha = 1.0
		n.thing(thing_, Vector2(0, -size * 0.55 * n.out(clampf(u / 0.5, 0.0, 1.0))), size * pop, sin(u * 9.0) * 0.12)
		for i in 4: var a := i * PI * 0.5 + u * 4.0; n.thing("spark", Vector2(cos(a) * size * 1.5, sin(a) * size * 0.8 - size * 0.4), size * 0.24 * f * p, a)
