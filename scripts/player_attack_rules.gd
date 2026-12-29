extends RefCounted

const ACTION_DASH := "dash"
const ACTION_GUARD := "guard"
const ACTION_WHIRL := "whirl"
const ACTION_THRUST := "thrust"
const ACTION_CRESCENT := "crescent"
const ACTION_BACKSTEP := "backstep"
const ACTION_VAULT := "vault"
const ACTION_RIPOSTE := "riposte"
const ACTION_SUNDER := "sunder"
const ACTION_FEINT := "feint"
const ACTION_RUNE_CLEAVE := "rune_cleave"
const ACTION_SLOT_C := "slot_c"
const ACTION_SLOT_V := "slot_v"
const ACTION_NORMAL_INTERRUPT := "normal_interrupt"
const ACTION_WAIT := "wait"
const ACTION_RESTART := "restart"


static func action_for_key(keycode: Key, physical_keycode: Key) -> String:
	if keycode == KEY_SHIFT or physical_keycode == KEY_SHIFT:
		return ACTION_DASH
	match keycode:
		KEY_F:
			return ACTION_GUARD
		KEY_E:
			return ACTION_WHIRL
		KEY_Q:
			return ACTION_THRUST
		KEY_C:
			return ACTION_SLOT_C
		KEY_V:
			return ACTION_SLOT_V
		KEY_SPACE, KEY_PERIOD:
			return ACTION_WAIT
	return ""


static func direction_for_key(keycode: Key) -> Vector2i:
	match keycode:
		KEY_W, KEY_UP, KEY_K:
			return Vector2i.UP
		KEY_S, KEY_DOWN, KEY_J:
			return Vector2i.DOWN
		KEY_A, KEY_LEFT, KEY_H:
			return Vector2i.LEFT
		KEY_D, KEY_RIGHT, KEY_L:
			return Vector2i.RIGHT
	return Vector2i.ZERO


static func next_combo_step(current_combo: int, max_combo: int) -> int:
	return mini(current_combo + 1, max_combo)


static func is_combo_finisher(combo_step: int, max_combo: int) -> bool:
	return combo_step >= max_combo


static func combo_ratio(combo_step: int, max_combo: int) -> float:
	return clampf(float(combo_step) / float(maxi(max_combo, 1)), 0.0, 1.0)


static func next_strike_label(combo: int, max_combo: int, arc_charge: int, max_arc_charge: int, edge_charges: int, momentum: int, max_momentum: int, sweep_seal_charges: int = 0) -> String:
	var parts: Array[String] = []
	if combo >= max_combo - 1:
		parts.append("终结")
	elif combo > 0:
		parts.append(str(combo + 1) + "段")
	if sweep_seal_charges > 0:
		parts.append("横扫")
	if arc_charge >= max_arc_charge:
		parts.append("电弧")
	if edge_charges > 0:
		parts.append("刃锋")
	if momentum >= max_momentum:
		parts.append("战意")
	if parts.is_empty():
		return ""
	return "下击:" + "+".join(parts)


static func next_strike_color(combo: int, max_combo: int, arc_charge: int, max_arc_charge: int, edge_charges: int, momentum: int, max_momentum: int, sweep_seal_charges: int = 0) -> Color:
	if sweep_seal_charges > 0 and combo >= max_combo - 1:
		return Color(1.0, 0.92, 0.46, 1.0)
	if arc_charge >= max_arc_charge and combo >= max_combo - 1:
		return Color(1.0, 0.94, 0.50, 1.0)
	if combo >= max_combo - 1:
		return Color(1.0, 0.82, 0.28, 1.0)
	if edge_charges > 0 or momentum >= max_momentum:
		return Color(1.0, 0.74, 0.24, 1.0)
	if arc_charge >= max_arc_charge:
		return Color(1.0, 0.92, 0.48, 1.0)
	return Color(0.58, 1.0, 0.88, 1.0)


static func next_strike_badge_profile(combo: int, max_combo: int, arc_charge: int, max_arc_charge: int, edge_charges: int, momentum: int, max_momentum: int, sweep_seal_charges: int = 0) -> Dictionary:
	var label := next_strike_label(combo, max_combo, arc_charge, max_arc_charge, edge_charges, momentum, max_momentum, sweep_seal_charges)
	if label == "":
		return {"active": false}
	var finisher_soon := combo >= max_combo - 1
	var loaded := sweep_seal_charges > 0 or arc_charge >= max_arc_charge or edge_charges > 0 or momentum >= max_momentum
	var width := clampf(48.0 + float(label.length()) * 4.0, 72.0, 132.0)
	return {
		"active": true,
		"text": label,
		"color": next_strike_color(combo, max_combo, arc_charge, max_arc_charge, edge_charges, momentum, max_momentum, sweep_seal_charges),
		"background_color": Color(0.025, 0.025, 0.02, 0.82 if finisher_soon or loaded else 0.74),
		"rail_color": Color(1.0, 0.84, 0.28, 0.44) if finisher_soon else Color(0.58, 1.0, 0.88, 0.30),
		"position": Vector2(-width * 0.5, -15.0),
		"size": Vector2(width, 10.0),
		"label_position": Vector2(-width * 0.5, -18.0),
		"label_size": Vector2(width, 14.0),
		"font_size": 6 if label.length() > 18 else 7,
		"rail_height": 2.0,
	}


static func hud_combat_summary_profile(intent_count: int, intent_label: String, intent_priority: int, combo: int, max_combo: int, arc_charge: int, max_arc_charge: int, edge_charges: int, momentum: int, max_momentum: int, sweep_seal_charges: int = 0, pickup_attack_profile: Dictionary = {}, intent_counter_label: String = "", intent_counter_count: int = 0, intent_counter_readiness: Dictionary = {}) -> Dictionary:
	var segments: Array[String] = []
	if intent_count > 0:
		segments.append("蓄力 " + str(intent_count))
	if intent_count > 0 and intent_counter_label != "":
		var counter_segment := str(intent_counter_readiness.get("segment", ""))
		segments.append(counter_segment if counter_segment != "" else "应对 " + intent_counter_label)
	if bool(pickup_attack_profile.get("active", false)):
		segments.append("蓄势")
	if arc_charge > 0:
		segments.append("电弧 " + str(arc_charge) + "/" + str(max_arc_charge))
	if edge_charges > 0:
		segments.append("刃锋 " + str(edge_charges))
	if momentum > 0:
		segments.append("战意 " + str(momentum) + "/" + str(maxi(max_momentum, 1)))
	if sweep_seal_charges > 0:
		segments.append("横扫 " + str(sweep_seal_charges))
	if combo > 0:
		segments.append("连击 " + str(combo) + "/" + str(max_combo))
	var pressure_level := "calm"
	if intent_priority >= 8:
		pressure_level = "critical"
	elif intent_priority >= 6:
		pressure_level = "armed"
	elif intent_count > 0 or combo >= max_combo - 1 or arc_charge >= max_arc_charge or momentum >= max_momentum or bool(pickup_attack_profile.get("active", false)):
		pressure_level = "active"
	return {
		"segments": segments,
		"pressure_level": pressure_level,
		"has_finisher_read": combo >= max_combo - 1 or sweep_seal_charges > 0 or arc_charge >= max_arc_charge or momentum >= max_momentum or bool(pickup_attack_profile.get("active", false)),
	}


static func intent_counter_readiness_profile(counter_action: String, counter_label: String, counter_count: int, cooldowns: Dictionary, guard_active: bool = false) -> Dictionary:
	if counter_label == "":
		return {}
	var cooldown := _counter_action_cooldown(counter_action, cooldowns)
	var status := "就绪"
	if counter_action == ACTION_GUARD and guard_active:
		status = "生效"
	elif cooldown > 0.0:
		status = str(snappedf(cooldown, 0.1)) + "s"
	var count_text := "×" + str(counter_count) if counter_count > 1 else ""
	return {
		"active": true,
		"ready": cooldown <= 0.0 or (counter_action == ACTION_GUARD and guard_active),
		"action": counter_action,
		"label": counter_label,
		"count": counter_count,
		"cooldown": cooldown,
		"status": status,
		"segment": "反制:" + counter_label + count_text + "(" + status + ")",
	}


static func intent_counter_status_badge_profile(readiness: Dictionary) -> Dictionary:
	if readiness.is_empty() or not bool(readiness.get("active", false)):
		return {"active": false}
	var label := str(readiness.get("label", "Answer"))
	var status := str(readiness.get("status", "ready"))
	var text := label + " " + status
	var color := _counter_action_color(str(readiness.get("action", "")), bool(readiness.get("ready", false)))
	var width := clampf(42.0 + float(text.length()) * 3.8, 76.0, 138.0)
	return {
		"active": true,
		"text": text,
		"color": color,
		"background_color": Color(0.025, 0.025, 0.02, 0.78 if bool(readiness.get("ready", false)) else 0.62),
		"rail_color": Color(color.r, color.g, color.b, 0.42 if bool(readiness.get("ready", false)) else 0.24),
		"position": Vector2(-width * 0.5, -42.0),
		"size": Vector2(width, 10.0),
		"label_position": Vector2(-width * 0.5, -45.0),
		"label_size": Vector2(width, 14.0),
		"font_size": 5 if text.length() > 16 else 6,
		"rail_height": 2.0,
	}


static func intent_counter_aura_profile(readiness: Dictionary) -> Dictionary:
	if readiness.is_empty() or not bool(readiness.get("active", false)) or not bool(readiness.get("ready", false)):
		return {"active": false}
	var action := str(readiness.get("action", ""))
	var color := _counter_action_color(action, true)
	var profile := {
		"active": true,
		"color": Color(color.r, color.g, color.b, 0.34),
		"soft_color": Color(color.r, color.g, color.b, 0.18),
		"front_forward": 20.0,
		"front_size": Vector2(32.0, 3.4),
		"side_offset": 10.0,
		"side_size": Vector2(24.0, 2.6),
		"angle": 0.30,
	}
	match action:
		ACTION_GUARD:
			profile["front_forward"] = 13.0
			profile["front_size"] = Vector2(36.0, 4.0)
			profile["side_offset"] = 0.0
			profile["angle"] = 0.0
		ACTION_THRUST:
			profile["front_forward"] = 24.0
			profile["front_size"] = Vector2(38.0, 3.0)
			profile["angle"] = 0.06
		ACTION_SUNDER:
			profile["front_size"] = Vector2(34.0, 4.8)
			profile["angle"] = 0.36
		ACTION_RUNE_CLEAVE:
			profile["front_size"] = Vector2(34.0, 4.0)
			profile["angle"] = 0.56
		ACTION_BACKSTEP, ACTION_FEINT:
			profile["front_forward"] = 16.0
			profile["side_offset"] = 12.0
			profile["angle"] = -0.42
		ACTION_RIPOSTE, ACTION_VAULT:
			profile["front_forward"] = 19.0
			profile["side_offset"] = 11.0
			profile["angle"] = 0.44
	profile["cue_marks"] = _intent_counter_aura_cue_marks(action, color, clampi(int(readiness.get("count", 1)), 1, 4))
	return profile


static func _intent_counter_aura_cue_marks(action: String, color: Color, counter_count: int) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var core_color := Color(color.r, color.g, color.b, 0.24)
	var accent_color := Color(color.r, color.g, color.b, 0.16)
	match action:
		ACTION_GUARD:
			marks.append({"forward": 7.0, "side": 0.0, "size": Vector2(42.0, 3.0), "angle": 1.5708, "color": core_color})
			marks.append({"forward": 15.0, "side": 0.0, "size": Vector2(34.0, 2.6), "angle": 1.5708, "color": accent_color})
		ACTION_THRUST:
			marks.append({"forward": 31.0, "side": 0.0, "size": Vector2(26.0, 2.0), "angle": 0.0, "color": core_color})
			marks.append({"forward": 23.0, "side": -7.0, "size": Vector2(20.0, 1.8), "angle": 0.10, "color": accent_color})
			marks.append({"forward": 23.0, "side": 7.0, "size": Vector2(20.0, 1.8), "angle": -0.10, "color": accent_color})
		ACTION_SUNDER:
			marks.append({"forward": 20.0, "side": -8.0, "size": Vector2(31.0, 3.4), "angle": 0.52, "color": core_color})
			marks.append({"forward": 21.0, "side": 9.0, "size": Vector2(25.0, 2.6), "angle": -0.32, "color": accent_color})
		ACTION_RUNE_CLEAVE:
			marks.append({"forward": 18.0, "side": -12.0, "size": Vector2(30.0, 2.8), "angle": 0.72, "color": core_color})
			marks.append({"forward": 18.0, "side": 12.0, "size": Vector2(30.0, 2.8), "angle": -0.72, "color": Color(color.r, color.g, color.b, 0.14)})
		ACTION_RIPOSTE:
			marks.append({"forward": 18.0, "side": -11.0, "size": Vector2(27.0, 2.4), "angle": -0.46, "color": core_color})
			marks.append({"forward": 25.0, "side": 9.0, "size": Vector2(24.0, 2.2), "angle": 0.38, "color": accent_color})
		ACTION_VAULT:
			marks.append({"forward": 15.0, "side": -13.0, "size": Vector2(20.0, 2.4), "angle": -0.64, "color": core_color})
			marks.append({"forward": 27.0, "side": 12.0, "size": Vector2(22.0, 2.2), "angle": 0.34, "color": accent_color})
		ACTION_BACKSTEP:
			marks.append({"forward": -12.0, "side": -12.0, "size": Vector2(20.0, 2.4), "angle": -0.38, "color": core_color})
			marks.append({"forward": -12.0, "side": 12.0, "size": Vector2(20.0, 2.4), "angle": 0.38, "color": accent_color})
		ACTION_FEINT:
			marks.append({"forward": 14.0, "side": -14.0, "size": Vector2(23.0, 2.2), "angle": -0.56, "color": core_color})
			marks.append({"forward": 21.0, "side": 10.0, "size": Vector2(19.0, 2.0), "angle": 0.50, "color": accent_color})
	for i in range(counter_count):
		var pip_side := -9.0 + float(i) * 6.0
		marks.append({
			"forward": -4.0,
			"side": pip_side,
			"size": Vector2(4.0, 2.0),
			"angle": 0.0,
			"color": Color(color.r, color.g, color.b, 0.22),
		})
	return marks


static func intent_counter_match_reward_profile(action: String, interrupted_keys: Array[String], enemy_role: String = "", enemy_type: String = "") -> Dictionary:
	if action == "" or interrupted_keys.is_empty():
		return {"active": false}
	var matched_keys: Array[String] = []
	var highest_priority := 0
	for intent_key in interrupted_keys:
		if _counter_action_matches_intent(action, intent_key):
			matched_keys.append(intent_key)
			highest_priority = maxi(highest_priority, _intent_counter_reward_priority(intent_key))
	if matched_keys.is_empty():
		return {"active": false}
	var match_count := matched_keys.size()
	var elite_pressure := enemy_role == "boss" or enemy_type.begins_with("boss")
	var high_pressure := highest_priority >= 7 or match_count >= 2 or elite_pressure
	var color := _counter_action_color(action, true)
	var action_refund := clampf(0.16 + float(match_count) * 0.06 + (0.08 if high_pressure else 0.0), 0.18, 0.42)
	return {
		"active": true,
		"action": action,
		"label": "Answer " + _counter_action_reward_label(action),
		"matched_count": match_count,
		"priority": highest_priority,
		"high_pressure": high_pressure,
		"color": color,
		"guard_refund": 0.20 + (0.10 if high_pressure else 0.0),
		"focus_refund": action_refund if action == ACTION_THRUST or action == ACTION_NORMAL_INTERRUPT else 0.0,
		"backstep_refund": action_refund if action == ACTION_BACKSTEP else 0.0,
		"vault_refund": action_refund if action == ACTION_VAULT else 0.0,
		"riposte_refund": action_refund if action == ACTION_RIPOSTE else 0.0,
		"sunder_refund": action_refund if action == ACTION_SUNDER else 0.0,
		"feint_refund": action_refund if action == ACTION_FEINT else 0.0,
		"rune_cleave_refund": action_refund if action == ACTION_RUNE_CLEAVE else 0.0,
		"momentum": 1 if high_pressure else 0,
		"edge": 1 if high_pressure and (action == ACTION_SUNDER or action == ACTION_RIPOSTE or action == ACTION_RUNE_CLEAVE) else 0,
		"score": 18 + match_count * 8 + (10 if high_pressure else 0),
	}


static func _counter_action_matches_intent(action: String, intent_key: String) -> bool:
	match action:
		ACTION_GUARD:
			return intent_key == "boss_slam_windup" or intent_key == "charge_windup"
		ACTION_SUNDER:
			return intent_key == "break_windup" or intent_key == "brace_windup"
		ACTION_RUNE_CLEAVE:
			return intent_key == "rune_windup" or intent_key == "summon_windup" or intent_key == "siphon_windup"
		ACTION_NORMAL_INTERRUPT:
			return intent_key == "hex_windup" or intent_key == "oracle_windup" or intent_key == "time_windup" or intent_key == "bind_windup"
		ACTION_THRUST:
			return intent_key == "mender_windup" or intent_key == "rally_windup" or intent_key == "ward_windup" or intent_key == "aim_windup" or intent_key == "lance_windup"
		ACTION_BACKSTEP:
			return intent_key == "ignite_windup" or intent_key == "bombard_windup" or intent_key == "sapper_windup" or intent_key == "conduit_windup" or intent_key == "cast_windup"
		ACTION_FEINT:
			return intent_key == "shadow_windup" or intent_key == "mirror_windup"
		ACTION_RIPOSTE:
			return intent_key == "leap_windup" or intent_key == "duel_windup" or intent_key == "sweep_windup"
		ACTION_VAULT:
			return intent_key == "snare_windup" or intent_key == "spore_windup"
	return false


static func _intent_counter_reward_priority(intent_key: String) -> int:
	match intent_key:
		"boss_slam_windup", "charge_windup", "leap_windup", "sweep_windup", "duel_windup", "break_windup":
			return 8
		"hex_windup", "oracle_windup", "siphon_windup", "summon_windup", "mender_windup", "brace_windup":
			return 7
		"aim_windup", "time_windup", "lance_windup", "bind_windup":
			return 6
		"ignite_windup", "conduit_windup", "sapper_windup", "ward_windup", "rally_windup", "cast_windup", "bombard_windup", "spore_windup", "mirror_windup", "shadow_windup":
			return 5
	return 3


static func _counter_action_reward_label(action: String) -> String:
	match action:
		ACTION_GUARD:
			return "Guard"
		ACTION_THRUST:
			return "Thrust"
		ACTION_BACKSTEP:
			return "Backstep"
		ACTION_VAULT:
			return "Vault"
		ACTION_RIPOSTE:
			return "Riposte"
		ACTION_SUNDER:
			return "Sunder"
		ACTION_FEINT:
			return "Feint"
		ACTION_RUNE_CLEAVE:
			return "Rune cut"
		ACTION_NORMAL_INTERRUPT:
			return "Interrupt"
	return "Counter"


static func _counter_action_color(counter_action: String, ready: bool) -> Color:
	var color := Color(0.72, 1.0, 0.90, 1.0)
	match counter_action:
		ACTION_GUARD:
			color = Color(0.54, 0.94, 1.0, 1.0)
		ACTION_THRUST:
			color = Color(0.58, 0.94, 1.0, 1.0)
		ACTION_BACKSTEP:
			color = Color(0.62, 1.0, 0.84, 1.0)
		ACTION_VAULT:
			color = Color(0.76, 0.96, 1.0, 1.0)
		ACTION_RIPOSTE:
			color = Color(0.62, 1.0, 0.94, 1.0)
		ACTION_SUNDER:
			color = Color(1.0, 0.78, 0.28, 1.0)
		ACTION_FEINT:
			color = Color(0.82, 0.68, 1.0, 1.0)
		ACTION_RUNE_CLEAVE:
			color = Color(1.0, 0.42, 0.24, 1.0)
	if ready:
		return color
	return color.darkened(0.34)


static func _counter_action_cooldown(counter_action: String, cooldowns: Dictionary) -> float:
	match counter_action:
		ACTION_GUARD:
			return float(cooldowns.get(ACTION_GUARD, 0.0))
		ACTION_THRUST:
			return float(cooldowns.get(ACTION_THRUST, 0.0))
		ACTION_BACKSTEP:
			return float(cooldowns.get(ACTION_BACKSTEP, 0.0))
		ACTION_VAULT:
			return float(cooldowns.get(ACTION_VAULT, 0.0))
		ACTION_RIPOSTE:
			return float(cooldowns.get(ACTION_RIPOSTE, 0.0))
		ACTION_SUNDER:
			return float(cooldowns.get(ACTION_SUNDER, 0.0))
		ACTION_FEINT:
			return float(cooldowns.get(ACTION_FEINT, 0.0))
		ACTION_RUNE_CLEAVE:
			return float(cooldowns.get(ACTION_RUNE_CLEAVE, 0.0))
	return 0.0


static func pickup_attack_status_badge_profile(pickup_attack_profile: Dictionary) -> Dictionary:
	if pickup_attack_profile.is_empty() or not bool(pickup_attack_profile.get("active", false)):
		return {"active": false}
	var label := _short_pickup_attack_label(str(pickup_attack_profile.get("label", "Primed")))
	var color: Color = pickup_attack_profile.get("slash_color", Color(0.72, 1.0, 0.86, 1.0))
	var width := clampf(42.0 + float(label.length()) * 4.4, 70.0, 126.0)
	return {
		"active": true,
		"text": label,
		"color": color,
		"background_color": Color(0.025, 0.025, 0.02, 0.78),
		"rail_color": Color(color.r, color.g, color.b, 0.38),
		"position": Vector2(-width * 0.5, -28.0),
		"size": Vector2(width, 10.0),
		"label_position": Vector2(-width * 0.5, -31.0),
		"label_size": Vector2(width, 14.0),
		"font_size": 6 if label.length() > 16 else 7,
		"rail_height": 2.0,
	}


static func pickup_attack_aura_profile(pickup_attack_profile: Dictionary) -> Dictionary:
	if pickup_attack_profile.is_empty() or not bool(pickup_attack_profile.get("active", false)):
		return {"active": false}
	var color: Color = pickup_attack_profile.get("slash_color", Color(0.72, 1.0, 0.86, 0.92))
	var style := str(pickup_attack_profile.get("weapon_style", "slash"))
	var trail_bonus := float(pickup_attack_profile.get("trail_width_bonus", 0.0))
	var reach_bonus := float(pickup_attack_profile.get("lunge_bonus", 0.0))
	var profile := {
		"active": true,
		"color": Color(color.r, color.g, color.b, clampf(color.a * 0.42, 0.24, 0.48)),
		"soft_color": Color(color.r, color.g, color.b, clampf(color.a * 0.22, 0.14, 0.28)),
		"core_size": Vector2(28.0 + reach_bonus * 1.6, 3.0 + trail_bonus * 2.0),
		"core_forward": 17.0 + reach_bonus * 0.9,
		"core_side": 0.0,
		"core_angle": 0.0,
		"echo_size": Vector2(21.0 + reach_bonus, 2.4 + trail_bonus),
		"echo_forward": 12.0,
		"echo_side": 8.0,
		"echo_angle": 0.42,
		"second_echo": true,
	}
	match style:
		ACTION_THRUST:
			profile["core_size"] = Vector2(34.0 + reach_bonus * 2.0, 3.0 + trail_bonus)
			profile["core_forward"] = 22.0 + reach_bonus
			profile["echo_side"] = 5.0
			profile["echo_angle"] = 0.08
		ACTION_RIPOSTE, ACTION_FEINT:
			profile["core_angle"] = 0.28
			profile["echo_angle"] = -0.34
			profile["echo_side"] = 9.0
		ACTION_CRESCENT:
			profile["core_size"] = Vector2(34.0, 4.0 + trail_bonus * 2.0)
			profile["core_angle"] = 0.50
			profile["echo_angle"] = -0.46
			profile["echo_side"] = 10.0
		ACTION_SUNDER:
			profile["core_size"] = Vector2(30.0, 5.0 + trail_bonus * 2.0)
			profile["core_forward"] = 18.0
			profile["core_angle"] = 0.36
			profile["echo_size"] = Vector2(22.0, 3.4)
		ACTION_RUNE_CLEAVE:
			profile["core_angle"] = 0.58
			profile["echo_angle"] = -0.58
			profile["echo_side"] = 12.0
		ACTION_DASH, ACTION_BACKSTEP:
			profile["core_forward"] = 23.0 + reach_bonus
			profile["core_angle"] = 0.16
			profile["echo_side"] = 11.0
	return profile


static func _short_pickup_attack_label(label: String) -> String:
	var cleaned := label.strip_edges()
	if cleaned == "":
		return "Primed"
	if cleaned.ends_with(" primed"):
		cleaned = cleaned.substr(0, cleaned.length() - " primed".length())
	if cleaned.ends_with(" Primed"):
		cleaned = cleaned.substr(0, cleaned.length() - " Primed".length())
	return cleaned + " prime"


static func momentum_aura_profile(momentum: int, max_momentum: int) -> Dictionary:
	if momentum <= 0:
		return {"active": false}
	var cap := maxi(max_momentum, 1)
	var visible_momentum := clampi(momentum, 0, cap)
	var marks: Array[Dictionary] = []
	for i in range(visible_momentum):
		var ratio := float(i + 1) / float(cap)
		var color := Color(1.0, 0.58, 0.16, 0.30).lerp(Color(1.0, 0.82, 0.24, 0.58), ratio)
		marks.append({
			"position": Vector2(-14.0 + float(i) * 10.0, 3.0 + (-1.0 if i % 2 == 0 else 1.0)),
			"size": Vector2(8.0, 3.0),
			"color": color,
		})
	var ready := visible_momentum >= cap
	return {
		"active": true,
		"marks": marks,
		"ready": ready,
		"ready_color": Color(1.0, 0.76, 0.18, 0.40),
		"ready_side_color": Color(1.0, 0.56, 0.12, 0.24),
		"ready_forward": 18.0,
		"ready_side": 7.0,
		"ready_size": Vector2(28.0, 4.0),
		"ready_angle": 0.18,
	}


