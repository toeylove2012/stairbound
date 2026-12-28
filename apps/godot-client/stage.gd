class_name Stage
extends Node3D
# The 3D stage of the big moves. While one plays, the whole table is a picture at the far end of the stage and the move stands in front of it;
# otherwise the table is drawn directly and none of this costs anything. A move is written for three enemies in the middle: the row makes room for that.
const FILMS := {"samurai": ["judgement", "pool"], "lastcut": ["last_cut", "pass"], "flambe": ["flambe", "floor"],
	"banquet": ["banquet", "f_banquet"], "prism": ["prism", "f_prism"], "kaleido": ["kaleido", "f_kaleido"], "symphony": ["symphony", "f_symphony"], "punch": ["punch", "f_punch"], "fireball": ["fireball", "f_fireball"], "vortex": ["vortex", "f_vortex"], "eightfold": ["eightfold", "f_eightfold"],
	"candle": ["candle", "f_candle"], "ifrit": ["ifrit", "f_ifrit"], "nightfall": ["nightfall", "f_nightfall"], "thorns": ["thorns", "f_thorns"], "lake": ["lake", "f_lake"], "measures": ["measures", "f_measures"], "minute": ["minute", "f_minute"]} # `film` of a skill in cards.json, or of a card below -> file in moves/, its floor
const CARDS := {"chf_last_cut": "lastcut", "chf_flambe_for_everyone": "flambe", "chf_grand_banquet": "banquet", "gls_white_light_prism": "prism", "gls_grand_kaleidoscope": "kaleido", "cnd_midnight_symphony": "symphony", "sig_all_in_punch": "punch", "mg_fire_ball": "fireball", "sig_four_element_vortex": "vortex", "th_eightfold_slash": "eightfold",
	"lord_lord_of_the_last_candle": "candle", "lord_ifrit": "ifrit", "lord_blade_of_nightfall": "nightfall", "lord_thorn_lich": "thorns", "clk_queen_of_the_stopped_lake": "lake", "gls_master_of_measures": "measures", "clk_minute_hand_duelist": "minute"} # cards that are a big move when they are played
const ONE := {"punch": 300.0, "eightfold": 300.0, "measures": 260.0, "minute": 250.0} # moves for one target: how far the others step aside
const MANY := ["vortex", "thorns"] # single bolts, one after another, each with its own target
const FROST := ["kaleido", "lake"] # these freeze; they play even if nobody is hurt
const SLOT_X := [642.0, 800.0, 958.0]
var m: Match; var cam: Camera3D; var view: SubViewport; var back: ShaderMaterial; var env: Environment; var floor_: ColorRect; var snap: SubViewport; var move: BigMove; var made := {}; var on := false; var slots := {}; var caster: Unit; var res := 1.0; var who_ := 0 # the side that casts
var vs := 1 # the side that is hit
var amt := 3 # the damage of the first blow
var aim_hero := false # the one target is the Hero himself
static func films(id: String, d: Dictionary) -> Array: # the big moves a card can show
	var l: Array = (d.get("titan") if d.get("titan") else []).map(func(x): return x.get("film", "")).filter(func(x): return FILMS.has(x))
	if made_for(id):
		l.append(CARDS[id])
	return l
static func made_for(id: String) -> bool: return CARDS.has(id) and ResourceLoader.exists("res://moves/%s.gd" % FILMS[CARDS[id]][0]) # a move that is not made yet: the card is played the ordinary way
func setup(m_: Match) -> void:
	m = m_; visible = false; res = clampf(900.0 / get_window().size.y, 0.6, 1.0) if OS.has_feature("mobile") else 1.0
	var we := WorldEnvironment.new(); env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = A.DARK; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_strength = 1.0; env.glow_bloom = 0.0; env.glow_hdr_threshold = 0.86; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN; we.environment = env; add_child(we)
	cam = Camera3D.new(); var pitch := deg_to_rad(50.0); cam.position = Vector3(0, 0, 1.12) + Vector3(0, sin(pitch), cos(pitch)) * 15.0; cam.rotation.x = -pitch; cam.near = 1.0; cam.far = 60.0; add_child(cam)
	view = SubViewport.new(); view.size_2d_override_stretch = true; view.disable_3d = true; view.gui_disable_input = true; view.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(view)
	var b := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(130, 60); b.mesh = q; back = ShaderMaterial.new(); back.shader = load("res://shaders/back.gdshader"); back.set_shader_parameter("pic", view.get_texture()); back.render_priority = -100; b.material_override = back; b.position = Vector3(0, 0, -55); cam.add_child(b)
	floor_ = ColorRect.new(); floor_.position = Vector2(-400, -100); floor_.size = Vector2(2400, 1100); floor_.mouse_filter = Control.MOUSE_FILTER_IGNORE; floor_.visible = false; m.root.add_child(floor_); m.root.move_child(floor_, m.low.get_index() + 1)
	snap = SubViewport.new(); snap.size = Vector2i(1440, 460); snap.size_2d_override = Vector2i(720, 230); snap.size_2d_override_stretch = true; snap.transparent_bg = true; snap.disable_3d = true; snap.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(snap); get_viewport().disable_3d = true
