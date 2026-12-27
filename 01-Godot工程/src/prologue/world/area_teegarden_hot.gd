class_name AreaTeegardenHot
extends PrologueAreaBase

## 第五章《灼缘》· S1 蒂加登星 b 热边荒原与遮阳镜阵（teegarden_hot）
## K-7 阴影停泊带 → 地热裂隙勘测点（林砚外勤地质温度梯度读数）→ 遮阳镜阵 →
## 老陈检修点 / 伊内斯热浪凉茶 / 托马校准防热面罩 →
## 强制战 T5-01 热边巡游机×2（奖励散热片 heat_sink）→
## 可选战 T5-O1 过热回收机（裂隙区，奖励日冕炉模块 solar_furnace）→
## 旧热力站入口（通往 teegarden_station）。


func _configure_area_meta() -> void:
	area_id = "teegarden_hot"
	bg_path = "map/teegarden_hot/background.png"
	bg_fallback_path = "map/m1_utopia/background.png"
	bg_fallback_tint = Color(0.95, 0.72, 0.60, 1.0)
	primary_light_pos = Vector2(1060.0, 410.0)
	primary_light_color = Color(1.0, 0.56, 0.28, 0.28)
	primary_light_radius = 680.0
	particle_mode = "sparks"

	register_spawn("start", Vector2(290.0, 755.0))
	register_spawn("from_station", Vector2(1545.0, 665.0))


