class_name ProstheticArmSystem
extends RefCounted
## Right-Arm Mechanical Prosthetic Elemental Basic Attack (v3.0).
## Costs 0 EP, available once per turn (or twice with Double-Cast mod).
## Automatically gains +35% Emergency Overdrive boost when the player has 0 playable cards in hand.
## All HP, damage, and shield values use the project's x100 integer scale.

const EMERGENCY_OVERDRIVE_MULT_PCT: int = 135

const ELEMENTAL_STRIKES: Dictionary = {
	"kinetic": {
		"id": "prosthetic_kinetic",
		"name": "义体液压重拳",
		"base_dmg": 550,
		"push": 1,
		"desc": "0 EP：液压重拳轰击目标并击退 1 格，可触发撞墙追伤。",
	},
	"thermal": {
		"id": "prosthetic_thermal",
		"name": "义体等离子喷枪",
		"base_dmg": 500,
		"ignite_val": 200,
		"ignite_turns": 2,
		"thermal_shock_shatter": 800,
		"desc": "0 EP：等离子喷枪灼烧目标并附加 2 层点燃（对霜灼目标触发热冲击）。",
	},
	"gravity": {
		"id": "prosthetic_gravity",
		"name": "义体重力斥力掌",
		"base_dmg": 480,
		"shield": 350,
		"shield_crush_bonus": 250,
		"desc": "0 EP：重力斥力掌压击目标并获 350 护盾，对持盾目标额外破压 +250 伤。",
	},
	"electromagnetic": {
		"id": "prosthetic_electromagnetic",
		"name": "义体高频电弧爪",
		"base_dmg": 450,
		"chain_dmg": 250,
		"overclock_gain": 1,
		"charge_gain": 1,
		"desc": "0 EP：高频电弧爪打击目标并向 1 名邻敌连锁 250 伤，+1 超频电荷。",
	},
	"pressure": {
		"id": "prosthetic_pressure",
		"name": "义体超压空气炮",
		"base_dmg": 480,
		"pierce_pct": 50,
		"strip_shield": 300,
		"front_row_splash_pct": 55,
		"desc": "0 EP：超压空气炮剥除 300 护盾并贯击前排，无视 50% 护盾。",
	},
	"radiation": {
		"id": "prosthetic_radiation",
		"name": "义体同位素射钉",
		"base_dmg": 420,
		"pollution_dmg": 250,
		"pollution_stacks": 2,
		"desc": "0 EP：同位素射钉打击目标并注入 250 穿盾辐射污染。",
	},
	"biochemical": {
		"id": "prosthetic_biochemical",
		"name": "义体强酸蚀甲刃",
		"base_dmg": 460,
		"corrode_val": 350,
		"corrode_turns": 2,
		"heal": 180,
		"desc": "0 EP：强酸蚀甲刃斩击目标，施加酸蚀破除机械抗性并回复 180 生命。",
	},
}


static func get_max_uses_per_turn(state: BattleState) -> int:
	if state == null:
		return 1
	return 2 if bool(state.prosthetic_mods.get("double_cast", false)) else 1


static func get_tier_bonus_damage(state: BattleState) -> int:
	if state == null:
		return 0
	var ch_bonus: int = int(floor(float(clampi(state.chapter_tier, 0, 14)) / 2.0)) * 50
	var skill_bonus: int = 0
	if state.skills.size() >= 6:
		skill_bonus = 100
	elif state.skills.size() >= 3:
		skill_bonus = 50
	var mod_bonus: int = maxi(0, int(state.prosthetic_mods.get("bonus_dmg", 0)))
	return ch_bonus + skill_bonus + mod_bonus


