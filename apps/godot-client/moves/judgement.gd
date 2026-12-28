extends BigMove
# FINAL JUDGEMENT. The rule of this move: he stays calm, the world is late. No blackout, no cut to a film, no explosion.
#   one leaf falls on the table and the table is water   he walks out, slowly   he is gone, seven lines, and nothing has happened to anybody
#   everything stands still; the PLAYER puts the blade home (tap, or it happens after WAIT seconds; the longer, the more the leaves gather)   click, and the table itself comes apart
const TOUCH := 0.85
const OUT := 1.05
const STEPS := [1.38, 1.80]
const STOP := 1.95
const GO := 2.42
const GAPS := [0.16, 0.14, 0.12, 0.11, 0.10, 0.10]
const POSE := 3.36
const SHEATH := 3.72
const HOLD := 4.40
const CLICK := 4.47
const SLICE := 4.72
const SNAP := 5.62
const WAIT := 2.6
const POSES := { # see moves/wanderer.gd: feet and wrists where they shall be, bends in radians
	"stand": {"hip": 0.93, "head": 0.12, "lf": Vector3(0.13, 0, 0.05), "rf": Vector3(-0.15, 0, -0.04), "rh": Vector3(-0.35, 0.90, 0.04), "hold": 1.0},
	"walk_a": {"hip": 0.895, "lean": 0.07, "head": 0.12, "twist": 0.12, "lf": Vector3(0.11, 0, 0.28), "rf": Vector3(-0.11, 0.05, -0.28), "rtoe": 0.55, "rh": Vector3(-0.33, 0.92, 0.16), "hold": 1.0},
	"walk_b": {"hip": 0.895, "lean": 0.07, "head": 0.12, "twist": -0.12, "lf": Vector3(0.11, 0.05, -0.28), "ltoe": 0.55, "rf": Vector3(-0.11, 0, 0.28), "rh": Vector3(-0.35, 0.92, -0.10), "hold": 1.0},
	"draw": {"hip": 0.68, "back": -0.06, "lean": 0.62, "head": 0.10, "twist": 0.45, "turn": 0.10, "lf": Vector3(0.24, 0, -0.42), "ltoe": 0.45, "rf": Vector3(-0.17, 0, 0.40), "hold": 1.0, "grab": 1.0, "saya": 0.35},
	"dash": {"hip": 0.60, "lean": 0.98, "head": 0.35, "twist": -0.55, "lf": Vector3(0.13, 0.10, -0.80), "ltoe": 1.1, "rf": Vector3(-0.15, 0, 0.42), "rh": Vector3(-0.62, 0.92, -0.10), "hold": 1.0, "saya": 0.3, "out": 1.0, "s": 0.88, "dir": Vector3(-0.72, 0.10, -0.69)},
	"after": {"hip": 0.80, "lean": 0.14, "head": 0.26, "tilt": 0.08, "twist": -0.30, "lf": Vector3(0.24, 0, 0.24), "rf": Vector3(-0.25, 0, -0.22), "rtoe": 0.25, "rh": Vector3(-0.60, 1.02, 0.24), "hold": 1.0, "saya": 0.5, "out": 1.0, "s": 0.88, "dir": Vector3(-0.80, -0.34, 0.50)},
	"pull": {"hip": 0.90, "lean": 0.05, "head": 0.26, "tilt": 0.10, "twist": -0.22, "lf": Vector3(0.18, 0, 0.14), "rf": Vector3(-0.17, 0, -0.10), "hold": 1.0, "grab": 1.0, "saya": 1.0, "s": 0.88},
	"home": {"hip": 0.92, "lean": 0.03, "head": 0.28, "tilt": 0.10, "twist": 0.16, "lf": Vector3(0.16, 0, 0.10), "rf": Vector3(-0.15, 0, -0.07), "hold": 1.0, "grab": 1.0, "saya": 0.8}}
