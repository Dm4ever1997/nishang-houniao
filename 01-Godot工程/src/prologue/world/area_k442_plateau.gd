class_name AreaK442Plateau
extends PrologueAreaBase

## 第十一章《长庚》· S1 Kepler-442b 长庚高原与观测台外垣（k442_plateau）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 硬科幻约束：K1V 长寿橙矮星低悬紫暮光（~1,196 ly、1.28g、233 K 岩石超级地球、周期固体潮），零天然卫星。
## 流程：K-7 高原着陆坪 → 林砚固体潮切变测绘点（三环透镜耦合规律线索，零字面序列）→
## 老陈 / 伊内斯 / 托马船员节点 → 强制战 K11-01 长庚守卫×2（奖励 tidal_lash）→
## 可选战 K11-O1 观测台回收机（奖励 gravity_crush）→ 观测台穹顶主闸（通往 k442_observatory）。


func _configure_area_meta() -> void:
	area_id = "k442_plateau"
	bg_path = "map/k442_plateau/background.png"
	# Stage 3 合图前优雅兜底：PrologueAreaBase 仅在 ResourceLoader.exists(bg_path) 为假时使用 fallback
	bg_fallback_path = "map/lhs_canyon/background.png"
	bg_fallback_tint = Color(0.92, 0.78, 0.90, 1.0)
	primary_light_pos = Vector2(1460.0, 440.0)
	primary_light_color = Color(0.86, 0.56, 0.92, 0.26)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("start", Vector2(300.0, 650.0))
	register_spawn("from_observatory", Vector2(1485.0, 500.0))


func _build_area_collisions() -> void:
	# 北侧岩石断崖与倾斜观测台外垣
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 420.0),
		Vector2(1630.0, 420.0), Vector2(1320.0, 435.0), Vector2(1140.0, 515.0),
		Vector2(940.0, 535.0), Vector2(760.0, 550.0), Vector2(600.0, 440.0),
		Vector2(380.0, 405.0), Vector2(125.0, 450.0), Vector2(0.0, 465.0),
	]))
	# 南侧固体潮裂谷与钢锚栈道护栏
	add_wall_polygon(PackedVector2Array([
		Vector2(120.0, 805.0), Vector2(540.0, 820.0), Vector2(780.0, 865.0),
		Vector2(1120.0, 795.0), Vector2(1300.0, 680.0), Vector2(1500.0, 600.0),
		Vector2(1920.0, 600.0), Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0),
		Vector2(0.0, 805.0),
	]))
	# 左侧玄武岩防风巨石
	add_wall_rect(Rect2(0.0, 465.0, 115.0, 340.0))
	# 右侧观测台穹顶外壁
	add_wall_rect(Rect2(1635.0, 420.0, 285.0, 180.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"K11-01H",
		Vector2(415.0, 575.0),
		"main",
		"K-7 高原着陆坪",
		"核查右臂核心潮汐感应与苗岚骨密度补剂",
		{ "hotspot_id": "K11-01H", "type": "k442_log", "dialogue_id": "d_k11_landing", "sets_flag": "ch11_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"K11-02H",
		Vector2(970.0, 625.0),
		"main",
		"固体潮切变测绘点",
		"与林砚读取 K1V 光谱与三环透镜耦合规律",
		{ "hotspot_id": "K11-02H", "type": "k442_log", "dialogue_id": "d_k11_survey", "sets_flag": "ch11_p1_survey" },
		100.0
	)
	register_marker_hotspot(
		"K11-03H",
		Vector2(1365.0, 520.0),
		"enemy",
		"长庚守卫×2",
		"长庚守卫×2",
		{ "hotspot_id": "K11-03H", "type": "k442_battle", "battle_id": "K11-01", "dialogue_id": "d_k11_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K11-04H",
		Vector2(475.0, 485.0),
		"enemy",
		"观测台回收机（可选）",
		"伏击：西侧岩棚后的原始批次观测台回收机（可选）",
		{ "hotspot_id": "K11-04H", "type": "k442_battle", "battle_id": "K11-O1", "dialogue_id": "d_k11_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K11-10H",
		Vector2(240.0, 565.0),
		"npc_chen.png",
		"老陈 · 百年钢锚遗迹",
		"与老陈检视被固体潮扯裂的百年钢锚",
		{ "hotspot_id": "K11-10H", "type": "k442_crew", "dialogue_id": "d_k11_chen_anchor", "sets_flag": "ch11_crew_chen" }
	)
	register_npc_hotspot(
		"K11-11H",
		Vector2(1170.0, 680.0),
		"npc_ines.png",
		"伊内斯 · 高原外廊",
		"与伊内斯评估长庚高原气候与宜居度",
		{ "hotspot_id": "K11-11H", "type": "k442_crew", "dialogue_id": "d_k11_ines", "sets_flag": "ch11_crew_ines" }
	)
	register_npc_hotspot(
		"K11-12H",
		Vector2(855.0, 710.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（初航队原始批号警戒机位置）",
		{ "hotspot_id": "K11-12H", "type": "k442_crew", "dialogue_id": "d_k11_toma", "sets_flag": "ch11_crew_toma" }
	)

	var to_obs: PrologueMapActor = PrologueMapActor.new()
	to_obs.setup_marker_only("K11-14H", "exit", "进入：环形引力观测台")
	add_actor("K11-14H", Vector2(1535.0, 480.0), to_obs)
	add_portal(
		"K11-14H",
		Vector2(1535.0, 480.0),
		"k442_observatory",
		"from_plateau",
		"进入：环形引力观测台",
		"right",
		"先核对着陆坪与固体潮测绘点，并击退外垣的长庚守卫解锁穹顶主闸",
		52.0,
		96.0,
		to_obs
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch11_p1_landing")
	var surv_done: bool = p_state.is_flag_true("ch11_p1_survey")
	var toma_done: bool = p_state.is_flag_true("ch11_crew_toma")
	var g_won: bool = p_state.is_battle_won("K11-01")
	var o_won: bool = p_state.is_battle_won("K11-O1")

	sync_hotspot_state("K11-01H", true, not land_done, true, "main")
	sync_hotspot_state("K11-02H", true, land_done and not surv_done, land_done, "main")

	var show_guards: bool = land_done and surv_done and not g_won
	sync_hotspot_state("K11-03H", show_guards, show_guards, show_guards, "enemy")

	var show_reclaimer: bool = land_done and toma_done and not o_won
	sync_hotspot_state("K11-04H", show_reclaimer, show_reclaimer, show_reclaimer, "enemy")

	sync_hotspot_state("K11-10H", true, not p_state.is_flag_true("ch11_crew_chen"), true, "npc")
	sync_hotspot_state("K11-11H", land_done, land_done and not p_state.is_flag_true("ch11_crew_ines"), land_done, "npc")
	sync_hotspot_state("K11-12H", land_done, land_done and not toma_done, land_done, "npc")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch11_p1_gate_open")
	set_portal_state("K11-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(415.0, 575.0)
	if not p_state.is_flag_true("ch11_p1_landing"):
		return Vector2(415.0, 575.0)
	if not p_state.is_flag_true("ch11_p1_survey"):
		return Vector2(970.0, 625.0)
	if not p_state.is_battle_won("K11-01"):
		return Vector2(1365.0, 520.0)
	return Vector2(1535.0, 480.0)
