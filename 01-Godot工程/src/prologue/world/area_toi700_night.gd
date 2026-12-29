class_name AreaToi700Night
extends PrologueAreaBase

## 第八章《长夜》· S1 TOI-700 d 永夜冰海与风塔群（toi700_night）
## 复用 PrologueAreaBase 本体辅助方法：register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：K-7 冰脊停泊坪 → 极夜气象风标（林砚环流切变梯度与涡轮耦合规律）→ 冻裂冰海观测崖（伊内斯 20% 否决）→
## 风塔旧信标（7 初现 13 槽位校验异常）→ 托马船员节点 →
## 强制战 N8-01 夜航守卫×2（奖励极光冲刺 aurora_dash）→ 可选战 N8-O1 风带回收机（奖励风带连击 gale_combo）→
## 风带发电站防风闸门（通往 toi700_tower）。


func _configure_area_meta() -> void:
	area_id = "toi700_night"
	bg_path = resolve_guarded_bg_path(WorldExpansionRegistry.PINK_PLANET_EXPLORE_MAIN_PATH, "map/toi700_night/background.png")
	primary_light_pos = Vector2(1060.0, 360.0)
	primary_light_color = Color(0.88, 0.44, 0.94, 0.28)
	primary_light_radius = 700.0
	particle_mode = "pink_crystal_spores"

	register_spawn("start", Vector2(300.0, 650.0))
	register_spawn("from_tower", Vector2(1475.0, 470.0))
	register_spawn("from_wild", Vector2(300.0, 650.0))


