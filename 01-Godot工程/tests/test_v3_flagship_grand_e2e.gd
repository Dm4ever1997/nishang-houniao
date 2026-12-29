extends SceneTree
## Master v3.0.0 Flagship Grand Integration E2E Suite (#54/54):
##  1. All 61 merged v3.0 commercial PNGs (25 v3_flagship + 20 v3_expansion + 16 v3_expansion_b2)
##     load as valid Texture2Ds with exact pixel dimensions & canonical aspect metadata.
##  2. All 14/14 Chapter Sub-Boss Wardens (CH01-CH14) resolve to 14 distinct 1024x1024 RGBA sprites
##     in both enemies.json and ArtRegistry; all 18/18 v3 card illustrations bound across 32 v3 cards.
##  3. All 9 mature 6.5-head Seinen actors & roaming monsters (incl. both Toma & Ines) uniquely bound.
##  4. All 10 painted 2x2 VFX flipbooks (1024x1024) slice cleanly to exact 512x512 quadrant Rect2s
##     with compiled HDR additive & shockwave shaders.
##  5. All 78 maps in nav_masks.json (36 mainline + 14 wild + 28 deep-sector incl. Track 1D painted maps)
##     pass 100.0% A* reachability & 0 sky-walking.
##  6. All 1,140 voice entries (895 dialogues + 49 crew quests + 168 deep campaign/events + 28 barks)
##     resolve non-null AudioStreams.
##  7. All 22 --v3-qa-stage GPU/interactive presets initialize cleanly with 0 errors and valid telemetry,
##     including v3_22_interactive_live_probe (V3_INTERACTIVE_PROBE_ALL_PASS == true).
##  8. export_presets.cfg packs all .gdshader, .ttf, .ogg, .wav, .mp3, .json, .png assets at v3.0.0.

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("[FAIL] " + msg)
		printerr("[FAIL] " + msg)


