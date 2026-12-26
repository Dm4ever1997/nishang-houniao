extends SceneTree

## 第一章《赤沙》· 电磁元素树（6 节点）无头测试
## 覆盖：skills.json 数据 / 校验、科技点与前置学习、存档往返、6 个节点在战斗核里的效果、
## 战斗桥传给引擎的 skills、技能树 UI 打开与学习。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_skills_save.json"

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


func _electro_engine(gd: GameData, skills: Array, seed_val: int) -> BattleEngine:
	return BattleEngine.create_battle(gd, "z1_riot_pair", "furnace", seed_val, [], [], { "weather_pool_override": "prologue_calm", "skills": skills })


func _prep_enemy(eng: BattleEngine) -> Dictionary:
	var st: BattleState = eng.state
	st.enemies[1]["alive"] = false
	var e0: Dictionary = st.enemies[0]
	e0["tile"] = 9
	e0["weak"] = ""
	e0["resist"] = ""
	e0["shield"] = 0
	e0["hp"] = 6000
	e0["statuses"] = {}
	st.player_tile = 7
	st.ep = 10
	st.current_element = "electromagnetic"
	st.current_weather_id = "calm"
	st.weather_overclock_id = ""
	return e0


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

	# ---------------- 1. 数据 ----------------
	assert_eq(pd.skills.size(), 6, "6 electromagnetic skills")
	assert_eq(pd.skill_order, ["static_sensitivity", "insulation", "magnetic_deflection", "field_awareness", "static_chain", "pulse_cannon"], "skill order")
	assert_eq(int(pd.get_skill("static_sensitivity").get("cost", 0)), 2, "static_sensitivity costs 2")
	assert_eq(int(pd.get_skill("insulation").get("cost", 0)), 3, "insulation costs 3")
	assert_eq(int(pd.get_skill("pulse_cannon").get("cost", 0)), 8, "pulse_cannon costs 8")
	assert_true((pd.get_skill("pulse_cannon").get("requires", []) as Array).has("static_chain"), "pulse_cannon requires static_chain")
	var total_cost: int = 0
	for sid: String in pd.skill_order:
		total_cost += int(pd.get_skill(sid).get("cost", 0))
	assert_eq(total_cost, 24, "all 6 skills total 24 points")

	# ---------------- 2. 状态：科技点 / 前置 / 学习 ----------------
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.set_prologue_data(pd)
	st.new_game(398001)
	assert_eq(st.skill_points, 0, "new game has 0 skill points")
	assert_eq(st.skills.size(), 0, "new game has no skills")
	st.add_skill_points(25)
	assert_eq(st.skill_points, 25, "skill points added")
	var r_no_req: Dictionary = st.learn_skill("insulation")
	assert_eq(str(r_no_req.get("reason", "")), "missing_requires", "insulation requires static_sensitivity first")
	assert_eq(st.skill_points, 25, "failed learn spends nothing")
	var r_ok: Dictionary = st.learn_skill("static_sensitivity")
	assert_true(bool(r_ok.get("ok", false)), "learn static_sensitivity ok")
	assert_eq(st.skill_points, 23, "static_sensitivity costs 2")
	assert_true(st.has_skill("static_sensitivity"), "has static_sensitivity")
	assert_eq(str(st.learn_skill("static_sensitivity").get("reason", "")), "already_learned", "cannot learn twice")
	assert_eq(st.learn_skill("pulse_cannon").get("reason", ""), "missing_requires", "pulse_cannon needs static_chain + insulation")
	for sid: String in ["insulation", "magnetic_deflection", "field_awareness", "static_chain", "pulse_cannon"]:
		var rr: Dictionary = st.learn_skill(sid)
		assert_true(bool(rr.get("ok", false)), "learn %s ok" % sid)
	assert_eq(st.skills.size(), 6, "all 6 skills learned")
	assert_eq(st.skill_points, 1, "25 - 24 = 1 point left")

	# 存档往返
	var saved: Dictionary = st.to_save_dict()
	assert_true((saved.get("skills", []) as Array).has("pulse_cannon"), "save carries skills")
	assert_eq(int(saved.get("skill_points", 0)), 1, "save carries skill_points")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	st2.set_prologue_data(pd)
	assert_true(st2.apply_save_dict(saved), "save round-trip applies")
	assert_eq(st2.skills.size(), 6, "round-trip keeps 6 skills")
	assert_eq(st2.skill_points, 1, "round-trip keeps skill_points")
	st2.free()

	# ---------------- 3. 引擎效果 ----------------
	# 绝缘 / 磁偏转
	var eng_a: BattleEngine = _electro_engine(gd, ["insulation", "magnetic_deflection"], 6410)
	assert_eq(eng_a.state.player_shield, 500, "insulation starts with 500 shield")
	assert_eq(eng_a.state.player_dodge, 1, "magnetic_deflection starts with 1 dodge")

	# 场感知：同样种子，手牌多 1 张
	var eng0: BattleEngine = _electro_engine(gd, [], 6411)
	var eng1: BattleEngine = _electro_engine(gd, ["field_awareness"], 6411)
	assert_eq(eng1.state.hand.size(), eng0.state.hand.size() + 1, "field_awareness draws 1 more card")

	# 静电感度：电荷 2 层时 250 * (1 + 2*1.30) = 900；无技能时 250 * 1.60 = 400
	var eng_b0: BattleEngine = _electro_engine(gd, [], 6420)
	var e_b0: Dictionary = _prep_enemy(eng_b0)
	e_b0["statuses"] = { "charge": { "value": 2, "turns": 4 } }
	var c_b0: CardInstance = eng_b0._create_card_instance("static_needle", [], eng_b0.state.hand)
	eng_b0.play_card(c_b0.instance_id, { "enemy_uid": int(e_b0.get("uid", -1)) })
	assert_eq(6000 - int(e_b0.get("hp", 0)), 400, "no skill: charge 2 -> 250 * 1.6 = 400")

	var eng_b1: BattleEngine = _electro_engine(gd, ["static_sensitivity"], 6420)
	var e_b1: Dictionary = _prep_enemy(eng_b1)
	e_b1["statuses"] = { "charge": { "value": 2, "turns": 4 } }
	var c_b1: CardInstance = eng_b1._create_card_instance("static_needle", [], eng_b1.state.hand)
	eng_b1.play_card(c_b1.instance_id, { "enemy_uid": int(e_b1.get("uid", -1)) })
	assert_eq(6000 - int(e_b1.get("hp", 0)), 900, "static_sensitivity: charge 2 -> 250 * (1 + 2*1.3) = 900")

	# 静电链：相邻敌人也叠 1 层电荷
	var eng_c0: BattleEngine = _electro_engine(gd, ["static_sensitivity", "static_chain"], 6430)
	_prep_enemy(eng_c0)
	var st_c0: BattleState = eng_c0.state
	st_c0.enemies[1]["alive"] = true
	var e_c0: Dictionary = st_c0.enemies[0]
	var e_c1: Dictionary = st_c0.enemies[1]
	e_c0["tile"] = 9
	e_c1["tile"] = 10
	e_c0["hp"] = 6000
	e_c0["shield"] = 0
	e_c0["statuses"] = {}
	e_c1["hp"] = 6000
	e_c1["shield"] = 0
	e_c1["statuses"] = {}
	st_c0.current_element = "electromagnetic"
	st_c0.ep = 10
	st_c0.current_weather_id = "calm"
	var c_c0: CardInstance = eng_c0._create_card_instance("static_needle", [], st_c0.hand)
	eng_c0.play_card(c_c0.instance_id, { "enemy_uid": int(e_c0.get("uid", -1)) })
	assert_true((e_c1.get("statuses", {}) as Dictionary).has("charge"), "static_chain stacks charge on adjacent enemy")
	assert_eq(int((e_c1.get("statuses", {}) as Dictionary)["charge"].get("value", 0)), 1, "adjacent enemy gets 1 charge")
	assert_eq(e_c0["statuses"].get("charge", {}).get("value", 0), 2, "hit enemy gets 1 charge + 1 from trait")

	var eng_c1: BattleEngine = _electro_engine(gd, [], 6430)
	_prep_enemy(eng_c1)
	var st_c1: BattleState = eng_c1.state
	st_c1.enemies[1]["alive"] = true
	var e_c2: Dictionary = st_c1.enemies[0]
	var e_c3: Dictionary = st_c1.enemies[1]
	e_c2["tile"] = 9
	e_c3["tile"] = 10
	e_c2["hp"] = 6000
	e_c2["shield"] = 0
	e_c2["statuses"] = {}
	e_c3["hp"] = 6000
	e_c3["shield"] = 0
	e_c3["statuses"] = {}
	st_c1.current_element = "electromagnetic"
	st_c1.ep = 10
	st_c1.current_weather_id = "calm"
	var c_c1: CardInstance = eng_c1._create_card_instance("static_needle", [], st_c1.hand)
	eng_c1.play_card(c_c1.instance_id, { "enemy_uid": int(e_c2.get("uid", -1)) })
	assert_eq((e_c3.get("statuses", {}) as Dictionary).has("charge"), false, "without static_chain adjacent enemy gets no charge")

	# 脉冲炮：电磁牌伤害 +20%（牌先叠 1 层电荷 → 250 * (1 + 0.30 + 0.20) = 375）
	var eng_d: BattleEngine = _electro_engine(gd, ["pulse_cannon"], 6440)
	var e_d: Dictionary = _prep_enemy(eng_d)
	var c_d: CardInstance = eng_d._create_card_instance("static_needle", [], eng_d.state.hand)
	eng_d.play_card(c_d.instance_id, { "enemy_uid": int(e_d.get("uid", -1)) })
	assert_eq(6000 - int(e_d.get("hp", 0)), 375, "pulse_cannon: static_needle 250 * (1 + 0.30 charge + 0.20) = 375")

	# ---------------- 4. 主场景：T 打开元素树 / 学习 / 桥接传 skills ----------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame
	main_node.apply_stage_preset("mars_skills")
	await process_frame
	assert_eq(main_node.p_state.skill_points, 9, "preset gives 9 skill points")
	main_node._open_skill_tree()
	await process_frame
	assert_true(main_node.skill_tree.visible, "skill tree opens")
	assert_true(main_node._is_any_modal_open(), "skill tree counts as a modal")
	assert_eq(main_node.skill_tree._list.get_child_count(), 6, "6 skill rows shown")
	var before_count: int = main_node.p_state.skill_points
	main_node.skill_tree._on_learn_pressed("static_sensitivity")
	await process_frame
	assert_true(main_node.p_state.has_skill("static_sensitivity"), "UI learn adds the skill")
	assert_eq(main_node.p_state.skill_points, before_count - 2, "UI learn spends points")
	main_node.skill_tree._on_close_pressed()
	await process_frame
	assert_eq(main_node.skill_tree.visible, false, "skill tree closes")
	assert_eq(main_node._is_any_modal_open(), false, "modal state cleared")
	var req: Dictionary = main_node.battle_bridge.build_battle_request("M2-01", main_node.p_state, main_node.p_data)
	var skills_in: Array = (req.get("battle_opts", {}) as Dictionary).get("skills", []) as Array
	assert_true(skills_in.has("static_sensitivity"), "battle request carries learned skills")
	var eng2: BattleEngine = main_node.battle_bridge.create_headless_engine("M2-01", main_node.p_state, main_node.p_data, gd)
	assert_true(eng2 != null and eng2.state.has_skill("static_sensitivity"), "headless engine gets learned skills")
	main_node.queue_free()
	await process_frame
	st.free()
