class_name AreaK452Well
extends PrologueAreaBase

## 第十二章《古表》· S2/S3/S4 Kepler-452b 相位井外环与初航之锚（k452_well）
## 复用 PrologueAreaBase 本体辅助方法：register_s4_spawn / register_marker_hotspot / register_npc_hotspot / sync_hotspot_state。
## 流程：井口四通道谐波志（零字面序列）→ 主谜题：相位井四通道谐波解析台（解开后播放 6 格真相动态漫《古表真相》！）→
## 7 与苗岚核对四百年换体账本 → 312 第 11 段录音终端 →
## 强制 Boss K12-BOSS 初航之锚 P-12（奖励 phase_anchor + ancient_sun）→
## S4 抉择台（33% / 短结局「古表的梦」or 装上 phase_sink EP 7→8 回航地球解锁 CH13）。


func _configure_area_meta() -> void:
	area_id = "k452_well"
	bg_path = "map/k452_well/background.png"
	bg_fallback_path = "map/k442_observatory/background.png"
	bg_fallback_tint = Color(1.02, 0.96, 0.86, 1.0)
	primary_light_pos = Vector2(1040.0, 490.0)
	primary_light_color = Color(0.84, 0.88, 0.98, 0.28)
	primary_light_radius = 680.0
	particle_mode = "dust"

	register_spawn("from_plain", Vector2(445.0, 565.0))
	register_spawn("start", Vector2(445.0, 565.0))
	register_s4_spawn(Vector2(1335.0, 645.0))


func _build_area_collisions() -> void:
	# 北侧青铜相位解析环柱与井外岩壁
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1920.0, 0.0), Vector2(1920.0, 445.0),
		Vector2(1745.0, 445.0), Vector2(1260.0, 420.0), Vector2(920.0, 425.0),
		Vector2(700.0, 515.0), Vector2(280.0, 520.0), Vector2(0.0, 540.0),
	]))
	# 中央倒扣日晷相位井井口贴边栏杆（防止玩家跌入冷白井口，四周留 >= 95px 宽阔环廊）
	add_wall_polygon(PackedVector2Array([
		Vector2(985.0, 555.0), Vector2(1045.0, 510.0), Vector2(1175.0, 510.0),
		Vector2(1225.0, 555.0), Vector2(1210.0, 615.0), Vector2(1135.0, 645.0),
		Vector2(1045.0, 642.0), Vector2(985.0, 605.0),
	]))
	# 西南古道石阶护栏
	add_wall_polygon(PackedVector2Array([
		Vector2(0.0, 540.0), Vector2(280.0, 595.0), Vector2(455.0, 625.0),
		Vector2(645.0, 795.0), Vector2(860.0, 815.0), Vector2(860.0, 1080.0),
		Vector2(0.0, 1080.0),
	]))
	# 右侧日晷岩钢坪外沿围墙
	add_wall_polygon(PackedVector2Array([
		Vector2(1745.0, 445.0), Vector2(1920.0, 445.0),
		Vector2(1920.0, 1080.0), Vector2(1560.0, 1080.0),
		Vector2(1755.0, 915.0), Vector2(1785.0, 650.0),
	]))
	# 底部围栏与左侧入口封壁
	add_wall_rect(Rect2(860.0, 990.0, 710.0, 90.0))
	add_wall_rect(Rect2(0.0, 515.0, 300.0, 85.0))


func _build_foreground_occluders() -> void:
	pass