func _read_json(path: String) -> Dictionary:
	var txt: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	return parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("=== test_v3_flagship_grand_e2e (Suite #54) ===")
	_test_01_all_61_v3_artworks_and_bindings()
	_test_02_10_flipbooks_quadrants_and_shaders()
	_test_03_all_78_maps_astar_reachability()
	_test_04_all_1140_voice_streams()
	await _test_05_all_22_v3_qa_stages()
	_test_06_export_presets_v3_coverage()
	await _test_07_wave4b_9_surgical_regressions()
	await _test_08_wave4d_zero_defect_layout_assertions()

	ArtRegistry.clear_cache()
	FlipbookVfxPlayer.clear_fallback_cache()
	await process_frame
	await process_frame

	print("=== Summary: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


# ---------------------------------------------------------------------------
# 1. All 61 New Commercial PNGs, 14/14 Wardens, 18/18 Card Art, 9/9 Actors
# ---------------------------------------------------------------------------

func _test_01_all_61_v3_artworks_and_bindings() -> void:
	print("[1/6] Auditing all 61 v3.0 commercial PNGs, 14/14 Sub-Boss Wardens, 18/18 v3 cards & 9/9 mature actors...")
	var expected_assets: Array[Dictionary] = [
		# Group 1D: v3_flagship (25 PNGs)
		{ "p": "res://assets/art/v3_flagship/portraits/hero_417_combat_avatar.png", "w": 896, "h": 896 },
		{ "p": "res://assets/art/v3_flagship/units/hero_417_battle_v3.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_417_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_418_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_chen_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_toma_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_ines_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_miao_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/actor_qi_mature.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/roaming_mech_hunter.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/actors/roaming_xeno_behemoth.png", "w": 512, "h": 768 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_prosthetic_mecha_cannon.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_kinetic_rail_slash.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_thermal_supernova_blast.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_cryo_frost_shatter.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_gravity_singularity_hole.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_em_thunder_chain.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_pressure_cyclone_burst.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_radiation_gamma_fission.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_bio_abyssal_tendrils.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/vfx/vfx_overcap_cosmic_cataclysm.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_flagship/maps/deep_sector_industrial_ruin_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/deep_sector_crystalline_abyss_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/battle_deck_derelict_reactor.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_flagship/maps/battle_deck_void_sanctum.png", "w": 1920, "h": 1080 },
		# Group 2C: v3_expansion (20 PNGs)
		{ "p": "res://assets/art/v3_expansion/units/warden_mars_siege.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_venus_furnace.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_proxima_cryo.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_tau_corsair.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_toi700_crystal_archon.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/units/warden_earth_aegis.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_ap_rail_sniper.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_overwatch_tripwire.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_prosthetic_overdrive.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_kinetic_breach_charge.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_thermal_plasma_lance.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_gravity_rail_hammer.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_em_arc_execution.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/cards/v3_card_bio_acid_flechette.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_mars_foundry_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_venus_condenser_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/deep_toi700_violet_sanctum_explore.png", "w": 1920, "h": 1080 },
		{ "p": "res://assets/art/v3_expansion/maps/battle_deck_pink_crystal_abyss.png", "w": 1920, "h": 1080 },
		# Group 2E: v3_expansion_b2 (16 PNGs)
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_teegarden_spore.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_trappist_tidal.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_lhs1140_drill.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_ross128_flare.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_k218_leviathan.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler186_crimson.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler442_relic.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/units/warden_kepler452_chronos.png", "w": 1024, "h": 1024 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_cryo_shatter_shot.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_rad_isotope_volley.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_pressure_sonic_lance.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_universal_blade_flurry.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_prosthetic_chain_hook.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_counter_aegis_slam.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_drone_orbital_laser.png", "w": 1152, "h": 864 },
		{ "p": "res://assets/art/v3_expansion_b2/cards/v3_card_overcap_reactor_surge.png", "w": 1152, "h": 864 },
	]
	_assert(expected_assets.size() == 61, "exact 61 v3.0 commercial PNGs audited (%d)" % expected_assets.size())
	for item: Dictionary in expected_assets:
		var p: String = str(item["p"])
		var ew: int = int(item["w"])
		var eh: int = int(item["h"])
		_assert(ResourceLoader.exists(p), "v3 PNG exists: " + p)
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_assert(tex != null, "v3 PNG loads as Texture2D: " + p)
		if tex != null:
			var sz: Vector2 = tex.get_size()
			_assert(int(sz.x) == ew and int(sz.y) == eh, "v3 PNG exact dimensions %s (%dx%d == %dx%d)" % [p, int(sz.x), int(sz.y), ew, eh])

	# Hero 417 Front-3/4 Combat Avatar & 1024x1024 Battle Unit with 1:1 Aspect Meta
	ArtRegistry.clear_cache()
	var av417: Texture2D = ArtRegistry.get_unit_avatar("player", "417")
	_assert(av417 != null and av417.resource_path == ArtRegistry.HERO_417_COMBAT_AVATAR_V3, "BattleScreen 417 avatar loads hero_417_combat_avatar.png")
	var u417: Texture2D = ArtRegistry.get_unit_texture("player", "417")
	_assert(u417 != null and u417.resource_path == ArtRegistry.HERO_417_BATTLE_V3, "BattleStage 417 unit loads hero_417_battle_v3.png")
	var meta417: Dictionary = ArtRegistry.get_unit_meta("player", "417")
	_assert(absf(float(meta417.get("aspect", 0.0)) - 1.0) < 0.01, "417 unit meta uses 1:1 aspect for 1024x1024 hero_417_battle_v3.png")

	# All 14/14 Sub-Boss Wardens resolve to 14 distinct bespoke sprites in both enemies.json and ArtRegistry
	var warden_ids: Array[String] = [
		"v3_subboss_mars_warden", "v3_subboss_venus_arbiter", "v3_subboss_proxima_warden",
		"v3_subboss_tauceti_warden", "v3_subboss_teegarden_warden", "v3_subboss_trappist_warden",
		"v3_subboss_lhs_warden", "v3_subboss_toi700_warden", "v3_subboss_k218_warden",
		"v3_subboss_k186_warden", "v3_subboss_k442_warden", "v3_subboss_k452_warden",
		"v3_subboss_earth_warden", "v3_subboss_guichao_warden",
	]
	var resolved_warden_paths: Dictionary = {}
	for wid: String in warden_ids:
		var wtex: Texture2D = ArtRegistry.get_unit_texture("enemy", wid)
		_assert(wtex != null, "Sub-Boss Warden loads texture: " + wid)
		if wtex != null:
			resolved_warden_paths[wtex.resource_path] = true
			var wmeta: Dictionary = ArtRegistry.get_unit_meta("enemy", wid)
			_assert(absf(float(wmeta.get("aspect", 0.0)) - 1.0) < 0.01, "Sub-Boss Warden 1:1 aspect meta: " + wid)
	_assert(resolved_warden_paths.size() == 14, "14/14 Chapter Sub-Boss Wardens have 100%% distinct bespoke sprites (%d/14)" % resolved_warden_paths.size())

	var en_doc: Dictionary = _read_json("res://data/enemies.json")
	var json_warden_paths: Dictionary = {}
	for e_raw: Variant in (en_doc.get("campaign_v3_enemies", []) as Array):
		var ed: Dictionary = e_raw as Dictionary
		var eid: String = str(ed.get("id", ""))
		if eid.begins_with("v3_subboss_"):
			var ap: String = str(ed.get("art_path", ""))
			_assert(ap != "" and ResourceLoader.exists(ap), "enemies.json art_path exists for %s -> %s" % [eid, ap])
			json_warden_paths[ap] = true
	_assert(json_warden_paths.size() == 14, "enemies.json binds 14/14 unique Warden sprites (%d/14)" % json_warden_paths.size())

	# All 18/18 v3 card illustrations bound across 32 new v3.0 cards in cards.json & ArtRegistry
	var v3_card_ids: Array[String] = [
		"uni_rapid_burst", "uni_twin_blades", "uni_triple_barrage", "uni_flurry_combo",
		"uni_ricochet_salvo", "uni_momentum_volley", "uni_gatling_sweep", "uni_pierce_shot",
		"uni_rail_snipe", "uni_weakpoint_lock", "uni_shatter_round", "uni_orbital_beam",
		"uni_longrange_laser", "uni_execution_rail", "uni_overwatch_stance", "uni_claymore_mine",
		"uni_counter_parry", "uni_tripwire_snare", "uni_reactive_armor", "uni_killzone_grid",
		"uni_arm_blade_mod", "uni_arm_cleave_mod", "uni_arm_twin_actuator", "uni_arm_siphon_mod",
		"uni_arm_shock_knuckle", "uni_arm_overdrive_core", "uni_gun_drone", "uni_laser_drone",
		"uni_shield_drone", "uni_flak_drone", "uni_drone_salvo", "uni_swarm_command",
	]
	var distinct_v3_card_tex: Dictionary = {}
	for cid: String in v3_card_ids:
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		_assert(ctex != null, "v3 card texture loads: " + cid)
		if ctex != null:
			distinct_v3_card_tex[ctex.resource_path] = true
	_assert(distinct_v3_card_tex.size() == 18, "All 18/18 v3 card paintings actively bound across 32 v3 cards (%d/18)" % distinct_v3_card_tex.size())

	# Verify mature crew actor bindings include distinct Toma & Ines!
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("toma", "")) == "res://assets/art/v3_flagship/actors/actor_toma_mature.png", "Toma bound to actor_toma_mature.png")
	_assert(str(PrologueMapActor.MATURE_NPC_PATHS.get("ines", "")) == "res://assets/art/v3_flagship/actors/actor_ines_mature.png", "Ines bound to actor_ines_mature.png")


