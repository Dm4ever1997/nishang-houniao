class_name AreaK218bLab
extends PrologueAreaBase

## 第九章《深蓝》· S2/S3/S4 K2-18b 前哨水下耐压培养舱与深海主机室（k218b_lab）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：苗岚菌群酶系日志（氧化还原与渗透压约束，零字面序列）→ 主谜题：三培养槽配比控制台（正式解封第七元素生化 + 4 核心卡）→
## 7 号破译旧队分裂通讯终端 → 312 第 8 段录音 + 触发 6 格动态漫《深蓝裂隙》→ 苗岚/林砚船员节点 →
## 强制 Boss D9-BOSS 深海主机 D-1（奖励 bio_armor）→ S4 抉择台（12% / 发放 bio_reactor EP 6→7 / 解锁 kepler_186f）。


func _configure_area_meta() -> void:
	area_id = "k218b_lab"
	bg_path = "map/k218b_lab/background.png"
	# Stage 3 合图前优雅兜底：PrologueAreaBase 仅在 ResourceLoader.exists(bg_path) 为假时使用 fallback
	bg_fallback_path = "map/toi700_tower/background.png"
	bg_fallback_tint = Color(0.64, 0.80, 0.98, 1.0)
	primary_light_pos = Vector2(1040.0, 480.0)
	primary_light_color = Color(0.75, 0.35, 0.56, 0.24)
	primary_light_radius = 680.0
	particle_mode = "mist"

	register_spawn("from_sea", Vector2(390.0, 685.0))
	register_spawn("start", Vector2(390.0, 685.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧耐压玻璃培养槽基座与水下弧形观景窗墙体
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1680.0, 475.0), Vector2(1240.0, 480.0), Vector2(1190.0, 635.0),
		Vector2(860.0, 650.0), Vector2(720.0, 635.0), Vector2(560.0, 580.0),
		Vector2(230.0, 575.0), Vector2(0.0, 610.0),
	]))
	# 左下气闸护栏低区
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 610.0), Vector2(225.0, 610.0), Vector2(320.0, 725.0),
		Vector2(640.0, 1015.0), Vector2(640.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧与右下耐压舱壁
	add_wall_polygon(PackedVector2Array([
		Vector2(1770.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 1080.0), Vector2(1540.0, 1080.0),
		Vector2(1760.0, 915.0), Vector2(1790.0, 645.0),
	]))
	# 底部耐压甲板围栏
	add_wall_rect(Rect2(640.0, 1015.0, 900.0, 65.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("D9L-00", "exit", "返回：漂浮前哨外环")
	add_actor("D9L-00", Vector2(295.0, 620.0), back_mark)
	add_portal("D9L-00", Vector2(295.0, 620.0), "k218b_sea", "from_lab", "返回：漂浮前哨外环", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"D9L-01",
		Vector2(500.0, 745.0),
		"main",
		"菌群酶系日志",
		"读取苗岚核对的三培养槽氧化还原与渗透压日志",
		{ "hotspot_id": "D9L-01", "type": "k218b_log", "dialogue_id": "d_k9_miao_log", "sets_flag": "ch9_s2_miao_log" },
		100.0
	)
	register_marker_hotspot(
		"D9L-02",
		Vector2(825.0, 725.0),
		"main",
		"三培养槽配比控制台",
		"调节 V1/V2/V3 三座培养槽解封第七元素「生化」",
		{ "hotspot_id": "D9L-02", "type": "k218b_biovat_puzzle", "dialogue_id": "d_k9_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"D9L-03",
		Vector2(1055.0, 695.0),
		"main",
		"旧队分裂通讯终端",
		"让 7 破译旧探索队分裂时期的加密内线",
		{ "hotspot_id": "D9L-03", "type": "k218b_split_comms", "dialogue_id": "d_k9_seven" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"D9L-04",
		Vector2(1235.0, 620.0),
		"main",
		"312 第 8 段录音终端",
		"播放 312 第 8 段录音与《深蓝裂隙》影像",
		{ "hotspot_id": "D9L-04", "type": "k218b_seg8", "dialogue_id": "d_k9_312_seg8" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"D9L-06",
		Vector2(1595.0, 665.0),
		"enemy",
		"深海主机 D-1",
		"深海主机 D-1",
		{ "hotspot_id": "D9L-06", "type": "k218b_battle", "battle_id": "D9-BOSS", "dialogue_id": "d_k9_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"D9L-07",
		Vector2(1385.0, 615.0),
		"main",
		"深蓝航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "D9L-07", "type": "k218b_decide", "dialogue_id": "d_k9_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"D9L-05",
		Vector2(615.0, 845.0),
		"npc_miao.png",
		"苗岚",
		"与苗岚交谈（生化元素机制与机械减伤提醒）",
		{ "hotspot_id": "D9L-05", "type": "k218b_crew", "dialogue_id": "d_k9_miao_bio", "sets_flag": "ch9_crew_miao" },
		2,
		1,
		90.0,
		true
	)
	register_marker_hotspot(
		"D9L-11",
		Vector2(920.0, 855.0),
		"npc",
		"林砚 · 深海高压冰相台",
		"与林砚核对全海洋高压冰底与 12% 宜居度",
		{ "hotspot_id": "D9L-11", "type": "k218b_crew", "dialogue_id": "d_k9_linyan", "sets_flag": "ch9_crew_linyan" },
		95.0,
		"interact",
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch9_s2_miao_log")
	var vats_solved: bool = p_state.is_flag_true("ch9_biovats_solved")
	var comms_done: bool = p_state.is_flag_true("ch9_s2_split_comms")
	var seg8_done: bool = p_state.is_flag_true("ch9_312_seg8")
	var boss_won: bool = p_state.is_battle_won("D9-BOSS")
	var ch9_done: bool = p_state.is_flag_true("ch9_k218b_complete")

	set_portal_state("D9L-00", true)
	sync_hotspot_state("D9L-01", true, not log_done, true, "main")
	sync_hotspot_state("D9L-02", true, log_done and not vats_solved, true, "main")
	sync_hotspot_state("D9L-03", vats_solved, vats_solved and not comms_done, vats_solved, "main")
	sync_hotspot_state("D9L-04", comms_done, comms_done and not seg8_done, comms_done, "main")

	var show_boss: bool = seg8_done and not boss_won
	sync_hotspot_state("D9L-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("D9L-07", boss_won, boss_won and not ch9_done, boss_won, "main")

	sync_hotspot_state("D9L-05", true, not p_state.is_flag_true("ch9_crew_miao"), true, "npc")
	sync_hotspot_state("D9L-11", vats_solved, vats_solved and not p_state.is_flag_true("ch9_crew_linyan"), vats_solved, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(500.0, 745.0)
	if not p_state.is_flag_true("ch9_s2_miao_log"):
		return Vector2(500.0, 745.0)
	if not p_state.is_flag_true("ch9_biovats_solved"):
		return Vector2(825.0, 725.0)
	if not p_state.is_flag_true("ch9_s2_split_comms"):
		return Vector2(1055.0, 695.0)
	if not p_state.is_flag_true("ch9_312_seg8"):
		return Vector2(1235.0, 620.0)
	if not p_state.is_battle_won("D9-BOSS"):
		return Vector2(1595.0, 665.0)
	return Vector2(1385.0, 615.0)
