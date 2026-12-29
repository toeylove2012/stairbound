extends Node
# -- --fx : every minion and every spell has an effect of its own, made of things that exist, and a blow on one stays off its neighbours. --fx=pics [--out=] also makes the sheets to look at.
var main: Node
const MARKS := ["cut", "twin", "cross", "moon", "spin", "flurry", "dice", "claw", "bite", "smash", "fist", "thrust", "spears", "bounce", "charge", "dive", "ghost", "flame", "ice", "bolt", "gust", "ray", "pillar", "void", "shot", "arrow", "splash", "gas", "vine", "sound", "clock", "glass", "spikes", "seal"]
func _parts(o: Dictionary) -> Array: return [o.get("hit"), o.get("cast"), o.get("sign")].filter(func(x): return x != null)
func _ready() -> void:
	var C: Dictionary = A.data.cards; var bad := 0; var seen := {}; var ids := C.keys().filter(func(k): return C[k].type != "quest"); var many := {"minion": 0, "spell": 0}
	for k in ids:
		var o := Vfx.of(k); var ty: String = C[k].type; many[ty] = many.get(ty, 0) + 1
		if o.is_empty() or (ty in ["minion", "weapon"] and not o.has("hit")) or (ty == "spell" and not o.has("cast") and not o.has("sign")): bad += 1; print("FX none: ", k)
		var l: String = Vfx.lines.get(k, "")
		if seen.has(l): bad += 1; print("FX same: ", k, " = ", seen[l])
		seen[l] = k
	for k in Vfx.lines:
		for p in _parts(Vfx.of(k)):
			for th in [p.get("chip", ""), p.get("thing", ""), Vfx.of(k).get("shot", "")]:
				if th != "" and not Vfx.THING.has(th): bad += 1; print("FX no thing: ", k, " ", th)
			if not Vfx.PAINT.has(p.paint.trim_prefix("~")) or (p.has("mark") and not p.mark in MARKS): bad += 1; print("FX no paint or mark: ", k, " ", p)
	for th in Vfx.THING:
		if Vfx.mesh(th).i.size() < 6: bad += 1; print("FX empty thing: ", th)
	print("FX minions ", many.minion, " spells ", many.spell); var worst := 0.0; var slow := 0.0
	for mk in MARKS: # one target only: neighbours stand 166 apart and are 122 wide
		for d in [1, 4, 6, 9]:
			var w := Vfx.weight(d); var n := Vfx.make(self, Vector2(300, 300), "fire", 0.38 + w * 0.06, 1, mk); n.set_process(false); n.heavy = w; n.R = Vfx.REACH[w] * Vfx.SLIM.get(mk, 1.0); n.K = n.R / 58.0; n.chip = "leaf"; n.many = mini(9, 2 + d); n.job = n.mark.bind(mk)
			for i in 12: n.t = i / 24.0; n.lay = [Vfx.Lay.new(), Vfx.Lay.new(), Vfx.Lay.new(), Vfx.Lay.new(), Vfx.Lay.new(), Vfx.Lay.new()]; var a := Time.get_ticks_usec(); n.job.call(); slow = maxf(slow, (Time.get_ticks_usec() - a) / 1000.0)
			if n.reach > 105.0 * (1.0 if w > 0 else 0.8): bad += 1; print("FX too wide: ", mk, " at ", d, " damage: ", int(n.reach), " k ", snappedf(n.reach / n.R, 0.01))
			worst = maxf(worst, n.reach); n.free()
	print("FX widest ", int(worst), " slowest picture ", snappedf(slow, 0.01), " ms"); print("FX bad ", bad)
	if main.arg.fx == "pics": await _pics(ids)
	get_tree().quit()
func _pics(ids: Array) -> void:
	var C: Dictionary = A.data.cards; var out: String = main.arg.get("out", "/tmp/gc/fx"); DirAccess.make_dir_recursive_absolute(out); (main.ui.set("visible", false) if main.ui else null)
	var list := []
	for ty in ["minion", "weapon", "location", "spell"]: list.append_array(ids.filter(func(k): return C[k].type == ty))
	list.append_array(Vfx.lines.keys().filter(func(k): return k.begins_with("power:"))); var page := 0; var each := 40
	while page * each < list.size():
		var root := ColorRect.new(); root.color = Color("a89a84"); root.size = Vector2(1600, 900); add_child(root); var fake := Match.new(); fake.low = Node2D.new(); root.add_child(fake.low); fake.fx = Node2D.new(); root.add_child(fake.fx)
		for i in mini(each, list.size() - page * each):
			var k: String = list[page * each + i]; var at := Vector2(100 + i % 8 * 200, 100 + i / 8 * 180); var o := Vfx.of(k); var d: Dictionary = C.get(k, {}); var b := ColorRect.new(); b.color = Color("4c423a"); b.size = Vector2(86, 112); b.position = at - Vector2(63, 56); root.add_child(b); root.move_child(b, 1)
			A.label(root, at + Vector2(0, 76), 13, str(d.get("name", k)), Color.WHITE, 196); var dmg: int = d.get("atk", 0) if o.has("hit") else 1; var e: Dictionary = d.get("effect", {}) if d.get("effect") else {}
			if not o.has("hit"): dmg = int(e.get("amount", 3)) if e.get("amount") != null else 3
			var x := 0.0
			if o.has("hit"): var n := Vfx.hit(fake, at + Vector2(-20, 0), o.hit, dmg, Vector2(0.3, -1).normalized(), false, 0.8); n.t = 0.125; n.set_process(false); x = 66.0; (n.thing(o.shot, Vector2(), 1.0) if false else null)
			if o.has("cast"): var n := Vfx.hit(fake, at + Vector2(x - 20 if x == 0.0 else 66, 0), o.cast, dmg if x == 0.0 else 2, Vector2(0.3, -1).normalized(), false, 0.8); n.t = 0.125; n.set_process(false)
			var th: String = o.get("cast", {}).get("thing", o.get("shot", ""))
			if th != "": var q := Vfx.make(fake.fx, at + Vector2(70, 52), o.get("cast", o.get("hit")).paint, 1.0, 20); q.set_process(false); q.job = func(): q.thing(th, Vector2.ZERO, 14.0)
			if o.has("sign"): Vfx.sign_(fake, at + Vector2(66 if x > 0.0 or o.has("cast") else -20, 0), o.sign.thing, o.sign.paint, 20.0 if x > 0.0 else 30.0); var q: Vfx = fake.fx.get_child(-1); q.t = 0.3; q.set_process(false)
		for i in 4: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/fx_%d.png" % [out, page]); root.queue_free(); fake.free(); page += 1
	print("FX sheets ", page)