static func combo_stance_aura_profile(combo: int, max_combo: int) -> Dictionary:
	if combo <= 0:
		return {"active": false}
	var ratio := combo_ratio(combo, max_combo)
	var combo_width := 10.0 + float(combo) * 8.0
	return {
		"active": true,
		"ratio": ratio,
		"combo_bar_position": Vector2(-combo_width * 0.5, 21.0),
		"combo_bar_size": Vector2(combo_width, 4.0),
		"combo_bar_color": Color(0.52, 0.96, 0.84, 0.42).lerp(Color(1.0, 0.76, 0.24, 0.46), ratio),
		"blade_color": Color(0.52, 0.96, 0.84, 0.24).lerp(Color(1.0, 0.78, 0.24, 0.52), ratio),
		"blade_length": 18.0 + ratio * 12.0,
		"blade_width": 3.0 + ratio * 1.7,
		"guard_forward": 12.0 + ratio * 7.0,
		"guard_side": 8.0 - ratio * 2.0,
		"guard_angle": 0.48,
		"secondary": combo >= 2,
		"secondary_forward": 10.0 + ratio * 6.0,
		"secondary_side": -(7.0 - ratio),
		"secondary_length_scale": 0.84,
		"secondary_alpha_scale": 0.70,
		"secondary_angle": -0.46,
		"point": combo >= max_combo - 1,
		"point_forward": 24.0 + ratio * 4.0,
		"point_size": Vector2(28.0, 4.0),
		"point_color": Color(1.0, 0.92, 0.48, 0.34 + ratio * 0.12),
	}


static func finisher_ready_aura_profile(combo: int, max_combo: int, arc_charge: int, max_arc_charge: int, sweep_seal_charges: int = 0) -> Dictionary:
	if combo < max_combo - 1:
		return {"active": false}
	var ratio := combo_ratio(combo, max_combo)
	var gold := Color(1.0, 0.74, 0.22, 0.28).lerp(Color(1.0, 0.92, 0.48, 0.58), ratio)
	return {
		"active": true,
		"color": gold,
		"front_forward": 19.0,
		"side_offset": 8.0,
		"length": 18.0 + ratio * 8.0,
		"width": 4.0 + ratio * 1.4,
		"left_angle": 0.34,
		"right_angle": -0.34,
		"right_alpha_scale": 0.82,
		"arc_ready": arc_charge >= max_arc_charge,
		"arc_forward": 24.0,
		"arc_size": Vector2(30.0, 4.0),
		"arc_color": Color(1.0, 0.96, 0.58, 0.42),
		"sweep_ready": sweep_seal_charges > 0,
		"sweep_forward": 29.0,
		"sweep_size": Vector2(34.0, 3.0),
		"sweep_color": Color(0.70, 1.0, 0.88, 0.38),
	}


static func combo_afterimage_color(combo_step: int, max_combo: int) -> Color:
	if combo_step >= max_combo:
		return Color(1.0, 0.78, 0.24, 0.34)
	if combo_step == 2:
		return Color(0.72, 1.0, 0.86, 0.28)
	return Color(0.92, 1.0, 0.82, 0.22)


static func combo_slash_color(combo_step: int, is_critical: bool, max_combo: int) -> Color:
	if is_critical:
		return Color(1.0, 0.86, 0.28, 0.96)
	if combo_step >= max_combo:
		return Color(1.0, 0.76, 0.22, 0.94)
	if combo_step == 2:
		return Color(0.62, 0.96, 0.86, 0.88)
	return Color(0.86, 0.96, 0.88, 0.84)


static func strike_modifiers(combo_step: int, max_combo: int, momentum: int, max_momentum: int, edge_charges: int, arc_charge: int, max_arc_charge: int, arc_damage: int) -> Dictionary:
	var combo_finisher := is_combo_finisher(combo_step, max_combo)
	var arc_ready := combo_finisher and arc_charge >= max_arc_charge
	return {
		"combo_finisher": combo_finisher,
		"combo_bonus": 1 if combo_finisher else 0,
		"momentum_bonus": 1 if momentum >= max_momentum else 0,
		"edge_bonus": 1 if edge_charges > 0 else 0,
		"arc_ready": arc_ready,
		"arc_bonus": arc_damage if arc_ready else 0,
	}


static func normal_attack_target_profile(target_role: String, target_type: String, had_intent: bool, combo_step: int, max_combo: int, elite_trait: String = "") -> Dictionary:
	var finisher := is_combo_finisher(combo_step, max_combo)
	var support_pressure := target_type == "glass_mender" or target_role == "mender" or target_role == "support"
	var prism_pressure := target_type == "glass_mender" or target_type == "crystal_warden" or target_type == "prism_jailer" or target_role == "timekeeper"
	var command_pressure := target_role == "herald" or target_type == "standard_bearer" or target_type == "war_drummer"
	var rift_pressure := target_type == "rift_harvester"
	var cinder_pressure := target_type == "cinder_bastion"
	var ash_pressure := target_type == "ash_bulwark"
	var gate_lance_pressure := target_type == "gate_lancer"
	var prism_lance_pressure := target_type == "prism_lancer"
	var rail_pressure := target_type == "rail_duelist"
	var pike_pressure := target_type == "pike_captain"
	var deadeye_pressure := target_type == "deadeye"
	var watcher_pressure := target_type == "line_watcher"
	var line_duel_pressure := rail_pressure or pike_pressure or deadeye_pressure or watcher_pressure or prism_lance_pressure
	var echo_pressure := target_type == "echo_duelist"
	var blade_pressure := target_type == "blade_dancer"
	var shadow_pressure := target_type == "shadow_fencer" or target_type == "vault_skulker"
	var combo_wraith_pressure := target_type == "combo_wraith"
	var mist_pressure := target_type == "mist_dancer"
	var plague_pressure := target_type == "plague_bloom"
	var miasma_pressure := target_role == "spore"
	var frost_pressure := target_type == "frostbinder"
	var snare_pressure := frost_pressure or target_role == "trapper" or target_role == "binder"
	var storm_pressure := target_type == "storm_channeler"
	var shock_pressure := target_role == "conductor" or storm_pressure
	var boss_pressure := target_role == "boss"
	var bulwark_elite := elite_trait == "bulwark"
	var swift_elite := elite_trait == "swift"
	var volatile_elite := elite_trait == "volatile"
	var runebound_elite := elite_trait == "runebound"
	var commander_elite := elite_trait == "commander"
	var mirage_elite := elite_trait == "mirage"
	var blight_elite := elite_trait == "blightbound"
	var frost_elite := elite_trait == "frostbound"
	var pressure_target := support_pressure or prism_pressure or command_pressure or rift_pressure or cinder_pressure or ash_pressure or gate_lance_pressure or line_duel_pressure or echo_pressure or blade_pressure or shadow_pressure or combo_wraith_pressure or mist_pressure or plague_pressure or miasma_pressure or snare_pressure or shock_pressure or boss_pressure or bulwark_elite or swift_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite or had_intent
	if not pressure_target:
		return {}
	var color := Color(0.70, 1.0, 0.90, 0.82)
	var label := "Pressure cut"
	var read_style := "intent_break"
	if target_type == "glass_mender":
		color = Color(0.72, 1.0, 0.96, 0.92)
		label = "Glass cut"
		read_style = "glass_mender_break"
	elif target_type == "prism_jailer":
		color = Color(0.72, 1.0, 0.96, 0.90)
		label = "Jailer cut"
		read_style = "jailer_break"
	elif target_type == "rift_harvester":
		color = Color(1.0, 0.64, 0.24, 0.92)
		label = "Rift cut"
		read_style = "rift_break"
	elif target_type == "cinder_bastion":
		color = Color(1.0, 0.58, 0.18, 0.92)
		label = "Cinder cut"
		read_style = "cinder_break"
	elif ash_pressure:
		color = Color(1.0, 0.66, 0.22, 0.94)
		label = "Ash split"
		read_style = "ash_bulwark_break"
	elif gate_lance_pressure:
		color = Color(1.0, 0.84, 0.30, 0.94)
		label = "Gate cut"
		read_style = "gate_lance_break"
	elif prism_lance_pressure:
		color = Color(0.74, 1.0, 0.96, 0.94)
		label = "Prism lance"
		read_style = "prism_lance_break"
	elif rail_pressure:
		color = Color(0.58, 0.96, 1.0, 0.94)
		label = "Rail cut"
		read_style = "rail_duel_break"
	elif pike_pressure:
		color = Color(1.0, 0.82, 0.30, 0.94)
		label = "Pike slip"
		read_style = "pike_line_break"
	elif deadeye_pressure:
		color = Color(0.54, 0.94, 1.0, 0.94)
		label = "Aim break"
		read_style = "deadeye_break"
	elif watcher_pressure:
		color = Color(1.0, 0.86, 0.34, 0.92)
		label = "Sight cut"
		read_style = "pike_line_break"
	elif echo_pressure:
		color = Color(0.50, 1.0, 0.84, 0.94)
		label = "Echo cut"
		read_style = "echo_duelist_break"
	elif blade_pressure:
		color = Color(0.62, 1.0, 0.92, 0.94)
		label = "Blade cut"
		read_style = "blade_dancer_break"
	elif shadow_pressure:
		color = Color(0.76, 0.62, 1.0, 0.94)
		label = "Shadow cut"
		read_style = "shadow_fencer_break" if target_type == "shadow_fencer" else "vault_skulker_break"
	elif combo_wraith_pressure:
		color = Color(1.0, 0.82, 0.30, 0.96)
		label = "Combo cut"
		read_style = "combo_wraith_break"
	elif bulwark_elite:
		color = Color(1.0, 0.86, 0.32, 0.96)
		label = "Bulwark crack"
		read_style = "bulwark_cut"
	elif swift_elite:
		color = Color(0.58, 1.0, 0.90, 0.94)
		label = "Swift pin"
		read_style = "swift_cut"
	elif volatile_elite:
		color = Color(0.78, 1.0, 1.0, 0.94)
		label = "Volatile cool"
		read_style = "volatile_cut"
	elif runebound_elite:
		color = Color(1.0, 0.60, 0.24, 0.94)
		label = "Rune split"
		read_style = "runebound_cut"
	elif commander_elite:
		color = Color(1.0, 0.78, 0.34, 0.94)
		label = "Command cut"
		read_style = "commander_cut"
	elif mirage_elite:
		color = Color(0.86, 0.72, 1.0, 0.94)
		label = "Mirage read"
		read_style = "mirage_cut"
	elif blight_elite:
		color = Color(0.74, 1.0, 0.36, 0.94)
		label = "Blight cut"
		read_style = "blight_cut"
	elif frost_elite:
		color = Color(0.56, 0.98, 1.0, 0.94)
		label = "Frostbind cut"
		read_style = "frostbound_cut"
	elif mist_pressure:
		color = Color(0.78, 0.70, 1.0, 0.94)
		label = "Mist cut"
		read_style = "mist_dancer_break"
	elif plague_pressure:
		color = Color(0.72, 1.0, 0.34, 0.92)
		label = "Plague cut"
		read_style = "plague_cut"
	elif miasma_pressure:
		color = Color(0.62, 1.0, 0.44, 0.88)
		label = "Miasma cut"
		read_style = "miasma_cut"
	elif frost_pressure:
		color = Color(0.58, 0.96, 1.0, 0.92)
		label = "Thaw cut"
		read_style = "thaw_cut"
	elif snare_pressure:
		color = Color(0.64, 1.0, 0.94, 0.88)
		label = "Snare cut"
		read_style = "snare_cut"
	elif storm_pressure:
		color = Color(0.62, 1.0, 1.0, 0.94)
		label = "Storm cut"
		read_style = "storm_cut"
	elif shock_pressure:
		color = Color(0.66, 0.98, 1.0, 0.88)
		label = "Conduit cut"
		read_style = "conduit_cut"
	elif boss_pressure:
		color = Color(1.0, 0.78, 0.28, 0.94)
		label = "Boss cut"
		read_style = "boss_counter_read"
	elif support_pressure:
		color = Color(0.58, 1.0, 0.66, 0.86)
		label = "Mend cut"
		read_style = "support_break"
	elif prism_pressure:
		color = Color(0.78, 1.0, 1.0, 0.86)
		label = "Prism cut"
		read_style = "prism_break"
	elif command_pressure:
		color = Color(1.0, 0.66, 0.92, 0.86)
		label = "Banner cut"
		read_style = "command_break"
	elif had_intent:
		label = "Intent cut"
	var combo_time_bonus := 0.10
	if boss_pressure:
		combo_time_bonus = 0.22
	elif blight_elite or frost_elite or volatile_elite or runebound_elite:
		combo_time_bonus = 0.20
	elif bulwark_elite or commander_elite:
		combo_time_bonus = 0.19
	elif swift_elite:
		combo_time_bonus = 0.18
	elif storm_pressure:
		combo_time_bonus = 0.20
	elif mirage_elite:
		combo_time_bonus = 0.18
	elif line_duel_pressure:
		combo_time_bonus = 0.19
	elif echo_pressure or blade_pressure or shadow_pressure:
		combo_time_bonus = 0.18
	elif combo_wraith_pressure:
		combo_time_bonus = 0.20
	elif frost_pressure:
		combo_time_bonus = 0.19
	elif support_pressure or shock_pressure:
		combo_time_bonus = 0.18
	var focus_refund := 0.0
	if boss_pressure and had_intent:
		focus_refund = 0.14
	elif commander_elite and (had_intent or finisher):
		focus_refund = 0.12
	elif swift_elite and finisher:
		focus_refund = 0.12
	elif mirage_elite and (had_intent or finisher):
		focus_refund = 0.14
	elif line_duel_pressure and (had_intent or finisher):
		focus_refund = 0.16
	elif echo_pressure and finisher:
		focus_refund = 0.12
	elif storm_pressure or (shock_pressure and had_intent):
		focus_refund = 0.16
	var rune_cleave_refund := 0.0
	if boss_pressure and finisher:
		rune_cleave_refund = 0.14
	elif runebound_elite:
		rune_cleave_refund = 0.18 if finisher else 0.10
	elif blight_elite and finisher:
		rune_cleave_refund = 0.14
	elif storm_pressure and finisher:
		rune_cleave_refund = 0.12
	elif prism_lance_pressure and finisher:
		rune_cleave_refund = 0.10
	elif plague_pressure and finisher:
		rune_cleave_refund = 0.10
	var guard_refund := 0.0
	if boss_pressure and had_intent:
		guard_refund = 0.16
	elif bulwark_elite:
		guard_refund = 0.18
	elif volatile_elite:
		guard_refund = 0.16
	elif commander_elite and had_intent:
		guard_refund = 0.14
	elif pike_pressure or deadeye_pressure or watcher_pressure:
		guard_refund = 0.12
	elif frost_elite:
		guard_refund = 0.18
	elif frost_pressure:
		guard_refund = 0.16
	elif blight_elite or snare_pressure or plague_pressure:
		guard_refund = 0.12
	elif miasma_pressure:
		guard_refund = 0.08
	var crescent_refund := 0.0
	if frost_elite and finisher:
		crescent_refund = 0.14
	elif volatile_elite:
		crescent_refund = 0.16
	elif swift_elite and finisher:
		crescent_refund = 0.12
	elif frost_pressure and finisher:
		crescent_refund = 0.12
	elif blight_elite:
		crescent_refund = 0.16
	elif plague_pressure:
		crescent_refund = 0.18
	elif miasma_pressure:
		crescent_refund = 0.14
	elif boss_pressure and finisher:
		crescent_refund = 0.12
	elif rail_pressure or echo_pressure or blade_pressure:
		crescent_refund = 0.12 if finisher else 0.08
	var backstep_refund := 0.0
	if mirage_elite:
		backstep_refund = 0.20
	elif swift_elite:
		backstep_refund = 0.24
	elif volatile_elite and had_intent:
		backstep_refund = 0.12
	elif frost_elite:
		backstep_refund = 0.26
	elif frost_pressure:
		backstep_refund = 0.24
	elif snare_pressure:
		backstep_refund = 0.14
	elif mist_pressure:
		backstep_refund = 0.14
	elif combo_wraith_pressure:
		backstep_refund = 0.18
	elif shadow_pressure:
		backstep_refund = 0.20
	elif rail_pressure or echo_pressure or blade_pressure:
		backstep_refund = 0.12
	var sunder_refund := 0.0
	if boss_pressure:
		sunder_refund = 0.18 if finisher else 0.10
	elif bulwark_elite:
		sunder_refund = 0.18 if finisher else 0.10
	elif commander_elite and finisher:
		sunder_refund = 0.10
	elif ash_pressure or cinder_pressure or gate_lance_pressure or pike_pressure or prism_lance_pressure:
		sunder_refund = 0.14 if finisher else 0.08
	var riposte_refund := 0.0
	if commander_elite and (had_intent or finisher):
		riposte_refund = 0.18
	elif swift_elite and had_intent:
		riposte_refund = 0.14
	elif volatile_elite and had_intent:
		riposte_refund = 0.12
	elif deadeye_pressure or watcher_pressure or rail_pressure:
		riposte_refund = 0.16 if had_intent or finisher else 0.08
	var arc_gain := 0
	if finisher and (boss_pressure or storm_pressure or runebound_elite or prism_lance_pressure):
		arc_gain = 1
	var precision_duel_pressure := line_duel_pressure or echo_pressure or blade_pressure or shadow_pressure
	return {
		"active": true,
		"label": label,
		"color": color,
		"read_style": read_style,
		"damage_bonus": 1 if (finisher and pressure_target) or (had_intent and support_pressure) or target_type == "glass_mender" or target_type == "rift_harvester" or target_type == "cinder_bastion" or ash_pressure or gate_lance_pressure or precision_duel_pressure or combo_wraith_pressure or mist_pressure or plague_pressure or frost_pressure or storm_pressure or boss_pressure or bulwark_elite or swift_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite else 0,
		"combo_time_bonus": combo_time_bonus,
		"focus_refund": focus_refund,
		"rune_cleave_refund": rune_cleave_refund,
		"guard_refund": guard_refund,
		"crescent_refund": crescent_refund,
		"backstep_refund": backstep_refund,
		"sunder_refund": sunder_refund,
		"riposte_refund": riposte_refund,
		"arc_gain": arc_gain,
		"burst_alpha": 0.40 if boss_pressure else (0.36 if finisher or target_type == "glass_mender" or precision_duel_pressure or combo_wraith_pressure or plague_pressure or frost_pressure or storm_pressure or bulwark_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite else 0.26),
		"cross_alpha": 0.32 if boss_pressure else (0.28 if support_pressure or prism_pressure or precision_duel_pressure or plague_pressure or snare_pressure or shock_pressure or bulwark_elite or volatile_elite or runebound_elite or commander_elite or blight_elite or frost_elite else 0.20),
		"line_alpha": 0.24 if had_intent or finisher else 0.16,
		"read_slash_alpha": 0.62 if target_type == "prism_jailer" or target_type == "rift_harvester" or target_type == "cinder_bastion" or ash_pressure or gate_lance_pressure or precision_duel_pressure or combo_wraith_pressure or mist_pressure or plague_pressure or frost_pressure or storm_pressure or boss_pressure or bulwark_elite or swift_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite else (0.52 if prism_pressure or support_pressure or miasma_pressure or snare_pressure or shock_pressure else 0.42),
		"read_slash_width": 4.8 if boss_pressure or gate_lance_pressure or line_duel_pressure or combo_wraith_pressure or storm_pressure or bulwark_elite or runebound_elite or blight_elite or frost_elite else (4.6 if target_type == "prism_jailer" or target_type == "rift_harvester" or target_type == "cinder_bastion" or ash_pressure or echo_pressure or blade_pressure or shadow_pressure or mist_pressure or plague_pressure or frost_pressure or volatile_elite or commander_elite or mirage_elite else (4.0 if prism_pressure or miasma_pressure or snare_pressure or shock_pressure or swift_elite else 3.4)),
		"read_ring_alpha": 0.24 if boss_pressure else (0.22 if target_type == "prism_jailer" or target_type == "glass_mender" or target_type == "cinder_bastion" or ash_pressure or precision_duel_pressure or combo_wraith_pressure or plague_pressure or frost_pressure or storm_pressure or bulwark_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite else 0.14),
		"read_extra_cross": finisher or boss_pressure or gate_lance_pressure or precision_duel_pressure or combo_wraith_pressure or mist_pressure or plague_pressure or snare_pressure or storm_pressure or bulwark_elite or volatile_elite or runebound_elite or commander_elite or mirage_elite or blight_elite or frost_elite or target_type == "prism_jailer" or target_type == "glass_mender" or target_type == "rift_harvester" or target_type == "cinder_bastion" or ash_pressure,
		"label_offset": Vector2(-36, -72) if boss_pressure else (Vector2(-34, -68) if line_duel_pressure or storm_pressure or bulwark_elite or volatile_elite or runebound_elite or commander_elite or blight_elite or frost_elite else (Vector2(-32, -66) if echo_pressure or blade_pressure or shadow_pressure or combo_wraith_pressure or plague_pressure or frost_pressure or swift_elite or mirage_elite else (Vector2(-30, -62) if target_type == "glass_mender" else Vector2(-28, -58)))),
	}


static func finisher_target_read_profile(combo_step: int, max_combo: int, target_profile: Dictionary, arc_ready: bool = false, edge_ready: bool = false, momentum_ready: bool = false, sweep_ready: bool = false) -> Dictionary:
	if not is_combo_finisher(combo_step, max_combo) or target_profile.is_empty():
		return {"active": false}
	var read_style := str(target_profile.get("read_style", "intent_break"))
	var color: Color = target_profile.get("color", Color(1.0, 0.82, 0.28, 0.92))
	var resource_count := (1 if arc_ready else 0) + (1 if edge_ready else 0) + (1 if momentum_ready else 0) + (1 if sweep_ready else 0)
	var motif := _finisher_target_motif(read_style)
	var label := str(target_profile.get("label", "Finisher"))
	if sweep_ready:
		label = "Sweep " + label
	elif arc_ready:
		label = "Arc " + label
	elif momentum_ready or edge_ready:
		label = "Loaded " + label
	return {
		"active": true,
		"motif": motif,
		"label": label,
		"color": Color(color.r, color.g, color.b, 1.0),
		"accent": _finisher_target_accent(motif, color, arc_ready, sweep_ready),
		"burst_alpha": 0.30 + float(resource_count) * 0.045,
		"ring_alpha": 0.20 + float(resource_count) * 0.035,
		"line_width": 4.4 + float(resource_count) * 0.42,
		"duration": 0.18 + float(resource_count) * 0.015,
		"label_offset": Vector2(-38, -82) if motif == "boss" else Vector2(-34, -74),
		"marks": _finisher_target_marks(motif, color, resource_count),
	}


static func _finisher_target_motif(read_style: String) -> String:
	if read_style == "boss_counter_read" or read_style == "boss_break":
		return "boss"
	if read_style == "ash_bulwark_break" or read_style == "cinder_break" or read_style == "gate_lance_break" or read_style == "bulwark_cut":
		return "heavy"
	if read_style == "rail_duel_break" or read_style == "pike_line_break" or read_style == "deadeye_break" or read_style == "prism_lance_break":
		return "lane"
	if read_style == "mirage_cut" or read_style == "swift_cut" or read_style == "jailer_break" or read_style == "prism_break" or read_style == "rift_break":
		return "precision"
	if read_style == "storm_cut" or read_style == "conduit_cut" or read_style == "runebound_cut":
		return "storm"
	if read_style == "plague_cut" or read_style == "miasma_cut" or read_style == "blight_cut":
		return "hazard"
	if read_style == "frost_cut" or read_style == "thaw_cut" or read_style == "snare_cut" or read_style == "frostbound_cut" or read_style == "volatile_cut":
		return "control"
	if read_style == "command_break" or read_style == "commander_cut" or read_style == "support_break" or read_style == "glass_mender_break":
		return "support"
	if read_style == "combo_wraith_break":
		return "combo"
	return "intent"


static func _finisher_target_accent(motif: String, color: Color, arc_ready: bool, sweep_ready: bool) -> Color:
	if sweep_ready:
		return Color(0.70, 1.0, 0.88, 1.0)
	if arc_ready:
		return Color(1.0, 0.96, 0.58, 1.0)
	match motif:
		"precision", "lane", "storm":
			return Color(0.62, 1.0, 0.94, 1.0)
		"hazard":
			return Color(0.74, 1.0, 0.46, 1.0)
		"control", "support":
			return Color(1.0, 0.92, 0.48, 1.0)
	return Color(color.r, color.g, color.b, 1.0).lerp(Color(1.0, 0.92, 0.48, 1.0), 0.38)


static func _finisher_target_marks(motif: String, color: Color, resource_count: int) -> Array[Dictionary]:
	var alpha := 0.36 + float(resource_count) * 0.04
	var primary := Color(color.r, color.g, color.b, alpha)
	var secondary := Color(color.r, color.g, color.b, alpha * 0.62)
	var marks: Array[Dictionary] = []
	match motif:
		"boss", "heavy":
			marks.append(_finisher_target_mark(-22.0, -10.0, 22.0, 13.0, primary, 5.2))
			marks.append(_finisher_target_mark(-11.0, 12.0, 12.0, -13.0, secondary, 3.4))
			marks.append(_finisher_target_mark(0.0, -22.0, 0.0, 22.0, secondary, 2.8))
		"lane":
			marks.append(_finisher_target_mark(-5.0, -26.0, 5.0, 28.0, primary, 3.4))
			marks.append(_finisher_target_mark(-18.0, -10.0, 20.0, -5.0, secondary, 2.6))
			marks.append(_finisher_target_mark(-20.0, 8.0, 18.0, 12.0, secondary, 2.6))
		"precision", "combo":
			marks.append(_finisher_target_mark(-8.0, -22.0, 8.0, 24.0, primary, 3.2))
			marks.append(_finisher_target_mark(15.0, -16.0, -15.0, 18.0, secondary, 2.4))
			if motif == "combo":
				marks.append(_finisher_target_mark(-18.0, 0.0, 18.0, 0.0, secondary, 2.2))
		"storm":
			marks.append(_finisher_target_mark(-20.0, -8.0, 20.0, 10.0, primary, 3.8))
			marks.append(_finisher_target_mark(-2.0, -24.0, 2.0, 24.0, secondary, 2.8))
			marks.append(_finisher_target_mark(16.0, -18.0, -10.0, 10.0, secondary, 2.2))
		"hazard", "control":
			marks.append(_finisher_target_mark(-19.0, -6.0, 19.0, 8.0, primary, 3.8))
			marks.append(_finisher_target_mark(-14.0, 16.0, 14.0, -14.0, secondary, 2.5))
			marks.append(_finisher_target_mark(-21.0, 12.0, 21.0, 12.0, secondary, 2.0))
		"support":
			marks.append(_finisher_target_mark(-21.0, -8.0, 21.0, 8.0, primary, 3.6))
			marks.append(_finisher_target_mark(-16.0, 12.0, 16.0, -12.0, secondary, 2.4))
		_:
			marks.append(_finisher_target_mark(-18.0, -8.0, 18.0, 10.0, primary, 3.4))
			marks.append(_finisher_target_mark(12.0, -14.0, -12.0, 16.0, secondary, 2.3))
	return marks