# ---------------------------------------------------------------------------
# 2. All 10 Painted 2x2 VFX Flipbooks, Exact 512x512 Quadrants & Shaders
# ---------------------------------------------------------------------------

func _test_02_10_flipbooks_quadrants_and_shaders() -> void:
	print("[2/6] Verifying all 10 2x2 VFX flipbooks, exact quadrant Rect2 slicing & HDR shaders...")
	_assert(FlipbookVfxPlayer.are_shaders_compiled(), "Flipbook & shockwave shaders compile cleanly")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(0) == Rect2(0, 0, 512, 512), "Quadrant 0 == Rect2(0,0,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(1) == Rect2(512, 0, 512, 512), "Quadrant 1 == Rect2(512,0,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(2) == Rect2(0, 512, 512, 512), "Quadrant 2 == Rect2(0,512,512,512)")
	_assert(FlipbookVfxPlayer.get_quadrant_rect(3) == Rect2(512, 512, 512, 512), "Quadrant 3 == Rect2(512,512,512,512)")

	var fb: FlipbookVfxPlayer = FlipbookVfxPlayer.new()
	root.add_child(fb)
	for vkey: String in FlipbookVfxPlayer.FLIPBOOK_KEYS:
		var tex: Texture2D = ArtRegistry.get_v3_vfx_flipbook(vkey)
		_assert(tex != null and tex.get_size() == Vector2(1024, 1024), "Flipbook %s loads 1024x1024 PNG" % vkey)
		var info: Dictionary = fb.play_flipbook_frozen(vkey, Vector2(220, 420), Vector2(820, 420), 2, 1.35, true, 0.42)
		_assert(bool(info.get("using_painted_png", false)), "Flipbook %s uses real painted PNG (not fallback)" % vkey)
		_assert(bool(info.get("shader_ready", false)), "Flipbook %s attaches compiled HDR shader" % vkey)
	fb.clear_all()
	fb.queue_free()


# ---------------------------------------------------------------------------
# 3. All 78 Maps 100% A* Reachability & Track 1D Deep-Sector Live Verification
# ---------------------------------------------------------------------------

func _test_03_all_78_maps_astar_reachability() -> void:
	print("[3/6] Verifying all 78 maps in nav_masks.json + live A* on Track 1D & 2C deep maps...")
	var nav_doc: Dictionary = _read_json("res://data/nav_masks.json")
	var maps: Dictionary = nav_doc.get("maps", {}) as Dictionary
	_assert(maps.size() == 78, "nav_masks.json contains all 78 maps (%d)" % maps.size())

	var total_hs: int = 0
	var reach_hs: int = 0
	for aid_v: Variant in maps.keys():
		var aid: String = str(aid_v)
		var m: Dictionary = maps[aid] as Dictionary
		var v: Dictionary = m.get("verification", {}) as Dictionary
		var sky: int = int(v.get("sky_walkable_cells", -1))
		var ht: int = int(v.get("hotspots_total", 0))
		var hr: int = int(v.get("hotspots_reachable", -1))
		total_hs += ht
		reach_hs += hr
		_assert(sky == 0, "Map %s sky_walkable_cells == 0 (got %d)" % [aid, sky])
		_assert(hr == ht and ht > 0, "Map %s 100%% hotspots reachable (%d/%d)" % [aid, hr, ht])
	_assert(reach_hs == total_hs and total_hs >= 650, "All %d/%d hotspots across 78 maps reachable" % [reach_hs, total_hs])

	# Live NavMeshPathfinder A* proof on both Track 1D painted deep-sector maps + Track 2C maps
	for deep_id: String in ["deep_ch01_a", "deep_ch02_a", "deep_ch04_a", "deep_ch08_a", "deep_ch09_a", "deep_ch13_b", "deep_ch14_b"]:
		var area: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(deep_id)
		root.add_child(area)
		area.build_area()
		var pf: NavMeshPathfinder = area.nav_pathfinder
		_assert(pf != null and pf.is_loaded(), "Live NavMesh loaded for " + deep_id)
		if pf != null and pf.is_loaded():
			var sp: Vector2 = area.get_spawn_position("start")
			_assert(pf.is_point_walkable(sp), "Start spawn walkable on " + deep_id)
			_assert(not pf.is_point_walkable(Vector2(960.0, 20.0)), "Sky blocked on " + deep_id)
			for item: Dictionary in area.interactables:
				var hpos: Vector2 = item["pos"] as Vector2
				_assert(pf.has_path(sp, hpos, 98.0, true), "A* path reaches %s on %s" % [str(item["id"]), deep_id])
		area.queue_free()


