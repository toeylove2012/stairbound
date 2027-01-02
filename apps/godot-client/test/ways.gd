extends Node
# -- --ways : every place on the main menu is pressed with a real finger and leads to its room; nothing lies over anything else. --ways=film: from the start of the game to the menu and once through it, to be filmed
var main: Node; var bad := 0
func _w(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func _tap(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = main.pages.box.get_global_transform_with_canvas() * at; e.global_position = e.position; Input.parse_input_event(e); await _w(0.08)
func _mid(n: String) -> Vector2: var b: Control = main.pages.box.get_node(n); return b.position + b.size * 0.5
func _ready() -> void:
	var F := "user://save_ways.json"; DirAccess.remove_absolute(F); Save.open(F); Save.open_all(); Save.s.gold = 640; Save.s.packs = 3; Save.s.dust = 2100; A.th = true
	if main.arg.ways == "film": await _film(); get_tree().quit(); return
	var own: Array = Save.s.deckList.duplicate(true); Save.s.deckList[0].name = "Starter Swordsman"; Save.s.deckList[1].name = "Swordsman my way"; Save.heal() # an old save: the ready deck gets the new name of its class, a name of the player's own stays
	if Save.s.deckList[0].name != "Starter " + str(A.data.heroes[Save.s.deckList[0].classId].name) or Save.s.deckList[1].name != "Swordsman my way": bad += 1; print("WAYS wrong: old deck names ", Save.s.deckList[0].name, " / ", Save.s.deckList[1].name)
	for st in ["Balanced ", "Aggro ", "Control ", "Custom "]:
		Save.s.deckList[0].name = st + "Archer"; Save.heal()
		if Save.s.deckList[0].name != st + str(A.data.heroes[Save.s.deckList[0].classId].name): bad += 1; print("WAYS wrong: ", Save.s.deckList[0].name)
	Save.s.deckList = own
	A.tune = false; await main._menu(); await _w(0.3); var spots: Array = main.pages.box.get_children().filter(func(c): return c is Button)
	if spots.size() != 8: bad += 1; print("WAYS places ", spots.size())
	for i in spots.size():
		if not Rect2(0, 0, 1600, 900).encloses(Rect2(spots[i].position, spots[i].size)): bad += 1; print("WAYS outside ", spots[i].name)
		if minf(spots[i].size.x, spots[i].size.y) < 80: bad += 1; print("WAYS small ", spots[i].name)
		for j in i:
			if Rect2(spots[i].position, spots[i].size).intersects(Rect2(spots[j].position, spots[j].size)): bad += 1; print("WAYS one over the other ", spots[i].name, " ", spots[j].name)
	for n in spots.map(func(c): return str(c.name)):
		await main._menu(); await _w(0.15); var was: Control = main.ui; await _tap(_mid(n)); var t := Time.get_ticks_msec()
		if n == "wheel": await _w(0.2); (print("WAYS wheel") if main.pages.box.has_node("drawer") else _no(n)); await _tap(Vector2(300, 450)); await _w(0.2); (_no("wheel does not shut") if main.pages.box.has_node("drawer") else null); continue
		while is_instance_valid(was) and main.ui == was and Time.get_ticks_msec() - t < 6000: await get_tree().process_frame
		if main.ui == was or main.ui == null: _no(n)
		else: print("WAYS ", n); await _w(0.8)
	var P: Pages = main.pages; for k in A._pics.keys(): (A._pics.erase(k) if str(k).begins_with("ui/") or str(k).begins_with("ow/") else null) # two quick taps: the page asked for last stays, the slower one before it does not come after it
	Road.heroes(P); P.goal = ""; P.backs(); await _w(3.0)
	if not P.box.find_children("*", "Label", true, false).any(func(x): return x.text.contains(A.L("In use", "ใช้อยู่"))): _no("an older page covers the newer one")
	await main._menu(); var th: bool = A.th; main._wheel(); await _w(0.2); await _tap(Vector2(1380, 166)); await _w(0.8)
	if A.th == th or not main.pages.box.has_node("drawer"): _no("language")
	await main._menu(); await _w(0.2); var r: Rest = main.pages.box.get_node("rest"); r.idle = Rest.AFTER + 1.0; await _w(2.0) # at rest: only the painting and the name; the first touch wakes it and presses nothing
	if not r.on or main.pages.box.get_node("go").modulate.a > 0.01 or main.logo.scale.x < 0.99: _no("no rest")
	var ui: Control = main.ui; await _tap(_mid("go")); await _w(1.0)
	if r.on or main.ui != ui or main.pages.box.get_node("go").modulate.a < 0.99 or main.logo.position.distance_to(r.p0) > 1.0: _no("rest does not wake")
	await _tap(_mid("go")); await _w(1.5); (_no("after the rest") if main.ui == ui else null)
	# the language of the voices is its own choice, and it is English until somebody chooses
	var v0: bool = A.say_th; A.th = true; A.say_th = false; await main._menu(); main._wheel(); var said: String = A._told_as("tale_1_say")[0]; var card_: String = A._line_of("lord_nameless_ronin", "play"); var vb: Button = main.pages.box.find_child("spoken", true, false)
	if not "_en_" in said or "_th_" in card_ or vb == null: _no("Thai words bring Thai voices %s %s" % [said, card_])
	else:
		vb.pressed.emit(); await _w(0.3)
		if not A.say_th or not A.th or not "_th_" in A._told_as("tale_1_say")[0] or not "_th_" in A._line_of("lord_nameless_ronin", "play"): _no("the voices cannot be chosen")
	A.hush(); A.say_th = v0
	A.th = th; A.save(); print("WAYS DONE bad ", bad); get_tree().quit()
func _no(n: String) -> void: bad += 1; print("WAYS leads nowhere ", n)
func _film() -> void:
	A.tune = true; A.sfx = true; var T := Title.open(main)
	while is_instance_valid(T): await get_tree().process_frame
	await _n(3.0); main.pages.box.get_node("rest").sleep(); await _n(4.5); main.pages.box.get_node("rest").wake(); await _n(1.6); main._wheel(); await _n(1.4); main.pages.box.get_node("drawer").queue_free(); await _n(0.6); main.pages.play(); await _n(2.0)
func _n(t: float) -> void: await get_tree().create_timer(t).timeout