static func _finisher_target_mark(from_side: float, from_forward: float, to_side: float, to_forward: float, color: Color, width: float) -> Dictionary:
	return {
		"from_side": from_side,
		"from_forward": from_forward,
		"to_side": to_side,
		"to_forward": to_forward,
		"color": color,
		"width": width,
	}


static func dash_strike_profile(target_role: String, target_type: String, had_intent: bool, moved: int, current_combo: int, max_combo: int) -> Dictionary:
	var next_combo := next_combo_step(current_combo, max_combo)
	var full_dash := moved >= 2
	var close_duel_pressure := _is_close_duel_pressure_target(target_role, target_type)
	var boss_pressure := target_role == "boss"
	var ash_pressure := target_type == "ash_bulwark"
	var combo_wraith_pressure := target_type == "combo_wraith"
	var mist_pressure := target_type == "mist_dancer"
	var shadow_pressure := target_type == "shadow_fencer" or target_type == "vault_skulker" or combo_wraith_pressure or mist_pressure
	var sightline_pressure := target_type == "deadeye" or target_type == "line_watcher" or target_role == "marksman"
	var heavy_pressure := boss_pressure or ash_pressure or target_type == "cinder_bastion" or target_type == "gate_lancer"
	var pressure_target := heavy_pressure or close_duel_pressure or target_role == "marksman" or target_role == "caster" or target_role == "bombardier" or target_role == "igniter" or target_role == "conductor" or target_role == "mirror" or target_role == "timekeeper" or target_role == "hexbinder" or target_role == "oracle" or target_role == "runesmith" or target_type == "deadeye" or target_type == "line_watcher" or target_type == "storm_channeler"
	var damage_bonus := 1 + (1 if had_intent or pressure_target else 0) + (1 if full_dash and pressure_target else 0)
	var label := "Dash slash"
	if boss_pressure:
		label = "Boss dash"
	elif target_type == "gale_harrier":
		label = "Gale dash"
	elif target_type == "vault_skulker":
		label = "Vault dash"
	elif target_type == "mist_dancer":
		label = "Mist dash"
	elif target_type == "shadow_fencer":
		label = "Shadow dash"
	elif target_type == "echo_duelist":
		label = "Echo dash"
	elif combo_wraith_pressure:
		label = "Combo dash"
	elif target_type == "blade_dancer":
		label = "Dance dash"
	elif target_type == "storm_channeler":
		label = "Storm dash"
	elif ash_pressure:
		label = "Ash dash"
	elif target_role == "conductor":
		label = "Shock dash"
	elif had_intent:
		label = "Intent dash"
	elif pressure_target:
		label = "Pressure dash"
	var dash_style := "heavy" if heavy_pressure else ("combo" if combo_wraith_pressure else ("mist" if mist_pressure else ("shadow" if shadow_pressure else ("sightline" if sightline_pressure else ("shock" if target_role == "conductor" or target_type == "storm_channeler" else ("duel" if close_duel_pressure else "dash"))))))
	return {
		"damage_bonus": damage_bonus,
		"pressure_target": pressure_target,
		"full_dash": full_dash,
		"dash_style": dash_style,
		"cooldown_scale": 0.68 if full_dash and (pressure_target or had_intent) else (0.78 if pressure_target or had_intent else 0.88),
		"combo_time_bonus": 0.22 if pressure_target or had_intent else 0.10,
		"guard_refund": 0.16 if had_intent else 0.0,
		"riposte_refund": 0.18 if full_dash and (had_intent or close_duel_pressure or boss_pressure) else 0.0,
		"label": label,
		"action_text": label + " hits ",
		"color": Color(0.66, 1.0, 0.90, 0.94) if not pressure_target else (Color(0.64, 1.0, 1.0, 0.96) if target_role == "conductor" or target_type == "storm_channeler" else (Color(0.64, 1.0, 0.88, 0.96) if close_duel_pressure else Color(1.0, 0.86, 0.34, 0.96))),
		"trail_color": Color(0.50, 0.96, 0.90, 0.42) if not pressure_target else (Color(0.58, 1.0, 1.0, 0.48) if target_role == "conductor" or target_type == "storm_channeler" else (Color(0.54, 1.0, 0.88, 0.48) if close_duel_pressure else Color(1.0, 0.76, 0.24, 0.46))),
		"impact_color": Color(0.50, 0.96, 0.90, 0.44) if not pressure_target else (Color(0.62, 1.0, 1.0, 0.52) if target_role == "conductor" or target_type == "storm_channeler" else (Color(1.0, 0.88, 0.34, 0.50) if close_duel_pressure else Color(1.0, 0.82, 0.30, 0.48))),
		"line_width": 8.2 if boss_pressure and full_dash else (7.5 if full_dash else 6.0),
		"afterimage_steps": 3 if full_dash or mist_pressure or shadow_pressure else 2,
		"afterimage_alpha_scale": 1.22 if mist_pressure or combo_wraith_pressure else (1.12 if shadow_pressure or sightline_pressure else (1.06 if pressure_target else 1.0)),
		"side_line_alpha": 0.24 if mist_pressure or combo_wraith_pressure else (0.20 if shadow_pressure or sightline_pressure else (0.16 if pressure_target else 0.0)),
		"impact_ring_alpha": 0.38 if heavy_pressure else (0.30 if mist_pressure or combo_wraith_pressure or shadow_pressure or sightline_pressure else (0.22 if pressure_target else 0.0)),
		"cross_cut": heavy_pressure or combo_wraith_pressure or mist_pressure or sightline_pressure,
		"weapon_style": ACTION_SUNDER if heavy_pressure else (ACTION_FEINT if mist_pressure or shadow_pressure else (ACTION_THRUST if sightline_pressure else ACTION_DASH)),
		"combo_step": next_combo,
	}


static func guard_counter_profile(incoming_damage: int, player_attack: int, guard_counter_bonus: int, arc_ready: bool, edge_charges: int, momentum: int, max_momentum: int, arc_damage: int) -> Dictionary:
	var edge_bonus := 1 if edge_charges > 0 else 0
	var momentum_ready := momentum >= max_momentum
	var counter_damage := maxi(1, player_attack + guard_counter_bonus + (arc_damage if arc_ready else 0) + edge_bonus + (1 if momentum_ready else 0))
	var primary_color := Color(0.54, 0.96, 1.0, 0.92)
	var accent_color := Color(0.72, 1.0, 0.94, 1.0)
	if arc_ready:
		primary_color = Color(1.0, 0.92, 0.48, 0.96)
		accent_color = Color(0.62, 1.0, 0.94, 1.0)
	elif edge_bonus > 0 or momentum_ready:
		primary_color = Color(0.72, 1.0, 0.90, 0.94)
		accent_color = Color(1.0, 0.86, 0.34, 1.0)
	return {
		"damage": counter_damage,
		"edge_bonus": edge_bonus,
		"consume_momentum": momentum_ready,
		"momentum_gain": 0 if momentum_ready else 1,
		"primary_color": primary_color,
		"accent_color": accent_color,
		"block_label": "Block -" + str(incoming_damage),
		"counter_label": "Arc Parry" if arc_ready else ("Edge Parry" if edge_bonus > 0 else ("Heavy Parry" if momentum_ready else "Parry")),
		"line_width": 11.0 if arc_ready else (10.0 if edge_bonus > 0 or momentum_ready else 9.0),
		"counter_slash_color": Color(accent_color.r, accent_color.g, accent_color.b, 0.54),
		"counter_slash_width": 5.2 if arc_ready else (4.8 if edge_bonus > 0 or momentum_ready else 4.0),
		"guard_plate_color": Color(primary_color.r, primary_color.g, primary_color.b, 0.34),
		"guard_plate_width": 5.0 if arc_ready else 4.0,
		"rebound_color": Color(accent_color.r, accent_color.g, accent_color.b, 0.28),
		"rebound_width": 3.4 if arc_ready else 2.8,
		"burst_alpha": 0.56 if arc_ready or edge_bonus > 0 or momentum_ready else 0.46,
		"spark_count": 5 if arc_ready else (4 if edge_bonus > 0 or momentum_ready else 3),
		"shake_duration": 0.070 if arc_ready or momentum_ready else 0.052,
		"shake_strength": 1.55 if arc_ready or momentum_ready else 1.22,
	}


static func guard_stance_profile(arc_ready: bool, edge_charges: int, momentum: int, max_momentum: int, counter_bonus: int) -> Dictionary:
	var edge_ready := edge_charges > 0
	var momentum_ready := momentum >= max_momentum
	var primary := Color(0.42, 0.92, 1.0, 0.34)
	var accent := Color(0.54, 0.94, 1.0, 0.82)
	var rail := Color(0.72, 1.0, 0.94, 0.30)
	var label := "Guard"
	if arc_ready:
		primary = Color(1.0, 0.92, 0.48, 0.42)
		accent = Color(1.0, 0.94, 0.54, 0.88)
		rail = Color(0.62, 1.0, 0.94, 0.34)
		label = "Arc Guard"
	elif edge_ready or momentum_ready:
		primary = Color(0.72, 1.0, 0.90, 0.38)
		accent = Color(1.0, 0.84, 0.34, 0.86)
		rail = Color(0.72, 1.0, 0.90, 0.32)
		label = "Loaded Guard"
	if counter_bonus > 0:
		label = "Riposte Guard"
		rail = Color(1.0, 0.82, 0.28, 0.38)
	return {
		"burst_color": primary,
		"cross_color": Color(primary.r, primary.g, primary.b, 0.26),
		"bar_color": accent,
		"rail_color": rail,
		"bar_position": Vector2(-18, 15),
		"bar_size": Vector2(36 + float(counter_bonus) * 4.0, 5),
		"bar_scale": Vector2(1.12 + (0.04 if arc_ready or edge_ready or momentum_ready else 0.0), 1.0),
		"side_plate_color": Color(accent.r, accent.g, accent.b, 0.26),
		"side_plate_width": 3.0,
		"label": label,
		"text_color": Color(accent.r, accent.g, accent.b, 1.0),
		"afterimage_color": Color(primary.r, primary.g, primary.b, 0.20 if arc_ready or edge_ready or momentum_ready else 0.0),
	}


static func arc_finisher_visual_profile(target_role: String, target_type: String, target_elite: bool = false) -> Dictionary:
	var control_pressure := target_role == "runesmith" or target_role == "warder" or target_role == "timekeeper" or target_role == "oracle" or target_role == "hexbinder" or target_role == "siphoner" or target_type == "clockwarden" or target_type == "gate_mason"
	var heavy_pressure := target_role == "boss" or target_elite
	var primary_color := Color(1.0, 0.92, 0.48, 0.64)
	var secondary_color := Color(1.0, 0.78, 0.24, 0.44)
	var accent_color := Color(1.0, 0.96, 0.64, 0.38)
	var burst_color := Color(1.0, 0.88, 0.34, 0.66)
	var label := "Arc release"
	if target_type == "oath_archon":
		primary_color = Color(1.0, 0.86, 0.46, 0.72)
		secondary_color = Color(0.92, 0.78, 1.0, 0.50)
		accent_color = Color(0.62, 1.0, 0.86, 0.42)
		burst_color = Color(1.0, 0.86, 0.46, 0.74)
		label = "Archon arc"
	elif control_pressure:
		primary_color = Color(0.92, 0.78, 1.0, 0.68)
		secondary_color = Color(1.0, 0.86, 0.34, 0.48)
		accent_color = Color(0.62, 1.0, 0.86, 0.40)
		burst_color = Color(0.92, 0.78, 1.0, 0.68)
		label = "Prism arc" if target_type == "clockwarden" or target_type == "gate_mason" else "Control arc"
	elif heavy_pressure:
		primary_color = Color(1.0, 0.82, 0.30, 0.72)
		secondary_color = Color(1.0, 0.54, 0.22, 0.50)
		accent_color = Color(0.82, 0.66, 1.0, 0.40)
		burst_color = Color(1.0, 0.76, 0.24, 0.74)
		label = "Boss arc" if target_role == "boss" else "Heavy arc"
	return {
		"primary_color": primary_color,
		"secondary_color": secondary_color,
		"accent_color": accent_color,
		"burst_color": burst_color,
		"line_width": 10.5 if heavy_pressure else (10.0 if control_pressure else 9.0),
		"cross_width": 7.0 if heavy_pressure or control_pressure else 6.0,
		"echo_width": 4.8 if control_pressure else 4.0,
		"burst_radius": 2 if heavy_pressure else 1,
		"shake": 2.45 if heavy_pressure else (2.20 if control_pressure else 2.0),
		"label": label,
	}


static func stormbreaker_arc_profile(target_role: String, target_type: String) -> Dictionary:
	var storm_pressure := target_type == "storm_channeler"
	var shock_pressure := target_role == "conductor" or storm_pressure
	if not shock_pressure:
		return {"active": false}
	return {
		"active": true,
		"storm_pressure": storm_pressure,
		"radius": 3 if storm_pressure else 2,
		"guard_refund": 0.52 if storm_pressure else 0.34,
		"riposte_refund": 0.36 if storm_pressure else 0.22,
		"score_base": 34 if storm_pressure else 22,
		"score_per_shock": 18 if storm_pressure else 12,
		"label": "Stormbreaker" if storm_pressure else "Shockbreaker",
		"log": "Arc grounds the storm conduit." if storm_pressure else "Arc grounds the shock conduit.",
		"primary_color": Color(0.62, 1.0, 1.0, 0.62) if storm_pressure else Color(0.54, 0.96, 1.0, 0.52),
		"accent_color": Color(1.0, 0.94, 0.46, 0.42) if storm_pressure else Color(0.72, 1.0, 1.0, 0.34),
		"text_color": Color(0.82, 1.0, 1.0, 1.0) if storm_pressure else Color(0.72, 1.0, 1.0, 1.0),
		"line_width": 7.0 if storm_pressure else 5.5,
	}


static func sightline_thrust_profile(target_role: String, target_type: String, had_intent: bool, aim_windup: bool, in_overlook: bool, in_gallery: bool, distance: int, combo_step: int, max_combo: int) -> Dictionary:
	var watcher_pressure := target_type == "line_watcher"
	var rail_pressure := target_type == "rail_duelist"
	var gate_lance_pressure := target_type == "gate_lancer"
	var prism_lance_pressure := target_type == "prism_lancer"
	var marksman_pressure := target_role == "marksman" or target_type == "deadeye" or watcher_pressure
	var lane_pressure := target_role == "lancer" or target_role == "breaker" or target_type == "pike_captain" or watcher_pressure or rail_pressure or gate_lance_pressure or prism_lance_pressure
	var overlook_pressure := in_overlook and (marksman_pressure or had_intent)
	var gallery_pressure := in_gallery and (lane_pressure or had_intent)
	var room_pressure := overlook_pressure or gallery_pressure
	var active := marksman_pressure or aim_windup or room_pressure or rail_pressure or gate_lance_pressure or prism_lance_pressure or (target_type == "pike_captain" and distance >= 2)
	if not active:
		return {"active": false}

	var finisher := is_combo_finisher(combo_step, max_combo)
	var long_read := distance >= 3
	var pressure_count := (1 if marksman_pressure else 0) + (1 if lane_pressure else 0) + (1 if aim_windup else 0) + (1 if room_pressure else 0) + (1 if long_read else 0) + (1 if rail_pressure and had_intent else 0) + (1 if gate_lance_pressure and had_intent else 0) + (1 if prism_lance_pressure and had_intent else 0)
	var label := "Sightline Break"
	var color := Color(0.58, 0.96, 1.0, 0.94)
	if prism_lance_pressure:
		label = "Prism Pierce"
		color = Color(0.72, 1.0, 0.96, 0.96)
	elif gate_lance_pressure:
		label = "Gate Line"
		color = Color(1.0, 0.84, 0.30, 0.96)
	elif rail_pressure:
		label = "Rail Read"
		color = Color(0.58, 0.96, 1.0, 0.96)
	elif target_type == "pike_captain":
		label = "Captain Line"
		color = Color(1.0, 0.78, 0.24, 0.96)
	elif watcher_pressure:
		label = "Watcher Line"
		color = Color(1.0, 0.86, 0.34, 0.96)
	elif gallery_pressure:
		label = "Gallery Cut"
		color = Color(1.0, 0.86, 0.36, 0.94)
	elif target_type == "deadeye":
		label = "Deadeye Read"
		color = Color(0.70, 0.90, 1.0, 0.96)
	elif overlook_pressure:
		label = "Overlook Cut"
		color = Color(1.0, 0.90, 0.44, 0.94)
	elif aim_windup:
		label = "Aim Break"

	return {
		"active": true,
		"marksman_pressure": marksman_pressure,
		"lane_pressure": lane_pressure,
		"rail_pressure": rail_pressure,
		"prism_lance_pressure": prism_lance_pressure,
		"room_pressure": room_pressure,
		"long_read": long_read,
		"damage_bonus": (1 if aim_windup or target_type == "deadeye" or target_type == "pike_captain" or watcher_pressure or rail_pressure or gate_lance_pressure or prism_lance_pressure else 0) + (1 if prism_lance_pressure and had_intent else 0) + (1 if room_pressure else 0) + (1 if finisher and pressure_count >= 2 else 0),
		"ignored_armor": 2 if target_type == "deadeye" or target_type == "pike_captain" or watcher_pressure or rail_pressure or gate_lance_pressure or prism_lance_pressure or finisher else 1,
		"cooldown_scale": 0.54 if prism_lance_pressure and had_intent else (0.56 if aim_windup or (gate_lance_pressure and had_intent) else (0.58 if rail_pressure and had_intent else (0.60 if target_type == "pike_captain" and gallery_pressure else (0.62 if watcher_pressure and gallery_pressure else (0.64 if target_type == "deadeye" or room_pressure or gate_lance_pressure or prism_lance_pressure else 0.74))))),
		"interrupt_refund": 0.22 if aim_windup else (0.12 if had_intent else 0.0),
		"arc": 1 if aim_windup or (target_type == "deadeye" and overlook_pressure) or (target_type == "pike_captain" and gallery_pressure) or (watcher_pressure and gallery_pressure) or (rail_pressure and (had_intent or gallery_pressure)) or (gate_lance_pressure and (had_intent or gallery_pressure)) or (prism_lance_pressure and (had_intent or gallery_pressure)) else 0,
		"edge": 1 if (target_type == "deadeye" and (aim_windup or overlook_pressure)) or (target_type == "pike_captain" and gallery_pressure) or (watcher_pressure and (aim_windup or gallery_pressure)) or (rail_pressure and long_read) or (gate_lance_pressure and long_read) or (prism_lance_pressure and long_read) else 0,
		"stagger_time": 0.46 + float(pressure_count) * 0.08,
		"label": label,
		"color": color,
		"line_width": 7.0 + float(pressure_count),
		"burst_alpha": 0.30 + float(pressure_count) * 0.035,
		"refract_break": prism_lance_pressure,
		"refract_color": Color(0.92, 0.78, 1.0, 0.42),
	}


static func focus_thrust_range(base_range: int, line_sigil_count: int, lance_charm_count: int, lane_duel_pressure: bool) -> int:
	var bonus := 0
	if line_sigil_count > 0 or lance_charm_count > 0:
		bonus = 1
	if lane_duel_pressure and (line_sigil_count > 0 or lance_charm_count > 0):
		bonus = maxi(bonus, 1)
	return base_range + bonus


static func focus_thrust_path_visual_profile(committed: bool, arc_ready: bool, visual_range: int, base_range: int) -> Dictionary:
	var range_bonus := maxi(visual_range - base_range, 0)
	var color := Color(0.68, 1.0, 0.90, 0.50) if committed else Color(0.70, 0.78, 0.70, 0.24)
	if arc_ready:
		color = Color(1.0, 0.92, 0.48, 0.72)
	return {
		"color": color,
		"cell_burst_alpha": (0.18 if committed else 0.10) + float(range_bonus) * 0.018,
		"line_width": (6.0 if committed else 4.0) + float(range_bonus) * 0.45 + (1.0 if arc_ready else 0.0),
		"cross_color": Color(color.r, color.g, color.b, 0.30 if arc_ready else (0.26 if committed else 0.0)),
		"cross_radius": 1 + (1 if arc_ready and visual_range > base_range else 0),
		"afterimage_alpha": 0.22 if arc_ready else (0.18 if committed else 0.10),
		"tip_burst_alpha": 0.30 if arc_ready else (0.22 if committed else 0.12),
		"range_tick_alpha": 0.13 if range_bonus > 0 else 0.0,
		"range_tick_color": Color(1.0, 0.88, 0.34, 0.18) if arc_ready else Color(0.62, 1.0, 0.88, 0.15),
	}


static func execution_burst_profile(killed_role: String, killed_elite: bool, action: String = "") -> Dictionary:
	var heavy_finish := killed_elite or killed_role == "boss" or killed_role == "heavy" or killed_role == "armored"
	var profile := {
		"radius": 2 if heavy_finish else 1,
		"guard_refund": 0.28 if heavy_finish else 0.18,
		"momentum_gain": 2 if heavy_finish else 1,
		"color": Color(1.0, 0.76, 0.24, 0.46) if heavy_finish else Color(0.74, 1.0, 0.86, 0.38),
		"line_width": 6.0 if not heavy_finish else 7.5,
		"shake_duration": 0.080 if not heavy_finish else 0.105,
		"shake_strength": 2.2 if not heavy_finish else 2.8,
		"label": "Execution burst",
	}
	match action:
		ACTION_BACKSTEP:
			profile["color"] = Color(0.70, 1.0, 0.90, 0.44)
			profile["line_width"] = maxf(float(profile["line_width"]), 6.5)
			profile["label"] = "Backstep execution"
		ACTION_RIPOSTE:
			profile["color"] = Color(0.62, 1.0, 0.94, 0.48)
			profile["guard_refund"] = maxf(float(profile["guard_refund"]), 0.24)
			profile["label"] = "Riposte execution"
		ACTION_THRUST:
			profile["color"] = Color(0.58, 0.96, 1.0, 0.48)
			profile["line_width"] = maxf(float(profile["line_width"]), 8.0)
			profile["label"] = "Piercing execution"
		ACTION_VAULT:
			profile["color"] = Color(0.74, 1.0, 0.86, 0.46)
			profile["momentum_gain"] = max(int(profile["momentum_gain"]), 2)
			profile["label"] = "Vault execution"
		ACTION_SUNDER:
			profile["radius"] = maxi(int(profile["radius"]), 2)
			profile["color"] = Color(1.0, 0.42, 0.22, 0.48)
			profile["line_width"] = maxf(float(profile["line_width"]), 8.5)
			profile["shake_strength"] = maxf(float(profile["shake_strength"]), 3.0)
			profile["label"] = "Sunder execution"
	return profile


static func execution_burst_damage(target_role: String, target_elite: bool, had_intent: bool) -> int:
	if target_role == "boss" or target_elite:
		return 0
	if had_intent:
		return 1
	match target_role:
		"caster", "marksman", "bombardier", "igniter", "conductor", "mirror", "timekeeper", "summoner", "siphoner", "hexbinder", "mender", "support", "herald", "runesmith", "warder":
			return 1
	return 0


static func finisher_sweep_profile(room_role: String, primary_role: String, primary_elite: bool, primary_had_intent: bool, sweep_seal_charges: int = 0, primary_type: String = "") -> Dictionary:
	var in_dojo := room_role == "dojo"
	var heavy_primary := primary_elite or primary_role == "boss" or primary_role == "heavy" or primary_role == "armored"
	var seal_ready := sweep_seal_charges > 0
	var duel_primary := _is_close_duel_pressure_target(primary_role, primary_type)
	var line_primary := _is_line_pressure_target(primary_role, primary_type)
	var shadow_primary := _is_shadow_pressure_target(primary_role, primary_type)
	var read_primary := duel_primary or line_primary or shadow_primary
	var front_reach := 2 if seal_ready or line_primary else 1
	var label := "Seal sweep" if seal_ready else ("Dojo sweep" if in_dojo else "Fin sweep")
	var color := Color(1.0, 0.92, 0.48, 0.52) if seal_ready else (Color(1.0, 0.82, 0.28, 0.42) if not in_dojo else Color(0.70, 1.0, 0.86, 0.46))
	if shadow_primary:
		label = "Shadow sweep"
		color = Color(0.88, 0.72, 1.0, 0.54)
	elif line_primary:
		label = "Line sweep"
		color = Color(0.62, 1.0, 0.94, 0.54)
	elif duel_primary:
		label = "Duel sweep"
		color = Color(1.0, 0.88, 0.34, 0.54)
	return {
		"damage": 2 if seal_ready or (read_primary and primary_had_intent) else 1,
		"intent_damage": 1 if primary_had_intent or in_dojo or seal_ready or read_primary else 0,
		"front_reach": front_reach,
		"side_reach": 1,
		"guard_refund": 0.30 if seal_ready or shadow_primary else (0.24 if in_dojo else (0.18 if heavy_primary or read_primary else 0.12)),
		"backstep_refund": 0.24 if shadow_primary or duel_primary else 0.0,
		"riposte_refund": 0.24 if line_primary or primary_had_intent else 0.0,
		"momentum_gain": 1 if in_dojo or primary_had_intent or read_primary else 0,
		"seal_ready": seal_ready,
		"duel_primary": duel_primary,
		"line_primary": line_primary,
		"shadow_primary": shadow_primary,
		"color": color,
		"label": label,
	}