static func get_strike_spec(element_id: String, state: BattleState = null, is_overdrive: bool = false) -> Dictionary:
	var el: String = element_id if ELEMENTAL_STRIKES.has(element_id) else "kinetic"
	var base: Dictionary = (ELEMENTAL_STRIKES[el] as Dictionary).duplicate(true)
	var tier_add: int = get_tier_bonus_damage(state)
	var raw_dmg: int = int(base.get("base_dmg", 450)) + tier_add
	var raw_sh: int = int(base.get("shield", 0))
	var raw_heal: int = int(base.get("heal", 0))
	var raw_chain: int = int(base.get("chain_dmg", 0))
	var raw_strip: int = int(base.get("strip_shield", 0))
	if is_overdrive:
		raw_dmg = int(floor(float(raw_dmg * EMERGENCY_OVERDRIVE_MULT_PCT) / 100.0))
		raw_sh = int(floor(float(raw_sh * EMERGENCY_OVERDRIVE_MULT_PCT) / 100.0))
		raw_heal = int(floor(float(raw_heal * EMERGENCY_OVERDRIVE_MULT_PCT) / 100.0))
		raw_chain = int(floor(float(raw_chain * EMERGENCY_OVERDRIVE_MULT_PCT) / 100.0))
		raw_strip = int(floor(float(raw_strip * EMERGENCY_OVERDRIVE_MULT_PCT) / 100.0))
	base["element"] = el
	base["effective_dmg"] = raw_dmg
	base["effective_shield"] = raw_sh
	base["effective_heal"] = raw_heal
	base["effective_chain_dmg"] = raw_chain
	base["effective_strip_shield"] = raw_strip
	base["overdrive"] = is_overdrive
	base["tier_bonus"] = tier_add
	return base


static func can_use_strike(engine: BattleEngine, target_idx: int = 0) -> Dictionary:
	if engine == null or engine.state == null:
		return { "ok": false, "reason": "missing_engine" }
	var st: BattleState = engine.state
	if st.result != "ongoing" or st.phase != "player":
		return { "ok": false, "reason": "not_player_phase" }
	var max_uses: int = get_max_uses_per_turn(st)
	if st.prosthetic_strike_uses_this_turn >= max_uses or (max_uses <= 1 and st.prosthetic_strike_used_this_turn):
		return { "ok": false, "reason": "already_used_this_turn", "uses_remaining": 0 }
	var alive: Array[Dictionary] = st.get_alive_enemies()
	if alive.is_empty():
		return { "ok": false, "reason": "no_alive_enemies" }
	var clamped_idx: int = clampi(target_idx, 0, alive.size() - 1)
	var is_overdrive: bool = not engine.has_any_playable_card()
	var spec: Dictionary = get_strike_spec(st.current_element, st, is_overdrive)
	return {
		"ok": true,
		"cost": 0,
		"element": str(spec["element"]),
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"target_idx": clamped_idx,
		"target_uid": int(alive[clamped_idx].get("uid", -1)),
		"uses_remaining": max_uses - st.prosthetic_strike_uses_this_turn,
		"spec": spec,
	}