func _build_area_collisions() -> void:
	# 北侧冰崖、断裂冰谷与风塔上部壁体（开放左侧停泊坪、中岛风标与右上风塔防风闸门平台）
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 415.0),
		Vector2(1625.0, 415.0), Vector2(1345.0, 420.0), Vector2(1155.0, 520.0),
		Vector2(1065.0, 550.0), Vector2(935.0, 565.0), Vector2(810.0, 725.0),
		Vector2(695.0, 710.0), Vector2(615.0, 575.0), Vector2(615.0, 425.0),
		Vector2(420.0, 385.0), Vector2(125.0, 445.0), Vector2(0.0, 460.0),
	]))
	# 东南部冰海裂沟与冰块断崖（阻挡桥下冰河，仅留两条桥面与风标中岛，拐角留足宽敞通行净距）
	add_wall_polygon(PackedVector2Array([
		Vector2(125.0, 795.0), Vector2(500.0, 810.0), Vector2(735.0, 975.0),
		Vector2(1065.0, 780.0), Vector2(1250.0, 775.0), Vector2(1250.0, 655.0),
		Vector2(1430.0, 565.0), Vector2(1645.0, 565.0), Vector2(1920.0, 565.0),
		Vector2(1920.0, 1080.0), Vector2(0.0, 1080.0), Vector2(0.0, 795.0),
	]))
	# 左侧冰海边界
	add_wall_rect(Rect2(0.0, 460.0, 115.0, 325.0))
	# 右侧风塔外壁防风墙
	add_wall_rect(Rect2(1635.0, 415.0, 285.0, 145.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	register_marker_hotspot(
		"N8-01H",
		Vector2(425.0, 565.0),
		"main",
		"K-7 冰脊停泊坪",
		"检查防风锚索与极夜风带读数",
		{ "hotspot_id": "N8-01H", "type": "toi700_log", "dialogue_id": "d_n8_landing", "sets_flag": "ch8_p1_landing" },
		100.0
	)
	register_marker_hotspot(
		"N8-02H",
		Vector2(1065.0, 625.0),
		"main",
		"极夜气象风标",
		"与林砚读取环流切变梯度与涡轮规律",
		{ "hotspot_id": "N8-02H", "type": "toi700_log", "dialogue_id": "d_n8_windvane", "sets_flag": "ch8_p1_windvane" },
		100.0
	)
	register_marker_hotspot(
		"N8-03H",
		Vector2(1375.0, 480.0),
		"main",
		"风塔旧信标",
		"让 7 破译风塔旧信标星表头",
		{ "hotspot_id": "N8-03H", "type": "toi700_log", "dialogue_id": "d_n8_slot13_log", "sets_flag": "ch8_p1_beacon" },
		100.0
	)
	register_marker_hotspot(
		"N8-04H",
		Vector2(1455.0, 515.0),
		"enemy",
		"夜航守卫×2",
		"夜航守卫×2",
		{ "hotspot_id": "N8-04H", "type": "toi700_battle", "battle_id": "N8-01", "dialogue_id": "d_n8_guards_pre" },
		115.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"N8-05H",
		Vector2(460.0, 460.0),
		"enemy",
		"风带回收机（可选）",
		"拦截：停泊坪北缘风带回收机（可选）",
		{ "hotspot_id": "N8-05H", "type": "toi700_battle", "battle_id": "N8-O1", "dialogue_id": "d_n8_reclaimer_pre" },
		100.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"N8-10H",
		Vector2(1015.0, 695.0),
		"npc_toma.png",
		"托马",
		"与托马交谈（冰原警戒与风带回收机）",
		{ "hotspot_id": "N8-10H", "type": "toi700_crew", "dialogue_id": "d_n8_toma", "sets_flag": "ch8_crew_toma" }
	)
	register_npc_hotspot(
		"N8-11H",
		Vector2(230.0, 560.0),
		"npc_ines.png",
		"伊内斯",
		"与伊内斯交谈（永夜盐冰与 20% 宜居度）",
		{ "hotspot_id": "N8-11H", "type": "toi700_crew", "dialogue_id": "d_n8_ice_cliff", "sets_flag": "ch8_crew_ines" }
	)
	register_marker_hotspot(
		"N8-13H",
		Vector2(1170.0, 715.0),
		"clue",
		"冰海干冰晶",
		"拾取：干冰",
		{ "hotspot_id": "N8-13H", "type": "toi700_gather", "resource_id": "dry_ice", "amount": 1 },
		85.0
	)

	var to_tower: PrologueMapActor = PrologueMapActor.new()
	to_tower.setup_marker_only("N8-14H", "exit", "进入：风带发电站")
	add_actor("N8-14H", Vector2(1525.0, 450.0), to_tower)
	add_portal(
		"N8-14H",
		Vector2(1525.0, 450.0),
		"toi700_tower",
		"from_night",
		"进入：风带发电站",
		"right",
		"先检查停泊坪、风标与旧信标并击退夜航守卫，解除发电站防风闸门封锁",
		52.0,
		96.0,
		to_tower
	)
	mount_hub_wild_portal("toi_700_d", true)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var land_done: bool = p_state.is_flag_true("ch8_p1_landing")
	var vane_done: bool = p_state.is_flag_true("ch8_p1_windvane")
	var beacon_done: bool = p_state.is_flag_true("ch8_p1_beacon")
	var g_won: bool = p_state.is_battle_won("N8-01")
	var o_won: bool = p_state.is_battle_won("N8-O1")
	var toma_done: bool = p_state.is_flag_true("ch8_crew_toma")

	sync_hotspot_state("N8-01H", true, not land_done, true, "main")
	sync_hotspot_state("N8-02H", true, land_done and not vane_done, land_done, "main")
	sync_hotspot_state("N8-03H", true, land_done and not beacon_done, land_done, "main")

	var show_guards: bool = land_done and vane_done and beacon_done and not g_won
	sync_hotspot_state("N8-04H", show_guards, show_guards, show_guards, "enemy")

	var show_reclaimer: bool = land_done and toma_done and not o_won
	sync_hotspot_state("N8-05H", show_reclaimer, show_reclaimer, show_reclaimer, "enemy")

	sync_hotspot_state("N8-10H", land_done, land_done and not toma_done, land_done, "npc")
	sync_hotspot_state("N8-11H", true, not p_state.is_flag_true("ch8_crew_ines"), true, "npc")

	var gathered: bool = p_state.is_flag_true("gathered_N8-13H")
	sync_hotspot_state("N8-13H", true, not gathered, not gathered, "clue")

	var gate_ready: bool = g_won or p_state.is_flag_true("ch8_p1_gate_open")
	set_portal_state("N8-14H", gate_ready)


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(425.0, 565.0)
	if not p_state.is_flag_true("ch8_p1_landing"):
		return Vector2(425.0, 565.0)
	if not p_state.is_flag_true("ch8_p1_windvane"):
		return Vector2(1065.0, 625.0)
	if not p_state.is_flag_true("ch8_p1_beacon"):
		return Vector2(1375.0, 480.0)
	if not p_state.is_battle_won("N8-01"):
		return Vector2(1455.0, 515.0)
	return Vector2(1525.0, 450.0)