static func finisher_sweep_damage(target_role: String, target_elite: bool, had_intent: bool, profile: Dictionary, target_type: String = "") -> int:
	if target_role == "boss":
		return 0
	var damage := int(profile.get("damage", 1))
	if had_intent:
		damage += int(profile.get("intent_damage", 0))
	if _is_close_duel_pressure_target(target_role, target_type) or _is_line_pressure_target(target_role, target_type) or _is_shadow_pressure_target(target_role, target_type):
		damage += 1 if bool(profile.get("seal_ready", false)) or had_intent or bool(profile.get("duel_primary", false)) or bool(profile.get("line_primary", false)) or bool(profile.get("shadow_primary", false)) else 0
	if target_elite:
		damage = mini(damage, 1 if had_intent else 0)
	return damage


static func finisher_sweep_target_read_profile(target_role: String, target_type: String, had_intent: bool, profile: Dictionary) -> Dictionary:
	if target_role == "boss":
		return {}
	var label: String = ""
	var color: Color = profile.get("color", Color(1.0, 0.84, 0.30, 1.0))
	if _is_shadow_pressure_target(target_role, target_type):
		label = "Shadow swept"
		color = Color(0.90, 0.74, 1.0, 1.0)
	elif _is_line_pressure_target(target_role, target_type):
		label = "Line swept"
		color = Color(0.68, 1.0, 0.94, 1.0)
	elif _is_close_duel_pressure_target(target_role, target_type):
		label = "Duel swept"
		color = Color(1.0, 0.90, 0.38, 1.0)
	elif had_intent:
		label = "Intent swept"
		color = Color(0.56, 1.0, 0.86, 1.0)
	if label == "":
		return {}
	return {
		"label": label,
		"color": color,
		"burst_color": Color(color.r, color.g, color.b, 0.34),
		"line_width": 6.0 if bool(profile.get("seal_ready", false)) else 5.2,
	}


static func crescent_flow_preview(room_role: String, sweep_seal_charges: int = 0) -> Dictionary:
	var in_dojo := room_role == "dojo"
	var in_command := room_role == "command"
	var seal_ready := sweep_seal_charges > 0
	return {
		"active": in_dojo or in_command or seal_ready,
		"extra_reach": 1 if in_dojo or in_command or seal_ready else 0,
		"wide_arc": in_dojo or in_command or seal_ready,
		"color": Color(1.0, 0.92, 0.48, 0.70) if seal_ready else (Color(1.0, 0.62, 0.22, 0.66) if in_command else Color(0.70, 1.0, 0.86, 0.62)),
	}


static func crescent_flow_profile(room_role: String, target_infos: Array[Dictionary], combo_finisher: bool, arc_ready: bool, sweep_seal_charges: int = 0) -> Dictionary:
	var in_dojo := room_role == "dojo"
	var in_command := room_role == "command"
	var seal_ready := sweep_seal_charges > 0
	var pressure_count := 0
	var intent_count := 0
	var elite_count := 0
	var command_count := 0
	var duel_count := 0
	var line_count := 0
	var shadow_count := 0
	for target_info in target_infos:
		var role := str(target_info.get("role", ""))
		var target_type := str(target_info.get("type", ""))
		var shadow_read := _is_shadow_pressure_target(role, target_type)
		var line_read := _is_line_pressure_target(role, target_type)
		var duel_read := _is_close_duel_pressure_target(role, target_type) and not shadow_read and not line_read
		if _is_crescent_pressure_target(role, target_type):
			pressure_count += 1
		if _is_command_pressure_target(role, target_type):
			command_count += 1
		if duel_read:
			duel_count += 1
		if line_read:
			line_count += 1
		if shadow_read:
			shadow_count += 1
		if bool(target_info.get("active_intent", false)):
			intent_count += 1
		if bool(target_info.get("elite", false)):
			elite_count += 1

	var read_pressure := duel_count + line_count + shadow_count
	var active := seal_ready or in_dojo or in_command or pressure_count >= 2 or (combo_finisher and pressure_count > 0) or (command_count > 0 and intent_count > 0) or (read_pressure > 0 and (combo_finisher or arc_ready))
	var damage_bonus := 0
	if seal_ready:
		damage_bonus += 1
	elif in_dojo and combo_finisher:
		damage_bonus += 1
	elif (command_count > 0 and intent_count > 0) or (in_command and intent_count > 0):
		damage_bonus += 1
	elif read_pressure > 0 and combo_finisher:
		damage_bonus += 1
	elif pressure_count >= 2 and combo_finisher:
		damage_bonus += 1

	var pressure_damage := 1 if active and pressure_count > 0 else 0
	var intent_damage := 1 if active and intent_count > 0 and (seal_ready or in_dojo or in_command or arc_ready) else 0
	var label := "Crescent flow"
	var flow_color := Color(1.0, 0.78, 0.30, 0.80)
	if seal_ready:
		label = "Seal crescent"
		flow_color = Color(1.0, 0.92, 0.48, 0.88)
	elif shadow_count > 0:
		label = "Shadow crescent"
		flow_color = Color(0.88, 0.72, 1.0, 0.86)
	elif line_count > 0:
		label = "Line crescent"
		flow_color = Color(0.62, 1.0, 0.94, 0.86)
	elif duel_count > 0:
		label = "Duel crescent"
		flow_color = Color(1.0, 0.88, 0.34, 0.84)
	elif in_dojo:
		label = "Dojo crescent"
		flow_color = Color(0.70, 1.0, 0.86, 0.82)
	elif command_count > 0 or in_command:
		label = "Tempo cut"
		flow_color = Color(1.0, 0.62, 0.22, 0.86)
	elif combo_finisher:
		label = "Flow finisher"

	return {
		"active": active,
		"damage_bonus": damage_bonus,
		"pressure_damage": pressure_damage,
		"intent_damage": intent_damage,
		"armor_ignore": 1 if active and (seal_ready or combo_finisher or elite_count > 0) else 0,
		"guard_refund": 0.30 if seal_ready else (0.24 if in_dojo or in_command else (0.16 if active else 0.0)),
		"whirl_refund": 0.42 if seal_ready or in_dojo else (0.30 if in_command else (0.24 if active else 0.0)),
		"backstep_refund": 0.26 if shadow_count > 0 else (0.18 if duel_count > 0 else 0.0),
		"riposte_refund": 0.26 if line_count > 0 else (0.14 if intent_count > 0 and read_pressure > 0 else 0.0),
		"focus_refund": 0.22 if line_count > 0 or shadow_count > 0 else 0.0,
		"momentum_gain": 1 if active and (intent_count > 0 or in_dojo or in_command or pressure_count >= 2) else 0,
		"consume_seal": seal_ready and active and (pressure_count > 0 or intent_count > 0 or target_infos.size() >= 2),
		"extra_reach": 1 if seal_ready or in_dojo or in_command else 0,
		"wide_arc": seal_ready or in_dojo or in_command or pressure_count >= 2 or command_count > 0 or read_pressure > 0,
		"pressure_count": pressure_count,
		"intent_count": intent_count,
		"command_count": command_count,
		"duel_count": duel_count,
		"line_count": line_count,
		"shadow_count": shadow_count,
		"label": label,
		"color": flow_color,
	}


static func crescent_flow_target_damage(target_role: String, target_type: String, target_elite: bool, had_intent: bool, profile: Dictionary) -> int:
	if target_role == "boss" or not bool(profile.get("active", false)):
		return 0
	var damage := 0
	if _is_crescent_pressure_target(target_role, target_type):
		damage += int(profile.get("pressure_damage", 0))
	if had_intent:
		damage += int(profile.get("intent_damage", 0))
	if target_elite:
		damage = mini(damage, 1 if had_intent or _is_crescent_pressure_target(target_role, target_type) else 0)
	return damage


static func crescent_flow_target_read_profile(target_role: String, target_type: String, had_intent: bool, profile: Dictionary) -> Dictionary:
	if target_role == "boss" or not bool(profile.get("active", false)):
		return {}
	var label: String = ""
	var color: Color = profile.get("color", Color(1.0, 0.88, 0.34, 1.0))
	if _is_shadow_pressure_target(target_role, target_type):
		label = "Shadow read"
		color = Color(0.90, 0.74, 1.0, 1.0)
	elif _is_line_pressure_target(target_role, target_type):
		label = "Line read"
		color = Color(0.68, 1.0, 0.94, 1.0)
	elif _is_close_duel_pressure_target(target_role, target_type):
		label = "Duel read"
		color = Color(1.0, 0.90, 0.38, 1.0)
	elif had_intent:
		label = "Intent read"
		color = Color(0.56, 1.0, 0.86, 1.0)
	if label == "":
		return {}
	return {
		"label": label,
		"color": color,
		"burst_color": Color(color.r, color.g, color.b, 0.34),
	}


static func _is_crescent_pressure_target(target_role: String, target_type: String) -> bool:
	if _is_close_duel_pressure_target(target_role, target_type) or _is_line_pressure_target(target_role, target_type) or _is_shadow_pressure_target(target_role, target_type) or target_type == "glass_mender" or target_type == "dojo_adept" or target_type == "war_drummer":
		return true
	match target_role:
		"duelist", "sweeper", "breaker", "lancer", "charger", "sentinel", "armored", "heavy", "herald", "mender", "support":
			return true
	return false


static func _is_close_duel_pressure_target(target_role: String, target_type: String) -> bool:
	return target_type == "blade_dancer" or target_type == "echo_duelist" or target_type == "combo_wraith" or target_type == "shadow_fencer" or target_type == "vault_skulker" or target_type == "mist_dancer" or target_type == "gale_harrier" or target_role == "duelist" or target_role == "sweeper"


static func _is_line_pressure_target(target_role: String, target_type: String) -> bool:
	return target_type == "rail_duelist" or target_type == "pike_captain" or target_type == "prism_lancer" or target_type == "gate_lancer" or target_type == "line_watcher" or target_type == "deadeye" or target_role == "lancer" or target_role == "marksman"


static func _is_shadow_pressure_target(target_role: String, target_type: String) -> bool:
	return target_type == "shadow_fencer" or target_type == "vault_skulker" or target_type == "mist_dancer" or target_role == "stalker"


static func _is_command_pressure_target(target_role: String, target_type: String) -> bool:
	return target_role == "herald" or target_type == "standard_bearer" or target_type == "war_drummer"


static func mobility_pressure_profile(action: String, target_role: String, target_type: String, had_intent: bool, committed: bool) -> Dictionary:
	var mist_pressure := target_type == "mist_dancer"
	var combo_wraith_pressure := target_type == "combo_wraith"
	var shadow_pressure := target_type == "shadow_fencer" or target_type == "vault_skulker" or combo_wraith_pressure or mist_pressure
	var aerial_pressure := target_role == "leaper" or target_type == "gale_harrier"
	var close_pressure := _is_close_duel_pressure_target(target_role, target_type) or target_role == "stalker"
	var backstep_read := action == ACTION_BACKSTEP and committed and (close_pressure or shadow_pressure)
	var vault_read := action == ACTION_VAULT and committed and (aerial_pressure or shadow_pressure or had_intent)
	if not backstep_read and not vault_read:
		return {}

	var color := Color(0.68, 1.0, 0.92, 0.92)
	var label := "Mobility read"
	if mist_pressure:
		color = Color(0.70, 1.0, 0.96, 0.95)
		label = "Mist read" if action == ACTION_BACKSTEP else "Mist vault"
	elif target_type == "vault_skulker":
		color = Color(0.82, 0.70, 1.0, 0.94)
		label = "Skulker read" if action == ACTION_BACKSTEP else "Skulker vault"
	elif target_type == "shadow_fencer":
		color = Color(0.74, 0.90, 1.0, 0.94)
		label = "Shadow read" if action == ACTION_BACKSTEP else "Shadow vault"
	elif combo_wraith_pressure:
		color = Color(1.0, 0.82, 0.30, 0.96)
		label = "Combo break" if action == ACTION_BACKSTEP else "Combo vault"
	elif aerial_pressure:
		color = Color(0.58, 1.0, 0.88, 0.92)
		label = "Air cut"
	elif had_intent:
		label = "Intent read"

	var high_pressure := combo_wraith_pressure or mist_pressure or target_type == "vault_skulker" or (had_intent and shadow_pressure)
	return {
		"active": true,
		"damage_bonus": (2 if high_pressure and had_intent else (1 if high_pressure or shadow_pressure or aerial_pressure or had_intent else 0)),
		"ignored_armor": 1 if action == ACTION_VAULT and (shadow_pressure or aerial_pressure) else 0,
		"cooldown_scale": 0.64 if combo_wraith_pressure and had_intent else (0.66 if mist_pressure else (0.72 if high_pressure else 0.82)),
		"momentum_bonus": 1 if combo_wraith_pressure or mist_pressure or high_pressure else 0,
		"guard_refund": 0.18 if action == ACTION_BACKSTEP else 0.10,
		"riposte_refund": 0.22 if shadow_pressure or had_intent else 0.12,
		"feint_refund": 0.24 if combo_wraith_pressure else (0.20 if mist_pressure or shadow_pressure else 0.10),
		"stagger_time": 0.64 if mist_pressure else (0.54 if shadow_pressure else 0.42),
		"color": color,
		"label": label,
		"line_width": 7.0 if high_pressure else 5.5,
		"cross_alpha": 0.36 if high_pressure else 0.26,
		"burst_alpha": 0.44 if high_pressure else 0.32,
		"afterimage_alpha": 0.30 if high_pressure else 0.22,
	}


static func mobility_attack_motion_profile(action: String, combo_step: int, max_combo: int, committed: bool, pressure_profile: Dictionary = {}) -> Dictionary:
	var pressure_active := bool(pressure_profile.get("active", false))
	var profile := mobility_attack_animation_profile(action, combo_step, max_combo, committed or pressure_active)
	if pressure_active:
		var pressure_color: Color = pressure_profile.get("color", Color(0.70, 1.0, 0.90, 0.92))
		profile["slash_color"] = pressure_color
		profile["anticipation_color"] = Color(pressure_color.r, pressure_color.g, pressure_color.b, 0.80)
		profile["pose_empowered"] = true
		profile["slash_alpha"] = maxf(float(profile.get("slash_alpha", 0.84)), pressure_color.a)
		if action == ACTION_BACKSTEP:
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.22)), float(pressure_profile.get("afterimage_alpha", 0.24)))
			profile["windup_offset"] = float(profile.get("windup_offset", 5.0)) + 1.2
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.28)) + 0.06
			profile["anticipation_reach"] = 2
		elif action == ACTION_VAULT:
			profile["start_afterimage_alpha"] = maxf(float(profile.get("start_afterimage_alpha", 0.22)), float(pressure_profile.get("afterimage_alpha", 0.24)))
			profile["landing_afterimage_alpha"] = maxf(float(profile.get("landing_afterimage_alpha", 0.16)), 0.24)
			profile["hop_height"] = float(profile.get("hop_height", 8.0)) + 2.0
			profile["strike_offset"] = float(profile.get("strike_offset", 6.0)) + 1.4
	return profile


static func backstep_retreat_visual_profile(color: Color, pressure_profile: Dictionary = {}, will_retreat: bool = true) -> Dictionary:
	var pressure_active := bool(pressure_profile.get("active", false))
	return {
		"start_burst": Color(color.r, color.g, color.b, 0.30 if pressure_active else 0.24),
		"retreat_burst": Color(color.r, color.g, color.b, 0.38 if pressure_active else (0.30 if will_retreat else 0.18)),
		"retreat_line": Color(color.r, color.g, color.b, 0.38 if pressure_active else 0.30),
		"retreat_line_width": 6.2 if pressure_active else 5.0,
		"slash_color": Color(color.r, color.g, color.b, color.a * (0.72 if pressure_active else 0.60)),
		"afterimage_color": Color(color.r, color.g, color.b, float(pressure_profile.get("afterimage_alpha", 0.26)) if pressure_active else 0.22),
	}


static func backstep_probe_visual_profile(blocked: bool) -> Dictionary:
	var color := Color(0.82, 0.74, 0.62, 0.26) if blocked else Color(0.70, 0.78, 0.70, 0.22)
	return {
		"color": color,
		"line_width": 4.8 if blocked else 4.0,
		"cross_color": Color(0.82, 0.74, 0.62, 0.24),
	}


static func vault_path_visual_profile(color: Color, committed: bool, pressure_profile: Dictionary = {}) -> Dictionary:
	var pressure_active := bool(pressure_profile.get("active", false))
	return {
		"start_burst": Color(color.r, color.g, color.b, 0.24 if pressure_active else 0.18),
		"landing_burst": Color(color.r, color.g, color.b, 0.38 if pressure_active else (0.30 if committed else 0.16)),
		"landing_cross": Color(color.r, color.g, color.b, 0.30 if pressure_active else (0.22 if committed else 0.12)),
		"target_burst": Color(color.r, color.g, color.b, 0.42 if pressure_active else (0.34 if committed else 0.14)),
		"hop_line": Color(color.r, color.g, color.b, 0.34 if pressure_active else 0.28),
		"hop_line_width": 4.8 if pressure_active else 4.0,
		"strike_line": Color(color.r, color.g, color.b, 0.50 if pressure_active else (0.42 if committed else 0.22)),
		"strike_line_width": 7.0 if pressure_active else (6.0 if committed else 4.0),
	}


static func swing_sign(direction: Vector2i) -> float:
	return -1.0 if direction.x < 0 or direction.y < 0 else 1.0


static func attack_pose_marker_profile(action: String, combo_step: int, max_combo: int, empowered: bool = false, arc_ready: bool = false, edge_ready: bool = false, momentum_ready: bool = false, sweep_ready: bool = false) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var color := Color(0.70, 1.0, 0.88, 1.0)
	var brace_alpha := 0.22 + ratio * 0.04
	var shoulder_alpha := 0.18 + ratio * 0.04
	var foot_alpha := 0.16 + ratio * 0.03
	var reach := 1
	var width := 3.0 + ratio * 0.7
	match action:
		ACTION_THRUST:
			color = Color(0.58, 1.0, 0.92, 1.0)
			brace_alpha = 0.24
			shoulder_alpha = 0.22
			foot_alpha = 0.18
			reach = 2
			width = 3.4
		ACTION_WHIRL:
			color = Color(1.0, 0.82, 0.30, 1.0)
			brace_alpha = 0.20 + ratio * 0.06
			shoulder_alpha = 0.24 + ratio * 0.05
			foot_alpha = 0.20
			reach = 1
			width = 3.8 + ratio
		ACTION_CRESCENT:
			color = Color(1.0, 0.86, 0.34, 1.0)
			brace_alpha = 0.24 + ratio * 0.05
			shoulder_alpha = 0.25 + ratio * 0.04
			foot_alpha = 0.18
			reach = 2 if finisher else 1
			width = 4.0 + ratio
		ACTION_BACKSTEP:
			color = Color(0.76, 0.86, 0.72, 1.0)
			brace_alpha = 0.18
			shoulder_alpha = 0.20
			foot_alpha = 0.24 if empowered else 0.16
			reach = 1
		ACTION_VAULT:
			color = Color(0.64, 1.0, 0.88, 1.0)
			brace_alpha = 0.20 if empowered else 0.14
			shoulder_alpha = 0.24 if empowered else 0.16
			foot_alpha = 0.20
			reach = 1
		ACTION_RIPOSTE:
			color = Color(0.62, 1.0, 0.94, 1.0)
			brace_alpha = 0.26 if empowered else 0.20
			shoulder_alpha = 0.28 if empowered else 0.20
			foot_alpha = 0.20
			reach = 2 if empowered else 1
		ACTION_SUNDER:
			color = Color(1.0, 0.46, 0.20, 1.0) if not empowered else Color(1.0, 0.78, 0.28, 1.0)
			brace_alpha = 0.28 if empowered else 0.22
			shoulder_alpha = 0.30 if empowered else 0.24
			foot_alpha = 0.20
			reach = 2
			width = 4.6
		ACTION_FEINT:
			color = Color(0.64, 1.0, 0.90, 1.0) if empowered else Color(0.84, 0.92, 0.74, 1.0)
			brace_alpha = 0.18
			shoulder_alpha = 0.22 if empowered else 0.16
			foot_alpha = 0.22 if empowered else 0.16
			reach = 1
		ACTION_RUNE_CLEAVE:
			color = Color(0.72, 0.90, 0.72, 1.0) if not empowered else Color(1.0, 0.72, 0.30, 1.0)
			brace_alpha = 0.26 if empowered else 0.20
			shoulder_alpha = 0.28 if empowered else 0.20
			foot_alpha = 0.20
			reach = 2
			width = 4.2
	if finisher and action != ACTION_THRUST:
		brace_alpha += 0.04
		shoulder_alpha += 0.04
	var resource_marks: Array[Dictionary] = []
	if arc_ready:
		resource_marks.append({
			"start_forward": 2.0,
			"start_side": -18.0,
			"end_forward": 24.0 + float(reach) * 5.0,
			"end_side": -13.0,
			"color": Color(1.0, 0.94, 0.48, 0.46),
			"width": 2.8,
			"duration": 0.16,
		})
	if edge_ready:
		resource_marks.append({
			"start_forward": -5.0,
			"start_side": 15.0,
			"end_forward": 19.0 + float(reach) * 4.0,
			"end_side": 18.0,
			"color": Color(1.0, 0.72, 0.24, 0.42),
			"width": 2.6,
			"duration": 0.15,
		})
	if momentum_ready:
		resource_marks.append({
			"start_forward": -8.0,
			"start_side": -4.0,
			"end_forward": 18.0 + float(reach) * 5.0,
			"end_side": 4.0,
			"color": Color(1.0, 0.52, 0.12, 0.36),
			"width": 3.4,
			"duration": 0.17,
			"cross": true,
		})
	if sweep_ready:
		resource_marks.append({
			"start_forward": 12.0,
			"start_side": -22.0,
			"end_forward": 12.0,
			"end_side": 22.0,
			"color": Color(0.70, 1.0, 0.88, 0.34),
			"width": 2.4,
			"duration": 0.16,
		})
	var action_marks := _attack_pose_action_marks(action, color, ratio, reach, empowered, finisher)
	return {
		"color": color,
		"brace_alpha": brace_alpha,
		"shoulder_alpha": shoulder_alpha,
		"foot_alpha": foot_alpha,
		"reach": reach,
		"width": width,
		"duration": 0.14 + ratio * 0.02,
		"finisher": finisher,
		"resource_marks": resource_marks,
		"action_marks": action_marks,
		"afterglow_marks": _attack_action_afterglow_marks(action, color, ratio, reach, empowered, finisher),
	}


static func _attack_action_afterglow_marks(action: String, color: Color, ratio: float, reach: int, empowered: bool, finisher: bool) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var primary := Color(color.r, color.g, color.b, 0.14 + ratio * 0.05 + (0.04 if empowered else 0.0))
	var accent := Color(1.0, 0.90, 0.42, 0.12 + ratio * 0.04 + (0.04 if finisher else 0.0))
	match action:
		ACTION_THRUST:
			marks.append(_attack_afterglow_mark(1, 0, primary, Color(color.r, color.g, color.b, 0.22), 1, true, Color(color.r, color.g, color.b, 0.18), 3.4))
			marks.append(_attack_afterglow_mark(2, 0, Color(color.r, color.g, color.b, 0.10 + ratio * 0.04), Color(color.r, color.g, color.b, 0.16), 0, true, Color(color.r, color.g, color.b, 0.12), 2.4))
			if reach >= 2 or empowered:
				marks.append(_attack_afterglow_mark(2, -1, Color(color.r, color.g, color.b, 0.07), Color(color.r, color.g, color.b, 0.10), 0, false))
				marks.append(_attack_afterglow_mark(2, 1, Color(color.r, color.g, color.b, 0.07), Color(color.r, color.g, color.b, 0.10), 0, false))
		ACTION_WHIRL:
			marks.append(_attack_afterglow_mark(0, -1, primary, Color(color.r, color.g, color.b, 0.18), 1, false))
			marks.append(_attack_afterglow_mark(0, 1, primary, Color(color.r, color.g, color.b, 0.18), 1, false))
			marks.append(_attack_afterglow_mark(1, -1, Color(color.r, color.g, color.b, 0.10), accent, 0, false))
			marks.append(_attack_afterglow_mark(1, 1, Color(color.r, color.g, color.b, 0.10), accent, 0, false))
		ACTION_CRESCENT:
			marks.append(_attack_afterglow_mark(1, -1, primary, accent, 1, true, Color(color.r, color.g, color.b, 0.16), 3.2))
			marks.append(_attack_afterglow_mark(1, 1, Color(color.r, color.g, color.b, 0.09 + ratio * 0.03), Color(color.r, color.g, color.b, 0.14), 0, false))
			if finisher:
				marks.append(_attack_afterglow_mark(2, -1, Color(1.0, 0.82, 0.28, 0.13), Color(1.0, 0.86, 0.34, 0.20), 1, true, Color(1.0, 0.82, 0.28, 0.14), 3.0))
		ACTION_BACKSTEP:
			marks.append(_attack_afterglow_mark(-1, 0, Color(color.r, color.g, color.b, 0.12 + (0.04 if empowered else 0.0)), Color(color.r, color.g, color.b, 0.18), 1, true, Color(color.r, color.g, color.b, 0.13), 2.8))
			marks.append(_attack_afterglow_mark(0, -1, Color(color.r, color.g, color.b, 0.08), Color(color.r, color.g, color.b, 0.12), 0, false))
		ACTION_VAULT:
			marks.append(_attack_afterglow_mark(1, 0, primary, Color(color.r, color.g, color.b, 0.22), 1, true, Color(color.r, color.g, color.b, 0.14), 3.0))
			marks.append(_attack_afterglow_mark(1, -1, Color(color.r, color.g, color.b, 0.08), accent, 0, false))
			marks.append(_attack_afterglow_mark(1, 1, Color(color.r, color.g, color.b, 0.08), accent, 0, false))
		ACTION_RIPOSTE:
			marks.append(_attack_afterglow_mark(1, 0, primary, Color(color.r, color.g, color.b, 0.24), 1, true, Color(color.r, color.g, color.b, 0.18), 3.2))
			marks.append(_attack_afterglow_mark(2 if empowered else 1, -1, Color(color.r, color.g, color.b, 0.08), accent, 0, false))
		ACTION_SUNDER:
			marks.append(_attack_afterglow_mark(1, 0, Color(1.0, 0.44, 0.18, 0.16 + (0.04 if empowered else 0.0)), Color(1.0, 0.70, 0.24, 0.24), 1, true, Color(1.0, 0.50, 0.18, 0.18), 4.2))
			marks.append(_attack_afterglow_mark(2, 0, Color(1.0, 0.34, 0.14, 0.11), Color(1.0, 0.70, 0.24, 0.16), 0, true, Color(1.0, 0.42, 0.16, 0.12), 3.0))
			marks.append(_attack_afterglow_mark(1, -1, Color(1.0, 0.58, 0.18, 0.08), Color(1.0, 0.82, 0.28, 0.10), 0, false))
			marks.append(_attack_afterglow_mark(1, 1, Color(1.0, 0.58, 0.18, 0.08), Color(1.0, 0.82, 0.28, 0.10), 0, false))
		ACTION_FEINT:
			marks.append(_attack_afterglow_mark(1, -1, primary, Color(color.r, color.g, color.b, 0.20), 1, true, Color(color.r, color.g, color.b, 0.14), 2.8))
			marks.append(_attack_afterglow_mark(0, 1, Color(color.r, color.g, color.b, 0.08), Color(1.0, 0.92, 0.46, 0.12), 0, false))
		ACTION_RUNE_CLEAVE:
			marks.append(_attack_afterglow_mark(1, 0, Color(1.0, 0.62, 0.24, 0.15 + (0.04 if empowered else 0.0)), Color(1.0, 0.84, 0.30, 0.24), 1, true, Color(1.0, 0.62, 0.24, 0.18), 3.8))
			marks.append(_attack_afterglow_mark(1, -1, Color(0.72, 1.0, 0.78, 0.09), Color(0.72, 1.0, 0.78, 0.16), 0, true, Color(0.72, 1.0, 0.78, 0.12), 2.6))
			marks.append(_attack_afterglow_mark(1, 1, Color(0.72, 1.0, 0.78, 0.09), Color(0.72, 1.0, 0.78, 0.16), 0, true, Color(0.72, 1.0, 0.78, 0.12), 2.6))
		_:
			if finisher or empowered:
				marks.append(_attack_afterglow_mark(1, 0, primary, accent, 1, true, Color(color.r, color.g, color.b, 0.14), 3.0))
	return marks


