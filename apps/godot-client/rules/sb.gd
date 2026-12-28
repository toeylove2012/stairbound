# MADE BY tools/godot-engine/js2gd.mjs FROM packages/game-engine/src. DO NOT EDIT: change the JavaScript and run it again.
class_name SB
extends RefCounted
# ---------- what JavaScript does and GDScript does another way ----------
# Mulberry32, the same numbers as rng.js. Called with true it only tells where it stands (rng.state() in JavaScript).
static func createSeededRng(s = 1) -> Variant:
	var at := [int(s) & 0xFFFFFFFF]
	return func(peek = false):
		if peek: return at[0]
		var a: int = (at[0] + 0x6D2B79F5) & 0xFFFFFFFF
		at[0] = a
		var t: int = ((a ^ (a >> 15)) * (1 | a)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
static func __rngState(r) -> Variant: return r.call(true)
static func __endNote(t, own) -> Variant:
	var l = t.substr(t.length() - 1)
	return t.substr(0, t.length() - 1) + " (" + own + ")" + l if l == "." or l == "!" else t
static func __ownWorld(i) -> Variant:
	for k in ["nv_", "mc_", "gs_", "clk_", "gls_", "chf_", "cnd_"]:
		if i.begins_with(k): return true
	return false
static func __deep(d) -> Variant: return d.duplicate(true) if d is Dictionary else null
static func __drop(d, k): d.erase(k)
# JSON gives every number as a float: whole ones become ints
static func ints(v) -> Variant:
	if v is float: return int(v) if v == floor(v) else v
	if v is Dictionary:
		for k in v: v[k] = ints(v[k])
	elif v is Array:
		for i in v.size(): v[i] = ints(v[i])
	return v
static func T(v) -> bool:
	match typeof(v):
		TYPE_NIL: return false
		TYPE_BOOL: return v
		TYPE_INT, TYPE_FLOAT: return v != 0
		TYPE_STRING: return v != ""
	return true
static func S(v) -> String:
	if v is String: return v
	if v == null: return "undefined"
	if v is float and v == floor(v): return str(int(v))
	return str(v)
static func _isnum(v) -> bool: return v is int or v is float
static func _isint(v) -> bool: return v is int or (v is float and v == floor(v))
static func _num(v) -> Variant:
	if v is String: return ints(float(v))
	return int(v) if v is bool else v
static func _eq(a, b) -> bool:
	var x := typeof(a); var y := typeof(b)
	if x == TYPE_DICTIONARY or x == TYPE_ARRAY: return is_same(a, b)
	if x == y: return a == b
	return (x == TYPE_INT or x == TYPE_FLOAT) and (y == TYPE_INT or y == TYPE_FLOAT) and a == b
static func _lt(a, b) -> bool: return a != null and b != null and a < b
static func _gt(a, b) -> bool: return a != null and b != null and a > b
static func _le(a, b) -> bool: return a != null and b != null and a <= b
static func _ge(a, b) -> bool: return a != null and b != null and a >= b
static func _at(o, k) -> Variant:
	if o is Array: return o[k] if k != null and k >= 0 and k < o.size() else null
	if o is Dictionary: return o.get(k)
	return null
static func _opt(o, k) -> Variant: return o.get(k) if o != null else null
static func _inc(o, k, d, post) -> Variant:
	var was = o[k]
	o[k] = was + d
	return was if post else was + d
static func _setk(o, k, v) -> Variant:
	o[k] = v
	return v
static func _and(a, b) -> Variant: return b if T(a) else a
static func _or(a, b) -> Variant: return a if T(a) else b
static func _nn(a, b) -> Variant: return a if a != null else b
static func _andL(a, b) -> Variant: return b.call() if T(a) else a
static func _orL(a, b) -> Variant: return a if T(a) else b.call()
static func _nnL(a, b) -> Variant: return a if a != null else b.call()
static func _arr(a) -> Variant:
	if a is Dictionary: return a.keys()
	return a.duplicate()
static func _it(a) -> Variant: return a
static func _mkset(a) -> Variant:
	var d := {}
	for x in a: d[x] = true
	return d
static func _entries(o) -> Variant:
	var r := []
	for k in o: r.append([k, o[k]])
	return r
static func _merge(l) -> Variant:
	var d := {}
	for x in l:
		if x is Dictionary: d.merge(x, true)
	return d
static func _assign(t, l) -> Variant:
	for x in l:
		if x is Dictionary: t.merge(x, true)
	return t
static func _slice(a, i, j = null) -> Variant:
	if a is String: return a.substr(i, -1 if j == null else j - i)
	return a.slice(i) if j == null else a.slice(i, j)
static func _splice(a, i, n, add) -> Variant:
	var out = a.slice(i, min(a.size(), i + n))
	for k in out.size(): a.remove_at(i)
	for k in add.size(): a.insert(i + k, add[k])
	return out
static func _index(a, v) -> int:
	if not (v is Dictionary): return a.find(v)
	for i in a.size():
		if is_same(a[i], v): return i
	return -1
static func _has(a, v) -> bool:
	if a is String: return a.contains(v)
	return a.has(v) if not (v is Dictionary) else _index(a, v) >= 0
static func _join(a, s) -> Variant: return s.join(PackedStringArray(a.map(S)))
static func _split(a, s) -> Variant: return Array(a.split(s))
static func _mina(a) -> Variant: return a.min() if a.size() else INF
static func _maxa(a) -> Variant: return a.max() if a.size() else -INF
static func _find(a, f) -> Variant:
	for x in a:
		if T(f.call(x)): return x
	return null
static func _findi(a, f) -> Variant:
	for i in a.size():
		if T(f.call(a[i], i)): return a[i]
	return null
static func _findIndex(a, f) -> int:
	for i in a.size():
		if T(f.call(a[i])): return i
	return -1
static func _findIndexi(a, f) -> int:
	for i in a.size():
		if T(f.call(a[i], i)): return i
	return -1
static func _mapi(a, f) -> Variant:
	var r := []
	for i in a.size(): r.append(f.call(a[i], i))
	return r
static func _filteri(a, f) -> Variant:
	var r := []
	for i in a.size():
		if T(f.call(a[i], i)): r.append(a[i])
	return r
static func _somei(a, f) -> bool:
	for i in a.size():
		if T(f.call(a[i], i)): return true
	return false
static func _everyi(a, f) -> bool:
	for i in a.size():
		if not T(f.call(a[i], i)): return false
	return true
static func _each(a, f):
	for x in a: f.call(x)
static func _eachi(a, f):
	for i in a.size(): f.call(a[i], i)
static func _flatMap(a, f) -> Variant:
	var r := []
	for x in a:
		var v = f.call(x)
		if v is Array: r.append_array(v)
		else: r.append(v)
	return r
static func _sort(a, f = null) -> Variant: # stable, like JavaScript (sort_custom is not)
	for i in range(1, a.size()):
		var x = a[i]; var j = i - 1
		while j >= 0 and ((f.call(a[j], x) > 0) if f != null else (a[j] > x)):
			a[j + 1] = a[j]; j -= 1
		a[j + 1] = x
	return a
static func _reverse(a) -> Variant:
	a.reverse()
	return a

static var _up = false
static func boot():
	if _up: return
	_up = true
	GAME_RULES = {"DECK_SIZE": 30, "MAX_HAND": 10, "MAX_BOARD": 7, "MAX_MANA": 10, "TURN_SECONDS": 60, "ARMOR_COUNTS_AS_DAMAGE_DEALT": true, "TURN_TIMER_PAUSES_ON_GRAVEYARD": false, "PHASE2_HP_THRESHOLD": 0.5, "TOWER_FATIGUE_CAP": 3, "JOB_CARD_COST": 2, "GOLDEN_HERO_WINS": 25, "MEMORY_MAX": 5, "LENS_MAX": 3, "ECHO_MAX": 10, "SPICE_MAX": 5, "DOMAIN_TURNS": 2, "DOMAIN_BARRIER": {"kaleido": 10, "banquet": 12}, "DOMAIN_POWER_BARRIER": {"kaleido": 4, "banquet": 7}, "DOMAIN_CHARGE": 5, "FINAL_LOOP_BASE": 6, "FINAL_LOOP_CAP": 16, "TOWER_RUN_COOLDOWN_DAYS": 7}
	ELEMENT_ADVANTAGE = {"fire": "wind", "wind": "water", "water": "fire", "holy": "shadow", "shadow": "holy"}
	ECHO_MAX = 10
	ECHO_VIOLIN = 3
	INFANTRY = "tok_bone_fiddler"
	KNIGHT = "tok_grave_cellist"
	MAGE = "tok_flute_phantom"
	MUSIC_EFFECTS = {}
	MUSIC_EFFECTS["rehearsal"] = MUSIC_EFFECTS_rehearsal
	MUSIC_EFFECTS["strings"] = MUSIC_EFFECTS_strings
	MUSIC_EFFECTS["muted"] = MUSIC_EFFECTS_muted
	MUSIC_EFFECTS["seats"] = MUSIC_EFFECTS_seats
	MUSIC_EFFECTS["sharp_note"] = MUSIC_EFFECTS_sharp_note
	MUSIC_EFFECTS["staccato"] = MUSIC_EFFECTS_staccato
	MUSIC_EFFECTS["pause"] = MUSIC_EFFECTS_pause
	MUSIC_EFFECTS["organist"] = MUSIC_EFFECTS_organist
	MUSIC_EFFECTS["first_violin"] = MUSIC_EFFECTS_first_violin
	MUSIC_EFFECTS["bellows"] = MUSIC_EFFECTS_bellows
	MUSIC_EFFECTS["choirmaster"] = MUSIC_EFFECTS_choirmaster
	MUSIC_EFFECTS["symphony"] = MUSIC_EFFECTS_symphony
	MUSIC_POWERS = {}
	MUSIC_POWERS["downbeatPower"] = MUSIC_POWERS_downbeatPower
	LENS_MAX = 3
	SPICE_MAX = 5
	DAMAGE_KINDS = _mkset(["damage", "damageAndHeal", "damageAndSummon", "damageAndMulti", "aoe", "aoeAll", "randomMulti", "randomEnemyDamage", "allInPunch", "acidVolley", "shatterArmor", "fourVortex", "looseString", "disarmTrick", "spendCrownsDmg", "spendCrownsAoE", "spendCoinsMulti", "spendCoinsAoE", "spendCoinsDmg"])
	DAMAGE_KEYS = _mkset(["shattered_dial", "smoke", "lake_queen", "thirteenth", "sudden_flare", "cobalt", "ruby", "furnace", "prism", "dice", "slice", "cleanser", "flambe", "last_cut", "banquet", "sharp_note", "staccato", "pause", "symphony"])
	KILN_EFFECTS = {}
	KILN_EFFECTS["etcher"] = KILN_EFFECTS_etcher
	KILN_EFFECTS["tempered"] = KILN_EFFECTS_tempered
	KILN_EFFECTS["sudden_flare"] = KILN_EFFECTS_sudden_flare
	KILN_EFFECTS["cobalt"] = KILN_EFFECTS_cobalt
	KILN_EFFECTS["ruby"] = KILN_EFFECTS_ruby
	KILN_EFFECTS["chime"] = KILN_EFFECTS_chime
	KILN_EFFECTS["kiln_rest"] = KILN_EFFECTS_kiln_rest
	KILN_EFFECTS["measures"] = KILN_EFFECTS_measures
	KILN_EFFECTS["juggler"] = KILN_EFFECTS_juggler
	KILN_EFFECTS["mirror"] = KILN_EFFECTS_mirror
	KILN_EFFECTS["furnace"] = KILN_EFFECTS_furnace
	KILN_EFFECTS["copyist"] = KILN_EFFECTS_copyist
	KILN_EFFECTS["giant"] = KILN_EFFECTS_giant
	KILN_EFFECTS["prism"] = KILN_EFFECTS_prism
	KILN_EFFECTS["kaleido"] = KILN_EFFECTS_kaleido
	KILN_EFFECTS["pinch"] = KILN_EFFECTS_pinch
	KILN_EFFECTS["smuggler"] = KILN_EFFECTS_smuggler
	KILN_EFFECTS["burnt"] = KILN_EFFECTS_burnt
	KILN_EFFECTS["dice"] = KILN_EFFECTS_dice
	KILN_EFFECTS["slice"] = KILN_EFFECTS_slice
	KILN_EFFECTS["cleanser"] = KILN_EFFECTS_cleanser
	KILN_EFFECTS["attendant"] = KILN_EFFECTS_attendant
	KILN_EFFECTS["moulder"] = KILN_EFFECTS_moulder
	KILN_EFFECTS["golem"] = KILN_EFFECTS_golem
	KILN_EFFECTS["grease_fire"] = KILN_EFFECTS_grease_fire
	KILN_EFFECTS["flambe"] = KILN_EFFECTS_flambe
	KILN_EFFECTS["last_cut"] = KILN_EFFECTS_last_cut
	KILN_EFFECTS["banquet"] = KILN_EFFECTS_banquet
	KILN_POWERS = {}
	KILN_POWERS["openKaleido"] = KILN_POWERS_openKaleido
	KILN_POWERS["openBanquet"] = KILN_POWERS_openBanquet
	KILN_POWERS["lensPower"] = KILN_POWERS_lensPower
	KILN_POWERS["chopPower"] = KILN_POWERS_chopPower
	MAX_HAND = 10
	MAX_BOARD = 7
	MAX_MANA = 10
	ENCH_ON = ["taunt", "shield", "charge", "rush", "lifesteal", "cleave", "poison", "stealth", "windfury", "reborn", "elusive", "dodge", "parry", "deflect"]
	ENCH_N = ["thorns", "block", "spellDmg"]
	DOMAIN_CARD = {"kaleido": "gls_grand_kaleidoscope", "banquet": "chf_grand_banquet"}
	MEMORY_MAX = 5
	CLOCKWRIGHT_EFFECTS = {}
	CLOCKWRIGHT_EFFECTS["sundial"] = CLOCKWRIGHT_EFFECTS_sundial
	CLOCKWRIGHT_EFFECTS["thief"] = CLOCKWRIGHT_EFFECTS_thief
	CLOCKWRIGHT_EFFECTS["old_brass"] = CLOCKWRIGHT_EFFECTS_old_brass
	CLOCKWRIGHT_EFFECTS["caravan"] = CLOCKWRIGHT_EFFECTS_caravan
	CLOCKWRIGHT_EFFECTS["spyglass"] = CLOCKWRIGHT_EFFECTS_spyglass
	CLOCKWRIGHT_EFFECTS["doorman"] = CLOCKWRIGHT_EFFECTS_doorman
	CLOCKWRIGHT_EFFECTS["rewound"] = CLOCKWRIGHT_EFFECTS_rewound
	CLOCKWRIGHT_EFFECTS["courser"] = CLOCKWRIGHT_EFFECTS_courser
	CLOCKWRIGHT_EFFECTS["smoke"] = CLOCKWRIGHT_EFFECTS_smoke
	CLOCKWRIGHT_EFFECTS["wrecker"] = CLOCKWRIGHT_EFFECTS_wrecker
	CLOCKWRIGHT_EFFECTS["clock_hand"] = CLOCKWRIGHT_EFFECTS_clock_hand
	CLOCKWRIGHT_EFFECTS["duelist"] = CLOCKWRIGHT_EFFECTS_duelist
	CLOCKWRIGHT_EFFECTS["veteran"] = CLOCKWRIGHT_EFFECTS_veteran
	CLOCKWRIGHT_EFFECTS["bruiser"] = CLOCKWRIGHT_EFFECTS_bruiser
	CLOCKWRIGHT_EFFECTS["shattered_dial"] = CLOCKWRIGHT_EFFECTS_shattered_dial
	CLOCKWRIGHT_EFFECTS["almanac"] = CLOCKWRIGHT_EFFECTS_almanac
	CLOCKWRIGHT_EFFECTS["bargain"] = CLOCKWRIGHT_EFFECTS_bargain
	CLOCKWRIGHT_EFFECTS["cuckoo"] = CLOCKWRIGHT_EFFECTS_cuckoo
	CLOCKWRIGHT_EFFECTS["heartbeat"] = CLOCKWRIGHT_EFFECTS_heartbeat
	CLOCKWRIGHT_EFFECTS["forking_paths"] = CLOCKWRIGHT_EFFECTS_forking_paths
	CLOCKWRIGHT_EFFECTS["archivist"] = CLOCKWRIGHT_EFFECTS_archivist
	CLOCKWRIGHT_EFFECTS["captain"] = CLOCKWRIGHT_EFFECTS_captain
	CLOCKWRIGHT_EFFECTS["forgetting"] = CLOCKWRIGHT_EFFECTS_forgetting
	CLOCKWRIGHT_EFFECTS["restored"] = CLOCKWRIGHT_EFFECTS_restored
	CLOCKWRIGHT_EFFECTS["lake_queen"] = CLOCKWRIGHT_EFFECTS_lake_queen
	CLOCKWRIGHT_EFFECTS["long_plan"] = CLOCKWRIGHT_EFFECTS_long_plan
	CLOCKWRIGHT_EFFECTS["sun_eater"] = CLOCKWRIGHT_EFFECTS_sun_eater
	CLOCKWRIGHT_EFFECTS["turn_back"] = CLOCKWRIGHT_EFFECTS_turn_back
	CLOCKWRIGHT_EFFECTS["noon"] = CLOCKWRIGHT_EFFECTS_noon
	CLOCKWRIGHT_EFFECTS["thirteenth"] = CLOCKWRIGHT_EFFECTS_thirteenth
	BLEED = {"every": 2, "times": 2}
	UNSUPPORTED = {}
	DUEL_ROUNDS = 12
	EFFECTS = {}
	EFFECTS["buffTribe"] = EFFECTS_buffTribe
	EFFECTS["holdTribe"] = EFFECTS_holdTribe
	EFFECTS["discover"] = EFFECTS_discover
	EFFECTS["quickMinds"] = EFFECTS_quickMinds
	EFFECTS["disarmTrick"] = EFFECTS_disarmTrick
	EFFECTS["allInPunch"] = EFFECTS_allInPunch
	EFFECTS["reclaimGround"] = EFFECTS_reclaimGround
	EFFECTS["acidVolley"] = EFFECTS_acidVolley
	EFFECTS["shatterArmor"] = EFFECTS_shatterArmor
	EFFECTS["sinkMire"] = EFFECTS_sinkMire
	EFFECTS["fourVortex"] = EFFECTS_fourVortex
	EFFECTS["looseString"] = EFFECTS_looseString
	EFFECTS["shelter"] = EFFECTS_shelter
	EFFECTS["noviceMiracle"] = EFFECTS_noviceMiracle
	EFFECTS["driftSpirit"] = EFFECTS_driftSpirit
	EFFECTS["emptyRobe"] = EFFECTS_emptyRobe
	EFFECTS["damage"] = EFFECTS_damage
	EFFECTS["deathDuel"] = EFFECTS_deathDuel
	EFFECTS["damageAndHeal"] = EFFECTS_damageAndHeal
	EFFECTS["damageAndSummon"] = EFFECTS_damageAndSummon
	EFFECTS["damageAndMulti"] = EFFECTS_damageAndMulti
	EFFECTS["randomMulti"] = EFFECTS_randomMulti
	EFFECTS["heal"] = EFFECTS_heal
	EFFECTS["gainArmor"] = EFFECTS_gainArmor
	EFFECTS["silence"] = EFFECTS_silence
	EFFECTS["castRandomSpell"] = EFFECTS_castRandomSpell
	EFFECTS["noviceLuck"] = EFFECTS_noviceLuck
	EFFECTS["addRandomClassSpell"] = EFFECTS_addRandomClassSpell
	EFFECTS["addCard"] = EFFECTS_addCard
	EFFECTS["comboSelfBuff"] = EFFECTS_comboSelfBuff
	EFFECTS["buff"] = EFFECTS_buff
	EFFECTS["buffAll"] = EFFECTS_buffAll
	EFFECTS["buffHand"] = EFFECTS_buffHand
	EFFECTS["draw"] = EFFECTS_draw
	EFFECTS["summon"] = EFFECTS_summon
	EFFECTS["aoe"] = EFFECTS_aoe
	EFFECTS["aoeAll"] = EFFECTS_aoeAll
	EFFECTS["randomEnemyDamage"] = EFFECTS_randomEnemyDamage
	EFFECTS["freezeAttackerAndArmor"] = EFFECTS_freezeAttackerAndArmor
	EFFECTS["resurrect"] = EFFECTS_resurrect
	EFFECTS["steal"] = EFFECTS_steal
	EFFECTS["copyFriendly"] = EFFECTS_copyFriendly
	EFFECTS["freezeEnemy"] = EFFECTS_freezeEnemy
	EFFECTS["gainCrowns"] = EFFECTS_gainCrowns
	EFFECTS["gainManaAndCrowns"] = EFFECTS_gainManaAndCrowns
	EFFECTS["spendCrownsDmg"] = EFFECTS_spendCrownsDmg
	EFFECTS["spendCrownsBuff"] = EFFECTS_spendCrownsBuff
	EFFECTS["spendCrownsAoE"] = EFFECTS_spendCrownsAoE
	EFFECTS["gainCoins"] = EFFECTS_gainCoins
	EFFECTS["spendCoinsMulti"] = EFFECTS_spendCoinsMulti
	EFFECTS["spendCoinsAoE"] = EFFECTS_spendCoinsAoE
	EFFECTS["spendCoinsBuff"] = EFFECTS_spendCoinsBuff
	EFFECTS["judged"] = EFFECTS_judged
	EFFECTS["spendCoinsDmg"] = EFFECTS_spendCoinsDmg
	EFFECTS["locCathedral"] = EFFECTS_locCathedral
	EFFECTS["locWoods"] = EFFECTS_locWoods
	EFFECTS["locRuins"] = EFFECTS_locRuins
	EFFECTS["kiln"] = EFFECTS_kiln
	EFFECTS.merge(KILN_POWERS, true)
	EFFECTS["music"] = EFFECTS_music
	EFFECTS.merge(MUSIC_POWERS, true)
	EFFECTS["clock"] = EFFECTS_clock
	EFFECTS["rewindPower"] = EFFECTS_rewindPower
	FORGE_COST = 2
	REFINE_RATES = {1: {"safe": 7, "ore": "Phracon", "normal": [0, 100, 100, 100, 100, 100, 100, 100, 60, 40, 19], "enriched": [0, 100, 100, 100, 100, 100, 100, 100, 90, 70, 30]}, 2: {"safe": 6, "ore": "Emveretarcon", "normal": [0, 100, 100, 100, 100, 100, 100, 60, 40, 20, 19], "enriched": [0, 100, 100, 100, 100, 100, 100, 90, 70, 40, 30]}, 3: {"safe": 5, "ore": "Oridecon", "normal": [0, 100, 100, 100, 100, 100, 60, 50, 20, 20, 19], "enriched": [0, 100, 100, 100, 100, 100, 90, 80, 40, 40, 30]}, 4: {"safe": 4, "ore": "Oridecon", "normal": [0, 100, 100, 100, 100, 60, 40, 40, 20, 20, 9], "enriched": [0, 100, 100, 100, 100, 90, 70, 70, 40, 40, 20]}}
	TITAN_ALL = 7
	SPELL_NUMBERS = {}
	SPELL_NUMBERS["damage"] = withCombo("amount")
	SPELL_NUMBERS["aoe"] = SPELL_NUMBERS_aoe
	SPELL_NUMBERS["aoeAll"] = SPELL_NUMBERS_aoeAll
	SPELL_NUMBERS["damageAndHeal"] = SPELL_NUMBERS_damageAndHeal
	SPELL_NUMBERS["damageAndSummon"] = SPELL_NUMBERS_damageAndSummon
	SPELL_NUMBERS["damageAndMulti"] = SPELL_NUMBERS_damageAndMulti
	SPELL_NUMBERS["freezeEnemy"] = SPELL_NUMBERS_freezeEnemy
	SPELL_NUMBERS["randomMulti"] = SPELL_NUMBERS_randomMulti
	SPELL_NUMBERS["fourVortex"] = SPELL_NUMBERS_fourVortex
	SPELL_NUMBERS["looseString"] = SPELL_NUMBERS_looseString
	SPELL_NUMBERS["allInPunch"] = SPELL_NUMBERS_allInPunch
	SPELL_NUMBERS["acidVolley"] = SPELL_NUMBERS_acidVolley
	SPELL_NUMBERS["shatterArmor"] = SPELL_NUMBERS_shatterArmor
	SPELL_NUMBERS["disarmTrick"] = SPELL_NUMBERS_disarmTrick
	SPELL_NUMBERS["spendCrownsDmg"] = SPELL_NUMBERS_spendCrownsDmg
	SPELL_NUMBERS["spendCrownsAoE"] = SPELL_NUMBERS_spendCrownsAoE
	SPELL_NUMBERS["spendCoinsAoE"] = SPELL_NUMBERS_spendCoinsAoE
	SPELL_NUMBERS["spendCoinsDmg"] = SPELL_NUMBERS_spendCoinsDmg
	SPELL_NUMBERS["spendCoinsMulti"] = SPELL_NUMBERS_spendCoinsMulti
	SPELL_NUMBERS["kiln"] = SPELL_NUMBERS_kiln
	SPELL_NUMBERS["sl"] = SPELL_NUMBERS_sl
	SPELL_NUMBERS["clock"] = SPELL_NUMBERS_clock
	AI = {}
	AI["value"] = AI_value
	CLOCK_W = {"myHp": 0.9, "myHpLow": 1.7, "enHp": 1.05, "board": 1, "hand": 2.5, "enHand": 0.6, "memory": 1.1, "spent": 0.25, "weapon": 1, "tempo": 0.4, "atk": 1.2, "body": 1, "foeAtk": 1.2, "foeBody": 1, "reply": 1, "chain": 1}
	BLOWS = 8
	clockwrightChoose = lookaheadChoose
	STATIC = ["cards", "heroes", "quests", "lodestar", "otherSpells", "rng", "events", "src"]
# ---------- rules.js ----------
static var GAME_RULES
static var ELEMENT_ADVANTAGE
# ---------- music.js ----------
static var ECHO_MAX
static var ECHO_VIOLIN
static var INFANTRY
static var KNIGHT
static var MAGE
static func isConductor(g = null, side = null) -> Variant:
	return (not (not T((g.get("heroes").get(g.players[side].get("heroId")) if T(g.get("heroes").get(g.players[side].get("heroId"))) else {}).get("grave_conductor"))))
static func musicState() -> Variant:
	return {"echoes": 0, "rehearsals": 0, "enemyDiedTurn": 0}
static func gainEchoes(g = null, side = null, n = null) -> Variant:
	var p = g.players[side]
	var was = p.get("echoes")
	p["echoes"] = max(0, min(ECHO_MAX, (was + n)))
	if _eq(p.get("echoes"), was):
		return 0
	note(g, ("" + S(p.get("name")) + ": Echoes " + S(p.get("echoes")) + "/" + S(ECHO_MAX) + "."))
	emit(g, "souls", {"side": side, "delta": (p.get("echoes") - was), "value": p.get("echoes")})
	return (p.get("echoes") - was)
static func enemyDied(g = null, side = null) -> Variant:
	return _eq(g.players[side].get("enemyDiedTurn"), g.get("turn"))
static func musicReady(g = null, side = null, id = null) -> Variant:
	return (enemyDied(g, side) if _eq(id, "cnd_call_the_strings") else (_ge(g.players[side].get("echoes"), ECHO_VIOLIN) if _eq(id, "cnd_first_violin") else false))
static func musicOnDeath(g = null, side = null) -> Variant:
	var o = foe(side)
	g.players[o]["enemyDiedTurn"] = g.get("turn")
	if T(isConductor(g, o)):
		gainEchoes(g, o, 1)
	return null
static func musicAfterHit(g = null, m = null) -> Variant:
	var n = (g.cards.get(m.get("id")) if T(g.cards.get(m.get("id"))) else {}).get("armorOnHit")
	if (T(n) and (not T(m.get("silenced")))):
		g.players[m.get("side")]["armor"] += n
	return null
static func musicAfterCombat(g = null, a = null, b = null) -> Variant:
	for _e1 in _it([[a, b], [b, a]]):
		var m = _at(_e1, 0)
		var prey = _at(_e1, 1)
		var n = (g.cards.get(m.get("id")) if T(g.cards.get(m.get("id"))) else {}).get("feast")
		if ((((not T(n)) or T(m.get("silenced"))) or (m.get("hp") <= 0)) or (prey.get("hp") > 0)):
			continue
		var _f2 = func():
			m["atk"] += n
			m["hp"] += n
			m["maxHp"] += n
		byItself(g, m, _f2)
		note(g, ("" + S(m.get("name")) + " feeds: +" + S(n) + "/+" + S(n) + "."))
		emit(g, "feast", {"uid": m.get("uid"), "side": m.get("side"), "n": n})
		heal(g, R(m.get("side")), 3, m.get("side"))
	return null
static func weaponSwings(w = null) -> Variant:
	return ((2 if T(w.get("windfury")) else 1) if T(w) else 0)
static func weaponBonus(g = null, w = null, target = null) -> Variant:
	var n = (g.cards.get(w.get("id")) if T(g.cards.get(w.get("id"))) else {}).get("guardBreaker")
	if (not T(n)):
		return 0
	if (target.get("kind") == "hero"):
		return (n if (g.players[target.get("side")].get("armor") > 0) else 0)
	var f = findMinion(g, target.get("uid"))
	return (n if (T(f) and T(f.get("m").get("taunt"))) else 0)
static func musicAfterHeroAttack(g = null, side = null, weaponId = null, target = null) -> Variant:
	var d = (g.cards.get(weaponId) if T(g.cards.get(weaponId)) else {})
	if T(d.get("venomStrike")):
		var f = (findMinion(g, target.get("uid")) if (target.get("kind") == "minion") else null)
		if (T(f) and (f.get("m").get("hp") > 0)):
			f.get("m")["atk"] = lowerAtk(f.get("m").get("atk"), d.get("venomStrike"))
		if ((target.get("kind") == "hero") or (T(f) and (f.get("m").get("hp") > 0))):
			emit(g, "weaponfx", {"side": side, "id": weaponId})
			dealDamage(g, target, d.get("venomStrike"), side, {})
	if T(d.get("afterHeroWave")):
		emit(g, "weaponfx", {"side": side, "id": weaponId})
		for r in _it(enemyCands(g, side)):
			dealDamage(g, r, d.get("afterHeroWave"), side, {})
	return null
static var MUSIC_EFFECTS
static func MUSIC_EFFECTS_rehearsal(_a3 = null) -> Variant:
	var g = _a3.get("g")
	var side = _a3.get("side")
	var p = _a3.get("p")
	var draw_2 = _a3.get("draw")
	draw_2.call(g, side)
	gainEchoes(g, side, 1)
	p["rehearsals"] += 1
	if _ge(p.get("rehearsals"), 2):
		heal(g, R(side), 4, side)
	return null
static func MUSIC_EFFECTS_strings(_a4 = null) -> Variant:
	var g = _a4.get("g")
	var side = _a4.get("side")
	summonN(g, side, (KNIGHT if T(enemyDied(g, side)) else INFANTRY), 2)
	return null
static func MUSIC_EFFECTS_muted(_a5 = null) -> Variant:
	var g = _a5.get("g")
	var side = _a5.get("side")
	var tm = _a5.get("tm")
	var buff = _a5.get("buff")
	if T(tm):
		buff.call(tm.get("m"), 2, 1)
		tm.get("m")["stealth"] = true
	var r = pick(g, liveMinions(g, foe(side)).map(MR))
	if (not T(r)):
		return null
	var m = findMinion(g, r.get("uid")).get("m")
	var n = (m.get("atk") - lowerAtk(m.get("atk"), 2))
	if (not T(n)):
		return null
	m["atk"] -= n
	m["bloodlust"] = ((m.get("bloodlust") if T(m.get("bloodlust")) else 0) + n)
	emit(g, "weaken", {"ref": r, "n": n})
	return null
static func MUSIC_EFFECTS_seats(_a6 = null) -> Variant:
	var g = _a6.get("g")
	var side = _a6.get("side")
	var tm = _a6.get("tm")
	var p = _a6.get("p")
	if T(tm):
		var m = tm.get("m")
		emit(g, "exile", {"uid": m.get("uid"), "side": tm.get("side")})
		g.players[tm.get("side")]["board"] = g.players[tm.get("side")].get("board").filter((func(x = null): return (not _eq(x, m))))
		if _lt(p.get("hand").size(), MAX_HAND):
			p.get("hand").append(_merge([mk(g, m.get("id")), {"costMod": (-2)}, ({"golden": true} if T(m.get("golden")) else m.get("golden"))]))
			note(g, ("" + S(m.get("name")) + " returns to " + S(p.get("name")) + "'s hand."))
	summonN(g, side, MAGE, 1, (tm.get("idx") if T(tm) else null))
	return null
static func MUSIC_EFFECTS_sharp_note(_a7 = null) -> Variant:
	var g = _a7.get("g")
	var side = _a7.get("side")
	var target = _a7.get("target")
	var sd = _a7.get("sd")
	var hit = _a7.get("hit")
	var e = (g.players[target.get("side")] if (target.get("kind") == "hero") else _or(findMinion(g, target.get("uid")), {}).get("m"))
	var whole = ((not (not T(e))) and (e.get("hp") >= e.get("maxHp")))
	hit.call(target, ((4 if T(whole) else 3) + sd))
	if T(whole):
		gainEchoes(g, side, 1)
	return null
static func MUSIC_EFFECTS_staccato(_a8 = null) -> Variant:
	var g = _a8.get("g")
	var side = _a8.get("side")
	var o = _a8.get("o")
	var sd = _a8.get("sd")
	var hit = _a8.get("hit")
	var k = 0
	while ((k < 4) and (o.get("hp") > 0)):
		sweepDeaths(g)
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, (2 + sd))
		k += 1
	return null
static func MUSIC_EFFECTS_pause(_a9 = null) -> Variant:
	var g = _a9.get("g")
	var side = _a9.get("side")
	var sd = _a9.get("sd")
	var hit = _a9.get("hit")
	var enemyMin = _a9.get("enemyMin")
	var t = enemyMin.call().map(MR)
	for r in t:
		hit.call(r, (3 + sd))
	for r_2 in t:
		freezeRef(g, r_2)
	gainEchoes(g, side, 2)
	return null
static func MUSIC_EFFECTS_organist(_a10 = null) -> Variant:
	var hit = _a10.get("hit")
	var enemyMin = _a10.get("enemyMin")
	for m in enemyMin.call():
		hit.call(MR(m), 2, {"elem": "fire"})
	return null
static func MUSIC_EFFECTS_first_violin(_a11 = null) -> Variant:
	var p = _a11.get("p")
	var self_2 = _a11.get("self")
	if (T(self_2) and _ge(p.get("echoes"), ECHO_VIOLIN)):
		grantWindfury(self_2.get("m"))
	return null
static func MUSIC_EFFECTS_bellows(_a12 = null) -> Variant:
	var g = _a12.get("g")
	var side = _a12.get("side")
	var p = _a12.get("p")
	var draw_2 = _a12.get("draw")
	var i = (p.get("deck").size() - 1)
	while _ge(i, 0):
		if _has(["spell", "minion"], g.cards.get(_at(p.get("deck"), i).get("id")).get("type")):
			var _t13 = _splice(p.get("deck"), i, 1, [])
			var c = _at(_t13, 0)
			p.get("deck").append(c)
			var got = draw_2.call(g, side)
			if T(got):
				got["costMod"] = ((got.get("costMod") if T(got.get("costMod")) else 0) - 2)
			return null
		i -= 1
	return null
static func MUSIC_EFFECTS_choirmaster(_a14 = null) -> Variant:
	var g = _a14.get("g")
	var side = _a14.get("side")
	var self_2 = _a14.get("self")
	var buff = _a14.get("buff")
	summonN(g, side, KNIGHT, 2, ((self_2.get("idx") + 1) if T(self_2) else null))
	for m_2 in liveMinions(g, side).filter((func(m = null): return ((not T(self_2)) or (m.get("uid") != self_2.get("m").get("uid"))))):
		buff.call(m_2, 2, 2)
	return null
static func MUSIC_EFFECTS_symphony(_a15 = null) -> Variant:
	var g = _a15.get("g")
	var e = _a15.get("e")
	var side = _a15.get("side")
	var p = _a15.get("p")
	var sd = _a15.get("sd")
	var hit = _a15.get("hit")
	var all = _a15.get("all")
	var fallen = _slice(_sort(_mapi(p.get("graveyard"), (func(id = null, i = null): return [id, i])), (func(a = null, b = null): return ((g.cards.get(_at(b, 0)).get("cost") - g.cards.get(_at(a, 0)).get("cost")) if T((g.cards.get(_at(b, 0)).get("cost") - g.cards.get(_at(a, 0)).get("cost"))) else (_at(b, 1) - _at(a, 1))))), 0, e.get("raise"))
	for _e16 in _it(fallen):
		var id_2 = _at(_e16, 0)
		if _lt(p.get("board").size(), MAX_BOARD):
			enterBoard(g, side, makeMinion(g, id_2, side))
	for m in liveMinions(g, side):
		m["rush"] = true
	for r in all.call():
		hit.call(r, (e.get("dmg") + sd))
	return null
static func runMusic(ctx = null, draw_2 = null) -> Variant:
	var _t17 = ctx
	var g = _t17.get("g")
	var e = _t17.get("e")
	var side = _t17.get("side")
	var target = _t17.get("target")
	var source = _t17.get("source")
	var run = _at(MUSIC_EFFECTS, e.get("key"))
	if (not T(run)):
		_setk(UNSUPPORTED, (S("music:") + S(e.get("key"))), true)
		return null
	var self_2 = (findMinion(g, source.get("uid")) if (T(source) and (source.get("kind") == "minion")) else null)
	var tm = (findMinion(g, target.get("uid")) if (T(target) and (target.get("kind") == "minion")) else null)
	var _f18 = func(m = null, a = null, h = null):
		m["atk"] += a
		m["hp"] += h
		m["maxHp"] += h
	run.call(_merge([ctx, {"draw": draw_2, "self": self_2, "tm": tm, "all": (func(): return enemyCands(g, side)), "buff": _f18}]))
	return null