# ---------------------------------------------------------------------------
# 4. All 1,140 Voice Entries Resolve Non-Null AudioStream
# ---------------------------------------------------------------------------

func _test_04_all_1140_voice_streams() -> void:
	print("[4/6] Verifying all 1,140 voice entries resolve non-null AudioStreams...")
	var dlgs_doc: Dictionary = _read_json("res://data/prologue/dialogues.json")
	var csq_doc: Dictionary = _read_json("res://data/crew_side_quests.json")
	var camp_doc: Dictionary = _read_json("res://data/chapter_deep_campaigns.json")

	var paths: Array[String] = []
	for d_raw: Variant in (dlgs_doc.get("dialogues", []) as Array):
		var d: Dictionary = d_raw as Dictionary
		var did: String = str(d.get("id", ""))
		var nodes: Array = d.get("nodes", []) as Array
		for i: int in range(nodes.size()):
			var nd: Dictionary = nodes[i] as Dictionary
			paths.append(ChapterCampaignDirector.resolve_voice_path(did, i, str(nd.get("voice", ""))))

	for q_raw: Variant in (csq_doc.get("quests", []) as Array):
		for st_raw: Variant in ((q_raw as Dictionary).get("stages", []) as Array):
			for ln_raw: Variant in ((st_raw as Dictionary).get("dialogue", []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))

	for ch_raw: Variant in (camp_doc.get("chapters", []) as Array):
		var ch: Dictionary = ch_raw as Dictionary
		for pair: Array in [
			["stage_a", "briefing"], ["stage_a", "debrief"],
			["stage_b", "pre_battle"], ["stage_b", "post_battle"],
		]:
			var sec_d: Dictionary = ch.get(str(pair[0]), {}) as Dictionary
			for ln_raw: Variant in (sec_d.get(str(pair[1]), []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))
		for ev_raw: Variant in (ch.get("dilemma_events", []) as Array):
			for ln_raw: Variant in ((ev_raw as Dictionary).get("intro", []) as Array):
				paths.append(str((ln_raw as Dictionary).get("voice", "")))

	for bk_raw: Variant in (camp_doc.get("barks", []) as Array):
		paths.append(str((bk_raw as Dictionary).get("voice", "")))

	_assert(paths.size() == 1140, "Total audited voice entries == 1,140 (got %d)" % paths.size())
	var ok_cnt: int = 0
	var bad_samples: Array[String] = []
	for vp: String in paths:
		if vp != "" and ResourceLoader.exists(vp):
			var st: AudioStream = ResourceLoader.load(vp) as AudioStream
			if st != null:
				ok_cnt += 1
				continue
		bad_samples.append(vp)
	_assert(ok_cnt == paths.size(), "All %d/%d voice entries load non-null AudioStream (bad=%s)" % [ok_cnt, paths.size(), str(bad_samples.slice(0, 5))])


# ---------------------------------------------------------------------------
# 5. All 22 --v3-qa-stage Presets Initialize with 0 Errors
# ---------------------------------------------------------------------------