static func _attack_afterglow_mark(cell_forward: int, cell_side: int, burst_color: Color, cross_color: Color, cross_radius: int = 0, line_to_origin: bool = false, line_color: Color = Color(0, 0, 0, 0), line_width: float = 3.0) -> Dictionary:
	return {
		"cell_forward": cell_forward,
		"cell_side": cell_side,
		"burst_color": burst_color,
		"cross_color": cross_color,
		"cross_radius": cross_radius,
		"line_to_origin": line_to_origin,
		"line_color": line_color,
		"line_width": line_width,
	}


static func _attack_pose_action_marks(action: String, color: Color, ratio: float, reach: int, empowered: bool, finisher: bool) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var pulse := 1.0 + ratio * 0.16 + (0.08 if empowered else 0.0)
	var main_color := Color(color.r, color.g, color.b, 0.24 + ratio * 0.08 + (0.08 if empowered else 0.0))
	var accent_color := Color(1.0, 0.92, 0.46, 0.20 + ratio * 0.06 + (0.06 if finisher else 0.0))
	match action:
		ACTION_THRUST:
			marks.append(_attack_pose_action_mark(5.0, 0.0, 30.0 + float(reach) * 5.0, 0.0, main_color, 2.4 * pulse, 0.13, true))
			marks.append(_attack_pose_action_mark(8.0, -6.0, 25.0 + float(reach) * 4.0, -6.0, Color(color.r, color.g, color.b, 0.16), 1.8 * pulse, 0.12))
			marks.append(_attack_pose_action_mark(8.0, 6.0, 25.0 + float(reach) * 4.0, 6.0, Color(color.r, color.g, color.b, 0.12), 1.6 * pulse, 0.12))
		ACTION_WHIRL:
			marks.append(_attack_pose_action_mark(8.0, -23.0, 8.0, 23.0, main_color, 3.0 * pulse, 0.15))
			marks.append(_attack_pose_action_mark(-8.0, 17.0, 22.0, -18.0, Color(color.r, color.g, color.b, 0.18), 2.2 * pulse, 0.14))
			marks.append(_attack_pose_action_mark(-8.0, -17.0, 22.0, 18.0, Color(color.r, color.g, color.b, 0.14), 2.0 * pulse, 0.14))
		ACTION_CRESCENT:
			marks.append(_attack_pose_action_mark(4.0, 21.0, 27.0 + float(reach) * 4.0, -20.0, main_color, 3.2 * pulse, 0.16))
			marks.append(_attack_pose_action_mark(12.0, 12.0, 31.0 + float(reach) * 3.0, -10.0, accent_color, 2.0 * pulse, 0.15, finisher))
		ACTION_BACKSTEP:
			marks.append(_attack_pose_action_mark(14.0, 15.0, -9.0, -14.0, main_color, 2.8 * pulse, 0.14))
			marks.append(_attack_pose_action_mark(10.0, -10.0, -14.0, 5.0, Color(color.r, color.g, color.b, 0.14), 1.8 * pulse, 0.12))
		ACTION_VAULT:
			marks.append(_attack_pose_action_mark(-9.0, -12.0, 18.0, 12.0, main_color, 2.7 * pulse, 0.14))
			marks.append(_attack_pose_action_mark(4.0, -18.0, 28.0 + float(reach) * 3.0, 4.0, Color(color.r, color.g, color.b, 0.16), 1.9 * pulse, 0.13, empowered))
		ACTION_RIPOSTE:
			marks.append(_attack_pose_action_mark(0.0, 16.0, 26.0 + float(reach) * 4.0, -11.0, main_color, 2.9 * pulse, 0.13, empowered))
			marks.append(_attack_pose_action_mark(5.0, -10.0, 22.0 + float(reach) * 3.0, 7.0, Color(color.r, color.g, color.b, 0.18), 2.0 * pulse, 0.12))
		ACTION_SUNDER:
			marks.append(_attack_pose_action_mark(-4.0, 13.0, 35.0 + float(reach) * 5.0, -8.0, main_color, 4.2 * pulse, 0.17, true))
			marks.append(_attack_pose_action_mark(10.0, -13.0, 28.0 + float(reach) * 4.0, 11.0, accent_color, 2.5 * pulse, 0.15))
		ACTION_FEINT:
			marks.append(_attack_pose_action_mark(3.0, 17.0, 25.0 + float(reach) * 3.0, -16.0, main_color, 2.7 * pulse, 0.13, empowered))
			marks.append(_attack_pose_action_mark(14.0, -8.0, 25.0 + float(reach) * 2.0, -18.0, Color(color.r, color.g, color.b, 0.14), 1.6 * pulse, 0.11))
		ACTION_RUNE_CLEAVE:
			marks.append(_attack_pose_action_mark(0.0, 19.0, 31.0 + float(reach) * 4.0, -18.0, main_color, 3.5 * pulse, 0.16, true))
			marks.append(_attack_pose_action_mark(11.0, -16.0, 11.0, 18.0, accent_color, 2.2 * pulse, 0.15))
		_:
			if finisher or empowered:
				marks.append(_attack_pose_action_mark(-3.0, 16.0, 25.0 + float(reach) * 4.0, -15.0, main_color, 2.8 * pulse, 0.14, finisher))
	return marks


static func _attack_pose_action_mark(start_forward: float, start_side: float, end_forward: float, end_side: float, color: Color, width: float, duration: float, cross: bool = false) -> Dictionary:
	return {
		"start_forward": start_forward,
		"start_side": start_side,
		"end_forward": end_forward,
		"end_side": end_side,
		"color": color,
		"width": width,
		"duration": duration,
		"cross": cross,
	}


static func weapon_swing_profile(style: String, combo_step: int) -> Dictionary:
	var power := clampf(float(combo_step), 1.0, 3.0)
	var profile := {
		"start_forward": 8.0,
		"start_side": -9.0,
		"strike_forward": 22.0 + power * 2.0,
		"strike_side": 10.0,
		"settle_forward": 14.0,
		"settle_side": 3.0,
		"start_rotation": -0.78,
		"strike_rotation": 0.62,
		"settle_rotation": 0.12,
		"rotate_with_side": true,
		"start_scale": Vector2.ONE * (1.18 + power * 0.05),
		"strike_scale": Vector2.ONE * (1.18 + power * 0.05) * 1.10,
		"strike_time": 0.066,
		"fade_time": 0.092,
		"streak_width": 3.0 + power * 0.45,
		"streak_alpha": 0.34,
		"accent_streak_alpha": 0.0,
		"accent_streak_width": 2.2 + power * 0.25,
		"accent_side": 0.0,
		"echo_streaks": [],
	}
	match style:
		ACTION_THRUST, "thrust":
			profile["start_forward"] = 7.0
			profile["start_side"] = 0.0
			profile["strike_forward"] = 30.0 + power * 3.0
			profile["strike_side"] = 0.0
			profile["settle_forward"] = 17.0
			profile["settle_side"] = 0.0
			profile["start_rotation"] = 0.0
			profile["strike_rotation"] = 0.0
			profile["settle_rotation"] = 0.0
			profile["rotate_with_side"] = false
			profile["start_scale"] = Vector2(0.96, 1.34) * (1.10 + power * 0.04)
			profile["strike_scale"] = Vector2(0.92, 1.52) * (1.10 + power * 0.04)
			profile["strike_time"] = 0.058
			profile["streak_width"] = 2.8 + power * 0.35
			profile["accent_streak_alpha"] = 0.18
			profile["accent_side"] = 5.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(8.0, -4.0, 34.0 + power * 2.0, -4.0, 0.18, 2.1 + power * 0.18, 0.02),
				_weapon_echo_streak(8.0, 4.0, 34.0 + power * 2.0, 4.0, 0.12, 1.8 + power * 0.16, 0.03, true),
			]
		ACTION_RIPOSTE, "riposte":
			profile["start_forward"] = 5.0
			profile["start_side"] = 12.0
			profile["strike_forward"] = 26.0 + power * 2.0
			profile["strike_side"] = -9.0
			profile["settle_forward"] = 15.0
			profile["settle_side"] = -3.0
			profile["start_rotation"] = -1.02
			profile["strike_rotation"] = 0.86
			profile["settle_rotation"] = 0.18
			profile["strike_time"] = 0.052
			profile["accent_streak_alpha"] = 0.20
			profile["accent_side"] = -7.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(7.0, 14.0, 25.0 + power * 2.0, -12.0, 0.16, 2.2 + power * 0.20, 0.02, true),
				_weapon_echo_streak(12.0, 6.0, 20.0 + power * 1.5, -8.0, 0.10, 1.8 + power * 0.15, 0.04),
			]
		ACTION_BACKSTEP, "backstep":
			profile["start_forward"] = 18.0
			profile["start_side"] = 11.0
			profile["strike_forward"] = 4.0
			profile["strike_side"] = -13.0
			profile["settle_forward"] = -7.0
			profile["settle_side"] = -4.0
			profile["start_rotation"] = 0.76
			profile["strike_rotation"] = -0.84
			profile["settle_rotation"] = -0.18
			profile["strike_time"] = 0.062
			profile["accent_streak_alpha"] = 0.18
			profile["accent_side"] = 8.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(16.0, 14.0, 0.0, -16.0, 0.17, 2.4 + power * 0.20, 0.02),
				_weapon_echo_streak(8.0, 9.0, -9.0, -5.0, 0.12, 2.0 + power * 0.18, 0.04, true),
			]
		ACTION_VAULT, "vault":
			profile["start_forward"] = -3.0
			profile["start_side"] = -8.0
			profile["strike_forward"] = 28.0 + power * 2.0
			profile["strike_side"] = 5.0
			profile["settle_forward"] = 16.0
			profile["settle_side"] = 0.0
			profile["start_rotation"] = -0.28
			profile["strike_rotation"] = 0.36
			profile["settle_rotation"] = 0.08
			profile["start_scale"] = Vector2(1.02, 1.26) * (1.12 + power * 0.04)
			profile["strike_scale"] = Vector2(1.02, 1.26) * (1.12 + power * 0.04) * 1.12
			profile["accent_streak_alpha"] = 0.16
			profile["accent_side"] = -6.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(-2.0, -10.0, 28.0 + power * 2.0, 8.0, 0.16, 2.3 + power * 0.20, 0.02),
				_weapon_echo_streak(6.0, -16.0, 22.0 + power * 2.0, -2.0, 0.10, 1.8 + power * 0.16, 0.04, true),
			]
		ACTION_DASH, "dash":
			profile["start_forward"] = -8.0
			profile["start_side"] = -11.0
			profile["strike_forward"] = 34.0 + power * 3.0
			profile["strike_side"] = 8.0
			profile["settle_forward"] = 20.0
			profile["settle_side"] = 3.0
			profile["start_rotation"] = -0.46
			profile["strike_rotation"] = 0.50
			profile["settle_rotation"] = 0.10
			profile["start_scale"] = Vector2(0.98, 1.28) * (1.10 + power * 0.04)
			profile["strike_scale"] = Vector2(1.22, 1.08) * (1.10 + power * 0.04)
			profile["strike_time"] = 0.050
			profile["fade_time"] = 0.088
			profile["streak_width"] = 3.6 + power * 0.55
			profile["streak_alpha"] = 0.40
			profile["accent_streak_alpha"] = 0.18
			profile["accent_side"] = -7.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(-6.0, -14.0, 36.0 + power * 2.5, 11.0, 0.18, 2.6 + power * 0.25, 0.01),
				_weapon_echo_streak(0.0, -6.0, 31.0 + power * 2.0, 2.0, 0.12, 2.0 + power * 0.18, 0.04, true),
			]
		ACTION_FEINT, "feint":
			profile["start_forward"] = 5.0
			profile["start_side"] = 16.0
			profile["strike_forward"] = 27.0 + power * 2.0
			profile["strike_side"] = -14.0
			profile["settle_forward"] = 13.0
			profile["settle_side"] = -5.0
			profile["start_rotation"] = -0.94
			profile["strike_rotation"] = 0.92
			profile["settle_rotation"] = 0.16
			profile["start_scale"] = Vector2(1.14, 1.24) * (1.08 + power * 0.04)
			profile["strike_scale"] = Vector2(1.28, 1.10) * (1.10 + power * 0.04)
			profile["strike_time"] = 0.058
			profile["accent_streak_alpha"] = 0.22
			profile["accent_side"] = -10.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(4.0, 17.0, 26.0 + power * 2.0, -17.0, 0.18, 2.4 + power * 0.20, 0.01, true),
				_weapon_echo_streak(10.0, 11.0, 17.0 + power * 1.5, -10.0, 0.12, 1.7 + power * 0.15, 0.04),
				_weapon_echo_streak(18.0, -8.0, 28.0 + power * 1.2, -17.0, 0.10, 1.6 + power * 0.12, 0.05),
			]
		ACTION_CRESCENT, "crescent":
			profile["start_forward"] = 7.0
			profile["start_side"] = 18.0
			profile["strike_forward"] = 25.0 + power * 2.0
			profile["strike_side"] = -19.0
			profile["settle_forward"] = 18.0
			profile["settle_side"] = -6.0
			profile["start_rotation"] = -1.18
			profile["strike_rotation"] = 1.05
			profile["settle_rotation"] = 0.24
			profile["strike_time"] = 0.074
			profile["streak_width"] = 3.6 + power * 0.55
			profile["accent_streak_alpha"] = 0.24
			profile["accent_side"] = -12.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(5.0, 20.0, 25.0 + power * 2.0, -22.0, 0.18, 2.8 + power * 0.24, 0.02, true),
				_weapon_echo_streak(10.0, 12.0, 31.0 + power * 2.0, -13.0, 0.12, 2.2 + power * 0.20, 0.04),
			]
		ACTION_SUNDER, "sunder":
			profile["start_forward"] = -2.0
			profile["start_side"] = 16.0
			profile["strike_forward"] = 33.0 + power * 3.0
			profile["strike_side"] = -12.0
			profile["settle_forward"] = 18.0
			profile["settle_side"] = -5.0
			profile["start_rotation"] = -1.34
			profile["strike_rotation"] = 0.72
			profile["settle_rotation"] = 0.12
			profile["start_scale"] = Vector2(1.28, 1.36) * (1.08 + power * 0.05)
			profile["strike_scale"] = Vector2(1.44, 1.20) * (1.10 + power * 0.05)
			profile["strike_time"] = 0.082
			profile["fade_time"] = 0.120
			profile["streak_width"] = 4.0 + power * 0.75
			profile["streak_alpha"] = 0.42
			profile["accent_streak_alpha"] = 0.28
			profile["accent_side"] = -9.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(-3.0, 19.0, 35.0 + power * 3.0, -15.0, 0.20, 3.2 + power * 0.30, 0.02, true),
				_weapon_echo_streak(4.0, 8.0, 28.0 + power * 2.0, -6.0, 0.14, 2.4 + power * 0.22, 0.05),
				_weapon_echo_streak(18.0, -18.0, 30.0 + power * 2.0, 12.0, 0.10, 2.0 + power * 0.18, 0.06),
			]
		ACTION_RUNE_CLEAVE, "rune_cleave":
			profile["start_forward"] = 2.0
			profile["start_side"] = 19.0
			profile["strike_forward"] = 30.0 + power * 3.0
			profile["strike_side"] = -18.0
			profile["settle_forward"] = 16.0
			profile["settle_side"] = -7.0
			profile["start_rotation"] = -1.18
			profile["strike_rotation"] = 1.04
			profile["settle_rotation"] = 0.20
			profile["start_scale"] = Vector2(1.18, 1.32) * (1.10 + power * 0.05)
			profile["strike_scale"] = Vector2(1.42, 1.14) * (1.12 + power * 0.05)
			profile["strike_time"] = 0.074
			profile["fade_time"] = 0.112
			profile["streak_width"] = 4.0 + power * 0.70
			profile["streak_alpha"] = 0.44
			profile["accent_streak_alpha"] = 0.30
			profile["accent_streak_width"] = 2.8 + power * 0.32
			profile["accent_side"] = -12.0
			profile["echo_streaks"] = [
				_weapon_echo_streak(2.0, 21.0, 31.0 + power * 3.0, -20.0, 0.20, 3.0 + power * 0.28, 0.02, true),
				_weapon_echo_streak(10.0, -16.0, 10.0, 18.0, 0.14, 2.4 + power * 0.20, 0.04, true),
				_weapon_echo_streak(19.0, -12.0, 32.0 + power * 1.5, 12.0, 0.12, 2.0 + power * 0.18, 0.05),
			]
		ACTION_WHIRL, "whirl":
			profile["start_forward"] = 12.0 + power
			profile["start_side"] = 0.0
			profile["strike_forward"] = 23.0 + power * 1.4
			profile["strike_side"] = 0.0
			profile["settle_forward"] = 17.0 + power
			profile["settle_side"] = 0.0
			profile["start_rotation"] = -0.52
			profile["strike_rotation"] = 1.10
			profile["settle_rotation"] = 0.34
			profile["rotate_with_side"] = false
			profile["start_scale"] = Vector2.ONE * (1.04 + power * 0.04)
			profile["strike_scale"] = Vector2.ONE * (1.04 + power * 0.04) * 1.08
			profile["strike_time"] = 0.078
			profile["streak_alpha"] = 0.28
			profile["echo_streaks"] = [
				_weapon_echo_streak(13.0, -6.0, 25.0 + power * 1.3, 6.0, 0.10, 1.8 + power * 0.14, 0.02),
			]
	return profile


static func _weapon_echo_streak(from_forward: float, from_side: float, to_forward: float, to_side: float, alpha: float, width: float, delay: float = 0.0, accent: bool = false) -> Dictionary:
	return {
		"from_forward": from_forward,
		"from_side": from_side,
		"to_forward": to_forward,
		"to_side": to_side,
		"alpha": alpha,
		"width": width,
		"delay": delay,
		"accent": accent,
	}


static func weapon_identity_marks(style: String, combo_step: int, max_combo: int) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var power := clampf(float(combo_step), 1.0, 3.0)
	var finisher := is_combo_finisher(combo_step, max_combo)
	match style:
		ACTION_THRUST, "thrust":
			marks.append(_weapon_echo_streak(10.0, 0.0, 42.0 + power * 3.0, 0.0, 0.22, 2.4 + power * 0.20, 0.0))
			marks.append(_weapon_echo_streak(28.0, -6.0, 39.0 + power * 2.0, 0.0, 0.13, 1.8, 0.0, true))
			marks.append(_weapon_echo_streak(28.0, 6.0, 39.0 + power * 2.0, 0.0, 0.11, 1.6, 0.0))
		ACTION_SUNDER, "sunder":
			marks.append(_weapon_echo_streak(-1.0, 21.0, 39.0 + power * 3.0, -18.0, 0.24, 3.4 + power * 0.34, 0.0, true))
			marks.append(_weapon_echo_streak(4.0, -16.0, 37.0 + power * 2.0, 14.0, 0.15, 2.2 + power * 0.18, 0.0))
			marks.append(_weapon_echo_streak(24.0, -22.0, 24.0, 22.0, 0.12, 2.0, 0.02, true))
		ACTION_FEINT, "feint":
			marks.append(_weapon_echo_streak(0.0, 19.0, 28.0 + power * 2.0, -19.0, 0.17, 2.2 + power * 0.18, 0.0, true))
			marks.append(_weapon_echo_streak(8.0, -14.0, 24.0 + power * 2.0, 16.0, 0.11, 1.7, 0.02))
			marks.append(_weapon_echo_streak(18.0, 15.0, 33.0 + power, -6.0, 0.10, 1.5, 0.04, true))
		ACTION_RUNE_CLEAVE, "rune_cleave":
			marks.append(_weapon_echo_streak(2.0, 22.0, 34.0 + power * 3.0, -22.0, 0.22, 3.0 + power * 0.26, 0.0, true))
			marks.append(_weapon_echo_streak(14.0, -18.0, 14.0, 20.0, 0.16, 2.2, 0.02, true))
			marks.append(_weapon_echo_streak(24.0, -13.0, 38.0 + power * 2.0, 12.0, 0.12, 1.9, 0.04))
		ACTION_CRESCENT, "crescent":
			marks.append(_weapon_echo_streak(2.0, 23.0, 29.0 + power * 2.0, -24.0, 0.20, 2.8 + power * 0.22, 0.0, true))
			marks.append(_weapon_echo_streak(16.0, 20.0, 38.0 + power * 2.0, -10.0, 0.12, 2.0, 0.02))
			if finisher:
				marks.append(_weapon_echo_streak(20.0, -23.0, 42.0 + power * 2.0, 18.0, 0.13, 2.1, 0.04, true))
		ACTION_DASH, "dash":
			marks.append(_weapon_echo_streak(-10.0, -14.0, 37.0 + power * 3.0, 12.0, 0.16, 2.5 + power * 0.22, 0.0))
			marks.append(_weapon_echo_streak(-4.0, 9.0, 34.0 + power * 2.0, -4.0, 0.11, 1.8, 0.03, true))
		ACTION_BACKSTEP, "backstep":
			marks.append(_weapon_echo_streak(18.0, 16.0, -8.0, -10.0, 0.16, 2.3 + power * 0.18, 0.0))
			marks.append(_weapon_echo_streak(10.0, -12.0, -12.0, 5.0, 0.10, 1.7, 0.03, true))
		ACTION_VAULT, "vault":
			marks.append(_weapon_echo_streak(-6.0, -12.0, 32.0 + power * 2.0, 10.0, 0.15, 2.3 + power * 0.16, 0.0))
			marks.append(_weapon_echo_streak(3.0, 13.0, 29.0 + power * 2.0, -8.0, 0.10, 1.8, 0.03, true))
		ACTION_RIPOSTE, "riposte":
			marks.append(_weapon_echo_streak(4.0, 15.0, 29.0 + power * 2.0, -14.0, 0.18, 2.4 + power * 0.18, 0.0, true))
			marks.append(_weapon_echo_streak(10.0, -9.0, 24.0 + power * 2.0, 8.0, 0.11, 1.7, 0.02))
		_:
			if finisher:
				marks.append(_weapon_echo_streak(0.0, 17.0, 31.0 + power * 2.0, -17.0, 0.15, 2.3, 0.0, true))
	return marks