func _build_area_entities() -> void:
	var back_mark: PrologueMapActor = PrologueMapActor.new()
	back_mark.setup_marker_only("K12W-00", "exit", "返回：古表平原 · 初航营地")
	add_actor("K12W-00", Vector2(345.0, 555.0), back_mark)
	add_portal("K12W-00", Vector2(345.0, 555.0), "k452_plain", "from_well", "返回：古表平原 · 初航营地", "left", "", 52.0, 96.0, back_mark)

	register_marker_hotspot(
		"K12W-01",
		Vector2(720.0, 725.0),
		"main",
		"井口四通道谐波志",
		"与林砚核对相位井四通道的耦合约束",
		{ "hotspot_id": "K12W-01", "type": "k452_log", "dialogue_id": "d_k12_well_log", "sets_flag": "ch12_s2_well_log" },
		100.0
	)
	register_marker_hotspot(
		"K12W-02",
		Vector2(870.0, 695.0),
		"main",
		"相位井四通道解析台",
		"调平 A/B/C/D 四通道解封井心原始档案",
		{ "hotspot_id": "K12W-02", "type": "k452_well_puzzle", "dialogue_id": "d_k12_puzzle_intro" },
		105.0
	)
	register_marker_hotspot(
		"K12W-03",
		Vector2(1070.0, 725.0),
		"main",
		"井心账本交叉核验台",
		"与 7 和苗岚核对四百年换体与名单货款账本",
		{ "hotspot_id": "K12W-03", "type": "k452_ledger", "dialogue_id": "d_k12_seven_ledger" },
		100.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K12W-04",
		Vector2(1265.0, 600.0),
		"main",
		"312 第 11 段录音终端",
		"播放 312 留在相位井外环的第十一段旧录音",
		{ "hotspot_id": "K12W-04", "type": "k452_seg11", "dialogue_id": "d_k12_312_seg11" },
		105.0,
		"interact",
		false
	)
	register_marker_hotspot(
		"K12W-05",
		Vector2(1595.0, 675.0),
		"enemy",
		"初航之锚 P-12",
		"初航之锚 P-12",
		{ "hotspot_id": "K12W-05", "type": "k452_battle", "battle_id": "K12-BOSS", "dialogue_id": "d_k12_boss_pre" },
		120.0,
		"proximity",
		false
	)
	register_marker_hotspot(
		"K12W-06",
		Vector2(1395.0, 615.0),
		"main",
		"古表航线抉择台",
		"航线抉择台 · 留下或回航地球",
		{ "hotspot_id": "K12W-06", "type": "k452_decide", "dialogue_id": "d_k12_s4_decide" },
		105.0,
		"interact",
		false
	)

	register_npc_hotspot(
		"K12W-11",
		Vector2(1140.0, 860.0),
		"npc_seven.png",
		"7 · 账本备份",
		"与 7、苗岚复核四百年换体账本",
		{ "hotspot_id": "K12W-11", "type": "k452_crew", "dialogue_id": "d_k12_seven_ledger", "sets_flag": "ch12_crew_seven" },
		2,
		1,
		90.0,
		false
	)


func refresh_visual_state(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var log_done: bool = p_state.is_flag_true("ch12_s2_well_log")
	var well_solved: bool = p_state.is_flag_true("ch12_well_solved")
	var ledger_done: bool = p_state.is_flag_true("ch12_s2_ledger_done")
	var seg11_done: bool = p_state.is_flag_true("ch12_312_seg11")
	var boss_won: bool = p_state.is_battle_won("K12-BOSS")
	var ch12_done: bool = p_state.is_flag_true("ch12_kepler452_complete")

	set_portal_state("K12W-00", true)
	sync_hotspot_state("K12W-01", true, not log_done, true, "main")
	sync_hotspot_state("K12W-02", true, log_done and not well_solved, true, "main")
	sync_hotspot_state("K12W-03", well_solved, well_solved and not ledger_done, well_solved, "main")
	sync_hotspot_state("K12W-04", ledger_done, ledger_done and not seg11_done, ledger_done, "main")

	var show_boss: bool = seg11_done and not boss_won
	sync_hotspot_state("K12W-05", show_boss, show_boss, show_boss, "enemy")
	sync_hotspot_state("K12W-06", boss_won, boss_won and not ch12_done, boss_won, "main")

	sync_hotspot_state("K12W-11", well_solved, false, well_solved, "npc")


func get_active_objective_target(p_state: PrologueStateManager) -> Vector2:
	if p_state == null:
		return Vector2(720.0, 725.0)
	if not p_state.is_flag_true("ch12_s2_well_log"):
		return Vector2(720.0, 725.0)
	if not p_state.is_flag_true("ch12_well_solved"):
		return Vector2(870.0, 695.0)
	if not p_state.is_flag_true("ch12_s2_ledger_done"):
		return Vector2(1070.0, 725.0)
	if not p_state.is_flag_true("ch12_312_seg11"):
		return Vector2(1265.0, 600.0)
	if not p_state.is_battle_won("K12-BOSS"):
		return Vector2(1595.0, 675.0)
	return Vector2(1395.0, 615.0)