static func musicTurnEnd(g = null) -> Variant:
	for P in _it(g.players):
		for m in _it(P.get("board")):
			if T(m.get("bloodlust")):
				m["atk"] += m.get("bloodlust")
				m["bloodlust"] = 0
	return null
static var MUSIC_POWERS
static func MUSIC_POWERS_downbeatPower(_a19 = null) -> Variant:
	var g = _a19.get("g")
	var side = _a19.get("side")
	var p = _a19.get("p")
	var free_2 = enemyDied(g, side)
	var pay = ((not T(free_2)) and _gt(p.get("echoes"), 0))
	if T(pay):
		gainEchoes(g, side, (-1))
	summonN(g, side, (KNIGHT if (T(free_2) or T(pay)) else INFANTRY), 1)
	return null
static func powerBlocked(g = null, side = null, pw = null) -> Variant:
	return (_gt(g.players[side].get("burnout"), 0) or (((not (not T(pw.get("effect")))) and (pw.get("effect").get("kind") == "downbeatPower")) and _ge(g.players[side].get("board").size(), MAX_BOARD)))
# ---------- kiln.js ----------
static var LENS_MAX
static var SPICE_MAX
static func isGlasswright(g = null, side = null) -> Variant:
	return (not (not T((g.get("heroes").get(g.players[side].get("heroId")) if T(g.get("heroes").get(g.players[side].get("heroId"))) else {}).get("glasswright"))))
static func isInfernalChef(g = null, side = null) -> Variant:
	return (not (not T((g.get("heroes").get(g.players[side].get("heroId")) if T(g.get("heroes").get(g.players[side].get("heroId"))) else {}).get("infernal_chef"))))
static func isKiln(g = null, side = null) -> Variant:
	return _orL(isGlasswright(g, side), func(): return isInfernalChef(g, side))
static func kilnState() -> Variant:
	return {"lenses": 0, "temperedGlass": false, "castCobalt": false, "castRuby": false, "spice": 0, "castDice": false, "castSlice": false, "burntDiscount": 0, "domain": null, "domainUsed": false, "domainCharge": 0, "burnout": 0, "attackTurn": 0, "guard": 0}
static func bump(g = null, side = null, key = null, max_2 = null, n = null, label = null, type = null) -> Variant:
	var p = g.players[side]
	var was = _at(p, key)
	p[key] = max(0, min(max_2, (was + n)))
	if _eq(_at(p, key), was):
		return 0
	note(g, ("" + S(p.get("name")) + ": " + S(label) + " " + S(_at(p, key)) + "/" + S(max_2) + "."))
	emit(g, type, {"side": side, "delta": (_at(p, key) - was), "value": _at(p, key)})
	return (_at(p, key) - was)
static func gainLenses(g = null, side = null, n = null) -> Variant:
	return bump(g, side, "lenses", LENS_MAX, n, "Lenses", "lens")
static func gainSpice(g = null, side = null, n = null) -> Variant:
	return bump(g, side, "spice", SPICE_MAX, n, "Spice", "pinch")
static func mark(g = null, side = null, key = null) -> Variant:
	var p = g.players[side]
	if T(_at(p, key)):
		return null
	p[key] = true
	emit(g, "mark", {"side": side, "key": key})
	return null
static func prismReady(p = null) -> Variant:
	return (p.get("castRuby") if T(p.get("castCobalt")) else p.get("castCobalt"))
static func flambeReady(p = null) -> Variant:
	return (p.get("castSlice") if T(p.get("castDice")) else p.get("castDice"))
static func kilnReady(g = null, side = null, id = null) -> Variant:
	return (prismReady(g.players[side]) if _eq(id, "gls_white_light_prism") else (flambeReady(g.players[side]) if _eq(id, "chf_flambe_for_everyone") else (_eq(id, "gls_kiln_rest") and _gt(g.players[side].get("lenses"), 0))))
static func lensBonus(c = null) -> Variant:
	return (not (not (T(c.get("effect")) and (c.get("effect").get("key") == "kiln_rest"))))
static func usesLens(p = null, c = null, cost = null) -> Variant:
	return (_orL(lensBonus(c), func(): return _gt(cost, 0)) if ((_gt(p.get("lenses"), 0) and (c.get("type") == "spell")) and (c.get("cardClass") == "glasswright")) else false)
static func kilnCost(g = null, side = null, c = null, cost = null) -> Variant:
	var p = g.players[side]
	if (c.get("type") != "spell"):
		return cost
	var burnt = max(0, (cost - p.get("burntDiscount")))
	return ((burnt - 1) if (T(usesLens(p, c, burnt)) and (not T(lensBonus(c)))) else burnt)
static func kilnPay(g = null, side = null, c = null, costBefore = null) -> Variant:
	var p = g.players[side]
	if (c.get("type") != "spell"):
		return false
	var burnt = max(0, (costBefore - p.get("burntDiscount")))
	var eyes = usesLens(p, c, burnt)
	p["burntDiscount"] = 0
	if T(eyes):
		gainLenses(g, side, (-1))
	if (T(isKiln(g, side)) and (not T(p.get("domainUsed")))):
		p["domainCharge"] = min(5, (p.get("domainCharge") + 1))
	return eyes
static func kilnTurnStart(g = null, side = null) -> Variant:
	g.players[side]["burntDiscount"] = 0
	domainTurnStart(g, side)
	for P in _it(g.players):
		for m in _it(P.get("board")):
			if _eq(m.get("tauntOffUntil"), side):
				m["tauntOffUntil"] = null
				if (not T(m.get("silenced"))):
					m["taunt"] = true
	return null
static func kilnTurnEnd(g = null, side = null) -> Variant:
	var p = g.players[side]
	p["burntDiscount"] = 0
	for m in _it(_arr(p.get("board"))):
		var d = g.cards.get(m.get("id"))
		if (((T(d) and T(d.get("endTurn"))) and (not T(m.get("silenced")))) and (m.get("hp") > 0)):
			withSource(g, m.get("name"), (func(): return runEffect(g, d.get("endTurn"), side, null, MR(m), false, false)))
	domainTurnEnd(g, side)
	resolveDeaths(g)
	return g.get("over")
static func adaptAfterHit(g = null, m = null) -> Variant:
	var n = (g.cards.get(m.get("id")) if T(g.cards.get(m.get("id"))) else {}).get("adapt")
	if (((not T(n)) or T(m.get("silenced"))) or (m.get("hp") <= 0)):
		return null
	var _f20 = func():
		m["atk"] += n
		m["hp"] += n
		m["maxHp"] += n
		m["shield"] = true
	byItself(g, m, _f20)
	note(g, ("" + S(m.get("name")) + " adapts: +" + S(n) + "/+" + S(n) + " and Ward."))
	emit(g, "adapt", {"uid": m.get("uid"), "side": m.get("side"), "n": n})
	return null
static func afterMinionAttack(g = null, side = null, a = null, target = null) -> Variant:
	var n = (g.cards.get(a.get("id")) if T(g.cards.get(a.get("id"))) else {}).get("afterAttack")
	if (((not T(n)) or T(a.get("silenced"))) or (target.get("kind") != "minion")):
		return null
	var f = findMinion(g, target.get("uid"))
	if (T(f) and (f.get("m").get("hp") > 0)):
		dealDamage(g, target, n, side, {})
	return null
static func afterHeroAttack(g = null, side = null, weaponId = null) -> Variant:
	var d = (g.cards.get(weaponId) if T(g.cards.get(weaponId)) else {})
	if (not T(d.get("afterHeroAttack"))):
		return null
	if T(d.get("afterHeroAll")):
		var l = liveMinions(g, foe(side))
		if T(l.size()):
			emit(g, "weaponfx", {"side": side, "id": weaponId})
		for m in l:
			dealDamage(g, MR(m), d.get("afterHeroAttack"), side, {"elem": (d.get("elem") if T(d.get("elem")) else null)})
		return null
	var t = pick(g, liveMinions(g, foe(side)))
	if T(t):
		emit(g, "weaponfx", {"side": side, "id": weaponId})
		dealDamage(g, MR(t), d.get("afterHeroAttack"), side, {"elem": (d.get("elem") if T(d.get("elem")) else null)})
	return null
static var DAMAGE_KINDS
static var DAMAGE_KEYS
static func isDamageSpell(c = null) -> Variant:
	var e = (c.get("effect") if ((T(c) and (c.get("type") == "spell")) and (not T(c.get("isSecret")))) else ((not T(c.get("isSecret"))) if (T(c) and (c.get("type") == "spell")) else ((c.get("type") == "spell") if T(c) else c)))
	if (not T(e)):
		return false
	return ((((DAMAGE_KINDS.has(e.get("kind")) or ((e.get("kind") == "freezeEnemy") and (not (not T(e.get("amount")))))) or ((e.get("kind") == "gainArmor") and (not (not T(e.get("aoe")))))) or ((e.get("kind") == "summon") and (not (not T(e.get("aoe")))))) or (_has(["clock", "kiln", "music"], e.get("kind")) and DAMAGE_KEYS.has(e.get("key"))))
static func near(g = null, f = null) -> Variant:
	var b = g.players[f.get("side")].get("board")
	return [_at(b, (f.get("idx") - 1)), _at(b, (f.get("idx") + 1))].filter((func(m = null): return ((T(m) and (not T(m.get("isLocation")))) and (m.get("hp") > 0))))
static var KILN_EFFECTS
static func KILN_EFFECTS_etcher(_a21 = null) -> Variant:
	var side = _a21.get("side")
	var target = _a21.get("target")
	var tm = _a21.get("tm")
	var hit = _a21.get("hit")
	if T(tm):
		hit.call(target, 1)
	hit.call(R(foe(side)), 1)
	return null
static func KILN_EFFECTS_tempered(_a22 = null) -> Variant:
	var g = _a22.get("g")
	var side = _a22.get("side")
	var p = _a22.get("p")
	p["armor"] += 4
	if (not T(p.get("temperedGlass"))):
		p["temperedGlass"] = true
		emit(g, "tempered", {"side": side, "on": true})
	gainLenses(g, side, 1)
	return null
static func KILN_EFFECTS_sudden_flare(_a23 = null) -> Variant:
	var g = _a23.get("g")
	var side = _a23.get("side")
	var target = _a23.get("target")
	var combo = _a23.get("combo")
	var p = _a23.get("p")
	var sd = _a23.get("sd")
	var hit = _a23.get("hit")
	var up = (combo if T(combo) else _eq(p.get("attackTurn"), g.get("turn")))
	hit.call(target, ((4 if T(up) else 2) + sd))
	if T(up):
		gainLenses(g, side, 1)
	return null
static func KILN_EFFECTS_cobalt(_a24 = null) -> Variant:
	var g = _a24.get("g")
	var side = _a24.get("side")
	var target = _a24.get("target")
	var sd = _a24.get("sd")
	var hit = _a24.get("hit")
	var tm = _a24.get("tm")
	var adj = (near(g, tm) if T(tm) else [])
	hit.call(target, (3 + sd))
	for m in adj:
		hit.call(MR(m), (1 + sd))
	mark(g, side, "castCobalt")
	return null
static func KILN_EFFECTS_ruby(_a25 = null) -> Variant:
	var g = _a25.get("g")
	var side = _a25.get("side")
	var target = _a25.get("target")
	var sd = _a25.get("sd")
	var hit = _a25.get("hit")
	var tm = _a25.get("tm")
	if T(tm):
		hit.call(target, (4 + sd))
	hit.call(R(foe(side)), (2 + sd))
	mark(g, side, "castRuby")
	return null
static func KILN_EFFECTS_chime(_a26 = null) -> Variant:
	var g = _a26.get("g")
	var side = _a26.get("side")
	var tm = _a26.get("tm")
	if T(tm):
		freezeRef(g, MR(tm.get("m")))
		if T(tm.get("m").get("taunt")):
			tm.get("m")["taunt"] = false
			tm.get("m")["tauntOffUntil"] = side
	dealDamage(g, R(side), 1, null, {})
	return null
static func KILN_EFFECTS_kiln_rest(_a27 = null) -> Variant:
	var g = _a27.get("g")
	var side = _a27.get("side")
	var p = _a27.get("p")
	var eyes = _a27.get("eyes")
	heal(g, R(side), 6, side)
	p["frozen"] = false
	if T(eyes):
		draw(g, side)
	return null
static func KILN_EFFECTS_measures(_a28 = null) -> Variant:
	var target = _a28.get("target")
	var tm = _a28.get("tm")
	var hit = _a28.get("hit")
	if T(tm):
		hit.call(target, (5 if _eq((tm.get("m").get("hp") % 2), 0) else 3))
	return null
static func KILN_EFFECTS_juggler(_a29 = null) -> Variant:
	var tm = _a29.get("tm")
	var self_2 = _a29.get("self")
	var buff = _a29.get("buff")
	if T(tm):
		var m = tm.get("m")
		var a = m.get("atk")
		m["atk"] = m.get("hp")
		var _t30 = a
		m["maxHp"] = _t30
		m["hp"] = _t30
		m["atkDebuff"] = 0
		m["atkDebuffUntil"] = null
	if T(self_2):
		buff.call(self_2.get("m"), 1, 2)
	return null
static func KILN_EFFECTS_mirror(_a31 = null) -> Variant:
	var g = _a31.get("g")
	var side = _a31.get("side")
	var target = _a31.get("target")
	var p = _a31.get("p")
	var hit = _a31.get("hit")
	p["guard"] = 3
	hit.call((target if T(target) else R(foe(side))), 3)
	emit(g, "guard", {"side": side})
	return null
static func KILN_EFFECTS_furnace(_a32 = null) -> Variant:
	var g = _a32.get("g")
	var side = _a32.get("side")
	var sd = _a32.get("sd")
	var hit = _a32.get("hit")
	var enemyMin = _a32.get("enemyMin")
	var t = enemyMin.call()
	for m in t:
		hit.call(MR(m), (2 + sd))
	for m_2 in t:
		if (m_2.get("hp") > 0):
			setFrozen(g, m_2)
	draw(g, side)
	return null
static func KILN_EFFECTS_copyist(_a33 = null) -> Variant:
	var g = _a33.get("g")
	var side = _a33.get("side")
	var p = _a33.get("p")
	if _ge(p.get("hand").size(), MAX_HAND):
		return null
	var o = g.players[foe(side)]
	var _f35 = func(cls = null):
		var _f34 = func(id = null):
			var c = g.cards.get(id)
			return (((c.get("type") == "spell") and (not T(c.get("token")))) and _eq(c.get("cardClass"), cls))
		return g.cards.keys().filter(_f34)
	var own = _f35
	var _f37 = func():
		var _f36 = func(id_2 = null):
			var c_3 = g.cards.get(id_2)
			return ((T(c_3) and (c_3.get("type") == "spell")) and (not T(c_3.get("token"))))
		return (_arr(o.get("deck")) + _arr(o.get("hand"))).map((func(c_2 = null): return c_2.get("id"))).filter(_f36)
	var deckSpells = _f37
	var list = own.call(o.get("baseHeroId"))
	var id_3 = pick(g, (list if T(list.size()) else _sort(_arr(_mkset(deckSpells.call())))))
	if (not T(id_3)):
		return null
	p.get("hand").append(_merge([mk(g, id_3), {"costMod": (-2)}]))
	note(g, (("" + S(p.get("name")) + " copies " + S(g.cards.get(id_3).get("name")) + ".") if (_eq(side, 0) and (not T(g.get("human1")))) else ("" + S(p.get("name")) + " copies a spell.")))
	return null
static func KILN_EFFECTS_giant(_a38 = null) -> Variant:
	var g = _a38.get("g")
	var p = _a38.get("p")
	for id in _it(["gls_cobalt_pour", "gls_ruby_pour"]):
		if _lt(p.get("hand").size(), MAX_HAND):
			p.get("hand").append(mk(g, id))
	return null
static func KILN_EFFECTS_prism(_a39 = null) -> Variant:
	var g = _a39.get("g")
	var side = _a39.get("side")
	var p = _a39.get("p")
	var sd = _a39.get("sd")
	var all = _a39.get("all")
	var amt = ((10 if T(prismReady(p)) else 6) + sd)
	for r in all.call():
		dealDamage(g, r, amt, side, {"pierce": true})
	return null
static func KILN_EFFECTS_kaleido(_a40 = null) -> Variant:
	var g = _a40.get("g")
	var side = _a40.get("side")
	var enemyMin = _a40.get("enemyMin")
	if T(openDomain(g, side, "kaleido", GAME_RULES.get("DOMAIN_BARRIER").get("kaleido"))):
		for m in enemyMin.call():
			setFrozen(g, m)
	gainLenses(g, side, 3)
	draw(g, side)
	draw(g, side)
	return null
static func KILN_EFFECTS_pinch(_a41 = null) -> Variant:
	var g = _a41.get("g")
	var side = _a41.get("side")
	gainSpice(g, side, 1)
	draw(g, side)
	dealDamage(g, R(side), 1, null, {})
	return null
static func KILN_EFFECTS_smuggler(_a42 = null) -> Variant:
	var g = _a42.get("g")
	var side = _a42.get("side")
	gainSpice(g, side, 1)
	return null
static func KILN_EFFECTS_burnt(_a43 = null) -> Variant:
	var g = _a43.get("g")
	var side = _a43.get("side")
	var p = _a43.get("p")
	dealDamage(g, R(side), 3, null, {})
	p["burntDiscount"] = 3
	emit(g, "burnt", {"side": side})
	return null
static func KILN_EFFECTS_dice(_a44 = null) -> Variant:
	var g = _a44.get("g")
	var side = _a44.get("side")
	var sd = _a44.get("sd")
	var hit = _a44.get("hit")
	for r in _slice(shuffle(g, enemyCands(g, side)), 0, 2):
		hit.call(r, (2 + sd))
	mark(g, side, "castDice")
	return null
static func KILN_EFFECTS_slice(_a45 = null) -> Variant:
	var g = _a45.get("g")
	var side = _a45.get("side")
	var target = _a45.get("target")
	var tm = _a45.get("tm")
	var sd = _a45.get("sd")
	var hit = _a45.get("hit")
	if (T(tm) and (tm.get("m").get("hp") < tm.get("m").get("maxHp"))):
		hit.call(target, (6 + sd))
	else:
		if T(tm):
			hit.call(target, (3 + sd))
			bleedMinion(g, target, 1)
	mark(g, side, "castSlice")
	return null
static func KILN_EFFECTS_cleanser(_a46 = null) -> Variant:
	var g = _a46.get("g")
	var side = _a46.get("side")
	var target = _a46.get("target")
	var tm = _a46.get("tm")
	var o = _a46.get("o")
	var sd = _a46.get("sd")
	var hit = _a46.get("hit")
	if T(tm):
		silenceMinion(g, target)
		tm.get("m")["shield"] = false
	if T(o.get("temperedGlass")):
		o["temperedGlass"] = false
		emit(g, "tempered", {"side": foe(side), "on": false, "torn": true})
	hit.call(target, (2 + sd), {"pierceTempered": true})
	domainHit(g, foe(side), 4)
	return null
static func KILN_EFFECTS_attendant(_a47 = null) -> Variant:
	var g = _a47.get("g")
	var tm = _a47.get("tm")
	if T(tm):
		for m in ([tm.get("m")] + _arr(near(g, tm))):
			setFrozen(g, m)
	return null
static func KILN_EFFECTS_moulder(_a48 = null) -> Variant:
	var g = _a48.get("g")
	var tm = _a48.get("tm")
	if (not T(tm)):
		return null
	var P = g.players[tm.get("side")]
	note(g, ("" + S(tm.get("m").get("name")) + " is transfigured."))
	emit(g, "exile", {"uid": tm.get("m").get("uid"), "side": tm.get("side")})
	P["board"] = P.get("board").filter((func(x = null): return (not _eq(x, tm.get("m")))))
	summonN(g, tm.get("side"), "tok_dough_man", 1, tm.get("idx"))
	return null
static func KILN_EFFECTS_golem(_a49 = null) -> Variant:
	var g = _a49.get("g")
	var self_2 = _a49.get("self")
	var buff = _a49.get("buff")
	if T(self_2):
		for m in near(g, self_2):
			buff.call(m, 1, 2)
	return null
static func KILN_EFFECTS_grease_fire(_a50 = null) -> Variant:
	var g = _a50.get("g")
	var side = _a50.get("side")
	var self_2 = _a50.get("self")
	var hit = _a50.get("hit")
	for m_2 in _flatMap([foe(side), side], (func(s = null): return liveMinions(g, s))).filter((func(m = null): return ((not T(self_2)) or (m.get("uid") != self_2.get("m").get("uid"))))):
		hit.call(MR(m_2), 2)
	return null
static func KILN_EFFECTS_flambe(_a51 = null) -> Variant:
	var p = _a51.get("p")
	var sd = _a51.get("sd")
	var hit = _a51.get("hit")
	var all = _a51.get("all")
	var amt = ((9 if T(flambeReady(p)) else 5) + sd)
	for r in all.call():
		hit.call(r, amt)
	return null
static func KILN_EFFECTS_last_cut(_a52 = null) -> Variant:
	var g = _a52.get("g")
	var side = _a52.get("side")
	var tm = _a52.get("tm")
	var sd = _a52.get("sd")
	var hit = _a52.get("hit")
	if T(tm):
		tm.get("m")["hp"] = 0
	hit.call(R(foe(side)), (6 + sd), {"pierce": true, "pierceTempered": true})
	return null
static func KILN_EFFECTS_banquet(_a53 = null) -> Variant:
	var g = _a53.get("g")
	var side = _a53.get("side")
	var sd = _a53.get("sd")
	if T(openDomain(g, side, "banquet", GAME_RULES.get("DOMAIN_BARRIER").get("banquet"), 3)):
		banquetCut(g, side, sd, 3)
	return null
static func runKiln(ctx = null) -> Variant:
	var _t54 = ctx
	var g = _t54.get("g")
	var e = _t54.get("e")
	var side = _t54.get("side")
	var target = _t54.get("target")
	var source = _t54.get("source")
	var isCombo_2 = _t54.get("isCombo")
	var run = _at(KILN_EFFECTS, e.get("key"))
	if (not T(run)):
		_setk(UNSUPPORTED, (S("kiln:") + S(e.get("key"))), true)
		return null
	var self_2 = (findMinion(g, source.get("uid")) if (T(source) and (source.get("kind") == "minion")) else null)
	var tm = (findMinion(g, target.get("uid")) if (T(target) and (target.get("kind") == "minion")) else null)
	var _f55 = func(m = null, a = null, h = null):
		m["atk"] += a
		m["hp"] += h
		m["maxHp"] += h
	run.call(_merge([ctx, {"combo": isCombo_2, "eyes": (not (not T(g.get("lensUp")))), "self": self_2, "tm": tm, "all": (func(): return enemyCands(g, side)), "buff": _f55}]))
	return null
static var KILN_POWERS
static func KILN_POWERS_openKaleido(_a56 = null) -> Variant:
	var g = _a56.get("g")
	var side = _a56.get("side")
	var p = _a56.get("p")
	p["domainUsed"] = true
	openDomain(g, side, "kaleido", GAME_RULES.get("DOMAIN_POWER_BARRIER").get("kaleido"))
	return null
static func KILN_POWERS_openBanquet(_a57 = null) -> Variant:
	var g = _a57.get("g")
	var side = _a57.get("side")
	var p = _a57.get("p")
	var sd = _a57.get("sd")
	p["domainUsed"] = true
	if T(openDomain(g, side, "banquet", GAME_RULES.get("DOMAIN_POWER_BARRIER").get("banquet"), 2)):
		banquetCut(g, side, (sd if T(sd) else 0), 2)
	return null
static func KILN_POWERS_lensPower(_a58 = null) -> Variant:
	var g = _a58.get("g")
	var side = _a58.get("side")
	var target = _a58.get("target")
	var hit = _a58.get("hit")
	if T(target):
		hit.call(target, 1)
	gainLenses(g, side, 1)
	return null
static func KILN_POWERS_chopPower(_a59 = null) -> Variant:
	var g = _a59.get("g")
	var target = _a59.get("target")
	var hit = _a59.get("hit")
	if (not T(target)):
		return null
	var ent = (g.players[target.get("side")] if (target.get("kind") == "hero") else _or(findMinion(g, target.get("uid")), {}).get("m"))
	hit.call(target, (2 if (T(ent) and (ent.get("hp") < ent.get("maxHp"))) else 1))
	return null
# ---------- state.js ----------
static var MAX_HAND
static var MAX_BOARD
static var MAX_MANA
static func elementOf(d = null) -> Variant:
	if (not T(d)):
		return null
	if T(d.get("elem")):
		return d.get("elem")
	return (d.get("elemIcon") if T(d.get("elemIcon")) else null)
static func emit(g = null, type = null, data = null) -> Variant:
	if data == null: data = {}
	g.get("events").append(_merge([{"type": type}, data]))
	return null
static func jobCardId(heroKey = null) -> Variant:
	return (S("job_") + S(heroKey))
static func buildJobCards(heroes = null, quests = null) -> Variant:
	var out = {}
	for q in _it((quests if T(quests) else {}).values()):
		var keys = ([q.get("evolveTo")] + _arr((q.get("branches") if T(q.get("branches")) else []).map((func(b = null): return b.get("evolveTo"))))).filter((func(k = null): return (T(k) and T(_at(heroes, k)))))
		for k_2 in _it(keys):
			var h = _at(heroes, k_2)
			var pw = (h.get("power") if T(h.get("power")) else {})
			out[jobCardId(k_2)] = {"name": h.get("name"), "type": "hero", "cost": 2, "token": true, "rarity": "legend", "heroKey": k_2, "portrait": k_2, "artKey": k_2, "art": {"icon": "crown", "c1": "#ffe89e", "c2": "#5e3a0a"}, "text": ("<b>Job Change:</b> become <b>" + S(h.get("name")) + "</b>. New Hero Power: <b>" + S((pw.get("name") if T(pw.get("name")) else "?")) + "</b>."), "textTH": ("<b>เปลี่ยนอาชีพ:</b> กลายเป็น <b>" + S(h.get("name")) + "</b> สกิลฮีโร่ใหม่: <b>" + S((pw.get("name") if T(pw.get("name")) else "?")) + "</b>")}
	return out
static func write(g = null, msg = null) -> Variant:
	g.get("log").append(msg)
	g["logSeq"] = ((g.get("logSeq") if T(g.get("logSeq")) else 0) + 1)
	if (g.get("log").size() > 120):
		g.get("log").pop_front()
	return null
static func note(g = null, msg = null) -> Variant:
	flushHits(g)
	write(g, msg)
	return null
static func refName(g = null, r = null) -> Variant:
	if (r.get("kind") == "hero"):
		return ("your hero" if (r.get("side") == 0) else "the enemy hero")
	var f = findMinion(g, r.get("uid"))
	return (f.get("m").get("name") if T(f) else "a minion")
static func withSource(g = null, name_2 = null, fn = null, attack_2 = null) -> Variant:
	if attack_2 == null: attack_2 = null
	flushHits(g)
	var prev = g.get("src")
	credit(g, (prev.get("name") if T(prev) else null))
	g["src"] = _merge([{"name": name_2, "hits": []}, attack_2, ({"toName": refName(g, attack_2.get("to"))} if T(attack_2) else attack_2)])
	var _r60 = fn.call()
	flushHits(g)
	credit(g, name_2)
	g["src"] = prev
	return _r60
static var ENCH_ON
static var ENCH_N
static func looks(o = null, atk = null, hp = null) -> Variant:
	return ([atk, hp] + _arr(ENCH_ON.map((func(k = null): return (1 if T(_at(o, k)) else 0)))) + _arr(ENCH_N.map((func(k_2 = null): return (_at(o, k_2) if T(_at(o, k_2)) else 0)))))
static func enchSeen(m = null) -> Variant:
	m["seen"] = looks(m, m.get("atk"), m.get("maxHp"))
	return null
static func byItself(g = null, m = null, fn = null) -> Variant:
	credit(g, (g.get("src").get("name") if T(g.get("src")) else null))
	fn.call()
	credit(g, m.get("name"))
	return null
static func credit(g = null, name_2 = null) -> Variant:
	if T(g.get("noEnch")):
		return null
	for p in _it(g.players):
		if T(p):
			for m in _it(p.get("board")):
				if T(m.get("isLocation")):
					continue
				var d = g.cards.get(m.get("id"))
				if (not T(d)):
					continue
				var was = (m.get("seen") if T(m.get("seen")) else looks(d, d.get("atk"), d.get("hp")))
				var now = looks(m, m.get("atk"), m.get("maxHp"))
				if (T(m.get("seen")) and _everyi(was, (func(x = null, i = null): return _eq(x, _at(now, i))))):
					continue
				m["seen"] = now
				var a = (_at(now, 0) - _at(was, 0))
				var h = (_at(now, 1) - _at(was, 1))
				var kw = _filteri((_arr(ENCH_ON) + _arr(ENCH_N)), (func(k = null, i_2 = null): return _gt(_at(now, (i_2 + 2)), _at(was, (i_2 + 2)))))
				if (((not T(a)) and (not T(h))) and (not T(kw.size()))):
					continue
				var list = (m.get("ench") if T(m.get("ench")) else [])
				if ((name_2 == null) or (name_2 == null)):
					var j = _findIndex(list, (func(e = null): return (((_eq(e.get("a"), (-a)) and _eq(e.get("h"), (-h))) and (not T(e.get("kw").size()))) and (not T(kw.size())))))
					if _ge(j, 0):
						m["ench"] = _filteri(list, (func(_x = null, i_3 = null): return (not _eq(i_3, j))))
						continue
				var n = (name_2 if T(name_2) else m.get("name"))
				var i_4 = _findIndex(list, (func(e_2 = null): return _eq(e_2.get("n"), n)))
				var old = _at(list, i_4)
				var row = ({"n": n, "a": (old.get("a") + a), "h": (old.get("h") + h), "kw": _arr(_mkset((_arr(old.get("kw")) + _arr(kw)))), "c": (old.get("c") + 1)} if T(old) else {"n": n, "a": a, "h": h, "kw": kw, "c": 1})
				var next = (_mapi(list, (func(e_3 = null, k_2 = null): return (row if _eq(k_2, i_4) else e_3))) if T(old) else (_arr(list) + [row]))
				m["ench"] = next.filter((func(e_4 = null): return ((T(e_4.get("a")) or T(e_4.get("h"))) or T(e_4.get("kw").size()))))
	return null
static func tally(g = null, ref = null, n = null, armor = null) -> Variant:
	if armor == null: armor = 0
	var s = g.get("src")
	if (T(s) and (s.get("name") == null)):
		return null
	var key = ((S("h") + S(ref.get("side"))) if (ref.get("kind") == "hero") else (S("m") + S(ref.get("uid"))))
	var hits = (s.get("hits") if T(s) else [])
	var old = _find(hits, (func(h = null): return (_eq(h.get("key"), key) and (int(sign(h.get("n"))) == int(sign(n))))))
	if T(old):
		old["n"] += n
		old["armor"] += armor
	else:
		hits.append({"key": key, "ref": ref, "name": refName(g, ref), "n": n, "armor": armor})
	if (not T(s)):
		write(g, ("↳ " + S(_join(hits.map(hitText), ", "))))
	return null
static func amount(h = null) -> Variant:
	return (("" + S(("+" if _gt(h.get("n"), 0) else "")) + S(h.get("n")) + S(((" [Armor " + S(h.get("armor")) + "]") if T(h.get("armor")) else ""))) if T(h.get("n")) else "blocked")
static func hitText(h = null) -> Variant:
	return ("" + S(h.get("name")) + " " + S(amount(h)))
static func flushHits(g = null) -> Variant:
	var s = g.get("src")
	if ((not T(s)) or (not T(s.get("hits").size()))):
		return null
	var rest = s.get("hits")
	s["hits"] = []
	var on = (func(r = null): return (func(h = null): return (sameRef(h.get("ref"), r) if _le(h.get("n"), 0) else false)))
	var _f61 = func(name_2 = null, l = null):
		if T(l.size()):
			write(g, ("↳ " + S(name_2) + ": " + S(_join(l.map(hitText), ", "))))
	var line = _f61
	if T(s.get("to")):
		var back = rest.filter(on.call(s.get("from")))
		var main = rest.filter(on.call(s.get("to")))
		var at = ((g.get("log").size() - 1) - (g.get("logSeq") - s.get("line")))
		rest = rest.filter((func(h_2 = null): return (not _has(back, h_2))))
		if ((T(main.size()) and T(s.get("line"))) and _ge(at, 0)):
			var own = _join((_arr(main.map(amount)) + _arr(back.map((func(h_3 = null): return ("takes " + S((amount(h_3) if T(h_3.get("n")) else 0))))))), ", ")
			g.get("log")[at] = __endNote(_at(g.get("log"), at), own)
			s["line"] = 0
			rest = rest.filter((func(h_4 = null): return (not _has(main, h_4))))
		else:
			line.call(s.get("toName"), back)
	line.call(s.get("name"), rest)
	return null
static func isHuman(g = null, side = null) -> Variant:
	return ((not T(g.get("ai0"))) if _eq(side, 0) else (not (not T(g.get("human1")))))
static func askPlayer(g = null, pd = null) -> Variant:
	if T(g.get("pending")):
		g.get("pendingQ").append(pd)
	else:
		g["pending"] = pd
	return null
static func shuffle(g = null, a = null) -> Variant:
	var i = (a.size() - 1)
	while _gt(i, 0):
		var j = int(floor((g.get("rng").call() * (i + 1))))
		var _t62 = [_at(a, j), _at(a, i)]
		a[i] = _t62[0]
		a[j] = _t62[1]
		i -= 1
	return a
static func pick(g = null, a = null) -> Variant:
	return (_at(a, int(floor((g.get("rng").call() * a.size())))) if T(a.size()) else null)
static func foe(s = null) -> Variant:
	return (1 - s)
static func mk(g = null, id = null) -> Variant:
	return {"uid": _inc(g, "uid", 1, true), "id": id}
static func R(side = null) -> Variant:
	return {"side": side, "kind": "hero"}
static func MR(m = null) -> Variant:
	return {"side": m.get("side"), "kind": "minion", "uid": m.get("uid")}
static func sameRef(a = null, b = null) -> Variant:
	return (((a.get("kind") == "hero") or (a.get("uid") == b.get("uid"))) if (((T(a) and T(b)) and (a.get("side") == b.get("side"))) and _eq(a.get("kind"), b.get("kind"))) else (_eq(a.get("kind"), b.get("kind")) if ((T(a) and T(b)) and (a.get("side") == b.get("side"))) else ((a.get("side") == b.get("side")) if (T(a) and T(b)) else (b if T(a) else a))))
static func makePlayer(g = null, side = null, heroId = null, customDeck = null) -> Variant:
	var h = g.get("heroes").get(heroId)
	var ids = []
	if T(customDeck):
		ids.append_array(_arr(customDeck))
	else:
		for _e63 in _it(_entries(h.get("deck"))):
			var id = _at(_e63, 0)
			var n = _at(_e63, 1)
			var i = 0
			while _lt(i, n):
				ids.append(id)
				i += 1
	var deck = shuffle(g, ids.map((func(e = null): return ({"id": e} if (e is String) else e))).filter((func(e_2 = null): return (T(e_2) and T(g.cards.get(e_2.get("id")))))).map((func(e_3 = null): return (_merge([mk(g, e_3.get("id")), {"golden": true}]) if T(e_3.get("golden")) else mk(g, e_3.get("id"))))))
	var hp = (h.get("bossHp") if T(h.get("bossHp")) else 30)
	return _merge([{"side": side, "heroId": heroId, "baseHeroId": heroId, "name": h.get("name"), "hp": hp, "maxHp": hp, "armor": (h.get("bossArmor") if T(h.get("bossArmor")) else 0), "frozen": false, "frozenTurn": 0, "mana": 0, "maxMana": 0, "deck": deck, "hand": [], "board": [], "graveyard": [], "secrets": [], "weapon": null, "quest": null, "powerUsed": false, "fatigue": 0, "heroAttacks": 0, "heroAttacked": false, "played": 0, "crowns": 0, "coins": 0, "spellDiscount": 0, "enraged": false, "overload": 0, "overloaded": 0, "memory": 0, "memoryGainedThisTurn": false, "minionDiedSinceLastTurn": false, "totalMemorySpent": 0, "healthAtStartOfLastTurn": hp, "deadFriendlyHistory": []}, kilnState(), musicState()])
static func heroPower(g = null, side = null) -> Variant:
	var h = g.get("heroes").get(g.players[side].get("heroId"))
	var p = g.players[side]
	var d = h.get("domainPower")
	return (h.get("phase2Power") if (T(p.get("enraged")) and T(h.get("phase2Power"))) else (d if (((T(d) and (not T(p.get("domainUsed")))) and (not T(p.get("domain")))) and _ge(_at(p, d.get("needs")), d.get("at"))) else h.get("power")))
static func tribeOf(d = null) -> Variant:
	return ((d.get("tribe") if T(d.get("tribe")) else null) if (T(d) and (d.get("type") == "minion")) else null)