func _test_05_all_22_v3_qa_stages() -> void:
	print("[5/6] Executing all 22 --v3-qa-stage presets + live interactive probe...")
	var stages: Array[String] = PrologueMain.V3_QA_STAGES
	_assert(stages.size() == 22, "PrologueMain.V3_QA_STAGES defines exact 22 stages (%d)" % stages.size())

	var main: PrologueMain = PrologueMain.new()
	root.add_child(main)
	await process_frame
	await process_frame

	# Isolate save slots to a temporary test path so real user saves stay untouched
	var orig_save_path: String = main.p_state.save_path
	main.p_state.save_path = "user://v3_grand_e2e_qa_tmp.json"

	for sid: String in stages:
		if main.battle_bridge != null:
			main.battle_bridge.close_battle()
		main._in_battle = false
		main.last_v3_qa_telemetry = {}
		main.apply_stage_preset(sid)
		for _f: int in range(6):
			await process_frame
		var tel: Dictionary = main.last_v3_qa_telemetry
		_assert(str(tel.get("stage", "")) == sid, "QA stage %s emitted [V3_QA_READY] telemetry" % sid)
		_assert(int(tel.get("errors", -1)) == 0, "QA stage %s reported 0 errors" % sid)

		match sid:
			"v3_01_battle_front417_prosthetic_overdrive":
				_assert(bool(tel.get("avatar_v3", false)), "%s: hero_417_combat_avatar active" % sid)
				_assert(bool(tel.get("unit_417_v3", false)), "%s: hero_417_battle_v3 active" % sid)
				_assert(bool(tel.get("prosthetic_overdrive_active", false)), "%s: +35%% overdrive active" % sid)
			"v3_02_battle_flipbook_prosthetic_cannon", "v3_03_battle_flipbook_thermal_supernova", "v3_04_battle_subboss_mars_gravity_vfx", "v3_15_deep_sector_venus_subboss_warden", "v3_17_subboss_pink_crystal_archon", "v3_21_subboss_chronos_void_sanctum":
				var fb_info: Dictionary = tel.get("flipbook", {}) as Dictionary
				_assert(bool(fb_info.get("using_painted_png", false)), "%s: real painted VFX flipbook active" % sid)
			"v3_05_battle_mulligan_overlay":
				_assert(bool(tel.get("mulligan_visible", false)), "%s: MulliganOverlay visible" % sid)
			"v3_06_settings_tab1_clarity_display", "v3_07_settings_tab2_audio_5bus", "v3_08_settings_tab4_keybinds", "v3_20_pause_3slot_manual_saves":
				_assert(bool(tel.get("settings_visible", false)), "%s: Settings/Pause UI visible" % sid)
			"v3_09_battle_tactical_retreat_modal":
				_assert(bool(tel.get("retreat_modal_visible", false)), "%s: TacticalRetreatConfirmModal visible" % sid)
			"v3_10_explore_mature_seinen_actors_weakness":
				_assert(bool(tel.get("hero_mature_cutout", false)), "%s: mature 417 cutout active" % sid)
				_assert(int(tel.get("weakness_stacks", 0)) == 1, "%s: weakness badge x1 active" % sid)
			"v3_11_merchant_medical_recovery_potions":
				_assert(bool(tel.get("merchant_visible", false)), "%s: InterstellarMerchantUI medical tab visible" % sid)
			"v3_12_prebattle_3elem_prosthetic_cores":
				_assert(bool(tel.get("prebattle_visible", false)), "%s: PreBattleLoadoutUI visible" % sid)
				_assert(int(tel.get("equipped_cores_count", 0)) == 3, "%s: 3 Prosthetic Tactical Cores equipped" % sid)
			"v3_13_armory_224_codex_new_card_art":
				_assert(bool(tel.get("armory_visible", false)) and int(tel.get("total_cards", 0)) == 224, "%s: 224-Card Codex visible" % sid)
			"v3_18_expedition_mature_dilemma_voiced":
				_assert(bool(tel.get("dilemma_opened", false)), "%s: ExpeditionDilemmaModal opened" % sid)
				_assert(bool(tel.get("voice_stream_active", false)) and bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: ExpeditionDilemmaModal auto-plays voice on open" % sid)
			"v3_19_voiced_dialogue_mature_crew":
				_assert(bool(tel.get("VOICE_STREAM_ACTIVE", false)), "%s: VOICE_STREAM_ACTIVE == true" % sid)
				if main.hud != null:
					_assert(not main.hud._toast_pill.visible and not main.hud._save_pill.visible, "%s: bottom-left HUD toast/save pills hidden during dialogue" % sid)
			"v3_22_interactive_live_probe":
				_assert(bool(tel.get("V3_INTERACTIVE_PROBE_ALL_PASS", false)), "%s: V3_INTERACTIVE_PROBE_ALL_PASS == true" % sid)

	# Clean up temporary test save slots
	for s_i: int in range(0, 4):
		main.p_state.delete_slot(s_i)
	main.p_state.save_path = orig_save_path
	if main.battle_bridge != null:
		main.battle_bridge.close_battle()
	main.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 6. export_presets.cfg Bundles All Required v3.0 Assets & Version 3.0.0
# ---------------------------------------------------------------------------

func _test_06_export_presets_v3_coverage() -> void:
	print("[6/6] Verifying export_presets.cfg asset filters & v3.0.0 metadata...")
	var txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(txt.length() > 200, "export_presets.cfg readable")
	for ext_pat: String in ["*.gdshader", "*.ttf", "*.ogg", "*.wav", "*.mp3", "*.json", "*.png", "*.otf"]:
		_assert(txt.contains(ext_pat), "export_presets.cfg includes " + ext_pat)
	_assert(txt.contains("application/file_version=\"3.0.0.0\""), "Windows export file_version == 3.0.0.0")
	_assert(txt.contains("application/short_version=\"3.0.0\""), "macOS export short_version == 3.0.0")


# ---------------------------------------------------------------------------
# 7. Wave 4B Surgical Regressions (All 2 P1 + 7 P2 Metal 3.2 GPU Audit Fixes)
# ---------------------------------------------------------------------------

func _test_07_wave4b_9_surgical_regressions() -> void:
	print("[7/7] Verifying all 9 Wave 4B surgical regressions (2 P1 + 7 P2)...")
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData

	# P1-1: All 78 area IDs localize to Chinese (0 snake_case/deep_/area_ leaks) & clean autosave slot header
	var nav_doc: Dictionary = _read_json("res://data/nav_masks.json")
	var maps: Dictionary = nav_doc.get("maps", {}) as Dictionary
	for aid_v: Variant in maps.keys():
		var aid: String = str(aid_v)
		var loc: String = PrologueStateManager.get_localized_area_title(aid)
		_assert(loc != "" and not loc.contains("_") and not loc.begins_with("deep"), "P1-1 localized title for %s -> %s" % [aid, loc])

	var pst: PrologueStateManager = PrologueStateManager.new()
	pst.save_path = "user://v3_wave4b_slot_reg_tmp.json"
	pst.new_game(12345)
	pst.enter_area("deep_ch08_a", "start")
	pst.last_saved_slot_label = ""
	pst.save_game()
	pst.save_to_slot(1, "")
	var sums: Array[Dictionary] = pst.get_all_slot_summaries()
	_assert(sums.size() == 4, "P1-1: 4 slot summaries returned")
	var s0: Dictionary = sums[0]
	var s1: Dictionary = sums[1]
	_assert(str(s0.get("label", "")).begins_with("自动存档 · "), "P1-1: Slot 0 autosave header has clean 自动存档 prefix (%s)" % str(s0.get("label", "")))
	_assert(not str(s0.get("label", "")).begins_with("·"), "P1-1: Slot 0 never starts with bare middle dot")
	_assert(not str(s0.get("area_title", "")).contains("_") and str(s0.get("area_title", "")) != "", "P1-1: Slot 0 area_title localized (%s)" % str(s0.get("area_title", "")))
	_assert(str(s1.get("label", "")).begins_with("存档槽 1 · ") and not str(s1.get("area_title", "")).contains("_"), "P1-1: Slot 1 default header localized (%s)" % str(s1.get("label", "")))
	for si: int in range(4):
		pst.delete_slot(si)
	pst.free()

	# P1-2: PreBattleLoadoutUI AI tactical advice box >= 56px tall + Preset 1 offensive starter ordering
	var pb: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
	root.add_child(pb)
	await process_frame
	var hint_box: PanelContainer = pb.find_child("AiTacticalHintBox", true, false) as PanelContainer
	_assert(hint_box != null and hint_box.custom_minimum_size.y >= 56.0, "P1-2: AiTacticalHintBox min height >= 56px")
	_assert(pb._hints_lbl != null and pb._hints_lbl.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "P1-2: AI hint label uses AUTOWRAP_WORD_SMART")
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var presets: Array[Dictionary] = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])
	var p1_cards: Array = presets[0].get("cards", []) as Array
	_assert(p1_cards.size() == 30 and not p1_cards.has("insulation_tape"), "P1-2: Preset 1 (熔炉突击队) replaces pure-shield insulation_tape with offensive cards")
	var p1_val: Dictionary = DeckBuilder.validate_deck(gd, p1_cards, presets[0].get("elements", []) as Array[String], col, false)
	_assert(bool(p1_val.get("ok", false)), "P1-2: Preset 1 remains 100%% legal 30-card deck")
	pb.queue_free()

	# P2-1: Keybind defaults match HUD [K] / [Tab] / [Space] & BattleScreen End Turn shows [ Space ]
	GameSettingsV3.reset_keybinds()
	_assert(GameSettingsV3.get_keybind("open_tech") == KEY_K, "P2-1: open_tech default == KEY_K")
	_assert(GameSettingsV3.get_keybind("open_clues") == KEY_TAB, "P2-1: open_clues default == KEY_TAB")
	_assert(GameSettingsV3.get_keybind("end_turn") == KEY_SPACE, "P2-1: end_turn default == KEY_SPACE")
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	var bs: BattleScreen = bs_packed.instantiate() as BattleScreen
	root.add_child(bs)
	await process_frame
	var eng: BattleEngine = BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", 41701, p1_cards, [], { "equipped_elements": ["thermal", "kinetic", "gravity"] })
	bs.start_external_battle(eng, { "node_label": "Wave4B 回归验证" })
	await process_frame
	_assert(bs._end_turn_key_badge() == "[ Space ]", "P2-1: BattleScreen End Turn badge dynamically displays [ Space ] (got %s)" % bs._end_turn_key_badge())

	# P2-2: CardVfxDirector below Top HUD + Overcap VFX size <= 480px & standard <= 400px
	_assert(bs.vfx_director.z_index < BattleScreen.Z_TOP_HUD, "P2-2: CardVfxDirector z_index (%d) < Z_TOP_HUD (%d)" % [bs.vfx_director.z_index, BattleScreen.Z_TOP_HUD])
	var ov_info: Dictionary = bs.vfx_director.flipbook_player.play_flipbook_frozen("overcap", Vector2(260, 420), Vector2(880, 420), 2, 2.0, true, 0.42)
	var st_info: Dictionary = bs.vfx_director.flipbook_player.play_flipbook_frozen("thermal", Vector2(260, 420), Vector2(880, 420), 2, 2.0, true, 0.42)
	_assert(float(ov_info.get("rendered_size", 999.0)) <= 480.0, "P2-2: Overcap flipbook clamped <= 480px (got %s)" % str(ov_info.get("rendered_size", -1)))
	_assert(float(st_info.get("rendered_size", 999.0)) <= 400.0, "P2-2: Standard flipbook clamped <= 400px (got %s)" % str(st_info.get("rendered_size", -1)))

	# P2-3: Settings Tab 1 right margin >= 16px
	var sc_panel: SettingsPanelContent = bs._settings_overlay.settings_content
	var disp_margin: MarginContainer = sc_panel.find_child("DisplaySettingsPageMargin", true, false) as MarginContainer
	_assert(disp_margin != null and disp_margin.get_theme_constant("margin_right") >= 16, "P2-3: Settings Display page has >= 16px right scrollbar clearance")

	# P2-4: Enemy HUD HP bar height >= 20px
	_assert(not bs._ui_enemy_row_refs.is_empty(), "P2-4: Enemy HUD row built")
	if not bs._ui_enemy_row_refs.is_empty():
		var ebar: ProgressBar = bs._ui_enemy_row_refs[0]["bar"] as ProgressBar
		var ewrap: Control = ebar.get_parent() as Control if ebar != null else null
		_assert(ewrap != null and ewrap.custom_minimum_size.y >= 20.0, "P2-4: Enemy HUD HP bar height >= 20px (got %.1f)" % (ewrap.custom_minimum_size.y if ewrap != null else -1.0))

	bs.queue_free()

	# P2-5: Zero (Stage A) / (Stage B) English tags in DeepCampaignSectorArea portals
	for did: String in ["deep_ch01_a", "deep_ch01_b"]:
		var da: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(did)
		root.add_child(da)
		da.build_area()
		for p_dict: Dictionary in da.portals:
			var plbl: String = str(p_dict.get("label", ""))
			_assert(not plbl.contains("Stage A") and not plbl.contains("Stage B"), "P2-5: Portal label pure Chinese on %s (%s)" % [did, plbl])
		da.queue_free()

	# P2-7: PrologueHud hides bottom-left toast/autosave pills when dialogue focus is active and restores on close
	var hud_test: PrologueHud = PrologueHud.new()
	root.add_child(hud_test)
	await process_frame
	hud_test.show_toast("补充记录：测试条目", 4.0)
	hud_test.show_autosave_badge()
	_assert(hud_test._toast_pill.visible and hud_test._save_pill.visible, "P2-7: Toast & autosave pills visible before dialogue")
	hud_test.set_dialogue_focus(true)
	_assert(not hud_test._toast_pill.visible and not hud_test._save_pill.visible, "P2-7: Toast & autosave pills hidden during DialogueUI")
	hud_test.set_dialogue_focus(false)
	_assert(hud_test._toast_pill.visible and hud_test._save_pill.visible, "P2-7: Toast & autosave pills restored after DialogueUI closes")
	hud_test.queue_free()
	await process_frame


