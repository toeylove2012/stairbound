extends Node
# Every state a minion can show, one each, large, with its name.   -- --signs --out=/dir
var main: Node
func _ready() -> void:
	var L := [["", "neu_hornet"], ["ready", "sw_orc_warrior"], ["taunt", "sw_orc_warrior"], ["shield", "ac_little_shield_angel"], ["frozen", "neu_kobold_archer"], ["stealth", "th_whisper"], ["silenced", "neu_medusa"], ["bleed", "neu_desert_wolf"], ["reborn", "neu_ghoul"], ["elusive", "gls_mirror_juggler"], ["thorns", "neu_duchess_of_thorns"], ["cleave", "neu_orc_veteran"], ["parry", "sw_haunted_armor"], ["freezeAttacker", "mg_ice_wall"], ["dodge", "nj_shinobi"], ["poison", "th_desert_viper"], ["lifesteal", "neu_cinder_bat"], ["deflect", "gls_master_of_measures"], ["spellDmg", "mg_ysolde_high_wizard"], ["windfury", "ar_condor_blitz"], ["titan", "lord_ifrit"], ["golden", "sw_young_ridgebird"], ["sick", "ar_wolf_rider"], ["loc", "loc_aldermere_cathedral"]]
	var need := ["stage_the_long_stair"]
	for q in L: need.append_array(CardFace.pics(A.data.cards[q[1]], true))
	await A.want(need); var b := A.sprite(A.pic("stage_the_long_stair"), Vector2(800, 450), Vector2(4200, 1800), self); b.modulate = Color(0.75, 0.75, 0.8); b.z_index = -3
	for i in L.size():
		var d: Dictionary = A.data.cards[L[i][1]]; var m := {"uid": i + 1, "side": 0, "id": L[i][1], "atk": d.get("atk", 0), "hp": d.get("hp", 0), "maxHp": d.get("hp", 0), "attacks": 2}; var k: String = L[i][0]
		if k == "loc": m["isLocation"] = true; m["durability"] = 3
		elif k != "" and k != "ready": m[k] = 2 if k in ["thorns", "spellDmg", "bleed"] else true
		var u := Unit.make(m, A.data.cards); add_child(u); u.position = Vector2(100 + (i % 8) * 200, 140 + (i / 8) * 292); u.scale = Vector2.ONE * 1.12; u.show_state(m)
		if k == "ready": u.set_ready(true)
		A.label(self, u.position + Vector2(0, 138), 22, k if k != "" else "plain", A.GOLD)
	await get_tree().create_timer(1.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/signs.jpg" % main.arg.get("out", "."), 0.92); get_tree().quit()