func _get_move(film: String, side: int) -> BigMove:
	var key := "%s%d" % [film, side]
	if made.has(key): return made[key]
	_size(); var v: BigMove = load("res://moves/%s.gd" % FILMS[film][0]).new(); v.back = back
	if film == "samurai":
		v.set("row", Match.ROW[1 - side]); v.set("hero_y", (m.hero[1 - side].home as Vector2).y); v.set("mid_y", Match.MID + (12.0 if side == 0 else -12.0)); v.set("from_y", Match.ROW[side])
		if side == 1: v.set("face", 0.0)
	v.hero_px = m.hero[1 - side].home; v.row_y = Match.ROW[1 - side]; v.side_ = side
	add_child(v); v.setup(cam, load("res://art/noise.png"), FILMS[film][1]); made[key] = v; v.cue.connect(A.sound); v.shake.connect(func(p: float): m.shake = maxf(m.shake, p * 0.8)); v.land.connect(_jump)
	for i in 8: v._put("half%d" % i, "trim", 0.5)
	return v
func _size() -> void:
	var s := get_viewport().get_visible_rect().size; view.size = Vector2i(Vector2(get_window().size) * res); view.size_2d_override = Vector2i(s); var f := rad_to_deg(2.0 * atan(s.y * 0.5 / 1679.0)); cam.set_meta("fov", f); cam.fov = f
func _open() -> void:
	_size(); on = true; visible = true; get_viewport().disable_3d = false; get_viewport().scaling_3d_scale = res; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; cam.current = true; m.root.reparent(view, false); m.fx.reparent(m, false); floor_.visible = true; floor_.material = move.floor_mat
func _shut() -> void:
	on = false; visible = false; m.root.reparent(m, false); m.move_child(m.root, 0); m.fx.reparent(m.root, false); m.fx.position = Vector2.ZERO; view.render_target_update_mode = SubViewport.UPDATE_DISABLED; floor_.visible = false; get_viewport().scaling_3d_scale = 1.0; get_viewport().disable_3d = true
	for u in m.units.values(): u.par("lightup", Vector3.ZERO); u.par("dark", 0.0); u.visible = true; u.modulate.a = 0.8 if SB.T(u.state.get("stealth")) else 1.0
	for s in 2: m.hero[s].node.visible = true
	caster = null; m.hand_l.modulate = Color.WHITE
# who is lifted out of the row: the three in the middle; everybody makes room
func _seat(row: Array, target = null, gap := 330.0) -> void:
	slots.clear()
	if target: # one is taken: he keeps the middle place, the others step to both sides of the block
		var k := row.find(target); slots[1] = target; target.home.x = 800.0; m._to(target, "position", target.home, 0.22); var sides := [row.slice(0, k), row.slice(k + 1)]
		for s in 2:
			var g_: Array = sides[s]; var w := minf(130.0, 330.0 / maxf(1, g_.size()))
			for i in g_.size(): var q := (g_.size() - 1 - i) if s == 0 else i; g_[i].home.x = 800.0 + (-1.0 if s == 0 else 1.0) * (gap + q * w); m._to(g_[i], "position", g_[i].home, 0.3)
		return
	var n := row.size(); var a := maxi(0, (n - 3) / 2) if n > 3 else 0
	for i in n:
		var s: int = i - a if n > 2 else (1 if n == 1 else i * 2); var x: float = 800.0 + (s - 1) * 158.0; row[i].home.x = x; m._to(row[i], "position", row[i].home, 0.22)
		if s >= 0 and s < 3: slots[s] = row[i]
func _take(dies: Dictionary) -> void:
	for c in snap.get_children(): c.queue_free()
	var list := []
	for i in 3:
		var u: Unit = slots.get(i); list.append({"px": u.home if u else Vector2(800, 400), "dies": u != null and dies.has(u.uid), "there": u != null})
		if u: var c := Unit.make(u.state, m.g.cards); c.hp_l.text = u.hp_l.text; snap.add_child(c); c.position = Vector2(90 + 180 * i, 115)
	if aim_hero: list[1] = {"px": m.hero[vs].home, "dies": false, "there": true}
	var clip := Control.new(); clip.position = Vector2(540, 0); clip.size = Vector2(180, 230); clip.clip_contents = true; snap.add_child(clip); var h: Node2D = m.hero[vs].node.duplicate(4); h.position = Vector2(90, 115); clip.add_child(h) # the Hero, for moves that show him
	snap.render_target_update_mode = SubViewport.UPDATE_ONCE; move.take(list, snap.get_texture())