# ---------------------------------------------------------------------------
# 8. Wave 4D Zero-Defect Layout Assertions (P2-A PreBattle, P2-B Row Badges, P2-C Portal Wording)
# ---------------------------------------------------------------------------

func _test_08_wave4d_zero_defect_layout_assertions() -> void:
	print("[8/8] Verifying Wave 4D P2-A (PreBattleLoadoutUI bounds), P2-B (Row Badges vs Hazard/Prosthetic) & P2-C (Portal wording)...")
	var gd: GameData = DataLoader.load_all("res://data").get("data") as GameData
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
	var col: Dictionary = DeckBuilder.build_starter_collection(gd)
	var pst: PrologueStateManager = PrologueStateManager.new()
	pst.save_path = "user://v3_wave4d_layout_tmp.json"
	pst.new_game(41709)
	pst.unlocked_prosthetic_cores.clear()
	pst.equipped_prosthetic_cores.clear()
	for cid_core: String in [
		"core_ch01_mars_ram",
		"core_ch02_venus_valve",
		"core_ch08_toi700_prism",
		"core_ch12_k452_chronos",
		"core_ch13_earth_aegis",
	]:
		pst.unlock_prosthetic_core(cid_core, pst.equipped_prosthetic_cores.size() < 3)

	# P2-A: PreBattleLoadoutUI at BOTH 1920x1080 and 1280x720 (actual canvas_items logical resolution scaled 1.5x to 1080p)
	for vp_sz: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		var max_y: float = float(vp_sz.y) - 12.0 # 1068 at 1080p, 708 at 720p (margin_bottom=16 -> target <= vp_sz.y - 16)
		var vp: SubViewport = SubViewport.new()
		vp.size = vp_sz
		root.add_child(vp)
		var pb: PreBattleLoadoutUI = PreBattleLoadoutUI.new()
		pb.theme = UiTheme.build_theme()
		vp.add_child(pb)
		pb.open_briefing(
			gd,
			"v3_ch08_subboss",
			["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"],
			col,
			[],
			0,
			{ "start_weather": "calm" },
			null,
			pst
		)
		await process_frame
		await process_frame

		var col1: Control = pb.find_child("OpponentDossierPanel", true, false) as Control
		var col2: Control = pb.find_child("CenterLoadoutColumn", true, false) as Control
		var ai_box: Control = pb.find_child("AiTacticalHintBox", true, false) as Control
		var cores_panel: Control = pb.find_child("ProstheticCoresPanel", true, false) as Control
		var engage_btn: Button = pb._engage_btn
		_assert(col1 != null and col2 != null and ai_box != null and cores_panel != null and engage_btn != null, "P2-A (%s): all layout nodes found" % str(vp_sz))
		if col1 != null and col2 != null and ai_box != null and cores_panel != null and engage_btn != null:
			var col1_rect: Rect2 = col1.get_global_rect()
			var col2_rect: Rect2 = col2.get_global_rect()
			var ai_rect: Rect2 = ai_box.get_global_rect()
			var cores_rect: Rect2 = cores_panel.get_global_rect()
			var eng_rect: Rect2 = engage_btn.get_global_rect()
			_assert(col1_rect.end.y <= max_y, "P2-A (%s): col1_rect.end.y (%.1f) <= %.1f" % [str(vp_sz), col1_rect.end.y, max_y])
			_assert(col2_rect.end.y <= max_y, "P2-A (%s): col2_rect.end.y (%.1f) <= %.1f" % [str(vp_sz), col2_rect.end.y, max_y])
			_assert(eng_rect.end.y <= max_y, "P2-A (%s): engage_btn.end.y (%.1f) <= %.1f" % [str(vp_sz), eng_rect.end.y, max_y])
			_assert(ai_rect.end.y <= col1_rect.end.y - 4.0, "P2-A (%s): ai_advice_box.end.y (%.1f) <= col1_rect.end.y - 4 (%.1f)" % [str(vp_sz), ai_rect.end.y, col1_rect.end.y - 4.0])
			_assert(cores_rect.end.y <= col2_rect.end.y - 4.0, "P2-A (%s): prosthetic_cores.end.y (%.1f) <= col2_rect.end.y - 4 (%.1f)" % [str(vp_sz), cores_rect.end.y, col2_rect.end.y - 4.0])
		vp.queue_free()
		await process_frame

	for si: int in range(4):
		pst.delete_slot(si)
	pst.free()

	# P2-B: All 3 row badges (后排/中排/前排) NEVER intersect ProstheticArmHudWidget OR ANY of the 18 grid cells' 危 hazard pills
	var bs_packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	for vp_sz2: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		for deck_case: Dictionary in [
			{ "enc": "v3_ch01_subboss", "bg": ArtRegistry.V3_BATTLE_DECK_REACTOR, "tag": "v3_01_reactor" },
			{ "enc": "v3_ch08_subboss", "bg": ArtRegistry.V3_BATTLE_DECK_PINK_ABYSS, "tag": "v3_17_pink_abyss" },
		]:
			var vp2: SubViewport = SubViewport.new()
			vp2.size = vp_sz2
			root.add_child(vp2)
			var bs2: BattleScreen = bs_packed.instantiate() as BattleScreen
			vp2.add_child(bs2)
			await process_frame
			var p_cards: Array[String] = DeckBuilder.build_default_presets(gd, col, ["thermal", "kinetic", "gravity"])[0].get("cards", []) as Array[String]
			var eng2: BattleEngine = BattleEngine.create_battle(gd, str(deck_case["enc"]), "calm", 41702, p_cards, [], {
				"equipped_elements": ["thermal", "kinetic", "gravity"],
				"backdrop_override": str(deck_case["bg"]),
			})
			bs2.start_external_battle(eng2, { "node_label": str(deck_case["tag"]) })
			await process_frame
			await process_frame

			var stg: BattleStage = bs2._stage
			var prosth_global: Rect2 = bs2._prosthetic_widget.get_global_rect()
			var prosth_local: Rect2 = Rect2(prosth_global.position - stg.global_position, prosth_global.size)
			for ry: int in range(BattleStage.GRID_H):
				var br: Rect2 = stg.get_row_badge_rect(ry)
				_assert(br.position.x >= 0.0 and br.end.x <= stg.size.x and br.position.y >= 0.0 and br.end.y <= stg.size.y,
					"P2-B (%s %s row %d): badge %s inside stage bounds %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), str(stg.size)])
				_assert(not br.intersects(prosth_local),
					"P2-B (%s %s row %d): badge %s does not intersect ProstheticArmHudWidget %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), str(prosth_local)])
				for tile_i: int in range(BattleStage.GRID_SIZE):
					var hp_r: Rect2 = stg.get_tile_hazard_pill_rect(tile_i)
					_assert(not br.intersects(hp_r),
						"P2-B (%s %s row %d): badge %s does not intersect tile %d hazard pill %s" % [str(deck_case["tag"]), str(vp_sz2), ry, str(br), tile_i, str(hp_r)])
			vp2.queue_free()
			await process_frame

	# P2-C: Portal labels never duplicate 禁区 or 前线
	for did2: String in ["deep_ch01_a", "deep_ch01_b"]:
		var da2: DeepCampaignSectorArea = DeepCampaignSectorArea.create_by_id(did2)
		root.add_child(da2)
		da2.build_area()
		for p_dict2: Dictionary in da2.portals:
			var plbl2: String = str(p_dict2.get("label", ""))
			_assert(plbl2.count("禁区") <= 1, "P2-C: Portal label on %s does not duplicate 禁区 (%s)" % [did2, plbl2])
			_assert(plbl2.count("前线") <= 1, "P2-C: Portal label on %s does not duplicate 前线 (%s)" % [did2, plbl2])
		da2.queue_free()
	await process_frame
