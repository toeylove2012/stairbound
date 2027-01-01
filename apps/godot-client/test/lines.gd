extends Node
# -- --lines : spoken lines. Table and files fit; who is played from the hand speaks, a called copy does not; one mouth at a time; the music steps back and returns; a card without lines keeps its sounds.
var main: Node
func _ready() -> void:
	var bad := 0; var n := 0
	for id in A.LINES:
		if not A.data.cards.has(id): bad += 1; print("LINES nobody ", id)
		for k in A.LINES[id]:
			n += 1
			if not OS.has_feature("web") and not ResourceLoader.exists("res://lines/%s.mp3" % A.LINES[id][k]): bad += 1; print("LINES no file ", A.LINES[id][k])
	print("LINES minions %d lines %d bad %d" % [A.LINES.size(), n, bad])
	if A.LINES.is_empty(): print("LINES DONE bad ", bad); get_tree().quit(); return
	if OS.has_feature("web"): # there they come over the net when a card is drawn: three clips of two minions, then one is said to its end
		A.sfx = true; var two: Array = A.LINES.keys().slice(0, 2)
		for id in two: A.bring_lines(id)
		var w := Time.get_ticks_msec()
		while A._lines.size() < 6 and Time.get_ticks_msec() - w < 20000: await get_tree().process_frame
		var ok := A.line(two[1], "play"); var from := Time.get_ticks_msec()
		while is_instance_valid(A._mouth) and A._mouth.playing and Time.get_ticks_msec() - from < 9000: await get_tree().process_frame
		print("LINES DONE web here ", A._lines.size(), " of 6 said ", ok, " for ", Time.get_ticks_msec() - from, " ms bad ", 0 if ok and A._lines.size() == 6 else 1); return
	A.sfx = true; A.tune = true; main.me = "swordsman"; main.foe = "archer"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var id: String = ([A.LINES.keys()[0]] + A.LINES.keys().filter(func(k): return A.LINES[k].size() >= 3))[-1]; await A.want(CardFace.pics(g.cards[id])); A.music("battle"); await get_tree().create_timer(1.5).timeout
	var loud: float = A._band.volume_db; var me: Dictionary = g.players[0]; me.hand = [SB.mk(g, id)]; me.mana = 10; me.board = []; g.players[1].board = []; g.active = 0; m.busy = false; m.sync(); m._sync_hand()
	print("LINES ready ", Time.get_ticks_msec()); m.do(func(): return SB.playCard(g, 0, 0, null)); var said := false; var low := 0.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 9000:
		await get_tree().process_frame; said = said or A._mouth_of == "play"; low = minf(low, A._band.volume_db if is_instance_valid(A._band) else 0.0)
	while is_instance_valid(A._mouth) and A._mouth.playing: await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	print("LINES at ", Time.get_ticks_msec())
	if not said: bad += 1; print("LINES silent when played")
	if low > loud - 3.0 or absf(A._band.volume_db - loud) > 1.0: bad += 1; print("LINES music ", loud, " ", low, " ", A._band.volume_db)
	A._mouth_of = ""; m._greet(id); await get_tree().create_timer(0.5).timeout
	if A._mouth_of != "": bad += 1; print("LINES a called copy spoke")
	A._told = {}
	if not A.line(id, "play") or A.line(id, "attack"): bad += 1; print("LINES two at once")
	# the pace of AUTO and the bot (the owner, 1 Jan 2027: everything ran into each other): who has just come is heard, others wait, double speed is for legends
	var low_id := ""; var great := ""
	for k in A.LINES: if CardFace.rarity(A.data.cards[k], k) == "legend": great = k
	for k in A.LINES: if CardFace.rarity(A.data.cards[k], k) != "legend": low_id = k
	A._told = {}; _hush()
	var from := Time.get_ticks_msec(); await m._pause(); var still := Time.get_ticks_msec() - from
	if still < 400: bad += 1; print("LINES no breath ", still)
	A._told = {}; A._hushed = -99999.0; A.bot = false; A.line(low_id, "play"); from = Time.get_ticks_msec(); await m._pause(); var heard := Time.get_ticks_msec() - from
	if heard < still + 300 or heard > 4000: bad += 1; print("LINES not waited for ", heard, " ", still)
	_hush(); A._told = {}; A.line(low_id, "play")
	if A._may(low_id, "play") or A._may(low_id, "death") or not A._may(great, "play"): bad += 1; print("LINES who may cut in")
	_hush(); var v: float = A.speed; A.speed = 2.0
	if A._may(low_id, "play") or not A._may(great, "play"): bad += 1; print("LINES double speed")
	A.speed = v; print("LINES pace silent ", still, " ms, spoken ", heard, " ms")
	print("LINES DONE bad ", bad); get_tree().quit()
func _hush() -> void:
	if is_instance_valid(A._mouth): A._mouth.stop(); A._mouth.queue_free()
	A._mouth = null; A._mouth_of = ""; A._hushed = -99999.0
