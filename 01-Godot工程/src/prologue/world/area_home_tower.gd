class_name AreaHomeTower
extends PrologueAreaBase

## 第十四章《候鸟》· S2/S3/S4 守巢者塔 · 迁徙门广场（home_tower）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / sync_hotspot_state。
## 流程：守巢者试炼 Boss H14-BOSS-KEEPER（无敌意七系观测，战后弹出门槛问答：伪选项拒开、选「带所有人走」停战赠予 nest）→
## 主谜题：迁徙信标三环控制台（64 态唯一解，将门切至全体通道）→ 312 最后影像收束终端 →
## 迁徙巨门启动台（s4_decision，播放 6 格终章动态漫《候鸟归巢》→ 展开 GrandFinaleOverlay 真结局与 8 人船员尾声！）。


func _configure_area_meta() -> void:
	area_id = "home_tower"
	bg_path = "map/home_tower/background.png"
	bg_fallback_path = "map/k442_observatory/background.png"
	bg_fallback_tint = Color(0.92, 1.04, 1.00, 1.0)
	primary_light_pos = Vector2(1360.0, 340.0)
	primary_light_color = Color(0.98, 0.88, 0.56, 0.32)
	primary_light_radius = 820.0
	particle_mode = "warm_dust"

	register_spawn("from_coast", Vector2(360.0, 610.0))
	register_spawn("start", Vector2(360.0, 610.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧守巢者塔基座与三环信标控制台
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 445.0),
		Vector2(1740.0, 445.0), Vector2(1280.0, 420.0), Vector2(860.0, 425.0),
		Vector2(540.0, 495.0), Vector2(240.0, 515.0), Vector2(0.0, 535.0),
	]))
	# 南侧白石圆环广场护栏
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 815.0), Vector2(440.0, 860.0), Vector2(980.0, 885.0),
		Vector2(1540.0, 855.0), Vector2(1760.0, 750.0), Vector2(1920.0, 730.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	add_wall_rect(Rect2(0.0, 520.0, 210.0, 305.0))
	add_wall_rect(Rect2(1720.0, 445.0, 200.0, 295.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# 0. 返回古石桥与海岸
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("H14T-00", "exit", "返回：归巢海岸 · 白色森林")
	add_actor("H14T-00", Vector2(275.0, 610.0), back_mark)
	add_portal("H14T-00", Vector2(275.0, 610.0), "home_coast", "from_tower", "返回：归巢海岸 · 白色森林", "left", "", 52.0, 96.0, back_mark)

	# 1. 守巢者试炼 Boss（H14-BOSS-KEEPER）
	register_marker_hotspot(
		"H14T-01",
		Vector2(690.0, 620.0),
		"enemy",
		"守巢者（七系试炼）",
		"接受上一代候鸟守门构装体的七系观测试炼",
		{ "hotspot_id": "H14T-01", "type": "h14_battle", "battle_id": "H14-BOSS-KEEPER", "dialogue_id": "d_h14_keeper_pre" },
		120.0,
		"interact"
	)

	# 2. 主谜题：迁徙信标三环控制台（64 态唯一解）
	register_marker_hotspot(
		"H14T-02",
		Vector2(955.0, 595.0),
		"main",
		"迁徙信标三环控制台",
		"配平全体通道、无删名册与静区相位锁，将门切至允许所有人",
		{ "hotspot_id": "H14T-02", "type": "h14_beacon_puzzle", "dialogue_id": "d_h14_puzzle_intro" },
		105.0,
		"interact",
		false
	)

	# 3. 312 最后影像收束终端
	register_marker_hotspot(
		"H14T-03",
		Vector2(1170.0, 665.0),
		"main",
		"312 最后核心影像",
		"播放父亲顾长明封存在逆熵核心里的最后一段遗言",
		{ "hotspot_id": "H14T-03", "type": "h14_312_echo", "dialogue_id": "d_h14_312_echo" },
		105.0,
		"interact",
		false
	)

	# 4. S4 迁徙巨门启动台
	register_marker_hotspot(
		"H14T-04",
		Vector2(1415.0, 615.0),
		"main",
		"相位迁徙巨门启动台",
		"以逆熵核心锚定巨门十二小时，迎接夜城所有人走进归巢",
		{ "hotspot_id": "H14T-04", "type": "h14_gate_launch", "dialogue_id": "d_h14_gate_launch" },
		110.0,
		"interact",
		false
	)

	# 5. 418 《名字簿》门边位
	register_npc_hotspot(
		"H14T-10",
		Vector2(1305.0, 765.0),
		"npc_418.png",
		"418 · 门边《名字簿》",
		"与 418 核对即将念出的夜城完整名册",
		{ "hotspot_id": "H14T-10", "type": "h14_log", "dialogue_id": "d_h14_epilogue_418", "sets_flag": "ch14_crew_418" },
		2,
		1,
		92.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var trial_accepted: bool = p_state.is_flag_true("ch14_keeper_accepted")
	var beacon_solved: bool = p_state.is_flag_true("ch14_beacon_solved")
	var echo_done: bool = p_state.is_flag_true("ch14_312_echo_done")
	var ending_done: bool = p_state.is_flag_true("ending_migrant")

	set_portal_state("H14T-00", true)
	sync_hotspot_state("H14T-01", not trial_accepted, not trial_accepted, not trial_accepted, "enemy")
	sync_hotspot_state("H14T-02", trial_accepted, trial_accepted and not beacon_solved, trial_accepted, "main")
	sync_hotspot_state("H14T-03", beacon_solved, beacon_solved and not echo_done, beacon_solved, "main")
	sync_hotspot_state("H14T-04", echo_done, echo_done and not ending_done, echo_done, "main")
	sync_hotspot_state("H14T-10", beacon_solved, false, beacon_solved, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(690.0, 620.0)
	if not p_state.is_flag_true("ch14_keeper_accepted"):
		return Vector2(690.0, 620.0)
	if not p_state.is_flag_true("ch14_beacon_solved"):
		return Vector2(955.0, 595.0)
	if not p_state.is_flag_true("ch14_312_echo_done"):
		return Vector2(1170.0, 665.0)
	return Vector2(1415.0, 615.0)