static func makeMinion(g = null, id = null, side = null) -> Variant:
	var d = g.cards.get(id)
	var loc = (d.get("type") == "location")
	return _merge([{"uid": _inc(g, "uid", 1, true), "id": id, "side": side, "name": d.get("name"), "isLocation": loc, "durability": ((d.get("durability") if T(d.get("durability")) else 3) if T(loc) else 0), "cooldown": 0, "atk": (0 if T(loc) else d.get("atk")), "hp": ((d.get("durability") if T(d.get("durability")) else 3) if T(loc) else d.get("hp")), "maxHp": ((d.get("durability") if T(d.get("durability")) else 3) if T(loc) else d.get("hp")), "taunt": (not (not T(d.get("taunt")))), "shield": (not (not T(d.get("shield")))), "charge": (not (not T(d.get("charge")))), "rush": (not (not T(d.get("rush")))), "lifesteal": (not (not T(d.get("lifesteal")))), "cleave": (not (not T(d.get("cleave")))), "thorns": (d.get("thorns") if T(d.get("thorns")) else 0), "block": (d.get("block") if T(d.get("block")) else 0), "blockTurn": 0, "dodge": (not (not T(d.get("dodge")))), "parry": (not (not T(d.get("parry")))), "deflect": (not (not T(d.get("deflect")))), "poison": (not (not T(d.get("poison")))), "stealth": (not (not T(d.get("stealth")))), "windfury": (not (not T(d.get("windfury")))), "spellDmg": (d.get("spellDmg") if T(d.get("spellDmg")) else 0), "spellGrow": (not (not T(d.get("spellGrow")))), "spellShuriken": (not (not T(d.get("spellShuriken")))), "freezeAttacker": (not (not T(d.get("freezeAttacker")))), "reborn": (not (not T(d.get("reborn")))), "elusive": (not (not T(d.get("elusive")))), "overheal": (d.get("overheal") if T(d.get("overheal")) else null), "frozen": false, "frozenTurn": 0, "attackedTurn": 0, "bleed": 0, "bleedIn": 0, "bleedLeft": 0, "silenced": false, "dr": (d.get("deathrattle") if T(d.get("deathrattle")) else null), "sick": (not T(loc)), "attacks": (0 if T(loc) else (2 if T(d.get("windfury")) else 1)), "refine": (d.get("refine") if T(d.get("refine")) else 0)}, ({"titan": true, "titanUsed": 0, "titanTurn": (-1)} if T(d.get("titan")) else {}), {"golden": (not (not T(g.get("goldCtx"))))}])
static func findMinion(g = null, uid = null) -> Variant:
	for p in _it(g.players):
		var i = _findIndex(p.get("board"), (func(m = null): return _eq(m.get("uid"), uid)))
		if _ge(i, 0):
			return {"m": _at(p.get("board"), i), "side": p.get("side"), "idx": i}
	return null
static func liveMinions(g = null, side = null) -> Variant:
	return g.players[side].get("board").filter((func(m = null): return ((not T(m.get("isLocation"))) and (m.get("hp") > 0))))
static func spellBonus(g = null, side = null) -> Variant:
	return g.players[side].get("board").reduce((func(s = null, m = null): return (s + ((m.get("spellDmg") if T(m.get("spellDmg")) else 0) if (m.get("hp") > 0) else 0))), 0)
static func enemyCands(g = null, side = null) -> Variant:
	return (_arr(liveMinions(g, foe(side)).map(MR)) + [R(foe(side))])
static func refOf(ent = null) -> Variant:
	return ({"kind": "minion", "uid": ent.get("uid"), "side": ent.get("side")} if (not T(g0isPlayer(ent))) else {"kind": "hero", "side": ent.get("side")})
static func g0isPlayer(ent = null) -> Variant:
	return (ent.get("heroId") != null)
static func setFrozen(g = null, ent = null) -> Variant:
	if (not T(ent)):
		return null
	var was = ent.get("frozen")
	ent["frozen"] = true
	ent["frozenTurn"] = g.get("turn")
	if (not T(was)):
		emit(g, "freeze", {"ref": refOf(ent)})
	return null
static func freezeRef(g = null, ref = null) -> Variant:
	if (ref.get("kind") == "hero"):
		var p = g.players[ref.get("side")]
		if (p.get("hp") > 0):
			setFrozen(g, p)
		return null
	var f = findMinion(g, ref.get("uid"))
	if ((T(f) and (f.get("m").get("hp") > 0)) and (not T(f.get("m").get("isLocation")))):
		setFrozen(g, f.get("m"))
	return null
static func grantWindfury(m = null) -> Variant:
	if T(m.get("windfury")):
		return null
	m["windfury"] = true
	m["attacks"] += 1
	return null
static func gainCrowns(g = null, p = null, n = null) -> Variant:
	var b = p.get("crowns")
	p["crowns"] = min(20, (p.get("crowns") + n))
	if _gt(p.get("crowns"), b):
		emit(g, "coin", {"side": p.get("side"), "kind": "crowns", "n": (p.get("crowns") - b)})
	return null
static func gainCoins(g = null, p = null, n = null) -> Variant:
	var b = p.get("coins")
	p["coins"] = min(10, (p.get("coins") + n))
	if _gt(p.get("coins"), b):
		emit(g, "coin", {"side": p.get("side"), "kind": "coins", "n": (p.get("coins") - b)})
	return null
# ---------- domain.js ----------
static var DOMAIN_CARD
static func nameOf(g = null, id = null) -> Variant:
	return ((g.cards.get(_at(DOMAIN_CARD, id)) if T(g.cards.get(_at(DOMAIN_CARD, id))) else {}).get("name") if T((g.cards.get(_at(DOMAIN_CARD, id)) if T(g.cards.get(_at(DOMAIN_CARD, id))) else {}).get("name")) else id)
static func domainTax(g = null, side = null) -> Variant:
	var d = g.players[foe(side)].get("domain")
	return (1 if (T(d) and (d.get("id") == "kaleido")) else 0)
static func banquetDamage(p = null, base = null) -> Variant:
	if base == null: base = 3
	return (base + (int(floor((float(p.get("spice")) / 2))) if _gt(base, 2) else 0))
static func collapse(g = null, side = null, by = null) -> Variant:
	var p = g.players[side]
	p["domain"] = null
	p["burnout"] = (2 if _eq(g.get("active"), side) else 1)
	note(g, ("" + S(p.get("name")) + "'s Spectacle is broken."))
	emit(g, "domain", {"side": side, "on": false, "broken": true})
	if (by != null):
		draw(g, by)
	return null
static func openDomain(g = null, side = null, id = null, barrier = null, dmg = null) -> Variant:
	if dmg == null: dmg = 0
	var p = g.players[side]
	var o = foe(side)
	var rival = g.players[o].get("domain")
	var b = barrier
	if T(rival):
		emit(g, "clash", {"side": side, "a": b, "b": rival.get("barrier")})
		note(g, ("Spectacles clash: " + S(b) + " against " + S(rival.get("barrier")) + "."))
		var left = (rival.get("barrier") - b)
		b = max(0, (-left))
		if _gt(left, 0):
			g.players[o]["domain"] = _merge([rival, {"barrier": left}])
			emit(g, "barrier", {"side": o, "value": left, "delta": (left - rival.get("max"))})
		else:
			collapse(g, o, (side if _lt(left, 0) else null))
		if _ge(left, 0):
			p["burnout"] = 2
			draw(g, o)
			return false
	p["domain"] = {"id": id, "barrier": b, "max": b, "left": 2, "cast": g.get("turn"), "dmg": dmg}
	note(g, ("" + S(p.get("name")) + " opens " + S(nameOf(g, id)) + " (Barrier " + S(b) + ")."))
	emit(g, "domain", {"side": side, "on": true, "id": id, "barrier": b, "left": p.get("domain").get("left")})
	return true
static func domainHit(g = null, side = null, n = null) -> Variant:
	var p = g.players[side]
	if ((not T(p.get("domain"))) or _le(n, 0)):
		return null
	var d = _setk(p, "domain", _merge([p.get("domain"), {"barrier": max(0, (p.get("domain").get("barrier") - n))}]))
	emit(g, "barrier", {"side": side, "value": d.get("barrier"), "delta": (-n)})
	if (d.get("barrier") == 0):
		collapse(g, side, foe(side))
	return null
static func banquetCut(g = null, side = null, sd = null, base = null) -> Variant:
	var amt = (banquetDamage(g.players[side], base) + sd)
	for r in (_arr(liveMinions(g, foe(side)).map(MR)) + [R(foe(side))]):
		dealDamage(g, r, amt, side, {})
	return null
static func domainTurnStart(g = null, side = null) -> Variant:
	var d = g.players[foe(side)].get("domain")
	if ((not T(d)) or (d.get("id") != "kaleido")):
		return null
	var m = _at(_sort(liveMinions(g, side).filter((func(x = null): return ((not T(x.get("frozen"))) and (not T(x.get("isLocation")))))), (func(a = null, b = null): return (b.get("atk") - a.get("atk")))), 0)
	if T(m):
		setFrozen(g, m)
	return null
static func domainTurnEnd(g = null, side = null) -> Variant:
	var p = g.players[side]
	if _gt(p.get("burnout"), 0):
		p["burnout"] -= 1
	if ((not T(p.get("domain"))) or _eq(p.get("domain").get("cast"), g.get("turn"))):
		return null
	var d = _setk(p, "domain", _merge([p.get("domain"), {"left": (p.get("domain").get("left") - 1)}]))
	if (d.get("id") == "banquet"):
		note(g, ("Grand Banquet cuts again (" + S(d.get("left")) + " left)."))
		emit(g, "banquet", {"side": side, "left": d.get("left")})
		withSource(g, nameOf(g, "banquet"), (func(): return banquetCut(g, side, spellBonus(g, side), d.get("dmg"))))
	if (T(p.get("domain")) and _le(d.get("left"), 0)):
		p["domain"] = null
		note(g, ("" + S(p.get("name")) + "'s Spectacle closes."))
		emit(g, "domain", {"side": side, "on": false, "broken": false})
	return null
# ---------- clockwright.js ----------
static var MEMORY_MAX
static func isClockwright(g = null, side = null) -> Variant:
	return (not (not T((g.get("heroes").get(g.players[side].get("heroId")) if T(g.get("heroes").get(g.players[side].get("heroId"))) else {}).get("clockwright"))))
static func memoryActive(g = null, side = null, c = null) -> Variant:
	return (not (not ((T(c) and _gt(c.get("memory"), 0)) and _ge(g.players[side].get("memory"), c.get("memory")))))
static func memoryUpgradeActive(g = null, side = null, inst = null) -> Variant:
	var c = g.cards.get(inst.get("id"))
	if (not T(c)):
		return false
	if T(c.get("memorySpentReq")):
		return _ge(g.players[side].get("totalMemorySpent"), c.get("memorySpentReq"))
	return memoryActive(g, side, c)
static func gainMemory(g = null, side = null, n = null) -> Variant:
	var p = g.players[side]
	var before = p.get("memory")
	p["memory"] = min(MEMORY_MAX, (p.get("memory") + n))
	if (not _eq(p.get("memory"), before)):
		note(g, ("" + S(p.get("name")) + " gains " + S((p.get("memory") - before)) + " Memory (" + S(p.get("memory")) + "/" + S(MEMORY_MAX) + ")."))
		emit(g, "memory", {"side": side, "delta": (p.get("memory") - before), "value": p.get("memory")})
	return (p.get("memory") - before)
static func spendMemory(g = null, side = null, x = null) -> Variant:
	var p = g.players[side]
	if ((not _gt(x, 0)) or _lt(p.get("memory"), x)):
		return false
	p["memory"] -= x
	p["totalMemorySpent"] += x
	note(g, ("" + S(p.get("name")) + " spends " + S(x) + " Memory (" + S(p.get("memory")) + "/" + S(MEMORY_MAX) + ")."))
	emit(g, "memory", {"side": side, "delta": (-x), "value": p.get("memory")})
	for m in _it(p.get("board")):
		if ((((m.get("hp") <= 0) or T(m.get("silenced"))) or (not T((g.cards.get(m.get("id")) if T(g.cards.get(m.get("id"))) else {}).get("floodKeeper")))) or _eq(m.get("beaTurn"), g.get("turn"))):
			continue
		m["beaTurn"] = g.get("turn")
		withSource(g, m.get("name"), (func(): return heal(g, R(side), 3, side)))
		var _f64 = func():
			m["atk"] += 1
			m["hp"] += 1
			m["maxHp"] += 1
		byItself(g, m, _f64)
	return true
static func clockwrightTurnStart(g = null, side = null) -> Variant:
	for P in _it(g.players):
		P["memoryGainedThisTurn"] = false
	var p = g.players[side]
	if T(isClockwright(g, side)):
		p["healthAtStartOfLastTurn"] = p.get("hp")
	for P_2 in _it(g.players):
		for m in _it(P_2.get("board")):
			if (T(m.get("atkDebuff")) and _eq(m.get("atkDebuffUntil"), side)):
				m["atk"] += m.get("atkDebuff")
				m["atkDebuff"] = 0
				m["atkDebuffUntil"] = null
	for m_2 in _it(p.get("board")):
		if T(m_2.get("tempWindfury")):
			m_2["tempWindfury"] = false
			m_2["windfury"] = (not (not T((g.cards.get(m_2.get("id")) if T(g.cards.get(m_2.get("id"))) else {}).get("windfury"))))
	return null
static func recordFriendlyDeath(g = null, side = null, m = null) -> Variant:
	var p = g.players[side]
	p["minionDiedSinceLastTurn"] = true
	var h = p.get("deadFriendlyHistory")
	var i = _index(h, m.get("id"))
	if _ge(i, 0):
		_splice(h, i, 1, [])
	h.append(m.get("id"))
	if (h.size() > 20):
		h.pop_front()
	if (T(isClockwright(g, side)) and (not T(p.get("memoryGainedThisTurn")))):
		p["memoryGainedThisTurn"] = true
		gainMemory(g, side, 1)
	return null
static func predict(g = null, side = null, n = null, hook = null) -> Variant:
	if hook == null: hook = {}
	var p = g.players[side]
	var top = _reverse(_slice(p.get("deck"), (-n)))
	note(g, ("" + S(p.get("name")) + " predicts the top " + S(top.size()) + " card" + S(("" if (top.size() == 1) else "s")) + "."))
	if (not T(top.size())):
		applyPredict(g, side, [], (-1), hook)
		return null
	var uids = top.map((func(c = null): return c.get("uid")))
	if ((top.size() >= 2) and T(isHuman(g, side))):
		askPlayer(g, {"type": "predict", "side": side, "uids": uids, "ids": top.map((func(c_2 = null): return c_2.get("id"))), "n": n, "hook": hook})
		return null
	applyPredict(g, side, uids, aiPredictPick(g, side, top, hook), hook)
	return null
static func aiPredictPick(g = null, side = null, top = null, hook = null) -> Variant:
	var p = g.players[side]
	var next = min(MAX_MANA, (p.get("maxMana") + (0 if (T(hook.get("drawInstead")) or (hook.get("kind") == "caravan")) else 1)))
	var best = 0
	var bs = (-1000000000)
	var i = -1
	for c in top:
		i += 1
		var d = (g.cards.get(c.get("id")) if T(g.cards.get(c.get("id"))) else {})
		var cost = (d.get("cost") if T(d.get("cost")) else 0)
		var s = (((cost * 2) + (1 if (d.get("type") == "minion") else 0)) if _le(cost, next) else (-cost))
		if _gt(s, bs):
			bs = s
			best = i
	return best
static func aiPendingChoice(g = null) -> Variant:
	var pd = g.get("pending")
	if (not T(pd)):
		return 0
	if (pd.get("type") == "discover"):
		return pick(g, pd.get("choices"))
	if (pd.get("type") == "predict"):
		var p = g.players[pd.get("side")]
		var top = pd.get("uids").map((func(u = null): return _find(p.get("deck"), (func(c = null): return _eq(c.get("uid"), u))))).filter(T)
		return aiPredictPick(g, pd.get("side"), top, (pd.get("hook") if T(pd.get("hook")) else {}))
	return 0
static func applyPredict(g = null, side = null, uids = null, chosenIdx = null, hook = null) -> Variant:
	if hook == null: hook = {}
	var p = g.players[side]
	p["knownTop"] = null
	var shown = uids.map((func(u = null): return _find(p.get("deck"), (func(c = null): return _eq(c.get("uid"), u))))).filter(T)
	var chosen = ((_at(shown, chosenIdx) if T(_at(shown, chosenIdx)) else _at(shown, 0)) if _ge(chosenIdx, 0) else null)
	if T(shown.size()):
		p["deck"] = p.get("deck").filter((func(c_2 = null): return (not _has(shown, c_2))))
		for c_3 in _it(shown):
			if (not _eq(c_3, chosen)):
				p.get("deck").push_front(c_3)
		if T(chosen):
			chosen = _merge([chosen])
			p.get("deck").append(chosen)
			p["knownTop"] = chosen.get("uid")
	emit(g, "predict", {"side": side, "n": shown.size()})
	match hook.get("kind"):
		"almanac":
			if T(chosen):
				chosen["costMod"] = ((chosen.get("costMod") if T(chosen.get("costMod")) else 0) - 1)
		"caravan":
			if (_ge(p.get("memory"), 2) and T(p.get("deck").size())):
				draw(g, side)
		"remember":
			if (T(hook.get("drawInstead")) and T(chosen)):
				draw(g, side)
				var _f65 = func():
					var hit = dealDamage(g, R(side), 1, null, {})
					note(g, ("" + S(p.get("name")) + " remembers: draws the chosen card" + S((" and takes 1 damage" if T(hit) else "")) + "."))
				withSource(g, null, _f65)
		_:
			pass
	if T(hook.get("after")):
		runClockwrightAfter(g, side, hook.get("after"))
	return null
static func runClockwrightAfter(g = null, side = null, after = null) -> Variant:
	if _eq(after, "captain"):
		summonN(g, side, "tok_candle_wisp", 2)
	return null
static var CLOCKWRIGHT_EFFECTS
static func CLOCKWRIGHT_EFFECTS_sundial(_a66 = null) -> Variant:
	var g = _a66.get("g")
	var side = _a66.get("side")
	predict(g, side, 2, {"kind": "sundial"})
	return null
static func CLOCKWRIGHT_EFFECTS_thief(_a67 = null) -> Variant:
	var g = _a67.get("g")
	var side = _a67.get("side")
	var p = _a67.get("p")
	var n = p.get("deck").size()
	var at = (n - int(floor((g.get("rng").call() * min(3, (n + 1))))))
	_splice(p.get("deck"), max(0, at), 0, [mk(g, "tok_stolen_cog")])
	emit(g, "shuffle", {"side": side, "id": "tok_stolen_cog", "count": 1})
	return null
static func CLOCKWRIGHT_EFFECTS_old_brass(_a68 = null) -> Variant:
	var g = _a68.get("g")
	var side = _a68.get("side")
	var up = _a68.get("up")
	var tm = _a68.get("tm")
	var buff = _a68.get("buff")
	if T(tm):
		buff.call(tm.get("m"), 1, 1)
		tm.get("m")["taunt"] = true
	if T(up):
		draw(g, side)
	return null
static func CLOCKWRIGHT_EFFECTS_caravan(_a69 = null) -> Variant:
	var g = _a69.get("g")
	var side = _a69.get("side")
	predict(g, side, 2, {"kind": "caravan"})
	return null
static func CLOCKWRIGHT_EFFECTS_spyglass(_a70 = null) -> Variant:
	var g = _a70.get("g")
	var side = _a70.get("side")
	var target = _a70.get("target")
	var p = _a70.get("p")
	var o = _a70.get("o")
	var up = _a70.get("up")
	var hit = _a70.get("hit")
	var tm = _a70.get("tm")
	var pool = o.get("hand").filter((func(c = null): return (not T(c.get("revealed")))))
	var shown = []
	var i = 0
	while ((i < 2) and T(pool.size())):
		var c_2 = _at(_splice(pool, int(floor((g.get("rng").call() * pool.size()))), 1, []), 0)
		c_2["revealed"] = true
		shown.append(c_2)
		i += 1
	if T(shown.size()):
		note(g, ("" + S(p.get("name")) + " reveals " + S(_join(shown.map((func(c_3 = null): return g.cards.get(c_3.get("id")).get("name"))), " & ")) + " in " + S(o.get("name")) + "'s hand."))
		emit(g, "reveal", {"side": side, "ids": shown.map((func(c_4 = null): return c_4.get("id")))})
	if (T(up) and T(tm)):
		hit.call(target, 2)
	return null
static func CLOCKWRIGHT_EFFECTS_doorman(_a71 = null) -> Variant:
	var g = _a71.get("g")
	var side = _a71.get("side")
	gainMemory(g, side, 1)
	return null
static func CLOCKWRIGHT_EFFECTS_rewound(_a72 = null) -> Variant:
	var g = _a72.get("g")
	var side = _a72.get("side")
	var tm = _a72.get("tm")
	if T(tm):
		tm.get("m")["hp"] = 0
	sweepDeaths(g)
	gainMemory(g, side, 2)
	draw(g, side)
	return null
static func CLOCKWRIGHT_EFFECTS_courser(_a73 = null) -> Variant:
	var up = _a73.get("up")
	var self_2 = _a73.get("self")
	var buff = _a73.get("buff")
	if (T(up) and T(self_2)):
		buff.call(self_2.get("m"), 1, 1)
		self_2.get("m")["taunt"] = true
	return null
static func CLOCKWRIGHT_EFFECTS_smoke(_a74 = null) -> Variant:
	var g = _a74.get("g")
	var side = _a74.get("side")
	var target = _a74.get("target")
	var sd = _a74.get("sd")
	var up = _a74.get("up")
	var hit = _a74.get("hit")
	var tm = _a74.get("tm")
	if T(tm):
		if T(up):
			silenceMinion(g, target)
		var m = tm.get("m")
		if _gt(m.get("atk"), 1):
			m["atkDebuff"] = ((m.get("atkDebuff") if T(m.get("atkDebuff")) else 0) + (m.get("atk") - 1))
			m["atk"] = 1
			m["atkDebuffUntil"] = side
		if T(up):
			hit.call(target, (2 + sd))
	return null
static func CLOCKWRIGHT_EFFECTS_wrecker(_a75 = null) -> Variant:
	var target = _a75.get("target")
	var up = _a75.get("up")
	var hit = _a75.get("hit")
	var enemyMin = _a75.get("enemyMin")
	var tm = _a75.get("tm")
	if T(up):
		for m in enemyMin.call():
			hit.call(MR(m), 2)
	else:
		if T(tm):
			hit.call(target, 2)
	return null
static func CLOCKWRIGHT_EFFECTS_clock_hand(_a76 = null) -> Variant:
	var g = _a76.get("g")
	var side = _a76.get("side")
	var tm = _a76.get("tm")
	dealDamage(g, R(side), 3, null, {})
	if T(tm):
		tm.get("m")["hp"] = 0
	return null
static func CLOCKWRIGHT_EFFECTS_duelist(_a77 = null) -> Variant:
	var g = _a77.get("g")
	var target = _a77.get("target")
	var up = _a77.get("up")
	var hit = _a77.get("hit")
	var tm = _a77.get("tm")
	if T(tm):
		var board = g.players[tm.get("side")].get("board")
		var adj = [_at(board, (tm.get("idx") - 1)), _at(board, (tm.get("idx") + 1))].filter((func(m = null): return ((T(m) and (not T(m.get("isLocation")))) and (m.get("hp") > 0))))
		hit.call(target, 3)
		if T(up):
			for m_2 in adj:
				hit.call(MR(m_2), 2)
	return null
static func CLOCKWRIGHT_EFFECTS_veteran(_a78 = null) -> Variant:
	var up = _a78.get("up")
	var self_2 = _a78.get("self")
	if ((T(up) and T(self_2)) and (not T(self_2.get("m").get("windfury")))):
		self_2.get("m")["tempWindfury"] = true
		grantWindfury(self_2.get("m"))
	return null
static func CLOCKWRIGHT_EFFECTS_bruiser(_a79 = null) -> Variant:
	var g = _a79.get("g")
	var side = _a79.get("side")
	var up = _a79.get("up")
	var self_2 = _a79.get("self")
	var buff = _a79.get("buff")
	if (T(up) and T(self_2)):
		buff.call(self_2.get("m"), 2, 2)
		heal(g, R(side), 4, side)
	return null
static func CLOCKWRIGHT_EFFECTS_shattered_dial(_a80 = null) -> Variant:
	var g = _a80.get("g")
	var sd = _a80.get("sd")
	var up = _a80.get("up")
	var hit = _a80.get("hit")
	var enemyMin = _a80.get("enemyMin")
	var tg = enemyMin.call()
	var amt = ((5 if T(up) else 3) + sd)
	for m in tg:
		hit.call(MR(m), amt)
	if T(up):
		for m_2 in tg:
			if (m_2.get("hp") > 0):
				setFrozen(g, m_2)
	return null
static func CLOCKWRIGHT_EFFECTS_almanac(_a81 = null) -> Variant:
	var g = _a81.get("g")
	var side = _a81.get("side")
	predict(g, side, 3, {"kind": "almanac"})
	return null
static func CLOCKWRIGHT_EFFECTS_bargain(_a82 = null) -> Variant:
	var g = _a82.get("g")
	var side = _a82.get("side")
	draw(g, foe(side))
	draw(g, side)
	draw(g, side)
	gainMemory(g, side, 1)
	return null
static func CLOCKWRIGHT_EFFECTS_cuckoo(_a83 = null) -> Variant:
	var g = _a83.get("g")
	var side = _a83.get("side")
	var p = _a83.get("p")
	var up = _a83.get("up")
	var tm = _a83.get("tm")
	if T(tm):
		setFrozen(g, tm.get("m"))
	if (T(up) and _lt(p.get("hand").size(), MAX_HAND)):
		var i = _mapi(p.get("deck"), (func(c = null, k = null): return k)).filter((func(k_2 = null): return ((g.cards.get(_at(p.get("deck"), k_2).get("id")) if T(g.cards.get(_at(p.get("deck"), k_2).get("id"))) else {}).get("type") == "spell"))).pop_back()
		if (i != null):
			var _f84 = func():
				var c_2 = _merge([_at(_splice(p.get("deck"), i, 1, []), 0)])
				p.get("hand").append(c_2)
				emit(g, "draw", ({"side": side, "id": c_2.get("id"), "uid": c_2.get("uid")} if (_eq(side, 0) or T(g.get("human1"))) else {"side": side}))
			_f84.call()
	return null
static func CLOCKWRIGHT_EFFECTS_heartbeat(_a85 = null) -> Variant:
	var g = _a85.get("g")
	var side = _a85.get("side")
	var up = _a85.get("up")
	var tm = _a85.get("tm")
	var buff = _a85.get("buff")
	heal(g, R(side), 5, side)
	if ((T(up) and T(tm)) and _eq(tm.get("side"), side)):
		buff.call(tm.get("m"), 2, 2)
		tm.get("m")["lifesteal"] = true
	return null
static func CLOCKWRIGHT_EFFECTS_forking_paths(_a86 = null) -> Variant:
	var g = _a86.get("g")
	var side = _a86.get("side")
	var p = _a86.get("p")
	var _f87 = func(id = null):
		var c = g.cards.get(id)
		return (_gt(c.get("memory"), 0) and (not T(c.get("token"))))
	var pool = shuffle(g, g.cards.keys().filter(_f87))
	var choices = _slice(pool, 0, 3)
	if (not T(choices.size())):
		return null
	if T(isHuman(g, side)):
		askPlayer(g, {"type": "discover", "side": side, "choices": choices, "title": "Discover", "titleTH": "ค้นหา", "discount": 1})
	else:
		if _lt(p.get("hand").size(), MAX_HAND):
			var inst = mk(g, pick(g, choices))
			inst["tmpCostMod"] = (-1)
			inst["tmpCostTurn"] = g.get("turn")
			p.get("hand").append(inst)
	return null
static func CLOCKWRIGHT_EFFECTS_archivist(_a88 = null) -> Variant:
	var g = _a88.get("g")
	var side = _a88.get("side")
	var up = _a88.get("up")
	draw(g, side)
	draw(g, side)
	dealDamage(g, R(side), 3, null, {})
	if T(up):
		draw(g, side)
	return null
static func CLOCKWRIGHT_EFFECTS_captain(_a89 = null) -> Variant:
	var g = _a89.get("g")
	var side = _a89.get("side")
	var up = _a89.get("up")
	predict(g, side, 2, {"kind": "captain", "after": ("captain" if T(up) else null)})
	return null
static func CLOCKWRIGHT_EFFECTS_forgetting(_a90 = null) -> Variant:
	var g = _a90.get("g")
	var side = _a90.get("side")
	var o = _a90.get("o")
	var up = _a90.get("up")
	var enemyMin = _a90.get("enemyMin")
	for m in enemyMin.call():
		silenceMinion(g, MR(m))
	if T(up):
		var t = pick(g, enemyMin.call())
		if T(t):
			o["board"] = o.get("board").filter((func(x = null): return (not _eq(x, t))))
			note(g, ("" + S(t.get("name")) + " is erased from the timeline."))
			emit(g, "exile", {"uid": t.get("uid"), "side": foe(side)})
	return null
static func CLOCKWRIGHT_EFFECTS_restored(_a91 = null) -> Variant:
	var g = _a91.get("g")
	var side = _a91.get("side")
	var p = _a91.get("p")
	var up = _a91.get("up")
	var ids = _reverse(_slice(p.get("deadFriendlyHistory"), (-2)))
	for id in _it(ids):
		if (_ge(p.get("board").size(), MAX_BOARD) or (not T(g.cards.get(id)))):
			break
		var m = makeMinion(g, id, side)
		m["dr"] = null
		m["drSilenced"] = true
		if T(up):
			m["rush"] = true
		enterBoard(g, side, m)
	return null
static func CLOCKWRIGHT_EFFECTS_lake_queen(_a92 = null) -> Variant:
	var g = _a92.get("g")
	var side = _a92.get("side")
	var up = _a92.get("up")
	var hit = _a92.get("hit")
	var enemyMin = _a92.get("enemyMin")
	for m in enemyMin.call():
		setFrozen(g, m)
	if T(up):
		for r in (_arr(enemyMin.call().filter((func(m_2 = null): return T(m_2.get("frozen")))).map(MR)) + [R(foe(side))]):
			hit.call(r, 4)
	return null
static func CLOCKWRIGHT_EFFECTS_long_plan(_a93 = null) -> Variant:
	var g = _a93.get("g")
	var side = _a93.get("side")
	var p = _a93.get("p")
	var up = _a93.get("up")
	draw(g, side)
	draw(g, side)
	if T(up):
		for c in p.get("hand"):
			c["tmpCostMod"] = (((c.get("tmpCostMod") if T(c.get("tmpCostMod")) else 0) if _eq(c.get("tmpCostTurn"), g.get("turn")) else 0) - 2)
			c["tmpCostTurn"] = g.get("turn")
	return null
static func CLOCKWRIGHT_EFFECTS_sun_eater(_a94 = null) -> Variant:
	var g = _a94.get("g")
	var p = _a94.get("p")
	var up = _a94.get("up")
	var self_2 = _a94.get("self")
	for P in _it(g.players):
		for m in _it(P.get("board")):
			if ((T(m.get("isLocation")) or (m.get("hp") <= 0)) or (T(self_2) and (m.get("uid") == self_2.get("m").get("uid")))):
				continue
			m["atk"] = 1
			m["hp"] = 1
			m["maxHp"] = 1
			m["atkDebuff"] = 0
			m["atkDebuffUntil"] = null
			setFrozen(g, m)
	if (T(up) and _lt(p.get("hand").size(), MAX_HAND)):
		p.get("hand").append(mk(g, "tok_turn_back_the_clock"))
	return null
static func CLOCKWRIGHT_EFFECTS_turn_back(_a95 = null) -> Variant:
	var g = _a95.get("g")
	var side = _a95.get("side")
	var p = _a95.get("p")
	var to = min(p.get("maxHp"), p.get("healthAtStartOfLastTurn"))
	if _gt(to, p.get("hp")):
		heal(g, R(side), (to - p.get("hp")), side)
	return null
static func CLOCKWRIGHT_EFFECTS_noon(_a96 = null) -> Variant:
	var g = _a96.get("g")
	var elem = _a96.get("elem")
	var p = _a96.get("p")
	if _ge(p.get("totalMemorySpent"), (g.cards.get("clk_noon_blade_of_day") if T(g.cards.get("clk_noon_blade_of_day")) else {}).get("memorySpentReq")):
		var w = g.cards.get("clk_noonday_blade")
		p["weapon"] = {"id": "clk_noonday_blade", "name": w.get("name"), "atk": w.get("atk"), "durability": w.get("durability"), "maxDurability": w.get("durability"), "refine": 0, "elem": null, "lifesteal": false, "immuneAttack": true}
		p["heroAttacks"] = (0 if T(p.get("heroAttacked")) else 1)
		note(g, ("" + S(p.get("name")) + " equips " + S(w.get("name")) + "!"))
	return null
static func CLOCKWRIGHT_EFFECTS_thirteenth(_a97 = null) -> Variant:
	var g = _a97.get("g")
	var side = _a97.get("side")
	var p = _a97.get("p")
	var o = _a97.get("o")
	var up = _a97.get("up")
	var hit = _a97.get("hit")
	var enemyMin = _a97.get("enemyMin")
	var total = min(16, (6 + p.get("totalMemorySpent")))
	var k = 0
	while _lt(k, total):
		if (o.get("hp") <= 0):
			break
		var t = pick(g, (_arr(enemyMin.call().map(MR)) + [R(foe(side))]))
		if T(t):
			hit.call(t, 1)
		k += 1
	if (T(up) and (o.get("hp") > 0)):
		hit.call(R(foe(side)), 4)
	return null
static func runClockwright(g = null, e = null, side = null, target = null, source = null, isSpell = null, elem = null, sd = null) -> Variant:
	var p = g.players[side]
	var o = g.players[foe(side)]
	var up = (not (not T(g.get("clockUp"))))
	var _f98 = func(ref = null, amt = null, op = null):
		if op == null: op = {}
		return dealDamage(g, ref, amt, side, _merge([{"elem": elem}, op]))
	var hit = _f98
	var enemyMin = (func(): return liveMinions(g, foe(side)))
	var self_2 = (findMinion(g, source.get("uid")) if (T(source) and (source.get("kind") == "minion")) else null)
	var tm = (findMinion(g, target.get("uid")) if (T(target) and (target.get("kind") == "minion")) else null)
	var _f99 = func(m = null, a = null, h = null):
		m["atk"] += a
		m["hp"] += h
		m["maxHp"] += h
	var buff = _f99
	var run = _at(CLOCKWRIGHT_EFFECTS, e.get("key"))
	if T(run):
		run.call({"g": g, "e": e, "side": side, "target": target, "source": source, "isSpell": isSpell, "elem": elem, "sd": sd, "p": p, "o": o, "up": up, "hit": hit, "enemyMin": enemyMin, "self": self_2, "tm": tm, "buff": buff})
	else:
		_setk(UNSUPPORTED, (S("clock:") + S(e.get("key"))), true)
	return null
# ---------- combat.js ----------
static func heroElem(g = null, side = null) -> Variant:
	return (g.get("heroes").get(g.players[side].get("heroId")).get("elem") if T(g.get("heroes").get(g.players[side].get("heroId")).get("elem")) else null)
static func dealDamage(g = null, ref = null, amt = null, srcSide = null, opts = null) -> Variant:
	if opts == null: opts = {}
	if _le(amt, 0):
		return 0
	if (T(opts.get("strike")) and (ref.get("kind") == "minion")):
		var f = findMinion(g, ref.get("uid"))
		var k = (("dodge" if T(f.get("m").get("dodge")) else ("parry" if T(f.get("m").get("parry")) else null)) if T(f) else f)
		if T(k):
			f.get("m")[k] = false
			emit(g, k, {"uid": ref.get("uid"), "side": f.get("side")})
			tally(g, ref, 0)
			return 0
	var weak = false
	var adv = null
	var ae = (opts.get("elem") if T(opts.get("elem")) else null)
	if (T(ae) and T(_at(ELEMENT_ADVANTAGE, ae))):
		var te = null
		if (ref.get("kind") == "hero"):
			te = heroElem(g, ref.get("side"))
		else:
			var f_2 = findMinion(g, ref.get("uid"))
			if T(f_2):
				te = elementOf(g.cards.get(f_2.get("m").get("id")))
		if (T(te) and _eq(_at(ELEMENT_ADVANTAGE, ae), te)):
			adv = {"ae": ae, "te": te, "base": amt}
			amt = max((amt + 1), int(ceil((amt * 1.5))))
			weak = true
	if (ref.get("kind") == "minion"):
		var f_3 = findMinion(g, ref.get("uid"))
		if (T(f_3) and T(f_3.get("m").get("judged"))):
			f_3.get("m")["judged"] = false
			amt *= 2
	var dealt = 0
	var targetSide = null
	var f_4 = (findMinion(g, ref.get("uid")) if (ref.get("kind") == "minion") else null)
	var P = (g.players[ref.get("side")] if (ref.get("kind") == "hero") else (g.players[f_4.get("side")] if T(f_4) else f_4))
	if (T(P) and _gt(P.get("guard"), 0)):
		var a = min(P.get("guard"), amt)
		P["guard"] -= a
		amt -= a
		if _le(amt, 0):
			tally(g, ref, 0)
			return 0
	if (ref.get("kind") == "hero"):
		targetSide = ref.get("side")
		var p = g.players[ref.get("side")]
		var hp0 = p.get("hp")
		var armor0 = p.get("armor")
		var rem = amt
		if (T(p.get("temperedGlass")) and (not T(opts.get("pierceTempered")))):
			p["temperedGlass"] = false
			emit(g, "tempered", {"side": ref.get("side"), "on": false})
			tally(g, ref, 0)
			return 0
		if ((p.get("armor") > 0) and (not T(opts.get("pierce")))):
			var a_2 = min(p.get("armor"), rem)
			p["armor"] -= a_2
			rem -= a_2
		p["hp"] -= rem
		dealt = amt
		emit(g, "dmg", _merge([{"ref": ref, "amt": amt, "weak": weak, "hp0": hp0, "armor0": armor0, "hp": p.get("hp"), "armor": p.get("armor")}, ({"adv": adv} if T(adv) else adv)]))
		tally(g, ref, (-amt), (armor0 - p.get("armor")))
		if (((T(p.get("domain")) and (srcSide != null)) and (srcSide != null)) and (not _eq(srcSide, ref.get("side")))):
			domainHit(g, ref.get("side"), amt)
	else:
		var f_5 = findMinion(g, ref.get("uid"))
		if (not T(f_5)):
			return 0
		targetSide = f_5.get("side")
		var m = f_5.get("m")
		if ((T(opts.get("strike")) and _gt(m.get("block"), 0)) and (not _eq(m.get("blockTurn"), g.get("turn")))):
			var by = min(m.get("block"), amt)
			m["blockTurn"] = g.get("turn")
			amt -= by
			emit(g, "block", {"uid": m.get("uid"), "side": m.get("side"), "by": by, "left": amt})
			if _le(amt, 0):
				tally(g, ref, 0)
				return 0
		if (T(m.get("shield")) and (not T(opts.get("pierce")))):
			m["shield"] = false
			emit(g, "pop", {"uid": m.get("uid")})
			tally(g, ref, 0)
			return 0
		var hp0_2 = m.get("hp")
		m["hp"] -= amt
		var hp = m.get("hp")
		if (T(opts.get("poison")) and (m.get("hp") > 0)):
			m["hp"] = 0
			emit(g, "poison", {"ref": {"kind": "minion", "uid": m.get("uid"), "side": m.get("side")}})
		if (T(opts.get("freeze")) and (m.get("hp") > 0)):
			setFrozen(g, m)
		dealt = amt
		emit(g, "dmg", _merge([{"ref": ref, "amt": amt, "weak": weak, "hp0": hp0_2, "hp": hp}, ({"adv": adv} if T(adv) else adv)]))
		tally(g, ref, (-amt))
		adaptAfterHit(g, m)
		musicAfterHit(g, m)
	if ((((dealt > 0) and T(opts.get("lifesteal"))) and (srcSide != null)) and (srcSide != null)):
		heal(g, R(srcSide), dealt, srcSide)
	if ((((dealt > 0) and (srcSide != null)) and (srcSide != null)) and (not _eq(targetSide, srcSide))):
		trackQuest(g, srcSide, "damage_dealt", dealt)
	return dealt