const AIR := 1.05 # how high the enemies hang
const SIZE := 1.42
const WHO := [2, 9, 0, 2, 1, 2, 1] # which enemy each line goes through (9: the Hero)
const LINES := [Vector2(0.57, 0.82), Vector2(-0.88, 0.47), Vector2(0.80, -0.60)] # how each card is cut (normal of the cut, y down)
# where the table has them (stage pixels): row of the enemies, their Hero, the middle, the caster. The board of a match has other rows, and turns them round when the enemy casts
var row := 350.0; var hero_y := 190.0; var mid_y := 425.0; var from_y := 545.0; var from_x := 800.0; var face := PI
var clean := false # the owner chose this one: a blade for each of the seven lines; true: one sound at a time
var man: Node3D
var blade: MeshInstance3D
var pts: Array[Vector3] = []
var starts: Array[float] = []

func build() -> void:
	length = 6.6; damage = 4; hits_hero = true; away = true; _halves(); warm_at = [0.5, 1.2, 2.1, 2.7, 3.1, 4.0, 4.8, 5.0]
	man = Node3D.new(); man.scale = Vector3.ONE * SIZE; add_child(man); var m := _mat("wanderer", "man"); var gm := _mat("wanderer", "ghost"); gm.set_shader_parameter("ghost", 1.0); gm.set_shader_parameter("sway", 0.0); gm.set_shader_parameter("wind", Vector3(0, 0.25, -0.75))
	var b := MeshInstance3D.new(); b.mesh = load("res://art/ronin/body.res"); b.material_override = m; man.add_child(b); blade = MeshInstance3D.new(); blade.mesh = load("res://art/ronin/sword.res"); blade.material_override = _mat("wanderer", "blade"); man.add_child(blade)
	for q in [m, gm, mats["blade"]]: Wanderer.paint(q)
	gm.set_shader_parameter("bone", Wanderer.rows(Wanderer.bones(Wanderer.pose(POSES.dash))))
	# the way: seven straight lines, each through an enemy, the end of one the start of the next
	var A := ground(Vector2(642, row)); var B := ground(Vector2(800, row)); var D := ground(Vector2(958, row)); var H := ground(Vector2(800, hero_y)); var p := ground(Vector2(800, mid_y)); pts = [p]
	for e in [[D, 2.0], [H, 2.3], [A, 3.0], [D, 1.7], [B, 3.4], [D, 1.5], [B, 3.15]]:
		var d := ((e[0] as Vector3) - p).normalized(); p = (e[0] as Vector3) + d * float(e[1]); pts.append(p)
	var s := GO
	for i in 7:
		starts.append(s); s += GAPS[mini(i, 5)]
	var segs := PackedVector4Array()
	for i in 7: segs.append(Vector4(pts[i].x, pts[i].z, pts[i + 1].x, pts[i + 1].z))
	floor_mat.set_shader_parameter("seg", segs); floor_mat.set_shader_parameter("seg_t", PackedFloat32Array(starts))
	var strip := PlaneMesh.new(); strip.size = Vector2(1, 1)
	add_child(_many("cut", 7, strip, _mat("cut"), func(i: int, r: RandomNumberGenerator) -> Array:
		var a := pts[i]; var c := pts[i + 1]; var d := (c - a).normalized(); var l := a.distance_to(c) + 0.9
		return [(a + c) * 0.5 + Vector3(0, AIR, 0), Color(starts[i] / 10.0, i / 7.0, r.randf(), 0), Basis(d * l, Vector3.UP, d.cross(Vector3.UP))]))
	add_child(_many("ghosts", 7, load("res://art/ronin/body_low.res"), gm, func(i: int, _r: RandomNumberGenerator) -> Array:
		var d := (pts[i + 1] - pts[i]).normalized(); return [pts[i].lerp(pts[i + 1], 0.62) + Vector3(0, AIR * 0.45, 0), Color(starts[i] + 0.045, 0, 0, 0), Basis(Vector3.RIGHT, -0.22) * Basis.looking_at(-d, Vector3.UP).scaled(Vector3.ONE * SIZE)]))
	(mats["ghost"] as ShaderMaterial).render_priority = 1; mats["cut"].render_priority = 5
	var leaf := _leaf(); var lm := _mat("leaf")
	add_child(_many("leaf", 64, leaf, lm, func(_i: int, r: RandomNumberGenerator) -> Array: return [Vector3(r.randf_range(-6.5, 5.5), 0, r.randf_range(-3.8, 3.6)), Color(r.randf(), r.randf(), r.randf(), r.randf())]))
	var one := MeshInstance3D.new(); one.mesh = leaf; one.material_override = _mat("leaf", "one"); _put("one", "solo", true); add_child(one); mats["one_node"] = one
	add_child(_many("reed", 84, _reed(), _mat("reed"), func(i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU; var rad := r.randf_range(4.15, 5.5); var z := sin(a) * rad * 0.94
		return [Vector3(cos(a) * rad, 0, z), Color(r.randf(), r.randf() * (0.45 if z > 2.5 else 1.0), r.randf(), r.randf())]))
	var sq := QuadMesh.new(); sq.size = Vector2(2.7, 2.7)
	add_child(_many("swipe", 7, sq, _mat("swipe"), func(i: int, r: RandomNumberGenerator) -> Array:
		var d := (pts[i + 1] - pts[i]).normalized(); var at: Vector3 = [A, B, D, H][WHO[i] if WHO[i] < 3 else 3] + Vector3(0, AIR, 0); return [at + cam.basis.z * 0.3, Color((starts[i] + 0.015) / 10.0, 1.0 if i % 2 else -1.0, r.randf(), 0), cam.basis * Basis(Vector3.BACK, atan2(-d.z, d.x) + 0.7 * (1.0 if i % 2 else -1.0)) * Basis(Vector3.RIGHT, 0.75)]))
	mats["swipe"].render_priority = 6; _embers("splash", 190, false)
	_tap_ring(); hold_at = HOLD; wait = WAIT

func _leaf() -> ArrayMesh: # five points, two halves
	var P := [Vector2(0, -0.55), Vector2(0.10, -0.40), Vector2(0.52, -0.52), Vector2(0.44, -0.24), Vector2(0.98, -0.02), Vector2(0.62, 0.10), Vector2(0.78, 0.55), Vector2(0.36, 0.36), Vector2(0.24, 0.62), Vector2(0, 1.0)]
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array()
	for s in [-1.0, 1.0]:
		for i in P.size() - 1:
			for q: Vector2 in [Vector2(0, 0.02), P[i], P[i + 1]]: V.append(Vector3(q.x * s, q.y, -0.22 * q.length_squared())); N.append(Vector3(0.35 * s, 0.1, 1).normalized()); C.append(Color(s * 0.5 + 0.5, 0, 0)); X.append_array([0, 0, 0, 0])
	return _mesh(V, N, C, X)
func _reed() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var W := [0.016, 0.014, 0.012, 0.010, 0.030, 0.050, 0.046, 0.026, 0.004]; var Y := [0.0, 0.2, 0.4, 0.56, 0.62, 0.74, 0.86, 0.95, 1.0]
	for i in 9:
		for s in [-1.0, 1.0]: v.append(Vector3(W[i] * s, Y[i], 0)); c.append(Color(smoothstep(0.55, 0.64, Y[i]), 0, 0)); u.append(Vector2(s * 0.5 + 0.5, Y[i]))
		if i < 8: ix.append_array([i * 2, i * 2 + 1, i * 2 + 3, i * 2, i * 2 + 3, i * 2 + 2])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m


func _pose(k: Array, at: float) -> Dictionary: # [time, pose] one after the other
	for i in range(1, k.size()):
		if at < k[i][0]: return Wanderer.mix(Wanderer.pose(POSES[k[i - 1][1]]), Wanderer.pose(POSES[k[i][1]]), _e(k[i - 1][0], k[i][0], at))
	return Wanderer.pose(POSES[k[-1][1]])
func apply() -> void:
	var clock := t + held; var aura := _e(0.0, WAIT, held) if t < SLICE else _e(0.0, WAIT, held) * (1.0 - _e(SLICE, SLICE + 0.5, t)); var gone := _e(SNAP - 0.05, SNAP + 0.55, t); var sl := t - SLICE
	dark = _e(TOUCH, TOUCH + 0.7, t) * (1.0 - _e(SNAP, SNAP + 0.7, t)); light = 0.10 * dark + 0.12 * aura; tint_ = Vector3(1.0, 0.42, 0.22)
	# --- him: from pose to pose without a jump; he is a function of the time alone
	var at := pts[0]; var yaw := face; var stretch := 1.0; var start := ground(Vector2(from_x, from_y)); var lift := 0.0; var done := starts[6] + 0.10; var way := atan2((pts[1] - pts[0]).x, (pts[1] - pts[0]).z); var tip := -0.50; var o := {}; var inn := pow(_e(SHEATH + 0.20, HOLD - 0.05, t), 0.8) * 0.93 + 0.07 * _e(CLICK - 0.05, CLICK, t)
	if t < GO:
		var k := 0.0
		for i in 2: k += _e(STEPS[i] - 0.34, STEPS[i], t) / 2.0; lift += sin(clampf((t - STEPS[i] + 0.34) / 0.34, 0.0, 1.0) * PI) * 0.030
		at = start.lerp(pts[0], k); var d := _e(STOP, GO - 0.10, t); yaw = lerp_angle(face, way, d); o = _pose([[OUT - 0.1, "stand"], [STEPS[0] - 0.06, "walk_a"], [STEPS[1] - 0.08, "walk_b"], [STOP + 0.04, "stand"], [GO - 0.08, "draw"]], t)
	elif t < done:
		for i in 7:
			if t >= starts[i]:
				var u := clampf((t - starts[i]) / 0.075, 0.0, 1.0); at = pts[i].lerp(pts[i + 1], u); lift = AIR * 0.45 * minf(1.0, (t - GO) / 0.10) * (1.0 - float(i == 6) * u * u); yaw = atan2((pts[i + 1] - pts[i]).x, (pts[i + 1] - pts[i]).z); stretch = 1.0 + 0.35 * sin(u * PI)
		tip = -0.22; o = _pose([[GO, "draw"], [GO + 0.04, "dash"]], t)
	else: at = pts[7]; yaw = 0.10 + 0.32 * _e(SHEATH, SHEATH + 0.4, t); o = _pose([[done, "dash"], [done + 0.10, "after"], [SHEATH - 0.05, "after"], [SHEATH + 0.22, "pull"], [HOLD - 0.05, "home"], [CLICK + 0.12, "home"], [CLICK + 0.75, "stand"]], t); tip = lerpf(-0.22, -0.50, _e(done, done + 0.1, t))
	if t > SHEATH + 0.22: o.s = 0.88 * (1.0 - inn)
	var jolt := exp(-maxf(0.0, t - CLICK) * 9.0) * float(t >= CLICK); var breath := sin(clock * 2.2) * 0.006; o.hip += breath; o.lean += breath + 0.06 * jolt; var bs := Wanderer.bones(o); man.position = at + Vector3(0, lift, 0); man.basis = Basis(Vector3.RIGHT, tip) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(SIZE, SIZE, SIZE * stretch)); man.visible = t > OUT - 0.25 and gone < 1.0; _put("man", "bone", Wanderer.rows(bs)); blade.transform = Wanderer.sword(bs, o)
	var air := Vector3(0.12, 0.05, -0.20) if t < GO else (Vector3(0, 0.35, -0.95) if t < POSE - 0.1 else Vector3(-1.15, 0.42, -0.25) * (1.0 - 0.35 * _e(POSE, HOLD, t)))
	air += Vector3(0.1, 0.5, 0.35) * jolt; var stood := 1.0 - 0.85 * _e(POSE + 0.1, POSE + 0.4, t) + 0.9 * aura
	for k in ["man", "blade"]: _put(k, "t", clock); _put(k, "wind", air + Vector3(0, 0.35, 0.1) * aura); _put(k, "sway", stood); _put(k, "aura", aura); _put(k, "gone", maxf(1.0 - _e(OUT - 0.25, OUT + 0.30, t), gone)); _put(k, "sun_k", 0.5 + 0.5 * _e(OUT, OUT + 0.8, t))
	for k in ["man", "blade"]: _put(k, "stark", (1.0 - _e(0.05, 0.22, sl)) * float(sl >= 0.0))
	_put("blade", "bare", 9.0 if o.out > 0.0 else o.s); _put("blade", "glint", fposmod(t - SHEATH, 0.8) / 0.55 if t > POSE and t < HOLD else -1.0)
	_put("ghost", "t", t); (mats["ghosts_node"] as Node3D).visible = t > GO and t < CLICK
	# --- the enemies: they lose their weight, he goes through them, they do not know it yet; at the click each is two things, then the table has them back
	carry = t >= STOP - 0.10 and t < SNAP and victims.size() > 0
	for i in 3:
		var there_: bool = carry and i < victims.size() and victims[i].there
		for h in 2: (halves[i * 2 + h] as Node3D).visible = there_
		if not there_: continue
		var F := _flat(victims[i].px); var k := _e(STOP - 0.10 + 0.07 * i, GO + 0.12, t); var u := clampf((t - (SNAP - 0.34 + 0.03 * i)) / (0.34 - 0.03 * i), 0.0, 1.0); var fall := u * u; var c2 := clock * 1.7 + i * 2.1
		var off := Vector3(0, (AIR + 0.10 * sin(c2)) * k, 0); var rx := (0.22 * sin(c2 * 0.8) - 0.18) * k; var ry := 0.30 * sin(c2 * 0.63 + 1.0) * k; var rz := 0.10 * sin(c2 * 0.5) * k; var fl := 0.0
		for j in WHO.size():
			if WHO[j] != i: continue
			var a := t - (starts[j] + 0.03)
			if a <= 0.0: continue
			var d := (pts[j + 1] - pts[j]).normalized(); var e := 1.0 - exp(-a * 16.0); off += d * 0.20 * e + d * 0.16 * sin(a * 46.0) * exp(-a * 9.0); rz += (0.17 if j % 2 else -0.21) * e + 0.16 * sin(a * 52.0) * exp(-a * 8.0); rx += 0.22 * sin(a * 40.0) * exp(-a * 8.0); fl = maxf(fl, exp(-a * 30.0))
		off += Vector3(sin(clock * 71.0 + i), cos(clock * 63.0 + i), 0) * 0.012 * float(t > POSE) * (1.0 + 2.5 * aura)
		var back_ := 1.0 - fall; var W := cam.basis * Basis.from_euler(Vector3(rx, ry, rz) * back_) * cam.basis.inverse(); var cutv: Vector2 = LINES[i]; var open := (0.05 * _e(0.0, 0.04, sl) + 0.42 * (1.0 - exp(-maxf(0.0, sl) * 3.2))) * back_ if sl > 0.0 else 0.0
		for h in 2:
			var s := 1.0 if h else -1.0; var nn := Vector3(cutv.x, -cutv.y, 0); var along := Vector3(cutv.y, cutv.x, 0); var spin := Basis(cam.basis.z, s * 0.55 * open) * Basis(cam.basis.x, s * 0.9 * open * (1.0 if i % 2 else -1.0)); var q: MeshInstance3D = halves[i * 2 + h]
			q.transform = Transform3D(spin * W * F.basis, F.origin + off * back_ + cam.basis * (nn * s * open + along * s * open * 0.55) + cam.basis.z * (0.02 * h + 0.03 * i)); var key := "half%d" % (i * 2 + h)
			_put(key, "n", cutv); _put(key, "thread", _e(POSE - 0.1, POSE + 0.2, t) * (0.55 + 0.45 * aura) * back_ if sl < 0.0 else 0.0); _put(key, "hot", exp(-sl * 2.6) if sl >= 0.0 else 0.0); _put(key, "flash", fl * 0.8); _put(key, "lit", k * back_); _put(key, "stark", (1.0 - _e(0.05, 0.22, sl)) * float(sl >= 0.0)); _put(key, "burn", _e(SNAP - 0.55, SNAP, t) if victims[i].dies else 0.0)
	# --- water
	var there := _e(TOUCH - 0.02, TOUCH + 0.02, t) * (1.0 - gone); var reach := (t - TOUCH) * 5.2 if t < SNAP else 8.0 * (1.0 - _e(SNAP, SNAP + 0.55, t)); var c := Vector2(0, pts[0].z) if t < SNAP else Vector2(at.x, at.z); var R := PackedVector4Array([Vector4(0, pts[0].z, TOUCH, 1.3)])
	for i in 2:
		var q := start.lerp(pts[0], (i + 1) / 2.0); R.append(Vector4(q.x + (0.1 if i % 2 else -0.1), q.z, STEPS[i], 0.8))
	R.append(Vector4(pts[7].x, pts[7].z, starts[6] + 0.08, 1.2)); R.append(Vector4(0, -0.1, STOP, 1.1)); R.append(Vector4(0, -0.1, SNAP - 0.02, 1.6)); R.append(Vector4(0, 0, 99, 0)); R.append(Vector4(0, 0, 99, 0))
	for kv in [["t", t], ["dim", 1.0 if t > TOUCH else 0.0], ["plate", 1.0 if t > TOUCH else 0.0], ["reach", reach], ["from", c], ["rise", _e(TOUCH + 0.25, STOP, t)], ["aura", aura], ["rip", R], ["man", Vector4(at.x, at.z, 1.35, float(man.visible) * (1.0 - gone) * _e(OUT, OUT + 0.3, t))]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	if there <= 0.0 and t > SNAP: floor_mat.set_shader_parameter("dim", 0.0)
	# --- the lines he leaves
	_put("cut", "t", t); _put("cut", "wait", (1.0 - 0.45 * _e(POSE, HOLD, t)) * (1.0 - _e(SLICE - 0.02, SLICE + 0.02, t))); _put("cut", "flare", float(t >= CLICK) * exp(-(t - CLICK) * 12.0) * 0.5); (mats["cut_node"] as Node3D).visible = t > GO and t < SLICE + 0.05
	_put("swipe", "t", t); (mats["swipe_node"] as Node3D).visible = t > GO and t < POSE + 0.4
	for kv in [["t", t], ["born", SNAP - 0.01], ["heat", 0.85], ["force", 1.05]]: _put("splash", kv[0], kv[1])
	(mats["splash_node"] as Node3D).visible = t > SNAP - 0.02
	# --- leaves: their own time stops when he moves
	var lt := minf(t, GO) * 1.0 + 0.06 * maxf(0.0, minf(t, SLICE) - GO); _put("leaf", "lt", lt); _put("leaf", "amount", _e(0.3, 2.2, t)); _put("leaf", "man", at); _put("leaf", "orbit", aura if t < SLICE else _e(0.0, WAIT, held)); _put("leaf", "turn", held * 1.6 + held * held * 0.5); _put("leaf", "split", sl if sl > 0.0 else -1.0); _put("leaf", "gust", 0.5); _put("leaf", "fade", 1.0 - _e(SNAP, SNAP + 0.8, t)); (mats["leaf_node"] as Node3D).visible = t > 0.3
	var one: Node3D = mats["one_node"]; var u := t / TOUCH; one.visible = t < TOUCH + 0.5; one.scale = Vector3.ONE * 0.42; one.position = Vector3(sin(u * 5.2) * 0.9 * (1.0 - u) if u < 1.0 else 0.0, maxf(0.03, 5.0 * (1.0 - u)), pts[0].z - 0.5 * maxf(0.0, 1.0 - u)); one.rotation = Vector3(-PI * 0.5 + (1.0 - minf(u, 1.0)) * 2.4 * cos(u * 6.0), 0.6, (1.0 - minf(u, 1.0)) * 3.0)
	_put("reed", "t", clock if t < GO else GO + held); _put("reed", "grow", _e(TOUCH + 0.5, STOP, t) * (1.0 - gone)); _put("reed", "wind", 1.0 if t < GO else 0.6 + aura); _put("reed", "cut", sl if sl > 0.0 else -1.0); _put("reed", "light", 0.7 + aura); (mats["reed_node"] as Node3D).visible = t > TOUCH + 0.5 and not (sl > 0.0 and sl < 0.12)
	_show_ring(at + Vector3(0.15, 1.15, 0.5))
	# --- the table comes apart
	var cutting := t >= SLICE and t < SNAP + 0.10; back.set_shader_parameter("cut", cutting)
	if cutting:
		var vs := cam.get_viewport().get_visible_rect().size; var L := PackedVector4Array(); var S := PackedFloat32Array()
		for i in 7:
			var a := cam.unproject_position(pts[i]) / vs.y; var b := cam.unproject_position(pts[i + 1]) / vs.y; var d := (b - a).normalized(); L.append(Vector4(a.x, a.y, d.x, d.y)); var k := sl - 0.012 * i
			S.append((1.0 if i % 2 else -1.0) * [0.040, 0.030, 0.046, 0.026, 0.036, 0.022, 0.056][i] * (0.35 * _e(0.0, 0.05, k) + 0.65 * (1.0 - exp(-maxf(0.0, k) * 2.6))) * (1.0 - _e(SNAP - 0.09, SNAP, t)))
		back.set_shader_parameter("asp", vs.x / vs.y); back.set_shader_parameter("ln", L); back.set_shader_parameter("slip", S); back.set_shader_parameter("edge", exp(-sl * 1.5) * (1.0 - _e(SNAP - 0.05, SNAP + 0.05, t))); back.set_shader_parameter("grey", 1.0 - _e(0.05, 0.22, sl))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.045 * _e(POSE, HOLD, t) * (1.0 - _e(SLICE, SLICE + 0.12, t)) - 0.05 * aura)
	# --- once. Only recorded sounds in this move (the owner's): the ones made by code sounded like a toy next to them. He walks in silence.
	_once(0.02, "w", func(): cue.emit("ronin_domain", 1.0, 1.0)) # its peak is the moment the leaf touches the water
	_once(STOP - 0.05, "lift", func(): shake.emit(0.35)); _once(STOP + 0.06, "draw", func(): cue.emit("steel_scrape", 0.6, 1.35)); _once(GO - 0.16, "breath", func(): if not clean: cue.emit("slash_wind", 0.55, 1.25))
	for i in 7: _once(starts[i], "d%d" % i, func(): if not clean: cue.emit(["slash_quick", "slash_sharp", "slash_short", "slash_crisp", "slash_short", "slash_metal", "slash_impact"][i], [0.6, 0.6, 0.65, 0.65, 0.7, 0.7, 1.0][i], [1.0, 1.08, 1.0, 1.12, 1.18, 1.15, 0.95][i])) # seven lines, seven blades; the last one is the heavy one
	for i in 7: _once(starts[i] + 0.001, "k%d" % i, func(): shake.emit(0.30 + (0.3 if i == 6 else 0.0)))
	if clean:
		_once(starts[0] - 0.02, "dash", func(): cue.emit("ronin_dash", 1.0, 0.9)); _once(starts[6] - 0.06, "last", func(): cue.emit("slash_impact", 1.0, 0.95))
	else:
		for i in [0, 3]: _once(starts[i] - 0.02, "dash%d" % i, func(): cue.emit("ronin_dash", 0.7, 0.96 + 0.03 * i))
	_once(POSE - 0.12, "wake", func(): if not clean: cue.emit("slash_wind", 0.45, 0.8)); _once(SHEATH + 0.05, "sheath", func(): if not clean: cue.emit("steel_scrape", 0.4, 0.9)); _once(HOLD - 0.32, "slide", func(): cue.emit("ronin_slide", 0.8, 1.0))
	_once(CLICK, "click", func(): cue.emit("ronin_click", 1.15, 1.0)); _once(SLICE, "slice", func(): cue.emit("ronin_tear", 1.1, 1.0); shake.emit(0.35))
	_once(SNAP + 0.02, "blow", func(): hit.emit()); _once(SNAP, "snap", func(): cue.emit("blade_ground", 1.0, 0.9); cue.emit("shock_debris", 0.9 if not clean else 0.45, 0.9); shake.emit(1.3); land.emit())
