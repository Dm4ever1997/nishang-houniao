extends SceneTree

## 第一章《赤沙》· S2 水手谷 · 阿瑞斯-1 无头测试
## 覆盖：S1 出口 → S2 入口、气闸、园丁、日志/温室/简报、电磁锁（未解锁前不可切）、
## 维护机战斗（沙暴变体 + 火星星象池）、解锁电磁、S2 收尾、存档往返。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_s2_save.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
	UnitToken.clear_shared_mesh()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func assert_true(cond: bool, label: String) -> void:
	assert_eq(cond, true, label)


func _cleanup_save() -> void:
	for p: String in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _drain_dialogue(main_node: PrologueMain, max_steps: int = 40) -> void:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			break
		main_node.dialogue_box.advance_or_skip()
		await process_frame


func _run_all() -> void:
	await process_frame
	_cleanup_save()
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core data loads")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "data loads without validation errors (%s)" % str(pd_res.get("errors", [])))
	var pd: PrologueData = pd_res.get("data") as PrologueData
	if pd == null:
		return

	# ---------------- 1. S2 数据 ----------------
	assert_true(pd.areas.has("m2_valles"), "m2_valles area exists")
	var m2: Dictionary = pd.get_area("m2_valles")
	assert_eq(str(m2.get("name", "")), "火星 · 水手谷 · 阿瑞斯-1", "S2 display name")
	assert_eq((m2.get("hotspots", []) as Array).size(), 16, "m2_valles has 16 hotspots (incl. workbench + 4 gather nodes)")
	assert_true(pd.battles.has("M2-01"), "M2-01 battle exists")
	var b2: Dictionary = pd.get_battle("M2-01")
	assert_eq(str(b2.get("encounter_id", "")), "m2_maintenance", "M2-01 encounter id")
	assert_eq(str((b2.get("battle_opts", {}) as Dictionary).get("weather_pool_override", "")), "mars_pool", "M2-01 uses mars_pool")
	assert_true(bool((b2.get("battle_opts", {}) as Dictionary).get("sandstorm", false)), "M2-01 enables sandstorm variant")
	assert_true(gd.enemies.has("mars_maintenance"), "mars_maintenance enemy exists")
	var mt: Dictionary = gd.get_enemy("mars_maintenance")
	assert_eq(str(mt.get("weak", "")), "electromagnetic", "maintenance weak to electromagnetic")
	assert_eq(int(mt.get("hp", 0)), 4000, "maintenance hp 4000")
	assert_true(pd.get_dialogue("d_m2_gardener").size() > 0, "gardener dialogue exists")
	assert_true(pd.get_dialogue("d_m2_coil").size() > 0, "coil unlock dialogue exists")
	# 2026-12-25 晚 新口径：417 一行不是“第二批”，园丁质疑“还没到时间”；火星终端给出 12 颗宜居名单
	var gardener_nodes: Array = pd.get_dialogue("d_m2_gardener").get("nodes", []) as Array
	assert_true(str((gardener_nodes[0] as Dictionary).get("text", "")).contains("还没到时间"), "gardener questions the timing instead of calling them second batch")
	assert_true(str((pd.get_dialogue("d_m2_briefing").get("nodes", []) as Array)[0].get("text", "")).contains("宜居星球"), "Mars terminal gives the habitable-planet list")
	var raw_dialogue_file: String = FileAccess.get_file_as_string("res://data/prologue/dialogues.json")
	assert_eq(raw_dialogue_file.contains("第二批"), false, "no 'second batch' wording left in the Mars chapter")

	# S1 -> S2 出口
	var m1: Dictionary = pd.get_area("m1_utopia")
	var has_exit: bool = false
	for e: Variant in (m1.get("exits", []) as Array):
		if str((e as Dictionary).get("target_area", "")) == "m2_valles":
			has_exit = true
	assert_true(has_exit, "m1_utopia has exit to m2_valles")

	# ---------------- 2. S2 区域场景 ----------------
	var s2_scene: PackedScene = load("res://src/prologue/scenes/areas/m2_valles.tscn") as PackedScene
	assert_true(s2_scene != null, "m2_valles.tscn loads")
	if s2_scene != null:
		var a: PrologueAreaBase = s2_scene.instantiate() as PrologueAreaBase
		root.add_child(a)
		await process_frame
		assert_eq(a.area_id, "m2_valles", "area_id m2_valles")
		assert_true(a.get_collision_polygon_count() >= 4, "m2 collisions exist")
		assert_true(a.get_actor("M2-01") != null and a.get_actor("M2-02") != null and a.get_actor("M2-05") != null, "S2 actors exist")
		assert_true(a.get_background_texture() != null, "S2 background loads")
		a.queue_free()
		await process_frame

	# ---------------- 3. 主场景：S1 完成 → S2 ----------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	main_node.p_state.new_game(398001)
	main_node.p_state.set_flag("prologue_complete", true)
	main_node.p_state.set_flag("mars_chapter_started", true)
	main_node.p_state.set_flag("m1_intro_shown", true)
	main_node.p_state.set_flag("m1_gear_fixed", true)
	main_node.p_state.set_flag("m1_intake_fixed", true)
	main_node.p_state.set_flag("m1_ice_fixed", true)
	main_node.p_state.set_flag("m1_antenna_found", true)
	main_node.p_state.set_flag("m1_s1_complete", true)
	main_node.p_state.record_battle_result("M1-01", "victory")
	main_node._enter_gameplay_area("m1_utopia", "start")
	await process_frame
	main_node._handle_hotspot("M1-08", { "type": "exit", "target_area": "m2_valles", "target_spawn": "from_m1" })
	await process_frame
	await process_frame
	assert_eq(main_node.p_state.current_area, "m2_valles", "S1 exit enters m2_valles")
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_intro_shown"), "S2 intro dialogue shown")

	# 电磁在解锁前不可用
	var req: Dictionary = main_node.battle_bridge.build_battle_request("M2-01", main_node.p_state, main_node.p_data)
	var locked_arr: Array = (req.get("battle_opts", {}) as Dictionary).get("locked_elements", []) as Array
	assert_true(locked_arr.has("electromagnetic"), "electromagnetic in locked_elements before unlock")

	# ---------------- 4. 气闸 / 园丁 / 日志 / 温室 / 简报 ----------------
	main_node._handle_hotspot("M2-01", { "type": "mars_airlock", "dialogue_id": "d_m2_airlock" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_airlock_open"), "airlock opened")

	main_node._handle_hotspot("M2-02", { "type": "mars_gardener", "dialogue_id": "d_m2_gardener" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_gardener_met"), "gardener met")

	main_node._handle_hotspot("M2-03", { "type": "mars_log", "dialogue_id": "d_m2_logs" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_logs_read"), "logs read")

	main_node._handle_hotspot("M2-04", { "type": "mars_log", "dialogue_id": "d_m2_greenhouse" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_greenhouse_seen"), "greenhouse seen")

	main_node._handle_hotspot("M2-07", { "type": "mars_log", "dialogue_id": "d_m2_briefing" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_briefing_read"), "briefing read")

	# ---------------- 5. 维护机战斗 ----------------
	var eng: BattleEngine = main_node.battle_bridge.create_headless_engine("M2-01", main_node.p_state, main_node.p_data, main_node.gd)
	assert_true(eng != null, "M2-01 headless engine created")
	if eng != null:
		assert_eq(eng.state.enemies.size(), 1, "M2-01 has 1 maintenance unit")
		assert_eq(str(eng.state.enemies[0].get("enemy_id", "")), "mars_maintenance", "M2-01 enemy is mars_maintenance")
		assert_true(eng.state.sandstorm_enabled, "M2-01 has sandstorm enabled")
		assert_true(eng.state.locked_elements.has("electromagnetic"), "electromagnetic locked before coil")

	main_node._handle_hotspot("M2-06", { "type": "mars_battle", "battle_id": "M2-01", "dialogue_id": "d_m2_gardener_2" })
	await process_frame
	await _drain_dialogue(main_node)
	var wait_frames: int = 0
	while main_node.battle_bridge.get_active_screen() == null and wait_frames < 90:
		await process_frame
		wait_frames += 1
	var scr: BattleScreen = main_node.battle_bridge.get_active_screen()
	assert_true(scr != null, "M2-01 battle launched")
	if scr != null:
		for e: Dictionary in scr.engine.state.enemies:
			e["hp"] = 0
			e["alive"] = false
		scr.engine._check_battle_end()
		scr._check_result_modal()
		wait_frames = 0
		while not main_node.dialogue_box.is_dialogue_open() and wait_frames < 90:
			await process_frame
			wait_frames += 1
		await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_battle_won("M2-01"), "M2-01 victory recorded")
	assert_true(main_node.p_state.get_deck_copy().any(func(d: Dictionary) -> bool: return str(d.get("card_id", "")) == "emp_cannon"), "M2-01 rewards emp_cannon")

	# ---------------- 6. 电磁解锁 ----------------
	main_node._handle_hotspot("M2-05", { "type": "mars_unlock_em", "dialogue_id": "d_m2_coil" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_em_unlocked"), "electromagnetic unlocked after coil")
	var req2: Dictionary = main_node.battle_bridge.build_battle_request("M2-01", main_node.p_state, main_node.p_data)
	var locked2: Array = (req2.get("battle_opts", {}) as Dictionary).get("locked_elements", []) as Array
	assert_true(not locked2.has("electromagnetic"), "electromagnetic no longer locked after coil")

	# 已解锁后可切到电磁
	main_node._start_prologue_battle("M2-01")
	wait_frames = 0
	while main_node.battle_bridge.get_active_screen() == null and wait_frames < 90:
		await process_frame
		wait_frames += 1
	var scr2: BattleScreen = main_node.battle_bridge.get_active_screen()
	assert_true(scr2 != null, "M2-01 relaunched for element check")
	if scr2 != null:
		scr2.engine.state.ep = 4
		assert_eq(bool(scr2.engine.shift_element("electromagnetic").get("ok", false)), true, "can shift to electromagnetic after unlock")
		for e: Dictionary in scr2.engine.state.enemies:
			e["hp"] = 0
			e["alive"] = false
		scr2.engine._check_battle_end()
		scr2._check_result_modal()
		wait_frames = 0
		while not main_node.dialogue_box.is_dialogue_open() and wait_frames < 90:
			await process_frame
			wait_frames += 1
		await _drain_dialogue(main_node)

	# ---------------- 7. S2 收尾 + 存档 ----------------
	main_node._handle_hotspot("M2-08", { "type": "mars_s2_finish", "dialogue_id": "d_m2_s2_end" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m2_s2_complete"), "S2 complete flag set")
	var saved: Dictionary = main_node.p_state.to_save_dict()
	assert_eq(str(saved.get("current_area", "")), "m2_valles", "save carries m2_valles")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(main_node.gd)
	st2.set_prologue_data(main_node.p_data)
	assert_true(st2.apply_save_dict(saved), "S2 save round-trip applies")
	assert_true(st2.is_flag_true("m2_em_unlocked"), "round-trip keeps m2_em_unlocked")
	st2.free()

	main_node.queue_free()
	await process_frame
	await process_frame