static var BLEED
static func bleedMinion(g = null, ref = null, x = null) -> Variant:
	var f = (findMinion(g, ref.get("uid")) if (T(ref) and (ref.get("kind") == "minion")) else ((ref.get("kind") == "minion") if T(ref) else ref))
	if ((((not T(f)) or (not _gt(x, 0))) or (f.get("m").get("hp") <= 0)) or T(f.get("m").get("isLocation"))):
		return null
	var m = f.get("m")
	if (not _gt(m.get("bleed"), 0)):
		m["bleed"] = 0
		m["bleedIn"] = 2
		m["bleedLeft"] = 2
	m["bleed"] += x
	emit(g, "bleed", {"uid": m.get("uid"), "side": f.get("side"), "x": m.get("bleed")})
	return null
static func stopBleed(g = null, m = null, healed = null) -> Variant:
	if healed == null: healed = false
	if (not _gt(m.get("bleed"), 0)):
		return null
	var _t100 = 0
	m["bleedLeft"] = _t100
	m["bleedIn"] = _t100
	m["bleed"] = _t100
	if T(healed):
		emit(g, "bleedstop", {"uid": m.get("uid"), "side": m.get("side")})
	return null
static func tickBleed(g = null) -> Variant:
	for s in _it([g.get("active"), foe(g.get("active"))]):
		for m in _it(_arr(g.players[s].get("board"))):
			if ((not _gt(m.get("bleed"), 0)) or (m.get("hp") <= 0)):
				continue
			if (_inc(m, "bleedIn", -1, false) > 0):
				continue
			var x = m.get("bleed")
			emit(g, "bleedhit", {"uid": m.get("uid"), "side": s, "x": x, "last": _le(m.get("bleedLeft"), 1)})
			if (_inc(m, "bleedLeft", -1, false) > 0):
				m["bleedIn"] = 2
			else:
				stopBleed(g, m)
			withSource(g, "Bleed", (func(): return dealDamage(g, MR(m), x, null, {})))
	resolveDeaths(g)
	return null
static func heal(g = null, ref = null, amt = null, srcSide = null) -> Variant:
	if srcSide == null: srcSide = null
	var ent = [null]
	var ts = [null]
	if (ref.get("kind") == "hero"):
		ent[0] = g.players[ref.get("side")]
		ts[0] = ref.get("side")
	else:
		var f = findMinion(g, ref.get("uid"))
		if (not T(f)):
			return 0
		ent[0] = f.get("m")
		ts[0] = f.get("side")
	if ((ref.get("kind") == "minion") and _gt(amt, 0)):
		stopBleed(g, ent[0], true)
	var gain = max(0, min(amt, (ent[0].get("maxHp") - ent[0].get("hp"))))
	var over = _gt(amt, gain)
	var hp0 = ent[0].get("hp")
	ent[0]["hp"] += gain
	emit(g, "heal", {"ref": ref, "amt": gain, "hp0": hp0, "hp": ent[0].get("hp")})
	if T(gain):
		tally(g, ref, gain)
	if ((srcSide != null) and _eq(ts[0], srcSide)):
		trackQuest(g, srcSide, "heal_or_buff", 1)
	if (((T(over) and (ref.get("kind") == "minion")) and T(ent[0].get("overheal"))) and (ent[0].get("hp") > 0)):
		emit(g, "overheal", {"uid": ent[0].get("uid"), "side": ts[0]})
		withSource(g, ent[0].get("name"), (func(): return runEffect(g, ent[0].get("overheal"), ts[0], MR(ent[0]), MR(ent[0]), false, false)))
	return gain
static func silenceMinion(g = null, ref = null) -> Variant:
	var f = findMinion(g, ref.get("uid"))
	if (not T(f)):
		return null
	var m = f.get("m")
	var d = g.cards.get(m.get("id"))
	emit(g, "silence", {"ref": {"kind": "minion", "uid": m.get("uid"), "side": m.get("side")}})
	m["atkDebuff"] = 0
	m["atkDebuffUntil"] = null
	m["tempWindfury"] = false
	stopBleed(g, m)
	if T(m.get("windfury")):
		m["attacks"] = max(0, (m.get("attacks") - 1))
	_assign(m, [{"judged": false, "charge": false, "taunt": false, "shield": false, "poison": false, "stealth": false, "rush": false, "lifesteal": false, "cleave": false, "thorns": 0, "block": 0, "dodge": false, "parry": false, "deflect": false, "windfury": false, "spellDmg": 0, "spellGrow": false, "spellShuriken": false, "freezeAttacker": false, "frozen": false, "reborn": false, "elusive": false, "overheal": null, "dr": null, "silenced": true}])
	if T(m.get("titan")):
		m["titan"] = false
	m["atk"] = d.get("atk")
	m["maxHp"] = d.get("hp")
	m["hp"] = min(m.get("hp"), m.get("maxHp"))
	m["ench"] = []
	enchSeen(m)
	return null
static func enterBoard(g = null, side = null, m = null, at = null) -> Variant:
	var p = g.players[side]
	if _ge(p.get("board").size(), MAX_BOARD):
		return null
	_splice(p.get("board"), (p.get("board").size() if (at == null) else min(at, p.get("board").size())), 0, [m])
	emit(g, "summon", {"uid": m.get("uid"), "side": side, "id": m.get("id")})
	return m
static func summonN(g = null, side = null, token = null, n = null, at = null) -> Variant:
	var p = g.players[side]
	var i = 0
	while _lt(i, n):
		if _ge(p.get("board").size(), MAX_BOARD):
			note(g, "The board is full.")
			break
		enterBoard(g, side, makeMinion(g, token, side), (at if (at == null) else (at + i)))
		i += 1
	return null
static func lowerAtk(atk = null, n = null) -> Variant:
	return min(atk, max(1, (atk - n)))
static func sweepDeaths(g = null) -> Variant:
	var guard = 60
	while (guard > 0):
		var dead = []
		for s in _it([g.get("active"), foe(g.get("active"))]):
			var p = g.players[s]
			var row = p.get("board")
			var gone = row.filter((func(m = null): return (m.get("hp") <= 0)))
			if (not T(gone.size())):
				continue
			p["board"] = row.filter((func(m_2 = null): return (m_2.get("hp") > 0)))
			for m_3 in gone:
				dead.append({"m": m_3, "s": s, "row": row})
		if (not T(dead.size())):
			return null
		for _e101 in _it(dead):
			var m_4 = _e101.get("m")
			var s_2 = _e101.get("s")
			emit(g, "die", {"uid": m_4.get("uid"), "side": s_2})
		for _e102 in _it(dead):
			var m_5 = _e102.get("m")
			var s_3 = _e102.get("s")
			if (not T(m_5.get("isLocation"))):
				g.players[s_3].get("graveyard").append(m_5.get("id"))
				recordFriendlyDeath(g, s_3, m_5)
				musicOnDeath(g, s_3)
		var born = {}
		for _e103 in _it(dead):
			var m_6 = _e103.get("m")
			var s_4 = _e103.get("s")
			var row_2 = _e103.get("row")
			if (((not T(m_6.get("dr"))) and (not T(m_6.get("reborn")))) or T(m_6.get("isLocation"))):
				continue
			var from = g.get("events").size()
			if T(m_6.get("dr")):
				runDeathrattle(g, m_6, s_4, slotAfterDeath(g.players[s_4].get("board"), row_2, m_6, born))
			if (T(m_6.get("reborn")) and _lt(g.players[s_4].get("board").size(), MAX_BOARD)):
				var own = _slice(g.get("events"), from).filter((func(e = null): return ((e.get("type") == "summon") and _eq(e.get("side"), s_4)))).size()
				var prevGold = g.get("goldCtx")
				g["goldCtx"] = (not (not T(m_6.get("golden"))))
				var back = makeMinion(g, m_6.get("id"), s_4)
				g["goldCtx"] = prevGold
				back["hp"] = 1
				back["reborn"] = false
				emit(g, "reborn", {"uid": back.get("uid"), "side": s_4, "id": m_6.get("id")})
				enterBoard(g, s_4, back, (slotAfterDeath(g.players[s_4].get("board"), row_2, m_6, born) + own))
			_setk(born, m_6.get("uid"), _slice(g.get("events"), from).filter((func(e_2 = null): return ((e_2.get("type") == "summon") and _eq(e_2.get("side"), s_4)))).map((func(e_3 = null): return e_3.get("uid"))))
		guard -= 1
	return null
static func slotAfterDeath(board = null, row = null, m = null, born = null) -> Variant:
	var j = (_index(row, m) - 1)
	while _ge(j, 0):
		var ids = ([_at(row, j).get("uid")] + _arr(_or(born.get(_at(row, j).get("uid")), [])))
		var k = (board.size() - 1)
		while _ge(k, 0):
			if _has(ids, _at(board, k).get("uid")):
				return (k + 1)
			k -= 1
		j -= 1
	return 0
static func runDeathrattle(g = null, m = null, s = null, at = null) -> Variant:
	return withSource(g, m.get("name"), (func(): return deathrattle(g, m, s, at)))
static func deathrattle(g = null, m = null, s = null, at = null) -> Variant:
	var d = m.get("dr")
	var prevGold = g.get("goldCtx")
	g["goldCtx"] = (not (not T(m.get("golden"))))
	emit(g, "deathrattle", {"uid": m.get("uid"), "side": s, "id": m.get("id")})
	var from = g.get("events").size()
	if (d.get("kind") == "summon"):
		summonN(g, s, d.get("token"), (d.get("n") if T(d.get("n")) else 1), at)
	else:
		if (d.get("kind") == "randomEnemyDamage"):
			var t = pick(g, enemyCands(g, s))
			if T(t):
				dealDamage(g, t, d.get("amount"), s, {})
		else:
			if (d.get("kind") == "aoeAll"):
				for r in (_arr(liveMinions(g, foe(s)).map(MR)) + [R(foe(s))]):
					dealDamage(g, r, d.get("amount"), s, {})
			else:
				runEffect(g, d, s, null, m, false, false)
	g["goldCtx"] = prevGold
	var i = from
	while _lt(i, g.get("events").size()):
		_at(g.get("events"), i)["dr"] = m.get("uid")
		i += 1
	return null
static func resolveDeaths(g = null) -> Variant:
	if T(g.get("over")):
		return null
	sweepDeaths(g)
	if T(checkBossPhase2(g)):
		sweepDeaths(g)
	checkOver(g)
	return null
static func checkOver(g = null) -> Variant:
	if T(g.get("over")):
		return null
	var d0 = (g.players[0].get("hp") <= 0)
	var d1 = (g.players[1].get("hp") <= 0)
	if (T(d0) or T(d1)):
		g["over"] = true
		g["winner"] = ((-1) if (T(d0) and T(d1)) else (1 if T(d0) else 0))
		emit(g, "over", {"winner": g.get("winner")})
	return null
static func checkBossPhase2(g = null) -> Variant:
	if T(g.get("over")):
		return false
	var p = g.players[1]
	var e = g.players[0]
	var h = g.get("heroes").get(p.get("heroId"))
	if (((((not T(h.get("boss"))) or T(p.get("enraged"))) or (p.get("hp") <= 0)) or (e.get("hp") <= 0)) or (p.get("hp") > int(floor((p.get("maxHp") * 0.5))))):
		return false
	p["enraged"] = true
	note(g, ("⚠ " + S((h.get("p2Name") if T(h.get("p2Name")) else "PHASE 2")) + " — " + S(h.get("name")) + " POWER UP! " + S((h.get("p2Desc") if T(h.get("p2Desc")) else ""))))
	emit(g, "phase2", {})
	withSource(g, h.get("name"), (func(): return phase2(g, (h.get("p2Effect") if T(h.get("p2Effect")) else {}), p, e)))
	return true
static func phase2(g = null, fx = null, p = null, e = null) -> Variant:
	if (T(fx.get("stripWeapon")) and T(e.get("weapon"))):
		e["weapon"] = null
		e["heroAttacks"] = 0
		emit(g, "weaponbreak", {"side": e.get("side")})
	if T(fx.get("destroyLocations")):
		e["board"] = e.get("board").filter((func(m = null): return (not T(m.get("isLocation")))))
	if T(fx.get("heal")):
		heal(g, R(1), fx.get("heal"), 1)
	if T(fx.get("armor")):
		p["armor"] += fx.get("armor")
	if T(fx.get("buffAllies")):
		var _t104 = fx.get("buffAllies")
		var a = _at(_t104, 0)
		var b = _at(_t104, 1)
		for m_3 in p.get("board").filter((func(m_2 = null): return ((m_2.get("hp") > 0) and (not T(m_2.get("isLocation")))))):
			m_3["atk"] += a
			m_3["hp"] += b
			m_3["maxHp"] += b
	if T(fx.get("silenceEnemies")):
		for m_4 in liveMinions(g, 0):
			silenceMinion(g, MR(m_4))
	if T(fx.get("freezeEnemies")):
		for m_5 in liveMinions(g, 0):
			setFrozen(g, m_5)
			m_5["atk"] = lowerAtk(m_5.get("atk"), 1)
	if T(fx.get("aoe")):
		for m_6 in liveMinions(g, 0):
			dealDamage(g, MR(m_6), fx.get("aoe"), 1, {"elem": (fx.get("elem") if T(fx.get("elem")) else "shadow")})
	if T(fx.get("heroDmg")):
		dealDamage(g, R(0), fx.get("heroDmg"), 1, {"elem": (fx.get("elem") if T(fx.get("elem")) else "shadow")})
	if T(fx.get("summonToken")):
		enterBoard(g, 1, makeMinion(g, fx.get("summonToken"), 1))
	return null
# ---------- effects.js ----------
static var UNSUPPORTED
static var DUEL_ROUNDS
static func buffHandCard(c = null, type = null, atk = null, hp = null) -> Variant:
	if _eq(type, "weapon"):
		c["bonusAtk"] = ((c.get("bonusAtk") if T(c.get("bonusAtk")) else 0) + atk)
		c["bonusDur"] = ((c.get("bonusDur") if T(c.get("bonusDur")) else 0) + hp)
	else:
		c["atkBuff"] = ((c.get("atkBuff") if T(c.get("atkBuff")) else 0) + atk)
		c["hpBuff"] = ((c.get("hpBuff") if T(c.get("hpBuff")) else 0) + hp)
	return null
static func addMods(g = null, e = null, side = null, p = null) -> Variant:
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("crowns")):
		gainCrowns(g, p, e.get("crowns"))
	if T(e.get("coins")):
		gainCoins(g, p, e.get("coins"))
	if T(e.get("healSelf")):
		heal(g, R(side), e.get("healSelf"), side)
	if (T(e.get("addCard")) and _lt(p.get("hand").size(), MAX_HAND)):
		p.get("hand").append(mk(g, e.get("addCard")))
	if ((T(e.get("addRandomSpell")) and _lt(p.get("hand").size(), MAX_HAND)) and T(g.get("otherSpells").size())):
		p.get("hand").append(mk(g, pick(g, g.get("otherSpells"))))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	if T(e.get("summonToken")):
		enterBoard(g, side, makeMinion(g, e.get("summonToken"), side))
	return null
static func discoverPool(g = null, side = null, poolType = null) -> Variant:
	if _eq(poolType, "lodestar"):
		var key = g.players[side].get("baseHeroId")
		return ((_at(g.get("lodestar"), key) if T(_at(g.get("lodestar"), key)) else g.get("lodestar").get("swordsman")) if (T(_at(g.get("lodestar"), key)) or T(g.get("lodestar").get("swordsman"))) else []).filter((func(id = null): return T(g.cards.get(id))))
	var out = []
	for _e105 in _it(_entries(g.cards)):
		var id_2 = _at(_e105, 0)
		var c = _at(_e105, 1)
		if ((T(c.get("token")) or (c.get("type") == "quest")) or T(c.get("isSecret"))):
			continue
		if (_eq(poolType, "minion") and (c.get("type") != "minion")):
			continue
		if (_eq(poolType, "spell") and ((c.get("type") != "spell") or (T(c.get("effect")) and (c.get("effect").get("kind") == "discover")))):
			continue
		if ((((not _eq(poolType, "minion")) and (not _eq(poolType, "spell"))) and (c.get("type") != "minion")) and (c.get("type") != "spell")):
			continue
		out.append(id_2)
	return out
static var EFFECTS
static func EFFECTS_buffTribe(_a106 = null) -> Variant:
	var g = _a106.get("g")
	var e = _a106.get("e")
	var side = _a106.get("side")
	var source = _a106.get("source")
	var p = _a106.get("p")
	var n = 0
	for m in _it(p.get("board")):
		if ((T(m.get("isLocation")) or (m.get("hp") <= 0)) or (T(source) and (m.get("uid") == source.get("uid")))):
			continue
		var tr = tribeOf(g.cards.get(m.get("id")))
		if (T(tr) and _has(e.get("tribes"), tr)):
			m["atk"] += (e.get("atk") if T(e.get("atk")) else 0)
			m["hp"] += (e.get("hp") if T(e.get("hp")) else 0)
			m["maxHp"] += (e.get("hp") if T(e.get("hp")) else 0)
			n += 1
	if T(n):
		trackQuest(g, side, "heal_or_buff")
		trackQuest(g, side, "attack_or_buff")
	return null
static func EFFECTS_holdTribe(_a107 = null) -> Variant:
	var g = _a107.get("g")
	var e = _a107.get("e")
	var target = _a107.get("target")
	var p = _a107.get("p")
	var elem = _a107.get("elem")
	var hit = _a107.get("hit")
	if (not T(target)):
		return null
	var holding = p.get("hand").any((func(c = null): return _eq(tribeOf(g.cards.get(c.get("id"))), e.get("tribe"))))
	if T(holding):
		hit.call(target, e.get("amount"), {"elem": "water"})
	if T(e.get("freeze")):
		freezeRef(g, target)
	return null
static func EFFECTS_discover(_a108 = null) -> Variant:
	var g = _a108.get("g")
	var e = _a108.get("e")
	var side = _a108.get("side")
	var p = _a108.get("p")
	var pool = shuffle(g, discoverPool(g, side, (e.get("pool") if T(e.get("pool")) else "minion")).duplicate())
	var choices = _slice(pool, 0, 3)
	if (not T(choices.size())):
		return null
	if T(isHuman(g, side)):
		askPlayer(g, _merge([{"type": "discover", "side": side, "choices": choices, "title": (e.get("title") if T(e.get("title")) else "Discover")}, ({} if T(e.get("title")) else {"titleTH": "ค้นหา"})]))
	else:
		if _lt(p.get("hand").size(), MAX_HAND):
			p.get("hand").append(mk(g, pick(g, choices)))
	return null
static func EFFECTS_quickMinds(_a109 = null) -> Variant:
	var g = _a109.get("g")
	var e = _a109.get("e")
	var side = _a109.get("side")
	var p = _a109.get("p")
	p["spellDiscount"] += (e.get("amount") if T(e.get("amount")) else 2)
	if (not T(e.get("noRefresh"))):
		p["powerUsed"] = false
	if T(e.get("draw")):
		var i = 0
		while _lt(i, (1 if _eq(e.get("draw"), true) else e.get("draw"))):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_disarmTrick(_a110 = null) -> Variant:
	var g = _a110.get("g")
	var e = _a110.get("e")
	var side = _a110.get("side")
	var p = _a110.get("p")
	var o = _a110.get("o")
	var sd = _a110.get("sd")
	var hit = _a110.get("hit")
	var enemyMin = _a110.get("enemyMin")
	var had = (not (not T(o.get("weapon"))))
	if T(had):
		var stolen = _merge([o.get("weapon")])
		o["weapon"] = null
		o["heroAttacks"] = 0
		if T(e.get("steal")):
			p["weapon"] = stolen
			p["heroAttacks"] = (0 if T(p.get("heroAttacked")) else weaponSwings(stolen))
	if ((not T(had)) or T(e.get("alwaysDmg"))):
		var mins = (enemyMin.call().map(MR) if T(e.get("silenceFallback")) else [])
		var t = pick(g, (mins if T(mins.size()) else enemyCands(g, side)))
		hit.call(t, ((e.get("fallbackDmg") if T(e.get("fallbackDmg")) else 3) + sd))
		if (((not T(had)) and T(e.get("silenceFallback"))) and (t.get("kind") == "minion")):
			silenceMinion(g, t)
	if T(e.get("draw")):
		draw(g, side)
	if T(e.get("crowns")):
		gainCrowns(g, p, e.get("crowns"))
	if T(e.get("coins")):
		gainCoins(g, p, e.get("coins"))
	return null
static func EFFECTS_allInPunch(_a111 = null) -> Variant:
	var e = _a111.get("e")
	var target = _a111.get("target")
	var p = _a111.get("p")
	var sd = _a111.get("sd")
	var elem = _a111.get("elem")
	var hit = _a111.get("hit")
	if (not T(target)):
		return null
	var spend = min((e.get("maxSpend") if T(e.get("maxSpend")) else 6), p.get("mana"))
	p["mana"] -= spend
	hit.call(target, (((e.get("base") if T(e.get("base")) else 4) + spend) + sd))
	return null
static func EFFECTS_reclaimGround(_a112 = null) -> Variant:
	var g = _a112.get("g")
	var e = _a112.get("e")
	var side = _a112.get("side")
	var p = _a112.get("p")
	var o = _a112.get("o")
	o["board"] = o.get("board").filter((func(m = null): return (not T(m.get("isLocation")))))
	for m_2 in p.get("board"):
		if ((not T(m_2.get("isLocation"))) and (m_2.get("hp") > 0)):
			m_2["shield"] = true
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("draw")):
		draw(g, side)
	return null
static func EFFECTS_acidVolley(_a113 = null) -> Variant:
	var g = _a113.get("g")
	var e = _a113.get("e")
	var target = _a113.get("target")
	var p = _a113.get("p")
	var sd = _a113.get("sd")
	var elem = _a113.get("elem")
	var hit = _a113.get("hit")
	if (not T(target)):
		return null
	var bonus = 0
	if (target.get("kind") == "minion"):
		var f = findMinion(g, target.get("uid"))
		if T(f):
			bonus = min(5, int(floor((float((f.get("m").get("maxHp") if T(f.get("m").get("maxHp")) else f.get("m").get("hp"))) / 2))))
	else:
		bonus = min(5, int(floor((float(((g.players[target.get("side")].get("armor") if T(g.players[target.get("side")].get("armor")) else 0) + 4)) / 2))))
	hit.call(target, (((e.get("base") if T(e.get("base")) else 3) + bonus) + sd), {"elem": "shadow"})
	if T(e.get("crowns")):
		gainCrowns(g, p, e.get("crowns"))
	return null
static func EFFECTS_shatterArmor(_a114 = null) -> Variant:
	var e = _a114.get("e")
	var side = _a114.get("side")
	var target = _a114.get("target")
	var o = _a114.get("o")
	var sd = _a114.get("sd")
	var elem = _a114.get("elem")
	var hit = _a114.get("hit")
	o["armor"] = 0
	hit.call(R(foe(side)), ((e.get("amount") if T(e.get("amount")) else 3) + sd), {"elem": "shadow"})
	return null
static func EFFECTS_sinkMire(_a115 = null) -> Variant:
	var g = _a115.get("g")
	var e = _a115.get("e")
	var side = _a115.get("side")
	var enemyMin = _a115.get("enemyMin")
	for m in enemyMin.call():
		setFrozen(g, m)
		m["atk"] = lowerAtk(m.get("atk"), (e.get("atkDebuff") if T(e.get("atkDebuff")) else 1))
	if T(e.get("draw")):
		draw(g, side)
	return null
static func EFFECTS_fourVortex(_a116 = null) -> Variant:
	var g = _a116.get("g")
	var e = _a116.get("e")
	var side = _a116.get("side")
	var o = _a116.get("o")
	var sd = _a116.get("sd")
	var hit = _a116.get("hit")
	var k = 0
	while (k < ((e.get("hits") if T(e.get("hits")) else 4) + sd)):
		if (o.get("hp") <= 0):
			break
		sweepDeaths(g)
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, (e.get("amount") if T(e.get("amount")) else 2))
		k += 1
	sweepDeaths(g)
	var f = pick(g, enemyCands(g, side))
	if T(f):
		freezeRef(g, f)
	return null
static func EFFECTS_looseString(_a117 = null) -> Variant:
	var g = _a117.get("g")
	var e = _a117.get("e")
	var side = _a117.get("side")
	var p = _a117.get("p")
	var o = _a117.get("o")
	var sd = _a117.get("sd")
	var hit = _a117.get("hit")
	for m in p.get("board"):
		if ((not T(m.get("isLocation"))) and (m.get("hp") > 0)):
			m["atk"] += (e.get("atk") if T(e.get("atk")) else 2)
			m["hp"] += (e.get("hp") if T(e.get("hp")) else 1)
			m["maxHp"] += (e.get("hp") if T(e.get("hp")) else 1)
	var k = 0
	while _lt(k, (e.get("hits") if T(e.get("hits")) else 3)):
		if (o.get("hp") <= 0):
			break
		sweepDeaths(g)
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, ((e.get("hitAmt") if T(e.get("hitAmt")) else 1) + sd))
		k += 1
	return null
static func EFFECTS_shelter(_a118 = null) -> Variant:
	var g = _a118.get("g")
	var e = _a118.get("e")
	var side = _a118.get("side")
	var p = _a118.get("p")
	for m in p.get("board"):
		if ((not T(m.get("isLocation"))) and (m.get("hp") > 0)):
			m["atk"] += (e.get("atk") if T(e.get("atk")) else 1)
			m["hp"] += (e.get("hp") if T(e.get("hp")) else 2)
			m["maxHp"] += (e.get("hp") if T(e.get("hp")) else 2)
			m["shield"] = true
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	return null
static func EFFECTS_noviceMiracle(_a119 = null) -> Variant:
	var g = _a119.get("g")
	var e = _a119.get("e")
	var side = _a119.get("side")
	var source = _a119.get("source")
	var p = _a119.get("p")
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	runEffect(g, {"kind": "castRandomSpell", "times": 1}, side, null, source, false, true)
	return null
static func EFFECTS_driftSpirit(_a120 = null) -> Variant:
	var g = _a120.get("g")
	var e = _a120.get("e")
	var side = _a120.get("side")
	var p = _a120.get("p")
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	var t = pick(g, liveMinions(g, side).filter((func(m = null): return (not T(m.get("dodge"))))))
	if T(t):
		t["dodge"] = true
	return null
static func EFFECTS_emptyRobe(_a121 = null) -> Variant:
	var g = _a121.get("g")
	var e = _a121.get("e")
	var side = _a121.get("side")
	var p = _a121.get("p")
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	enterBoard(g, side, makeMinion(g, "tok_empty_robe", side))
	if T(e.get("draw")):
		draw(g, side)
	return null
static func EFFECTS_damage(_a122 = null) -> Variant:
	var g = _a122.get("g")
	var e = _a122.get("e")
	var side = _a122.get("side")
	var target = _a122.get("target")
	var isCombo_2 = _a122.get("isCombo")
	var p = _a122.get("p")
	var sd = _a122.get("sd")
	var hit = _a122.get("hit")
	if (not T(target)):
		return null
	var amt = ((e.get("heroAmount") if ((target.get("kind") == "hero") and T(e.get("heroAmount"))) else e.get("amount")) + sd)
	if (T(isCombo_2) and T(e.get("comboBonus"))):
		amt += e.get("comboBonus")
	hit.call(target, amt)
	if T(e.get("bleed")):
		bleedMinion(g, target, e.get("bleed"))
	if T(e.get("freeze")):
		freezeRef(g, target)
	if (T(e.get("silence")) and (target.get("kind") == "minion")):
		silenceMinion(g, target)
	if (T(e.get("atkDown")) and (target.get("kind") == "minion")):
		var f = findMinion(g, target.get("uid"))
		if T(f):
			f.get("m")["atk"] = lowerAtk(f.get("m").get("atk"), e.get("atkDown"))
	if T(e.get("selfDmg")):
		var hp0 = p.get("hp")
		p["hp"] = max(1, (p.get("hp") - e.get("selfDmg")))
		if _gt(hp0, p.get("hp")):
			emit(g, "dmg", {"ref": R(side), "amt": (hp0 - p.get("hp")), "hp0": hp0, "armor0": p.get("armor"), "hp": p.get("hp"), "armor": p.get("armor")})
		if _gt(hp0, p.get("hp")):
			tally(g, R(side), (p.get("hp") - hp0))
	addMods(g, e, side, p)
	return null
static func EFFECTS_deathDuel(_a123 = null) -> Variant:
	var g = _a123.get("g")
	var e = _a123.get("e")
	var side = _a123.get("side")
	var target = _a123.get("target")
	var source = _a123.get("source")
	var a = (findMinion(g, source.get("uid")) if T(source) else source)
	var b = (findMinion(g, target.get("uid")) if (T(target) and (target.get("kind") == "minion")) else ((target.get("kind") == "minion") if T(target) else target))
	if ((((not T(a)) or (not T(b))) or (a.get("m").get("hp") <= 0)) or (b.get("m").get("hp") <= 0)):
		return null
	var A = a.get("m")
	var B = b.get("m")
	var n = (e.get("steal") if T(e.get("steal")) else 1)
	emit(g, "duel", {"a": MR(A), "b": MR(B), "steal": n, "was": [[A.get("atk"), A.get("hp")], [B.get("atk"), B.get("hp")]]})
	B["atk"] = max(0, (B.get("atk") - n))
	B["hp"] -= n
	B["maxHp"] = max(1, (B.get("maxHp") - n))
	A["atk"] += n
	A["hp"] += n
	A["maxHp"] += n
	var i = 0
	while ((((i < DUEL_ROUNDS) and (A.get("hp") > 0)) and (B.get("hp") > 0)) and (_gt(A.get("atk"), 0) or _gt(B.get("atk"), 0))):
		var x = A.get("atk")
		var y = B.get("atk")
		var _f124 = func(from = null, to = null, amt = null, s = null):
			if _gt(amt, 0):
				dealDamage(g, MR(to), amt, s, {"poison": from.get("poison"), "elem": elementOf(g.cards.get(from.get("id"))), "lifesteal": from.get("lifesteal")})
		var blow = _f124
		emit(g, "duelround", {"n": i})
		blow.call(A, B, x, side)
		blow.call(B, A, y, foe(side))
		if ((not T(x)) and (not T(y))):
			break
		i += 1
	emit(g, "duelend", {"a": MR(A), "b": MR(B), "aLives": (A.get("hp") > 0), "bLives": (B.get("hp") > 0)})
	return null
static func EFFECTS_damageAndHeal(_a125 = null) -> Variant:
	var g = _a125.get("g")
	var e = _a125.get("e")
	var side = _a125.get("side")
	var target = _a125.get("target")
	var sd = _a125.get("sd")
	var hit = _a125.get("hit")
	if (not T(target)):
		return null
	hit.call(target, (e.get("amount") + sd))
	heal(g, R(side), ((e.get("heal") if T(e.get("heal")) else e.get("healHero")) if (T(e.get("heal")) or T(e.get("healHero"))) else e.get("amount")), side)
	return null
static func EFFECTS_damageAndSummon(_a126 = null) -> Variant:
	var g = _a126.get("g")
	var e = _a126.get("e")
	var side = _a126.get("side")
	var target = _a126.get("target")
	var sd = _a126.get("sd")
	var hit = _a126.get("hit")
	if T(target):
		hit.call(target, (e.get("amount") + sd))
	if T(e.get("token")):
		enterBoard(g, side, makeMinion(g, e.get("token"), side))
	return null
static func EFFECTS_damageAndMulti(_a127 = null) -> Variant:
	var g = _a127.get("g")
	var e = _a127.get("e")
	var side = _a127.get("side")
	var target = _a127.get("target")
	var o = _a127.get("o")
	var sd = _a127.get("sd")
	var hit = _a127.get("hit")
	if T(target):
		hit.call(target, (e.get("amount") + sd))
	var h = 0
	while _lt(h, e.get("hits")):
		if (T(g.get("over")) or (o.get("hp") <= 0)):
			break
		sweepDeaths(g)
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, ((e.get("hitAmt") if T(e.get("hitAmt")) else e.get("amount")) + sd))
		h += 1
	return null
static func EFFECTS_randomMulti(_a128 = null) -> Variant:
	var g = _a128.get("g")
	var e = _a128.get("e")
	var side = _a128.get("side")
	var p = _a128.get("p")
	var o = _a128.get("o")
	var sd = _a128.get("sd")
	var hit = _a128.get("hit")
	var hits = (e.get("hits") + (sd if (_gt(sd, 0) and _gt(e.get("hits"), 0)) else 0))
	var h = 0
	while _lt(h, hits):
		if (T(g.get("over")) or (o.get("hp") <= 0)):
			break
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, e.get("amount"))
		h += 1
	if T(e.get("coins")):
		gainCoins(g, p, e.get("coins"))
	return null