# the whole move; `blow` is called at the moment everybody is hit
func play(film: String, side: int, who, dies: Dictionary, blow: Callable, refs := []) -> void:
	who_ = side; vs = 1 - side; aim_hero = false; var one = null
	if ONE.has(film) and refs.size():
		aim_hero = refs[0].kind == "hero"
		one = null if aim_hero else m.units.get(refs[0].uid)
		vs = refs[0].side if aim_hero else (one.side if one else 1 - side)
	move = _get_move(film, side); caster = m.units.get(who); var row := m.order(vs); move.cell = 3 if aim_hero else 1; move.bites = refs.size() > 0; move.amt = amt
	if film == "lastcut":
		for u in row:
			if dies.has(u.uid):
				one = u
	if aim_hero: slots.clear()
	else: _seat(row, one, ONE.get(film, 330.0))
	move.shots = refs.map(func(r): return m.units[r.uid].home if r.kind == "minion" and m.units.has(r.uid) else m.pos(r))
	await m.wait(0.24)
	if caster and film == "samurai": move.set("from_x", caster.home.x)
	move.from_px = caster.home if caster else m.hero[side].home
	_take(dies); _open(); move.wait = 2.6 if side == 0 and not m.auto else 0.35; _connect(film, blow); move.play(); await move.done
	if not is_inside_tree(): return
	_shut()
	for u in row: # whoever the move has cut apart does not burn a second time
		if is_instance_valid(u) and dies.has(u.uid) and slots.values().has(u): u.visible = false; u.set_meta("gone", true)
	m._row(vs)
# `blow` takes who is hit now: one of them, or null for all who are left
func _connect(film: String, blow: Callable) -> void:
	for s in [move.hit, move.hit_hero, move.hit_one]:
		for c in s.get_connections(): s.disconnect(c.callable)
	match film:
		"lastcut": move.hit_hero.connect(func(_n): blow.call(null))
		"flambe": move.hit_one.connect(func(i): blow.call(slots[i] if slots.has(i) else null, i == 2))
		"vortex", "thorns": move.hit_one.connect(func(i): blow.call(i))
		_: move.hit.connect(func(): blow.call(null))
func tap() -> void:
	if on and move:
		move.tap()
func _jump() -> void:
	for u in m.units.values():
		if u.dead or not u.visible: continue
		var h := 18.0 if u.side == 0 else 11.0; var tw := create_tween(); tw.tween_interval(absf(u.home.x - 800.0) * 0.00018); tw.tween_property(u, "position", u.home + Vector2(0, -h), 0.09).set_ease(Tween.EASE_OUT); tw.parallel().tween_property(u, "rotation", 0.05 if u.home.x > 800.0 else -0.05, 0.09); tw.tween_property(u, "position", u.home, 0.13).set_ease(Tween.EASE_IN); tw.parallel().tween_property(u, "rotation", 0.0, 0.13)
func _process(_dt: float) -> void:
	if not on: return
	var o: Vector2 = m.root.position - (get_viewport().get_visible_rect().size - Vector2(1600, 900)) * 0.5; cam.h_offset = -o.x / 112.0; cam.v_offset = o.y / 112.0; m.fx.position = m.root.position
	for s in slots:
		if is_instance_valid(slots[s]):
			slots[s].visible = not (move.t >= 0.0 and move.holds(s))
	m.hero[vs].node.visible = not (move.t >= 0.0 and move.has_method("holds_hero") and move.holds_hero())
	for u in m.units.values():
		if u.side == vs and not slots.values().has(u): u.modulate.a = 1.0 - move.alone if move.t >= 0.0 else 1.0
	for u in m.units.values(): u.par("lightup", move.tint_ * move.light * (1.0 if u.side == 1 else 0.55)); u.par("dark", move.dark)
	m.hand_l.modulate = Color.WHITE.lerp(Color(0.34, 0.26, 0.3), move.dark if move.t >= 0.0 else 0.0)
	if caster and is_instance_valid(caster): caster.modulate = Color.WHITE.lerp(Color(0.35, 0.28, 0.32), move.dark if move.away and move.t >= 0.0 else 0.0)
# every shader of a move is used once behind the curtain, so that nothing is compiled while it plays
func warm(film: String, sides := [0]) -> void:
	for side in sides:
		who_ = side; move = _get_move(film, side); slots.clear(); _open(); move.take([{"px": Vector2(642, 364), "dies": true, "there": true}, {"px": Vector2(800, 364), "dies": false, "there": true}, {"px": Vector2(958, 364), "dies": false, "there": true}], snap.get_texture()); move.visible = true; move.speed = 0.0; move.muted = true
		for s in move.warm_at:
			move.t = s; move.apply()
			for i in 2: await get_tree().process_frame
		move.rest(); move.muted = false; move.speed = 1.0; _shut()