static func normal_attack_animation_profile(combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	return {
		"afterimage_alpha": 0.20 + ratio * 0.12,
		"lunge_distance": 7.5 + float(maxi(combo_step - 1, 0)) * 2.2 + (1.6 if finisher else 0.0),
		"windup_rotation": -0.08 - ratio * 0.05,
		"strike_rotation": 0.14 + ratio * 0.08,
		"windup_scale": Vector2(0.94 - ratio * 0.02, 1.06 + ratio * 0.03),
		"strike_scale": Vector2(1.07 + ratio * 0.08, 0.93 - ratio * 0.04),
		"windup_time": 0.026 + (0.010 if finisher else 0.0),
		"strike_time": 0.044 + ratio * 0.012,
		"recover_time": 0.078 + ratio * 0.018,
		"anticipation_reach": 2 if finisher else 1,
		"trail_width": 1.0 + ratio * 0.35,
	}


static func normal_attack_motion_profile(combo_step: int, max_combo: int, target_profile: Dictionary = {}, room_combo_profile: Dictionary = {}, pickup_attack_profile: Dictionary = {}) -> Dictionary:
	var profile := normal_attack_animation_profile(combo_step, max_combo)
	if target_profile.has("color"):
		profile["slash_color"] = target_profile.get("color", Color(0.86, 0.96, 0.88, 0.84))
	if target_profile.is_empty():
		profile["weapon_style"] = "slash"
		_apply_room_combo_normal_attack_overlay(profile, room_combo_profile)
		_apply_pickup_attack_preload_overlay(profile, pickup_attack_profile)
		return profile

	var read_style := str(target_profile.get("read_style", ""))
	var damage_bonus := int(target_profile.get("damage_bonus", 0))
	var heavy_breach := read_style == "ash_bulwark_break" or read_style == "cinder_break" or read_style == "gate_lance_break" or read_style == "boss_counter_read" or read_style == "bulwark_cut"
	var precision_break := read_style == "jailer_break" or read_style == "prism_break" or read_style == "rift_break" or read_style == "mirage_cut" or read_style == "swift_cut"
	var support_break := read_style == "glass_mender_break" or read_style == "support_break" or read_style == "command_break" or read_style == "commander_cut"
	var toxin_break := read_style == "plague_cut" or read_style == "miasma_cut" or read_style == "blight_cut"
	var frost_break := read_style == "frost_cut" or read_style == "thaw_cut" or read_style == "snare_cut" or read_style == "frostbound_cut" or read_style == "volatile_cut"
	var storm_break := read_style == "storm_cut" or read_style == "conduit_cut" or read_style == "runebound_cut"
	var combo_break := read_style == "combo_wraith_break"
	var afterimage_alpha := float(profile.get("afterimage_alpha", 0.24))
	var lunge_distance := float(profile.get("lunge_distance", 8.0))
	var trail_width := float(profile.get("trail_width", 1.0))
	var anticipation_reach := int(profile.get("anticipation_reach", 1))
	var windup_scale: Vector2 = profile.get("windup_scale", Vector2(0.94, 1.06))
	var strike_scale: Vector2 = profile.get("strike_scale", Vector2(1.08, 0.92))

	if heavy_breach:
		profile["afterimage_alpha"] = afterimage_alpha + 0.08
		profile["lunge_distance"] = lunge_distance + 2.0 + float(damage_bonus) * 0.8
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.08
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + 0.12
		profile["windup_scale"] = Vector2(windup_scale.x - 0.04, windup_scale.y + 0.08)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.14, strike_scale.y - 0.06)
		profile["strike_time"] = float(profile.get("strike_time", 0.044)) + 0.010
		profile["trail_width"] = trail_width + 0.42
		profile["anticipation_reach"] = anticipation_reach + 1
		profile["weapon_style"] = ACTION_SUNDER
		if read_style == "boss_counter_read" or read_style == "bulwark_cut":
			profile["pose_action"] = ACTION_SUNDER
			profile["strike_time"] = float(profile.get("strike_time", 0.054)) + 0.006
			profile["recover_time"] = maxf(0.058, float(profile.get("recover_time", 0.088)) - 0.008)
	elif precision_break:
		profile["afterimage_alpha"] = afterimage_alpha + 0.05
		profile["lunge_distance"] = lunge_distance + (1.8 if read_style == "mirage_cut" else 1.2)
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.03
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + 0.04
		profile["windup_scale"] = Vector2(windup_scale.x - 0.02, windup_scale.y + 0.05)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.06, strike_scale.y + 0.02)
		profile["recover_time"] = maxf(0.050, float(profile.get("recover_time", 0.082)) - (0.012 if read_style == "mirage_cut" else 0.004))
		profile["trail_width"] = trail_width + (0.34 if read_style == "mirage_cut" else 0.26)
		profile["weapon_style"] = ACTION_THRUST
		if read_style == "mirage_cut" or read_style == "swift_cut":
			profile["pose_action"] = ACTION_FEINT
	elif support_break:
		profile["afterimage_alpha"] = afterimage_alpha + 0.04
		profile["lunge_distance"] = lunge_distance + 0.8
		profile["recover_time"] = maxf(0.050, float(profile.get("recover_time", 0.082)) - 0.010)
		profile["trail_width"] = trail_width + 0.20
		profile["weapon_style"] = ACTION_RIPOSTE
	elif combo_break:
		profile["afterimage_alpha"] = afterimage_alpha + 0.08
		profile["lunge_distance"] = lunge_distance + 1.7 + float(damage_bonus) * 0.5
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.05
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + 0.10
		profile["windup_scale"] = Vector2(windup_scale.x - 0.03, windup_scale.y + 0.07)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.13, strike_scale.y - 0.03)
		profile["strike_time"] = maxf(0.040, float(profile.get("strike_time", 0.044)) - 0.004)
		profile["recover_time"] = maxf(0.052, float(profile.get("recover_time", 0.082)) - 0.010)
		profile["trail_width"] = trail_width + 0.38
		profile["anticipation_reach"] = anticipation_reach + 1
		profile["weapon_style"] = ACTION_FEINT
		profile["pose_action"] = ACTION_FEINT
	elif toxin_break:
		profile["afterimage_alpha"] = afterimage_alpha + 0.06
		profile["lunge_distance"] = lunge_distance + 1.0 + float(damage_bonus) * 0.5
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.05
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + 0.08
		profile["windup_scale"] = Vector2(windup_scale.x - 0.03, windup_scale.y + 0.06)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.08, strike_scale.y - 0.02)
		profile["recover_time"] = maxf(0.054, float(profile.get("recover_time", 0.082)) - 0.006)
		profile["trail_width"] = trail_width + 0.30
		profile["anticipation_reach"] = anticipation_reach + 1
		profile["weapon_style"] = ACTION_CRESCENT
		profile["pose_action"] = ACTION_CRESCENT
		if read_style == "blight_cut":
			profile["lunge_distance"] = float(profile.get("lunge_distance", lunge_distance)) + 0.4
			profile["trail_width"] = float(profile.get("trail_width", trail_width)) + 0.12
	elif frost_break:
		profile["afterimage_alpha"] = afterimage_alpha + (0.07 if read_style == "thaw_cut" or read_style == "frostbound_cut" else 0.05)
		profile["lunge_distance"] = lunge_distance + 1.4 + float(damage_bonus) * 0.4
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.02
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + (0.09 if read_style == "thaw_cut" or read_style == "frostbound_cut" else 0.05)
		profile["windup_scale"] = Vector2(windup_scale.x - 0.04, windup_scale.y + 0.07)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.10, strike_scale.y + 0.02)
		profile["strike_time"] = maxf(0.040, float(profile.get("strike_time", 0.044)) - 0.004)
		profile["recover_time"] = maxf(0.052, float(profile.get("recover_time", 0.082)) - (0.010 if read_style == "thaw_cut" or read_style == "frostbound_cut" else 0.004))
		profile["trail_width"] = trail_width + (0.34 if read_style == "thaw_cut" or read_style == "frostbound_cut" else 0.24)
		profile["anticipation_reach"] = anticipation_reach + 1
		profile["weapon_style"] = ACTION_THRUST
		profile["pose_action"] = ACTION_BACKSTEP if read_style == "thaw_cut" or read_style == "frostbound_cut" else ACTION_THRUST
	elif storm_break:
		profile["afterimage_alpha"] = afterimage_alpha + 0.07
		profile["lunge_distance"] = lunge_distance + 1.5 + float(damage_bonus) * 0.45
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) - 0.04
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.16)) + 0.07
		profile["windup_scale"] = Vector2(windup_scale.x - 0.03, windup_scale.y + 0.07)
		profile["strike_scale"] = Vector2(strike_scale.x + 0.12, strike_scale.y)
		profile["strike_time"] = maxf(0.038, float(profile.get("strike_time", 0.044)) - 0.006)
		profile["recover_time"] = maxf(0.056, float(profile.get("recover_time", 0.082)) - 0.006)
		profile["trail_width"] = trail_width + 0.34
		profile["anticipation_reach"] = anticipation_reach + 1
		profile["weapon_style"] = ACTION_RUNE_CLEAVE if read_style == "runebound_cut" else (ACTION_THRUST if read_style == "conduit_cut" else ACTION_SUNDER)
		profile["pose_action"] = ACTION_RUNE_CLEAVE if read_style == "runebound_cut" else ACTION_THRUST
	else:
		profile["afterimage_alpha"] = afterimage_alpha + 0.03
		profile["lunge_distance"] = lunge_distance + 0.6
		profile["trail_width"] = trail_width + 0.18
		profile["weapon_style"] = "slash"
	_apply_room_combo_normal_attack_overlay(profile, room_combo_profile)
	_apply_pickup_attack_preload_overlay(profile, pickup_attack_profile)
	return profile


static func _apply_pickup_attack_preload_overlay(profile: Dictionary, pickup_attack_profile: Dictionary) -> void:
	if pickup_attack_profile.is_empty() or not bool(pickup_attack_profile.get("active", false)):
		return
	var pickup_color: Color = pickup_attack_profile.get("slash_color", profile.get("slash_color", Color(0.86, 0.96, 0.88, 0.92)))
	var base_color: Color = profile.get("slash_color", pickup_color)
	var mixed_color := base_color.lerp(pickup_color, 0.48)
	profile["slash_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(base_color.a, pickup_color.a))
	var afterimage_color: Color = pickup_attack_profile.get("afterimage_color", Color(mixed_color.r, mixed_color.g, mixed_color.b, 0.26))
	profile["afterimage_color"] = afterimage_color
	profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), afterimage_color.a)
	profile["lunge_distance"] = float(profile.get("lunge_distance", 7.5)) + float(pickup_attack_profile.get("lunge_bonus", 0.0))
	profile["trail_width"] = float(profile.get("trail_width", 1.0)) + float(pickup_attack_profile.get("trail_width_bonus", 0.0))
	profile["anticipation_reach"] = int(profile.get("anticipation_reach", 1)) + int(pickup_attack_profile.get("anticipation_bonus", 0))
	profile["windup_time"] = float(profile.get("windup_time", 0.026)) * float(pickup_attack_profile.get("windup_multiplier", 1.0))
	profile["strike_time"] = float(profile.get("strike_time", 0.044)) * float(pickup_attack_profile.get("strike_multiplier", 1.0))
	profile["recover_time"] = float(profile.get("recover_time", 0.078)) * float(pickup_attack_profile.get("recover_multiplier", 1.0))
	if str(pickup_attack_profile.get("weapon_style", "")) != "":
		profile["weapon_style"] = str(pickup_attack_profile.get("weapon_style", "slash"))
	if str(pickup_attack_profile.get("pose_action", "")) != "":
		profile["pose_action"] = str(pickup_attack_profile.get("pose_action", profile.get("weapon_style", "slash")))
	profile["pose_empowered"] = true
	profile["pickup_attack_preload"] = true
	profile["pickup_attack_label"] = str(pickup_attack_profile.get("label", "Primed strike"))


static func _apply_room_combo_normal_attack_overlay(profile: Dictionary, room_combo_profile: Dictionary) -> void:
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if tag == "" or severity <= 1:
		return
	var severity_scale := clampf(float(severity) / 4.0, 0.45, 1.35)
	var pressure_color := _room_combo_player_attack_color(tag)
	var base_color: Color = profile.get("slash_color", pressure_color)
	var mixed_color := base_color.lerp(pressure_color, 0.30 + severity_scale * 0.12)
	profile["slash_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(base_color.a, 0.88))
	profile["afterimage_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, 0.22 + severity_scale * 0.08)
	profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.22 + severity_scale * 0.08)
	profile["trail_width"] = float(profile.get("trail_width", 1.0)) + 0.12 + severity_scale * 0.10
	profile["pose_empowered"] = true
	profile["room_combo_tag"] = tag
	match tag:
		"control":
			profile["windup_time"] = float(profile.get("windup_time", 0.026)) * (1.06 + severity_scale * 0.04)
			profile["recover_time"] = maxf(0.050, float(profile.get("recover_time", 0.078)) - 0.006)
			profile["anticipation_reach"] = maxi(int(profile.get("anticipation_reach", 1)), 2)
			profile["weapon_style"] = ACTION_FEINT
			profile["pose_action"] = ACTION_FEINT
		"lane":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 7.5)) + 1.0 + severity_scale
			profile["strike_time"] = maxf(0.036, float(profile.get("strike_time", 0.044)) - 0.004)
			profile["anticipation_reach"] = maxi(int(profile.get("anticipation_reach", 1)), 2)
			profile["weapon_style"] = ACTION_THRUST
			profile["pose_action"] = ACTION_THRUST
		"zone":
			profile["trail_width"] = float(profile.get("trail_width", 1.0)) + 0.26 + severity_scale * 0.12
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.08)) - 0.04
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.14)) + 0.08
			profile["weapon_style"] = ACTION_CRESCENT
			profile["pose_action"] = ACTION_CRESCENT
		"burst":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 7.5)) + 1.6 + severity_scale * 0.8
			profile["windup_time"] = maxf(0.018, float(profile.get("windup_time", 0.026)) * 0.82)
			profile["strike_time"] = maxf(0.034, float(profile.get("strike_time", 0.044)) * 0.88)
			profile["recover_time"] = maxf(0.052, float(profile.get("recover_time", 0.078)) * 0.90)
			profile["weapon_style"] = ACTION_DASH
		"shield":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 7.5)) + 1.2
			profile["trail_width"] = float(profile.get("trail_width", 1.0)) + 0.36
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.08)) - 0.06
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.14)) + 0.10
			profile["weapon_style"] = ACTION_SUNDER
			profile["pose_action"] = ACTION_SUNDER
		"support":
			profile["recover_time"] = maxf(0.050, float(profile.get("recover_time", 0.078)) - 0.012)
			profile["trail_width"] = float(profile.get("trail_width", 1.0)) + 0.18
			profile["weapon_style"] = ACTION_RIPOSTE
			profile["pose_action"] = ACTION_RIPOSTE
		"ritual":
			profile["windup_time"] = float(profile.get("windup_time", 0.026)) * 1.08
			profile["strike_time"] = float(profile.get("strike_time", 0.044)) * 1.04
			profile["anticipation_reach"] = maxi(int(profile.get("anticipation_reach", 1)), 2)
			profile["weapon_style"] = ACTION_RUNE_CLEAVE
			profile["pose_action"] = ACTION_RUNE_CLEAVE


static func _room_combo_player_attack_color(room_combo_tag: String) -> Color:
	match room_combo_tag:
		"control":
			return Color(0.82, 0.66, 1.0, 0.94)
		"lane":
			return Color(0.50, 0.94, 1.0, 0.94)
		"zone":
			return Color(1.0, 0.54, 0.24, 0.94)
		"burst":
			return Color(0.62, 1.0, 0.84, 0.96)
		"shield":
			return Color(1.0, 0.82, 0.30, 0.96)
		"support":
			return Color(0.62, 1.0, 0.58, 0.92)
		"ritual":
			return Color(1.0, 0.56, 0.92, 0.94)
	return Color(0.86, 0.96, 0.88, 0.90)


static func attack_anticipation_profile(combo_step: int, max_combo: int, color: Color, reach: int = 1) -> Dictionary:
	var power := clampf(float(combo_step), 1.0, 3.0)
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var max_reach := maxi(reach, 1)
	var draw_alpha := 0.16 + power * 0.035
	return {
		"max_reach": max_reach,
		"primary_color": Color(color.r, color.g, color.b, draw_alpha),
		"secondary_color": Color(color.r, color.g, color.b, draw_alpha * 0.62),
		"primary_start_forward": -7.0 - ratio,
		"primary_start_side": -(9.0 + power),
		"primary_end_forward": 10.0 + power * 2.0 + ratio * 2.0,
		"primary_end_side": 7.0 + power,
		"primary_width": 2.4 + power * 0.45,
		"primary_duration": 0.12,
		"secondary_start_forward": -5.0,
		"secondary_start_side": 8.0 + power,
		"secondary_end_forward": 12.0 + power * 2.0 + ratio,
		"secondary_end_side": -(8.0 + power),
		"secondary_width": 2.0 + power * 0.35,
		"secondary_duration": 0.11,
		"near_cell_alpha": 0.12 + (0.03 if finisher else 0.0),
		"far_cell_alpha": 0.07 + (0.02 if finisher else 0.0),
		"finisher": finisher,
		"finisher_line_color": Color(1.0, 0.86, 0.28, 0.24 + ratio * 0.06),
		"finisher_line_width": 5.0 + ratio,
	}


