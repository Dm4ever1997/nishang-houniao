class_name AreaK442Observatory
extends PrologueAreaBase

## 第十一章《长庚》· S2/S3/S4 Kepler-442b 环形引力观测台与透镜大厅（k442_observatory）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：观测台三环校准志（零字面序列）→ 主谜题：引力透镜三环调焦台 →
## 初航队全员体检合影台（苗岚确认 12 人全员抵达第 11 站，零 CH12 献祭剧透）→
## 7 星表校验终端（发现第 12 颗旁被擦除的尾标）→ 312 第 10 段录音终端（全作首次合法提及「多了一口井」！）→
## 强制 Boss K11-BOSS 长庚台 K-11（奖励 long_gate）→ S4 抉择台（26% / 解锁 kepler_452b）。


func _configure_area_meta() -> void:
	area_id = "k442_observatory"
	bg_path = "map/k442_observatory/background.png"
	# Stage 3 合图前优雅兜底：PrologueAreaBase 仅在 ResourceLoader.exists(bg_path) 为假时使用 fallback
	bg_fallback_path = "map/lhs_mine/background.png"
	bg_fallback_tint = Color(0.88, 0.78, 0.94, 1.0)
	primary_light_pos = Vector2(1060.0, 480.0)
	primary_light_color = Color(0.76, 0.48, 0.98, 0.28)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("from_plateau", Vector2(390.0, 685.0))
	register_spawn("start", Vector2(390.0, 685.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧三座同心青铜引力透镜环基座
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 470.0),
		Vector2(1680.0, 475.0), Vector2(1240.0, 480.0), Vector2(1190.0, 635.0),
		Vector2(860.0, 650.0), Vector2(720.0, 635.0), Vector2(560.0, 580.0),
		Vector2(230.0, 575.0), Vector2(0.0, 610.0),
	]))
	# 左下石阶气闸低墙
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 610.0), Vector2(225.0, 610.0), Vector2(320.0, 725.0),
		Vector2(640.0, 1015.0), Vector2(640.0, 1080.0), Vector2(0.0, 1080.0),
	]))
	# 右侧观测台穹顶围墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1770.0, 470.0), Vector2(1920.0, 470.0),
		Vector2(1920.0, 1080.0), Vector2(1540.0, 1080.0),
		Vector2(1760.0, 915.0), Vector2(1790.0, 645.0),
	]))
	# 底部圆弧石钢护栏
	add_wall_rect(Rect2(640.0, 1015.0, 900.0, 65.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("K11O-00", "exit", "返回：长庚高原与观测台外垣")
	add_actor("K11O-00", Vector2(295.0, 620.0), back_mark)
	add_portal("K11O-00", Vector2(295.0, 620.0), "k442_plateau", "from_observatory", "返回：长庚高原与观测台外垣", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"K11O-01",
		Vector2(500.0, 745.0),
		"main",
		"观测台三环校准志",
		"与林砚读取三环引力透镜的偏焦校准志",
		{ "hotspot_id": "K11O-01", "type": "k442_log", "dialogue_id": "d_k11_lens_log", "sets_flag": "ch11_s2_lens_log" },
		100.0
	)
	register_marker_hotspot(
		"K11O-02",
		Vector2(825.0, 725.0),
		"main",
		"引力透镜三环调焦台",
		"配平内 / 中 / 外三环角位汇聚 K1V 暮光",
		{ "hotspot_id": "K11O-02", "type": "k442_lens_puzzle", "dialogue_id": "d_k11_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"K11O-03",
		Vector2(1030.0, 715.0),
		"main",
		"初航队全员体检合影台",
		"与苗岚核对初航队在第十一站的全员记录",
		{ "hotspot_id": "K11O-03", "type": "k442_photo_log", "dialogue_id": "d_k11_crew_photo" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-04",
		Vector2(1145.0, 665.0),
		"main",
		"7 · 星表校验终端",
		"与 7 校验第十二颗旁被擦除的尾标扇区",
		{ "hotspot_id": "K11O-04", "type": "k442_seven_log", "dialogue_id": "d_k11_seven" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-05",
		Vector2(1255.0, 615.0),
		"main",
		"312 第 10 段录音终端",
		"播放 312 留在长庚观测台的第十段旧录音",
		{ "hotspot_id": "K11O-05", "type": "k442_seg10", "dialogue_id": "d_k11_312_seg10" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K11O-06",
		Vector2(1595.0, 665.0),
		"enemy",
		"长庚台 K-11",
		"长庚台 K-11",
		{ "hotspot_id": "K11O-06", "type": "k442_battle", "battle_id": "K11-BOSS", "dialogue_id": "d_k11_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K11O-07",
		Vector2(1385.0, 615.0),
		"main",
		"长庚航线结算台",
		"航线结算台 · 离站抉择",
		{ "hotspot_id": "K11O-07", "type": "k442_decide", "dialogue_id": "d_k11_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K11O-11",
		Vector2(920.0, 855.0),
		"npc_miao.png",
		"苗岚 · 档案检视台",
		"与苗岚核对初航队全员档案",
		{ "hotspot_id": "K11O-11", "type": "k442_crew", "dialogue_id": "d_k11_crew_photo", "sets_flag": "ch11_crew_miao" },
		2,
		1,
		90.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch11_s2_lens_log")
	var lens_solved: bool = p_state.is_flag_true("ch11_lens_solved")
	var photo_done: bool = p_state.is_flag_true("ch11_s2_photo_log")
	var seven_done: bool = p_state.is_flag_true("ch11_s2_seven_log")
	var seg10_done: bool = p_state.is_flag_true("ch11_312_seg10")
	var boss_won: bool = p_state.is_battle_won("K11-BOSS")
	var ch11_done: bool = p_state.is_flag_true("ch11_kepler442_complete")

	set_portal_state("K11O-00", true)
	sync_hotspot_state("K11O-01", true, not log_done, true, "main")
	sync_hotspot_state("K11O-02", true, log_done and not lens_solved, true, "main")
	sync_hotspot_state("K11O-03", lens_solved, lens_solved and not photo_done, lens_solved, "main")
	sync_hotspot_state("K11O-04", photo_done, photo_done and not seven_done, photo_done, "main")
	sync_hotspot_state("K11O-05", seven_done, seven_done and not seg10_done, seven_done, "main")

	var show_boss: bool = seg10_done and not boss_won
	sync_hotspot_state("K11O-06", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("K11O-07", boss_won, boss_won and not ch11_done, boss_won, "main")

	sync_hotspot_state("K11O-11", lens_solved, false, lens_solved, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(500.0, 745.0)
	if not p_state.is_flag_true("ch11_s2_lens_log"):
		return Vector2(500.0, 745.0)
	if not p_state.is_flag_true("ch11_lens_solved"):
		return Vector2(825.0, 725.0)
	if not p_state.is_flag_true("ch11_s2_photo_log"):
		return Vector2(1030.0, 715.0)
	if not p_state.is_flag_true("ch11_s2_seven_log"):
		return Vector2(1145.0, 665.0)
	if not p_state.is_flag_true("ch11_312_seg10"):
		return Vector2(1255.0, 615.0)
	if not p_state.is_battle_won("K11-BOSS"):
		return Vector2(1595.0, 665.0)
	return Vector2(1385.0, 615.0)