static func execute_strike(engine: BattleEngine, target_idx: int = 0) -> Dictionary:
	var chk: Dictionary = can_use_strike(engine, target_idx)
	if not bool(chk.get("ok", false)):
		return chk
	var st: BattleState = engine.state
	var alive: Array[Dictionary] = st.get_alive_enemies()
	var clamped_idx: int = int(chk["target_idx"])
	var target: Dictionary = alive[clamped_idx]
	var target_uid: int = int(target.get("uid", -1))
	var target_tile: int = int(target.get("tile", 0))
	var is_overdrive: bool = bool(chk["overdrive"])
	var spec: Dictionary = chk["spec"] as Dictionary
	var elem: String = str(spec["element"])
	var base_dmg: int = int(spec["effective_dmg"])
	var shield_gained: int = 0
	var heal_gained: int = 0
	var total_hp_dmg: int = 0

	# Commit usage counters
	st.prosthetic_strike_uses_this_turn += 1
	var max_uses: int = get_max_uses_per_turn(st)
	st.prosthetic_strike_used_this_turn = (st.prosthetic_strike_uses_this_turn >= max_uses)
	st.stats_prosthetic_strikes += 1

	# Element-specific pre-damage / damage / post-damage effects
	var cond_pct: int = 100
	var pierce_pct: int = 0
	if elem == "thermal":
		var t_sts: Dictionary = target.get("statuses", {}) as Dictionary
		if t_sts.has("frostburn"):
			# Trigger Thermal Shock!
			t_sts.erase("frostburn")
			cond_pct += 50
			var sh_pre: int = int(target.get("shield", 0))
			var shatter_v: int = int(spec.get("thermal_shock_shatter", 800))
			target["shield"] = maxi(0, sh_pre - shatter_v)
			engine._check_channel_transfer_shield_break(target, sh_pre)
			engine._add_status(t_sts, "vulnerable", 25, 2, false)
			target["statuses"] = t_sts
			st.stats_reactions += 1
			st.stats_thermal_shocks += 1
			st.push_visual_event({ "type": "reaction", "id": "thermal_shock", "tile": target_tile, "mode": "hot" })
	elif elem == "gravity":
		var sh_val: int = int(spec.get("effective_shield", 350))
		if sh_val > 0:
			var sh_before_p: int = st.player_shield
			engine.gain_player_shield(sh_val)
			shield_gained = maxi(0, st.player_shield - sh_before_p)
		if int(target.get("shield", 0)) > 0:
			base_dmg += int(spec.get("shield_crush_bonus", 250))
	elif elem == "pressure":
		pierce_pct = int(spec.get("pierce_pct", 50))
		var strip_v: int = int(spec.get("effective_strip_shield", 300))
		if strip_v > 0:
			var sh_pre_p: int = int(target.get("shield", 0))
			target["shield"] = maxi(0, sh_pre_p - strip_v)
			engine._check_channel_transfer_shield_break(target, sh_pre_p)

	var final_dmg: int = engine.compute_damage(target, base_dmg, "element", elem, 100, cond_pct, 100)
	var hp_lost: int = engine._deal_card_damage(target_uid, final_dmg, pierce_pct, 0, false, elem)
	total_hp_dmg += hp_lost

	# Post-hit elemental signature effects
	if elem == "kinetic":
		if bool(target.get("alive", false)):
			var push_d: int = int(spec.get("push", 1))
			var near_t: int = GridSystem.enemy_closest_tile(st, target, st.player_tile)
			var away_dir: Vector2i = GridSystem.direction_away(st, st.player_tile, near_t)
			if away_dir != GridSystem.DIR_NONE:
				GridSystem.displace_unit_dir(st, "enemy", target_uid, away_dir, push_d, engine, 0, null, false)
	elif elem == "thermal":
		if bool(target.get("alive", false)):
			engine._apply_burn(target, int(spec.get("ignite_val", 200)), int(spec.get("ignite_turns", 2)))
	elif elem == "electromagnetic":
		var oc_add: int = int(spec.get("overclock_gain", 1))
		st.em_overclock_stacks = mini(6, st.em_overclock_stacks + oc_add)
		if bool(target.get("alive", false)):
			var em_sts: Dictionary = target.get("statuses", {}) as Dictionary
			engine._add_status(em_sts, "charge", int(spec.get("charge_gain", 1)), 4, true)
			var ch_cur: Dictionary = em_sts["charge"] as Dictionary
			ch_cur["value"] = mini(4, int(ch_cur.get("value", 1)))
			target["statuses"] = em_sts
		var chain_dmg: int = int(spec.get("effective_chain_dmg", 250))
		if chain_dmg > 0:
			var adj_enemy: Dictionary = _find_nearest_other_enemy(st, target_uid, target_tile)
			if not adj_enemy.is_empty():
				engine.deal_direct_damage_to_enemy(int(adj_enemy.get("uid", -1)), chain_dmg, false, "prosthetic_em_chain")
	elif elem == "pressure":
		# Front-row splash against enemies in same row as target
		var splash_pct: int = int(spec.get("front_row_splash_pct", 55))
		var splash_dmg: int = int(floor(float(final_dmg * splash_pct) / 100.0))
		if splash_dmg > 0:
			var tgt_row: int = st.tile_y(target_tile)
			for other_p: Dictionary in st.get_alive_enemies():
				if int(other_p.get("uid", -1)) == target_uid:
					continue
				if st.tile_y(int(other_p.get("tile", 0))) == tgt_row:
					engine.deal_direct_damage_to_enemy(int(other_p.get("uid", -1)), splash_dmg, false, "prosthetic_pressure_row")
	elif elem == "radiation":
		if bool(target.get("alive", false)):
			engine._apply_pollution(target, int(spec.get("pollution_dmg", 250)), int(spec.get("pollution_stacks", 2)))
	elif elem == "biochemical":
		if bool(target.get("alive", false)):
			var bio_sts: Dictionary = target.get("statuses", {}) as Dictionary
			engine._add_status(bio_sts, "corrode", int(spec.get("corrode_val", 350)), int(spec.get("corrode_turns", 2)), false)
			target["statuses"] = bio_sts
		var base_heal: int = int(spec.get("effective_heal", 180))
		if base_heal > 0:
			var hp_pre_b: int = st.player_hp
			engine._heal_player(base_heal, "prosthetic_biochemical")
			heal_gained += maxi(0, st.player_hp - hp_pre_b)

	# Prosthetic Weapon Mods (played during this battle)
	var cleave_pct: int = int(st.prosthetic_mods.get("cleave", 0))
	if cleave_pct > 0:
		var adj_c: Dictionary = _find_nearest_other_enemy(st, target_uid, target_tile)
		if not adj_c.is_empty():
			var c_dmg: int = int(floor(float(final_dmg * cleave_pct) / 100.0))
			if c_dmg > 0:
				engine.deal_direct_damage_to_enemy(int(adj_c.get("uid", -1)), c_dmg, false, "prosthetic_cleave")

	var ls_pct: int = int(st.prosthetic_mods.get("lifesteal_pct", 0))
	if ls_pct > 0 and total_hp_dmg > 0:
		var ls_heal: int = int(floor(float(total_hp_dmg * ls_pct) / 100.0))
		if ls_heal > 0:
			var hp_pre_ls: int = st.player_hp
			engine._heal_player(ls_heal, "prosthetic_lifesteal")
			heal_gained += maxi(0, st.player_hp - hp_pre_ls)

	if bool(st.prosthetic_mods.get("overdrive_stun", false)) and is_overdrive and bool(target.get("alive", false)):
		var os_sts: Dictionary = target.get("statuses", {}) as Dictionary
		engine._add_status(os_sts, "stun", 1, 1, false)
		engine._add_status(os_sts, "weaken", 1, 1, false)
		target["statuses"] = os_sts

	st.logs.append("PROSTHETIC_STRIKE %s (%s) overdrive=%s dmg=%d sh=%d heal=%d" % [
		str(spec["name"]), elem, str(is_overdrive), final_dmg, shield_gained, heal_gained
	])
	st.push_visual_event({
		"type": "prosthetic_strike",
		"element": elem,
		"strike_id": str(spec["id"]),
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"target_uid": target_uid,
		"target_tile": target_tile,
		"damage": final_dmg,
		"hp_damage": total_hp_dmg,
		"shield": shield_gained,
		"heal": heal_gained,
		"uses_remaining": maxi(0, max_uses - st.prosthetic_strike_uses_this_turn),
	})
	engine._check_battle_end()
	return {
		"ok": true,
		"element": elem,
		"strike_name": str(spec["name"]),
		"overdrive": is_overdrive,
		"damage": final_dmg,
		"hp_damage": total_hp_dmg,
		"shield": shield_gained,
		"heal": heal_gained,
		"target_uid": target_uid,
		"uses_remaining": maxi(0, max_uses - st.prosthetic_strike_uses_this_turn),
	}


static func _find_nearest_other_enemy(st: BattleState, exclude_uid: int, origin_tile: int) -> Dictionary:
	var best: Dictionary = {}
	var best_d: int = 999
	for e: Dictionary in st.get_alive_enemies():
		if int(e.get("uid", -1)) == exclude_uid:
			continue
		var d: int = GridSystem.enemy_distance_to_tile(st, e, origin_tile)
		if d < best_d:
			best_d = d
			best = e
	return best