static func EFFECTS_heal(_a129 = null) -> Variant:
	var g = _a129.get("g")
	var e = _a129.get("e")
	var side = _a129.get("side")
	var target = _a129.get("target")
	var p = _a129.get("p")
	var tg = (R(side) if T(e.get("selfHero")) else target)
	if (not T(tg)):
		return null
	heal(g, tg, e.get("amount"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_gainArmor(_a130 = null) -> Variant:
	var g = _a130.get("g")
	var e = _a130.get("e")
	var side = _a130.get("side")
	var p = _a130.get("p")
	var hit = _a130.get("hit")
	var enemyMin = _a130.get("enemyMin")
	p["armor"] += e.get("amount")
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("aoe")):
		for m in enemyMin.call():
			hit.call(MR(m), e.get("aoe"))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_silence(_a131 = null) -> Variant:
	var g = _a131.get("g")
	var e = _a131.get("e")
	var side = _a131.get("side")
	var target = _a131.get("target")
	if ((not T(target)) or (target.get("kind") != "minion")):
		return null
	silenceMinion(g, target)
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_castRandomSpell(_a132 = null) -> Variant:
	var g = _a132.get("g")
	var e = _a132.get("e")
	var side = _a132.get("side")
	var source = _a132.get("source")
	var p = _a132.get("p")
	var _f133 = func(id = null):
		var d = g.cards.get(id)
		if (((not T(d)) or T(d.get("isSecret"))) or (not T(d.get("effect")))):
			return false
		if ((d.get("effect").get("kind") == "resurrect") and ((not T(p.get("graveyard").size())) or _ge(p.get("board").size(), MAX_BOARD))):
			return false
		if ((d.get("effect").get("kind") == "copyFriendly") and _ge(p.get("board").size(), MAX_BOARD)):
			return false
		return true
	var safe = g.get("otherSpells").filter(_f133)
	var i = 0
	while (_lt(i, (e.get("times") if T(e.get("times")) else 1)) and T(safe.size())):
		if T(g.get("over")):
			break
		var d_2 = g.cards.get(pick(g, safe))
		var tg = [null]
		if T(d_2.get("target")):
			var vt = validTargets(g, side, d_2.get("target"), true)
			if (not T(vt.size())):
				i += 1
				continue
			var eo = vt.filter((func(r = null): return _eq(r.get("side"), foe(side))))
			tg[0] = pick(g, (eo if ((d_2.get("effect").get("kind") == "damage") and T(eo.size())) else vt))
		emit(g, "cast", {"side": side, "id": d_2.get("id"), "from": (source if (T(source) and T(source.get("kind"))) else R(side)), "target": tg[0]})
		withSource(g, d_2.get("name"), (func(): return runEffect(g, d_2.get("effect"), side, tg[0], source, false, true)))
		i += 1
	return null
static func EFFECTS_noviceLuck(_a134 = null) -> Variant:
	var g = _a134.get("g")
	var side = _a134.get("side")
	var source = _a134.get("source")
	var p = _a134.get("p")
	if (_lt(p.get("board").size(), MAX_BOARD) and _lt(g.get("rng").call(), 0.55)):
		summonN(g, side, "tok_mossling", 1)
	else:
		runEffect(g, {"kind": "addRandomClassSpell", "n": 1}, side, null, source)
	return null
static func EFFECTS_addRandomClassSpell(_a135 = null) -> Variant:
	var g = _a135.get("g")
	var e = _a135.get("e")
	var p = _a135.get("p")
	var i = 0
	while _lt(i, (e.get("n") if T(e.get("n")) else 1)):
		if _ge(p.get("hand").size(), MAX_HAND):
			break
		var id = pick(g, g.get("otherSpells"))
		if T(id):
			p.get("hand").append(mk(g, id))
		i += 1
	return null
static func EFFECTS_addCard(_a136 = null) -> Variant:
	var g = _a136.get("g")
	var e = _a136.get("e")
	var p = _a136.get("p")
	if _lt(p.get("hand").size(), MAX_HAND):
		p.get("hand").append(mk(g, e.get("card")))
	return null
static func EFFECTS_comboSelfBuff(_a137 = null) -> Variant:
	var g = _a137.get("g")
	var e = _a137.get("e")
	var source = _a137.get("source")
	var isCombo_2 = _a137.get("isCombo")
	if (T(isCombo_2) and T(source)):
		var f = findMinion(g, source.get("uid"))
		if T(f):
			f.get("m")["atk"] += e.get("atk")
			f.get("m")["hp"] += e.get("hp")
			f.get("m")["maxHp"] += e.get("hp")
	return null
static func EFFECTS_buff(_a138 = null) -> Variant:
	var g = _a138.get("g")
	var e = _a138.get("e")
	var side = _a138.get("side")
	var target = _a138.get("target")
	var isCombo_2 = _a138.get("isCombo")
	var p = _a138.get("p")
	if (not T(target)):
		return null
	var f = findMinion(g, target.get("uid"))
	if (not T(f)):
		return null
	var a = ((e.get("atk") if T(e.get("atk")) else 0) + (e.get("comboAtk") if (T(isCombo_2) and T(e.get("comboAtk"))) else 0))
	var h = ((e.get("hp") if T(e.get("hp")) else 0) + (e.get("comboHp") if (T(isCombo_2) and T(e.get("comboHp"))) else 0))
	var m = f.get("m")
	m["atk"] += a
	m["hp"] += h
	m["maxHp"] += h
	if T(e.get("grantTaunt")):
		m["taunt"] = true
	if T(e.get("grantShield")):
		m["shield"] = true
	if T(e.get("grantThorns")):
		m["thorns"] = ((m.get("thorns") if T(m.get("thorns")) else 0) + e.get("grantThorns"))
	if T(e.get("grantPoison")):
		m["poison"] = true
	if T(e.get("grantSpellDmg")):
		m["spellDmg"] = ((m.get("spellDmg") if T(m.get("spellDmg")) else 0) + e.get("grantSpellDmg"))
	if T(e.get("grantStealth")):
		m["stealth"] = true
	if T(e.get("grantReborn")):
		m["reborn"] = true
	if T(e.get("grantDodge")):
		m["dodge"] = true
	if ((T(e.get("grantWindfury")) and T(isCombo_2)) or T(e.get("grantWindfuryAlways"))):
		grantWindfury(m)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if (T(e.get("buffWeapon")) and T(p.get("weapon"))):
		p.get("weapon")["atk"] += e.get("buffWeapon")
		p.get("weapon")["durability"] += e.get("buffWeapon")
		p.get("weapon")["maxDurability"] = ((p.get("weapon").get("maxDurability") if T(p.get("weapon").get("maxDurability")) else p.get("weapon").get("durability")) + e.get("buffWeapon"))
	if T(e.get("crowns")):
		gainCrowns(g, p, e.get("crowns"))
	if T(e.get("coins")):
		gainCoins(g, p, e.get("coins"))
	if _eq(f.get("side"), side):
		trackQuest(g, side, "heal_or_buff")
		trackQuest(g, side, "attack_or_buff")
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_buffAll(_a139 = null) -> Variant:
	var g = _a139.get("g")
	var e = _a139.get("e")
	var side = _a139.get("side")
	var p = _a139.get("p")
	var n = 0
	for m in p.get("board"):
		if (T(m.get("isLocation")) or (m.get("hp") <= 0)):
			continue
		m["atk"] += (e.get("atk") if T(e.get("atk")) else 0)
		m["hp"] += (e.get("hp") if T(e.get("hp")) else 0)
		m["maxHp"] += (e.get("hp") if T(e.get("hp")) else 0)
		n += 1
	if T(n):
		trackQuest(g, side, "heal_or_buff")
		trackQuest(g, side, "attack_or_buff")
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_buffHand(_a140 = null) -> Variant:
	var g = _a140.get("g")
	var e = _a140.get("e")
	var side = _a140.get("side")
	var p = _a140.get("p")
	var type = (e.get("type") if T(e.get("type")) else "minion")
	var _f141 = func(c = null):
		var d = g.cards.get(c.get("id"))
		return ((T(d) and _eq(d.get("type"), type)) and ((not T(e.get("tribe"))) or _eq(tribeOf(d), e.get("tribe"))))
	var list = p.get("hand").filter(_f141)
	if (_gt(e.get("n"), 0) and _lt(e.get("n"), list.size())):
		list = _slice(shuffle(g, list.duplicate()), 0, e.get("n"))
	for c_2 in _it(list):
		buffHandCard(c_2, type, (e.get("atk") if T(e.get("atk")) else 0), (e.get("hp") if T(e.get("hp")) else 0))
	if (not T(list.size())):
		return null
	note(g, ("" + S(p.get("name")) + " gives " + S(list.size()) + " card(s) in hand +" + S((e.get("atk") if T(e.get("atk")) else 0)) + "/+" + S((e.get("hp") if T(e.get("hp")) else 0)) + "."))
	emit(g, "handbuff", {"side": side, "n": list.size(), "atk": (e.get("atk") if T(e.get("atk")) else 0), "hp": (e.get("hp") if T(e.get("hp")) else 0), "uids": (list.map((func(c_3 = null): return c_3.get("uid"))) if (_eq(side, 0) or T(g.get("human1"))) else [])})
	return null
static func EFFECTS_draw(_a142 = null) -> Variant:
	var g = _a142.get("g")
	var e = _a142.get("e")
	var side = _a142.get("side")
	var p = _a142.get("p")
	if T(e.get("nextSpell")):
		p["burntDiscount"] = max(p.get("burntDiscount"), e.get("nextSpell"))
	var i = 0
	while _lt(i, (e.get("n") if T(e.get("n")) else 1)):
		draw(g, side)
		i += 1
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	return null
static func EFFECTS_summon(_a143 = null) -> Variant:
	var g = _a143.get("g")
	var e = _a143.get("e")
	var side = _a143.get("side")
	var at = _a143.get("at")
	var p = _a143.get("p")
	var hit = _a143.get("hit")
	var enemyMin = _a143.get("enemyMin")
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	summonN(g, side, e.get("token"), (e.get("n") if T(e.get("n")) else 1), at)
	if T(e.get("aoe")):
		for m in enemyMin.call():
			hit.call(MR(m), e.get("aoe"))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_aoe(_a144 = null) -> Variant:
	var g = _a144.get("g")
	var e = _a144.get("e")
	var side = _a144.get("side")
	var isCombo_2 = _a144.get("isCombo")
	var p = _a144.get("p")
	var sd = _a144.get("sd")
	var hit = _a144.get("hit")
	var enemyMin = _a144.get("enemyMin")
	var amt = ((e.get("amount") + sd) + (e.get("comboBonus") if (T(isCombo_2) and T(e.get("comboBonus"))) else 0))
	var tg = enemyMin.call()
	if T(e.get("silenceAll")):
		for m in tg:
			silenceMinion(g, MR(m))
	for m_2 in tg:
		hit.call(MR(m_2), ((e.get("vs").get("amount") + sd) if (T(e.get("vs")) and _has(e.get("vs").get("tribes"), tribeOf(g.cards.get(m_2.get("id"))))) else amt))
	if T(e.get("freeze")):
		for m_3 in tg:
			freezeRef(g, MR(m_3))
	if T(e.get("healHero")):
		heal(g, R(side), e.get("healHero"), side)
	if T(e.get("armor")):
		p["armor"] += e.get("armor")
	if T(e.get("crowns")):
		gainCrowns(g, p, e.get("crowns"))
	if T(e.get("coins")):
		gainCoins(g, p, e.get("coins"))
	if T(e.get("summonToken")):
		enterBoard(g, side, makeMinion(g, e.get("summonToken"), side))
	if (T(e.get("addCard")) and _lt(p.get("hand").size(), MAX_HAND)):
		p.get("hand").append(mk(g, e.get("addCard")))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_aoeAll(_a145 = null) -> Variant:
	var e = _a145.get("e")
	var side = _a145.get("side")
	var sd = _a145.get("sd")
	var hit = _a145.get("hit")
	var enemyMin = _a145.get("enemyMin")
	var amt = (e.get("amount") + sd)
	for r in (_arr(enemyMin.call().map(MR)) + [R(foe(side))]):
		hit.call(r, amt)
	return null
static func EFFECTS_randomEnemyDamage(_a146 = null) -> Variant:
	var g = _a146.get("g")
	var e = _a146.get("e")
	var side = _a146.get("side")
	var hit = _a146.get("hit")
	var t = pick(g, enemyCands(g, side))
	if T(t):
		hit.call(t, e.get("amount"))
	return null
static func EFFECTS_freezeAttackerAndArmor(_a147 = null) -> Variant:
	var g = _a147.get("g")
	var e = _a147.get("e")
	var target = _a147.get("target")
	var p = _a147.get("p")
	p["armor"] += (e.get("armor") if T(e.get("armor")) else 3)
	if T(target):
		freezeRef(g, target)
	return null
static func EFFECTS_resurrect(_a148 = null) -> Variant:
	var g = _a148.get("g")
	var e = _a148.get("e")
	var side = _a148.get("side")
	var p = _a148.get("p")
	if (not T(p.get("graveyard").size())):
		return null
	var i = 0
	while _lt(i, e.get("n")):
		if _ge(p.get("board").size(), MAX_BOARD):
			break
		enterBoard(g, side, makeMinion(g, pick(g, p.get("graveyard")), side))
		i += 1
	return null
static func EFFECTS_steal(_a149 = null) -> Variant:
	var g = _a149.get("g")
	var e = _a149.get("e")
	var p = _a149.get("p")
	var o = _a149.get("o")
	var i = 0
	while _lt(i, e.get("n")):
		if ((not T(o.get("deck").size())) or _ge(p.get("hand").size(), MAX_HAND)):
			break
		p.get("hand").append(mk(g, pick(g, o.get("deck")).get("id")))
		i += 1
	return null
static func EFFECTS_copyFriendly(_a150 = null) -> Variant:
	var g = _a150.get("g")
	var e = _a150.get("e")
	var side = _a150.get("side")
	var target = _a150.get("target")
	var p = _a150.get("p")
	if (((not T(target)) or (target.get("kind") != "minion")) or _ge(p.get("board").size(), MAX_BOARD)):
		return null
	var f = findMinion(g, target.get("uid"))
	if (not T(f)):
		return null
	var i = 0
	while (_lt(i, (e.get("n") if T(e.get("n")) else 1)) and _lt(p.get("board").size(), MAX_BOARD)):
		enterBoard(g, side, _merge([f.get("m"), {"uid": _inc(g, "uid", 1, true), "side": side, "sick": true, "attacks": (2 if T(f.get("m").get("windfury")) else 1), "attackedTurn": 0}]))
		i += 1
	return null
static func EFFECTS_freezeEnemy(_a151 = null) -> Variant:
	var g = _a151.get("g")
	var e = _a151.get("e")
	var sd = _a151.get("sd")
	var elem = _a151.get("elem")
	var hit = _a151.get("hit")
	var enemyMin = _a151.get("enemyMin")
	if T(e.get("all")):
		for m in enemyMin.call():
			if T(e.get("amount")):
				hit.call(MR(m), (e.get("amount") + sd), {"freeze": true, "elem": "water"})
			setFrozen(g, m)
		return null
	var t = pick(g, enemyMin.call().filter((func(m_2 = null): return (not T(m_2.get("frozen"))))))
	if T(t):
		setFrozen(g, t)
	return null
static func EFFECTS_gainCrowns(_a152 = null) -> Variant:
	var g = _a152.get("g")
	var e = _a152.get("e")
	var side = _a152.get("side")
	var p = _a152.get("p")
	gainCrowns(g, p, e.get("n"))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_gainManaAndCrowns(_a153 = null) -> Variant:
	var g = _a153.get("g")
	var e = _a153.get("e")
	var p = _a153.get("p")
	p["mana"] = min(MAX_MANA, (p.get("mana") + e.get("n")))
	gainCrowns(g, p, (e.get("crowns") if T(e.get("crowns")) else 0))
	return null
static func EFFECTS_spendCrownsDmg(_a154 = null) -> Variant:
	var e = _a154.get("e")
	var target = _a154.get("target")
	var p = _a154.get("p")
	var sd = _a154.get("sd")
	var hit = _a154.get("hit")
	if (not T(target)):
		return null
	var sp = min(p.get("crowns"), e.get("maxSpend"))
	p["crowns"] -= sp
	hit.call(target, ((e.get("base") + (sp * e.get("perCrown"))) + sd))
	return null
static func EFFECTS_spendCrownsBuff(_a155 = null) -> Variant:
	var g = _a155.get("g")
	var e = _a155.get("e")
	var side = _a155.get("side")
	var target = _a155.get("target")
	var p = _a155.get("p")
	if (not T(target)):
		return null
	var f = findMinion(g, target.get("uid"))
	if (not T(f)):
		return null
	var a = e.get("baseAtk")
	var h = e.get("baseHp")
	if _ge(p.get("crowns"), e.get("costCrowns")):
		p["crowns"] -= e.get("costCrowns")
		a += e.get("bonusAtk")
		h += e.get("bonusHp")
	f.get("m")["atk"] += a
	f.get("m")["hp"] += h
	f.get("m")["maxHp"] += h
	if _eq(f.get("side"), side):
		trackQuest(g, side, "heal_or_buff")
		trackQuest(g, side, "attack_or_buff")
	return null
static func EFFECTS_spendCrownsAoE(_a156 = null) -> Variant:
	var e = _a156.get("e")
	var p = _a156.get("p")
	var sd = _a156.get("sd")
	var hit = _a156.get("hit")
	var enemyMin = _a156.get("enemyMin")
	var amt = e.get("base")
	if _ge(p.get("crowns"), e.get("costCrowns")):
		p["crowns"] -= e.get("costCrowns")
		amt += e.get("bonus")
	for m in enemyMin.call():
		hit.call(MR(m), (amt + sd))
	return null
static func EFFECTS_gainCoins(_a157 = null) -> Variant:
	var g = _a157.get("g")
	var e = _a157.get("e")
	var side = _a157.get("side")
	var p = _a157.get("p")
	gainCoins(g, p, e.get("n"))
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_spendCoinsMulti(_a158 = null) -> Variant:
	var g = _a158.get("g")
	var e = _a158.get("e")
	var side = _a158.get("side")
	var p = _a158.get("p")
	var o = _a158.get("o")
	var sd = _a158.get("sd")
	var hit = _a158.get("hit")
	var sp = p.get("coins")
	p["coins"] = 0
	var hits = ((e.get("minHits") + (sp * (e.get("perCoin") if T(e.get("perCoin")) else 1))) + sd)
	var h = 0
	while _lt(h, hits):
		if (T(g.get("over")) or (o.get("hp") <= 0)):
			break
		var t = pick(g, enemyCands(g, side))
		if T(t):
			hit.call(t, e.get("dmg"))
		h += 1
	return null
static func EFFECTS_spendCoinsAoE(_a159 = null) -> Variant:
	var e = _a159.get("e")
	var p = _a159.get("p")
	var sd = _a159.get("sd")
	var hit = _a159.get("hit")
	var enemyMin = _a159.get("enemyMin")
	var sp = min(p.get("coins"), e.get("maxSpend"))
	p["coins"] -= sp
	var amt = ((e.get("base") + (sp * e.get("perCoin"))) + sd)
	for m in enemyMin.call():
		hit.call(MR(m), amt)
	return null
static func EFFECTS_spendCoinsBuff(_a160 = null) -> Variant:
	var g = _a160.get("g")
	var e = _a160.get("e")
	var side = _a160.get("side")
	var p = _a160.get("p")
	var sp = min(p.get("coins"), e.get("maxSpend"))
	p["coins"] -= sp
	if T(sp):
		runEffect(g, {"kind": "buffAll", "atk": (sp * e.get("perCoin")), "hp": 0}, side, null, null, false, false)
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_judged(_a161 = null) -> Variant:
	var g = _a161.get("g")
	var e = _a161.get("e")
	var side = _a161.get("side")
	var target = _a161.get("target")
	var f = (findMinion(g, target.get("uid")) if T(target) else target)
	if T(f):
		f.get("m")["judged"] = true
		emit(g, "judged", {"uid": f.get("m").get("uid"), "side": f.get("side")})
	if T(e.get("draw")):
		var i = 0
		while _lt(i, e.get("draw")):
			draw(g, side)
			i += 1
	return null
static func EFFECTS_spendCoinsDmg(_a162 = null) -> Variant:
	var e = _a162.get("e")
	var target = _a162.get("target")
	var p = _a162.get("p")
	var sd = _a162.get("sd")
	var hit = _a162.get("hit")
	if (not T(target)):
		return null
	var amt = (e.get("base") + sd)
	if _ge(p.get("coins"), e.get("costCoins")):
		p["coins"] -= e.get("costCoins")
		amt += e.get("bonus")
	hit.call(target, amt)
	return null
static func EFFECTS_locCathedral(_a163 = null) -> Variant:
	var g = _a163.get("g")
	var side = _a163.get("side")
	var target = _a163.get("target")
	if (not T(target)):
		return null
	if (target.get("kind") == "hero"):
		heal(g, target, 3, side)
	else:
		var f = findMinion(g, target.get("uid"))
		if T(f):
			f.get("m")["atk"] += 1
			f.get("m")["maxHp"] += 1
			f.get("m")["hp"] += 1
			heal(g, target, 3, side)
	return null
static func EFFECTS_locWoods(_a164 = null) -> Variant:
	var g = _a164.get("g")
	var side = _a164.get("side")
	var p = _a164.get("p")
	enterBoard(g, side, makeMinion(g, "tok_steel_falcon", side))
	for m in p.get("board"):
		if ((not T(m.get("isLocation"))) and (m.get("hp") > 0)):
			m["atk"] += 1
	return null
static func EFFECTS_locRuins(_a165 = null) -> Variant:
	var g = _a165.get("g")
	var side = _a165.get("side")
	var p = _a165.get("p")
	var elem = _a165.get("elem")
	var hit = _a165.get("hit")
	gainCrowns(g, p, 2)
	gainCoins(g, p, 2)
	var t = pick(g, enemyCands(g, side))
	if T(t):
		hit.call(t, 2, {"elem": "fire"})
	return null
static func EFFECTS_kiln(ctx = null) -> Variant:
	runKiln(ctx)
	return null
static func EFFECTS_music(ctx = null) -> Variant:
	runMusic(ctx, draw)
	return null
static func EFFECTS_clock(_a166 = null) -> Variant:
	var g = _a166.get("g")
	var e = _a166.get("e")
	var side = _a166.get("side")
	var target = _a166.get("target")
	var source = _a166.get("source")
	var isSpell = _a166.get("isSpell")
	var sd = _a166.get("sd")
	var elem = _a166.get("elem")
	runClockwright(g, e, side, target, source, isSpell, elem, sd)
	return null
static func EFFECTS_rewindPower(_a167 = null) -> Variant:
	var g = _a167.get("g")
	var side = _a167.get("side")
	var P = g.players[side]
	predict(g, side, 2, {"kind": "remember", "drawInstead": (not (not T(P.get("minionDiedSinceLastTurn"))))})
	return null
static func runEffect(g = null, e = null, side = null, target = null, source = null, isCombo_2 = null, isSpell = null, at = null, elemHint = null) -> Variant:
	if ((not T(e)) or T(g.get("over"))):
		return null
	var p = g.players[side]
	var o = g.players[foe(side)]
	var sd = (spellBonus(g, side) if (T(isSpell) or T(e.get("isSpell"))) else 0)
	var elem = ((e.get("elem") if T(e.get("elem")) else elemHint) if (T(e.get("elem")) or T(elemHint)) else null)
	var _f168 = func(ref = null, amt = null, op = null):
		if op == null: op = {}
		return dealDamage(g, ref, amt, side, _merge([{"elem": elem}, op]))
	var hit = _f168
	var enemyMin = (func(): return liveMinions(g, foe(side)))
	var run = _at(EFFECTS, e.get("kind"))
	if T(run):
		run.call({"g": g, "e": e, "side": side, "target": target, "source": source, "isCombo": isCombo_2, "isSpell": isSpell, "at": at, "p": p, "o": o, "sd": sd, "elem": elem, "hit": hit, "enemyMin": enemyMin})
	else:
		_setk(UNSUPPORTED, e.get("kind"), true)
		note(g, ("(effect \"" + S(e.get("kind")) + "\" not ported)"))
	return null
# ---------- queries.js ----------
static func plainCost(g = null, side = null, card = null) -> Variant:
	var c = g.cards.get(card.get("id"))
	var p = g.players[side]
	var mod = ((card.get("costMod") if T(card.get("costMod")) else 0) + (card.get("tmpCostMod") if (T(card.get("tmpCostMod")) and _eq(card.get("tmpCostTurn"), g.get("turn"))) else 0))
	var base = max(0, ((c.get("cost") - (p.get("spellDiscount") if (c.get("type") == "spell") else 0)) + mod))
	var tax = domainTax(g, side)
	return ((base + tax) if (T(tax) and _lt(base, 10)) else base)
static func effectiveCost(g = null, side = null, card = null) -> Variant:
	return kilnCost(g, side, g.cards.get(card.get("id")), plainCost(g, side, card))
static func tauntOf(g = null, side = null) -> Variant:
	return g.players[side].get("board").filter((func(m = null): return ((((not T(m.get("isLocation"))) and (m.get("hp") > 0)) and T(m.get("taunt"))) and (not T(m.get("stealth"))))))
static func targetSpec(c = null, g = null, side = null) -> Variant:
	if (((T(g) and (side != null)) and c.has("memTarget")) and T(memoryActive(g, side, c))):
		return (c.get("memTarget") if T(c.get("memTarget")) else null)
	return ((c.get("target") if T(c.get("target")) else null) if (c.get("type") == "spell") else ((c.get("battlecry").get("target") if T(c.get("battlecry")) else c.get("battlecry")) if (T(c.get("battlecry")) and T(c.get("battlecry").get("target"))) else null))
static func validTargets(g = null, side = null, spec = null, magic = null) -> Variant:
	if magic == null: magic = false
	var o = foe(side)
	var res = []
	var live = (func(s = null, hideStealth = null): return liveMinions(g, s).filter((func(m = null): return ((not (T(hideStealth) and T(m.get("stealth")))) and (not (T(magic) and T(m.get("elusive"))))))).map(MR))
	match spec:
		"any":
			res.append_array((_arr(live.call(side)) + _arr(live.call(o, true)) + [R(side), R(o)]))
		"friendlyMinion":
			res.append_array(_arr(live.call(side)))
		"enemyMinion":
			res.append_array(_arr(live.call(o, true)))
		"damagedEnemyMinion":
			res.append_array(_arr(liveMinions(g, o).filter((func(m_2 = null): return (((not T(m_2.get("stealth"))) and (m_2.get("hp") < m_2.get("maxHp"))) and (not (T(magic) and T(m_2.get("elusive"))))))).map(MR)))
		"enemy":
			res.append_array((_arr(live.call(o, true)) + [R(o)]))
		"friendly":
			res.append_array((_arr(live.call(side)) + [R(side)]))
		"minion":
			res.append_array((_arr(live.call(side)) + _arr(live.call(o, true))))
		"hero":
			res.append_array([R(side), R(o)])
		_:
			pass
	return res
static func attackTargets(g = null, side = null) -> Variant:
	var o = foe(side)
	var t = tauntOf(g, o)
	if T(t.size()):
		return t.map(MR)
	return (_arr(liveMinions(g, o).filter((func(m = null): return (not T(m.get("stealth"))))).map(MR)) + [R(o)])
static func canPlay(g = null, side = null, idx = null) -> Variant:
	var p = g.players[side]
	var inst = _at(p.get("hand"), idx)
	if ((((not T(inst)) or T(g.get("over"))) or (not _eq(g.get("active"), side))) or T(g.get("pending"))):
		return false
	var c = g.cards.get(inst.get("id"))
	if _lt(p.get("mana"), effectiveCost(g, side, inst)):
		return false
	if ((c.get("type") == "quest") and (T(p.get("quest")) or (g.get("heroes").get(p.get("heroId")).get("faction") != "stair"))):
		return false
	if (((c.get("type") == "minion") or (c.get("type") == "location")) and _ge(p.get("board").size(), MAX_BOARD)):
		return false
	if (T(c.get("isSecret")) and ((p.get("secrets").size() >= 5) or p.get("secrets").any((func(s = null): return _eq(s.get("id"), inst.get("id")))))):
		return false
	var spec = targetSpec(c, g, side)
	if (((T(spec) and (c.get("type") == "spell")) and (not T(c.get("targetOptional")))) and (not T(validTargets(g, side, spec, true).size()))):
		return false
	return true
static func needsTarget(g = null, side = null, idx = null) -> Variant:
	var c = g.cards.get(_at(g.players[side].get("hand"), idx).get("id"))
	var spec = targetSpec(c, g, side)
	return (spec if (T(spec) and T(validTargets(g, side, spec, (c.get("type") == "spell")).size())) else null)
# ---------- quests.js ----------
static func trackQuest(g = null, side = null, ev = null, amount_2 = null) -> Variant:
	if amount_2 == null: amount_2 = 1
	if T(g.get("over")):
		return null
	var p = g.players[side]
	if ((g.get("heroes").get(p.get("heroId")).get("faction") != "stair") or (not T(p.get("quest")))):
		return null
	var q = g.get("quests").get(p.get("quest").get("id"))
	if (T(q) and _has(q.get("track"), ev)):
		p.get("quest")["progress"] = min(q.get("goal"), (p.get("quest").get("progress") + amount_2))
	return null
static func resolveQuests(g = null) -> Variant:
	if (T(g.get("over")) or T(g.get("pending"))):
		return null
	for s in _it([g.get("active"), foe(g.get("active"))]):
		var p = g.players[s]
		if (not T(p.get("quest"))):
			continue
		var q = g.get("quests").get(p.get("quest").get("id"))
		if ((not T(q)) or _lt(p.get("quest").get("progress"), q.get("goal"))):
			continue
		var branches = (q.get("branches") if (T(q.get("branches")) and (q.get("branches").size() >= 2)) else null)
		if ((T(branches) and T(isHuman(g, s))) and (not _eq(s, g.get("active")))):
			continue
		p["quest"] = null
		if (T(branches) and T(isHuman(g, s))):
			askPlayer(g, {"type": "branch", "side": s, "q": q, "choices": branches})
			return null
		giveJobCard(g, s, q, (int(floor((g.get("rng").call() * branches.size()))) if T(branches) else (-1)))
		resolveDeaths(g)
		if T(g.get("over")):
			return null
	return null
static func giveJobCard(g = null, side = null, q = null, branchIdx = null) -> Variant:
	var p = g.players[side]
	var branch = (_at(q.get("branches"), branchIdx) if _ge(branchIdx, 0) else null)
	var to = (branch.get("evolveTo") if T(branch) else q.get("evolveTo"))
	var id = jobCardId(to)
	var qid = _or(_find(g.get("quests").keys(), (func(k = null): return _eq(g.get("quests").get(k), q))), null)
	if ((not T(g.cards.get(id))) or _ge(p.get("hand").size(), MAX_HAND)):
		finishJobChange(g, side, q, branch)
		return null
	p.get("hand").append(_merge([{"uid": _inc(g, "uid", 1, true), "id": id, "job": {"q": qid, "branch": branchIdx}}, ({"golden": true} if T(p.get("goldenHero")) else {})]))
	note(g, ("QUEST COMPLETE! " + S(p.get("name")) + " receives the " + S(g.get("heroes").get(to).get("name")) + " Job Card."))
	emit(g, "questdone", {"side": side, "id": id})
	return null
static func finishJobChange(g = null, side = null, q = null, branch = null) -> Variant:
	var p = g.players[side]
	var old = p.get("name")
	var from = p.get("heroId")
	p["heroId"] = (branch.get("evolveTo") if T(branch) else q.get("evolveTo"))
	p["powerUsed"] = false
	var nh = g.get("heroes").get(p.get("heroId"))
	p["name"] = nh.get("name")
	note(g, ("JOB CHANGE! " + S(old) + " evolved to " + S(nh.get("name")) + "! Hero Power upgraded to " + S(nh.get("power").get("name")) + "."))
	emit(g, "jobchange", {"side": side, "from": from, "to": p.get("heroId")})
	var _f169 = func():
		if ((T(branch) and T(branch.get("sigs"))) and T(branch.get("sigs").size())):
			for cid in _it(branch.get("sigs")):
				if (T(g.cards.get(cid)) and _lt(p.get("hand").size(), MAX_HAND)):
					p.get("hand").append(mk(g, cid))
		else:
			if T(q.get("reward")):
				var r = q.get("reward")
				if (r.get("kind") == "addCard"):
					if _lt(p.get("hand").size(), MAX_HAND):
						p.get("hand").append(mk(g, r.get("card")))
				else:
					if ((r.get("kind") == "heal") and T(r.get("selfHero"))):
						runEffect(g, {"kind": "heal", "amount": r.get("amount")}, side, R(side), null, false, false)
					else:
						runEffect(g, r, side, null, null, false, false)
	withSource(g, nh.get("name"), _f169)
	if (T(nh.get("nextQuest")) and T(g.get("quests").get(nh.get("nextQuest")))):
		p["quest"] = {"id": nh.get("nextQuest"), "progress": 0}
		emit(g, "queststart", {"side": side, "id": nh.get("nextQuest")})
		note(g, ("NEW QUEST: " + S(g.get("quests").get(nh.get("nextQuest")).get("name")) + " (" + S(g.get("quests").get(nh.get("nextQuest")).get("desc")) + ")."))
	return null
# ---------- turns.js ----------
static func spellPool(cards = null) -> Variant:
	var _f170 = func(id = null):
		var c = _at(cards, id)
		return (((((c.get("type") == "spell") and (not T(c.get("token")))) and (not T(c.get("isSecret")))) and T(c.get("effect"))) and (not T(__ownWorld(id))))
	return cards.keys().filter(_f170)
static func createGame(_a171 = null) -> Variant:
	var cards = _a171.get("cards")
	var heroes = _a171.get("heroes")
	var quests = _nn(_a171.get("quests"), {})
	var lodestar = _nn(_a171.get("lodestar"), {})
	var hero0 = _a171.get("hero0")
	var hero1 = _a171.get("hero1")
	var seed_2 = _nn(_a171.get("seed"), 1)
	var deck0 = _a171.get("deck0")
	var deck1 = _a171.get("deck1")
	var aiDiff = _a171.get("aiDiff")
	var first = _nn(_a171.get("first"), 0)
	var rng = createSeededRng(seed_2)
	var g = {"cards": _merge([cards, buildJobCards(heroes, quests)]), "heroes": heroes, "quests": quests, "lodestar": lodestar, "rng": rng, "uid": 1, "turn": 0, "active": 0, "over": false, "winner": null, "log": [], "logSeq": 0, "events": [], "pending": null, "pendingQ": [], "players": [null, null], "aiDiff": (aiDiff if T(aiDiff) else ("overlord" if (T(_at(heroes, hero1)) and T(_at(heroes, hero1).get("boss"))) else "normal")), "otherSpells": spellPool(cards)}
	g.players[0] = makePlayer(g, 0, hero0, deck0)
	g.players[1] = makePlayer(g, 1, hero1, deck1)
	for p in g.players:
		var h = _at(heroes, p.get("heroId"))
		if ((h.get("faction") == "stair") and T(h.get("startQuest"))):
			p.get("hand").append(mk(g, h.get("startQuest")))
	var i = 0
	while (i < 2):
		draw(g, 0, true)
		draw(g, 1, true)
		i += 1
	draw(g, foe(first), true)
	g.players[foe(first)].get("hand").append(mk(g, "ember_coin"))
	note(g, ("The duel begins! " + S(g.players[0].get("name")) + " vs " + S(g.players[1].get("name")) + "."))
	if T(_at(heroes, hero1).get("boss")):
		note(g, ("Overlord BOSS ENCOUNTER! " + S(g.players[1].get("name")) + " enters with " + S(g.players[1].get("hp")) + " HP & " + S(g.players[1].get("armor")) + " Armor!"))
	startTurn(g, first)
	return g
static func nextFatigue(g = null, side = null) -> Variant:
	var n = (g.players[side].get("fatigue") + 1)
	return (min(n, 3) if T(_or(g.get("heroes").get(g.players[foe(side)].get("baseHeroId")), {}).get("boss")) else n)
static func draw(g = null, side = null, silent = null) -> Variant:
	var p = g.players[side]
	if (not T(p.get("deck").size())):
		var n = nextFatigue(g, side)
		p["fatigue"] += 1
		note(g, ("" + S(p.get("name")) + " is out of cards! " + S(("Tempered Glass stops the Fatigue damage" if T(p.get("temperedGlass")) else ("Fatigue deals " + S(n) + " damage"))) + "."))
		emit(g, "fatigue", {"side": side, "dmg": n})
		withSource(g, null, (func(): return dealDamage(g, R(side), n, null, {})))
		return null
	var card = _merge([p.get("deck").pop_back()])
	if _ge(p.get("hand").size(), MAX_HAND):
		note(g, ("" + S(p.get("name")) + "'s hand is full — " + S(g.cards.get(card.get("id")).get("name")) + " burned."))
		emit(g, "burn", {"side": side, "id": card.get("id")})
		return null
	p.get("hand").append(card)
	if (not T(silent)):
		emit(g, "draw", ({"side": side, "id": card.get("id"), "uid": card.get("uid")} if (_eq(side, 0) or T(g.get("human1"))) else {"side": side}))
	return card
static func startTurn(g = null, side = null) -> Variant:
	if T(g.get("over")):
		return null
	g["active"] = side
	g["turn"] += 1
	var p = g.players[side]
	p["maxMana"] = min(MAX_MANA, (p.get("maxMana") + 1))
	p["overloaded"] = min(p.get("maxMana"), (p.get("overload") if T(p.get("overload")) else 0))
	p["overload"] = 0
	p["mana"] = (p.get("maxMana") - p.get("overloaded"))
	p["powerUsed"] = false
	p["played"] = 0
	p["spellDiscount"] = 0
	p["heroAttacked"] = false
	p["riskyRefines"] = 0
	p["heroAttacks"] = weaponSwings(p.get("weapon"))
	clockwrightTurnStart(g, side)
	kilnTurnStart(g, side)
	for m in p.get("board"):
		if T(m.get("isLocation")):
			if _gt(m.get("cooldown"), 0):
				m["cooldown"] -= 1
			continue
		m["sick"] = false
		m["attacks"] = (2 if T(m.get("windfury")) else 1)
	note(g, (("Your turn · Turn " + S(int(ceil((float(g.get("turn")) / 2))))) if _eq(side, 0) else ("" + S(p.get("name")) + "'s turn")))
	emit(g, "turn", {"side": side})
	draw(g, side)
	resolveDeaths(g)
	resolveQuests(g)
	credit(g, null)
	return null
static func thawSide(g = null, side = null) -> Variant:
	var p = g.players[side]
	var thaws = (func(ent = null, attacked = null): return ((not (T(attacked) and _eq(ent.get("frozenTurn"), g.get("turn")))) if T(ent.get("frozen")) else ent.get("frozen")))
	if T(thaws.call(p, p.get("heroAttacked"))):
		p["frozen"] = false
	for m in _it(p.get("board")):
		if T(thaws.call(m, _eq(m.get("attackedTurn"), g.get("turn")))):
			m["frozen"] = false
	return null
static func endTurn(g = null) -> Variant:
	if (T(g.get("over")) or T(g.get("pending"))):
		return null
	if T(kilnTurnEnd(g, g.get("active"))):
		return null
	musicTurnEnd(g)
	tickBleed(g)
	if T(g.get("over")):
		return null
	thawSide(g, g.get("active"))
	g.players[g.get("active")]["spellDiscount"] = 0
	if T(isClockwright(g, g.get("active"))):
		g.players[g.get("active")]["minionDiedSinceLastTurn"] = false
	startTurn(g, foe(g.get("active")))
	return null
static func mulliganable(g = null, c = null) -> Variant:
	return ((g.cards.get(c.get("id")).get("type") != "quest") and (c.get("id") != "ember_coin"))
static func mulligan(g = null, side = null, handIdxs = null) -> Variant:
	var p = g.players[side]
	var set_2 = _mkset(handIdxs)
	var out = _filteri(p.get("hand"), (func(c = null, i = null): return (set_2.has(i) and T(mulliganable(g, c)))))
	var keep = p.get("hand").filter((func(c_2 = null): return (not _has(out, c_2))))
	var fresh = []
	var i_2 = 0
	while ((i_2 < out.size()) and T(p.get("deck").size())):
		fresh.append(p.get("deck").pop_back())
		i_2 += 1
	p["hand"] = (_arr(keep) + _arr(fresh))
	p.get("deck").append_array(_arr(out))
	shuffle(g, p.get("deck"))
	if T(out.size()):
		emit(g, "shuffle", {"side": side, "count": out.size()})
	note(g, ("" + S(p.get("name")) + " mulligans " + S(out.size()) + " card(s)."))
	return null
# ---------- forge.js ----------
static var FORGE_COST
static func canRefine(g = null, side = null, i = null) -> Variant:
	var p = g.players[side]
	var c = _at(p.get("hand"), i)
	var d = (g.cards.get(c.get("id")) if T(c) else c)
	return ((((((((not (not T(d))) and (d.get("type") == "weapon")) and (not (not T(d.get("weaponLv"))))) and _lt((c.get("refine") if T(c.get("refine")) else 0), 10)) and (p.get("mana") >= 1)) and (not T(g.get("over")))) and (not T(g.get("pending")))) and _eq(g.get("active"), side))
static func canForge(g = null, side = null, i = null) -> Variant:
	var p = g.players[side]
	var c = _at(p.get("hand"), i)
	var d = (g.cards.get(c.get("id")) if T(c) else c)
	return ((((((not (not T(d))) and (not (not T(g.cards.get(d.get("forge")))))) and (p.get("mana") >= FORGE_COST)) and (not T(g.get("over")))) and (not T(g.get("pending")))) and _eq(g.get("active"), side))
static func forgeCard(g = null, side = null, i = null) -> Variant:
	if (not T(canForge(g, side, i))):
		return false
	var p = g.players[side]
	var c = _at(p.get("hand"), i)
	var was = c.get("id")
	var secret = (_eq(side, 1) and (not T(g.get("human1"))))
	p["mana"] -= FORGE_COST
	c["id"] = g.cards.get(was).get("forge")
	note(g, (("" + S(p.get("name")) + " forges a card.") if T(secret) else ("" + S(p.get("name")) + " forges " + S(g.cards.get(was).get("name")) + ".")))
	emit(g, "forged", _merge([{"side": side}, ({} if T(secret) else {"uid": c.get("uid"), "was": was, "id": c.get("id")})]))
	return true
static var REFINE_RATES
static func refineProfile(g = null, side = null, inst = null, enriched = null) -> Variant:
	var p = g.players[side]
	var e = g.players[foe(side)]
	var d = g.cards.get(inst.get("id"))
	var lv = (d.get("weaponLv") if T(d.get("weaponLv")) else 3)
	var tbl = (_at(REFINE_RATES, lv) if T(_at(REFINE_RATES, lv)) else _at(REFINE_RATES, 3))
	var cur = (inst.get("refine") if T(inst.get("refine")) else 0)
	var next = min(10, (cur + 1))
	var safe = tbl.get("safe")
	var isRisky = _gt(next, safe)
	var base = ((_at(tbl.get("enriched"), next) if T(enriched) else _at(tbl.get("normal"), next)) if T((_at(tbl.get("enriched"), next) if T(enriched) else _at(tbl.get("normal"), next))) else 0)
	var mods = [("Lv." + S(lv) + " " + S(("Enriched" if T(enriched) else "Normal")) + ": " + S(base) + "%")]
	var rate = base
	if T(isRisky):
		if (p.get("baseHeroId") == "merchant"):
			rate += 10
			mods.append("Whitesmith +10%")
		var hasHoly = ((p.get("baseHeroId") == "acolyte") or p.get("board").any((func(m = null): return ((not T(m.get("isLocation"))) and (_eq(elementOf(g.cards.get(m.get("id"))), "holy") or _eq(tribeOf(g.cards.get(m.get("id"))), "Angel"))))))
		if T(hasHoly):
			rate += 5
			mods.append("Blessing +5%")
		var rc = (p.get("riskyRefines") if T(p.get("riskyRefines")) else 0)
		if _eq(rc, 0):
			rate += 5
			mods.append("Fresh Anvil +5%")
		else:
			var pen = min(20, (rc * 5))
			rate -= pen
			mods.append(("Overheat -" + S(pen) + "%"))
		if e.get("board").any((func(m_2 = null): return ((not T(m_2.get("isLocation"))) and _has(["Demon", "Undead"], tribeOf(g.cards.get(m_2.get("id"))))))):
			rate -= 5
			mods.append("Demon/Undead Curse -5%")
	rate = (max(5, min(100, rate)) if T(isRisky) else 100)
	return {"lv": lv, "ore": tbl.get("ore"), "safe": safe, "cur": cur, "next": next, "isRisky": isRisky, "rate": rate, "mods": mods, "manaCost": (2 if T(enriched) else 1)}
static func doRefine(g = null, side = null, handIdx = null, enriched = null) -> Variant:
	var p = g.players[side]
	var inst = _at(p.get("hand"), handIdx)
	if ((((not T(inst)) or T(g.get("over"))) or T(g.get("pending"))) or (not _eq(g.get("active"), side))):
		return null
	var d = g.cards.get(inst.get("id"))
	if (((d.get("type") != "weapon") or (not T(d.get("weaponLv")))) or _ge((inst.get("refine") if T(inst.get("refine")) else 0), 10)):
		return null
	var prof = refineProfile(g, side, inst, enriched)
	if _lt(p.get("mana"), prof.get("manaCost")):
		return null
	p["mana"] -= prof.get("manaCost")
	if T(prof.get("isRisky")):
		p["riskyRefines"] = ((p.get("riskyRefines") if T(p.get("riskyRefines")) else 0) + 1)
	var roll = (g.get("rng").call() * 100)
	var ok = ((not T(prof.get("isRisky"))) or _lt(roll, prof.get("rate")))
	if T(ok):
		inst["refine"] = ((inst.get("refine") if T(inst.get("refine")) else 0) + 1)
		inst["bonusAtk"] = ((inst.get("bonusAtk") if T(inst.get("bonusAtk")) else 0) + 1)
		if ((inst.get("refine") == 7) or (inst.get("refine") == 10)):
			inst["bonusDur"] = ((inst.get("bonusDur") if T(inst.get("bonusDur")) else 0) + 1)
		note(g, (("" + S(p.get("name")) + " refines a weapon in hand.") if (_eq(side, 1) and (not T(g.get("human1")))) else ("Refine SUCCESS! +" + S(inst.get("refine")) + " " + S(d.get("name")) + " [" + S(prof.get("rate")) + "%]")))
	else:
		_splice(p.get("hand"), handIdx, 1, [])
		note(g, ("Refine FAILED! " + S(d.get("name")) + " shattered! [" + S(prof.get("rate")) + "%]"))
	return {"ok": ok, "rate": prof.get("rate")}
# ---------- actions.js ----------
static func triggerSecrets(g = null, defSide = null, kind = null, ctx = null) -> Variant:
	if ctx == null: ctx = {}
	if T(g.get("over")):
		return null
	var D = g.players[defSide]
	var _f172 = func(s = null):
		var d = g.cards.get(s.get("id"))
		if ((not T(d)) or (not T(d.get("secret")))):
			return false
		var tr = d.get("secret").get("trigger")
		return ((_eq(tr, kind) or (_eq(kind, "hero_attacked") and _eq(tr, "enemy_attack"))) or (_eq(tr, "hero_or_spell") and (_eq(kind, "hero_attacked") or _eq(kind, "enemy_damage_spell"))))
	var matching = D.get("secrets").filter(_f172)
	for sec in _it(matching):
		if T(g.get("over")):
			break
		var i = _findIndex(D.get("secrets"), (func(x = null): return (x.get("uid") == sec.get("uid"))))
		if _lt(i, 0):
			continue
		if (T(ctx.get("target")) and (ctx.get("target").get("kind") == "minion")):
			var f = findMinion(g, ctx.get("target").get("uid"))
			if ((not T(f)) or (f.get("m").get("hp") <= 0)):
				continue
		_splice(D.get("secrets"), i, 1, [])
		var d_2 = g.cards.get(sec.get("id"))
		note(g, ("TRAP ACTIVATED! " + S(D.get("name")) + "'s " + S(d_2.get("name")) + " springs!"))
		emit(g, "secret", _merge([{"side": defSide, "id": sec.get("id"), "on": kind, "target": (ctx.get("target") if T(ctx.get("target")) else null)}, ({"to": ctx.get("to")} if T(ctx.get("to")) else ctx.get("to"))]))
		var prevGold = g.get("goldCtx")
		g["goldCtx"] = (not (not T(sec.get("golden"))))
		var _f174 = func():
			var _r173 = runEffect(g, d_2.get("secret").get("effect"), defSide, (ctx.get("target") if T(ctx.get("target")) else null), null, false, true)
			g["goldCtx"] = prevGold
			return _r173
		withSource(g, d_2.get("name"), _f174)
		g["goldCtx"] = prevGold
		resolveDeaths(g)
	return null
static func isOutcast(p = null, idx = null) -> Variant:
	return (_eq(idx, 0) or _eq(idx, (p.get("hand").size() - 1)))
static func dropGuard(g = null) -> Variant:
	for p in _it(g.players):
		p["guard"] = 0
	return null
static func playCard(g = null, side = null, idx = null, target = null, pos = null) -> Variant:
	var inst = _at(g.players[side].get("hand"), idx)
	var prev = g.get("goldCtx")
	g["goldCtx"] = (not (not (T(inst) and T(inst.get("golden")))))
	var _f177 = func():
		var _r176 = playCardInner(g, side, idx, target, pos)
		g["goldCtx"] = prev
		dropGuard(g)
		return _r176
	var _r175 = withSource(g, (g.cards.get(inst.get("id")).get("name") if T(inst) else ""), _f177)
	g["goldCtx"] = prev
	dropGuard(g)
	return _r175
static func playCardInner(g = null, side = null, idx = null, target = null, pos = null) -> Variant:
	if (not T(canPlay(g, side, idx))):
		return false
	var p = g.players[side]
	var inst = _at(p.get("hand"), idx)
	var c = g.cards.get(inst.get("id"))
	var spec = targetSpec(c, g, side)
	var useTarget = null
	if T(spec):
		var vt = validTargets(g, side, spec, (c.get("type") == "spell"))
		if T(vt.size()):
			if ((not T(target)) or (not vt.any((func(r = null): return T(sameRef(r, target)))))):
				return false
			useTarget = target
	var combo = (p.get("played") > 0)
	var outer = (isOutcast(p, idx) if (not (not T(c.get("outcast")))) else false)
	var memUp = memoryActive(g, side, c)
	var before = plainCost(g, side, inst)
	p["mana"] -= effectiveCost(g, side, inst)
	_splice(p.get("hand"), idx, 1, [])
	p["played"] += 1
	note(g, (("" + S(p.get("name")) + " arms a Secret Trap!") if (T(c.get("isSecret")) and (_eq(side, 1) or T(g.get("human1")))) else ("" + S(p.get("name")) + " plays " + S(c.get("name")) + S((" (targeted)" if T(useTarget) else "")) + S((" (COMBO!)" if (T(combo) and T(c.get("combo"))) else "")) + ".")))
	emit(g, "play", ({"side": side, "id": null, "hidden": true} if ((T(c.get("isSecret")) and _eq(side, 1)) and (not T(g.get("human1")))) else _merge([{"side": side, "id": inst.get("id"), "target": (useTarget if T(useTarget) else null)}, ({"outcast": true} if T(outer) else outer)])))
	if T(c.get("overload")):
		p["overload"] += c.get("overload")
	if T(memUp):
		spendMemory(g, side, c.get("memory"))
	var prevUp = g.get("clockUp")
	var prevEyes = g.get("lensUp")
	g["clockUp"] = memUp
	g["lensUp"] = kilnPay(g, side, c, before)
	var ok = playResolve(g, side, p, inst, c, useTarget, combo, pos)
	if ((T(outer) and (not T(g.get("over")))) and (not _eq(ok, "deflected"))):
		runEffect(g, c.get("outcast"), side, useTarget, null, combo, (c.get("type") == "spell"), null, c.get("elem"))
		resolveDeaths(g)
		resolveQuests(g)
	var _r178 = (not (not T(ok)))
	g["clockUp"] = prevUp
	g["lensUp"] = prevEyes
	return _r178
static func playResolve(g = null, side = null, p = null, inst = null, c = null, useTarget = null, combo = null, pos = null) -> Variant:
	if (c.get("type") == "quest"):
		p["quest"] = {"id": c.get("questId"), "progress": 0}
		return true
	if (c.get("type") == "hero"):
		var j = (inst.get("job") if T(inst.get("job")) else {})
		var q = ((g.get("quests").get(j.get("q")) if T(j.get("q")) else j.get("q")) if (T(j.get("q")) and T(g.get("quests").get(j.get("q")))) else _find(g.get("quests").values(), (func(x = null): return (_eq(x.get("evolveTo"), c.get("heroKey")) or (x.get("branches") if T(x.get("branches")) else []).any((func(b = null): return _eq(b.get("evolveTo"), c.get("heroKey"))))))))
		var branch = (_at(q.get("branches"), j.get("branch")) if ((T(q) and T(q.get("branches"))) and _ge(j.get("branch"), 0)) else _or((_find((q.get("branches") if T(q.get("branches")) else []), (func(b_2 = null): return _eq(b_2.get("evolveTo"), c.get("heroKey")))) if T(q) else q), null))
		trackQuest(g, side, "play_card")
		if T(q):
			finishJobChange(g, side, q, branch)
		else:
			p["heroId"] = c.get("heroKey")
			p["name"] = g.get("heroes").get(c.get("heroKey")).get("name")
			p["powerUsed"] = false
			emit(g, "jobchange", {"side": side, "to": c.get("heroKey")})
		resolveDeaths(g)
		resolveQuests(g)
		return true
	trackQuest(g, side, "play_card")
	if T(c.get("isSecret")):
		trackQuest(g, side, "play_spell")
		p.get("secrets").append({"uid": _inc(g, "uid", 1, true), "id": inst.get("id"), "golden": (not (not T(inst.get("golden"))))})
		onSpellCast(g, side)
		resolveDeaths(g)
		resolveQuests(g)
		return true
	if (c.get("type") == "weapon"):
		var lv = (inst.get("refine") if T(inst.get("refine")) else 0)
		var atk = ((c.get("atk") + (c.get("comboAtk") if (T(combo) and T(c.get("comboAtk"))) else 0)) + (inst.get("bonusAtk") if T(inst.get("bonusAtk")) else 0))
		var dur = ((c.get("durability") if T(c.get("durability")) else 2) + (inst.get("bonusDur") if T(inst.get("bonusDur")) else 0))
		p["weapon"] = {"id": inst.get("id"), "name": (S((("+" + S(lv) + " ") if _gt(lv, 0) else "")) + S(c.get("name"))), "atk": atk, "durability": dur, "maxDurability": dur, "refine": lv, "elem": (c.get("elem") if T(c.get("elem")) else null), "lifesteal": (not (not T(c.get("lifesteal")))), "immuneAttack": (not (not T(c.get("immuneAttack")))), "windfury": (not (not T(c.get("windfury"))))}
		p["heroAttacks"] = (0 if T(p.get("heroAttacked")) else weaponSwings(p.get("weapon")))
		if T(c.get("onEquip")):
			runEffect(g, c.get("onEquip"), side, null, null, combo, false)
	else:
		if (c.get("type") == "location"):
			_splice(p.get("board"), min((pos if (pos != null) else p.get("board").size()), p.get("board").size()), 0, [makeMinion(g, inst.get("id"), side)])
		else:
			if (c.get("type") == "minion"):
				trackQuest(g, side, "play_minion")
				if T(c.get("shield")):
					trackQuest(g, side, "play_shield")
				var m = makeMinion(g, inst.get("id"), side)
				if (T(inst.get("atkBuff")) or T(inst.get("hpBuff"))):
					m["atk"] = max(0, (m.get("atk") + (inst.get("atkBuff") if T(inst.get("atkBuff")) else 0)))
					var _t179 = max(1, (m.get("hp") + (inst.get("hpBuff") if T(inst.get("hpBuff")) else 0)))
					m["hp"] = _t179
					m["maxHp"] = _t179
					m["ench"] = [{"n": "*hand", "a": (inst.get("atkBuff") if T(inst.get("atkBuff")) else 0), "h": (inst.get("hpBuff") if T(inst.get("hpBuff")) else 0), "kw": [], "c": 1}]
					enchSeen(m)
				enterBoard(g, side, m, pos)
				if T(c.get("battlecry")):
					runEffect(g, c.get("battlecry"), side, useTarget, MR(m), combo, false, null, c.get("elem"))
				resolveDeaths(g)
				if ((m.get("hp") > 0) and (not T(g.get("over")))):
					triggerSecrets(g, foe(side), "enemy_play_minion", {"target": MR(m)})
			else:
				trackQuest(g, side, "play_spell")
				if T(isDamageSpell(c)):
					triggerSecrets(g, foe(side), "enemy_damage_spell", {"target": R(side)})
					if T(g.get("over")):
						return true
				var off = deflects(g, side, useTarget, c.get("name"))
				if (not T(off)):
					runEffect(g, c.get("effect"), side, useTarget, null, combo, true, null, c.get("elem"))
				onSpellCast(g, side)
				if T(off):
					resolveDeaths(g)
					resolveQuests(g)
					return "deflected"
	resolveDeaths(g)
	resolveQuests(g)
	return true
static func deflects(g = null, side = null, ref = null, name_2 = null) -> Variant:
	var f = (findMinion(g, ref.get("uid")) if ((T(ref) and (ref.get("kind") == "minion")) and (not _eq(ref.get("side"), side))) else null)
	if ((not T(f)) or (not T(f.get("m").get("deflect")))):
		return false
	f.get("m")["deflect"] = false
	note(g, ("" + S(f.get("m").get("name")) + " deflects " + S(name_2) + "."))
	emit(g, "deflect", {"uid": f.get("m").get("uid"), "side": f.get("side")})
	return true
static func onSpellCast(g = null, side = null) -> Variant:
	var p = g.players[side]
	for m in _it(p.get("board")):
		if (m.get("hp") <= 0):
			continue
		if T(m.get("spellGrow")):
			var _f180 = func():
				m["atk"] += 1
				m["hp"] += 1
				m["maxHp"] += 1
			byItself(g, m, _f180)
		if T(m.get("spellShuriken")):
			var t = pick(g, (_arr(g.players[foe(side)].get("board").filter((func(x = null): return ((x.get("hp") > 0) and (not T(x.get("isLocation")))))).map(MR)) + [R(foe(side))]))
			if T(t):
				withSource(g, m.get("name"), (func(): return dealDamage(g, t, 2, side, {})))
	return null
static func powerUsable(g = null, side = null) -> Variant:
	var p = g.players[side]
	var pw = heroPower(g, side)
	return ((((((not T(g.get("over"))) and (not T(g.get("pending")))) and _eq(g.get("active"), side)) and (not T(p.get("powerUsed")))) and _ge(p.get("mana"), pw.get("cost"))) and (not T(powerBlocked(g, side, pw))))
static func usePower(g = null, side = null, target = null) -> Variant:
	if (not T(powerUsable(g, side))):
		return false
	var p = g.players[side]
	var pw = heroPower(g, side)
	if T(pw.get("target")):
		var vt = validTargets(g, side, pw.get("target"), true)
		if ((not T(target)) or (not vt.any((func(r = null): return T(sameRef(r, target)))))):
			return false
	var combo = (p.get("played") > 0)
	p["mana"] -= pw.get("cost")
	p["powerUsed"] = true
	note(g, ("" + S(p.get("name")) + " uses " + S(pw.get("name")) + "."))
	emit(g, "power", {"side": side, "target": (target if T(pw.get("target")) else null)})
	var prevGold = g.get("goldCtx")
	g["goldCtx"] = (not (not T(p.get("goldenHero"))))
	if (not (T(pw.get("target")) and T(deflects(g, side, target, pw.get("name"))))):
		var _f182 = func():
			var _r181 = runEffect(g, pw.get("effect"), side, (target if T(pw.get("target")) else null), R(side), combo, (not (not T(pw.get("effect").get("isSpell")))))
			g["goldCtx"] = prevGold
			return _r181
		withSource(g, pw.get("name"), _f182)
	g["goldCtx"] = prevGold
	resolveDeaths(g)
	resolveQuests(g)
	return true
static var TITAN_ALL
static func titanSkills(g = null, m = null) -> Variant:
	return ((g.cards.get(m.get("id")).get("titan") if (T(m) and T(m.get("titan"))) else (m.get("titan") if T(m) else m)) if ((T(m) and T(m.get("titan"))) and T(g.cards.get(m.get("id")).get("titan"))) else null)
static func titanBound(m = null) -> Variant:
	return (not (not ((T(m) and T(m.get("titan"))) and (not _eq(m.get("titanUsed"), TITAN_ALL)))))
static func titanReady(g = null, m = null, k = null) -> Variant:
	if k == null: k = null
	var list = titanSkills(g, m)
	if ((((((not T(list)) or (m.get("hp") <= 0)) or T(g.get("over"))) or T(g.get("pending"))) or (not _eq(g.get("active"), m.get("side")))) or _eq(m.get("titanTurn"), g.get("turn"))):
		return false
	var free_2 = (func(i = null): return ((not T((m.get("titanUsed") & (1 << i)))) and ((not T(_at(list, i).get("last"))) or _everyi(list, (func(s = null, j = null): return (_eq(j, i) or T((m.get("titanUsed") & (1 << j)))))))))
	return (_somei(list, (func(_x = null, i_2 = null): return T(free_2.call(i_2)))) if (k == null) else (free_2.call(k) if (not (not T(_at(list, k)))) else false))
static func useTitan(g = null, side = null, uid = null, k = null) -> Variant:
	var f = findMinion(g, uid)
	if ((((not T(f)) or (not _eq(f.get("side"), side))) or (not T(_isint(k)))) or (not T(titanReady(g, f.get("m"), k)))):
		return false
	var m = f.get("m")
	var d = g.cards.get(m.get("id"))
	var s = _at(d.get("titan"), k)
	m["titanUsed"] |= (1 << k)
	m["titanTurn"] = g.get("turn")
	m["stealth"] = false
	note(g, ("" + S(m.get("name")) + " uses " + S(s.get("name")) + "."))
	emit(g, "titan", {"side": side, "uid": uid, "id": m.get("id"), "k": k, "last": (not (not T(s.get("last"))))})
	var prevGold = g.get("goldCtx")
	g["goldCtx"] = (not (not T(m.get("golden"))))
	var _f184 = func():
		var _r183 = runEffect(g, s.get("effect"), side, (MR(m) if T(s.get("self")) else null), MR(m), false, false, null, d.get("elem"))
		g["goldCtx"] = prevGold
		return _r183
	withSource(g, s.get("name"), _f184)
	g["goldCtx"] = prevGold
	resolveDeaths(g)
	resolveQuests(g)
	return true
static func minionCanAttack(g = null, m = null) -> Variant:
	if (((((((not T(m)) or T(m.get("isLocation"))) or (m.get("hp") <= 0)) or T(m.get("frozen"))) or (m.get("attacks") <= 0)) or _le(m.get("atk"), 0)) or T(titanBound(m))):
		return false
	if ((T(g.get("over")) or T(g.get("pending"))) or (not _eq(g.get("active"), m.get("side")))):
		return false
	if ((not T(m.get("sick"))) or T(m.get("charge"))):
		return true
	if T(m.get("rush")):
		return attackTargets(g, m.get("side")).any((func(t = null): return (t.get("kind") == "minion")))
	return false
static func canHeroAttack(g = null, side = null) -> Variant:
	var p = g.players[side]
	return (not (not ((((((((T(p.get("weapon")) and _gt(p.get("weapon").get("atk"), 0)) and _gt(p.get("weapon").get("durability"), 0)) and _gt(p.get("heroAttacks"), 0)) and (p.get("hp") > 0)) and (not T(p.get("frozen")))) and _eq(g.get("active"), side)) and (not T(g.get("over")))) and (not T(g.get("pending"))))))
static func minionTargets(g = null, m = null) -> Variant:
	var t = attackTargets(g, m.get("side"))
	if ((T(m.get("sick")) and T(m.get("rush"))) and (not T(m.get("charge")))):
		t = t.filter((func(r = null): return (r.get("kind") == "minion")))
	return t
static func attack(g = null, side = null, attackerRef = null, target = null) -> Variant:
	var _r185 = attackInner(g, side, attackerRef, target)
	dropGuard(g)
	return _r185
static func attackInner(g = null, side = null, attackerRef = null, target = null) -> Variant:
	if ((T(g.get("over")) or T(g.get("pending"))) or (not _eq(g.get("active"), side))):
		return false
	if (attackerRef.get("kind") == "hero"):
		return heroAttack(g, side, target)
	var f = findMinion(g, attackerRef.get("uid"))
	if ((not T(f)) or (not _eq(f.get("side"), side))):
		return false
	var a = f.get("m")
	if (not T(minionCanAttack(g, a))):
		return false
	if (not minionTargets(g, a).any((func(r = null): return T(sameRef(r, target))))):
		return false
	a["attacks"] -= 1
	a["attackedTurn"] = g.get("turn")
	g.players[side]["attackTurn"] = g.get("turn")
	a["stealth"] = false
	trackQuest(g, side, "attack")
	trackQuest(g, side, "attack_or_buff")
	if ((target.get("kind") == "hero") and (not _eq(target.get("side"), side))):
		trackQuest(g, side, "face_or_kill")
	note(g, ("" + S(a.get("name")) + " attacks " + S(refName(g, target)) + "."))
	var line = g.get("logSeq")
	triggerSecrets(g, foe(side), ("hero_attacked" if (target.get("kind") == "hero") else "enemy_attack"), {"target": MR(a), "to": target})
	if ((T(g.get("over")) or (a.get("hp") <= 0)) or T(a.get("frozen"))):
		resolveDeaths(g)
		resolveQuests(g)
		return true
	emit(g, "attack", {"from": attackerRef, "to": target})
	var ae = elementOf(g.cards.get(a.get("id")))
	var pierce = ((not (not T(g.cards.get(a.get("id")).get("pierceAttack")))) and (not T(a.get("silenced"))))
	var _f186 = func():
		if (target.get("kind") == "hero"):
			dealDamage(g, target, a.get("atk"), side, {"elem": ae, "lifesteal": a.get("lifesteal"), "pierce": pierce})
		else:
			var tf = findMinion(g, target.get("uid"))
			if T(tf):
				var dm = tf.get("m")
				var atkA = a.get("atk")
				var parried = parries(dm)
				var atkB = (atkA if T(parried) else dm.get("atk"))
				dealDamage(g, target, atkA, side, {"strike": true, "poison": a.get("poison"), "freeze": a.get("freezeAttacker"), "elem": ae, "lifesteal": a.get("lifesteal"), "pierce": pierce})
				if T(a.get("cleave")):
					var eb = g.players[tf.get("side")].get("board")
					for adj in [_at(eb, (tf.get("idx") - 1)), _at(eb, (tf.get("idx") + 1))]:
						if ((T(adj) and (adj.get("hp") > 0)) and (not T(adj.get("isLocation")))):
							dealDamage(g, MR(adj), atkA, side, {"poison": a.get("poison"), "elem": ae})
				if _gt(atkB, 0):
					dealDamage(g, MR(a), atkB, foe(side), ({} if T(parried) else {"poison": dm.get("poison"), "freeze": dm.get("freezeAttacker"), "elem": elementOf(g.cards.get(dm.get("id")))}))
				if (_gt(dm.get("thorns"), 0) and (a.get("hp") > 0)):
					emit(g, "thorns", {"uid": dm.get("uid"), "side": dm.get("side"), "by": dm.get("thorns")})
					dealDamage(g, MR(a), dm.get("thorns"), foe(side), {})
				musicAfterCombat(g, a, dm)
				afterMinionAttack(g, side, a, target)
	withSource(g, a.get("name"), _f186, {"line": line, "from": MR(a), "to": target})
	resolveDeaths(g)
	resolveQuests(g)
	return true
static func parries(m = null) -> Variant:
	return ((not T(m.get("dodge"))) if T(m.get("parry")) else m.get("parry"))
static func heroAttack(g = null, side = null, target = null) -> Variant:
	if (not T(canHeroAttack(g, side))):
		return false
	if (not attackTargets(g, side).any((func(r = null): return T(sameRef(r, target))))):
		return false
	var p = g.players[side]
	var w = p.get("weapon")
	p["heroAttacks"] -= 1
	p["heroAttacked"] = true
	p["attackTurn"] = g.get("turn")
	trackQuest(g, side, "attack")
	if ((target.get("kind") == "hero") and (not _eq(target.get("side"), side))):
		trackQuest(g, side, "face_or_kill")
	note(g, ("" + S(p.get("name")) + " strikes " + S(refName(g, target)) + " with " + S(w.get("name")) + "!"))
	var line = g.get("logSeq")
	triggerSecrets(g, foe(side), ("hero_attacked" if (target.get("kind") == "hero") else "enemy_attack"), {"target": R(side), "to": target})
	if ((T(g.get("over")) or T(p.get("frozen"))) or (p.get("hp") <= 0)):
		resolveDeaths(g)
		resolveQuests(g)
		return true
	emit(g, "attack", {"from": R(side), "to": target})
	var _f187 = func():
		var blow = (w.get("atk") + weaponBonus(g, w, target))
		if (target.get("kind") == "hero"):
			dealDamage(g, target, blow, side, {"elem": w.get("elem"), "lifesteal": w.get("lifesteal")})
		else:
			var tf = findMinion(g, target.get("uid"))
			if T(tf):
				var parried = parries(tf.get("m"))
				var atkB = (blow if T(parried) else tf.get("m").get("atk"))
				var thorns = tf.get("m").get("thorns")
				dealDamage(g, target, blow, side, {"strike": true, "elem": w.get("elem"), "lifesteal": w.get("lifesteal")})
				if (_gt(atkB, 0) and (not T(w.get("immuneAttack")))):
					dealDamage(g, R(side), atkB, foe(side), ({} if T(parried) else {"elem": elementOf(g.cards.get(tf.get("m").get("id")))}))
				if ((_gt(thorns, 0) and (not T(w.get("immuneAttack")))) and (p.get("hp") > 0)):
					emit(g, "thorns", {"uid": tf.get("m").get("uid"), "side": tf.get("side"), "by": thorns})
					dealDamage(g, R(side), thorns, foe(side), {})
		afterHeroAttack(g, side, w.get("id"))
		musicAfterHeroAttack(g, side, w.get("id"), target)
	withSource(g, w.get("name"), _f187, {"line": line, "from": R(side), "to": target})
	w["durability"] -= 1
	if _le(w.get("durability"), 0):
		note(g, ("" + S(w.get("name")) + " shatters!"))
		p["weapon"] = null
		emit(g, "weaponbreak", {"side": side})
	resolveDeaths(g)
	resolveQuests(g)
	return true
static func activateLocation(g = null, side = null, uid = null, target = null) -> Variant:
	if ((T(g.get("over")) or T(g.get("pending"))) or (not _eq(g.get("active"), side))):
		return false
	var f = findMinion(g, uid)
	if ((not T(f)) or (not _eq(f.get("side"), side))):
		return false
	var m = f.get("m")
	if (not (((T(m.get("isLocation")) and _gt(m.get("durability"), 0)) and (m.get("cooldown") == 0)) and (m.get("hp") > 0))):
		return false
	var d = g.cards.get(m.get("id"))
	if T(d.get("locTarget")):
		var vt = validTargets(g, side, d.get("locTarget"))
		if ((not T(target)) or (not vt.any((func(r = null): return T(sameRef(r, target)))))):
			return false
	m["durability"] -= 1
	m["hp"] = m.get("durability")
	m["cooldown"] = 2
	note(g, ("" + S(g.players[side].get("name")) + " activates " + S(m.get("name")) + " (" + S(m.get("durability")) + " left)."))
	withSource(g, m.get("name"), (func(): return runEffect(g, d.get("locEffect"), side, (target if T(d.get("locTarget")) else null), MR(m), false, false, null, d.get("elem"))))
	resolveDeaths(g)
	resolveQuests(g)
	return true
static func locationTargetSpec(g = null, m = null) -> Variant:
	return (g.cards.get(m.get("id")).get("locTarget") if T(g.cards.get(m.get("id")).get("locTarget")) else null)
static func resolvePending(g = null, choice = null) -> Variant:
	var pd = g.get("pending")
	if (not T(pd)):
		return false
	if ((pd.get("type") == "discover") and (not _has(pd.get("choices"), choice))):
		return false
	var p = g.players[pd.get("side")]
	g["pending"] = null
	if (pd.get("type") == "discover"):
		if (_lt(p.get("hand").size(), MAX_HAND) and T(g.cards.get(choice))):
			var inst = mk(g, choice)
			if T(pd.get("discount")):
				inst["tmpCostMod"] = (-pd.get("discount"))
				inst["tmpCostTurn"] = g.get("turn")
			p.get("hand").append(inst)
	else:
		if (pd.get("type") == "predict"):
			var i = (choice if ((_isnum(choice) and _ge(choice, 0)) and _lt(choice, pd.get("uids").size())) else max(0, _index(pd.get("uids"), choice)))
			applyPredict(g, pd.get("side"), pd.get("uids"), i, pd.get("hook"))
		else:
			if (pd.get("type") == "branch"):
				var bi = (choice if T(_at(pd.get("choices"), choice)) else 0)
				giveJobCard(g, pd.get("side"), pd.get("q"), bi)
	if ((not T(g.get("pending"))) and T(g.get("pendingQ").size())):
		g["pending"] = g.get("pendingQ").pop_front()
	resolveDeaths(g)
	resolveQuests(g)
	return true
# ---------- preview.js ----------
static func copyHand(a = null) -> Variant:
	return a.map((func(x = null): return _merge([x])))
static func copyBoard(a = null) -> Variant:
	return a.map((func(x = null): return _merge([x])))
static func copySecrets(a = null) -> Variant:
	return a.map((func(x = null): return _merge([x])))
static func fill(c = null, p = null) -> Variant:
	c["deck"] = p.get("deck").duplicate()
	c["hand"] = copyHand(p.get("hand"))
	c["board"] = copyBoard(p.get("board"))
	c["secrets"] = copySecrets(p.get("secrets"))
	c["graveyard"] = p.get("graveyard").duplicate()
	c["deadFriendlyHistory"] = p.get("deadFriendlyHistory").duplicate()
	if T(p.get("weapon")):
		c["weapon"] = _merge([p.get("weapon")])
	if T(p.get("quest")):
		c["quest"] = _merge([p.get("quest")])
	return c
static func copyMe(p = null) -> Variant:
	return fill(_merge([p]), p)
static func copyFoe(p = null) -> Variant:
	return fill(_merge([p]), p)
static func previewCopy(g = null, side = null, seed_2 = null) -> Variant:
	var c = _merge([g])
	c["players"] = [copyMe(g.players[0]), copyFoe(g.players[1])]
	c["log"] = []
	c["events"] = []
	c["noEnch"] = true
	c["pending"] = (_merge([g.get("pending")]) if T(g.get("pending")) else g.get("pending"))
	c["pendingQ"] = g.get("pendingQ").map((func(x = null): return _merge([x])))
	c["rng"] = createSeededRng(seed_2)
	c.players[foe(side)]["secrets"] = []
	for p in _it(c.players):
		var top = _at(p.get("deck"), (p.get("deck").size() - 1))
		var known = (p.get("deck").pop_back() if ((_eq(p.get("side"), side) and T(top)) and _eq(top.get("uid"), p.get("knownTop"))) else null)
		shuffle(c, p.get("deck"))
		if T(known):
			p.get("deck").append(known)
	return c
static func previewDead(c = null, ref = null) -> Variant:
	if (ref.get("kind") == "hero"):
		return (c.players[ref.get("side")].get("hp") <= 0)
	var f = findMinion(c, ref.get("uid"))
	if T(f):
		return (f.get("m").get("hp") <= 0)
	return (not c.players.any((func(p = null): return p.get("hand").any((func(h = null): return (h.get("uid") == ref.get("uid")))))))
static func healthOf(c = null, ref = null) -> Variant:
	if (ref.get("kind") == "hero"):
		var p = c.players[ref.get("side")]
		return ("" + S(max(0, p.get("hp"))) + "/" + S(p.get("armor")))
	var f = findMinion(c, ref.get("uid"))
	if T(f):
		return ("" + S(max(0, f.get("m").get("hp"))) + "/0")
	return ("0/0" if T(previewDead(c, ref)) else null)
static func previewLethal(g = null, side = null, action = null) -> Variant:
	return previewAction(g, side, action).get("dies")
static func previewAction(g = null, side = null, action = null) -> Variant:
	var none = {"dies": [], "weak": [], "adv": [], "hp": []}
	if ((not T(action)) or (not T(action.get("target")))):
		return none
	var watch = [action.get("target")]
	if ((action.get("type") == "attack") and T(action.get("from"))):
		watch.append(action.get("from"))
	var units = []
	for p in _it(g.players):
		units.append({"side": p.get("side"), "kind": "hero"})
		for m in _it(p.get("board")):
			if (not T(m.get("isLocation"))):
				units.append({"side": p.get("side"), "kind": "minion", "uid": m.get("uid")})
	var after = []
	var runs = []
	var weak = []
	var adv = []
	for seed_2 in _it([11, 977, 40503]):
		var c = previewCopy(g, side, seed_2)
		var ok = false
		if (action.get("type") == "attack"):
			ok = attack(c, side, action.get("from"), action.get("target"))
		else:
			if (action.get("type") == "power"):
				ok = usePower(c, side, action.get("target"))
			else:
				if (action.get("type") == "play"):
					ok = playCard(c, side, action.get("hand"), action.get("target"))
				else:
					if (action.get("type") == "loc"):
						ok = activateLocation(c, side, action.get("uid"), action.get("target"))
		if _eq(ok, false):
			return none
		runs.append(watch.map((func(r = null): return previewDead(c, r))))
		after.append(units.map((func(r_2 = null): return healthOf(c, r_2))))
		if _eq(seed_2, 11):
			for ev in _it(c.get("events")):
				if ((ev.get("type") == "dmg") and T(ev.get("weak"))):
					var seen = _find(adv, (func(w = null): return T(sameRef(w.get("ref"), ev.get("ref")))))
					if T(seen):
						seen["base"] += ev.get("adv").get("base")
						seen["amt"] += ev.get("amt")
						continue
					weak.append(ev.get("ref"))
					adv.append(_merge([{"ref": ev.get("ref")}, ev.get("adv"), {"amt": ev.get("amt")}]))
	var _f189 = func(_a188 = null):
		var now = _a188.get("now")
		var then = _a188.get("then")
		return ((T(_at(then, 0)) and (not _eq(_at(then, 0), now))) and then.all((func(t = null): return _eq(t, _at(then, 0)))))
	var _f192 = func(_a190 = null):
		var ref_2 = _a190.get("ref")
		var then_2 = _a190.get("then")
		var _t191 = _split(_at(then_2, 0), "/").map(_num)
		var hp = _at(_t191, 0)
		var armor = _at(_t191, 1)
		return {"ref": ref_2, "hp": hp, "armor": armor}
	return {"dies": _filteri(watch, (func(r_3 = null, i = null): return runs.all((func(run = null): return T(_at(run, i)))))), "weak": weak, "adv": adv, "hp": _mapi(units, (func(ref = null, i_2 = null): return {"ref": ref, "now": healthOf(g, ref), "then": after.map((func(a = null): return _at(a, i_2)))})).filter(_f189).map(_f192)}
static func effectDamagePreview(g = null, side = null, e = null, isSpell = null) -> Variant:
	if (((not T(e)) or (not _gt(e.get("amount"), 0))) or ((e.get("kind") != "damage") and (e.get("kind") != "aoe"))):
		return null
	return (e.get("amount") + (spellBonus(g, side) if (T(isSpell) or T(e.get("isSpell"))) else 0))
static func withCombo(k = null) -> Variant:
	return (func(e = null): return ([_at(e, k), (_at(e, k) + e.get("comboBonus"))] if T(e.get("comboBonus")) else [_at(e, k)]))
static var SPELL_NUMBERS
static func SPELL_NUMBERS_aoe(e = null) -> Variant:
	return ([e.get("amount"), e.get("vs").get("amount")] if T(e.get("vs")) else withCombo("amount").call(e))
static func SPELL_NUMBERS_aoeAll(e = null) -> Variant:
	return [e.get("amount")]
static func SPELL_NUMBERS_damageAndHeal(e = null) -> Variant:
	return [e.get("amount")]
static func SPELL_NUMBERS_damageAndSummon(e = null) -> Variant:
	return [e.get("amount")]
static func SPELL_NUMBERS_damageAndMulti(e = null) -> Variant:
	return [e.get("amount"), (e.get("hitAmt") if T(e.get("hitAmt")) else e.get("amount"))]
static func SPELL_NUMBERS_freezeEnemy(e = null) -> Variant:
	return ([e.get("amount")] if (T(e.get("all")) and T(e.get("amount"))) else [])
static func SPELL_NUMBERS_randomMulti(e = null) -> Variant:
	return [e.get("hits")]
static func SPELL_NUMBERS_fourVortex(e = null) -> Variant:
	return [(e.get("hits") if T(e.get("hits")) else 4)]
static func SPELL_NUMBERS_looseString(e = null) -> Variant:
	return [(e.get("hitAmt") if T(e.get("hitAmt")) else 1)]
static func SPELL_NUMBERS_allInPunch(e = null) -> Variant:
	return [(e.get("base") if T(e.get("base")) else 4)]
static func SPELL_NUMBERS_acidVolley(e = null) -> Variant:
	return [(e.get("base") if T(e.get("base")) else 3)]
static func SPELL_NUMBERS_shatterArmor(e = null) -> Variant:
	return [(e.get("amount") if T(e.get("amount")) else 3)]
static func SPELL_NUMBERS_disarmTrick(e = null) -> Variant:
	return [(e.get("fallbackDmg") if T(e.get("fallbackDmg")) else 3)]
static func SPELL_NUMBERS_spendCrownsDmg(e = null) -> Variant:
	return [e.get("base")]
static func SPELL_NUMBERS_spendCrownsAoE(e = null) -> Variant:
	return [e.get("base")]
static func SPELL_NUMBERS_spendCoinsAoE(e = null) -> Variant:
	return [e.get("base")]
static func SPELL_NUMBERS_spendCoinsDmg(e = null) -> Variant:
	return [e.get("base"), (e.get("base") + e.get("bonus"))]
static func SPELL_NUMBERS_spendCoinsMulti(e = null) -> Variant:
	return [e.get("minHits")]
static func SPELL_NUMBERS_kiln(e = null) -> Variant:
	return (_at({"sudden_flare": [2, 4], "cobalt": [3, 1], "ruby": [4, 2], "furnace": [2], "prism": [6, 10], "dice": [2], "slice": [3, 6], "cleanser": [2], "flambe": [5, 9], "last_cut": [6]}, e.get("key")) if T(_at({"sudden_flare": [2, 4], "cobalt": [3, 1], "ruby": [4, 2], "furnace": [2], "prism": [6, 10], "dice": [2], "slice": [3, 6], "cleanser": [2], "flambe": [5, 9], "last_cut": [6]}, e.get("key"))) else [])
static func SPELL_NUMBERS_sl(e = null) -> Variant:
	return (_at({"sharp_note": [3, 4], "staccato": [2], "pause": [3], "symphony": [e.get("dmg")]}, e.get("key")) if T(_at({"sharp_note": [3, 4], "staccato": [2], "pause": [3], "symphony": [e.get("dmg")]}, e.get("key"))) else [])
static func SPELL_NUMBERS_clock(e = null) -> Variant:
	return (_at({"shattered_dial": [3, 5], "smoke": [2]}, e.get("key")) if T(_at({"shattered_dial": [3, 5], "smoke": [2]}, e.get("key"))) else [])
static func liveNumbers(g = null, side = null, d = null) -> Variant:
	var e = (((d.get("secret").get("effect") if T(d.get("secret")) else d.get("secret")) if T(d.get("isSecret")) else d.get("effect")) if T(d) else d)
	if (not T(e)):
		return []
	if ((e.get("kind") == "clock") and (e.get("key") == "thirteenth")):
		var spent = (g.players[side].get("totalMemorySpent") + (d.get("memory") if (T(d.get("memory")) and T(memoryActive(g, side, d))) else 0))
		return [{"base": 6, "now": min(16, (6 + spent))}]
	if ((e.get("kind") == "kiln") and (e.get("key") == "banquet")):
		return [{"base": 3, "now": (banquetDamage(g.players[side]) + spellBonus(g, side))}]
	if ((d.get("type") != "spell") and (not T(e.get("isSpell")))):
		return []
	var list = _at(SPELL_NUMBERS, e.get("kind"))
	var sd = spellBonus(g, side)
	return (list.call(e).map((func(base = null): return {"base": base, "now": (base + sd)})) if T(list) else [])
# ---------- ai.js ----------
static func blockOf(g = null, m = null) -> Variant:
	return (m.get("block") if (_gt(m.get("block"), 0) and (not _eq(m.get("blockTurn"), g.get("turn")))) else 0)
static func bleedLoss(m = null) -> Variant:
	return ((min(m.get("hp"), (m.get("bleed") * m.get("bleedLeft"))) * 0.8) if _gt(m.get("bleed"), 0) else 0)
static func guarded(m = null) -> Variant:
	return ((m.get("shield") if T(m.get("shield")) else m.get("dodge")) if (T(m.get("shield")) or T(m.get("dodge"))) else m.get("parry"))
static var AI
static func AI_value(m = null) -> Variant:
	return (((((((((((((((m.get("atk") * 1.5) + m.get("hp")) + (1 if T(m.get("taunt")) else 0)) + (2 if T(m.get("shield")) else 0)) + (2.5 if T(m.get("poison")) else 0)) + (2 if T(m.get("reborn")) else 0)) + (2 if T(m.get("windfury")) else 0)) + ((m.get("spellDmg") if T(m.get("spellDmg")) else 0) * 1.8)) + (2 if T(m.get("cleave")) else 0)) + ((m.get("block") if T(m.get("block")) else 0) * 1.5)) + (m.get("thorns") if T(m.get("thorns")) else 0)) + (2 if T(m.get("dodge")) else 0)) + (3.5 if T(m.get("parry")) else 0)) + (1.5 if T(m.get("deflect")) else 0)) - bleedLoss(m))
static func duelGain(d = null, m = null) -> Variant:
	var n = (d.get("battlecry").get("steal") if T(d.get("battlecry").get("steal")) else 1)
	var x = (d.get("atk") + n)
	var a = (d.get("hp") + n)
	var y = max(0, (m.get("atk") - n))
	var b = (m.get("hp") - n)
	var sh = m.get("shield")
	var i = [12]
	if ((T(m.get("poison")) and _gt(b, 0)) and _gt(y, 0)):
		a = min(a, 1)
	while (((T(_inc(i, 0, -1, true)) and _gt(a, 0)) and _gt(b, 0)) and (_gt(x, 0) or _gt(y, 0))):
		if T(sh):
			sh = false
		else:
			b -= x
		a -= y
	return ((((AI.get("value").call(m) + 2) if _le(b, 0) else 0) - (((d.get("atk") * 1.5) + d.get("hp")) if _le(a, 0) else 0)) + (((a - d.get("hp")) if _gt(a, 0) else 0) * 0.8))
static func titanStep(g = null, side = null) -> Variant:
	for m in _it(g.players[side].get("board")):
		if (not T(titanReady(g, m))):
			continue
		var list = g.cards.get(m.get("id")).get("titan")
		var ks = _mapi(list, (func(_x = null, k = null): return k)).filter((func(k_2 = null): return T(titanReady(g, m, k_2))))
		var armor = (g.players[foe(side)].get("armor") > 0)
		var k_3 = _nnL(_nnL(_find(ks, (func(i = null): return (T(armor) and (_at(list, i).get("effect").get("kind") == "shatterArmor")))), func(): return _find(ks, (func(i_2 = null): return T(_at(list, i_2).get("self"))))), func(): return _at(ks, 0))
		if T(useTitan(g, side, m.get("uid"), k_3)):
			return true
	return false
static func autoStep(g = null, side = null) -> Variant:
	if (T(g.get("over")) or (not _eq(g.get("active"), side))):
		return false
	if (T(g.get("pending")) and _eq(g.get("pending").get("side"), side)):
		resolvePending(g, aiPendingChoice(g))
	if T(g.get("pending")):
		return false
	if T(titanStep(g, side)):
		return true
	var p = g.players[side]
	var ji = _findIndexi(p.get("hand"), (func(c = null, i = null): return ((g.cards.get(c.get("id")).get("type") == "hero") and T(canPlay(g, side, i)))))
	if (_ge(ji, 0) and T(playCard(g, side, ji, null))):
		return true
	var qi = _findIndexi(p.get("hand"), (func(c_2 = null, i_2 = null): return ((g.cards.get(c_2.get("id")).get("type") == "quest") and T(canPlay(g, side, i_2)))))
	if (_ge(qi, 0) and T(playCard(g, side, qi, null))):
		return true
	for m in _it(p.get("board")):
		if ((not T(m.get("isLocation"))) or (not (_gt(m.get("durability"), 0) and (m.get("cooldown") == 0)))):
			continue
		var spec = g.cards.get(m.get("id")).get("locTarget")
		var t = null
		if T(spec):
			var vt = validTargets(g, side, spec)
			if (not T(vt.size())):
				continue
			var pref = vt.filter((func(r = null): return T((true if _eq(spec, "enemyMinion") else _eq(r.get("side"), side)))))
			t = pick(g, (pref if T(pref.size()) else vt))
		if T(activateLocation(g, side, m.get("uid"), t)):
			return true
	var opts = _mapi(p.get("hand"), (func(_x = null, i_3 = null): return i_3)).filter((func(i_4 = null): return (T(canPlay(g, side, i_4)) and (g.cards.get(_at(p.get("hand"), i_4).get("id")).get("type") != "quest"))))
	_sort(opts, (func(a = null, b = null): return (effectiveCost(g, side, _at(p.get("hand"), b)) - effectiveCost(g, side, _at(p.get("hand"), a)))))
	for i_5 in _it(opts):
		var c_3 = g.cards.get(_at(p.get("hand"), i_5).get("id"))
		var spec_2 = needsTarget(g, side, i_5)
		var tgt = null
		if T(spec_2):
			var ts = validTargets(g, side, spec_2, (c_3.get("type") == "spell"))
			var ef = ((c_3.get("effect") if T(c_3.get("effect")) else c_3.get("battlecry")) if (T(c_3.get("effect")) or T(c_3.get("battlecry"))) else {})
			var friendly = (_has(["heal", "buff", "spendCrownsBuff", "copyFriendly"], ef.get("kind")) or ((ef.get("kind") == "clock") and _has(["old_brass", "rewound", "heartbeat"], ef.get("key"))))
			var good = ts.filter((func(t_2 = null): return T((_eq(t_2.get("side"), side) if T(friendly) else (not _eq(t_2.get("side"), side))))))
			if ((not T(good.size())) and T(friendly)):
				continue
			var pool = (good if T(good.size()) else ts)
			var mins = pool.filter((func(t_3 = null): return (t_3.get("kind") == "minion")))
			tgt = (pick(g, (mins if T(mins.size()) else pool)) if T(friendly) else _orL(bestDamageTarget(g, side, pool), func(): return pick(g, pool)))
			if (not T(tgt)):
				continue
		if T(playCard(g, side, i_5, tgt)):
			return true
	if T(canHeroAttack(g, side)):
		var w = p.get("weapon")
		var ts_2 = attackTargets(g, side)
		var best = null
		for r_2 in _it(ts_2):
			var s = null
			if (r_2.get("kind") == "hero"):
				s = (w.get("atk") * (40 if _le(g.players[foe(side)].get("hp"), w.get("atk")) else 1.3))
			else:
				var m_2 = findMinion(g, r_2.get("uid")).get("m")
				s = (((AI.get("value").call(m_2) + 2) if ((not T(guarded(m_2))) and _ge(w.get("atk"), (m_2.get("hp") + blockOf(g, m_2)))) else (w.get("atk") * 0.6)) - ((w.get("atk") if T(m_2.get("parry")) else m_2.get("atk")) * (1.5 if (p.get("hp") <= 12) else 0.7)))
			if ((not T(best)) or _gt(s, best.get("s"))):
				best = {"s": s, "r": r_2}
		if ((T(best) and _gt(best.get("s"), 0.5)) and T(attack(g, side, R(side), best.get("r")))):
			return true
	for m_3 in _it(p.get("board")):
		if (not T(minionCanAttack(g, m_3))):
			continue
		var ts_3 = minionTargets(g, m_3)
		if (not T(ts_3.size())):
			continue
		var e = g.players[foe(side)]
		var best_2 = null
		for r_3 in _it(ts_3):
			var s_2 = null
			if (r_3.get("kind") == "hero"):
				s_2 = (m_3.get("atk") * (40 if _le(e.get("hp"), m_3.get("atk")) else 1.1))
			else:
				var d = findMinion(g, r_3.get("uid")).get("m")
				var kills = (((not T(d.get("parry"))) if (T(m_3.get("poison")) and (not T(d.get("dodge")))) else ((not T(d.get("dodge"))) if T(m_3.get("poison")) else m_3.get("poison"))) if ((T(m_3.get("poison")) and (not T(d.get("dodge")))) and (not T(d.get("parry")))) else ((not T(guarded(d))) and _ge(m_3.get("atk"), (d.get("hp") + blockOf(g, d)))))
				var survives = ((((m_3.get("atk") if T(d.get("parry")) else d.get("atk")) + (d.get("thorns") if T(d.get("thorns")) else 0)) < m_3.get("hp")) if (((m_3.get("atk") if T(d.get("parry")) else d.get("atk")) + (d.get("thorns") if T(d.get("thorns")) else 0)) < m_3.get("hp")) else m_3.get("shield"))
				s_2 = ((((AI.get("value").call(d) + 1) if T(kills) else (m_3.get("atk") * 0.4)) - (0 if T(survives) else (AI.get("value").call(m_3) * 0.9))) + (2 if T(d.get("taunt")) else 0))
			if ((not T(best_2)) or _gt(s_2, best_2.get("s"))):
				best_2 = {"s": s_2, "r": r_3}
		if ((T(best_2) and _gt(best_2.get("s"), (-1))) and T(attack(g, side, MR(m_3), best_2.get("r")))):
			return true
	if T(powerUsable(g, side)):
		var pw = heroPower(g, side)
		var tgt_2 = null
		var ok = true
		if T(pw.get("target")):
			var ts_4 = validTargets(g, side, pw.get("target"), true)
			var k = _has(["heal", "buff"], pw.get("effect").get("kind"))
			var pool_2 = ts_4.filter((func(t_4 = null): return T((_eq(t_4.get("side"), side) if T(k) else (not _eq(t_4.get("side"), side))))))
			tgt_2 = _orL(bestDamageTarget(g, side, pool_2), func(): return pick(g, (pool_2 if T(pool_2.size()) else ts_4)))
			ok = (not (not T(tgt_2)))
		if (T(ok) and T(usePower(g, side, tgt_2))):
			return true
		p["powerUsed"] = true
	return false
static func isCombo(c = null) -> Variant:
	return (not (not (((((T(c.get("comboAtk")) or T((c.get("effect") if T(c.get("effect")) else {}).get("comboBonus"))) or T((c.get("battlecry") if T(c.get("battlecry")) else {}).get("comboBonus"))) or ((c.get("battlecry") if T(c.get("battlecry")) else {}).get("kind") == "comboSelfBuff")) or ((c.get("effect") if T(c.get("effect")) else {}).get("key") == "sudden_flare")) or T((c.get("effect") if T(c.get("effect")) else {}).get("comboAtk")))))
static func classicChoose(g = null, side = null) -> Variant:
	var me = g.players[side]
	var en = g.players[foe(side)]
	var overlord = (g.get("aiDiff") == "overlord")
	var meHero = R(side)
	var enHero = R(foe(side))
	var val = AI.get("value")
	var hasMin = (func(uid = null): return findMinion(g, uid))
	var canLoc = (func(m = null): return ((m.get("hp") > 0) if ((T(m.get("isLocation")) and _gt(m.get("durability"), 0)) and (m.get("cooldown") == 0)) else ((m.get("cooldown") == 0) if (T(m.get("isLocation")) and _gt(m.get("durability"), 0)) else (_gt(m.get("durability"), 0) if T(m.get("isLocation")) else m.get("isLocation")))))
	var _f193 = func(amount_2 = null, canFace = null, magic = null):
		if magic == null: magic = true
		var best = {"ref": null, "bonus": 0}
		for m_2 in _it(en.get("board")):
			if ((((m_2.get("hp") <= 0) or T(m_2.get("stealth"))) or T(m_2.get("isLocation"))) or (T(magic) and T(m_2.get("elusive")))):
				continue
			var b = ((0.9 if _le(amount_2, 2) else 0.1) if (T(magic) and T(m_2.get("deflect"))) else ((val.call(m_2) * 0.4) if T(m_2.get("shield")) else ((val.call(m_2) + (3 if T(m_2.get("taunt")) else 0)) if _ge(amount_2, m_2.get("hp")) else (amount_2 * 0.6))))
			if _gt(b, best.get("bonus")):
				best = {"ref": MR(m_2), "bonus": b}
		if T(canFace):
			var fb = (amount_2 * (1.4 if (en.get("hp") <= 12) else 0.85))
			if ((not T(best.get("ref"))) or _lt(best.get("bonus"), fb)):
				best = {"ref": enHero, "bonus": fb}
		return best
	var damageTarget = _f193
	var _f194 = func(amount_3 = null):
		var v = 0
		for m_3 in _it(en.get("board")):
			if (T(m_3.get("isLocation")) or (m_3.get("hp") <= 0)):
				continue
			if T(m_3.get("shield")):
				v += 1
			else:
				if _ge(amount_3, m_3.get("hp")):
					v += (val.call(m_3) + 1)
				else:
					v += (amount_3 * 0.6)
		return v
	var aoeValue = _f194
	var _f195 = func():
		var mine = me.get("board").filter((func(m_4 = null): return ((not T(m_4.get("isLocation"))) and (m_4.get("hp") > 0))))
		if (not T(mine.size())):
			return null
		_sort(mine, (func(a = null, b_2 = null): return (((5 if T(minionCanAttack(g, b_2)) else 0) + val.call(b_2)) - ((5 if T(minionCanAttack(g, a)) else 0) + val.call(a)))))
		return MR(_at(mine, 0))
	var buffTarget = _f195
	var _f196 = func(amount_4 = null):
		var best_2 = null
		var miss = (me.get("maxHp") - me.get("hp"))
		if (_ge(miss, (amount_4 - 1)) or ((me.get("hp") <= 14) and _ge(miss, 2))):
			best_2 = {"ref": meHero, "gain": min(amount_4, miss)}
		for m_5 in _it(me.get("board")):
			var mm = (m_5.get("maxHp") - m_5.get("hp"))
			if (((not T(m_5.get("isLocation"))) and (m_5.get("hp") > 0)) and _ge(mm, 2)):
				var gn = (min(amount_4, mm) + 1)
				if ((not T(best_2)) or _gt(gn, best_2.get("gain"))):
					best_2 = {"ref": MR(m_5), "gain": gn}
		return best_2
	var healTarget = _f196
	var i = _findIndexi(me.get("hand"), (func(c = null, hi = null): return ((g.cards.get(c.get("id")).get("type") == "hero") and T(canPlay(g, side, hi)))))
	if _ge(i, 0):
		return {"type": "play", "i": i, "target": null}
	if (not T(me.get("quest"))):
		var i_2 = _findIndex(me.get("hand"), (func(c_2 = null): return ((g.cards.get(c_2.get("id")).get("type") == "quest") and _le(g.cards.get(c_2.get("id")).get("cost"), me.get("mana")))))
		if _ge(i_2, 0):
			return {"type": "play", "i": i_2, "target": null}
	for m_6 in _it(me.get("board")):
		if (not T(canLoc.call(m_6))):
			continue
		var d = g.cards.get(m_6.get("id"))
		if (not T(d.get("locTarget"))):
			return {"type": "location", "uid": m_6.get("uid"), "target": null}
		var vt = validTargets(g, side, d.get("locTarget"))
		if (not T(vt.size())):
			continue
		if (d.get("locTarget") == "enemyMinion"):
			var t = damageTarget.call(2, false, false)
			if T(t.get("ref")):
				return {"type": "location", "uid": m_6.get("uid"), "target": t.get("ref")}
		else:
			if (d.get("locTarget") == "friendlyMinion"):
				var t_2 = buffTarget.call()
				if T(t_2):
					return {"type": "location", "uid": m_6.get("uid"), "target": t_2}
			else:
				if (d.get("locTarget") == "friendly"):
					var t_3 = healTarget.call(3)
					return {"type": "location", "uid": m_6.get("uid"), "target": (t_3.get("ref") if T(t_3) else _at(vt, 0))}
		return {"type": "location", "uid": m_6.get("uid"), "target": _at(vt, 0)}
	var best_3 = [null]
	var other = (func(i_3 = null): return _somei(me.get("hand"), (func(h = null, j = null): return ((((not _eq(j, i_3)) and T(canPlay(g, side, j))) and (not T(isCombo(g.cards.get(h.get("id")))))) and ((effectiveCost(g, side, h) + effectiveCost(g, side, _at(me.get("hand"), i_3))) <= me.get("mana"))))))
	var _f197 = func(score = null, act = null):
		if ((((act.get("type") == "play") and (not T(me.get("played")))) and T(isCombo(g.cards.get(_at(me.get("hand"), act.get("i")).get("id"))))) and T(other.call(act.get("i")))):
			score = min(score, 3)
		if (_gt(score, 0) and ((not T(best_3[0])) or _gt(score, best_3[0].get("score")))):
			best_3[0] = {"score": score, "act": act}
	var consider = _f197
	var i_4 = -1
	for c_3 in me.get("hand"):
		i_4 += 1
		var d_2 = g.cards.get(c_3.get("id"))
		if ((d_2.get("type") == "quest") or (not T(canPlay(g, side, i_4)))):
			continue
		var A = (func(t_4 = null): return {"type": "play", "i": i_4, "target": t_4})
		if T(d_2.get("isSecret")):
			consider.call((17 + (d_2.get("cost") * 3)), A.call(null))
		else:
			if (d_2.get("type") == "location"):
				consider.call(21, A.call(null))
			else:
				if (d_2.get("type") == "weapon"):
					if ((not T(me.get("weapon"))) or _gt((d_2.get("atk") if T(d_2.get("atk")) else 1), me.get("weapon").get("atk"))):
						consider.call(((16 + ((d_2.get("atk") if T(d_2.get("atk")) else 1) * 3)) + ((d_2.get("durability") if T(d_2.get("durability")) else 2) * 1.5)), A.call(null))
				else:
					if (d_2.get("type") == "minion"):
						var score_2 = ((12 + (d_2.get("cost") * 9)) + ((d_2.get("atk") + d_2.get("hp")) * 0.5))
						var target = null
						var bc = d_2.get("battlecry")
						if (T(bc) and T(bc.get("target"))):
							if (bc.get("kind") == "damage"):
								var t_5 = damageTarget.call((bc.get("amount") + (bc.get("bleed") if T(bc.get("bleed")) else 0)), true, false)
								target = t_5.get("ref")
								score_2 += t_5.get("bonus")
							else:
								if (bc.get("kind") == "deathDuel"):
									var top = null
									for r in _it(validTargets(g, side, bc.get("target"))):
										var v_2 = duelGain(d_2, hasMin.call(r.get("uid")).get("m"))
										if ((not T(top)) or _gt(v_2, top.get("v"))):
											top = {"v": v_2, "r": r}
									if T(top):
										target = top.get("r")
										score_2 += (top.get("v") * 1.5)
								else:
									if (bc.get("kind") == "buff"):
										target = buffTarget.call()
										if T(target):
											score_2 += 4
						var spec = targetSpec(d_2, g, side)
						if ((((target == null) and _eq(spec, "enemyMinion")) and T(bc)) and (bc.get("kind") == "clock")):
							var t_6 = damageTarget.call((3 if (bc.get("key") == "duelist") else 2), false, false)
							target = t_6.get("ref")
							if T(target):
								score_2 += t_6.get("bonus")
						if ((((target == null) and T(bc)) and (bc.get("kind") == "kiln")) and T(spec)):
							var vt_2 = validTargets(g, side, spec)
							var t_7 = damageTarget.call(3, false, false)
							target = (t_7.get("ref") if vt_2.any((func(r_2 = null): return T(sameRef(r_2, t_7.get("ref"))))) else (_at(vt_2, 0) if T(_at(vt_2, 0)) else null))
							if T(target):
								score_2 += 4
						if (((target == null) and T(spec)) and T(validTargets(g, side, spec).size())):
							var a_2 = simulatedChoice(g, side, i_4)
							if (not T(a_2)):
								continue
							target = a_2.get("target")
							score_2 += min(8, a_2.get("gain"))
						consider.call(score_2, A.call(target))
					else:
						var e = d_2.get("effect")
						if (not T(e)):
							continue
						var k = e.get("kind")
						if (_eq(k, "kiln") or _eq(k, "music")):
							var a_3 = simulatedChoice(g, side, i_4)
							if T(a_3):
								consider.call((12 + (a_3.get("gain") * 2)), A.call(a_3.get("target")))
							continue
						if _eq(k, "clock"):
							var a_4 = clockSpellChoice(g, side, d_2, e, {"damageTarget": damageTarget, "aoeValue": aoeValue, "buffTarget": buffTarget, "val": val})
							if T(a_4):
								consider.call(a_4.get("score"), A.call(a_4.get("target")))
							continue
						if ((_eq(k, "gainCrowns") or _eq(k, "gainCoins")) or _eq(k, "gainManaAndCrowns")):
							consider.call(18, A.call(null))
						else:
							if _has(["damage", "spendCrownsDmg", "spendCoinsDmg", "damageAndMulti", "allInPunch", "acidVolley"], k):
								var amt = (((e.get("base") if T(e.get("base")) else 4) + min(6, (me.get("mana") - effectiveCost(g, side, c_3)))) if _eq(k, "allInPunch") else (6 if _eq(k, "acidVolley") else ((e.get("amount") if T(e.get("amount")) else e.get("base")) if (T(e.get("amount")) or T(e.get("base"))) else 2)))
								var t_8 = damageTarget.call(amt, ((d_2.get("target") == "any") or (d_2.get("target") == "enemy")))
								if (T(t_8.get("ref")) and _ge(t_8.get("bonus"), 2)):
									consider.call((10 + (t_8.get("bonus") * 2)), A.call(t_8.get("ref")))
							else:
								if ((_eq(k, "aoe") or _eq(k, "spendCoinsAoE")) or _eq(k, "sinkMire")):
									var v_3 = ((en.get("board").filter((func(m_7 = null): return (not T(m_7.get("isLocation"))))).size() * 3) if _eq(k, "sinkMire") else aoeValue.call(((e.get("amount") if T(e.get("amount")) else e.get("base")) if (T(e.get("amount")) or T(e.get("base"))) else 2)))
									if _ge(v_3, 4):
										consider.call((12 + (v_3 * 3)), A.call(null))
								else:
									if ((_eq(k, "randomMulti") or _eq(k, "spendCoinsMulti")) or _eq(k, "fourVortex")):
										consider.call((12 + (en.get("board").size() * 3)), A.call(null))
									else:
										if _eq(k, "heal"):
											var t_9 = healTarget.call(e.get("amount"))
											if T(t_9):
												consider.call((7 + t_9.get("gain")), A.call(t_9.get("ref")))
										else:
											if ((_eq(k, "buff") or _eq(k, "spendCrownsBuff")) or _eq(k, "copyFriendly")):
												var t_10 = buffTarget.call()
												if T(t_10):
													consider.call((14 + (d_2.get("cost") * 4)), A.call(t_10))
											else:
												if _eq(k, "buffHand"):
													var n = _filteri(me.get("hand"), (func(hc = null, hi_2 = null): return ((((not _eq(hi_2, i_4)) and T(g.cards.get(hc.get("id")))) and _eq(g.cards.get(hc.get("id")).get("type"), (e.get("type") if T(e.get("type")) else "minion"))) and ((not T(e.get("tribe"))) or _eq(g.cards.get(hc.get("id")).get("tribe"), e.get("tribe")))))).size()
													if T(n):
														consider.call((8 + ((min(n, (e.get("n") if T(e.get("n")) else n)) * ((e.get("atk") if T(e.get("atk")) else 0) + (e.get("hp") if T(e.get("hp")) else 0))) * 3)), A.call(null))
												else:
													if _eq(k, "quickMinds"):
														var sp = _filteri(me.get("hand"), (func(hc_2 = null, hi_3 = null): return (((not _eq(hi_3, i_4)) and T(g.cards.get(hc_2.get("id")))) and (g.cards.get(hc_2.get("id")).get("type") == "spell")))).size()
														if (_ge(sp, 1) or T(me.get("powerUsed"))):
															consider.call((20 + (sp * 5)), A.call(null))
													else:
														if _eq(k, "disarmTrick"):
															if T(en.get("weapon")):
																consider.call(28, A.call(null))
															else:
																if (en.get("board").size() > 0):
																	consider.call(15, A.call(null))
														else:
															if _eq(k, "judged"):
																var t_11 = damageTarget.call(4, false)
																if T(t_11.get("ref")):
																	consider.call(14, A.call(t_11.get("ref")))
															else:
																if _eq(k, "silence"):
																	var vt_3 = validTargets(g, side, "enemyMinion", true).map((func(r_3 = null): return hasMin.call(r_3.get("uid")).get("m"))).filter((func(m_8 = null): return ((((((((((T(m_8.get("taunt")) or T(m_8.get("shield"))) or T(m_8.get("poison"))) or T(m_8.get("windfury"))) or T(m_8.get("spellDmg"))) or T(m_8.get("spellGrow"))) or T(m_8.get("thorns"))) or T(m_8.get("block"))) or T(m_8.get("dodge"))) or T(m_8.get("parry"))) or T(m_8.get("deflect")))))
																	if T(vt_3.size()):
																		_sort(vt_3, (func(a_5 = null, b_3 = null): return (((((b_3.get("atk") + b_3.get("hp")) + (4 if T(b_3.get("taunt")) else 0)) + (4 if T(b_3.get("windfury")) else 0)) + (4 if T(b_3.get("poison")) else 0)) - ((((a_5.get("atk") + a_5.get("hp")) + (4 if T(a_5.get("taunt")) else 0)) + (4 if T(a_5.get("windfury")) else 0)) + (4 if T(a_5.get("poison")) else 0)))))
																		consider.call((24 if T(overlord) else 15), A.call(MR(_at(vt_3, 0))))
																else:
																	if _has(["resurrect", "summon", "gainArmor", "steal", "addRandomClassSpell", "castRandomSpell", "buffAll", "reclaimGround", "looseString", "shelter", "noviceMiracle", "driftSpirit", "emptyRobe", "spendCoinsBuff"], k):
																		consider.call((14 + (d_2.get("cost") * 4)), A.call(null))
																	else:
																		if _eq(k, "draw"):
																			if (me.get("hand").size() <= 5):
																				consider.call((8 + (10 if (me.get("hand").size() <= 2) else 0)), A.call(null))
	if T(best_3[0]):
		return best_3[0].get("act")
	if T(canHeroAttack(g, side)):
		var w = me.get("weapon")
		var targets = attackTargets(g, side)
		var best_4 = null
		for r_4 in _it(targets):
			var s = null
			if (r_4.get("kind") == "hero"):
				s = (w.get("atk") * (40 if _le(en.get("hp"), w.get("atk")) else 1.3))
			else:
				var m_9 = hasMin.call(r_4.get("uid")).get("m")
				var kill = ((not T(guarded(m_9))) and _ge(w.get("atk"), (m_9.get("hp") + blockOf(g, m_9))))
				s = (((val.call(m_9) + 2) if T(kill) else (w.get("atk") * 0.6)) - ((w.get("atk") if T(m_9.get("parry")) else m_9.get("atk")) * (1.5 if (me.get("hp") <= 12) else 0.7)))
			if ((not T(best_4)) or _gt(s, best_4.get("s"))):
				best_4 = {"s": s, "target": r_4}
		if (T(best_4) and _gt(best_4.get("s"), 0.5)):
			return {"type": "heroAttack", "target": best_4.get("target")}
	var attackers = me.get("board").filter((func(m_10 = null): return T(minionCanAttack(g, m_10))))
	if T(attackers.size()):
		var total = attackers.reduce((func(sum = null, a_6 = null): return (sum + (a_6.get("atk") * a_6.get("attacks")))), 0)
		if _ge(total, (en.get("hp") + (en.get("armor") if T(en.get("armor")) else 0))):
			var a_7 = _find(attackers, (func(x = null): return minionTargets(g, x).any((func(r_5 = null): return (r_5.get("kind") == "hero")))))
			if T(a_7):
				return {"type": "attack", "uid": a_7.get("uid"), "target": enHero}
		var faceW = ((1.85 if (en.get("hp") <= 16) else 1.15) if T(overlord) else (1.6 if (en.get("hp") <= 12) else 1))
		var best_5 = null
		for a_8 in _it(attackers):
			for r_6 in _it(minionTargets(g, a_8)):
				var s_2 = null
				if (r_6.get("kind") == "hero"):
					s_2 = (a_8.get("atk") * faceW)
				else:
					var m_11 = hasMin.call(r_6.get("uid")).get("m")
					var kill_2 = (_orL(_ge(a_8.get("atk"), (m_11.get("hp") + blockOf(g, m_11))), func(): return a_8.get("poison")) if (not T(guarded(m_11))) else false)
					var survive = (((not T(m_11.get("thorns"))) if T(a_8.get("shield")) else a_8.get("shield")) if (T(a_8.get("shield")) and (not T(m_11.get("thorns")))) else ((((a_8.get("atk") if T(m_11.get("parry")) else m_11.get("atk")) + (m_11.get("thorns") if T(m_11.get("thorns")) else 0)) < a_8.get("hp")) and (not T(m_11.get("poison")))))
					if (T(kill_2) and T(survive)):
						s_2 = (6 + (val.call(m_11) * 2))
					else:
						if T(kill_2):
							s_2 = ((((val.call(m_11) - val.call(a_8)) * 2) + (4 if T(m_11.get("taunt")) else 0)) + 1)
						else:
							s_2 = ((a_8.get("atk") * 0.8) if T(survive) else (-4))
					if T(m_11.get("taunt")):
						s_2 += 2
				if ((not T(best_5)) or _gt(s_2, best_5.get("s"))):
					best_5 = {"s": s_2, "a": a_8, "r": r_6}
		if (T(best_5) and _ge(best_5.get("s"), (-2))):
			return {"type": "attack", "uid": best_5.get("a").get("uid"), "target": best_5.get("r")}
	if T(powerUsable(g, side)):
		var pw = heroPower(g, side)
		var k_2 = pw.get("effect").get("kind")
		if (not T(pw.get("target"))):
			return {"type": "power", "target": null}
		if _eq(k_2, "buff"):
			var t_12 = buffTarget.call()
			return ({"type": "power", "target": t_12} if T(t_12) else null)
		if _eq(k_2, "heal"):
			var t_13 = healTarget.call(pw.get("effect").get("amount"))
			return ({"type": "power", "target": t_13.get("ref")} if T(t_13) else null)
		var t_14 = damageTarget.call((pw.get("effect").get("amount") if T(pw.get("effect").get("amount")) else 1), true)
		return {"type": "power", "target": (t_14.get("ref") if T(t_14.get("ref")) else enHero)}
	return null
static func clockSpellChoice(g = null, side = null, d = null, e = null, h = null) -> Variant:
	var me = g.players[side]
	var en = g.players[foe(side)]
	var up = memoryActive(g, side, d)
	var spec = targetSpec(d, g, side)
	var vt = (validTargets(g, side, spec, true) if T(spec) else [])
	var enemyMins = vt.filter((func(r = null): return ((r.get("kind") == "minion") and (not _eq(r.get("side"), side))))).map((func(r_2 = null): return findMinion(g, r_2.get("uid")).get("m")))
	var best = (func(arr = null, f = null): return arr.reduce((func(b = null, x = null): return (x if ((not T(b)) or _gt(f.call(x), f.call(b))) else b)), null))
	match e.get("key"):
		"old_brass":
			var t = h.get("buffTarget").call()
			return ({"score": (10 + (4 if T(up) else 0)), "target": t} if T(t) else null)
		"rewound":
			if _ge(me.get("memory"), 4):
				return null
			var mine = vt.map((func(r_3 = null): return findMinion(g, r_3.get("uid")).get("m")))
			var t_2 = best.call(mine, (func(m = null): return ((6 if T(m.get("dr")) else 0) - h.get("val").call(m))))
			return ({"score": 12, "target": MR(t_2)} if (T(t_2) and (T(t_2.get("dr")) or _le(h.get("val").call(t_2), 4))) else null)
		"smoke":
			var t_3 = best.call(enemyMins, (func(m_2 = null): return (m_2.get("atk") + (2 if T(up) else 0))))
			return ({"score": (10 + t_3.get("atk")), "target": MR(t_3)} if (T(t_3) and _ge(t_3.get("atk"), 3)) else null)
		"clock_hand":
			var t_4 = best.call(enemyMins, h.get("val"))
			return ({"score": (10 + h.get("val").call(t_4)), "target": MR(t_4)} if ((T(t_4) and _ge(h.get("val").call(t_4), 5)) and (me.get("hp") > 8)) else null)
		"shattered_dial":
			var v = h.get("aoeValue").call((5 if T(up) else 3))
			return ({"score": (12 + (v * 3)), "target": null} if _ge(v, 4) else null)
		"forgetting":
			var n = en.get("board").filter((func(m_3 = null): return ((not T(m_3.get("isLocation"))) and (m_3.get("hp") > 0)))).size()
			return ({"score": (12 + (n * 3)), "target": null} if (_ge(n, 2) or (T(up) and _ge(n, 1))) else null)
		"almanac":
			return {"score": 6, "target": null}
		"bargain":
			return ({"score": 10, "target": null} if (me.get("hand").size() <= 6) else null)
		"heartbeat":
			var miss = (me.get("maxHp") - me.get("hp"))
			if (_lt(miss, 4) and (not T(up))):
				return null
			return {"score": ((7 + min(5, miss)) + (4 if T(up) else 0)), "target": (h.get("buffTarget").call() if T(up) else null)}
		"forking_paths":
			return ({"score": 9, "target": null} if (me.get("hand").size() <= 8) else null)
		"restored":
			return ({"score": (14 + (me.get("deadFriendlyHistory").size() * 4)), "target": null} if (T(me.get("deadFriendlyHistory").size()) and _lt(me.get("board").size(), MAX_BOARD)) else null)
		"long_plan":
			return ({"score": 14, "target": null} if (me.get("hand").size() <= 6) else null)
		"thirteenth":
			return {"score": 30, "target": null}
		"turn_back":
			var gain = (min(me.get("maxHp"), me.get("healthAtStartOfLastTurn")) - me.get("hp"))
			return ({"score": (10 + gain), "target": null} if _ge(gain, 4) else null)
		_:
			return null
	return null
static func simulatedChoice(g = null, side = null, i = null) -> Variant:
	var spec = needsTarget(g, side, i)
	var base = clockEval(previewCopy(g, side, 5), side)
	var best = null
	for target in _it((_slice(validTargets(g, side, spec, true), 0, 10) if T(spec) else [null])):
		var v = clockSimulate(g, side, {"type": "play", "i": i, "target": target}, 101, 1)
		if (((v != null) and _gt(v, (base + 0.5))) and ((not T(best)) or _gt((v - base), best.get("gain")))):
			best = {"target": target, "gain": (v - base)}
	return best
static func aiStep(g = null, side = null) -> Variant:
	var move = aiPlan(g, side)
	return (move.call() if T(move) else false)
static func aiPlan(g = null, side = null) -> Variant:
	if (T(g.get("over")) or (not _eq(g.get("active"), side))):
		return null
	if T(g.get("pending")):
		var _f198 = func():
			resolvePending(g, aiPendingChoice(g))
			return (false if T(g.get("pending")) else aiStep(g, side))
		return (null if (not _eq(g.get("pending").get("side"), side)) else _f198)
	if g.players[side].get("board").any((func(m = null): return T(titanReady(g, m)))):
		var _f199 = func():
			if T(titanStep(g, side)):
				return true
			var move = decide(g, side)
			return (move.call() if T(move) else false)
		return _f199
	return decide(g, side)
static func decide(g = null, side = null) -> Variant:
	if ((((_eq(side, 0) or (g.get("aiDiff") == "overlord")) or T(isClockwright(g, side))) or T(isKiln(g, side))) or T(isConductor(g, side))):
		var act = _orL(finishMove(g, side), func(): return lookaheadChoose(g, side))
		return moveFor(g, side, act)
	var act_2 = null
	act_2 = _orL(finishMove(g, side), func(): return classicChoose(g, side))
	if (T(act_2) and T(isBlow(act_2))):
		act_2 = lookaheadChoose(g, side, isBlow)
	return moveFor(g, side, act_2)
static func moveFor(g = null, side = null, act = null) -> Variant:
	var i = forgeIndex(g, side, act)
	return ((func(): return forge(g, side, i)) if _ge(i, 0) else ((func(): return doAiAction(g, side, act)) if T(act) else null))
static func worked(g = null, side = null, i = null) -> Variant:
	var c = _at(g.players[side].get("hand"), i)
	return (FORGE_COST if T(canForge(g, side, i)) else (1 if (T(canRefine(g, side, i)) and (not T(refineProfile(g, side, c, false).get("isRisky")))) else 0))
static func forgeIndex(g = null, side = null, act = null) -> Variant:
	var p = g.players[side]
	if ((p.get("mana") < 1) or T(g.get("pending"))):
		return (-1)
	if T(act):
		var c = (_at(p.get("hand"), act.get("i")) if (act.get("type") == "play") else null)
		var n = (worked(g, side, act.get("i")) if T(c) else 0)
		if (not T(n)):
			return (-1)
		var left = (p.get("mana") - effectiveCost(g, side, c))
		return (act.get("i") if (_ge(left, n) and (not _somei(p.get("hand"), (func(o = null, j = null): return (((not _eq(j, act.get("i"))) and _le(effectiveCost(g, side, o), left)) and T(canPlay(g, side, j))))))) else (-1))
	var uses = (func(c_2 = null): return (((9 if T(canForge(g, side, _index(p.get("hand"), c_2))) else 0) + (g.cards.get(c_2.get("id")).get("durability") if T(g.cards.get(c_2.get("id")).get("durability")) else 2)) + (c_2.get("bonusDur") if T(c_2.get("bonusDur")) else 0)))
	var best = (-1)
	var i = -1
	for c_3 in p.get("hand"):
		i += 1
		if (T(worked(g, side, i)) and (_lt(best, 0) or _gt(uses.call(c_3), uses.call(_at(p.get("hand"), best))))):
			best = i
	return best
static func forge(g = null, side = null, i = null) -> Variant:
	if T(canForge(g, side, i)):
		return forgeCard(g, side, i)
	var c = _at(g.players[side].get("hand"), i)
	var r = doRefine(g, side, i, false)
	if (not T(r)):
		return false
	emit(g, "refine", _merge([{"side": side, "lv": c.get("refine")}, ({} if (_eq(side, 1) and (not T(g.get("human1")))) else {"id": c.get("id")})]))
	return true
static func doAiAction(g = null, side = null, act = null) -> Variant:
	if (act.get("type") == "play"):
		return (not (not T(playCard(g, side, act.get("i"), act.get("target")))))
	if (act.get("type") == "attack"):
		return (not (not T(attack(g, side, {"side": side, "kind": "minion", "uid": act.get("uid")}, act.get("target")))))
	if (act.get("type") == "heroAttack"):
		return (not (not T(attack(g, side, R(side), act.get("target")))))
	if (act.get("type") == "location"):
		return (not (not T(activateLocation(g, side, act.get("uid"), act.get("target")))))
	if (act.get("type") == "power"):
		return (not (not T(usePower(g, side, act.get("target")))))
	return false
static func bestDamageTarget(g = null, side = null, pool = null) -> Variant:
	var best = null
	var bs = (-1)
	for r in _it(pool):
		var s = null
		if (r.get("kind") == "hero"):
			s = (6 if (g.players[r.get("side")].get("hp") <= 12) else 2.5)
		else:
			var m = findMinion(g, r.get("uid")).get("m")
			s = (5 if T(m.get("taunt")) else (AI.get("value").call(m) * 0.6))
		if _gt(s, bs):
			bs = s
			best = r
	return best
static var CLOCK_W
static func clockMinionValue(m = null, own = null) -> Variant:
	if T(m.get("isLocation")):
		return ((m.get("durability") * 2) if (T(own) and _gt(m.get("durability"), 0)) else 0)
	if (m.get("hp") <= 0):
		return 0
	var v = (((((((((((((((((m.get("atk") * (1.2 if T(own) else 1.2)) + (m.get("hp") * (1 if T(own) else 1))) + (1.5 if T(m.get("taunt")) else 0)) + (((m.get("atk") * 0.6) + 1) if T(m.get("shield")) else 0)) + ((m.get("atk") * 0.5) if T(m.get("windfury")) else 0)) + (2 if T(m.get("poison")) else 0)) + ((m.get("atk") * 0.4) if T(m.get("lifesteal")) else 0)) + ((m.get("spellDmg") if T(m.get("spellDmg")) else 0) * 1.5)) + (1.2 if T(m.get("dr")) else 0)) + ((1 + (m.get("atk") * 0.5)) if T(m.get("reborn")) else 0)) + (1 if T(m.get("elusive")) else 0)) + ((m.get("block") if T(m.get("block")) else 0) * 1.5)) + (m.get("thorns") if T(m.get("thorns")) else 0)) + (2 if T(m.get("dodge")) else 0)) + (3.5 if T(m.get("parry")) else 0)) + (1.5 if T(m.get("deflect")) else 0)) - bleedLoss(m))
	if (T(m.get("titan")) and (m.get("titanUsed") != 7)):
		v += [0, 1, 2].reduce((func(s = null, k = null): return (s + (0 if T((m.get("titanUsed") & (1 << k))) else (7 if _eq(k, 2) else 2.5)))), 0)
	if T(m.get("frozen")):
		v *= (0.85 if T(own) else 0.7)
	if T(m.get("judged")):
		v -= (1.5 if T(own) else 2.5)
	return v
static func enemyReply(me = null, en = null) -> Variant:
	var mine = me.get("board").filter((func(m = null): return (((not T(m.get("isLocation"))) and (m.get("hp") > 0)) and (not T(m.get("stealth"))))))
	var wall_2 = mine.filter((func(m_2 = null): return T(m_2.get("taunt"))))
	var prey = (wall_2 if T(wall_2.size()) else mine)
	var sum = 0
	for e in _it(en.get("board")):
		if (((T(e.get("isLocation")) or (e.get("hp") <= 0)) or _le(e.get("atk"), 0)) or T(e.get("frozen"))):
			continue
		var best = (0 if T(wall_2.size()) else ((e.get("atk") * 0.9) * (2 if T(e.get("windfury")) else 1)))
		for m_3 in _it(prey):
			var falls = ((e.get("poison") if T(e.get("poison")) else _ge(e.get("atk"), (m_3.get("hp") + (m_3.get("block") if T(m_3.get("block")) else 0)))) if (((not T(m_3.get("shield"))) and (not T(m_3.get("dodge")))) and (not T(m_3.get("parry")))) else false)
			var dies = ((m_3.get("poison") if T(m_3.get("poison")) else _ge(m_3.get("atk"), e.get("hp"))) if (not T(e.get("shield"))) else false)
			var v = (((clockMinionValue(m_3, true) - (1.5 if (T(m_3.get("reborn")) or T(m_3.get("dr"))) else 0)) if T(falls) else (1.5 if T(m_3.get("shield")) else (e.get("atk") * 0.5))) - ((clockMinionValue(e, false) * 0.9) if T(dies) else 0))
			if _gt(v, best):
				best = v
		sum += best
	return sum
static func clockEval(c = null, side = null) -> Variant:
	if T(c.get("over")):
		return (1000000 if _eq(c.get("winner"), side) else ((-500000) if _eq(c.get("winner"), (-1)) else (-1000000)))
	var me = c.players[side]
	var en = c.players[foe(side)]
	var W = CLOCK_W
	var eh = (me.get("hp") + me.get("armor"))
	var oh = (en.get("hp") + en.get("armor"))
	var myHp = ((min(eh, 12) * W.get("myHpLow")) + (max(0, (eh - 12)) * W.get("myHp")))
	var enHp = ((-(oh * W.get("enHp"))) - (((10 - oh) * 0.6) if _le(oh, 10) else 0))
	var myBoard = me.get("board").reduce((func(s = null, m = null): return (s + clockMinionValue(m, true))), 0)
	var enBoard = en.get("board").reduce((func(s_2 = null, m_2 = null): return (s_2 + clockMinionValue(m_2, false))), 0)
	var enAtk = (en.get("board").reduce((func(s_3 = null, m_3 = null): return (s_3 + (0 if (T(m_3.get("isLocation")) or (m_3.get("hp") <= 0)) else (m_3.get("atk") * (2 if T(m_3.get("windfury")) else 1))))), 0) + (en.get("weapon").get("atk") if T(en.get("weapon")) else 0))
	var myTaunt = me.get("board").any((func(m_4 = null): return ((T(m_4.get("taunt")) and (m_4.get("hp") > 0)) and (not T(m_4.get("isLocation"))))))
	var danger = ((-60) if ((not T(myTaunt)) and _ge(enAtk, eh)) else ((-15) if _ge(enAtk, eh) else 0))
	return (((((((((((((((myHp + enHp) - ((W.get("reply") * enemyReply(me, en)) if T(W.get("reply")) else 0)) + (W.get("board") * (myBoard - enBoard))) + (W.get("hand") * min(me.get("hand").size(), 9))) - (W.get("enHand") * en.get("hand").size())) + (W.get("memory") * me.get("memory"))) + (W.get("spent") * min(me.get("totalMemorySpent"), 12))) + (((((W.get("weapon") * me.get("weapon").get("atk")) * me.get("weapon").get("durability")) + (2 if T((c.get("cards").get(me.get("weapon").get("id")) if T(c.get("cards").get(me.get("weapon").get("id"))) else {}).get("lifesteal")) else 0)) + (int(_has(((c.get("cards").get(me.get("weapon").get("id")) if T(c.get("cards").get(me.get("weapon").get("id"))) else {}).get("text") if T((c.get("cards").get(me.get("weapon").get("id")) if T(c.get("cards").get(me.get("weapon").get("id"))) else {}).get("text")) else ""), "After your Hero attacks")) * 2)) if T(me.get("weapon")) else 0)) + danger) - (1.6 * (me.get("overload") if T(me.get("overload")) else 0))) + (1.6 * (en.get("overload") if T(en.get("overload")) else 0))) + clockClassResources(c, me)) + kilnResources(me, en)) + musicResources(c, me, side)) + me.get("hand").reduce((func(s_4 = null, h = null): return ((s_4 + ((h.get("atkBuff") if T(h.get("atkBuff")) else 0) * 0.7)) + ((h.get("hpBuff") if T(h.get("hpBuff")) else 0) * 0.6))), 0))
static func purse(n = null) -> Variant:
	return ((min((n if T(n) else 0), 6) * 1.25) + (max(0, ((n if T(n) else 0) - 6)) * 0.2))
static func clockClassResources(c = null, me = null) -> Variant:
	var v = (((me.get("secrets") if T(me.get("secrets")) else []).reduce((func(n = null, x = null): return ((n + 5.2) + (1.8 * max(0, (c.get("cards").get(x.get("id")).get("cost") - 2))))), 0) + purse(me.get("crowns"))) + purse(me.get("coins")))
	if T(me.get("quest")):
		var q = c.get("quests").get(me.get("quest").get("id"))
		v += (4 + ((float((3 * me.get("quest").get("progress"))) / q.get("goal")) if (T(q) and T(q.get("goal"))) else 0))
	var tier = ((c.get("heroes").get(me.get("heroId")) if T(c.get("heroes").get(me.get("heroId"))) else {}).get("tier") if T((c.get("heroes").get(me.get("heroId")) if T(c.get("heroes").get(me.get("heroId"))) else {}).get("tier")) else 1)
	if (not _eq(me.get("heroId"), me.get("baseHeroId"))):
		v += (28 if _eq(tier, 3) else 14)
	var top = _at(me.get("deck"), (me.get("deck").size() - 1))
	if (T(top) and _eq(top.get("uid"), me.get("knownTop"))):
		v += (1.4 - ((top.get("costMod") if T(top.get("costMod")) else 0) * 1.5))
	if (_lt(tier, 3) and me.get("hand").any((func(h = null): return ((c.get("cards").get(h.get("id")) if T(c.get("cards").get(h.get("id"))) else {}).get("type") == "hero")))):
		v += 7.5
	return v
static func kilnResources(me = null, en = null) -> Variant:
	var holds = (func(id = null): return (me.get("hand").any((func(c = null): return _eq(c.get("id"), id))) or me.get("deck").any((func(c_2 = null): return _eq(c_2.get("id"), id)))))
	var v = ((((me.get("lenses") * 1.1) + (me.get("spice") * 0.9)) + (3.5 if T(me.get("temperedGlass")) else 0)) - (3.5 if T(en.get("temperedGlass")) else 0))
	if T(holds.call("gls_white_light_prism")):
		v += (((1.5 if T(me.get("castCobalt")) else 0) + (1.5 if T(me.get("castRuby")) else 0)) + (1.5 if T(prismReady(me)) else 0))
	if T(holds.call("chf_flambe_for_everyone")):
		v += (((1.5 if T(me.get("castDice")) else 0) + (1.5 if T(me.get("castSlice")) else 0)) + (1.5 if T(flambeReady(me)) else 0))
	var _f200 = func(p = null, o = null):
		var d = p.get("domain")
		if (not T(d)):
			return 0
		var n = o.get("board").filter((func(m = null): return ((not T(m.get("isLocation"))) and (m.get("hp") > 0)))).size()
		return ((d.get("left") * ((2.4 + (min(3, n) * 0.6)) if (d.get("id") == "kaleido") else (banquetDamage(p, d.get("dmg")) * (1 + (0.6 * n))))) * min(1, (0.35 + (float(d.get("barrier")) / 9))))
	var world = _f200
	return (((((v + world.call(me, en)) - world.call(en, me)) - (1.6 if T(me.get("burnout")) else 0)) + (1.6 if T(en.get("burnout")) else 0)) + (0 if T(me.get("domainUsed")) else (me.get("domainCharge") * 0.35)))
static func musicResources(c = null, me = null, side = null) -> Variant:
	var s = me.get("echoes")
	var v = (s * 0.7)
	if (T(s) and me.get("hand").any((func(h = null): return (h.get("id") == "cnd_first_violin")))):
		v += (min(s, ECHO_VIOLIN) * 0.6)
	if (_eq(c.get("active"), side) and T(enemyDied(c, side))):
		if (((T(isConductor(c, side)) and (not T(me.get("powerUsed")))) and (me.get("mana") >= 2)) and (me.get("board").size() < 7)):
			v += 1.2
		if ((me.get("hand").any((func(h_2 = null): return (h_2.get("id") == "cnd_call_the_strings"))) and (me.get("mana") >= 2)) and (me.get("board").size() < 6)):
			v += 1.6
	if me.get("hand").any((func(h_3 = null): return (h_3.get("id") == "cnd_midnight_symphony"))):
		v += min(6, (_slice(_sort(_arr(me.get("graveyard")).map((func(id = null): return c.get("cards").get(id).get("cost"))), (func(a = null, b = null): return (b - a))), 0, 3).reduce((func(a_2 = null, b_2 = null): return (a_2 + b_2)), 0) * 0.25))
	return v
static func clockCandidates(g = null, side = null) -> Variant:
	var p = g.players[side]
	var acts = []
	var tgts = (func(spec = null): return validTargets(g, side, spec))
	var _f201 = func(a = null, b = null):
		if (not _eq(a.get("id"), b.get("id"))):
			return false
		for k in _it(a):
			if ((not _eq(k, "uid")) and (not _eq(_at(a, k), _at(b, k)))):
				return false
		for k_2 in _it(b):
			if (not a.has(k_2)):
				return false
		return true
	var same = _f201
	var _f202 = func(inst = null, i = null):
		if (not T(g.cards.get(inst.get("id")).get("outcast"))):
			var j = 0
			while _lt(j, i):
				if T(same.call(_at(p.get("hand"), j), inst)):
					return null
				j += 1
		if (not T(canPlay(g, side, i))):
			return null
		var spec_2 = needsTarget(g, side, i)
		if T(spec_2):
			for t in tgts.call(spec_2):
				acts.append({"type": "play", "i": i, "target": t})
		else:
			acts.append({"type": "play", "i": i, "target": null})
	_eachi(p.get("hand"), _f202)
	if T(powerUsable(g, side)):
		var pw = heroPower(g, side)
		if T(pw.get("target")):
			for t_2 in tgts.call(pw.get("target")):
				acts.append({"type": "power", "target": t_2})
		else:
			acts.append({"type": "power", "target": null})
	for m in _it(p.get("board")):
		if (not (((T(m.get("isLocation")) and _gt(m.get("durability"), 0)) and (m.get("cooldown") == 0)) and (m.get("hp") > 0))):
			continue
		var spec_3 = g.cards.get(m.get("id")).get("locTarget")
		if T(spec_3):
			for t_3 in tgts.call(spec_3):
				acts.append({"type": "location", "uid": m.get("uid"), "target": t_3})
		else:
			acts.append({"type": "location", "uid": m.get("uid"), "target": null})
	if T(canHeroAttack(g, side)):
		for t_4 in attackTargets(g, side):
			acts.append({"type": "heroAttack", "target": t_4})
	for m_2 in _it(p.get("board")):
		if T(minionCanAttack(g, m_2)):
			for t_5 in minionTargets(g, m_2):
				acts.append({"type": "attack", "uid": m_2.get("uid"), "target": t_5})
	return acts
static func clockApply(c = null, side = null, act = null) -> Variant:
	var ok = false
	if (act.get("type") == "play"):
		ok = playCard(c, side, act.get("i"), act.get("target"))
	else:
		if (act.get("type") == "power"):
			ok = usePower(c, side, act.get("target"))
		else:
			if (act.get("type") == "heroAttack"):
				ok = attack(c, side, R(side), act.get("target"))
			else:
				if (act.get("type") == "attack"):
					ok = attack(c, side, {"side": side, "kind": "minion", "uid": act.get("uid")}, act.get("target"))
				else:
					if (act.get("type") == "location"):
						ok = activateLocation(c, side, act.get("uid"), act.get("target"))
	while ((T(ok) and T(c.get("pending"))) and _eq(c.get("pending").get("side"), side)):
		resolvePending(c, aiPendingChoice(c))
	return ok
static var BLOWS
static func clockSimulate(g = null, side = null, act = null, seed_2 = null, depth = null, out = null) -> Variant:
	var c = previewCopy(g, side, seed_2)
	c["ai0"] = true
	var s0 = __rngState(c.get("rng"))
	var d0 = c.players[0].get("deck").size()
	var d1 = c.players[1].get("deck").size()
	if (not T(clockApply(c, side, act))):
		return null
	var v = clockEval(c, side)
	if (T(out) and (act.get("type") == "play")):
		var had = _mkset(g.players[side].get("board").map((func(m = null): return m.get("uid"))))
		out["blow"] = (0 if T(c.get("over")) else c.players[side].get("board").reduce((func(s = null, m_2 = null): return (s + ((m_2.get("atk") * (1.6 if T(m_2.get("windfury")) else 0.8)) if ((((not had.has(m_2.get("uid"))) and (not T(m_2.get("isLocation")))) and T(minionCanAttack(c, m_2))) and T(minionTargets(c, m_2).size())) else 0))), 0))
	if T(out):
		out["sure"] = (((_eq(__rngState(c.get("rng")), s0) and _eq(c.players[0].get("deck").size(), d0)) and _eq(c.players[1].get("deck").size(), d1)) and (not _gt(c.players[side].get("burntDiscount"), 0)))
	if (((_gt(depth, 1) or _gt(c.players[side].get("burntDiscount"), 0)) and (not T(c.get("over")))) and (((act.get("type") == "play") or (act.get("type") == "power")) or (T(1) and (act.get("type") == "attack")))):
		var blows = [0]
		for nx in _it(clockCandidates(c, side)):
			var hit = ((nx.get("type") == "attack") or (nx.get("type") == "heroAttack"))
			if T((_ge(_inc(blows, 0, 1, true), BLOWS) if T(hit) else ((nx.get("type") != "play") and (nx.get("type") != "power")))):
				continue
			var c2 = previewCopy(c, side, (seed_2 + 1))
			c2["ai0"] = true
			if (not T(clockApply(c2, side, nx))):
				continue
			v = max(v, (clockEval(c2, side) + (0 if T(hit) else 0.4)))
	return v
static func tooEarly(g = null, side = null, act = null) -> Variant:
	var p = g.players[side]
	var c = g.cards.get(_at(p.get("hand"), act.get("i")).get("id"))
	if (c.get("id") == "gls_white_light_prism"):
		return (0 if T(prismReady(p)) else 5)
	if (c.get("id") == "chf_flambe_for_everyone"):
		return (0 if T(flambeReady(p)) else 5)
	if (c.get("id") == "cnd_first_violin"):
		return (0 if _ge(p.get("echoes"), ECHO_VIOLIN) else 1.5)
	if (c.get("id") == "cnd_call_the_strings"):
		return (0 if T(enemyDied(g, side)) else 1.2)
	if _gt(c.get("memory"), 0):
		return (0 if T(memoryActive(g, side, c)) else (0.6 + (0.7 * c.get("memory"))))
	if T(isCombo(c)):
		return (0 if ((p.get("played") > 0) or (((c.get("effect") if T(c.get("effect")) else {}).get("key") == "sudden_flare") and _eq(p.get("attackTurn"), g.get("turn")))) else 1.6)
	return 0
static func isBlow(a = null) -> Variant:
	return ((a.get("type") == "attack") or (a.get("type") == "heroAttack"))
static func lookaheadChoose(g = null, side = null, only = null) -> Variant:
	if only == null: only = null
	var acts = (clockCandidates(g, side).filter(only) if T(only) else clockCandidates(g, side))
	if (not T(acts.size())):
		return null
	var base = clockEval(previewCopy(g, side, 5), side)
	var out = {}
	var best = null
	for act in _it(acts):
		var a = clockSimulate(g, side, act, 101, 2, out)
		var b = (a if ((a == null) or T(out.get("sure"))) else clockSimulate(g, side, act, 7919, 2))
		if ((a == null) or (b == null)):
			continue
		var v = (float((a + b)) / 2)
		if ((act.get("type") == "play") or (act.get("type") == "power")):
			v += 0.4
		if (act.get("type") == "play"):
			v += ((out.get("blow") if T(out.get("blow")) else 0) - tooEarly(g, side, act))
		if ((not T(best)) or _gt(v, best.get("v"))):
			best = {"v": v, "act": act}
	return (best.get("act") if (T(best) and _gt(best.get("v"), (base + 0.25))) else null)
static func wall(x = null, side = null) -> Variant:
	var q = x.players[foe(side)]
	return ((-1000) if (T(x.get("over")) and _eq(x.get("winner"), side)) else ((q.get("hp") + q.get("armor")) + q.get("board").reduce((func(s = null, m = null): return (s + (((0.6 * m.get("hp")) + (1 if T(m.get("shield")) else 0)) if ((T(m.get("taunt")) and (not T(m.get("isLocation")))) and (m.get("hp") > 0)) else 0))), 0)))
static func reach(g = null, side = null) -> Variant:
	var p = g.players[side]
	return (((p.get("board").reduce((func(s = null, m = null): return (s + (2 if T(m.get("isLocation")) else (m.get("atk") * max(1, (m.get("attacks") if T(m.get("attacks")) else 0)))))), 0) + ((p.get("weapon").get("atk") * 2) if T(p.get("weapon")) else 0)) + (((p.get("mana") + p.get("crowns")) + p.get("coins")) * 3)) + 6)
static func killingMove(g = null, side = null) -> Variant:
	var en = g.players[foe(side)]
	if _lt(reach(g, side), (en.get("hp") + en.get("armor"))):
		return null
	var first = null
	for seed_2 in _it([11, 222, 3333]):
		var c = previewCopy(g, side, seed_2)
		var opening = null
		c["ai0"] = true
		var k = 0
		while ((k < 14) and (not T(c.get("over")))):
			var best = null
			for a in _it(clockCandidates(c, side)):
				var d = previewCopy(c, side, (seed_2 + k))
				d["ai0"] = true
				if (not T(clockApply(d, side, a))):
					continue
				var v = wall(d, side)
				if ((not T(best)) or _lt(v, best.get("v"))):
					best = {"v": v, "d": d, "a": a}
			if ((not T(best)) or _ge(best.get("v"), wall(c, side))):
				break
			c = best.get("d")
			opening = (opening if T(opening) else best.get("a"))
			k += 1
		if (not (T(c.get("over")) and _eq(c.get("winner"), side))):
			return null
		first = (first if T(first) else opening)
	return first
static func finishMove(g = null, side = null) -> Variant:
	var p = g.players[side]
	var key = ("" + S(g.get("turn")) + ":" + S(side) + ":" + S(p.get("hand").reduce((func(m = null, c = null): return max(m, c.get("uid"))), 0)))
	var last = g.get("killAsked")
	if ((T(last) and _eq(last.get("key"), key)) and (not T(last.get("kill")))):
		return null
	var act = null
	act = killingMove(g, side)
	g["killAsked"] = {"key": key, "kill": (not (not T(act)))}
	return act
static var clockwrightChoose
static func aiTurn(g = null, side = null) -> Variant:
	var guard = [80]
	while (_gt(_inc(guard, 0, -1, true), 0) and T(aiStep(g, side))):
		pass
	if (((not T(g.get("over"))) and _eq(g.get("active"), side)) and (not T(g.get("pending")))):
		endTurn(g)
	return null
static func smartTurn(g = null, side = null) -> Variant:
	var guard = 80
	while (((guard > 0) and (not T(g.get("over")))) and _eq(g.get("active"), side)):
		if (T(g.get("pending")) and _eq(g.get("pending").get("side"), side)):
			resolvePending(g, aiPendingChoice(g))
		if T(g.get("pending")):
			break
		if T(titanStep(g, side)):
			guard -= 1
			continue
		var act = _orL(finishMove(g, side), func(): return lookaheadChoose(g, side))
		var i = forgeIndex(g, side, act)
		if T(((not T(forge(g, side, i))) if _ge(i, 0) else ((not T(act)) or (not T(doAiAction(g, side, act)))))):
			break
		guard -= 1
	if (((not T(g.get("over"))) and _eq(g.get("active"), side)) and (not T(g.get("pending")))):
		endTurn(g)
	return null
# ---------- save.js ----------
static var STATIC
static func saveGame(g = null) -> Variant:
	var out = {"rng": __rngState(g.get("rng"))}
	for k in _it(g.keys()):
		if (not _has(STATIC, k)):
			out[k] = _at(g, k)
	return out
static func loadGame(data = null, _a203 = null) -> Variant:
	var cards = _a203.get("cards")
	var heroes = _a203.get("heroes")
	var quests = _nn(_a203.get("quests"), {})
	var lodestar = _nn(_a203.get("lodestar"), {})
	var s = __deep(data)
	if (((((not T(s)) or (not T((s.players is Array)))) or (s.players.size() != 2)) or T(s.get("over"))) or (not T(_isint(s.get("rng"))))):
		return null
	var g = {"cards": _merge([cards, buildJobCards(heroes, quests)]), "heroes": heroes, "quests": quests, "lodestar": lodestar, "otherSpells": spellPool(cards), "rng": createSeededRng(s.get("rng")), "uid": 1, "log": [], "logSeq": 0, "pending": null, "pendingQ": []}
	var known = (func(l = null): return _andL((l is Array), func(): return l.all((func(c = null): return T(g.cards.get((c if (c is String) else (c.get("id") if T(c) else c))))))))
	for p in _it(s.players):
		if (((((not T(_at(heroes, p.get("heroId")))) or (not T(_at(heroes, p.get("baseHeroId"))))) or (not [p.get("deck"), p.get("hand"), p.get("board"), p.get("secrets"), p.get("graveyard")].all(known))) or (T(p.get("weapon")) and (not T(g.cards.get(p.get("weapon").get("id")))))) or (T(p.get("quest")) and (not T(_at(quests, p.get("quest").get("id")))))):
			return null
	var players = _mapi(s.players, (func(p_2 = null, i = null): return _merge([makePlayer(g, i, p_2.get("baseHeroId"), []), p_2])))
	__drop(s, "rng")
	return _assign(g, [s, {"players": players, "events": []}])
# ---------- lesson.js ----------
static func lessonRef(g = null, w = null) -> Variant:
	if (not T(w)):
		return null
	if _eq(w, "me"):
		return R(0)
	if _eq(w, "foe"):
		return R(1)
	var list = g.players[(0 if T(w.begins_with("m")) else 1)].get("board")
	var m = _at(list, _index("0123456", _slice(w, 1)))
	return (MR(m) if T(m) else null)
static func lessonGame(data = null, l = null) -> Variant:
	var g = createGame({"cards": data.get("cards"), "heroes": data.get("heroes"), "quests": data.get("quests"), "lodestar": data.get("lodestar"), "hero0": (l.get("me") if T(l.get("me")) else "swordsman"), "hero1": (l.get("foe") if T(l.get("foe")) else "magician"), "seed": (l.get("seed") if T(l.get("seed")) else 7), "first": 0})
	g["human1"] = false
	g["pending"] = null
	g["pendingQ"] = []
	var s = 0
	while (s < 2):
		var p = g.players[s]
		var own = ((l.get("p") if (s == 0) else l.get("q")) if T((l.get("p") if (s == 0) else l.get("q"))) else {})
		var row = ((l.get("board") if (s == 0) else l.get("foes")) if T((l.get("board") if (s == 0) else l.get("foes"))) else [])
		var cards = ((l.get("hand") if (s == 0) else l.get("foeHand")) if T((l.get("hand") if (s == 0) else l.get("foeHand"))) else [])
		var pile = ((l.get("deck") if (s == 0) else l.get("foeDeck")) if T((l.get("deck") if (s == 0) else l.get("foeDeck"))) else [])
		p["board"] = []
		p["hand"] = []
		p["quest"] = null
		p["maxMana"] = 5
		p["mana"] = 5
		for c in _it(row):
			p.get("board").append(_assign(makeMinion(g, _at(c, 0), s), [{"sick": false}, (_at(c, 1) if T(_at(c, 1)) else {})]))
		for c_2 in _it(cards):
			p.get("hand").append(mk(g, c_2))
		var deck = []
		var i = 0
		while (i < 6):
			deck.append(mk(g, "sw_haunted_armor"))
			i += 1
		var i_2 = (pile.size() - 1)
		while _ge(i_2, 0):
			deck.append(mk(g, _at(pile, i_2)))
			i_2 -= 1
		p["deck"] = deck
		_assign(p, [own])
		if T(own.get("mana")):
			p["maxMana"] = min(10, own.get("mana"))
		s += 1
	g["events"] = []
	return g
static func lessonDo(g = null, side = null, a = null) -> Variant:
	var k = _at(a, 0)
	if _eq(k, "play"):
		return (not (not T(playCard(g, side, _at(a, 1), lessonRef(g, _at(a, 2))))))
	if _eq(k, "hit"):
		return (not (not T(attack(g, side, lessonRef(g, _at(a, 1)), lessonRef(g, _at(a, 2))))))
	if _eq(k, "power"):
		return (not (not T(usePower(g, side, lessonRef(g, _at(a, 1))))))
	if _eq(k, "titan"):
		return (not (not T(useTitan(g, side, lessonRef(g, _at(a, 1)).get("uid"), _at(a, 2)))))
	if _eq(k, "forge"):
		return (not (not T(forgeCard(g, side, _at(a, 1)))))
	if _eq(k, "pick"):
		if (not T(g.get("pending"))):
			return false
		resolvePending(g, (_at(g.get("pending").get("choices"), _at(a, 1)) if (g.get("pending").get("type") == "discover") else _at(a, 1)))
		return true
	if _eq(k, "end"):
		endTurn(g)
		return true
	if _eq(k, "no"):
		var m = _at(g.players[side].get("board"), _index("0123456", _slice(_at(a, 1), 1)))
		var to = lessonRef(g, _at(a, 2))
		return ((not T(minionCanAttack(g, m))) or (not minionTargets(g, m).any((func(r = null): return T(sameRef(r, to))))))
	if _eq(k, "noplay"):
		var to_2 = lessonRef(g, _at(a, 2))
		return (not validTargets(g, side, needsTarget(g, side, _at(a, 1)), true).any((func(r_2 = null): return T(sameRef(r_2, to_2)))))
	return false