static func finisher_motion_profile(combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	return {
		"primary_color": Color(1.0, 0.86, 0.28, 0.58 + ratio * 0.04),
		"secondary_color": Color(1.0, 0.96, 0.58, 0.38 + ratio * 0.04),
		"primary_start_forward": -4.0,
		"primary_start_side": -18.0 - ratio * 2.0,
		"primary_end_forward": 34.0 + ratio * 4.0,
		"primary_end_side": 14.0 + ratio * 2.0,
		"primary_width": 6.2 + ratio * 0.8,
		"primary_duration": 0.20,
		"secondary_start_forward": -4.0,
		"secondary_start_side": 18.0 + ratio * 2.0,
		"secondary_end_forward": 34.0 + ratio * 4.0,
		"secondary_end_side": -14.0 - ratio * 2.0,
		"secondary_width": 4.0 + ratio * 0.5,
		"secondary_duration": 0.18,
		"cell_reach": 2,
		"cell_burst_color": Color(1.0, 0.84, 0.28, 0.18 + ratio * 0.04),
		"foot_dust_color": Color(1.0, 0.78, 0.24, 0.24),
	}


static func finisher_sweep_motion_profile(color: Color, front_reach: int = 1) -> Dictionary:
	var sweep_alpha := clampf(color.a, 0.18, 0.72)
	var reach := maxi(front_reach, 1)
	return {
		"front_reach": reach,
		"primary_color": Color(color.r, color.g, color.b, sweep_alpha),
		"secondary_color": Color(color.r, color.g, color.b, sweep_alpha * 0.68),
		"primary_origin_side": -20.0,
		"primary_origin_forward": 2.0,
		"primary_target_side": 24.0,
		"primary_target_forward": 8.0,
		"primary_width": 7.0 + float(reach - 1) * 0.4,
		"primary_duration": 0.18,
		"secondary_origin_side": 20.0,
		"secondary_origin_forward": 2.0,
		"secondary_target_side": -24.0,
		"secondary_target_forward": 8.0,
		"secondary_width": 4.8 + float(reach - 1) * 0.25,
		"secondary_duration": 0.16,
		"cross_color": Color(color.r, color.g, color.b, sweep_alpha * 0.48),
		"target_burst_color": Color(color.r, color.g, color.b, sweep_alpha * 0.55),
		"front_burst_color": Color(color.r, color.g, color.b, sweep_alpha * 0.36),
		"foot_dust_color": Color(color.r, color.g, color.b, 0.22),
	}


static func combo_signal_profile(combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var color := Color(0.52, 0.96, 0.84, 0.54).lerp(Color(1.0, 0.78, 0.24, 0.68), ratio)
	return {
		"color": color,
		"burst_alpha": 0.24 + ratio * 0.20,
		"ring_radius": 15.0 + float(combo_step) * 3.0,
		"ring_mark_width": 3.0 + ratio * 2.0,
		"ring_duration": 0.18,
		"label": "Finisher ready" if finisher else "Chain " + str(combo_step),
		"label_offset": Vector2(-38, -70) if finisher else Vector2(-22, -62),
		"label_color": Color(1.0, 0.86, 0.32, 1.0) if finisher else Color(color.r, color.g, color.b, 1.0),
		"finisher": finisher,
		"finisher_line_color": Color(1.0, 0.78, 0.24, 0.32),
		"finisher_line_width": 5.0,
	}


static func combo_finisher_telegraph_profile(combo_step: int, max_combo: int, arc_charge: int, max_arc_charge: int, edge_charges: int, momentum: int, max_momentum: int, sweep_seal_charges: int = 0) -> Dictionary:
	if not is_combo_finisher(combo_step, max_combo):
		return {"active": false}
	var arc_ready := arc_charge >= max_arc_charge
	var sweep_ready := sweep_seal_charges > 0
	var edge_ready := edge_charges > 0
	var momentum_ready := momentum >= max_momentum
	var pressure_count := (1 if arc_ready else 0) + (1 if sweep_ready else 0) + (1 if edge_ready else 0) + (1 if momentum_ready else 0)
	var primary := Color(1.0, 0.78, 0.24, 0.72)
	var accent := Color(1.0, 0.92, 0.48, 0.44)
	var label := "Finisher stance"
	if sweep_ready:
		primary = Color(1.0, 0.90, 0.34, 0.78)
		accent = Color(0.70, 1.0, 0.88, 0.46)
		label = "Sweep finisher"
	elif arc_ready:
		primary = Color(1.0, 0.94, 0.50, 0.78)
		accent = Color(0.92, 0.78, 1.0, 0.48)
		label = "Arc finisher"
	elif edge_ready or momentum_ready:
		primary = Color(1.0, 0.70, 0.20, 0.74)
		accent = Color(1.0, 0.88, 0.36, 0.42)
		label = "Heavy finisher"
	return {
		"active": true,
		"primary_color": primary,
		"accent_color": accent,
		"ghost_color": Color(primary.r, primary.g, primary.b, 0.22 + float(pressure_count) * 0.04),
		"label": label,
		"reach": 34.0 + float(pressure_count) * 4.0,
		"spread": 17.0 + float(pressure_count) * 1.5,
		"slash_width": 5.4 + float(pressure_count) * 0.55,
		"accent_width": 3.6 + float(pressure_count) * 0.35,
		"foot_width": 4.0,
		"duration": 0.22,
		"accent_duration": 0.18,
		"burst_alpha": 0.28 + float(pressure_count) * 0.04,
		"arc_ready": arc_ready,
		"sweep_ready": sweep_ready,
		"pressure_count": pressure_count,
	}


static func combo_ready_silhouette_profile(combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var color := Color(0.52, 0.96, 0.84, 0.34).lerp(Color(1.0, 0.78, 0.24, 0.58), ratio)
	return {
		"color": color,
		"reach": 13.0 + ratio * 12.0,
		"spread": 12.0 + ratio * 8.0,
		"primary_width": 3.8 + ratio * 2.2,
		"primary_duration": 0.20,
		"secondary": combo_step >= 2,
		"secondary_alpha_multiplier": 0.62,
		"secondary_width": 3.0 + ratio * 1.4,
		"secondary_duration": 0.18,
		"finisher": finisher,
		"finisher_color": Color(1.0, 0.92, 0.48, 0.46),
		"finisher_width": 4.2,
		"finisher_duration": 0.20,
	}


static func combo_impact_profile(combo_step: int, max_combo: int, is_critical: bool, target_profile: Dictionary = {}, room_combo_profile: Dictionary = {}, pickup_attack_profile: Dictionary = {}) -> Dictionary:
	var impact_color := combo_slash_color(combo_step, is_critical, max_combo)
	var profile := {}
	if is_combo_finisher(combo_step, max_combo):
		profile = {
			"impact_color": impact_color,
			"burst_alpha": 0.58,
			"cross_alpha": 0.34,
			"sparks": 5,
			"finisher": true,
			"line_color": Color(1.0, 0.82, 0.28, 0.38),
			"line_echo_color": Color(1.0, 0.62, 0.20, 0.24),
			"line_cross_color": Color(1.0, 0.76, 0.24, 0.30),
			"primary_line_width": 8.0,
			"echo_line_width": 4.0,
			"cross_line_width": 5.0,
			"shake_duration": 0.055,
			"shake_strength": 1.4,
		}
	elif combo_step == 2:
		profile = {
			"impact_color": impact_color,
			"burst_color": Color(0.54, 0.96, 0.82, 0.32),
			"sparks": 3,
			"finisher": false,
		}
	else:
		profile = {
			"impact_color": impact_color,
			"burst_color": Color(0.86, 0.96, 0.76, 0.24),
			"sparks": 2,
			"finisher": false,
	}
	_apply_target_combo_impact_overlay(profile, target_profile)
	_apply_room_combo_impact_overlay(profile, room_combo_profile)
	_apply_pickup_attack_impact_overlay(profile, pickup_attack_profile)
	return profile


static func _apply_target_combo_impact_overlay(profile: Dictionary, target_profile: Dictionary) -> void:
	if target_profile.is_empty():
		return
	var target_color: Color = target_profile.get("color", profile.get("impact_color", Color(0.86, 0.96, 0.88, 0.84)))
	var base_color: Color = profile.get("impact_color", target_color)
	var read_style := str(target_profile.get("read_style", "intent_break"))
	var mixed_color := base_color.lerp(target_color, 0.56)
	profile["impact_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(base_color.a, target_color.a))
	profile["burst_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(float(profile.get("burst_alpha", 0.24)), 0.30))
	profile["burst_alpha"] = maxf(float(profile.get("burst_alpha", 0.0)), 0.34)
	profile["cross_alpha"] = maxf(float(profile.get("cross_alpha", 0.0)), 0.22)
	profile["sparks"] = int(profile.get("sparks", 2)) + (2 if int(target_profile.get("damage_bonus", 0)) > 0 else 1)
	profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.35
	profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + 1.8
	profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.035
	profile["impact_marks"] = _merged_impact_marks(profile.get("impact_marks", []), _target_combo_impact_marks(read_style, target_color))
	if read_style == "ash_bulwark_break" or read_style == "cinder_break" or read_style == "gate_lance_break" or read_style == "boss_counter_read" or read_style == "bulwark_cut":
		profile["shake_duration"] = maxf(float(profile.get("shake_duration", 0.0)), 0.045)
		profile["shake_strength"] = maxf(float(profile.get("shake_strength", 0.0)), 0.95)
		profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.55
	elif read_style == "rail_duel_break" or read_style == "pike_line_break" or read_style == "deadeye_break" or read_style == "prism_lance_break":
		profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + 3.0
		profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.38
		profile["sparks"] = int(profile.get("sparks", 2)) + 1
	elif read_style == "echo_duelist_break" or read_style == "blade_dancer_break" or read_style == "shadow_fencer_break" or read_style == "vault_skulker_break":
		profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + 2.1
		profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.18
		profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.030
	elif read_style == "mirage_cut" or read_style == "swift_cut" or read_style == "jailer_break" or read_style == "prism_break" or read_style == "rift_break":
		profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + 2.4
		profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.20
	elif read_style == "storm_cut" or read_style == "conduit_cut" or read_style == "runebound_cut":
		profile["sparks"] = int(profile.get("sparks", 2)) + 1
		profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.025


static func _target_combo_impact_marks(read_style: String, color: Color) -> Array:
	var mark_color := Color(color.r, color.g, color.b, clampf(color.a * 0.64, 0.26, 0.62))
	var light_color := Color(color.r, color.g, color.b, clampf(color.a * 0.42, 0.18, 0.46))
	if read_style == "ash_bulwark_break" or read_style == "cinder_break" or read_style == "gate_lance_break" or read_style == "boss_counter_read" or read_style == "bulwark_cut":
		return [
			_impact_mark(-19.0, -8.0, 19.0, 11.0, mark_color, 4.8, 0.18),
			_impact_mark(-10.0, 6.0, 10.0, -10.0, light_color, 3.2, 0.16),
			_impact_mark(0.0, -16.0, 0.0, 17.0, light_color, 2.6, 0.14),
		]
	if read_style == "mirage_cut" or read_style == "swift_cut" or read_style == "jailer_break" or read_style == "prism_break" or read_style == "rift_break":
		return [
			_impact_mark(-5.0, -20.0, 5.0, 22.0, mark_color, 3.0, 0.14),
			_impact_mark(9.0, -16.0, -9.0, 18.0, light_color, 2.2, 0.12),
		]
	if read_style == "rail_duel_break" or read_style == "pike_line_break" or read_style == "deadeye_break" or read_style == "prism_lance_break":
		return [
			_impact_mark(0.0, -23.0, 0.0, 27.0, mark_color, 3.6, 0.15),
			_impact_mark(-9.0, -17.0, -9.0, 20.0, light_color, 2.3, 0.13),
			_impact_mark(9.0, -15.0, 9.0, 18.0, light_color, 2.0, 0.12),
		]
	if read_style == "echo_duelist_break" or read_style == "blade_dancer_break" or read_style == "shadow_fencer_break" or read_style == "vault_skulker_break":
		return [
			_impact_mark(-17.0, -14.0, 17.0, 15.0, mark_color, 3.0, 0.14),
			_impact_mark(17.0, -14.0, -17.0, 15.0, light_color, 2.2, 0.12),
			_impact_mark(-12.0, 7.0, 12.0, 7.0, light_color, 1.9, 0.11),
		]
	if read_style == "plague_cut" or read_style == "miasma_cut" or read_style == "blight_cut":
		return [
			_impact_mark(-17.0, -6.0, 17.0, 7.0, mark_color, 3.4, 0.16),
			_impact_mark(-13.0, 11.0, 4.0, -4.0, light_color, 2.4, 0.14),
			_impact_mark(10.0, 9.0, -2.0, -11.0, light_color, 2.2, 0.14),
		]
	if read_style == "thaw_cut" or read_style == "snare_cut" or read_style == "frostbound_cut" or read_style == "volatile_cut":
		return [
			_impact_mark(-18.0, -4.0, 18.0, 5.0, mark_color, 3.2, 0.15),
			_impact_mark(-12.0, -12.0, 12.0, 13.0, light_color, 2.4, 0.13),
		]
	if read_style == "storm_cut" or read_style == "conduit_cut" or read_style == "runebound_cut":
		return [
			_impact_mark(-18.0, -2.0, 18.0, 3.0, mark_color, 3.8, 0.15),
			_impact_mark(14.0, -13.0, -14.0, 14.0, light_color, 2.6, 0.13),
			_impact_mark(-4.0, -19.0, 4.0, 20.0, light_color, 2.4, 0.13),
		]
	if read_style == "glass_mender_break" or read_style == "support_break" or read_style == "command_break" or read_style == "commander_cut":
		return [
			_impact_mark(-15.0, -9.0, 15.0, 10.0, mark_color, 3.0, 0.15),
			_impact_mark(-15.0, 9.0, 15.0, -8.0, light_color, 2.2, 0.13),
		]
	return [
		_impact_mark(-16.0, -8.0, 16.0, 9.0, mark_color, 3.0, 0.14),
	]


static func _apply_room_combo_impact_overlay(profile: Dictionary, room_combo_profile: Dictionary) -> void:
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if tag == "" or severity <= 1:
		return
	var severity_scale := clampf(float(severity) / 4.0, 0.45, 1.35)
	var pressure_color := _room_combo_player_attack_color(tag)
	var base_color: Color = profile.get("impact_color", pressure_color)
	var mixed_color := base_color.lerp(pressure_color, 0.28 + severity_scale * 0.12)
	profile["impact_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(base_color.a, 0.90))
	profile["burst_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(float(profile.get("burst_alpha", 0.22)), 0.22 + severity_scale * 0.10))
	profile["burst_alpha"] = maxf(float(profile.get("burst_alpha", 0.0)), 0.26 + severity_scale * 0.10)
	profile["cross_alpha"] = maxf(float(profile.get("cross_alpha", 0.0)), 0.16 + severity_scale * 0.08)
	profile["sparks"] = int(profile.get("sparks", 2)) + maxi(1, severity - 1)
	profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.18 + severity_scale * 0.18
	profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + 1.0 + severity_scale
	profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + severity_scale * 0.025
	profile["impact_marks"] = _merged_impact_marks(profile.get("impact_marks", []), _room_combo_impact_marks(tag, pressure_color, severity_scale))


static func _apply_pickup_attack_impact_overlay(profile: Dictionary, pickup_attack_profile: Dictionary) -> void:
	if pickup_attack_profile.is_empty() or not bool(pickup_attack_profile.get("active", false)):
		return
	var pickup_color: Color = pickup_attack_profile.get("slash_color", profile.get("impact_color", Color(0.86, 0.96, 0.88, 0.92)))
	var base_color: Color = profile.get("impact_color", pickup_color)
	var mixed_color := base_color.lerp(pickup_color, 0.42)
	profile["impact_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(base_color.a, pickup_color.a))
	profile["burst_color"] = Color(mixed_color.r, mixed_color.g, mixed_color.b, maxf(float(profile.get("burst_alpha", 0.22)), 0.30))
	profile["burst_alpha"] = maxf(float(profile.get("burst_alpha", 0.0)), 0.30)
	profile["cross_alpha"] = maxf(float(profile.get("cross_alpha", 0.0)), 0.18)
	profile["sparks"] = int(profile.get("sparks", 2)) + int(pickup_attack_profile.get("impact_sparks_bonus", 0))
	profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + float(pickup_attack_profile.get("snap_width_bonus", 0.0))
	profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + float(pickup_attack_profile.get("snap_reach_bonus", 0.0))
	profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + float(pickup_attack_profile.get("snap_alpha_bonus", 0.0))
	profile["impact_marks"] = _merged_impact_marks(profile.get("impact_marks", []), _pickup_attack_impact_marks(str(pickup_attack_profile.get("weapon_style", "")), pickup_color))


static func _pickup_attack_impact_marks(weapon_style: String, color: Color) -> Array:
	var mark_color := Color(color.r, color.g, color.b, clampf(color.a * 0.48, 0.22, 0.50))
	var light_color := Color(color.r, color.g, color.b, clampf(color.a * 0.32, 0.16, 0.38))
	match weapon_style:
		ACTION_THRUST:
			return [
				_impact_mark(0.0, -23.0, 0.0, 27.0, mark_color, 3.0, 0.15),
				_impact_mark(-7.0, -15.0, -7.0, 18.0, light_color, 2.0, 0.12),
			]
		ACTION_RIPOSTE, ACTION_FEINT:
			return [
				_impact_mark(-17.0, -12.0, 17.0, 13.0, mark_color, 2.8, 0.14),
				_impact_mark(15.0, -14.0, -15.0, 14.0, light_color, 2.0, 0.12),
			]
		ACTION_CRESCENT:
			return [
				_impact_mark(-22.0, -4.0, 22.0, 8.0, mark_color, 3.4, 0.16),
				_impact_mark(-14.0, 13.0, 12.0, -9.0, light_color, 2.2, 0.13),
			]
		ACTION_SUNDER:
			return [
				_impact_mark(-20.0, -8.0, 20.0, 9.0, mark_color, 4.2, 0.17),
				_impact_mark(0.0, -17.0, 0.0, 18.0, light_color, 2.6, 0.14),
			]
		ACTION_RUNE_CLEAVE:
			return [
				_impact_mark(-20.0, -13.0, 20.0, 14.0, mark_color, 3.2, 0.16),
				_impact_mark(20.0, -13.0, -20.0, 14.0, light_color, 2.4, 0.14),
			]
		ACTION_DASH, ACTION_BACKSTEP:
			return [
				_impact_mark(-14.0, -18.0, 14.0, 19.0, mark_color, 3.0, 0.13),
				_impact_mark(14.0, -18.0, -14.0, 19.0, light_color, 2.2, 0.12),
			]
	return [
		_impact_mark(-16.0, -8.0, 16.0, 9.0, mark_color, 2.8, 0.13),
	]


static func _room_combo_impact_marks(tag: String, color: Color, severity_scale: float) -> Array:
	var alpha := clampf(0.20 + severity_scale * 0.16, 0.20, 0.58)
	var mark_color := Color(color.r, color.g, color.b, alpha)
	var light_color := Color(color.r, color.g, color.b, alpha * 0.66)
	match tag:
		"control":
			return [
				_impact_mark(-20.0, 2.0, 8.0, 18.0, mark_color, 2.6, 0.17),
				_impact_mark(12.0, -18.0, -4.0, 2.0, light_color, 2.0, 0.14),
			]
		"lane":
			return [
				_impact_mark(0.0, -24.0, 0.0, 28.0, mark_color, 3.2, 0.16),
				_impact_mark(-8.0, -18.0, -8.0, 20.0, light_color, 2.0, 0.13),
			]
		"zone":
			return [
				_impact_mark(-22.0, -2.0, 22.0, 3.0, mark_color, 3.4, 0.17),
				_impact_mark(-2.0, -22.0, 3.0, 22.0, light_color, 2.6, 0.15),
			]
		"burst":
			return [
				_impact_mark(-15.0, -17.0, 15.0, 18.0, mark_color, 3.0, 0.14),
				_impact_mark(15.0, -17.0, -15.0, 18.0, light_color, 2.3, 0.13),
			]
		"shield":
			return [
				_impact_mark(-20.0, -7.0, 20.0, 8.0, mark_color, 4.0, 0.18),
				_impact_mark(-9.0, 12.0, 9.0, -12.0, light_color, 2.7, 0.15),
			]
		"support":
			return [
				_impact_mark(-18.0, -10.0, 18.0, 11.0, mark_color, 2.7, 0.15),
				_impact_mark(-18.0, 10.0, 18.0, -9.0, light_color, 2.0, 0.13),
			]
		"ritual":
			return [
				_impact_mark(-20.0, -14.0, 20.0, 15.0, mark_color, 3.3, 0.17),
				_impact_mark(20.0, -14.0, -20.0, 15.0, light_color, 2.5, 0.15),
				_impact_mark(-4.0, -22.0, 4.0, 22.0, light_color, 2.1, 0.14),
			]
	return []


static func _impact_mark(from_side: float, from_forward: float, to_side: float, to_forward: float, color: Color, width: float, duration: float) -> Dictionary:
	return {
		"from_side": from_side,
		"from_forward": from_forward,
		"to_side": to_side,
		"to_forward": to_forward,
		"color": color,
		"width": width,
		"duration": duration,
	}


static func _merged_impact_marks(base_marks: Array, extra_marks: Array) -> Array:
	var marks := []
	for mark in base_marks:
		marks.append(mark)
	for mark in extra_marks:
		marks.append(mark)
	return marks


static func impact_snap_profile(combo_step: int, max_combo: int, is_critical: bool, color: Color, impact_profile: Dictionary = {}) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var power := clampf(float(combo_step), 1.0, float(max_combo))
	var snap_alpha_bonus := float(impact_profile.get("snap_alpha_bonus", 0.0))
	var snap_width_bonus := float(impact_profile.get("snap_width_bonus", 0.0))
	var snap_reach_bonus := float(impact_profile.get("snap_reach_bonus", 0.0))
	var snap_alpha := clampf(color.a * (0.66 if is_critical or finisher else 0.58) + snap_alpha_bonus, 0.24, 0.72)
	return {
		"power": power,
		"primary_alpha": snap_alpha,
		"primary_side": 9.0 + power * 2.0 + (2.0 if is_critical else 0.0) + snap_reach_bonus,
		"primary_start_back": 4.0 + power,
		"primary_end_forward": 5.0 + power * 2.0 + (2.0 if finisher else 0.0) + snap_reach_bonus * 0.65,
		"primary_width": 2.8 + power * 0.85 + (0.8 if is_critical else 0.0) + snap_width_bonus,
		"primary_duration": 0.090 + (0.018 if finisher else 0.0),
		"secondary": combo_step >= 2 or is_critical,
		"secondary_alpha": snap_alpha * (0.70 if is_critical else 0.62),
		"secondary_side_start": 7.0 + power + snap_reach_bonus * 0.45,
		"secondary_side_end": 8.0 + power * 1.5 + snap_reach_bonus * 0.45,
		"secondary_forward_start": 3.0,
		"secondary_forward_end": 4.0 + power + (2.0 if finisher else 0.0) + snap_reach_bonus * 0.45,
		"secondary_width": 2.2 + power * 0.55 + (0.5 if is_critical else 0.0) + snap_width_bonus * 0.72,
		"secondary_duration": 0.080 + ratio * 0.012,
		"flash_size": 17.0 + power * 4.0 + (5.0 if is_critical else 0.0) + (3.0 if finisher else 0.0) + snap_reach_bonus * 0.80,
		"flash_alpha": 0.10 + power * 0.035 + (0.025 if is_critical else 0.0) + snap_alpha_bonus * 0.65,
		"flash_rotation": PI * (0.25 + ratio * 0.035),
		"flash_scale": Vector2.ONE * (1.35 + ratio * 0.10 + (0.10 if is_critical else 0.0)),
		"flash_duration": 0.095 + (0.015 if finisher else 0.0),
	}


static func attack_step_visual_profile(combo_step: int, max_combo: int) -> Dictionary:
	var step_color := combo_afterimage_color(combo_step, max_combo)
	return {
		"color": step_color,
		"burst_alpha": 0.18,
		"primary_line_alpha": 0.22,
		"secondary_line_alpha": 0.18,
		"secondary": combo_step >= 2,
		"finisher": is_combo_finisher(combo_step, max_combo),
		"finisher_cross_color": Color(1.0, 0.78, 0.24, 0.22),
	}


static func sunder_animation_profile(combo_step: int, empowered: bool) -> Dictionary:
	var power := clampf(float(combo_step), 1.0, 3.0)
	return {
		"afterimage_alpha": 0.32 if empowered else 0.24,
		"lunge_distance": 12.0 + power * 1.8 + (3.0 if empowered else 0.0),
		"windup_rotation": -0.22,
		"strike_rotation": 0.34 + power * 0.04,
		"windup_scale": Vector2(0.86, 1.18),
		"strike_scale": Vector2(1.22 + power * 0.035, 0.82),
		"windup_time": 0.040,
		"strike_time": 0.060,
		"recover_time": 0.095,
	}


static func mobility_attack_animation_profile(action: String, combo_step: int, max_combo: int, empowered: bool) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	match action:
		ACTION_BACKSTEP:
			return {
				"afterimage_alpha": 0.30 if empowered else 0.18 + ratio * 0.04,
				"anticipation_reach": 1,
				"windup_offset": 5.0 + ratio * 1.2,
				"windup_rotation": -0.16 - ratio * 0.04,
				"strike_rotation": 0.25 + ratio * 0.06,
				"windup_scale": Vector2(1.08 + ratio * 0.04, 0.91 - ratio * 0.02),
				"strike_scale": Vector2(0.94 - ratio * 0.02, 1.09 + ratio * 0.04),
				"windup_time": 0.038,
				"strike_time": 0.058 + ratio * 0.006,
				"recover_time": 0.070,
				"slash_alpha": 0.84,
			}
		ACTION_VAULT:
			return {
				"start_afterimage_alpha": 0.26 if empowered else 0.18 + ratio * 0.04,
				"landing_afterimage_alpha": 0.20 if empowered else 0.13,
				"hop_height": 8.0 + ratio * 2.0 + (2.0 if empowered else 0.0),
				"hop_rotation": -0.09 - ratio * 0.03,
				"strike_rotation": 0.22 + ratio * 0.05,
				"hop_scale": Vector2(0.90 - ratio * 0.02, 1.12 + ratio * 0.03),
				"land_scale": Vector2(1.10 + ratio * 0.03, 0.92 - ratio * 0.02),
				"strike_scale": Vector2(1.14 + ratio * 0.05, 0.89 - ratio * 0.02),
				"hop_time": 0.044,
				"land_time": 0.058 + ratio * 0.005,
				"strike_time": 0.048 + ratio * 0.006,
				"recover_time": 0.078,
				"strike_offset": 6.0 + ratio * 1.4,
				"slash_alpha": 0.86,
			}
	return {}


static func special_attack_animation_profile(action: String, combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	match action:
		ACTION_THRUST:
			return {
				"afterimage_color": Color(0.68, 1.0, 0.90, 0.24),
				"anticipation_color": Color(0.68, 1.0, 0.90, 0.78),
				"pose_color": Color(0.68, 1.0, 0.90, 0.56),
				"slash_color": Color(0.68, 1.0, 0.90, 0.86),
				"anticipation_reach": 2,
				"lunge_distance": 10.0 + ratio * 2.0,
				"windup_rotation": 0.08,
				"windup_scale": Vector2(0.88, 1.12),
				"strike_scale": Vector2(1.16 + ratio * 0.04, 0.86 - ratio * 0.02),
				"windup_time": 0.028,
				"strike_time": 0.052 + ratio * 0.006,
				"recover_time": 0.085,
			}
		ACTION_WHIRL:
			return {
				"ring_alpha": 0.40 + ratio * 0.08,
				"slash_alpha": 0.74 + ratio * 0.06,
				"spin_turns": 1.0 + (0.18 if is_combo_finisher(combo_step, max_combo) else 0.0),
				"scale_multiplier": 1.08 + float(combo_step) * 0.015,
				"spin_time": 0.155 + ratio * 0.012,
				"scale_time": 0.080,
				"recover_rotation_time": 0.044,
				"recover_scale_time": 0.080,
			}
		ACTION_CRESCENT:
			return {
				"afterimage_color": Color(1.0, 0.82, 0.30, 0.22 + ratio * 0.06),
				"anticipation_color": Color(1.0, 0.82, 0.30, 0.78),
				"slash_color": Color(1.0, 0.82, 0.30, 0.86),
				"anticipation_reach": 1,
				"lunge_distance": 5.0 + ratio * 1.8,
				"windup_rotation": -0.22 - ratio * 0.03,
				"strike_rotation": 0.36 + float(combo_step) * 0.05,
				"windup_scale": Vector2(1.10 + ratio * 0.03, 0.92 - ratio * 0.02),
				"strike_scale": Vector2(0.92 - ratio * 0.02, 1.12 + ratio * 0.04),
				"windup_time": 0.045,
				"strike_time": 0.075 + ratio * 0.008,
				"recover_time": 0.090,
			}
	return {}


static func whirl_attack_visual_profile(combo_step: int, max_combo: int, arc_ready: bool, committed: bool, target_count: int = 0) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	var pressure_bonus := mini(maxi(target_count - 1, 0), 3)
	var primary := Color(0.62, 0.96, 0.86, 0.62)
	var echo := Color(1.0, 0.78, 0.28, 0.42)
	if finisher:
		primary = Color(1.0, 0.76, 0.24, 0.78)
		echo = Color(1.0, 0.92, 0.48, 0.46)
	if arc_ready:
		primary = Color(1.0, 0.94, 0.52, 0.88)
		echo = Color(0.82, 0.70, 1.0, 0.50)
	if not committed:
		primary = Color(0.70, 0.78, 0.70, 0.28)
		echo = Color(0.82, 0.86, 0.76, 0.18)
	return {
		"ring_color": Color(primary.r, primary.g, primary.b, 0.36 + ratio * 0.08 + float(pressure_bonus) * 0.025) if committed else Color(primary.r, primary.g, primary.b, 0.20),
		"slash_color": primary,
		"echo_color": echo,
		"cross_color": Color(echo.r, echo.g, echo.b, 0.34 if arc_ready else (0.24 if finisher else 0.0)),
		"cell_burst_alpha": (0.32 + float(pressure_bonus) * 0.025) if committed else 0.16,
		"diagonal_alpha": 0.34 + ratio * 0.04 if committed else 0.16,
		"afterimage_color": Color(primary.r, primary.g, primary.b, 0.24 + ratio * 0.04) if committed else Color(primary.r, primary.g, primary.b, 0.12),
		"ring_segments": 8 + (2 if finisher else 0) + (2 if arc_ready else 0) + mini(target_count, 2),
		"ring_radius_bonus": float(pressure_bonus) * 1.5 + (2.0 if arc_ready else 0.0),
		"ring_width": 3.0 + ratio * 1.2 + float(pressure_bonus) * 0.22,
		"ring_duration": 0.16 + ratio * 0.025,
		"threat_width": 4.0 + ratio * 1.2 + float(pressure_bonus) * 0.35,
		"pose_empowered": committed and (finisher or arc_ready or target_count >= 3),
	}


static func focus_thrust_animation_profile(combo_step: int, max_combo: int, sightline_profile: Dictionary, arc_ready: bool, visual_range: int, base_range: int) -> Dictionary:
	var profile := special_attack_animation_profile(ACTION_THRUST, combo_step, max_combo)
	var sightline_active := bool(sightline_profile.get("active", false))
	var range_bonus := maxi(visual_range - base_range, 0)
	var pressure_color: Color = sightline_profile.get("color", Color(0.68, 1.0, 0.90, 0.94))
	if arc_ready:
		pressure_color = Color(1.0, 0.94, 0.52, 0.96)
	if sightline_active or arc_ready:
		profile["afterimage_color"] = Color(pressure_color.r, pressure_color.g, pressure_color.b, 0.30 if arc_ready else 0.26)
		profile["anticipation_color"] = Color(pressure_color.r, pressure_color.g, pressure_color.b, 0.84)
		profile["pose_color"] = Color(pressure_color.r, pressure_color.g, pressure_color.b, 0.64)
		profile["slash_color"] = Color(pressure_color.r, pressure_color.g, pressure_color.b, 0.92)
		profile["windup_rotation"] = 0.11
		profile["windup_time"] = 0.034
		profile["strike_time"] = 0.046
		profile["recover_time"] = 0.078
		profile["strike_scale"] = Vector2(1.22, 0.80)
	profile["anticipation_reach"] = maxi(int(profile.get("anticipation_reach", base_range)), visual_range)
	profile["lunge_distance"] = float(profile.get("lunge_distance", 10.0)) + float(range_bonus) * 1.8 + (2.0 if sightline_active else 0.0) + (1.4 if arc_ready else 0.0)
	profile["pose_empowered"] = sightline_active or arc_ready
	return profile


static func crescent_slash_visual_profile(combo_step: int, max_combo: int, arc_ready: bool, committed: bool, flow_profile: Dictionary = {}) -> Dictionary:
	var color := Color(1.0, 0.82, 0.28, 0.74) if combo_step >= max_combo else Color(0.70, 1.0, 0.88, 0.64)
	var flow_active := bool(flow_profile.get("active", false))
	var read_pressure := int(flow_profile.get("duel_count", 0)) + int(flow_profile.get("line_count", 0)) + int(flow_profile.get("shadow_count", 0))
	var read_bonus := minf(float(read_pressure) * 0.04, 0.16)
	if flow_active:
		color = flow_profile.get("color", Color(1.0, 0.86, 0.34, 0.78))
	if arc_ready:
		color = Color(1.0, 0.94, 0.52, 0.88)
	if not committed:
		color = Color(0.70, 0.78, 0.70, 0.26)
	return {
		"color": color,
		"cell_burst_alpha": ((0.32 if flow_active else 0.24) + read_bonus) if committed else 0.10,
		"secondary_alpha_multiplier": (0.78 if flow_active else 0.70) + read_bonus * 0.45,
		"threat_alpha_multiplier": (0.42 if flow_active else 0.32) + read_bonus * 0.55,
		"threat_width": (6.5 if flow_active else 5.0) + float(read_pressure) * 0.35,
		"arc_alpha": (0.52 if flow_active else 0.42) + read_bonus * 0.6,
		"afterimage_alpha": (0.30 if flow_active else 0.22) + read_bonus * 0.5,
		"cross_color": Color(1.0, 0.92, 0.48, 0.34),
		"extra_reach": int(flow_profile.get("extra_reach", 0)) if committed or flow_active else 0,
		"wide_arc": bool(flow_profile.get("wide_arc", false)) and (committed or flow_active),
		"flow_cross": flow_active and committed,
	}


static func crescent_animation_profile(combo_step: int, max_combo: int, flow_profile: Dictionary = {}, arc_ready: bool = false, committed: bool = true) -> Dictionary:
	var profile := special_attack_animation_profile(ACTION_CRESCENT, combo_step, max_combo)
	var flow_active := bool(flow_profile.get("active", false)) and committed
	var wide_arc := bool(flow_profile.get("wide_arc", false))
	var extra_reach := int(flow_profile.get("extra_reach", 0))
	if flow_active:
		var read_pressure := int(flow_profile.get("duel_count", 0)) + int(flow_profile.get("line_count", 0)) + int(flow_profile.get("shadow_count", 0))
		profile["lunge_distance"] = float(profile.get("lunge_distance", 5.0)) + 2.5 + float(extra_reach) * 1.5 + float(mini(read_pressure, 3)) * 0.5
		profile["windup_rotation"] = float(profile.get("windup_rotation", -0.22)) * 1.16
		profile["strike_rotation"] = float(profile.get("strike_rotation", 0.46)) * (1.12 if wide_arc else 1.06)
		profile["windup_scale"] = Vector2(1.14, 0.88)
		profile["strike_scale"] = Vector2(0.88, 1.18) if wide_arc else Vector2(0.92, 1.14)
		profile["windup_time"] = maxf(0.032, float(profile.get("windup_time", 0.045)) - 0.006)
		profile["strike_time"] = float(profile.get("strike_time", 0.075)) + (0.012 if wide_arc else 0.006)
		profile["afterimage_color"] = flow_profile.get("color", Color(1.0, 0.86, 0.34, 0.30))
		profile["anticipation_color"] = flow_profile.get("color", Color(1.0, 0.86, 0.34, 0.78))
		profile["slash_color"] = flow_profile.get("color", Color(1.0, 0.86, 0.34, 0.86))
		profile["anticipation_reach"] = maxi(int(profile.get("anticipation_reach", 1)), 2 + extra_reach)
		profile["pose_empowered"] = true
		profile["flow_active"] = true
	if arc_ready:
		profile["lunge_distance"] = float(profile.get("lunge_distance", 5.0)) + 1.5
		profile["slash_color"] = Color(1.0, 0.94, 0.52, 0.92)
		profile["anticipation_color"] = Color(1.0, 0.94, 0.52, 0.80)
		profile["pose_empowered"] = true
	return profile


static func crescent_arc_motion_profile(combo_step: int, max_combo: int) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var finisher := is_combo_finisher(combo_step, max_combo)
	return {
		"reach": 30.0 + float(combo_step) * 2.0 + (2.0 if finisher else 0.0),
		"width": 4.0 + float(combo_step) * 0.6 + ratio * 0.4,
		"primary_duration": 0.18,
		"secondary_alpha_multiplier": 0.62,
		"secondary_width_multiplier": 0.72,
		"secondary_duration": 0.16,
		"finisher_alpha": 0.44,
		"finisher_width_multiplier": 0.82,
		"foot_dust_alpha": 0.22 + ratio * 0.03,
	}


static func riposte_animation_profile(combo_step: int, max_combo: int, empowered: bool) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	var slash_color := Color(0.62, 1.0, 0.94, 0.86) if empowered else combo_slash_color(combo_step, false, max_combo)
	var ghost_color := Color(0.62, 1.0, 0.94, 0.28) if empowered else combo_afterimage_color(combo_step, max_combo)
	return {
		"lunge_distance": 11.0 + ratio * 1.0 if empowered else 8.0 + ratio * 0.8,
		"ghost_color": ghost_color,
		"target_ghost_color": Color(0.62, 1.0, 0.94, 0.12 + (0.04 if empowered else 0.0)),
		"anticipation_color": Color(0.62, 1.0, 0.94, 0.80) if empowered else slash_color,
		"slash_color": slash_color,
		"windup_rotation": -0.18 - ratio * 0.02,
		"strike_rotation": 0.30 + ratio * 0.05 + (0.04 if empowered else 0.0),
		"windup_scale": Vector2(0.92 - ratio * 0.02, 1.10 + ratio * 0.03),
		"strike_scale": Vector2(1.16 + ratio * 0.05, 0.88 - ratio * 0.02),
		"windup_time": 0.030,
		"strike_time": 0.050 + ratio * 0.006,
		"recover_time": 0.078,
	}


static func riposte_path_visual_profile(color: Color, empowered: bool) -> Dictionary:
	return {
		"from_burst_color": Color(color.r, color.g, color.b, 0.24 if empowered else 0.16),
		"target_burst_color": Color(color.r, color.g, color.b, 0.44 if empowered else 0.30),
		"line_color": Color(color.r, color.g, color.b, 0.42 if empowered else 0.28),
		"line_width": 6.0 if empowered else 4.0,
		"primary_slash_width": 5.0 if empowered else 4.0,
		"primary_slash_duration": 0.18,
		"counter_slash_color": Color(1.0, 0.88, 0.34, 0.42),
		"counter_slash_width": 3.5,
		"counter_slash_duration": 0.16,
		"cross_color": Color(color.r, color.g, color.b, 0.28),
		"foot_dust_color": Color(color.r, color.g, color.b, 0.20),
	}


static func riposte_counter_profile(target_role: String, target_type: String, had_intent: bool, guarded: bool, distance: int, combo_step: int, max_combo: int) -> Dictionary:
	var mist_pressure := target_type == "mist_dancer"
	var combo_wraith_pressure := target_type == "combo_wraith"
	var shadow_pressure := target_type == "shadow_fencer" or target_type == "vault_skulker" or combo_wraith_pressure or mist_pressure or target_role == "stalker"
	var lane_pressure := target_role == "lancer" or target_role == "breaker" or target_type == "pike_captain" or target_type == "gate_lancer" or target_type == "line_watcher" or target_type == "rail_duelist"
	var sight_pressure := target_role == "marksman" or target_type == "deadeye" or target_type == "line_watcher"
	var heavy_pressure := target_role == "boss" or target_role == "heavy" or target_role == "armored" or target_type == "ash_bulwark" or target_type == "cinder_bastion"
	var counter_window := had_intent or guarded
	var riposte_read := counter_window or shadow_pressure or lane_pressure or sight_pressure or heavy_pressure
	if not riposte_read:
		return {"active": false}

	var finisher := is_combo_finisher(combo_step, max_combo)
	var pressure_count := (1 if counter_window else 0) + (1 if shadow_pressure else 0) + (1 if lane_pressure else 0) + (1 if sight_pressure else 0) + (1 if heavy_pressure else 0) + (1 if distance >= 2 else 0)
	var label := "Counter read"
	var color := Color(0.62, 1.0, 0.94, 0.94)
	if mist_pressure:
		label = "Mist riposte"
		color = Color(0.72, 1.0, 0.96, 0.96)
	elif target_type == "vault_skulker":
		label = "Skulker riposte"
		color = Color(0.84, 0.72, 1.0, 0.96)
	elif target_type == "shadow_fencer" or target_role == "stalker":
		label = "Shadow riposte"
		color = Color(0.78, 0.88, 1.0, 0.96)
	elif combo_wraith_pressure:
		label = "Combo riposte"
		color = Color(1.0, 0.84, 0.32, 0.96)
	elif target_type == "gate_lancer":
		label = "Gate riposte"
		color = Color(1.0, 0.86, 0.34, 0.96)
	elif target_type == "rail_duelist":
		label = "Rail riposte"
		color = Color(0.58, 0.96, 1.0, 0.96)
	elif target_type == "line_watcher":
		label = "Watcher riposte"
		color = Color(1.0, 0.88, 0.40, 0.96)
	elif target_type == "deadeye" or target_role == "marksman":
		label = "Sight riposte"
		color = Color(0.70, 0.92, 1.0, 0.96)
	elif heavy_pressure:
		label = "Heavy riposte"
		color = Color(1.0, 0.76, 0.24, 0.96)
	elif lane_pressure:
		label = "Line riposte"
		color = Color(1.0, 0.86, 0.36, 0.94)
	elif had_intent:
		label = "Intent riposte"

	return {
		"active": true,
		"counter_window": counter_window,
		"mist_pressure": mist_pressure,
		"shadow_pressure": shadow_pressure,
		"lane_pressure": lane_pressure,
		"sight_pressure": sight_pressure,
		"heavy_pressure": heavy_pressure,
		"damage_bonus": (1 if counter_window or shadow_pressure or lane_pressure or sight_pressure else 0) + (1 if finisher and pressure_count >= 2 else 0) + (1 if (mist_pressure or combo_wraith_pressure) and had_intent else 0),
		"ignored_armor": 2 if guarded and (heavy_pressure or lane_pressure) else (1 if guarded or lane_pressure or sight_pressure else 0),
		"cooldown_scale": 0.52 if counter_window and combo_wraith_pressure else (0.54 if counter_window and (mist_pressure or shadow_pressure) else (0.60 if counter_window or pressure_count >= 2 else 0.74)),
		"guard_refund": 0.34 if guarded or counter_window else 0.16,
		"feint_refund": 0.24 if mist_pressure or shadow_pressure else 0.08,
		"backstep_refund": 0.20 if mist_pressure or shadow_pressure else 0.0,
		"vault_refund": 0.18 if lane_pressure or sight_pressure else 0.0,
		"momentum_bonus": 1 if counter_window or mist_pressure or shadow_pressure else 0,
		"edge": 1 if finisher and (counter_window or heavy_pressure or combo_wraith_pressure or mist_pressure) else 0,
		"stagger_time": 0.72 if mist_pressure else (0.64 if shadow_pressure or heavy_pressure else 0.52),
		"label": label,
		"color": color,
		"text_color": Color(color.r, color.g, color.b, 1.0),
		"line_width": 7.5 if pressure_count >= 2 else 6.0,
		"burst_alpha": 0.48 if pressure_count >= 2 else 0.34,
		"cross_alpha": 0.36 if counter_window or combo_wraith_pressure or mist_pressure else 0.24,
		"echo_alpha": 0.22 if shadow_pressure or sight_pressure else 0.12,
	}


static func feint_profile(target_role: String, target_type: String, had_intent: bool, sidestep: bool, combo_step: int, max_combo: int) -> Dictionary:
	var combo_wraith_pressure := target_type == "combo_wraith"
	var dancer_pressure := target_type == "blade_dancer" or target_type == "echo_duelist" or combo_wraith_pressure or target_type == "shadow_fencer" or target_type == "vault_skulker" or target_type == "mist_dancer" or target_role == "duelist" or target_role == "sweeper"
	var guard_pressure := target_role == "breaker" or target_role == "lancer" or target_type == "prism_jailer"
	var support_pressure := target_type == "glass_mender" or target_role == "mender" or target_role == "support"
	var ratio := combo_ratio(combo_step, max_combo)
	var feint_label := "Glass feint" if target_type == "glass_mender" else ("Jailer feint" if target_type == "prism_jailer" else ("Mist cut" if target_type == "mist_dancer" else ("Vault cut" if target_type == "vault_skulker" else ("Combo cut" if combo_wraith_pressure else ("Shadow cut" if target_type == "shadow_fencer" else ("Echo cut" if target_type == "echo_duelist" else ("Dance cut" if target_type == "blade_dancer" else ("Mend feint" if support_pressure else ("Feint break" if had_intent else "Feint")))))))))
	var feint_color := Color(0.74, 1.0, 0.96, 0.92) if target_type == "glass_mender" else (Color(1.0, 0.82, 0.30, 0.94) if combo_wraith_pressure else (Color(0.62, 1.0, 0.92, 0.90) if sidestep else Color(0.88, 0.96, 0.82, 0.78)))
	return {
		"damage_bonus": (1 if dancer_pressure or support_pressure or had_intent else 0) + (1 if (target_type == "echo_duelist" or combo_wraith_pressure or target_type == "shadow_fencer" or target_type == "vault_skulker" or target_type == "mist_dancer" or target_type == "glass_mender") and sidestep else 0) + (1 if guard_pressure and sidestep else 0),
		"interrupt_bonus": dancer_pressure or guard_pressure or support_pressure or had_intent,
		"momentum_gain": 2 if sidestep and (dancer_pressure or support_pressure) else 1,
		"guard_refund": 0.36 if sidestep else 0.18,
		"cooldown_scale": 0.62 if combo_wraith_pressure and (had_intent or sidestep) else (0.66 if target_type == "glass_mender" and (had_intent or sidestep) else (0.72 if had_intent or dancer_pressure or support_pressure else 1.0)),
		"color": feint_color,
		"label": feint_label,
		"afterimage_alpha": 0.28 + ratio * 0.05 if sidestep else 0.18,
		"cross_alpha": 0.34 if dancer_pressure or support_pressure or had_intent else 0.22,
	}


static func feint_animation_profile(combo_step: int, max_combo: int, sidestep: bool) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	return {
		"hop_height": 9.0 + ratio * 2.0 + (3.0 if sidestep else 0.0),
		"lunge_distance": 10.0 + ratio * 2.0 + (2.0 if sidestep else 0.0),
		"windup_rotation": -0.12 - ratio * 0.03,
		"strike_rotation": 0.34 + ratio * 0.08,
		"windup_scale": Vector2(0.88 - ratio * 0.02, 1.16 + ratio * 0.04),
		"strike_scale": Vector2(1.18 + ratio * 0.06, 0.86 - ratio * 0.02),
		"land_scale": Vector2(1.08 + ratio * 0.03, 0.92 - ratio * 0.02),
		"windup_time": 0.038,
		"cross_time": 0.052 + ratio * 0.006,
		"strike_time": 0.056 + ratio * 0.006,
		"recover_time": 0.082,
		"slash_alpha": 0.88,
	}


static func feint_path_visual_profile(color: Color, sidestep: bool, cross_alpha: float) -> Dictionary:
	return {
		"start_burst_color": Color(color.r, color.g, color.b, 0.22 if sidestep else 0.15),
		"target_burst_color": Color(color.r, color.g, color.b, 0.40 if sidestep else 0.26),
		"sidestep_burst_color": Color(color.r, color.g, color.b, 0.34 if sidestep else 0.12),
		"probe_color": Color(0.78, 0.84, 0.72, 0.22),
		"entry_line_color": Color(color.r, color.g, color.b, 0.32 if sidestep else 0.22),
		"cut_line_color": Color(color.r, color.g, color.b, 0.48 if sidestep else 0.30),
		"cross_color": Color(color.r, color.g, color.b, cross_alpha),
		"entry_width": 4.5 if sidestep else 3.5,
		"cut_width": 6.4 if sidestep else 4.6,
		"slash_width": 5.2 if sidestep else 4.0,
		"secondary_slash_width": 3.4 if sidestep else 2.6,
		"foot_dust_color": Color(color.r, color.g, color.b, 0.24 if sidestep else 0.16),
	}


static func rune_cleave_profile(target_role: String, target_type: String, had_intent: bool, rune_pressure: bool, combo_step: int, max_combo: int) -> Dictionary:
	var siphon_pressure := target_role == "siphoner" or target_type == "siphoner"
	var hex_pressure := target_role == "hexbinder" or target_type == "hexbinder"
	var oath_pressure := target_role == "oracle" or target_type == "oracle"
	var archon_pressure := target_type == "oath_archon"
	var ritual_pressure := siphon_pressure or hex_pressure or oath_pressure
	var command_pressure := _is_command_pressure_target(target_role, target_type)
	var support_pressure := target_type == "glass_mender" or target_role == "mender" or target_role == "support"
	var prism_bind_pressure := target_type == "prism_jailer"
	var harvest_pressure := target_type == "rift_harvester"
	var rift_pressure := harvest_pressure or target_role == "sapper"
	var control_pressure := rune_pressure or had_intent or target_role == "runesmith" or target_role == "warder" or target_role == "timekeeper" or target_role == "binder" or ritual_pressure or command_pressure or support_pressure or prism_bind_pressure or rift_pressure
	var ratio := combo_ratio(combo_step, max_combo)
	var label := "Rune break" if rune_pressure else ("Intent cut" if had_intent else "Rune cleave")
	var color := Color(0.82, 1.0, 0.46, 0.92) if control_pressure else Color(0.68, 1.0, 0.86, 0.78)
	if harvest_pressure:
		label = "Harvest cleave"
		color = Color(1.0, 0.68, 0.24, 0.96)
	elif rift_pressure:
		label = "Rift cleave"
		color = Color(1.0, 0.58, 0.20, 0.94)
	elif siphon_pressure:
		label = "Siphon sever"
		color = Color(0.88, 1.0, 0.46, 0.94)
	elif hex_pressure:
		label = "Hex split"
		color = Color(1.0, 0.54, 0.92, 0.94)
	elif oath_pressure:
		label = "Oath cleave"
		color = Color(0.92, 0.78, 1.0, 0.94)
	elif target_type == "war_drummer":
		label = "Drum cleave"
		color = Color(1.0, 0.62, 0.22, 0.94)
	elif target_type == "glass_mender":
		label = "Glass cleave"
		color = Color(0.74, 1.0, 0.96, 0.96)
	elif target_type == "prism_jailer":
		label = "Jailer cleave"
		color = Color(0.72, 1.0, 0.96, 0.96)
	elif support_pressure:
		label = "Mend cleave"
		color = Color(0.64, 1.0, 0.76, 0.92)
	elif command_pressure:
		label = "Command cleave"
		color = Color(1.0, 0.78, 0.30, 0.92)
	if archon_pressure:
		label = "Archon cleave"
		color = Color(1.0, 0.86, 0.46, 0.96)
	var damage_bonus := 0
	if control_pressure:
		damage_bonus += 1
	if target_type == "clockwarden" or target_type == "glass_mender" or target_type == "prism_jailer" or harvest_pressure:
		damage_bonus += 1
	if ritual_pressure and had_intent:
		damage_bonus += 1
	if archon_pressure and had_intent:
		damage_bonus += 1
	if command_pressure and had_intent:
		damage_bonus += 1
	if support_pressure and had_intent:
		damage_bonus += 1
	if rift_pressure and (had_intent or rune_pressure):
		damage_bonus += 1
	var purify_radius := 1
	if is_combo_finisher(combo_step, max_combo) or ritual_pressure or command_pressure or target_type == "glass_mender" or prism_bind_pressure or rift_pressure:
		purify_radius += 1
	var cooldown_scale := 1.0
	if harvest_pressure and (had_intent or rune_pressure):
		cooldown_scale = 0.58
	elif rift_pressure:
		cooldown_scale = 0.64
	elif support_pressure and (had_intent or target_type == "glass_mender"):
		cooldown_scale = 0.60
	elif prism_bind_pressure and had_intent:
		cooldown_scale = 0.62
	elif (ritual_pressure or command_pressure) and (had_intent or rune_pressure):
		cooldown_scale = 0.62
	elif ritual_pressure or command_pressure:
		cooldown_scale = 0.68
	elif rune_pressure or had_intent:
		cooldown_scale = 0.70
	var feedback_motif := "rune"
	if harvest_pressure:
		feedback_motif = "harvest"
	elif rift_pressure:
		feedback_motif = "rift"
	elif ritual_pressure:
		feedback_motif = "ritual"
	elif support_pressure:
		feedback_motif = "support"
	elif command_pressure:
		feedback_motif = "command"
	var feedback_intensity := 1.0 + ratio * 0.20
	if control_pressure:
		feedback_intensity += 0.12
	if rift_pressure:
		feedback_intensity += 0.16
	if harvest_pressure:
		feedback_intensity += 0.12
	var spark_count := 3 + int(round(ratio * 2.0))
	if rift_pressure or ritual_pressure or support_pressure:
		spark_count += 1
	if harvest_pressure:
		spark_count += 1
	return {
		"ritual_pressure": ritual_pressure,
		"siphon_pressure": siphon_pressure,
		"hex_pressure": hex_pressure,
		"oath_pressure": oath_pressure,
		"archon_pressure": archon_pressure,
		"command_pressure": command_pressure,
		"support_pressure": support_pressure,
		"prism_bind_pressure": prism_bind_pressure,
		"rift_pressure": rift_pressure,
		"harvest_pressure": harvest_pressure,
		"damage_bonus": damage_bonus,
		"purify_radius": purify_radius,
		"guard_refund": 0.24 + ratio * 0.10 if control_pressure else 0.12,
		"cooldown_scale": cooldown_scale,
		"momentum_gain": 2 if rune_pressure or ritual_pressure or command_pressure or support_pressure or prism_bind_pressure or rift_pressure else 1,
		"color": color,
		"label": label,
		"afterimage_alpha": 0.22 + ratio * 0.06,
		"feedback_motif": feedback_motif,
		"feedback_intensity": feedback_intensity,
		"feedback_slash_alpha": 0.24 + ratio * 0.08,
		"feedback_cross_alpha": 0.22 + ratio * 0.06 + (0.08 if rift_pressure else 0.0),
		"spark_count": spark_count,
	}


static func rune_cleave_reward_profile(hits: int, rune_breaks: int, interrupts: int, ritual_hits: int, kills: int, support_hits: int = 0, rift_hits: int = 0) -> Dictionary:
	if hits <= 0:
		return {}
	var pressure_hits := rune_breaks + interrupts + ritual_hits + support_hits + rift_hits
	var reward_label := "Intent cleaved"
	var reward_color := Color(0.82, 1.0, 0.46, 1.0)
	if rift_hits > 0:
		reward_label = "Rift cleaved"
		reward_color = Color(1.0, 0.68, 0.24, 1.0)
	elif support_hits > 0:
		reward_label = "Support cleaved"
		reward_color = Color(0.74, 1.0, 0.96, 1.0)
	elif ritual_hits > 0:
		reward_label = "Rite broken"
		reward_color = Color(0.92, 0.78, 1.0, 1.0)
	elif rune_breaks > 0:
		reward_label = "Glyph broken"
	return {
		"guard_refund": minf(0.54, 0.18 + float(pressure_hits) * 0.06),
		"rune_cleave_refund": minf(0.52, 0.12 + float(rune_breaks + ritual_hits + support_hits + rift_hits) * 0.06 + float(interrupts) * 0.04),
		"arc": 1 if ritual_hits > 0 or support_hits > 0 or rift_hits > 0 or rune_breaks >= 2 else 0,
		"edge": 1 if interrupts > 0 or ritual_hits >= 2 or support_hits >= 2 or rift_hits >= 2 else 0,
		"momentum": 1 if hits >= 2 or kills > 0 or rift_hits > 0 else 0,
		"score_bonus": ritual_hits * 14 + support_hits * 12 + rift_hits * 14 + rune_breaks * 10 + interrupts * 8 + kills * 8,
		"label": reward_label,
		"color": reward_color,
	}


static func rune_cleave_visual_profile(color: Color, combo_step: int, max_combo: int, empowered: bool) -> Dictionary:
	var ratio := combo_ratio(combo_step, max_combo)
	return {
		"primary_color": color,
		"secondary_color": Color(1.0, 0.92, 0.46, 0.38 if empowered else 0.24),
		"burst_color": Color(color.r, color.g, color.b, 0.34 if empowered else 0.24),
		"line_width": 7.0 + ratio * 2.0 if empowered else 5.0 + ratio,
		"slash_width": 5.4 + ratio,
		"cross_alpha": 0.34 if empowered else 0.24,
	}


static func bastion_break_profile(target_role: String, target_type: String, had_intent: bool, brace_windup: bool, ward_windup: bool, temporary_armor: int, base_armor: int, combo_step: int, max_combo: int, action: String) -> Dictionary:
	var cinder_pressure := target_type == "cinder_bastion"
	var ash_pressure := target_type == "ash_bulwark"
	var brace_pressure := target_role == "sentinel" or target_type == "thorn_sentinel" or target_type == "shield_captain" or ash_pressure or cinder_pressure or brace_windup
	var support_pressure := target_type == "glass_mender"
	var ward_pressure := target_role == "warder" or target_type == "gate_mason" or ward_windup or temporary_armor > 0 or support_pressure
	var command_pressure := _is_command_pressure_target(target_role, target_type)
	var time_pressure := target_role == "timekeeper" or target_type == "clockwarden"
	var armor_pressure := temporary_armor > 0 or base_armor > 0
	var active := brace_pressure or ward_pressure or command_pressure or time_pressure or (had_intent and armor_pressure)
	if not active:
		return {"active": false}

	var ratio := combo_ratio(combo_step, max_combo)
	var pressure_count := (1 if brace_pressure else 0) + (1 if ward_pressure else 0) + (1 if command_pressure else 0) + (1 if time_pressure else 0)
	var sunder_action := action == ACTION_SUNDER
	var finisher := is_combo_finisher(combo_step, max_combo)
	var label := "Bastion Break"
	var color := Color(1.0, 0.78, 0.28, 0.94)
	if target_type == "gate_mason":
		label = "Mason Split"
		color = Color(1.0, 0.86, 0.38, 0.96)
	elif target_type == "glass_mender":
		label = "Glass Split"
		color = Color(0.74, 1.0, 0.96, 0.96)
	elif target_type == "shield_captain":
		label = "Captain Split"
		color = Color(0.72, 1.0, 0.90, 0.94)
	elif target_type == "cinder_bastion":
		label = "Cinder Split"
		color = Color(1.0, 0.58, 0.18, 0.96)
	elif ash_pressure:
		label = "Ash Split"
		color = Color(1.0, 0.66, 0.22, 0.96)
	elif target_type == "thorn_sentinel" or brace_pressure:
		label = "Brace Split"
		color = Color(1.0, 0.64, 0.24, 0.94)
	elif ward_pressure:
		label = "Ward Break"
		color = Color(0.96, 0.92, 0.42, 0.94)
	elif target_type == "war_drummer":
		label = "Drum Break"
		color = Color(1.0, 0.62, 0.22, 0.94)
	elif command_pressure:
		label = "Banner Cut"
		color = Color(0.82, 1.0, 0.52, 0.92)
	elif time_pressure:
		label = "Clock Break"
		color = Color(0.70, 1.0, 0.90, 0.92)

	return {
		"active": true,
		"brace_pressure": brace_pressure,
		"ward_pressure": ward_pressure,
		"support_pressure": support_pressure,
		"command_pressure": command_pressure,
		"time_pressure": time_pressure,
		"armor_pressure": armor_pressure,
		"damage_bonus": (1 if armor_pressure or had_intent or support_pressure else 0) + (1 if pressure_count >= 2 or finisher else 0) + (1 if sunder_action and (brace_pressure or ward_pressure or command_pressure or support_pressure) else 0) + (1 if (cinder_pressure or ash_pressure) and sunder_action else 0),
		"ignored_armor": 2 if sunder_action or finisher else 1,
		"base_armor_crack": base_armor > temporary_armor and (sunder_action or brace_pressure or ward_pressure or finisher),
		"cooldown_scale": 0.58 if sunder_action and (brace_pressure or ward_pressure or command_pressure) else (0.64 if ward_pressure or brace_pressure or command_pressure else 0.74),
		"stagger_time": 1.02 if ash_pressure and sunder_action else (0.92 if pressure_count >= 2 or target_type == "gate_mason" else 0.66),
		"color": color,
		"label": label,
		"line_width": 8.0 + ratio * 2.0 + (1.5 if sunder_action else 0.0),
		"burst_alpha": 0.42 + ratio * 0.08,
	}


static func bastion_break_reward_profile(action: String, hits: int, stripped: int, brace_hits: int, ward_hits: int, command_hits: int, time_hits: int) -> Dictionary:
	if hits <= 0:
		return {"active": false}
	var shield_hits := brace_hits + ward_hits
	var control_hits := command_hits + time_hits
	var sunder_action := action == ACTION_SUNDER
	return {
		"active": true,
		"guard_refund": minf(0.58, 0.20 + float(stripped + shield_hits) * 0.07),
		"sunder_refund": minf(0.46, (0.12 if sunder_action else 0.22) + float(shield_hits) * 0.05),
		"rune_cleave_refund": minf(0.44, (0.20 if sunder_action else 0.12) + float(hits + control_hits) * 0.04),
		"edge": 1 if stripped > 0 or shield_hits > 0 else 0,
		"arc": 1 if control_hits > 0 else 0,
		"momentum": 1 if hits > 1 or stripped > 0 else 0,
		"label": "Bastion Split" if shield_hits > 0 else ("Command Broken" if control_hits > 0 else "Armor Split"),
		"color": Color(1.0, 0.84, 0.36, 1.0) if shield_hits > 0 else Color(0.74, 1.0, 0.82, 1.0),
	}


static func apply_armor(damage: int, armor: int, can_block: bool, ignored_armor: int = 0) -> Dictionary:
	if armor <= 0 or not can_block:
		return {"damage": damage, "blocked": false}
	var effective_armor := maxi(armor - ignored_armor, 0)
	var reduced_damage := maxi(1, damage - effective_armor)
	return {
		"damage": reduced_damage,
		"blocked": reduced_damage < damage,
	}