func _build_area_collisions() -> void:
	# 北侧玄武岩热边脊线、巨型金属遮阳镜阵基座与热力站外墙（保留右侧入口 1575..1710, 560..720）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 412.0),
		Vector2(1470.0, 422.0), Vector2(1130.0, 444.0), Vector2(800.0, 458.0),
		Vector2(460.0, 482.0), Vector2(185.0, 558.0), Vector2(0.0, 622.0),
	]))
	# 左侧玄武岩裂谷断崖
	add_wall_rect(Rect2(0.0, 622.0, 92.0, 458.0))
	# 右侧热力站隔热护墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1720.0, 412.0), Vector2(1920.0, 412.0),
		Vector2(1920.0, 1080.0), Vector2(1685.0, 1080.0),
		Vector2(1708.0, 730.0),
	]))
	# 底部热边裂谷护栏
	add_wall_rect(Rect2(92.0, 1028.0, 1593.0, 52.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	# T5-01 K-7 阴影停泊带
	var landing: PrologueMapActor = PrologueMapActor.new()
	landing.setup_marker_only("T5-01", "main", "K-7 阴影停泊带")
	add_actor("T5-01", Vector2(315.0, 640.0), landing)
	add_interactable("T5-01", Vector2(315.0, 640.0), 100.0, "interact", "核查 K-7 阴影带热载与冷却读数", { "hotspot_id": "T5-01", "type": "teegarden_log", "dialogue_id": "d_t5_landing", "sets_flag": "ch5_h1_landing" }, landing)

	# T5-02 干裂玄武岩地热裂隙（林砚外勤地质温度梯度读数）
	var fissure: PrologueMapActor = PrologueMapActor.new()
	fissure.setup_marker_only("T5-02", "main", "地热裂隙勘测点")
	add_actor("T5-02", Vector2(735.0, 555.0), fissure)
	add_interactable("T5-02", Vector2(735.0, 555.0), 98.0, "interact", "与林砚测绘玄武岩地热裂隙", { "hotspot_id": "T5-02", "type": "teegarden_log", "dialogue_id": "d_t5_fissure", "sets_flag": "ch5_h1_fissure" }, fissure)

	# T5-03 遮阳镜阵
	var mirrors: PrologueMapActor = PrologueMapActor.new()
	mirrors.setup_marker_only("T5-03", "main", "旧遮阳镜阵")
	add_actor("T5-03", Vector2(1070.0, 560.0), mirrors)
	add_interactable("T5-03", Vector2(1070.0, 560.0), 100.0, "interact", "检查荒原金属遮阳镜阵", { "hotspot_id": "T5-03", "type": "teegarden_log", "dialogue_id": "d_t5_mirrors", "sets_flag": "ch5_h1_mirrors" }, mirrors)

	# T5-04 强制战斗 T5-01：热边巡游机×2
	var patrols: PrologueMapActor = PrologueMapActor.new()
	patrols.setup_marker_only("T5-04", "enemy", "热边巡游机×2")
	patrols.visible = false
	add_actor("T5-04", Vector2(1345.0, 725.0), patrols)
	add_interactable("T5-04", Vector2(1345.0, 725.0), 115.0, "proximity", "热边巡游机×2", { "hotspot_id": "T5-04", "type": "teegarden_battle", "battle_id": "T5-01", "dialogue_id": "d_t5_patrols_pre" }, patrols)

	# T5-05 可选战斗 T5-O1：过热回收机（奖励日冕炉 solar_furnace）
	var recycler: PrologueMapActor = PrologueMapActor.new()
	recycler.setup_marker_only("T5-05", "enemy", "过热回收机（可选）")
	recycler.visible = false
	add_actor("T5-05", Vector2(695.0, 910.0), recycler)
	add_interactable("T5-05", Vector2(695.0, 910.0), 100.0, "interact", "拦截：裂隙区过热回收机（可选）", { "hotspot_id": "T5-05", "type": "teegarden_battle", "battle_id": "T5-O1", "dialogue_id": "d_t5_recycler_pre" }, recycler)

	# T5-10 老陈（热站外管检修点）
	var chen: PrologueMapActor = PrologueMapActor.new()
	chen.setup_npc_sheet("T5-10", "npc_chen.png", 2, 1, 96, 128, 118, "npc", "老陈")
	add_actor("T5-10", Vector2(475.0, 655.0), chen)
	add_interactable("T5-10", Vector2(475.0, 655.0), 90.0, "interact", "与老陈交谈（热站外管）", { "hotspot_id": "T5-10", "type": "teegarden_crew", "dialogue_id": "d_t5_chen", "sets_flag": "ch5_crew_chen" }, chen)

	# T5-11 伊内斯（水壶与热浪凉茶盐片）
	var ines: PrologueMapActor = PrologueMapActor.new()
	ines.setup_npc_sheet("T5-11", "npc_ines.png", 2, 1, 96, 128, 118, "npc", "伊内斯")
	add_actor("T5-11", Vector2(245.0, 835.0), ines)
	add_interactable("T5-11", Vector2(245.0, 835.0), 90.0, "interact", "与伊内斯交谈（凉茶与盐片）", { "hotspot_id": "T5-11", "type": "teegarden_crew", "dialogue_id": "d_t5_ines", "sets_flag": "ch5_crew_ines" }, ines)

	# T5-12 托马（校准防热面罩 + 警戒过热回收机）
	var toma: PrologueMapActor = PrologueMapActor.new()
	toma.setup_npc_sheet("T5-12", "npc_toma.png", 2, 1, 96, 128, 118, "npc", "托马")
	add_actor("T5-12", Vector2(895.0, 815.0), toma)
	add_interactable("T5-12", Vector2(895.0, 815.0), 90.0, "interact", "与托马交谈（防热面罩与警戒）", { "hotspot_id": "T5-12", "type": "teegarden_crew", "dialogue_id": "d_t5_toma", "sets_flag": "ch5_crew_toma" }, toma)

	# T5-13 采集点：旧冷却线圈
	var g_coil: PrologueMapActor = PrologueMapActor.new()
	g_coil.setup_marker_only("T5-13", "clue", "旧散热线圈")
	add_actor("T5-13", Vector2(1155.0, 895.0), g_coil)
	add_interactable("T5-13", Vector2(1155.0, 895.0), 85.0, "interact", "拾取：电磁线圈", { "hotspot_id": "T5-13", "type": "teegarden_gather", "resource_id": "coil", "amount": 1 }, g_coil)

	# T5-14 右侧旧热力站入口 → teegarden_station
	var to_station: PrologueMapActor = PrologueMapActor.new()
	to_station.setup_marker_only("T5-14", "exit", "进入：旧热力站 T-1")
	add_actor("T5-14", Vector2(1625.0, 645.0), to_station)
	add_portal(
		"T5-14",
		Vector2(1625.0, 645.0),
		"teegarden_station",
		"from_hot",
		"进入：旧热力站 T-1",
		"right",
		"先完成热边勘测并击退热边巡游机，解除热力站外闸封锁",
		52.0,
		96.0,
		to_station
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch5_h1_landing")
	var fiss_done: bool = p_state.is_flag_true("ch5_h1_fissure")
	var mir_done: bool = p_state.is_flag_true("ch5_h1_mirrors")
	var p1_won: bool = p_state.is_battle_won("T5-01")
	var o1_won: bool = p_state.is_battle_won("T5-O1")
	var toma_done: bool = p_state.is_flag_true("ch5_crew_toma")

	var a_land: PrologueMapActor = get_actor("T5-01")
	if a_land != null:
		a_land.set_marker_state(not land_done, "main")
	set_interactable_active("T5-01", true)

	var a_fiss: PrologueMapActor = get_actor("T5-02")
	if a_fiss != null:
		a_fiss.set_marker_state(land_done and not fiss_done, "main")
	set_interactable_active("T5-02", land_done)

	var a_mir: PrologueMapActor = get_actor("T5-03")
	if a_mir != null:
		a_mir.set_marker_state(fiss_done and not mir_done, "main")
	set_interactable_active("T5-03", land_done)

	# 强制战 T5-01：完成停泊带与裂隙勘测后挡在热力站入口前
	var show_patrols: bool = land_done and fiss_done and not p1_won
	var a_pat: PrologueMapActor = get_actor("T5-04")
	if a_pat != null:
		a_pat.visible = show_patrols
		a_pat.set_marker_state(show_patrols, "enemy")
	set_interactable_active("T5-04", show_patrols)

	# 可选战 T5-O1：和托马确认过热回收机踪迹后出现
	var show_rec: bool = land_done and toma_done and not o1_won
	var a_rc: PrologueMapActor = get_actor("T5-05")
	if a_rc != null:
		a_rc.visible = show_rec
		a_rc.set_marker_state(show_rec, "enemy")
	set_interactable_active("T5-05", show_rec)

	for cs in [
		["T5-10", true, "ch5_crew_chen"],
		["T5-11", true, "ch5_crew_ines"],
		["T5-12", land_done, "ch5_crew_toma"],
	]:
		var cid: String = str(cs[0])
		var vis: bool = bool(cs[1])
		var done: bool = p_state.is_flag_true(str(cs[2]))
		var ca: PrologueMapActor = get_actor(cid)
		if ca != null:
			ca.visible = vis
			ca.set_marker_state(vis and not done, "npc")
		set_interactable_active(cid, vis)

	var gathered: bool = p_state.is_flag_true("gathered_T5-13")
	set_interactable_active("T5-13", not gathered)
	var g_act: PrologueMapActor = get_actor("T5-13")
	if g_act != null:
		g_act.set_marker_state(not gathered, "clue")

	var gate_ready: bool = p1_won or p_state.is_flag_true("ch5_h1_gate_open")
	set_portal_state("T5-14", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(315.0, 640.0)
	if not p_state.is_flag_true("ch5_h1_landing"):
		return Vector2(315.0, 640.0)
	if not p_state.is_flag_true("ch5_h1_fissure"):
		return Vector2(735.0, 555.0)
	if not p_state.is_battle_won("T5-01"):
		return Vector2(1345.0, 725.0)
	return Vector2(1625.0, 645.0)
