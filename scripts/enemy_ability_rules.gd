extends RefCounted

const ROLE_HEXBINDER := "hexbinder"
const ROLE_SIPHONER := "siphoner"
const ROLE_SUMMONER := "summoner"
const ROLE_RUNESMITH := "runesmith"
const ROLE_SENTINEL := "sentinel"
const ROLE_ORACLE := "oracle"
const ROLE_TIMEKEEPER := "timekeeper"
const HEX_MIN_RANGE := 2
const INTENT_KEYS: Array[String] = [
	"cast_windup",
	"bombard_windup",
	"ignite_windup",
	"conduit_windup",
	"spore_windup",
	"sapper_windup",
	"mirror_windup",
	"shadow_windup",
	"aim_windup",
	"time_windup",
	"snare_windup",
	"bind_windup",
	"ward_windup",
	"rune_windup",
	"rally_windup",
	"mender_windup",
	"summon_windup",
	"siphon_windup",
	"hex_windup",
	"oracle_windup",
	"leap_windup",
	"sweep_windup",
	"duel_windup",
	"break_windup",
	"lance_windup",
	"brace_windup",
	"charge_windup",
	"boss_slam_windup",
]
const INTENT_TARGET_KEYS := {
	"cast_windup": ["cast_target_cell"],
	"bombard_windup": ["bombard_target_cell"],
	"ignite_windup": ["ignite_target_cell"],
	"conduit_windup": ["conduit_target_cell"],
	"spore_windup": ["spore_target_cell"],
	"sapper_windup": ["sapper_target_cell"],
	"mirror_windup": ["mirror_target_cell"],
	"shadow_windup": ["shadow_target_cell"],
	"aim_windup": ["aim_target_cell"],
	"time_windup": ["time_target_cell"],
	"snare_windup": ["snare_target_cell"],
	"bind_windup": ["bind_target_cell"],
	"ward_windup": ["ward_target_cell"],
	"rune_windup": ["rune_target_cell"],
	"rally_windup": ["rally_target_cell"],
	"mender_windup": ["mender_target_cell"],
	"summon_windup": ["summon_target_cell"],
	"siphon_windup": ["siphon_target_cell"],
	"hex_windup": ["hex_target_cell"],
	"oracle_windup": ["oracle_target_cell"],
	"leap_windup": ["leap_target_cell"],
	"duel_windup": ["duel_target_cell"],
	"break_windup": ["break_target_cell"],
	"lance_windup": ["lance_target_cell"],
	"brace_windup": ["brace_target_cell"],
	"charge_windup": ["charge_direction", "charge_target_cell"],
}
const ENEMY_TYPE_INTENT_AURA_PROFILES := {
	"blade_dancer": [
		{"position": Vector2(-20, -21), "size": Vector2(40, 3), "color": Color(1.0, 0.86, 0.30, 0.28), "rotation": -0.34},
		{"position": Vector2(-16, -15), "size": Vector2(32, 3), "color": Color(0.70, 1.0, 0.92, 0.22), "rotation": 0.30},
		{"position": Vector2(-8, -25), "size": Vector2(16, 2), "color": Color(1.0, 0.92, 0.46, 0.18), "rotation": 0.0},
	],
	"echo_duelist": [
		{"position": Vector2(-20, -22), "size": Vector2(40, 3), "color": Color(0.64, 1.0, 0.88, 0.28), "rotation": 0.28},
		{"position": Vector2(-18, -16), "size": Vector2(36, 3), "color": Color(0.92, 0.78, 1.0, 0.22), "rotation": -0.26},
		{"position": Vector2(-2, -27), "size": Vector2(4, 20), "color": Color(0.64, 1.0, 0.88, 0.16), "rotation": 0.0},
	],
	"shadow_fencer": [
		{"position": Vector2(-19, -20), "size": Vector2(38, 3), "color": Color(0.74, 0.54, 1.0, 0.30), "rotation": -0.28},
		{"position": Vector2(-12, -15), "size": Vector2(24, 3), "color": Color(1.0, 0.84, 0.34, 0.24), "rotation": 0.26},
	],
	"vault_skulker": [
		{"position": Vector2(-18, -21), "size": Vector2(30, 3), "color": Color(0.58, 1.0, 0.92, 0.28), "rotation": 0.34},
		{"position": Vector2(-6, -17), "size": Vector2(24, 3), "color": Color(0.82, 0.70, 1.0, 0.22), "rotation": -0.22},
	],
	"mist_dancer": [
		{"position": Vector2(-20, -20), "size": Vector2(40, 3), "color": Color(0.78, 0.72, 1.0, 0.24), "rotation": 0.10},
		{"position": Vector2(-16, -15), "size": Vector2(32, 2), "color": Color(0.62, 1.0, 0.90, 0.18), "rotation": -0.16},
		{"position": Vector2(-8, -24), "size": Vector2(16, 2), "color": Color(1.0, 0.88, 0.38, 0.16), "rotation": 0.0},
	],
	"combo_wraith": [
		{"position": Vector2(-20, -22), "size": Vector2(40, 4), "color": Color(1.0, 0.78, 0.24, 0.30), "rotation": 0.18},
		{"position": Vector2(-18, -16), "size": Vector2(36, 3), "color": Color(0.62, 1.0, 0.86, 0.22), "rotation": -0.22},
		{"position": Vector2(-10, -25), "size": Vector2(20, 2), "color": Color(1.0, 0.92, 0.46, 0.18), "rotation": 0.0},
	],
	"rail_duelist": [
		{"position": Vector2(-18, -22), "size": Vector2(36, 3), "color": Color(0.58, 0.96, 1.0, 0.28), "rotation": 0.0},
		{"position": Vector2(-18, -17), "size": Vector2(36, 2), "color": Color(0.58, 0.96, 1.0, 0.20), "rotation": 0.0},
		{"position": Vector2(-12, -12), "size": Vector2(24, 2), "color": Color(1.0, 0.84, 0.30, 0.18), "rotation": 0.0},
	],
	"gate_lancer": [
		{"position": Vector2(-20, -21), "size": Vector2(40, 4), "color": Color(1.0, 0.84, 0.30, 0.30), "rotation": 0.0},
		{"position": Vector2(-2, -26), "size": Vector2(4, 20), "color": Color(1.0, 0.54, 0.18, 0.20), "rotation": 0.0},
	],
	"prism_lancer": [
		{"position": Vector2(-18, -21), "size": Vector2(36, 4), "color": Color(0.72, 1.0, 0.96, 0.28), "rotation": 0.20},
		{"position": Vector2(-12, -17), "size": Vector2(24, 3), "color": Color(0.92, 0.78, 1.0, 0.22), "rotation": -0.24},
	],
	"line_watcher": [
		{"position": Vector2(-20, -20), "size": Vector2(40, 3), "color": Color(1.0, 0.84, 0.30, 0.26), "rotation": 0.0},
		{"position": Vector2(-2, -27), "size": Vector2(4, 22), "color": Color(0.70, 0.96, 1.0, 0.20), "rotation": 0.0},
	],
	"deadeye": [
		{"position": Vector2(-20, -21), "size": Vector2(40, 3), "color": Color(0.54, 0.94, 1.0, 0.30), "rotation": 0.0},
		{"position": Vector2(-3, -28), "size": Vector2(6, 24), "color": Color(1.0, 0.88, 0.34, 0.18), "rotation": 0.0},
		{"position": Vector2(-10, -15), "size": Vector2(20, 2), "color": Color(0.72, 1.0, 1.0, 0.16), "rotation": 0.0},
	],
	"pike_captain": [
		{"position": Vector2(-22, -21), "size": Vector2(44, 4), "color": Color(1.0, 0.86, 0.34, 0.28), "rotation": 0.0},
		{"position": Vector2(-2, -28), "size": Vector2(4, 24), "color": Color(0.68, 1.0, 0.90, 0.20), "rotation": 0.0},
		{"position": Vector2(-14, -15), "size": Vector2(28, 3), "color": Color(1.0, 0.92, 0.48, 0.18), "rotation": 0.0},
	],
}
const ENEMY_TYPE_ATTACK_MOTION_PROFILES := {
	"shadow_fencer": [
		{"from_forward": 4.0, "from_side": -13.0, "to_forward": 32.0, "to_side": 11.0, "color": Color(0.74, 0.54, 1.0, 0.28), "width": 2.6, "duration": 0.11},
		{"from_forward": 10.0, "from_side": 10.0, "to_forward": 34.0, "to_side": -8.0, "color": Color(1.0, 0.84, 0.34, 0.20), "width": 1.8, "duration": 0.10},
	],
	"vault_skulker": [
		{"from_forward": 2.0, "from_side": 15.0, "to_forward": 28.0, "to_side": -15.0, "color": Color(0.58, 1.0, 0.92, 0.26), "width": 2.5, "duration": 0.11},
		{"from_forward": 12.0, "from_side": -8.0, "to_forward": 30.0, "to_side": 6.0, "color": Color(0.82, 0.70, 1.0, 0.18), "width": 1.8, "duration": 0.10},
	],
	"mist_dancer": [
		{"from_forward": 0.0, "from_side": -16.0, "to_forward": 28.0, "to_side": 16.0, "color": Color(0.78, 0.72, 1.0, 0.24), "width": 2.2, "duration": 0.12},
		{"from_forward": 8.0, "from_side": 16.0, "to_forward": 32.0, "to_side": -10.0, "color": Color(0.62, 1.0, 0.90, 0.18), "width": 1.8, "duration": 0.10},
	],
	"combo_wraith": [
		{"from_forward": 6.0, "from_side": -14.0, "to_forward": 35.0, "to_side": 7.0, "color": Color(1.0, 0.78, 0.24, 0.26), "width": 2.4, "duration": 0.10},
		{"from_forward": 6.0, "from_side": 12.0, "to_forward": 34.0, "to_side": -9.0, "color": Color(0.62, 1.0, 0.86, 0.20), "width": 2.0, "duration": 0.09},
	],
	"rail_duelist": [
		{"from_forward": 8.0, "from_side": -2.0, "to_forward": 44.0, "to_side": -2.0, "color": Color(0.58, 0.96, 1.0, 0.28), "width": 2.2, "duration": 0.10},
		{"from_forward": 16.0, "from_side": 4.0, "to_forward": 48.0, "to_side": 4.0, "color": Color(1.0, 0.84, 0.30, 0.18), "width": 1.6, "duration": 0.09},
	],
	"gate_lancer": [
		{"from_forward": 10.0, "from_side": -1.0, "to_forward": 48.0, "to_side": -1.0, "color": Color(1.0, 0.84, 0.30, 0.30), "width": 3.0, "duration": 0.13},
		{"from_forward": 20.0, "from_side": -9.0, "to_forward": 20.0, "to_side": 9.0, "color": Color(1.0, 0.54, 0.18, 0.20), "width": 2.0, "duration": 0.12},
	],
	"prism_lancer": [
		{"from_forward": 8.0, "from_side": -4.0, "to_forward": 46.0, "to_side": 3.0, "color": Color(0.72, 1.0, 0.96, 0.28), "width": 2.6, "duration": 0.12},
		{"from_forward": 12.0, "from_side": 8.0, "to_forward": 40.0, "to_side": -7.0, "color": Color(0.92, 0.78, 1.0, 0.20), "width": 1.8, "duration": 0.11},
	],
	"line_watcher": [
		{"from_forward": 6.0, "from_side": 0.0, "to_forward": 42.0, "to_side": 0.0, "color": Color(1.0, 0.84, 0.30, 0.24), "width": 2.8, "duration": 0.13},
		{"from_forward": 20.0, "from_side": -12.0, "to_forward": 20.0, "to_side": 12.0, "color": Color(0.70, 0.96, 1.0, 0.18), "width": 1.8, "duration": 0.12},
	],
	"deadeye": [
		{"from_forward": 10.0, "from_side": 0.0, "to_forward": 52.0, "to_side": 0.0, "color": Color(0.54, 0.94, 1.0, 0.28), "width": 2.0, "duration": 0.10},
		{"from_forward": 18.0, "from_side": -6.0, "to_forward": 42.0, "to_side": 6.0, "color": Color(1.0, 0.88, 0.34, 0.16), "width": 1.5, "duration": 0.09},
	],
}


static func active_intent_keys(enemy: Dictionary) -> Array[String]:
	var active_keys: Array[String] = []
	for key in INTENT_KEYS:
		if bool(enemy.get(key, false)):
			active_keys.append(key)
	return active_keys


static func has_active_intent(enemy: Dictionary) -> bool:
	for key in INTENT_KEYS:
		if bool(enemy.get(key, false)):
			return true
	return false


static func interrupt_intents(enemy: Dictionary) -> Array[String]:
	var interrupted_keys := active_intent_keys(enemy)
	for key in interrupted_keys:
		enemy[key] = false
		var target_keys: Array = INTENT_TARGET_KEYS.get(key, [])
		for target_key in target_keys:
			enemy[target_key] = Vector2i.ZERO
	return interrupted_keys


static func intent_break_label(interrupted_keys: Array[String]) -> String:
	if interrupted_keys.is_empty():
		return ""
	if interrupted_keys.size() >= 2:
		return "Break x" + str(interrupted_keys.size())
	var key := interrupted_keys[0]
	match key:
		"boss_slam_windup":
			return "Slam break"
		"charge_windup":
			return "Charge break"
		"cast_windup":
			return "Cast break"
		"bombard_windup":
			return "Bomb break"
		"spore_windup":
			return "Spore break"
		"mirror_windup":
			return "Mirror break"
		"shadow_windup":
			return "Shadow break"
		"rune_windup":
			return "Rune break"
		"mender_windup":
			return "Mend break"
		"hex_windup":
			return "Hex break"
		"oracle_windup":
			return "Oath break"
		"siphon_windup":
			return "Siphon break"
		"summon_windup":
			return "Rite break"
		"brace_windup":
			return "Brace break"
		"leap_windup":
			return "Leap break"
		"duel_windup":
			return "Duel break"
		"sweep_windup":
			return "Sweep break"
		"lance_windup":
			return "Lance break"
		"aim_windup":
			return "Aim break"
		"conduit_windup":
			return "Shock break"
	return "Intent break"


static func intent_key_label(intent_key: String) -> String:
	match intent_key:
		"boss_slam_windup":
			return "Slam"
		"charge_windup":
			return "Charge"
		"rune_windup":
			return "Rune"
		"hex_windup":
			return "Hex"
		"oracle_windup":
			return "Oath"
		"siphon_windup":
			return "Siphon"
		"summon_windup":
			return "Rite"
		"mender_windup":
			return "Mend"
		"brace_windup":
			return "Brace"
		"aim_windup":
			return "Aim"
		"break_windup":
			return "Break"
		"lance_windup":
			return "Lance"
		"time_windup":
			return "Time"
		"bind_windup":
			return "Bind"
		"snare_windup":
			return "Snare"
		"cast_windup":
			return "Cast"
		"bombard_windup":
			return "Bomb"
		"spore_windup":
			return "Spore"
		"ignite_windup":
			return "Fire"
		"conduit_windup":
			return "Shock"
		"sapper_windup":
			return "Rift"
		"ward_windup":
			return "Ward"
		"rally_windup":
			return "Rally"
		"shadow_windup":
			return "Shadow"
		"mirror_windup":
			return "Mirror"
		"leap_windup":
			return "Leap"
		"duel_windup":
			return "Duel"
		"sweep_windup":
			return "Sweep"
	return "Intent"


static func intent_key_priority(intent_key: String) -> int:
	match intent_key:
		"boss_slam_windup":
			return 10
		"charge_windup", "break_windup", "rune_windup":
			return 8
		"hex_windup", "oracle_windup", "siphon_windup", "summon_windup", "mender_windup", "brace_windup":
			return 7
		"aim_windup", "time_windup", "lance_windup", "bind_windup":
			return 6
		"ignite_windup", "conduit_windup", "sapper_windup", "ward_windup", "rally_windup", "cast_windup", "bombard_windup", "spore_windup", "mirror_windup", "shadow_windup", "leap_windup", "duel_windup", "sweep_windup":
			return 5
	return 3


static func intent_pressure_summary(enemies: Array) -> Dictionary:
	var active_count := 0
	var highest_priority := 0
	var highest_label := ""
	var highest_counter_label := ""
	var highest_counter_action := ""
	var counter_counts := {}
	for enemy in enemies:
		if not enemy is Dictionary:
			continue
		var active_keys := active_intent_keys(enemy)
		active_count += active_keys.size()
		for intent_key in active_keys:
			var counter_label := intent_counter_label(intent_key)
			if counter_label != "":
				counter_counts[counter_label] = int(counter_counts.get(counter_label, 0)) + 1
			var priority := intent_key_priority(intent_key)
			if priority > highest_priority:
				highest_priority = priority
				highest_label = intent_key_label(intent_key)
				highest_counter_label = counter_label
				highest_counter_action = intent_counter_action(intent_key)
	return {
		"count": active_count,
		"priority": highest_priority,
		"label": highest_label,
		"counter_label": highest_counter_label,
		"counter_action": highest_counter_action,
		"counter_count": int(counter_counts.get(highest_counter_label, 0)) if highest_counter_label != "" else 0,
	}


static func top_intent_read_profile(enemy: Dictionary, room_combo_profile: Dictionary = {}) -> Dictionary:
	var active_keys := active_intent_keys(enemy)
	if active_keys.is_empty():
		return {"active": false}
	var best_key := ""
	var best_priority := -1
	for intent_key in active_keys:
		var priority := intent_key_priority(intent_key)
		if priority > best_priority:
			best_priority = priority
			best_key = intent_key
	if best_key == "":
		return {"active": false}
	var combo_tag := str(room_combo_profile.get("dominant_tag", ""))
	var combo_severity := int(room_combo_profile.get("severity", 0))
	var profile := {
		"active": true,
		"key": best_key,
		"label": intent_key_label(best_key),
		"counter_label": intent_counter_label(best_key),
		"counter_action": intent_counter_action(best_key),
		"priority": best_priority,
		"active_count": active_keys.size(),
		"combo_tag": combo_tag,
		"combo_severity": combo_severity,
		"high_pressure": best_priority >= 7 or active_keys.size() >= 2 or combo_severity >= 3,
	}
	_apply_enemy_type_intent_read_overlay(profile, str(enemy.get("type", "")), best_key, active_keys.size(), combo_severity)
	return profile


static func top_intent_pose_profile(enemy: Dictionary, room_combo_profile: Dictionary = {}) -> Dictionary:
	var read_profile := top_intent_read_profile(enemy, room_combo_profile)
	if not bool(read_profile.get("active", false)):
		return {"active": false}
	var intent_key := str(read_profile.get("key", ""))
	var priority := int(read_profile.get("priority", intent_key_priority(intent_key)))
	var combo_tag := str(read_profile.get("combo_tag", ""))
	var combo_severity := int(read_profile.get("combo_severity", 0))
	var color: Color = read_profile.get("color", _intent_pose_color(intent_key, priority))
	if combo_tag != "" and combo_severity > 1:
		var combo_color := _room_combo_attack_color(combo_tag)
		color = color.lerp(combo_color, 0.20 + clampf(float(combo_severity) / 5.0, 0.0, 0.30))
	var accent := _intent_pose_accent(intent_key, color)
	var active_count := int(read_profile.get("active_count", 1))
	var intensity := clampf(0.70 + float(priority) * 0.055 + float(active_count - 1) * 0.12 + float(combo_severity) * 0.035, 0.78, 1.42)
	var marks := _intent_pose_marks(
		intent_key,
		str(enemy.get("role", "")),
		str(enemy.get("type", "")),
		str(enemy.get("elite_trait", "")),
		color,
		accent,
		intensity
	)
	return {
		"active": not marks.is_empty(),
		"key": intent_key,
		"target_cell": intent_target_cell(enemy, intent_key),
		"self_targeted": _is_self_targeted_intent(intent_key),
		"color": color,
		"accent": accent,
		"intensity": intensity,
		"marks": marks,
	}


static func intent_target_cell(enemy: Dictionary, intent_key: String) -> Vector2i:
	var target_keys: Array = INTENT_TARGET_KEYS.get(intent_key, [])
	for target_key in target_keys:
		var value: Variant = enemy.get(str(target_key), Vector2i.ZERO)
		if value is Vector2i and value != Vector2i.ZERO:
			return value
	if intent_key == "charge_windup":
		var charge_target: Variant = enemy.get("charge_target_cell", Vector2i.ZERO)
		if charge_target is Vector2i and charge_target != Vector2i.ZERO:
			return charge_target
	if _is_self_targeted_intent(intent_key) and enemy.has("cell"):
		return enemy.get("cell", Vector2i.ZERO)
	return Vector2i.ZERO


static func _intent_pose_marks(intent_key: String, role: String, enemy_type: String, elite_trait: String, color: Color, accent: Color, intensity: float) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var alpha := clampf(0.16 + intensity * 0.16, 0.20, 0.44)
	var long_scale := 1.0 + (intensity - 1.0) * 0.20
	match _intent_pose_family(intent_key):
		"line":
			marks.append(_intent_pose_mark(14.0, 0.0, 42.0 * long_scale, 3.8, Color(color.r, color.g, color.b, alpha + 0.08), 0.0))
			marks.append(_intent_pose_mark(30.0, -8.0, 24.0 * long_scale, 2.6, Color(accent.r, accent.g, accent.b, alpha * 0.66), 0.0))
			marks.append(_intent_pose_mark(30.0, 8.0, 24.0 * long_scale, 2.2, Color(accent.r, accent.g, accent.b, alpha * 0.50), 0.0))
		"impact":
			marks.append(_intent_pose_mark(8.0, -18.0, 36.0 * long_scale, 5.0, Color(color.r, color.g, color.b, alpha + 0.08), -0.34))
			marks.append(_intent_pose_mark(8.0, 18.0, 30.0 * long_scale, 4.0, Color(accent.r, accent.g, accent.b, alpha * 0.62), 0.34))
			marks.append(_intent_pose_mark(2.0, 0.0, 26.0, 3.0, Color(color.r, color.g, color.b, alpha * 0.48), PI * 0.5))
		"support":
			marks.append(_intent_pose_mark(0.0, -18.0, 36.0, 4.0, Color(color.r, color.g, color.b, alpha), 0.0))
			marks.append(_intent_pose_mark(0.0, 18.0, 36.0, 4.0, Color(color.r, color.g, color.b, alpha * 0.72), 0.0))
			marks.append(_intent_pose_mark(0.0, 0.0, 40.0, 3.0, Color(accent.r, accent.g, accent.b, alpha * 0.58), PI * 0.5))
		"channel":
			marks.append(_intent_pose_mark(0.0, 0.0, 42.0, 4.0, Color(color.r, color.g, color.b, alpha), PI * 0.5))
			marks.append(_intent_pose_mark(0.0, -16.0, 32.0, 3.0, Color(accent.r, accent.g, accent.b, alpha * 0.62), 0.0))
			marks.append(_intent_pose_mark(0.0, 16.0, 32.0, 3.0, Color(accent.r, accent.g, accent.b, alpha * 0.50), 0.0))
		"shift":
			marks.append(_intent_pose_mark(8.0, -14.0, 30.0 * long_scale, 3.4, Color(color.r, color.g, color.b, alpha), -0.26))
			marks.append(_intent_pose_mark(8.0, 14.0, 30.0 * long_scale, 3.0, Color(accent.r, accent.g, accent.b, alpha * 0.56), 0.26))
			marks.append(_intent_pose_mark(-4.0, 0.0, 20.0, 2.6, Color(color.r, color.g, color.b, alpha * 0.44), 0.0))
		_:
			marks.append(_intent_pose_mark(8.0, -10.0, 30.0 * long_scale, 3.6, Color(color.r, color.g, color.b, alpha), -0.18))
			marks.append(_intent_pose_mark(8.0, 10.0, 22.0 * long_scale, 2.8, Color(accent.r, accent.g, accent.b, alpha * 0.56), 0.18))
	_apply_enemy_type_intent_pose_marks(marks, enemy_type, color, accent, intensity)
	_apply_elite_intent_pose_marks(marks, elite_trait, color, accent, intensity)
	if role == "boss":
		marks.append(_intent_pose_mark(0.0, 0.0, 46.0, 5.0, Color(1.0, 0.28, 0.12, 0.22 + intensity * 0.08), 0.0))
	return marks


static func _intent_pose_family(intent_key: String) -> String:
	match intent_key:
		"aim_windup", "lance_windup", "duel_windup", "break_windup", "bind_windup", "snare_windup":
			return "line"
		"charge_windup", "boss_slam_windup", "leap_windup", "sweep_windup", "brace_windup":
			return "impact"
		"mender_windup", "rally_windup", "ward_windup":
			return "support"
		"rune_windup", "hex_windup", "oracle_windup", "siphon_windup", "summon_windup", "time_windup", "cast_windup":
			return "channel"
		"shadow_windup", "mirror_windup", "sapper_windup":
			return "shift"
	return "hazard"


static func _is_self_targeted_intent(intent_key: String) -> bool:
	match intent_key:
		"brace_windup", "rally_windup", "ward_windup", "boss_slam_windup":
			return true
	return false


static func _intent_pose_color(intent_key: String, priority: int) -> Color:
	match intent_key:
		"boss_slam_windup", "charge_windup":
			return Color(1.0, 0.24, 0.12, 1.0)
		"bombard_windup", "ignite_windup", "sapper_windup":
			return Color(1.0, 0.48, 0.14, 1.0)
		"conduit_windup":
			return Color(0.50, 1.0, 1.0, 1.0)
		"spore_windup":
			return Color(0.58, 1.0, 0.42, 1.0)
		"shadow_windup", "mirror_windup", "leap_windup":
			return Color(0.82, 0.64, 1.0, 1.0)
		"aim_windup", "duel_windup":
			return Color(0.68, 0.96, 1.0, 1.0)
		"lance_windup", "sweep_windup", "brace_windup", "break_windup":
			return Color(1.0, 0.78, 0.24, 1.0)
		"rune_windup":
			return Color(1.0, 0.30, 0.18, 1.0)
		"hex_windup", "rally_windup":
			return Color(1.0, 0.54, 0.92, 1.0)
		"oracle_windup", "time_windup":
			return Color(0.92, 0.78, 1.0, 1.0)
		"siphon_windup", "mender_windup", "ward_windup":
			return Color(0.76, 1.0, 0.58, 1.0)
		"summon_windup", "snare_windup", "bind_windup":
			return Color(0.72, 0.94, 1.0, 1.0)
	return Color(1.0, 0.58, 0.18, 1.0) if priority >= 6 else Color(1.0, 0.84, 0.30, 1.0)


static func _intent_pose_accent(intent_key: String, color: Color) -> Color:
	match intent_key:
		"conduit_windup", "siphon_windup", "mender_windup", "ward_windup", "summon_windup":
			return Color(1.0, 0.92, 0.46, 1.0)
		"shadow_windup", "mirror_windup", "oracle_windup", "time_windup", "hex_windup":
			return Color(0.62, 1.0, 0.88, 1.0)
		"aim_windup", "lance_windup", "duel_windup", "break_windup":
			return Color(1.0, 0.90, 0.42, 1.0)
	return color.lerp(Color(1.0, 0.92, 0.44, 1.0), 0.44)


static func _apply_enemy_type_intent_pose_marks(marks: Array[Dictionary], enemy_type: String, color: Color, accent: Color, intensity: float) -> void:
	match enemy_type:
		"deadeye", "line_watcher":
			marks.append(_intent_pose_mark(22.0, 0.0, 50.0, 2.2, Color(color.r, color.g, color.b, 0.18 + intensity * 0.08), 0.0))
		"prism_lancer":
			marks.append(_intent_pose_mark(24.0, -10.0, 30.0, 2.4, Color(0.92, 0.78, 1.0, 0.18 + intensity * 0.07), 0.24))
			marks.append(_intent_pose_mark(24.0, 10.0, 30.0, 2.4, Color(0.72, 1.0, 0.96, 0.16 + intensity * 0.07), -0.24))
		"blade_dancer", "echo_duelist", "mist_dancer":
			marks.append(_intent_pose_mark(5.0, -20.0, 32.0, 2.4, Color(accent.r, accent.g, accent.b, 0.14 + intensity * 0.06), -0.44))
			marks.append(_intent_pose_mark(5.0, 20.0, 32.0, 2.4, Color(color.r, color.g, color.b, 0.14 + intensity * 0.06), 0.44))
		"war_drummer", "standard_bearer", "shield_captain":
			marks.append(_intent_pose_mark(0.0, 0.0, 44.0, 3.2, Color(accent.r, accent.g, accent.b, 0.16 + intensity * 0.07), 0.0))


static func _apply_elite_intent_pose_marks(marks: Array[Dictionary], elite_trait: String, color: Color, accent: Color, intensity: float) -> void:
	match elite_trait:
		"bulwark":
			marks.append(_intent_pose_mark(0.0, 0.0, 46.0, 4.0, Color(1.0, 0.78, 0.28, 0.14 + intensity * 0.08), 0.0))
		"swift":
			marks.append(_intent_pose_mark(18.0, -16.0, 28.0, 2.2, Color(0.58, 0.94, 1.0, 0.12 + intensity * 0.07), -0.18))
		"volatile":
			marks.append(_intent_pose_mark(0.0, 0.0, 34.0, 3.2, Color(1.0, 0.30, 0.12, 0.14 + intensity * 0.10), PI * 0.5))
		"runebound":
			marks.append(_intent_pose_mark(0.0, 0.0, 40.0, 2.8, Color(0.62, 0.72, 1.0, 0.12 + intensity * 0.08), PI * 0.5))
		"commander":
			marks.append(_intent_pose_mark(0.0, -20.0, 40.0, 2.8, Color(1.0, 0.82, 0.30, 0.13 + intensity * 0.07), 0.0))


static func _intent_pose_mark(forward: float, side: float, length: float, width: float, color: Color, rotation: float) -> Dictionary:
	return {
		"forward": forward,
		"side": side,
		"length": length,
		"width": width,
		"color": color,
		"rotation": rotation,
	}


static func _apply_enemy_type_intent_read_overlay(profile: Dictionary, enemy_type: String, intent_key: String, active_count: int, combo_severity: int) -> void:
	match enemy_type:
		"blade_dancer":
			if intent_key == "duel_windup" or intent_key == "sweep_windup":
				profile["label"] = "Blade dance"
				profile["counter_label"] = "Riposte"
				profile["counter_action"] = "riposte"
				profile["color"] = Color(1.0, 0.88, 0.34, 1.0)
				profile["high_pressure"] = true
		"echo_duelist":
			if intent_key == "duel_windup":
				profile["label"] = "Echo duel"
				profile["counter_label"] = "Echo mark"
				profile["counter_action"] = "feint"
				profile["color"] = Color(0.64, 1.0, 0.88, 1.0)
				profile["high_pressure"] = true
		"rail_duelist":
			if intent_key == "duel_windup" or intent_key == "lance_windup":
				profile["label"] = "Rail duel"
				profile["counter_label"] = "Break rail"
				profile["counter_action"] = "riposte"
				profile["color"] = Color(0.58, 0.96, 1.0, 1.0)
				profile["high_pressure"] = true
		"mist_dancer":
			if intent_key == "shadow_windup" or intent_key == "duel_windup":
				profile["label"] = "Mist veil"
				profile["counter_label"] = "Feint"
				profile["counter_action"] = "feint"
				profile["color"] = Color(0.86, 0.76, 1.0, 1.0)
				profile["high_pressure"] = true
		"shadow_fencer", "vault_skulker":
			if intent_key == "shadow_windup" or intent_key == "duel_windup":
				profile["label"] = "Shadow cut"
				profile["counter_label"] = "Feint"
				profile["counter_action"] = "feint"
				profile["color"] = Color(0.82, 0.68, 1.0, 1.0)
				profile["high_pressure"] = true
		"deadeye":
			if intent_key == "aim_windup":
				profile["label"] = "Deadeye"
				profile["counter_label"] = "Smoke"
				profile["counter_action"] = "backstep"
				profile["color"] = Color(0.54, 0.94, 1.0, 1.0)
				profile["high_pressure"] = true
		"line_watcher":
			if intent_key == "aim_windup" or intent_key == "lance_windup":
				profile["label"] = "Line watch"
				profile["counter_label"] = "Break line"
				profile["counter_action"] = "thrust"
				profile["color"] = Color(0.70, 1.0, 0.94, 1.0)
				profile["high_pressure"] = true
		"pike_captain":
			if intent_key == "lance_windup" or intent_key == "brace_windup":
				profile["label"] = "Pike line"
				profile["counter_label"] = "Sunder"
				profile["counter_action"] = "sunder"
				profile["color"] = Color(1.0, 0.88, 0.34, 1.0)
				profile["high_pressure"] = true
		"prism_lancer":
			if intent_key == "lance_windup":
				profile["label"] = "Prism lance"
				profile["counter_label"] = "Thrust"
				profile["counter_action"] = "thrust"
				profile["color"] = Color(0.78, 1.0, 0.96, 1.0)
				profile["high_pressure"] = true
	if active_count >= 2 or combo_severity >= 3:
		profile["high_pressure"] = true


static func intent_counter_label(intent_key: String) -> String:
	match intent_key:
		"boss_slam_windup", "charge_windup":
			return "Guard"
		"break_windup", "brace_windup":
			return "Sunder"
		"rune_windup", "summon_windup", "siphon_windup":
			return "Rune cut"
		"hex_windup", "oracle_windup", "time_windup", "bind_windup":
			return "Interrupt"
		"mender_windup", "rally_windup", "ward_windup":
			return "Focus"
		"aim_windup", "lance_windup":
			return "Thrust"
		"ignite_windup", "bombard_windup", "sapper_windup", "conduit_windup", "cast_windup":
			return "Backstep"
		"spore_windup":
			return "Vault"
		"shadow_windup", "mirror_windup":
			return "Feint"
		"leap_windup", "duel_windup", "sweep_windup":
			return "Riposte"
		"snare_windup":
			return "Vault"
	return "Strike"


static func intent_counter_action(intent_key: String) -> String:
	match intent_key:
		"boss_slam_windup", "charge_windup":
			return "guard"
		"break_windup", "brace_windup":
			return "sunder"
		"rune_windup", "summon_windup", "siphon_windup":
			return "rune_cleave"
		"hex_windup", "oracle_windup", "time_windup", "bind_windup":
			return "normal_interrupt"
		"mender_windup", "rally_windup", "ward_windup":
			return "thrust"
		"aim_windup", "lance_windup":
			return "thrust"
		"ignite_windup", "bombard_windup", "sapper_windup", "conduit_windup", "cast_windup":
			return "backstep"
		"spore_windup":
			return "vault"
		"shadow_windup", "mirror_windup":
			return "feint"
		"leap_windup", "duel_windup", "sweep_windup":
			return "riposte"
		"snare_windup":
			return "vault"
	return "attack"


static func can_begin_charge(role: String, charge_range: int, distance: int, attack_cooldown: float, has_line_of_sight: bool, already_winding: bool) -> bool:
	if role != "charger":
		return false
	if already_winding:
		return false
	if charge_range <= 0 or distance <= 1 or distance > charge_range:
		return false
	if attack_cooldown > 0.0:
		return false
	return has_line_of_sight


static func can_begin_sweep(role: String, sweep_range: int, distance: int, attack_cooldown: float, already_winding: bool) -> bool:
	if role != "sweeper":
		return false
	if already_winding:
		return false
	if sweep_range <= 0 or distance <= 0 or distance > sweep_range:
		return false
	return attack_cooldown <= 0.0


static func can_begin_leap(role: String, leap_range: int, distance: int, attack_cooldown: float, already_winding: bool, has_pressure: bool) -> bool:
	if role != "leaper":
		return false
	if already_winding:
		return false
	if leap_range <= 0 or distance <= 1 or distance > leap_range:
		return false
	if attack_cooldown > 0.0:
		return false
	return has_pressure


static func charge_direction_toward(from_cell: Vector2i, target_cell: Vector2i) -> Vector2i:
	var direction := Vector2i.ZERO
	if target_cell.x > from_cell.x:
		direction.x = 1
	elif target_cell.x < from_cell.x:
		direction.x = -1
	if target_cell.y > from_cell.y:
		direction.y = 1
	elif target_cell.y < from_cell.y:
		direction.y = -1
	return direction


static func charge_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(1.0, 0.22, 0.12, 0.32),
		"windup_line": Color(1.0, 0.18, 0.12, 0.56),
		"windup_line_width": 10.0,
		"windup_burst": Color(1.0, 0.30, 0.12, 0.44),
		"flash": Color(1.0, 0.35, 0.18, 1.0),
		"text_color": Color(1.0, 0.45, 0.22, 1.0),
		"windup_label": "Charge",
		"windup_log": " lowers its shell and lines up a charge.",
		"execute_line": Color(1.0, 0.25, 0.16, 0.44),
		"execute_line_width": 8.0,
		"slash": Color(0.95, 0.42, 0.28, 0.68),
		"impact_burst": Color(0.95, 0.42, 0.28, 0.58),
		"fizzle_burst": Color(1.0, 0.26, 0.14, 0.30),
		"move_time": 0.08,
		"windup_cooldown": 0.22,
		"fizzle_cooldown_scale": 0.50,
		"recovery_cooldown_scale": 1.0,
		"execute_log": " barrels down the lane.",
	}
	if enemy_type == "scarab":
		profile["windup_label"] = "Shell Charge"
		profile["windup_log"] = " lowers its iron shell and lines up a charge."
		profile["execute_log"] = " skids forward in a shell charge."
	return profile


static func leap_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(0.86, 0.54, 1.0, 0.32),
		"warning_line": Color(0.86, 0.54, 1.0, 0.34),
		"warning_line_width": 5.0,
		"warning_burst": Color(0.84, 0.54, 1.0, 0.30),
		"warning_cross": Color(0.90, 0.68, 1.0, 0.28),
		"flash": Color(0.86, 0.62, 1.0, 1.0),
		"text_color": Color(0.88, 0.68, 1.0, 1.0),
		"windup_label": "Leap",
		"windup_log": " coils for a vault. Move or interrupt the landing.",
		"windup_move_cooldown": 0.38,
		"windup_attack_cooldown": 0.20,
		"impact_line": Color(0.86, 0.54, 1.0, 0.42),
		"impact_line_width": 7.0,
		"impact_burst": Color(0.86, 0.54, 1.0, 0.54),
		"impact_cross": Color(0.90, 0.68, 1.0, 0.34),
		"impact_spill": Color(0.80, 0.52, 1.0, 0.14),
		"blocked_burst": Color(0.78, 0.58, 1.0, 0.20),
		"blocked_text_color": Color(0.84, 0.68, 1.0, 1.0),
		"blocked_label": "Miss",
		"blocked_log": "'s vault loses its landing.",
		"move_time": 0.10,
		"recovery_move_cooldown_scale": 0.80,
	}
	if enemy_type == "gale_harrier":
		profile["windup_marker"] = Color(0.48, 1.0, 0.92, 0.36)
		profile["warning_line"] = Color(0.52, 1.0, 0.94, 0.40)
		profile["warning_line_width"] = 6.0
		profile["warning_burst"] = Color(0.42, 0.92, 1.0, 0.34)
		profile["warning_cross"] = Color(1.0, 0.86, 0.34, 0.30)
		profile["flash"] = Color(0.56, 1.0, 0.96, 1.0)
		profile["text_color"] = Color(0.68, 1.0, 0.98, 1.0)
		profile["windup_label"] = "Gale Leap"
		profile["windup_log"] = " gathers crosswind for a vault. Pin it or clear the landing."
		profile["impact_line"] = Color(0.52, 1.0, 0.94, 0.50)
		profile["impact_line_width"] = 8.0
		profile["impact_burst"] = Color(0.46, 0.94, 1.0, 0.58)
		profile["impact_cross"] = Color(1.0, 0.86, 0.36, 0.38)
		profile["impact_spill"] = Color(0.54, 1.0, 0.90, 0.18)
		profile["blocked_burst"] = Color(0.46, 1.0, 0.92, 0.22)
		profile["blocked_text_color"] = Color(0.68, 1.0, 0.98, 1.0)
		profile["blocked_log"] = "'s crosswind vault loses its landing."
		profile["move_time"] = 0.085
	return profile


static func intent_aura_marks(enemy: Dictionary) -> Array[Dictionary]:
	var enemy_type := str(enemy.get("type", ""))
	var marks: Array[Dictionary] = []
	if bool(enemy.get("cast_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -2), Vector2(36, 4), Color(1.0, 0.58, 0.16, 0.52)))
	if bool(enemy.get("bombard_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -2), Vector2(36, 4), Color(1.0, 0.36, 0.10, 0.56)))
	if bool(enemy.get("ignite_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -3), Vector2(36, 4), Color(1.0, 0.48, 0.14, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-2, -16), Vector2(4, 32), Color(1.0, 0.76, 0.24, 0.24)))
		marks.append(_intent_aura_mark(Vector2(-12, -13), Vector2(24, 3), Color(1.0, 0.32, 0.12, 0.32)))
	if bool(enemy.get("conduit_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -3), Vector2(36, 4), Color(0.50, 1.0, 1.0, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-2, -16), Vector2(4, 32), Color(0.50, 1.0, 1.0, 0.28)))
	if bool(enemy.get("spore_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -4), Vector2(36, 4), Color(0.58, 1.0, 0.42, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-10, -13), Vector2(20, 3), Color(0.72, 1.0, 0.48, 0.30)))
	if bool(enemy.get("sapper_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -5), Vector2(36, 4), Color(1.0, 0.54, 0.18, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-12, -14), Vector2(24, 3), Color(1.0, 0.78, 0.28, 0.34)))
		marks.append(_intent_aura_mark(Vector2(-2, -16), Vector2(4, 32), Color(1.0, 0.34, 0.12, 0.22)))
	if bool(enemy.get("mirror_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -5), Vector2(36, 4), Color(0.82, 0.70, 1.0, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-10, -13), Vector2(20, 3), Color(0.52, 1.0, 0.86, 0.28)))
	if bool(enemy.get("shadow_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 4), Color(0.70, 0.56, 1.0, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -14), Vector2(20, 3), Color(1.0, 0.84, 0.34, 0.30)))
	if bool(enemy.get("aim_windup", false)):
		var aim_profile := aim_visual_profile(enemy_type)
		var aim_color: Color = aim_profile.get("warning_line", Color(0.56, 0.90, 1.0, 0.58))
		marks.append(_intent_aura_mark(Vector2(-18, -5), Vector2(36, 4), Color(aim_color.r, aim_color.g, aim_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(aim_color.r, aim_color.g, aim_color.b, 0.26)))
	if bool(enemy.get("time_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -5), Vector2(36, 4), Color(0.92, 0.76, 1.0, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -13), Vector2(20, 3), Color(1.0, 0.88, 0.48, 0.30)))
	if bool(enemy.get("snare_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-17, -6), Vector2(34, 4), Color(0.62, 0.94, 1.0, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-10, -13), Vector2(20, 3), Color(0.82, 1.0, 1.0, 0.30)))
	if bool(enemy.get("bind_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -7), Vector2(36, 4), Color(0.72, 0.92, 1.0, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(0.72, 0.92, 1.0, 0.24)))
	if bool(enemy.get("ward_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -5), Vector2(36, 4), Color(1.0, 0.84, 0.28, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-14, 6), Vector2(28, 4), Color(1.0, 0.92, 0.48, 0.30)))
	if bool(enemy.get("rune_windup", false)):
		var rune_profile := rune_visual_profile(enemy_type)
		var rune_color: Color = rune_profile.get("warning_line", Color(1.0, 0.28, 0.14, 0.60))
		var rune_cross: Color = rune_profile.get("warning_cross", Color(1.0, 0.28, 0.14, 0.26))
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 5), Color(rune_color.r, rune_color.g, rune_color.b, 0.60)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(rune_cross.r, rune_cross.g, rune_cross.b, 0.26)))
	if bool(enemy.get("rally_windup", false)):
		var rally_profile := rally_visual_profile(enemy_type)
		var rally_line: Color = rally_profile.get("warning_line", Color(1.0, 0.54, 0.92, 0.58))
		var rally_accent: Color = rally_profile.get("warning_cross", Color(1.0, 0.84, 0.34, 0.30))
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 4), Color(rally_line.r, rally_line.g, rally_line.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -14), Vector2(20, 3), Color(rally_accent.r, rally_accent.g, rally_accent.b, 0.30)))
	if bool(enemy.get("mender_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 4), Color(0.58, 1.0, 0.66, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -14), Vector2(20, 3), Color(0.82, 1.0, 0.72, 0.32)))
	if bool(enemy.get("summon_windup", false)):
		var summon_profile := summon_visual_profile(enemy_type)
		var summon_color: Color = summon_profile.get("warning_line", Color(0.74, 0.94, 1.0, 0.58))
		var summon_accent: Color = summon_profile.get("warning_cross", Color(0.72, 1.0, 0.92, 0.24))
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 4), Color(summon_color.r, summon_color.g, summon_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(summon_accent.r, summon_accent.g, summon_accent.b, 0.24)))
	if bool(enemy.get("siphon_windup", false)):
		var siphon_profile := siphon_visual_profile(enemy_type)
		var siphon_color: Color = siphon_profile.get("warning_line", Color(0.88, 1.0, 0.46, 0.58))
		var siphon_accent: Color = siphon_profile.get("warning_return_line", Color(1.0, 0.88, 0.36, 0.24))
		marks.append(_intent_aura_mark(Vector2(-18, -7), Vector2(36, 4), Color(siphon_color.r, siphon_color.g, siphon_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(siphon_accent.r, siphon_accent.g, siphon_accent.b, 0.24)))
	if bool(enemy.get("hex_windup", false)):
		var hex_profile := hex_visual_profile(enemy_type)
		var hex_color: Color = hex_profile.get("warning_line", Color(1.0, 0.54, 0.92, 0.58))
		var hex_accent: Color = hex_profile.get("warning_return_line", Color(1.0, 0.84, 0.34, 0.30))
		marks.append(_intent_aura_mark(Vector2(-18, -7), Vector2(36, 4), Color(hex_color.r, hex_color.g, hex_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -15), Vector2(20, 3), Color(hex_accent.r, hex_accent.g, hex_accent.b, 0.30)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(hex_color.r, hex_color.g, hex_color.b, 0.24)))
	if bool(enemy.get("oracle_windup", false)):
		var oracle_profile := oracle_visual_profile(enemy_type)
		var oracle_color: Color = oracle_profile.get("warning_line", Color(0.92, 0.78, 1.0, 0.58))
		var oracle_accent: Color = oracle_profile.get("warning_cross", Color(0.62, 1.0, 0.86, 0.30))
		marks.append(_intent_aura_mark(Vector2(-18, -7), Vector2(36, 4), Color(oracle_color.r, oracle_color.g, oracle_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-10, -15), Vector2(20, 3), Color(oracle_accent.r, oracle_accent.g, oracle_accent.b, 0.30)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(oracle_color.r, oracle_color.g, oracle_color.b, 0.22)))
	if bool(enemy.get("leap_windup", false)):
		var leap_profile := leap_visual_profile(enemy_type)
		var leap_color: Color = leap_profile.get("warning_line", Color(0.86, 0.58, 1.0, 0.58))
		var leap_accent: Color = leap_profile.get("warning_cross", Color(0.96, 0.78, 1.0, 0.34))
		marks.append(_intent_aura_mark(Vector2(-17, -8), Vector2(34, 4), Color(leap_color.r, leap_color.g, leap_color.b, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-12, -15), Vector2(24, 3), Color(leap_accent.r, leap_accent.g, leap_accent.b, 0.34)))
	if bool(enemy.get("sweep_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-16, -2), Vector2(32, 4), Color(1.0, 0.74, 0.24, 0.52)))
		marks.append(_intent_aura_mark(Vector2(-2, -16), Vector2(4, 32), Color(1.0, 0.74, 0.24, 0.28)))
	if bool(enemy.get("duel_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-17, -6), Vector2(34, 4), Color(0.72, 0.96, 1.0, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-10, -12), Vector2(20, 3), Color(1.0, 0.88, 0.36, 0.34)))
	if bool(enemy.get("break_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -6), Vector2(36, 5), Color(1.0, 0.58, 0.16, 0.58)))
		marks.append(_intent_aura_mark(Vector2(-12, -14), Vector2(24, 3), Color(1.0, 0.78, 0.28, 0.34)))
	if bool(enemy.get("lance_windup", false)):
		var lance_profile := lance_visual_profile(enemy_type)
		var lance_color: Color = lance_profile.get("warning_line", Color(1.0, 0.78, 0.24, 0.56))
		marks.append(_intent_aura_mark(Vector2(-18, -4), Vector2(36, 4), Color(lance_color.r, lance_color.g, lance_color.b, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-2, -18), Vector2(4, 36), Color(1.0, 0.44, 0.18, 0.26)))
	if bool(enemy.get("brace_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-18, -2), Vector2(36, 4), Color(1.0, 0.84, 0.30, 0.56)))
		marks.append(_intent_aura_mark(Vector2(-14, 8), Vector2(28, 4), Color(1.0, 0.92, 0.46, 0.32)))
		marks.append(_intent_aura_mark(Vector2(-2, -16), Vector2(4, 32), Color(1.0, 0.76, 0.24, 0.22)))
	if bool(enemy.get("charge_windup", false)) or bool(enemy.get("boss_slam_windup", false)):
		marks.append(_intent_aura_mark(Vector2(-19, -3), Vector2(38, 5), Color(1.0, 0.20, 0.12, 0.56)))
	_append_enemy_type_intent_aura_marks(marks, enemy, enemy_type)
	_append_elite_trait_intent_aura_marks(marks, enemy, enemy_type)
	return marks


static func _append_enemy_type_intent_aura_marks(marks: Array[Dictionary], enemy: Dictionary, enemy_type: String) -> void:
	if enemy_type == "" or not has_active_intent(enemy):
		return
	var profile: Array = ENEMY_TYPE_INTENT_AURA_PROFILES.get(enemy_type, [])
	if profile.is_empty():
		return
	var intensity := clampf(float(active_intent_keys(enemy).size()) / 2.0, 0.0, 1.0)
	for entry in profile:
		if not entry is Dictionary:
			continue
		var color: Color = entry.get("color", Color(1.0, 1.0, 1.0, 0.20))
		var alpha := clampf(color.a + intensity * 0.08, 0.0, 0.68)
		marks.append(_intent_aura_mark(
			entry.get("position", Vector2.ZERO),
			entry.get("size", Vector2(24, 3)),
			Color(color.r, color.g, color.b, alpha),
			float(entry.get("rotation", 0.0))
		))


static func _append_elite_trait_intent_aura_marks(marks: Array[Dictionary], enemy: Dictionary, enemy_type: String) -> void:
	if not bool(enemy.get("elite", false)) or not has_active_intent(enemy):
		return
	var elite_trait := str(enemy.get("elite_trait", ""))
	var intensity := clampf(float(active_intent_keys(enemy).size()) / 2.0, 0.0, 1.0)
	match elite_trait:
		"bulwark":
			marks.append(_intent_aura_mark(Vector2(-19, -20), Vector2(38, 4), Color(1.0, 0.78, 0.26, 0.30 + intensity * 0.16)))
			marks.append(_intent_aura_mark(Vector2(-20, -14), Vector2(40, 3), Color(1.0, 0.92, 0.42, 0.20 + intensity * 0.12)))
			marks.append(_intent_aura_mark(Vector2(-3, -22), Vector2(6, 14), Color(1.0, 0.70, 0.22, 0.16 + intensity * 0.10)))
		"swift":
			marks.append(_intent_aura_mark(Vector2(-20, -21), Vector2(28, 3), Color(0.58, 0.96, 1.0, 0.26 + intensity * 0.14), -0.28))
			marks.append(_intent_aura_mark(Vector2(-8, -17), Vector2(28, 3), Color(0.74, 1.0, 0.92, 0.18 + intensity * 0.12), 0.24))
			marks.append(_intent_aura_mark(Vector2(4, -13), Vector2(18, 2), Color(0.58, 0.96, 1.0, 0.18 + intensity * 0.10)))
		"volatile":
			marks.append(_intent_aura_mark(Vector2(-18, -22), Vector2(36, 5), Color(1.0, 0.28, 0.14, 0.32 + intensity * 0.18), 0.16))
			marks.append(_intent_aura_mark(Vector2(-8, -23), Vector2(16, 5), Color(1.0, 0.76, 0.22, 0.20 + intensity * 0.14), -0.44))
			marks.append(_intent_aura_mark(Vector2(-2, -25), Vector2(4, 16), Color(1.0, 0.36, 0.16, 0.20 + intensity * 0.12)))
		"runebound":
			marks.append(_intent_aura_mark(Vector2(-18, -21), Vector2(36, 4), Color(0.62, 0.72, 1.0, 0.28 + intensity * 0.14)))
			marks.append(_intent_aura_mark(Vector2(-2, -27), Vector2(4, 22), Color(0.86, 0.74, 1.0, 0.22 + intensity * 0.14)))
			marks.append(_intent_aura_mark(Vector2(-12, -15), Vector2(24, 3), Color(0.62, 1.0, 0.88, 0.16 + intensity * 0.10)))
		"commander":
			marks.append(_intent_aura_mark(Vector2(-21, -22), Vector2(42, 4), Color(1.0, 0.80, 0.30, 0.30 + intensity * 0.14)))
			marks.append(_intent_aura_mark(Vector2(-18, -16), Vector2(36, 3), Color(0.38, 0.92, 1.0, 0.18 + intensity * 0.12)))
			marks.append(_intent_aura_mark(Vector2(-14, -26), Vector2(28, 3), Color(1.0, 0.92, 0.48, 0.16 + intensity * 0.10)))
	if enemy_type == "blade_dancer" or enemy_type == "echo_duelist":
		marks.append(_intent_aura_mark(Vector2(-18, -25), Vector2(36, 2), Color(0.78, 0.96, 1.0, 0.18 + intensity * 0.10), 0.36))


static func _intent_aura_mark(position: Vector2, size: Vector2, color: Color, rotation: float = 0.0) -> Dictionary:
	return {
		"position": position,
		"size": size,
		"color": color,
		"rotation": rotation,
	}


static func bind_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "prism_jailer":
		return {
			"windup_marker": Color(0.72, 1.0, 0.96, 0.38),
			"warning_line": Color(0.72, 1.0, 0.96, 0.42),
			"warning_wide_line": Color(0.92, 0.78, 1.0, 0.22),
			"warning_burst": Color(0.72, 1.0, 0.96, 0.32),
			"warning_cross": Color(1.0, 0.92, 0.48, 0.30),
			"cast_line": Color(0.72, 1.0, 0.96, 0.58),
			"cast_slash": Color(1.0, 0.92, 0.48, 0.72),
			"cast_burst": Color(0.72, 1.0, 0.96, 0.50),
			"cast_cross": Color(0.92, 0.78, 1.0, 0.38),
			"flash": Color(0.72, 1.0, 0.96, 1.0),
			"text_color": Color(0.78, 1.0, 1.0, 1.0),
			"pull_line": Color(0.72, 1.0, 0.96, 0.36),
			"player_flash": Color(0.72, 1.0, 0.96, 1.0),
			"windup_label": "Prism Bind",
			"windup_log": " refracts a prism chain at your tile. Step aside or shatter the windup.",
			"miss_log": "'s prism chain scatters over empty floor.",
			"guard_log": "Guard catches and scatters the prism chain.",
			"hit_log": " refracts you for ",
			"hit_suffix": " and drags your footing through the lock.",
			"hit_label": "Refracted",
			"pull_label": "Pulled",
		}
	return {
		"windup_marker": Color(0.72, 0.92, 1.0, 0.34),
		"warning_line": Color(0.72, 0.92, 1.0, 0.38),
		"warning_wide_line": Color(0.48, 0.78, 1.0, 0.18),
		"warning_burst": Color(0.72, 0.92, 1.0, 0.30),
		"warning_cross": Color(0.72, 0.92, 1.0, 0.28),
		"cast_line": Color(0.72, 0.92, 1.0, 0.56),
		"cast_slash": Color(0.62, 0.88, 1.0, 0.72),
		"cast_burst": Color(0.72, 0.92, 1.0, 0.46),
		"cast_cross": Color(0.72, 0.92, 1.0, 0.34),
		"flash": Color(0.72, 0.92, 1.0, 1.0),
		"text_color": Color(0.72, 0.92, 1.0, 1.0),
		"pull_line": Color(0.72, 0.92, 1.0, 0.34),
		"player_flash": Color(0.62, 0.90, 1.0, 1.0),
		"windup_label": "Bind",
		"windup_log": " throws a chain at your tile. Step aside or interrupt it.",
		"miss_log": "'s chain scrapes empty floor.",
		"guard_log": "Guard catches and snaps the binding chain.",
		"hit_log": " binds you for ",
		"hit_suffix": " and drags your footing.",
		"hit_label": "Pulled",
		"pull_label": "Pulled",
	}


static func sapper_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "rift_harvester":
		return {
			"windup_marker": Color(1.0, 0.42, 0.16, 0.40),
			"warning_line": Color(1.0, 0.40, 0.14, 0.42),
			"warning_burst": Color(1.0, 0.26, 0.10, 0.38),
			"warning_cross": Color(1.0, 0.78, 0.28, 0.34),
			"warning_slash_a": Color(1.0, 0.40, 0.12, 0.54),
			"warning_slash_b": Color(1.0, 0.78, 0.28, 0.38),
			"cast_line": Color(1.0, 0.46, 0.14, 0.56),
			"cast_burst": Color(1.0, 0.24, 0.10, 0.72),
			"cast_cross": Color(1.0, 0.76, 0.24, 0.46),
			"cast_slash": Color(1.0, 0.48, 0.12, 0.78),
			"spill_line": Color(1.0, 0.62, 0.20, 0.28),
			"spill_burst": Color(1.0, 0.46, 0.16, 0.24),
			"flash": Color(1.0, 0.52, 0.18, 1.0),
			"text_color": Color(1.0, 0.72, 0.30, 1.0),
			"windup_label": "Harvest",
			"windup_log": " hooks the floor for a spreading rift. Move or seal the crack line.",
			"miss_log": "'s harvest rift finds no seam.",
			"cast_log": " harvests the route into fresh cracks.",
			"hit_label": "Harvested",
		}
	return {
		"windup_marker": Color(1.0, 0.50, 0.18, 0.34),
		"warning_line": Color(1.0, 0.50, 0.18, 0.34),
		"warning_burst": Color(1.0, 0.36, 0.12, 0.34),
		"warning_cross": Color(1.0, 0.62, 0.24, 0.30),
		"warning_slash_a": Color(1.0, 0.48, 0.14, 0.46),
		"warning_slash_b": Color(1.0, 0.76, 0.28, 0.32),
		"cast_line": Color(1.0, 0.54, 0.18, 0.46),
		"cast_burst": Color(1.0, 0.30, 0.10, 0.66),
		"cast_cross": Color(1.0, 0.66, 0.26, 0.40),
		"cast_slash": Color(1.0, 0.54, 0.18, 0.70),
		"spill_line": Color(1.0, 0.58, 0.18, 0.24),
		"spill_burst": Color(1.0, 0.72, 0.24, 0.16),
		"flash": Color(1.0, 0.58, 0.24, 1.0),
		"text_color": Color(1.0, 0.62, 0.26, 1.0),
		"windup_label": "Rift",
		"windup_log": " marks the floor for a rift. Step away from the cracked sigil.",
		"miss_log": "'s rift finds no foothold.",
		"cast_log": " fractures the route underfoot.",
		"hit_label": "Cracked",
	}


static func ignite_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "cinder_bastion":
		return {
			"windup_marker": Color(1.0, 0.46, 0.12, 0.42),
			"warning_line": Color(1.0, 0.38, 0.10, 0.44),
			"warning_burst": Color(1.0, 0.24, 0.08, 0.40),
			"warning_cross": Color(1.0, 0.82, 0.28, 0.36),
			"warning_spill": Color(0.92, 0.26, 0.10, 0.24),
			"warning_link": Color(1.0, 0.64, 0.18, 0.26),
			"impact_line": Color(1.0, 0.54, 0.14, 0.56),
			"impact_burst": Color(1.0, 0.28, 0.08, 0.70),
			"impact_spill": Color(1.0, 0.48, 0.12, 0.52),
			"impact_slash": Color(1.0, 0.84, 0.30, 0.72),
			"line_width": 7.0,
			"spill_width": 5.0,
			"flash": Color(1.0, 0.58, 0.18, 1.0),
			"text_color": Color(1.0, 0.76, 0.28, 1.0),
			"windup_label": "Cinder",
			"windup_log": " locks a bastion crossfire. Douse it or leave the marked angles.",
			"miss_log": "'s cinder lock burns out on empty stone.",
			"cast_log": " locks ",
			"cast_suffix": " tiles in cinder fire.",
		}
	if enemy_type == "ember_archon":
		return {
			"windup_marker": Color(1.0, 0.60, 0.12, 0.40),
			"warning_line": Color(1.0, 0.48, 0.12, 0.42),
			"warning_burst": Color(1.0, 0.34, 0.08, 0.38),
			"warning_cross": Color(1.0, 0.72, 0.20, 0.34),
			"warning_spill": Color(1.0, 0.36, 0.08, 0.21),
			"warning_link": Color(1.0, 0.52, 0.12, 0.24),
			"impact_line": Color(1.0, 0.58, 0.16, 0.52),
			"impact_burst": Color(1.0, 0.40, 0.10, 0.66),
			"impact_spill": Color(1.0, 0.48, 0.12, 0.50),
			"impact_slash": Color(1.0, 0.72, 0.24, 0.70),
			"line_width": 7.0,
			"spill_width": 5.0,
			"flash": Color(1.0, 0.70, 0.24, 1.0),
			"text_color": Color(1.0, 0.82, 0.34, 1.0),
			"windup_label": "Archon",
			"windup_log": " crowns a crossfire. Break the rite or leave the burning lanes.",
			"miss_log": "'s crowned crossfire sputters out.",
			"cast_log": " crowns ",
			"cast_suffix": " tiles with archon fire.",
		}
	return {
		"windup_marker": Color(1.0, 0.38, 0.10, 0.34),
		"warning_line": Color(1.0, 0.36, 0.10, 0.34),
		"warning_burst": Color(1.0, 0.28, 0.08, 0.34),
		"warning_cross": Color(1.0, 0.48, 0.14, 0.30),
		"warning_spill": Color(1.0, 0.30, 0.10, 0.17),
		"warning_link": Color(1.0, 0.34, 0.10, 0.18),
		"impact_line": Color(1.0, 0.48, 0.14, 0.42),
		"impact_burst": Color(1.0, 0.34, 0.12, 0.56),
		"impact_spill": Color(1.0, 0.42, 0.12, 0.42),
		"impact_slash": Color(1.0, 0.52, 0.16, 0.62),
		"line_width": 6.0,
		"spill_width": 4.0,
		"flash": Color(1.0, 0.58, 0.20, 1.0),
		"text_color": Color(1.0, 0.62, 0.22, 1.0),
		"windup_label": "Ignite",
		"windup_log": " kindles a crossfire. Leave the marked route.",
		"miss_log": "'s crossfire sputters out.",
		"cast_log": " sets ",
		"cast_suffix": " tiles ablaze.",
	}


static func ignite_area_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "cinder_bastion":
		return {
			"arm_reach": 1,
			"diagonal_spill": true,
			"score_weight": 6,
			"label": "cinder lock",
		}
	if enemy_type == "ember_archon":
		return {
			"arm_reach": 2,
			"diagonal_spill": false,
			"score_weight": 5,
			"label": "crowned crossfire",
		}
	return {
		"arm_reach": 1,
		"diagonal_spill": false,
		"score_weight": 4,
		"label": "crossfire",
	}


static func conduit_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "storm_channeler":
		return {
			"windup_marker": Color(0.46, 1.0, 1.0, 0.42),
			"warning_line": Color(0.48, 1.0, 1.0, 0.42),
			"warning_burst": Color(0.42, 0.92, 1.0, 0.38),
			"warning_cross": Color(1.0, 0.92, 0.44, 0.30),
			"cast_line": Color(0.64, 1.0, 1.0, 0.56),
			"cast_burst": Color(0.52, 0.94, 1.0, 0.62),
			"cast_cross": Color(1.0, 0.92, 0.48, 0.36),
			"text_color": Color(0.76, 1.0, 1.0, 1.0),
			"flash": Color(0.64, 1.0, 1.0, 1.0),
			"line_width": 7.0,
			"spill_width": 4.5,
			"windup_label": "Storm",
			"windup_log": " braids a storm conduit. Ground it or leave the charged cross.",
			"cast_log": " braids a storm conduit.",
		}
	return {
		"windup_marker": Color(0.44, 0.96, 1.0, 0.34),
		"warning_line": Color(0.54, 0.88, 1.0, 0.34),
		"warning_burst": Color(0.54, 0.88, 1.0, 0.30),
		"warning_cross": Color(0.54, 0.88, 1.0, 0.32),
		"cast_line": Color(0.64, 0.96, 1.0, 0.44),
		"cast_burst": Color(0.62, 0.90, 1.0, 0.42),
		"cast_cross": Color(0.72, 1.0, 1.0, 0.26),
		"text_color": Color(0.62, 1.0, 1.0, 1.0),
		"flash": Color(0.54, 0.96, 1.0, 1.0),
		"line_width": 6.0,
		"spill_width": 3.6,
		"windup_label": "Conduit",
		"windup_log": " primes a shock conduit. Leave the marked tile.",
		"cast_log": " lays a crackling conduit.",
	}


static func conduit_area_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "storm_channeler":
		return {
			"spill_chance": 0.88,
			"diagonal_spill": 2,
			"predict_chance": 0.55,
			"windup_move_cooldown": 0.52,
			"windup_attack_cooldown": 0.24,
			"recover_move_cooldown": 0.34,
			"invalid_cooldown_scale": 0.52,
		}
	return {
		"spill_chance": 0.64,
		"diagonal_spill": 0,
		"predict_chance": 0.35,
		"windup_move_cooldown": 0.44,
		"windup_attack_cooldown": 0.20,
		"recover_move_cooldown": 0.28,
		"invalid_cooldown_scale": 0.55,
	}


static func mender_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "glass_mender":
		return {
			"marker": Color(0.72, 1.0, 0.96, 0.42),
			"warning_line": Color(0.72, 1.0, 0.96, 0.42),
			"warning_burst": Color(0.72, 1.0, 0.96, 0.28),
			"warning_cross": Color(1.0, 0.92, 0.48, 0.30),
			"effect_line": Color(0.72, 1.0, 0.96, 0.48),
			"effect_origin": Color(0.72, 1.0, 0.96, 0.38),
			"heal_burst": Color(0.64, 1.0, 0.86, 0.48),
			"armor_burst": Color(0.92, 0.78, 1.0, 0.40),
			"glint": Color(1.0, 0.92, 0.48, 0.34),
			"flash": Color(0.78, 1.0, 0.96, 1.0),
			"text_color": Color(0.82, 1.0, 0.96, 1.0),
			"armor_text_color": Color(0.92, 0.84, 1.0, 1.0),
			"label": "Glass Mend",
			"heal_label": "Glass +",
			"armor_label": "Glass Ward",
			"windup_log": " refracts a glass mend. Break the chant before the pack hardens.",
			"fizzle_log": "'s glass mend finds no ally.",
		}
	return {
		"marker": Color(0.54, 1.0, 0.72, 0.34),
		"warning_line": Color(0.54, 1.0, 0.78, 0.30),
		"warning_burst": Color(0.54, 1.0, 0.72, 0.24),
		"warning_cross": Color(0.72, 1.0, 0.76, 0.18),
		"effect_line": Color(0.54, 1.0, 0.78, 0.36),
		"effect_origin": Color(0.54, 1.0, 0.78, 0.34),
		"heal_burst": Color(0.50, 1.0, 0.70, 0.42),
		"armor_burst": Color(1.0, 0.78, 0.24, 0.38),
		"glint": Color(0.72, 1.0, 0.76, 0.20),
		"flash": Color(0.62, 1.0, 0.78, 1.0),
		"text_color": Color(0.62, 1.0, 0.78, 1.0),
		"armor_text_color": Color(1.0, 0.86, 0.36, 1.0),
		"label": "Mend",
		"heal_label": "Mend +",
		"armor_label": "Guarded",
		"windup_log": " prepares a mend. Interrupt it before the pack recovers.",
		"fizzle_log": "'s mend finds no ally.",
	}


static func support_target_score(support_enemy: Dictionary, ally: Dictionary, distance: int) -> int:
	var support_type := str(support_enemy.get("type", ""))
	var ally_type := str(ally.get("type", ""))
	var ally_role := str(ally.get("role", ""))
	var max_hp := int(ally.get("max_hp", ally.get("hp", 1)))
	var hp := int(ally.get("hp", max_hp))
	var missing_hp: int = maxi(max_hp - hp, 0)
	var support_bonus := int(ally.get("support_armor_bonus", 0))
	var score := 0
	if missing_hp > 0:
		score += 30 + missing_hp * 4
	if support_bonus <= 0:
		score += 12
	elif support_type == "glass_mender" and float(ally.get("support_armor_timer", 0.0)) <= 1.25:
		score += 6

	if support_type == "glass_mender":
		if ally_type == "crystal_warden" or ally_type == "shield_captain" or ally_type == "standard_bearer":
			score += 14
		if ally_type == "gate_mason" or ally_type == "clockwarden" or ally_type == "pike_captain" or ally_type == "rail_duelist":
			score += 8
		match ally_role:
			"sentinel", "warder", "herald", "lancer":
				score += 9
			"duelist", "breaker", "sweeper", "stalker":
				score += 5
	else:
		match ally_role:
			"sentinel", "warder", "heavy", "armored", "charger":
				score += 4

	score -= distance
	return score


static func shadow_step_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "shadow_fencer":
		return {
			"marker": Color(0.74, 0.54, 1.0, 0.40),
			"warning_line": Color(0.74, 0.54, 1.0, 0.42),
			"warning_link": Color(1.0, 0.84, 0.34, 0.24),
			"warning_burst": Color(0.74, 0.54, 1.0, 0.42),
			"warning_cross": Color(1.0, 0.86, 0.42, 0.34),
			"warning_adjacent": Color(0.74, 0.54, 1.0, 0.13),
			"strike_origin": Color(0.58, 0.38, 1.0, 0.42),
			"strike_line": Color(0.78, 0.58, 1.0, 0.62),
			"strike_slash": Color(1.0, 0.82, 0.34, 0.78),
			"strike_burst": Color(0.78, 0.58, 1.0, 0.64),
			"strike_cross": Color(1.0, 0.86, 0.36, 0.34),
			"strike_link": Color(1.0, 0.76, 0.28, 0.30),
			"flash": Color(0.84, 0.66, 1.0, 1.0),
			"text_color": Color(0.92, 0.78, 1.0, 1.0),
			"label": "Fencer",
			"windup_log": " folds into a shadow feint. Pin the step or leave the marked tile.",
			"collapse_log": "'s shadow feint collapses.",
			"miss_log": " appears a half-beat behind your last step.",
		}
	if enemy_type == "vault_skulker":
		return {
			"marker": Color(0.58, 1.0, 0.92, 0.38),
			"warning_line": Color(0.58, 1.0, 0.92, 0.40),
			"warning_link": Color(0.82, 0.70, 1.0, 0.24),
			"warning_burst": Color(0.58, 1.0, 0.92, 0.40),
			"warning_cross": Color(1.0, 0.88, 0.38, 0.32),
			"warning_adjacent": Color(0.58, 1.0, 0.92, 0.12),
			"strike_origin": Color(0.38, 0.86, 1.0, 0.38),
			"strike_line": Color(0.62, 1.0, 0.92, 0.58),
			"strike_slash": Color(0.82, 0.70, 1.0, 0.76),
			"strike_burst": Color(0.58, 1.0, 0.92, 0.58),
			"strike_cross": Color(1.0, 0.88, 0.38, 0.30),
			"strike_link": Color(0.82, 0.70, 1.0, 0.28),
			"flash": Color(0.64, 1.0, 0.92, 1.0),
			"text_color": Color(0.72, 1.0, 0.92, 1.0),
			"label": "Skulk",
			"windup_log": " vanishes into a vaulting shadow. Pin the landing or leave the marked tile.",
			"collapse_log": "'s vaulting shadow collapses.",
			"miss_log": " lands behind your last step.",
		}
	if enemy_type == "mist_dancer":
		return {
			"marker": Color(0.72, 1.0, 0.96, 0.40),
			"warning_line": Color(0.72, 1.0, 0.96, 0.44),
			"warning_link": Color(0.82, 0.70, 1.0, 0.26),
			"warning_burst": Color(0.72, 1.0, 0.96, 0.44),
			"warning_cross": Color(1.0, 0.90, 0.42, 0.34),
			"warning_adjacent": Color(0.72, 1.0, 0.96, 0.14),
			"warning_echo": Color(0.82, 0.70, 1.0, 0.16),
			"strike_origin": Color(0.62, 0.94, 1.0, 0.42),
			"strike_line": Color(0.70, 1.0, 0.96, 0.64),
			"strike_slash": Color(0.90, 0.76, 1.0, 0.80),
			"strike_burst": Color(0.70, 1.0, 0.96, 0.66),
			"strike_cross": Color(1.0, 0.90, 0.42, 0.34),
			"strike_link": Color(0.86, 0.74, 1.0, 0.32),
			"strike_echo": Color(0.72, 1.0, 0.96, 0.18),
			"flash": Color(0.74, 1.0, 0.96, 1.0),
			"text_color": Color(0.78, 1.0, 0.96, 1.0),
			"label": "Mist",
			"warning_width": 7.5,
			"warning_link_width": 4.5,
			"strike_width": 9.5,
			"strike_link_width": 4.5,
			"echo_width": 3.5,
			"echo_lines": true,
			"adjacent_range": 2,
			"shake_duration": 0.050,
			"shake_strength": 1.25,
			"windup_log": " blooms into a mist step. Read the landing or leave the marked veil.",
			"collapse_log": "'s mist step unravels.",
			"miss_log": " blooms through the space you just left.",
		}
	return {
		"marker": Color(0.66, 0.52, 1.0, 0.34),
		"warning_line": Color(0.66, 0.52, 1.0, 0.34),
		"warning_link": Color(1.0, 0.82, 0.34, 0.18),
		"warning_burst": Color(0.66, 0.52, 1.0, 0.36),
		"warning_cross": Color(0.82, 0.74, 1.0, 0.30),
		"warning_adjacent": Color(0.66, 0.52, 1.0, 0.10),
		"strike_origin": Color(0.50, 0.38, 1.0, 0.34),
		"strike_line": Color(0.70, 0.56, 1.0, 0.54),
		"strike_slash": Color(0.70, 0.56, 1.0, 0.78),
		"strike_burst": Color(0.70, 0.56, 1.0, 0.58),
		"strike_cross": Color(1.0, 0.84, 0.34, 0.28),
		"strike_link": Color(1.0, 0.76, 0.28, 0.24),
		"flash": Color(0.76, 0.64, 1.0, 1.0),
		"text_color": Color(0.82, 0.74, 1.0, 1.0),
		"label": "Shadow",
		"windup_log": " slips into a shadow step. Light or leave the marked tile.",
		"collapse_log": "'s shadow step collapses.",
		"miss_log": " appears where you were standing.",
	}


static func can_begin_hex(enemy: Dictionary, distance: int, has_line_of_sight: bool, player_has_power: bool) -> bool:
	if str(enemy.get("role", "")) != ROLE_HEXBINDER:
		return false
	if bool(enemy.get("hex_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	var hex_range := int(enemy.get("hex_range", 0))
	if hex_range <= 0 or distance < HEX_MIN_RANGE or distance > hex_range:
		return false
	if not has_line_of_sight:
		return false
	if not player_has_power and distance > HEX_MIN_RANGE:
		return false
	return true


static func hex_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(1.0, 0.52, 0.86, 0.34),
		"warning_line": Color(1.0, 0.52, 0.88, 0.36),
		"warning_return_line": Color(1.0, 0.86, 0.34, 0.18),
		"warning_burst": Color(1.0, 0.44, 0.84, 0.32),
		"warning_cross": Color(1.0, 0.62, 0.92, 0.30),
		"warning_spill": Color(1.0, 0.48, 0.88, 0.10),
		"warning_line_width": 6.0,
		"warning_return_width": 4.0,
		"cast_line": Color(1.0, 0.58, 0.92, 0.48),
		"cast_slash": Color(1.0, 0.52, 0.86, 0.58),
		"cast_burst": Color(1.0, 0.42, 0.82, 0.52),
		"cast_cross": Color(1.0, 0.74, 0.96, 0.34),
		"cast_line_width": 7.0,
		"flash": Color(1.0, 0.58, 0.92, 1.0),
		"text_color": Color(1.0, 0.66, 0.94, 1.0),
		"windup_label": "Hex",
		"windup_log": " marks your stance. Move or Guard before the hex closes.",
		"miss_label": "Miss",
		"miss_text_color": Color(1.0, 0.68, 0.94, 1.0),
		"miss_log": "'s hex collapses over empty floor.",
		"guarded_label": "Guarded",
		"guard_text_color": Color(1.0, 0.74, 0.94, 1.0),
		"guard_burst": Color(1.0, 0.62, 0.92, 0.40),
		"guarded_log": "Guard catches the hex before it binds your stance.",
		"hit_label": "Hexed",
		"hit_log": " breaks your stored rhythm with a hex.",
		"player_flash": Color(1.0, 0.52, 0.90, 1.0),
		"player_burst": Color(1.0, 0.52, 0.90, 0.46),
		"damage_text_color": Color(1.0, 0.58, 0.92, 1.0),
		"windup_attack_cooldown": 0.20,
		"recovery_move_cooldown": 0.28,
		"shake_time": 0.035,
		"shake_strength": 0.75,
	}
	if enemy_type == "hexbinder":
		profile["warning_spill"] = Color(0.92, 0.78, 1.0, 0.11)
		profile["cast_cross"] = Color(1.0, 0.86, 0.34, 0.34)
	return profile


static func hex_pressure_score(player_momentum: int, player_combo: int, edge_charges: int, arc_charge: int, guard_timer: float) -> int:
	var score := 0
	if player_momentum > 0:
		score += 1
	if player_combo > 0:
		score += 1
	if edge_charges > 0:
		score += 1
	if arc_charge > 0:
		score += 1
	if guard_timer > 0.0:
		score += 1
	return score


static func can_begin_sentinel_brace(enemy: Dictionary, distance: int, nearby_allies: int) -> bool:
	if str(enemy.get("role", "")) != ROLE_SENTINEL:
		return false
	if bool(enemy.get("brace_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	var brace_range := int(enemy.get("brace_range", 0))
	if brace_range <= 0:
		return false
	return distance <= brace_range + 1 or nearby_allies > 0


static func can_begin_oracle(enemy: Dictionary, distance: int, has_line_of_sight: bool, player_pressure: int) -> bool:
	if str(enemy.get("role", "")) != ROLE_ORACLE:
		return false
	if bool(enemy.get("oracle_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	var oracle_range := int(enemy.get("oracle_range", 0))
	if oracle_range <= 0 or distance < 2 or distance > oracle_range:
		return false
	if not has_line_of_sight:
		return false
	return player_pressure > 0 or distance <= 3


static func can_begin_rune(enemy: Dictionary, distance: int, has_pressure: bool, active_rune_count: int) -> bool:
	if str(enemy.get("role", "")) != ROLE_RUNESMITH:
		return false
	if bool(enemy.get("rune_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	if distance > int(enemy.get("awareness", 8)):
		return false
	var rune_range := int(enemy.get("rune_range", 0))
	if rune_range <= 0:
		return false
	if active_rune_count >= int(enemy.get("rune_limit", 4)):
		return false
	return has_pressure


static func rune_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(1.0, 0.24, 0.14, 0.34),
		"warning_line": Color(1.0, 0.24, 0.14, 0.46),
		"warning_cross": Color(1.0, 0.24, 0.14, 0.30),
		"warning_burst": Color(1.0, 0.30, 0.16, 0.30),
		"warning_line_width": 6.0,
		"cast_line": Color(1.0, 0.24, 0.14, 0.42),
		"cast_line_width": 7.0,
		"seal_wave": Color(1.0, 0.24, 0.14, 0.44),
		"seal_burst": Color(1.0, 0.24, 0.14, 0.46),
		"seal_warning": Color(1.0, 0.18, 0.12, 0.76),
		"seal_cross": Color(1.0, 0.26, 0.16, 0.34),
		"seal_modulate_high": Color(1.0, 0.44, 0.26, 1.0),
		"seal_modulate_low": Color(1.0, 0.22, 0.16, 0.92),
		"aura_color": Color(1.0, 0.18, 0.12, 1.0),
		"flash": Color(1.0, 0.40, 0.22, 1.0),
		"cast_flash": Color(1.0, 0.42, 0.22, 1.0),
		"text_color": Color(1.0, 0.44, 0.24, 1.0),
		"fizzle_text_color": Color(1.0, 0.54, 0.32, 1.0),
		"windup_label": "Rune",
		"windup_log": " starts carving a rune seal. Interrupt it or prepare a Seal Charm.",
		"fizzle_label": "Fizzled",
		"fizzle_log": "'s rune has no clean floor to bite.",
		"seal_label": "Seal",
		"seal_log": " carves a rune seal into the room.",
		"windup_attack_cooldown": 0.20,
		"recovery_move_cooldown": 0.30,
	}
	if enemy_type == "runesmith":
		profile["warning_cross"] = Color(1.0, 0.92, 0.48, 0.32)
		profile["seal_cross"] = Color(1.0, 0.92, 0.48, 0.26)
	return profile


static func can_begin_siphon(enemy: Dictionary, distance: int, has_pressure: bool, player_siphon_value: int, allow_empty_probe: bool) -> bool:
	if str(enemy.get("role", "")) != ROLE_SIPHONER:
		return false
	if bool(enemy.get("siphon_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	if distance > int(enemy.get("awareness", 8)):
		return false
	var siphon_range := int(enemy.get("siphon_range", 0))
	if siphon_range <= 0 or distance > siphon_range:
		return false
	if not has_pressure:
		return false
	return player_siphon_value > 0 or allow_empty_probe


static func can_begin_summon(enemy: Dictionary, distance: int, has_pressure: bool, current_summoned_count: int) -> bool:
	if str(enemy.get("role", "")) != ROLE_SUMMONER:
		return false
	if bool(enemy.get("summon_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	if distance > int(enemy.get("awareness", 8)):
		return false
	var summon_range := int(enemy.get("summon_range", 0))
	if summon_range <= 0 or distance > summon_range:
		return false
	var summon_limit := maxi(1, int(enemy.get("summon_limit", 4)))
	if current_summoned_count >= summon_limit:
		return false
	return has_pressure


static func summon_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(0.74, 0.92, 1.0, 0.34),
		"warning_line": Color(0.72, 0.94, 1.0, 0.36),
		"warning_burst": Color(0.72, 0.94, 1.0, 0.34),
		"warning_cross": Color(0.84, 1.0, 0.96, 0.30),
		"warning_spill": Color(0.72, 0.94, 1.0, 0.13),
		"warning_line_width": 6.0,
		"cast_origin_burst": Color(0.72, 0.94, 1.0, 0.44),
		"cast_line": Color(0.72, 0.94, 1.0, 0.46),
		"cast_target_burst": Color(0.72, 0.94, 1.0, 0.60),
		"cast_cross": Color(0.84, 1.0, 0.96, 0.36),
		"cast_spawn_line": Color(0.72, 1.0, 0.92, 0.26),
		"cast_spawn_burst": Color(0.70, 0.92, 1.0, 0.42),
		"cast_line_width": 7.0,
		"cast_spawn_line_width": 4.0,
		"flash": Color(0.74, 0.92, 1.0, 1.0),
		"shade_flash": Color(0.76, 0.94, 1.0, 1.0),
		"shade_burst": Color(0.70, 0.92, 1.0, 0.48),
		"text_color": Color(0.82, 0.98, 1.0, 1.0),
		"windup_label": "Rite",
		"windup_log": " starts a bone rite. Salt or interrupt it before shades rise.",
		"bound_label": "Bound",
		"fizzle_label": "Fizzled",
		"fizzle_log": "'s bone rite finds no space.",
		"spawn_log_prefix": " calls ",
		"spawn_log_suffix": " into the room.",
		"windup_attack_cooldown": 0.20,
		"recovery_move_cooldown": 0.30,
		"shake_time": 0.045,
		"shake_strength": 1.1,
	}
	if enemy_type == "bonecaller":
		profile["warning_cross"] = Color(0.62, 1.0, 0.86, 0.32)
		profile["cast_spawn_line"] = Color(0.62, 1.0, 0.86, 0.30)
	return profile


static func siphon_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(0.86, 1.0, 0.62, 0.34),
		"warning_line": Color(0.86, 1.0, 0.58, 0.34),
		"warning_return_line": Color(1.0, 0.90, 0.34, 0.18),
		"warning_burst": Color(0.86, 1.0, 0.58, 0.30),
		"warning_cross": Color(0.92, 1.0, 0.66, 0.26),
		"warning_spill": Color(0.86, 1.0, 0.58, 0.10),
		"warning_line_width": 6.0,
		"warning_return_width": 4.0,
		"cast_target_burst": Color(0.86, 1.0, 0.58, 0.54),
		"cast_origin_burst": Color(0.82, 1.0, 0.62, 0.46),
		"cast_line": Color(0.86, 1.0, 0.58, 0.52),
		"cast_slash": Color(1.0, 0.90, 0.34, 0.64),
		"cast_cross": Color(0.92, 1.0, 0.66, 0.32),
		"cast_spill_line": Color(0.86, 1.0, 0.58, 0.14),
		"cast_line_width": 8.0,
		"cast_spill_width": 3.0,
		"flash": Color(0.82, 1.0, 0.62, 1.0),
		"text_color": Color(0.88, 1.0, 0.68, 1.0),
		"windup_label": "Siphon",
		"windup_log": " starts draining your stored power. Break it or use an Aegis Shard.",
		"faded_label": "Faded",
		"faded_text_color": Color(0.80, 0.92, 0.64, 1.0),
		"aegis_label": "Aegis +1",
		"aegis_burst": Color(0.82, 1.0, 0.62, 0.34),
		"drain_label_prefix": "Drained ",
		"drain_burst": Color(0.82, 1.0, 0.62, 0.36),
		"windup_attack_cooldown": 0.20,
		"recovery_move_cooldown": 0.32,
		"shake_time": 0.050,
		"shake_strength": 1.25,
	}
	if enemy_type == "siphoner":
		profile["warning_spill"] = Color(0.62, 1.0, 0.86, 0.11)
		profile["cast_spill_line"] = Color(0.62, 1.0, 0.86, 0.16)
	return profile


static func oracle_visual_profile(enemy_type: String) -> Dictionary:
	var profile := {
		"windup_marker": Color(0.88, 0.78, 1.0, 0.34),
		"warning_line": Color(0.90, 0.78, 1.0, 0.36),
		"warning_return_line": Color(0.62, 1.0, 0.86, 0.20),
		"warning_burst": Color(0.88, 0.74, 1.0, 0.30),
		"warning_cross": Color(0.92, 0.84, 1.0, 0.30),
		"warning_spill": Color(0.62, 1.0, 0.86, 0.10),
		"warning_line_width": 6.0,
		"warning_return_width": 4.0,
		"cast_line": Color(0.92, 0.78, 1.0, 0.50),
		"cast_slash": Color(0.88, 0.74, 1.0, 0.58),
		"cast_burst": Color(0.88, 0.76, 1.0, 0.48),
		"cast_cross": Color(0.62, 1.0, 0.86, 0.32),
		"cast_line_width": 8.0,
		"flash": Color(0.92, 0.78, 1.0, 1.0),
		"text_color": Color(0.94, 0.84, 1.0, 1.0),
		"windup_label": "Oath",
		"windup_log": " reads your next rhythm. Break it, Guard, or change tempo.",
		"miss_label": "Miss",
		"miss_log": "'s oath binds empty floor.",
		"guarded_label": "Guarded",
		"guarded_log": "Guard breaks the oath before it catches your rhythm.",
		"hit_label": "Oathbound",
		"hit_log": " burdens your action rhythm. Interrupt future oaths for tempo.",
		"player_flash": Color(0.88, 0.76, 1.0, 1.0),
		"player_burst": Color(0.88, 0.76, 1.0, 0.44),
		"player_cross": Color(0.62, 1.0, 0.86, 0.28),
		"guard_burst": Color(0.88, 0.82, 1.0, 0.42),
		"guard_text_color": Color(0.94, 0.86, 1.0, 1.0),
		"miss_text_color": Color(0.92, 0.82, 1.0, 1.0),
		"windup_attack_cooldown": 0.20,
		"recovery_move_cooldown": 0.28,
		"shake_time": 0.025,
		"shake_strength": 0.55,
	}
	if enemy_type == "oath_archon":
		profile["windup_marker"] = Color(1.0, 0.86, 0.46, 0.38)
		profile["warning_line"] = Color(1.0, 0.86, 0.46, 0.42)
		profile["warning_return_line"] = Color(0.92, 0.78, 1.0, 0.24)
		profile["warning_burst"] = Color(1.0, 0.84, 0.42, 0.34)
		profile["warning_cross"] = Color(0.62, 1.0, 0.86, 0.32)
		profile["warning_spill"] = Color(1.0, 0.86, 0.46, 0.13)
		profile["cast_line"] = Color(1.0, 0.86, 0.46, 0.58)
		profile["cast_slash"] = Color(0.92, 0.78, 1.0, 0.66)
		profile["cast_burst"] = Color(1.0, 0.84, 0.42, 0.56)
		profile["cast_cross"] = Color(0.62, 1.0, 0.86, 0.38)
		profile["flash"] = Color(1.0, 0.88, 0.52, 1.0)
		profile["text_color"] = Color(1.0, 0.92, 0.58, 1.0)
		profile["windup_label"] = "Archon Oath"
		profile["windup_log"] = " crowns your next rhythm with an oath. Guard it or break the rite."
		profile["miss_log"] = "'s crowned oath lands on empty floor."
		profile["guarded_log"] = "Guard scatters the crowned oath before it binds."
		profile["hit_label"] = "Crowned"
		profile["hit_log"] = " crowns your tempo with a slowing oath."
		profile["player_flash"] = Color(1.0, 0.84, 0.46, 1.0)
		profile["player_burst"] = Color(1.0, 0.84, 0.42, 0.48)
		profile["player_cross"] = Color(0.92, 0.78, 1.0, 0.34)
		profile["guard_burst"] = Color(1.0, 0.88, 0.52, 0.44)
		profile["shake_time"] = 0.035
		profile["shake_strength"] = 0.70
	return profile


static func can_begin_time_lock(enemy: Dictionary, distance: int, can_apply_pressure: bool) -> bool:
	if str(enemy.get("role", "")) != ROLE_TIMEKEEPER:
		return false
	if bool(enemy.get("time_windup", false)):
		return false
	if float(enemy.get("attack_cooldown", 0.0)) > 0.0:
		return false
	var time_range := int(enemy.get("time_range", 0))
	if time_range <= 0 or distance <= 1 or distance > time_range:
		return false
	return can_apply_pressure


static func aim_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "line_watcher":
		return {
			"windup_marker": Color(1.0, 0.82, 0.28, 0.38),
			"warning_line": Color(1.0, 0.84, 0.30, 0.48),
			"warning_wide_line": Color(0.62, 1.0, 0.88, 0.20),
			"warning_burst": Color(1.0, 0.80, 0.26, 0.34),
			"warning_cross": Color(0.62, 1.0, 0.88, 0.30),
			"shot_line": Color(1.0, 0.86, 0.34, 0.62),
			"shot_slash": Color(0.62, 1.0, 0.88, 0.72),
			"shot_burst": Color(1.0, 0.82, 0.28, 0.56),
			"text_color": Color(1.0, 0.88, 0.42, 1.0),
			"windup_label": "Line",
			"miss_label": "Line split",
			"windup_log": " threads a measured line through the room. Break sight or answer with a sigil.",
			"miss_log": "'s line shot splits the marked floor.",
			"hit_log": " lands a line shot for ",
		}
	if enemy_type == "deadeye":
		return {
			"windup_marker": Color(0.36, 0.86, 1.0, 0.42),
			"warning_line": Color(0.36, 0.86, 1.0, 0.52),
			"warning_wide_line": Color(1.0, 0.88, 0.34, 0.24),
			"warning_burst": Color(0.38, 0.88, 1.0, 0.38),
			"warning_cross": Color(1.0, 0.88, 0.34, 0.34),
			"shot_line": Color(0.48, 0.94, 1.0, 0.66),
			"shot_slash": Color(1.0, 0.88, 0.34, 0.78),
			"shot_burst": Color(0.48, 0.94, 1.0, 0.62),
			"text_color": Color(0.64, 0.96, 1.0, 1.0),
			"windup_label": "Deadeye",
			"miss_label": "Split floor",
			"windup_log": " draws a killing bead on your current tile. Break line or lunge in.",
			"miss_log": "'s deadeye shot splits the marked floor.",
			"hit_log": " lands a deadeye shot for ",
		}
	return {
		"windup_marker": Color(0.54, 0.88, 1.0, 0.34),
		"warning_line": Color(0.54, 0.88, 1.0, 0.42),
		"warning_wide_line": Color(0.72, 0.96, 1.0, 0.22),
		"warning_burst": Color(0.54, 0.88, 1.0, 0.30),
		"warning_cross": Color(0.54, 0.88, 1.0, 0.32),
		"shot_line": Color(0.78, 0.98, 1.0, 0.58),
		"shot_slash": Color(0.62, 0.92, 1.0, 0.76),
		"shot_burst": Color(0.62, 0.92, 1.0, 0.52),
		"text_color": Color(0.66, 0.94, 1.0, 1.0),
		"windup_label": "Aim",
		"miss_label": "Miss",
		"windup_log": " marks your current tile. Move before the shot lands.",
		"miss_log": "'s shot hits the marked floor.",
		"hit_log": " lands an aimed shot for ",
	}


static func lance_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "prism_lancer":
		return {
			"windup_marker": Color(0.72, 1.0, 0.96, 0.44),
			"warning_line": Color(0.72, 1.0, 0.96, 0.56),
			"warning_wide_line": Color(1.0, 0.86, 0.34, 0.24),
			"warning_burst": Color(0.92, 0.78, 1.0, 0.38),
			"warning_cross": Color(1.0, 0.90, 0.42, 0.32),
			"warning_width": 6.8,
			"warning_wide_width": 12.5,
			"thrust_line": Color(0.72, 1.0, 0.96, 0.72),
			"thrust_slash": Color(1.0, 0.86, 0.34, 0.76),
			"thrust_burst": Color(0.92, 0.78, 1.0, 0.58),
			"thrust_width": 10.0,
			"text_color": Color(0.78, 1.0, 0.96, 1.0),
			"windup_label": "Prism",
			"miss_label": "Refract",
			"windup_log": " refracts a lance lane. Guard, sidestep, or answer with Q.",
			"miss_log": "'s prism lance scatters across the marked lane.",
			"hit_log": " drives a prism lance for ",
		}
	if enemy_type == "gate_lancer":
		return {
			"windup_marker": Color(1.0, 0.84, 0.30, 0.48),
			"warning_line": Color(1.0, 0.82, 0.28, 0.58),
			"warning_wide_line": Color(0.62, 1.0, 0.88, 0.28),
			"warning_burst": Color(1.0, 0.70, 0.22, 0.42),
			"warning_cross": Color(0.62, 1.0, 0.88, 0.36),
			"warning_width": 7.0,
			"warning_wide_width": 13.0,
			"thrust_line": Color(1.0, 0.84, 0.30, 0.72),
			"thrust_slash": Color(0.62, 1.0, 0.88, 0.76),
			"thrust_burst": Color(1.0, 0.68, 0.18, 0.62),
			"thrust_width": 10.5,
			"text_color": Color(1.0, 0.90, 0.42, 1.0),
			"windup_label": "Gate",
			"miss_label": "Gate split",
			"windup_log": " pins a gate lane. Sidestep, Guard, or break it with a thrust read.",
			"miss_log": "'s gate lance splits the marked lane.",
			"hit_log": " drives a gate lance for ",
		}
	if enemy_type == "pike_captain":
		return {
			"windup_marker": Color(1.0, 0.76, 0.24, 0.44),
			"warning_line": Color(1.0, 0.78, 0.24, 0.54),
			"warning_wide_line": Color(0.68, 1.0, 0.90, 0.24),
			"warning_burst": Color(1.0, 0.74, 0.22, 0.38),
			"warning_cross": Color(0.68, 1.0, 0.90, 0.32),
			"warning_width": 6.5,
			"warning_wide_width": 12.0,
			"thrust_line": Color(1.0, 0.82, 0.28, 0.68),
			"thrust_slash": Color(0.68, 1.0, 0.90, 0.72),
			"thrust_burst": Color(1.0, 0.74, 0.24, 0.58),
			"thrust_width": 10.0,
			"text_color": Color(1.0, 0.86, 0.38, 1.0),
			"windup_label": "Pike",
			"miss_label": "Lane split",
			"windup_log": " locks a captain's pike lane. Sidestep, Guard, or answer with Q.",
			"miss_log": "'s pike thrust carves the marked lane.",
			"hit_log": " drives a pike lane for ",
		}
	return {
		"windup_marker": Color(1.0, 0.78, 0.24, 0.34),
		"warning_line": Color(1.0, 0.78, 0.24, 0.42),
		"warning_wide_line": Color(1.0, 0.32, 0.14, 0.18),
		"warning_burst": Color(1.0, 0.74, 0.24, 0.28),
		"warning_cross": Color(1.0, 0.78, 0.24, 0.28),
		"warning_width": 5.0,
		"warning_wide_width": 9.0,
		"thrust_line": Color(1.0, 0.82, 0.28, 0.58),
		"thrust_slash": Color(1.0, 0.70, 0.22, 0.78),
		"thrust_burst": Color(1.0, 0.70, 0.22, 0.48),
		"thrust_width": 8.0,
		"text_color": Color(1.0, 0.82, 0.34, 1.0),
		"windup_label": "Lance",
		"miss_label": "Miss",
		"windup_log": " sets a lane thrust. Step aside or interrupt.",
		"miss_log": "'s lane thrust cuts empty floor.",
		"hit_log": " lands a lane thrust for ",
	}


static func lance_refract_profile(enemy_type: String) -> Dictionary:
	if enemy_type != "prism_lancer":
		return {}
	return {
		"active": true,
		"side_steps": [1],
		"warning_side_line": Color(0.72, 1.0, 0.96, 0.24),
		"warning_side_width": 4.0,
		"warning_side_burst": Color(0.92, 0.78, 1.0, 0.18),
		"warning_side_cross": Color(1.0, 0.88, 0.36, 0.16),
		"thrust_side_line": Color(0.72, 1.0, 0.96, 0.36),
		"thrust_side_width": 5.0,
		"thrust_side_burst": Color(0.92, 0.78, 1.0, 0.34),
		"text_color": Color(0.78, 1.0, 0.96, 1.0),
		"hit_label": "Refract",
		"damage_delta": -1,
		"min_damage": 1,
		"barrier_log": "Barrier catches the refracted lance.",
		"hit_log": " catches you in the refracted lance for ",
	}


static func sweep_visual_profile(enemy_type: String = "", sweep_range: int = 1) -> Dictionary:
	var profile := {
		"warning_center_burst": Color(1.0, 0.58, 0.18, 0.34),
		"warning_cell_burst": Color(1.0, 0.66, 0.20, 0.24),
		"warning_line": Color(1.0, 0.54, 0.16, 0.28),
		"warning_width": 5.0,
		"windup_marker": Color(1.0, 0.74, 0.24, 0.30),
		"windup_flash": Color(1.0, 0.70, 0.24, 1.0),
		"text_color": Color(1.0, 0.72, 0.24, 1.0),
		"windup_label": "Sweep",
		"windup_log": " winds up a close sweep.",
		"windup_move_cooldown": 0.40,
		"windup_attack_cooldown": 0.20,
		"impact_center_burst": Color(1.0, 0.62, 0.20, 0.54),
		"impact_axis_line": Color(1.0, 0.62, 0.20, 0.46),
		"impact_axis_width": 8.0,
		"impact_cell_burst": Color(1.0, 0.74, 0.24, 0.34),
		"impact_flash": Color(1.0, 0.66, 0.24, 1.0),
		"hit_slash": Color(1.0, 0.54, 0.18, 0.74),
		"hit_text_color": Color(1.0, 0.44, 0.24, 1.0),
		"miss_color": Color(0.92, 0.74, 0.42, 1.0),
		"miss_label": "Miss",
		"hit_log": " catches you in a sweep for ",
		"barrier_log": "Barrier catches the sweeping blade.",
		"recovery_move_cooldown": 0.24,
		"shake_time": 0.055,
		"shake_strength": 1.5,
	}
	if enemy_type == "sweeper" and sweep_range > 1:
		profile["warning_width"] = 5.6
		profile["impact_axis_width"] = 8.8
	return profile


static func duel_visual_profile(enemy_type: String = "") -> Dictionary:
	var profile := {
		"windup_marker": Color(0.74, 0.96, 1.0, 0.34),
		"warning_line": Color(0.70, 0.96, 1.0, 0.46),
		"warning_width": 5.0,
		"warning_wide_line": Color(1.0, 0.86, 0.34, 0.18),
		"warning_wide_width": 9.0,
		"warning_burst": Color(0.64, 0.92, 1.0, 0.28),
		"warning_cross": Color(0.78, 0.96, 1.0, 0.28),
		"flash": Color(0.72, 0.96, 1.0, 1.0),
		"text_color": Color(0.76, 0.98, 1.0, 1.0),
		"windup_label": "Feint",
		"windup_log": " marks your tile for a duelist thrust.",
		"thrust_line": Color(0.82, 0.98, 1.0, 0.56),
		"thrust_width": 7.0,
		"thrust_slash": Color(0.62, 0.92, 1.0, 0.74),
		"thrust_burst": Color(0.62, 0.92, 1.0, 0.46),
		"miss_text_color": Color(0.74, 0.92, 1.0, 1.0),
		"miss_flash": Color(0.72, 0.86, 1.0, 1.0),
		"player_flash": Color(0.58, 0.88, 1.0, 1.0),
		"hit_text_color": Color(0.66, 0.94, 1.0, 1.0),
		"barrier_log": "Barrier catches the duelist thrust.",
		"hit_log": " lands a duelist thrust for ",
	}
	if enemy_type == "combo_wraith":
		profile["windup_marker"] = Color(1.0, 0.82, 0.28, 0.38)
		profile["warning_line"] = Color(1.0, 0.78, 0.24, 0.52)
		profile["warning_width"] = 6.0
		profile["warning_wide_line"] = Color(0.62, 1.0, 0.86, 0.22)
		profile["warning_wide_width"] = 10.0
		profile["warning_burst"] = Color(1.0, 0.78, 0.24, 0.34)
		profile["warning_cross"] = Color(0.62, 1.0, 0.86, 0.32)
		profile["flash"] = Color(1.0, 0.84, 0.34, 1.0)
		profile["text_color"] = Color(1.0, 0.88, 0.42, 1.0)
		profile["windup_label"] = "Combo Cut"
		profile["windup_log"] = " reads your combo beat. Break the mark or change position."
		profile["thrust_line"] = Color(1.0, 0.82, 0.28, 0.62)
		profile["thrust_width"] = 8.0
		profile["thrust_slash"] = Color(1.0, 0.74, 0.22, 0.82)
		profile["thrust_burst"] = Color(0.62, 1.0, 0.86, 0.50)
		profile["miss_text_color"] = Color(1.0, 0.88, 0.42, 1.0)
		profile["miss_flash"] = Color(1.0, 0.80, 0.34, 1.0)
		profile["player_flash"] = Color(1.0, 0.76, 0.24, 1.0)
		profile["hit_text_color"] = Color(1.0, 0.84, 0.30, 1.0)
		profile["barrier_log"] = "Barrier catches the combo cut."
		profile["hit_log"] = " cuts your combo rhythm for "
	return profile


static func duel_hit_resolution_profile(enemy_type: String, player_combo: int, player_momentum: int, player_edge_charges: int) -> Dictionary:
	if enemy_type != "combo_wraith":
		return {}
	var has_combo := player_combo > 0
	var has_momentum := player_momentum > 0
	var has_edge := player_edge_charges > 0
	if not has_combo and not has_momentum and not has_edge:
		return {}

	var bonus_damage := 1 if has_combo else 0
	if player_combo >= 3:
		bonus_damage += 1
	elif has_momentum and not has_combo:
		bonus_damage += 1

	return {
		"bonus_damage": bonus_damage,
		"combo_drain": mini(player_combo, 2 if player_combo >= 3 else 1),
		"momentum_drain": 1 if has_momentum else 0,
		"edge_drain": 1 if has_edge and (player_combo >= 2 or not has_combo) else 0,
		"label": "Combo broken" if has_combo else ("Tempo cut" if has_momentum else "Edge cut"),
		"text_color": Color(1.0, 0.84, 0.30, 1.0) if has_combo else Color(0.68, 1.0, 0.90, 1.0),
		"burst_color": Color(1.0, 0.72, 0.22, 0.36) if has_combo else Color(0.62, 1.0, 0.86, 0.32),
		"log": "Combo Wraith shreds your stored rhythm.",
	}


static func enemy_special_hit_aftermath_profile(role: String, enemy_type: String, intent_key: String, room_combo_profile: Dictionary = {}) -> Dictionary:
	var profile := {
		"active": false,
		"label": "",
		"log": "",
		"slow_duration": 0.0,
		"player_step_delay": 0.0,
		"cooldown_delays": {},
		"combo_drain": 0,
		"momentum_drain": 0,
		"edge_drain": 0,
		"intensity": 1.0,
	}
	match enemy_type:
		"blade_dancer":
			if intent_key == "sweep_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Blade tempo",
					"log": " keeps your guard late with blade tempo.",
					"slow_duration": 0.45 if intent_key == "close_attack" else 0.62,
					"cooldown_delays": {"guard": 0.32, "whirl": 0.20, "riposte": 0.18},
				}, true)
		"echo_duelist":
			if intent_key == "duel_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Echo break",
					"log": " breaks your rhythm with an echo cut.",
					"slow_duration": 0.38,
					"combo_drain": 2,
					"momentum_drain": 1,
					"cooldown_delays": {"guard": 0.24, "feint": 0.22},
				}, true)
		"combo_wraith":
			if intent_key == "duel_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Rhythm shredded",
					"log": " leaves your next counter a beat behind.",
					"slow_duration": 0.35,
					"cooldown_delays": {"guard": 0.28, "riposte": 0.24},
				}, true)
		"rail_duelist":
			if intent_key == "duel_windup" or intent_key == "lance_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Rail pinned",
					"log": " pins your footwork to the lane.",
					"slow_duration": 0.48,
					"player_step_delay": 0.10,
					"cooldown_delays": {"dash": 0.42, "backstep": 0.32, "vault": 0.24},
				}, true)
		"pike_captain":
			if intent_key == "lance_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Pike pinned",
					"log": " pins your line with a pike haft.",
					"slow_duration": 0.52,
					"cooldown_delays": {"dash": 0.32, "guard": 0.26, "sunder": 0.18},
				}, true)
		"prism_lancer":
			if intent_key == "lance_windup":
				profile.merge({
					"active": true,
					"label": "Prism split",
					"log": " refracts your focus after the lance hit.",
					"slow_duration": 0.34,
					"cooldown_delays": {"focus": 0.42, "rune_cleave": 0.28},
				}, true)
		"line_watcher":
			if intent_key == "aim_windup" or intent_key == "lance_windup":
				profile.merge({
					"active": true,
					"label": "Line pinned",
					"log": " pins your route with a watcher line.",
					"slow_duration": 0.42,
					"player_step_delay": 0.08,
					"cooldown_delays": {"dash": 0.34, "focus": 0.26},
				}, true)
		"deadeye":
			if intent_key == "aim_windup":
				profile.merge({
					"active": true,
					"label": "Marked",
					"log": " leaves a mark that slows your next answer.",
					"player_step_delay": 0.14,
					"cooldown_delays": {"focus": 0.50, "guard": 0.38, "backstep": 0.20},
				}, true)
		"shadow_fencer":
			if intent_key == "duel_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Shadow snag",
					"log": " snags your retreat angle.",
					"slow_duration": 0.36,
					"cooldown_delays": {"backstep": 0.38, "feint": 0.26},
				}, true)
		"vault_skulker":
			if intent_key == "duel_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Vault snag",
					"log": " clips your vault timing.",
					"cooldown_delays": {"vault": 0.44, "backstep": 0.22},
					"edge_drain": 1,
				}, true)
		"mist_dancer":
			if intent_key == "duel_windup" or intent_key == "close_attack":
				profile.merge({
					"active": true,
					"label": "Mist snag",
					"log": " fogs your next reposition.",
					"slow_duration": 0.40,
					"cooldown_delays": {"dash": 0.24, "feint": 0.34},
				}, true)
	if not bool(profile.get("active", false)) and role == "marksman" and intent_key == "aim_windup":
		profile.merge({
			"active": true,
			"label": "Sighted",
			"log": " keeps you sighted for a breath.",
			"player_step_delay": 0.08,
			"cooldown_delays": {"focus": 0.24},
			"intensity": 0.78,
		}, true)
	if not bool(profile.get("active", false)):
		return {}
	_apply_room_combo_special_hit_overlay(profile, room_combo_profile)
	return profile


static func _apply_room_combo_special_hit_overlay(profile: Dictionary, room_combo_profile: Dictionary) -> void:
	if room_combo_profile.is_empty():
		return
	var severity := int(room_combo_profile.get("severity", 0))
	if severity <= 0:
		return
	var combo_tag := str(room_combo_profile.get("dominant_tag", ""))
	var scale := clampf(float(severity) * 0.05, 0.05, 0.22)
	profile["intensity"] = float(profile.get("intensity", 1.0)) + scale
	var cooldown_delays: Dictionary = profile.get("cooldown_delays", {})
	match combo_tag:
		"lane", "aim":
			cooldown_delays["dash"] = float(cooldown_delays.get("dash", 0.0)) + 0.08 + scale
			cooldown_delays["focus"] = float(cooldown_delays.get("focus", 0.0)) + 0.06 + scale * 0.70
		"burst", "sweep":
			cooldown_delays["guard"] = float(cooldown_delays.get("guard", 0.0)) + 0.08 + scale
			cooldown_delays["whirl"] = float(cooldown_delays.get("whirl", 0.0)) + 0.06 + scale * 0.65
		"shadow", "mobility":
			cooldown_delays["backstep"] = float(cooldown_delays.get("backstep", 0.0)) + 0.08 + scale
			cooldown_delays["vault"] = float(cooldown_delays.get("vault", 0.0)) + 0.05 + scale * 0.70
		"combo", "duel":
			profile["combo_drain"] = maxi(int(profile.get("combo_drain", 0)), mini(2, severity))
			cooldown_delays["riposte"] = float(cooldown_delays.get("riposte", 0.0)) + 0.06 + scale * 0.70
	if not cooldown_delays.is_empty():
		profile["cooldown_delays"] = cooldown_delays


static func break_visual_profile() -> Dictionary:
	return {
		"warning_line": Color(1.0, 0.62, 0.18, 0.46),
		"warning_width": 6.0,
		"warning_wide_line": Color(1.0, 0.28, 0.10, 0.18),
		"warning_wide_width": 10.0,
		"warning_burst": Color(1.0, 0.58, 0.18, 0.30),
		"warning_cross": Color(1.0, 0.68, 0.24, 0.30),
		"warning_brace_burst": Color(1.0, 0.52, 0.12, 0.10),
		"impact_line": Color(1.0, 0.72, 0.22, 0.62),
		"impact_width": 8.0,
		"impact_slash": Color(1.0, 0.58, 0.16, 0.80),
		"impact_burst": Color(1.0, 0.62, 0.18, 0.50),
		"impact_cross": Color(1.0, 0.72, 0.24, 0.34),
		"shake_time": 0.055,
		"shake_strength": 1.35,
	}


static func time_lock_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "clockwarden":
		return {
			"windup_marker": Color(1.0, 0.78, 0.28, 0.38),
			"warning_line": Color(1.0, 0.78, 0.28, 0.42),
			"warning_wide_line": Color(0.68, 0.52, 1.0, 0.24),
			"warning_burst": Color(1.0, 0.76, 0.28, 0.34),
			"warning_cross": Color(0.68, 0.52, 1.0, 0.28),
			"warning_tick": Color(1.0, 0.86, 0.42, 0.13),
			"warning_width": 7.0,
			"warning_wide_width": 11.0,
			"cast_line": Color(1.0, 0.78, 0.28, 0.54),
			"cast_burst": Color(1.0, 0.74, 0.24, 0.64),
			"cast_cross": Color(0.72, 0.52, 1.0, 0.34),
			"cast_tick": Color(1.0, 0.88, 0.48, 0.20),
			"cast_width": 8.0,
			"tick_width": 3.5,
			"enemy_flash": Color(1.0, 0.82, 0.34, 1.0),
			"player_flash": Color(1.0, 0.80, 0.34, 1.0),
			"guard_burst": Color(1.0, 0.86, 0.42, 0.46),
			"hit_burst": Color(1.0, 0.76, 0.28, 0.52),
			"text_color": Color(1.0, 0.88, 0.46, 1.0),
			"windup_label": "Lock",
			"cast_label": "Clock",
			"hit_label": "Locked",
			"windup_log": " winds clockwork pressure around your next step.",
			"miss_log": "'s clock lock snaps over empty floor.",
			"hit_log": " locks your rhythm and stretches active cooldowns.",
			"guard_log": "Guard cuts through the clock lock before it settles.",
		}
	if enemy_type == "crystal_warden":
		return {
			"windup_marker": Color(0.78, 1.0, 1.0, 0.40),
			"warning_line": Color(0.78, 1.0, 1.0, 0.46),
			"warning_wide_line": Color(0.92, 0.78, 1.0, 0.26),
			"warning_burst": Color(0.72, 1.0, 1.0, 0.36),
			"warning_cross": Color(1.0, 0.92, 0.50, 0.30),
			"warning_tick": Color(0.92, 0.78, 1.0, 0.15),
			"warning_width": 7.5,
			"warning_wide_width": 12.0,
			"cast_line": Color(0.78, 1.0, 1.0, 0.58),
			"cast_burst": Color(0.72, 1.0, 1.0, 0.66),
			"cast_cross": Color(1.0, 0.92, 0.50, 0.38),
			"cast_tick": Color(0.92, 0.78, 1.0, 0.22),
			"cast_width": 8.5,
			"tick_width": 4.0,
			"enemy_flash": Color(0.78, 1.0, 1.0, 1.0),
			"player_flash": Color(0.82, 1.0, 1.0, 1.0),
			"guard_burst": Color(0.86, 1.0, 1.0, 0.50),
			"hit_burst": Color(0.78, 1.0, 1.0, 0.58),
			"text_color": Color(0.86, 1.0, 1.0, 1.0),
			"windup_label": "Prism",
			"cast_label": "Prism",
			"hit_label": "Refracted",
			"windup_log": " refracts a prism lock through your next step.",
			"miss_log": "'s prism lock shatters over empty floor.",
			"hit_log": " refracts your rhythm and stretches active cooldowns.",
			"guard_log": "Guard scatters the prism lock before it settles.",
		}
	return {
		"windup_marker": Color(0.94, 0.78, 1.0, 0.34),
		"warning_line": Color(0.92, 0.76, 1.0, 0.38),
		"warning_wide_line": Color(0.92, 0.76, 1.0, 0.0),
		"warning_burst": Color(0.92, 0.72, 1.0, 0.30),
		"warning_cross": Color(1.0, 0.88, 0.48, 0.24),
		"warning_tick": Color(0.94, 0.78, 1.0, 0.10),
		"warning_width": 6.0,
		"warning_wide_width": 10.0,
		"cast_line": Color(0.92, 0.76, 1.0, 0.48),
		"cast_burst": Color(0.92, 0.72, 1.0, 0.58),
		"cast_cross": Color(1.0, 0.88, 0.48, 0.32),
		"cast_tick": Color(0.94, 0.78, 1.0, 0.16),
		"cast_width": 7.0,
		"tick_width": 3.0,
		"enemy_flash": Color(0.94, 0.78, 1.0, 1.0),
		"player_flash": Color(0.90, 0.74, 1.0, 1.0),
		"guard_burst": Color(0.94, 0.82, 1.0, 0.44),
		"hit_burst": Color(0.92, 0.78, 1.0, 0.46),
		"text_color": Color(0.94, 0.82, 1.0, 1.0),
		"windup_label": "Delay",
		"cast_label": "Time",
		"hit_label": "Delayed",
		"windup_log": " bends time around your next step.",
		"miss_log": "'s time lock snaps over empty floor.",
		"hit_log": " delays your rhythm and stretches active cooldowns.",
		"guard_log": "Guard cuts through the time lock before it settles.",
	}


static func snare_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "frostbinder":
		return {
			"windup_marker": Color(0.58, 0.96, 1.0, 0.36),
			"warning_line": Color(0.58, 0.96, 1.0, 0.46),
			"warning_line_width": 5.6,
			"warning_burst": Color(0.50, 0.90, 1.0, 0.34),
			"warning_cross": Color(0.72, 1.0, 1.0, 0.30),
			"cast_line": Color(0.54, 0.94, 1.0, 0.50),
			"cast_line_width": 6.8,
			"cast_burst": Color(0.58, 0.96, 1.0, 0.48),
			"cast_cross": Color(0.78, 1.0, 1.0, 0.38),
			"text_color": Color(0.70, 1.0, 1.0, 1.0),
			"windup_label": "Frost",
			"hit_label": "Frostbite",
			"floor_label": "Frost snare",
			"windup_log": " gathers a frost snare. Move, Guard, or thaw it before it locks your footing.",
			"guard_log": "Guard cracks the frost snare before it binds.",
			"hit_log": "'s frost snare locks your footing and chills your tempo.",
			"floor_log": " leaves a frost snare glittering on the floor.",
			"miss_log": "'s frost snare melts before it bites.",
			"slow_duration": 2.05,
			"time_delay": 0.12,
		}
	return {
		"windup_marker": Color(0.54, 0.88, 1.0, 0.32),
		"warning_line": Color(0.54, 0.88, 1.0, 0.42),
		"warning_line_width": 5.0,
		"warning_burst": Color(0.54, 0.88, 1.0, 0.28),
		"warning_cross": Color(0.54, 0.88, 1.0, 0.26),
		"cast_line": Color(0.54, 0.88, 1.0, 0.46),
		"cast_line_width": 6.0,
		"cast_burst": Color(0.62, 0.88, 1.0, 0.46),
		"cast_cross": Color(0.54, 0.88, 1.0, 0.32),
		"text_color": Color(0.68, 0.94, 1.0, 1.0),
		"windup_label": "Snare",
		"hit_label": "Snared",
		"floor_label": "Snare",
		"windup_log": " marks a snare. Move or Guard before it snaps.",
		"guard_log": "Guard braces and snaps the thrown snare.",
		"hit_log": "'s snare catches your footing.",
		"floor_log": " leaves a snare on the floor.",
		"miss_log": "'s snare misses the lane.",
		"slow_duration": 1.6,
		"time_delay": 0.0,
	}


static func spore_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "plague_bloom":
		return {
			"windup_marker": Color(0.82, 1.0, 0.34, 0.36),
			"warning_line": Color(0.82, 1.0, 0.34, 0.42),
			"warning_burst": Color(0.74, 1.0, 0.30, 0.34),
			"warning_cross": Color(1.0, 0.92, 0.44, 0.28),
			"warning_spill": Color(0.76, 1.0, 0.32, 0.15),
			"warning_spill_link": Color(0.82, 1.0, 0.34, 0.20),
			"warning_line_width": 7.0,
			"warning_spill_width": 4.4,
			"cast_line": Color(0.82, 1.0, 0.34, 0.54),
			"cast_burst": Color(0.74, 1.0, 0.28, 0.66),
			"cast_cross": Color(1.0, 0.92, 0.44, 0.38),
			"cast_spill": Color(0.72, 1.0, 0.32, 0.19),
			"cast_line_width": 8.6,
			"cast_spill_width": 4.8,
			"text_color": Color(0.86, 1.0, 0.48, 1.0),
			"windup_label": "Plague",
			"hit_label": "Plagued",
			"windup_log": " blooms into a spreading plague cloud. Guard, move, or purify it.",
			"guard_log": "Guard filters the plague bloom before it settles.",
			"hit_log": " bursts plague spores and leaves thick miasma.",
			"miss_log": "'s plague cloud finds no place to root.",
			"seed_log": " spreads plague miasma across ",
			"spill_chance": 0.72,
			"bonus_spill": 1,
			"slow_duration": 1.35,
		}
	return {
		"windup_marker": Color(0.52, 1.0, 0.36, 0.32),
		"warning_line": Color(0.52, 1.0, 0.36, 0.34),
		"warning_burst": Color(0.52, 1.0, 0.36, 0.32),
		"warning_cross": Color(0.68, 1.0, 0.46, 0.26),
		"warning_spill": Color(0.48, 0.96, 0.32, 0.12),
		"warning_spill_link": Color(0.52, 1.0, 0.36, 0.16),
		"warning_line_width": 6.0,
		"warning_spill_width": 3.8,
		"cast_line": Color(0.58, 1.0, 0.42, 0.48),
		"cast_burst": Color(0.52, 1.0, 0.34, 0.62),
		"cast_cross": Color(0.72, 1.0, 0.48, 0.34),
		"cast_spill": Color(0.48, 1.0, 0.34, 0.14),
		"cast_line_width": 8.0,
		"cast_spill_width": 4.0,
		"text_color": Color(0.72, 1.0, 0.54, 1.0),
		"windup_label": "Spore",
		"hit_label": "Spored",
		"windup_log": " swells with spores. Leave the marked miasma tile.",
		"guard_log": "Guard filters the spore burst before it settles.",
		"hit_log": " bursts spores and leaves miasma.",
		"miss_log": "'s spores find no place to bloom.",
		"seed_log": " seeds ",
		"spill_chance": 0.44,
		"bonus_spill": 0,
		"slow_duration": 1.1,
	}


static func oracle_pressure_score(cooldowns: Array[float], player_guard_timer: float, player_momentum: int, player_arc_charge: int) -> int:
	var score := 0
	for cooldown in cooldowns:
		if cooldown > 0.0:
			score += 1
	if player_guard_timer > 0.0:
		score += 1
	if player_momentum > 0:
		score += 1
	if player_arc_charge > 0:
		score += 1
	return score


static func sentinel_brace_score(distance: int, nearby_allies: int, player_guard_timer: float) -> int:
	var score := nearby_allies * 12
	if distance <= 1:
		score += 18
	elif distance <= 3:
		score += 8
	if player_guard_timer > 0.0:
		score += 6
	return score


static func sentinel_brace_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "shield_captain":
		return {
			"windup_marker": Color(0.72, 1.0, 0.90, 0.36),
			"windup_flash": Color(0.82, 1.0, 0.92, 1.0),
			"impact_flash": Color(1.0, 0.88, 0.34, 1.0),
			"impact_color": Color(0.72, 1.0, 0.90, 0.36),
			"text_color": Color(0.82, 1.0, 0.92, 1.0),
			"windup_label": "Captain",
			"hit_label": "Shield Wall",
			"break_label": "Captain Down",
			"windup_log": " calls a shield wall. Crack the captain before the line closes.",
			"hit_log": " drives the shield wall forward for ",
			"ally_log": " captains the line around ",
			"armor_duration": 3.8,
			"damage_bonus": 1,
			"slow_time": 0.72,
		}
	if enemy_type == "thorn_sentinel":
		return {
			"windup_marker": Color(1.0, 0.48, 0.18, 0.38),
			"windup_flash": Color(1.0, 0.56, 0.24, 1.0),
			"impact_flash": Color(1.0, 0.44, 0.18, 1.0),
			"impact_color": Color(1.0, 0.48, 0.18, 0.42),
			"text_color": Color(1.0, 0.70, 0.34, 1.0),
			"windup_label": "Thorns",
			"hit_label": "Barbed",
			"break_label": "Thorn Down",
			"windup_log": " locks a barbed shield line. Break the brace or leave its radius.",
			"hit_log": " drives barbs through the shield line for ",
			"ally_log": " barbs the line around ",
			"armor_duration": 3.4,
			"damage_bonus": 1,
			"slow_time": 0.65,
		}
	return {
		"windup_marker": Color(1.0, 0.78, 0.24, 0.34),
		"windup_flash": Color(1.0, 0.84, 0.34, 1.0),
		"impact_flash": Color(1.0, 0.84, 0.34, 1.0),
		"impact_color": Color(1.0, 0.78, 0.24, 0.34),
		"text_color": Color(1.0, 0.84, 0.34, 1.0),
		"windup_label": "Brace",
		"hit_label": "Brace",
		"break_label": "Brace Down",
		"windup_log": " braces the line. Break it or step out of the shield zone.",
		"hit_log": " slams the shield line for ",
		"ally_log": " braces ",
		"armor_duration": 3.0,
		"damage_bonus": 0,
		"slow_time": 0.45,
	}


static func ward_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "gate_mason":
		return {
			"windup_marker": Color(1.0, 0.66, 0.22, 0.36),
			"warning_line": Color(1.0, 0.70, 0.24, 0.34),
			"warning_burst": Color(1.0, 0.64, 0.22, 0.30),
			"cast_burst": Color(1.0, 0.70, 0.24, 0.46),
			"cast_line": Color(1.0, 0.78, 0.30, 0.40),
			"text_color": Color(1.0, 0.86, 0.42, 1.0),
			"windup_label": "Mason",
			"armor_label": "Masonry",
			"windup_log": " starts mortaring the shield line. Interrupt the build or crack it with Bastion Chisel.",
			"cast_log": " mortars ",
			"empty_log": "'s masonry has no clean line to reinforce.",
			"duration": 4.8,
		}
	return {
		"windup_marker": Color(0.98, 0.82, 0.34, 0.32),
		"warning_line": Color(1.0, 0.86, 0.34, 0.28),
		"warning_burst": Color(1.0, 0.82, 0.30, 0.24),
		"cast_burst": Color(1.0, 0.78, 0.24, 0.38),
		"cast_line": Color(1.0, 0.86, 0.34, 0.34),
		"text_color": Color(1.0, 0.86, 0.38, 1.0),
		"windup_label": "Ward",
		"armor_label": "Ward",
		"windup_log": " raises a bulwark pulse. Interrupt or shatter it.",
		"cast_log": " wards ",
		"empty_log": "'s ward pulse finds no ally.",
		"duration": 4.0,
	}


static func rally_visual_profile(enemy_type: String) -> Dictionary:
	if enemy_type == "war_drummer":
		return {
			"windup_marker": Color(1.0, 0.62, 0.18, 0.38),
			"warning_burst": Color(1.0, 0.58, 0.18, 0.38),
			"warning_cross": Color(1.0, 0.88, 0.36, 0.30),
			"warning_line": Color(1.0, 0.58, 0.18, 0.25),
			"warning_cell": Color(1.0, 0.46, 0.14, 0.12),
			"cast_burst": Color(1.0, 0.56, 0.16, 0.64),
			"cast_cross": Color(1.0, 0.88, 0.36, 0.38),
			"cast_line": Color(1.0, 0.56, 0.16, 0.32),
			"target_line": Color(1.0, 0.62, 0.22, 0.48),
			"target_slash": Color(1.0, 0.90, 0.38, 0.52),
			"target_burst": Color(1.0, 0.54, 0.16, 0.42),
			"flash": Color(1.0, 0.62, 0.22, 1.0),
			"target_flash": Color(1.0, 0.78, 0.34, 1.0),
			"text_color": Color(1.0, 0.80, 0.36, 1.0),
			"windup_label": "Drum",
			"target_label": "Surge",
			"faded_label": "Beat lost",
			"windup_log": " pounds a war drum. Break the beat before the pack surges.",
			"empty_log": "'s drumbeat rolls through an empty room.",
			"cast_log": " drives ",
			"cast_suffix": " enemies into a marching surge.",
			"boost_duration": 1.55,
			"attack_haste_scale": 0.92,
		}
	if enemy_type == "standard_bearer":
		return {
			"windup_marker": Color(1.0, 0.54, 0.92, 0.36),
			"warning_burst": Color(1.0, 0.46, 0.92, 0.36),
			"warning_cross": Color(1.0, 0.72, 0.96, 0.30),
			"warning_line": Color(1.0, 0.48, 0.92, 0.24),
			"warning_cell": Color(1.0, 0.44, 0.90, 0.11),
			"cast_burst": Color(1.0, 0.48, 0.92, 0.62),
			"cast_cross": Color(1.0, 0.72, 0.96, 0.36),
			"cast_line": Color(1.0, 0.48, 0.92, 0.28),
			"target_line": Color(1.0, 0.52, 0.92, 0.48),
			"target_slash": Color(1.0, 0.78, 0.30, 0.50),
			"target_burst": Color(1.0, 0.54, 0.92, 0.40),
			"flash": Color(1.0, 0.54, 0.92, 1.0),
			"target_flash": Color(1.0, 0.68, 0.94, 1.0),
			"text_color": Color(1.0, 0.70, 0.96, 1.0),
			"windup_label": "Standard",
			"target_label": "Tempo",
			"faded_label": "Faded",
			"windup_log": " raises a battle standard. Interrupt it before the line surges.",
			"empty_log": "'s standard finds no line to rally.",
			"cast_log": " rallies ",
			"cast_suffix": " enemies into a faster tempo.",
			"boost_duration": 1.45,
			"attack_haste_scale": 0.84,
		}
	return {
		"windup_marker": Color(0.98, 0.38, 0.92, 0.32),
		"warning_burst": Color(1.0, 0.46, 0.92, 0.34),
		"warning_cross": Color(1.0, 0.72, 0.96, 0.28),
		"warning_line": Color(1.0, 0.48, 0.92, 0.22),
		"warning_cell": Color(1.0, 0.44, 0.90, 0.10),
		"cast_burst": Color(1.0, 0.48, 0.92, 0.60),
		"cast_cross": Color(1.0, 0.72, 0.96, 0.34),
		"cast_line": Color(1.0, 0.48, 0.92, 0.26),
		"target_line": Color(1.0, 0.52, 0.92, 0.44),
		"target_slash": Color(1.0, 0.78, 0.30, 0.46),
		"target_burst": Color(1.0, 0.54, 0.92, 0.38),
		"flash": Color(1.0, 0.52, 0.92, 1.0),
		"target_flash": Color(1.0, 0.68, 0.94, 1.0),
		"text_color": Color(1.0, 0.70, 0.96, 1.0),
		"windup_label": "Rally",
		"target_label": "Tempo",
		"faded_label": "Faded",
		"windup_log": " beats a rally cadence. Interrupt it before the pack surges.",
		"empty_log": "'s rally cadence finds no ally.",
		"cast_log": " rallies ",
		"cast_suffix": " enemies into a faster tempo.",
		"boost_duration": 1.35,
		"attack_haste_scale": 0.80,
	}


static func swing_sign(direction: Vector2i) -> float:
	return -1.0 if direction.x < 0 or direction.y < 0 else 1.0


static func wounded_tactic_profile(role: String, enemy_type: String, elite_trait: String, wound_stage: int, distance_to_player: int, room_combo_profile: Dictionary = {}) -> Dictionary:
	if wound_stage <= 0:
		return {}
	var combo_tag := str(room_combo_profile.get("dominant_tag", ""))
	var combo_severity := int(room_combo_profile.get("severity", 0))
	var stage_scale := clampf(float(wound_stage), 1.0, 3.0)
	var profile := {
		"active": true,
		"label": "Wound shift",
		"log_suffix": " changes stance under pressure.",
		"move_cooldown": 0.42 + stage_scale * 0.06,
		"attack_cooldown_delta": 0.0,
		"color": Color(1.0, 0.78, 0.30, 1.0),
		"burst_alpha": 0.28 + stage_scale * 0.04,
		"line_alpha": 0.22 + stage_scale * 0.03,
		"retreat": false,
		"armor_bonus": 0,
		"armor_duration": 0.0,
	}
	var support_role := role == "mender" or role == "support" or role == "herald" or role == "runesmith"
	var caster_role := role == "caster" or role == "summoner" or role == "siphoner" or role == "hexbinder" or role == "oracle" or role == "timekeeper"
	var swift_role := role == "dodger" or role == "leaper" or role == "stalker" or role == "mirror" or role == "duelist"
	var armored_role := role == "sentinel" or role == "armored" or role == "heavy" or role == "warder" or role == "breaker"
	if armored_role:
		profile["label"] = "Last brace"
		profile["log_suffix"] = " braces through the wound."
		profile["armor_bonus"] = 1 if wound_stage >= 2 else 0
		profile["armor_duration"] = 1.2 + stage_scale * 0.24
		profile["move_cooldown"] = 0.58 + stage_scale * 0.08
		profile["attack_cooldown_delta"] = 0.08
		profile["color"] = Color(1.0, 0.72, 0.24, 1.0)
	elif swift_role:
		profile["label"] = "Wound slip"
		profile["log_suffix"] = " slips away from the finishing line."
		profile["retreat"] = distance_to_player <= 3
		profile["move_cooldown"] = 0.28 + stage_scale * 0.04
		profile["attack_cooldown_delta"] = -0.10 - stage_scale * 0.035
		profile["color"] = Color(0.58, 1.0, 0.92, 1.0)
	elif support_role:
		profile["label"] = "Panic support"
		profile["log_suffix"] = " rushes its support rhythm."
		profile["retreat"] = distance_to_player <= 2
		profile["move_cooldown"] = 0.36 + stage_scale * 0.05
		profile["attack_cooldown_delta"] = -0.16 - stage_scale * 0.04
		profile["color"] = Color(0.62, 1.0, 0.66, 1.0)
	elif caster_role:
		profile["label"] = "Frayed cast"
		profile["log_suffix"] = " drags its next cast forward."
		profile["retreat"] = distance_to_player <= 2 and wound_stage >= 2
		profile["move_cooldown"] = 0.40 + stage_scale * 0.05
		profile["attack_cooldown_delta"] = -0.18 - stage_scale * 0.04
		profile["color"] = Color(1.0, 0.56, 0.92, 1.0)
	else:
		profile["label"] = "Desperate push"
		profile["log_suffix"] = " pushes harder while wounded."
		profile["move_cooldown"] = 0.34 + stage_scale * 0.05
		profile["attack_cooldown_delta"] = -0.08 - stage_scale * 0.025
		profile["color"] = Color(1.0, 0.62, 0.22, 1.0)
	if role == "boss":
		profile["label"] = "Boss enrage"
		profile["log_suffix"] = " tightens the arena tempo."
		profile["retreat"] = false
		profile["armor_bonus"] = 1 if wound_stage >= 2 else 0
		profile["armor_duration"] = 1.5 + stage_scale * 0.18
		profile["move_cooldown"] = 0.52
		profile["attack_cooldown_delta"] = -0.16 - stage_scale * 0.04
		profile["color"] = Color(1.0, 0.70, 0.22, 1.0)
	match elite_trait:
		"bulwark":
			profile["armor_bonus"] = maxi(int(profile.get("armor_bonus", 0)), 1)
			profile["armor_duration"] = maxf(float(profile.get("armor_duration", 0.0)), 1.45 + stage_scale * 0.20)
			profile["color"] = Color(1.0, 0.76, 0.26, 1.0)
		"swift", "mirage":
			profile["retreat"] = distance_to_player <= 4
			profile["attack_cooldown_delta"] = float(profile.get("attack_cooldown_delta", 0.0)) - 0.06
			profile["color"] = Color(0.62, 1.0, 0.94, 1.0)
		"volatile":
			profile["attack_cooldown_delta"] = float(profile.get("attack_cooldown_delta", 0.0)) - 0.08
			profile["burst_alpha"] = float(profile.get("burst_alpha", 0.30)) + 0.10
			profile["color"] = Color(1.0, 0.40, 0.18, 1.0)
		"runebound", "commander", "stormcharged", "frostbound", "blightbound":
			profile["attack_cooldown_delta"] = float(profile.get("attack_cooldown_delta", 0.0)) - 0.05
	if combo_tag != "" and combo_severity > 1:
		var combo_color := _room_combo_attack_color(combo_tag)
		var severity_scale := clampf(float(combo_severity) / 5.0, 0.35, 1.0)
		var base_color: Color = profile.get("color", combo_color)
		profile["color"] = base_color.lerp(combo_color, 0.28 + severity_scale * 0.20)
		profile["line_alpha"] = float(profile.get("line_alpha", 0.22)) + severity_scale * 0.04
		if combo_tag == "shield" and wound_stage >= 2:
			profile["armor_bonus"] = maxi(int(profile.get("armor_bonus", 0)), 1)
			profile["armor_duration"] = maxf(float(profile.get("armor_duration", 0.0)), 1.25 + severity_scale * 0.35)
		elif combo_tag == "burst" or combo_tag == "lane":
			profile["retreat"] = bool(profile.get("retreat", false)) or (distance_to_player <= 2 and wound_stage >= 2)
			profile["attack_cooldown_delta"] = float(profile.get("attack_cooldown_delta", 0.0)) - 0.04
		elif combo_tag == "support" or combo_tag == "ritual":
			profile["attack_cooldown_delta"] = float(profile.get("attack_cooldown_delta", 0.0)) - 0.05
	if enemy_type == "glass_mender" or enemy_type == "war_drummer" or enemy_type == "standard_bearer":
		profile["retreat"] = bool(profile.get("retreat", false)) or distance_to_player <= 3
	if enemy_type == "ash_bulwark" or enemy_type == "cinder_bastion" or enemy_type == "shield_captain":
		profile["armor_bonus"] = maxi(int(profile.get("armor_bonus", 0)), 1)
		profile["armor_duration"] = maxf(float(profile.get("armor_duration", 0.0)), 1.35 + stage_scale * 0.18)
	return profile


static func enemy_attack_animation_profile(role: String, enemy_type: String = "", elite_trait: String = "", room_combo_tag: String = "", room_combo_severity: int = 0) -> Dictionary:
	var profile := {
		"lunge_distance": 6.0,
		"afterimage_alpha": 0.20,
		"motion_width": 1.0,
		"windup_rotation": -0.10,
		"strike_rotation": 0.18,
		"windup_scale": Vector2(0.96, 1.06),
		"strike_scale": Vector2(1.08, 0.94),
		"windup_time": 0.036,
		"strike_time": 0.060,
		"recover_time": 0.074,
	}
	match role:
		"boss":
			profile["lunge_distance"] = 11.0
			profile["afterimage_alpha"] = 0.30
			profile["motion_width"] = 1.22
			profile["windup_rotation"] = -0.16
			profile["strike_rotation"] = 0.30
			profile["windup_scale"] = Vector2(0.91, 1.13)
			profile["strike_scale"] = Vector2(1.18, 0.88)
			profile["windup_time"] = 0.052
			profile["strike_time"] = 0.072
			profile["recover_time"] = 0.104
		"breaker", "heavy":
			profile["lunge_distance"] = 9.5
			profile["afterimage_alpha"] = 0.28
			profile["motion_width"] = 1.16
			profile["windup_rotation"] = -0.14
			profile["strike_rotation"] = 0.26
			profile["windup_scale"] = Vector2(0.92, 1.12)
			profile["strike_scale"] = Vector2(1.16, 0.88)
			profile["windup_time"] = 0.046
			profile["strike_time"] = 0.068
			profile["recover_time"] = 0.092
		"charger", "sentinel":
			profile["lunge_distance"] = 9.5
			profile["afterimage_alpha"] = 0.25
			profile["motion_width"] = 1.10
			profile["strike_scale"] = Vector2(1.14, 0.90)
			profile["strike_time"] = 0.064
			profile["recover_time"] = 0.084
		"lancer":
			profile["lunge_distance"] = 8.5
			profile["afterimage_alpha"] = 0.24
			profile["motion_width"] = 0.94
			profile["windup_rotation"] = -0.08
			profile["strike_rotation"] = 0.24
			profile["windup_scale"] = Vector2(0.94, 1.08)
			profile["strike_scale"] = Vector2(1.14, 0.90)
			profile["windup_time"] = 0.030
			profile["strike_time"] = 0.050
			profile["recover_time"] = 0.070
		"duelist":
			profile["lunge_distance"] = 8.5
			profile["afterimage_alpha"] = 0.24
			profile["motion_width"] = 0.90
			profile["windup_rotation"] = -0.07
			profile["strike_rotation"] = 0.25
			profile["windup_scale"] = Vector2(0.95, 1.07)
			profile["strike_scale"] = Vector2(1.12, 0.91)
			profile["windup_time"] = 0.028
			profile["strike_time"] = 0.048
			profile["recover_time"] = 0.068
		"oracle":
			profile["lunge_distance"] = 6.5
			profile["afterimage_alpha"] = 0.22
			profile["motion_width"] = 0.92
			profile["windup_rotation"] = -0.05
			profile["strike_rotation"] = 0.18
			profile["windup_scale"] = Vector2(0.95, 1.08)
			profile["strike_scale"] = Vector2(1.10, 0.93)
			profile["windup_time"] = 0.034
			profile["strike_time"] = 0.054
			profile["recover_time"] = 0.074
		"sweeper":
			profile["lunge_distance"] = 7.5
			profile["afterimage_alpha"] = 0.24
			profile["motion_width"] = 1.14
			profile["windup_rotation"] = -0.12
			profile["strike_rotation"] = 0.22
			profile["windup_time"] = 0.040
			profile["strike_time"] = 0.064
			profile["recover_time"] = 0.082
		"stalker", "leaper", "dodger":
			profile["lunge_distance"] = 8.0
			profile["afterimage_alpha"] = 0.18
			profile["motion_width"] = 0.84
			profile["windup_rotation"] = -0.06
			profile["strike_rotation"] = 0.20
			profile["windup_scale"] = Vector2(0.97, 1.04)
			profile["strike_scale"] = Vector2(1.10, 0.94)
			profile["windup_time"] = 0.024
			profile["strike_time"] = 0.046
			profile["recover_time"] = 0.064
	_apply_elite_attack_animation_overlay(profile, role, enemy_type, elite_trait)
	_apply_room_combo_attack_animation_overlay(profile, room_combo_tag, room_combo_severity)
	return profile


static func _apply_elite_attack_animation_overlay(profile: Dictionary, role: String, enemy_type: String, elite_trait: String) -> void:
	var trait_id := elite_trait
	if trait_id == "":
		return
	match trait_id:
		"bulwark":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.06
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.30)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.22
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) * 1.16
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.18)) * 1.10
			profile["windup_scale"] = _scaled_attack_scale(profile.get("windup_scale", Vector2(0.96, 1.06)), Vector2(0.94, 1.08))
			profile["strike_scale"] = _scaled_attack_scale(profile.get("strike_scale", Vector2(1.08, 0.94)), Vector2(1.10, 0.94))
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 1.16
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 1.08
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 1.12
			profile["motion_color"] = Color(1.0, 0.70, 0.28, 1.0)
			profile["afterimage_color"] = Color(1.0, 0.72, 0.34, float(profile.get("afterimage_alpha", 0.30)))
		"swift":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.16
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.26)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 0.86
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) * 0.72
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.18)) * 1.18
			profile["windup_scale"] = _scaled_attack_scale(profile.get("windup_scale", Vector2(0.96, 1.06)), Vector2(1.02, 0.98))
			profile["strike_scale"] = _scaled_attack_scale(profile.get("strike_scale", Vector2(1.08, 0.94)), Vector2(1.05, 0.98))
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.72
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 0.82
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 0.78
			profile["motion_color"] = Color(0.58, 0.94, 1.0, 1.0)
			profile["afterimage_color"] = Color(0.58, 0.94, 1.0, float(profile.get("afterimage_alpha", 0.26)))
		"volatile":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.10
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.32)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.10
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) * 1.05
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.18)) * 1.26
			profile["windup_scale"] = _scaled_attack_scale(profile.get("windup_scale", Vector2(0.96, 1.06)), Vector2(0.98, 1.04))
			profile["strike_scale"] = _scaled_attack_scale(profile.get("strike_scale", Vector2(1.08, 0.94)), Vector2(1.13, 0.92))
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.96
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 1.02
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 1.08
			profile["motion_color"] = Color(1.0, 0.36, 0.24, 1.0)
			profile["afterimage_color"] = Color(1.0, 0.34, 0.20, float(profile.get("afterimage_alpha", 0.32)))
		"runebound":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 0.98
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.27)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.06
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) * 0.86
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.18)) * 1.08
			profile["windup_scale"] = _scaled_attack_scale(profile.get("windup_scale", Vector2(0.96, 1.06)), Vector2(0.98, 1.05))
			profile["strike_scale"] = _scaled_attack_scale(profile.get("strike_scale", Vector2(1.08, 0.94)), Vector2(1.06, 0.96))
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 1.12
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 1.04
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 1.02
			profile["motion_color"] = Color(0.62, 0.72, 1.0, 1.0)
			profile["afterimage_color"] = Color(0.58, 0.64, 1.0, float(profile.get("afterimage_alpha", 0.27)))
		"commander":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.04
			profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.26)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.04
			profile["windup_rotation"] = float(profile.get("windup_rotation", -0.10)) * 0.88
			profile["strike_rotation"] = float(profile.get("strike_rotation", 0.18)) * 1.12
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.90
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 0.96
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 0.86
			profile["motion_color"] = Color(1.0, 0.78, 0.30, 1.0)
			profile["afterimage_color"] = Color(1.0, 0.78, 0.30, float(profile.get("afterimage_alpha", 0.26)))
	if enemy_type == "stone_guard" or enemy_type == "shieldbearer":
		profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.05
	if role == "boss" and trait_id != "":
		profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.34)


static func _scaled_attack_scale(scale_value: Variant, multiplier: Vector2) -> Vector2:
	var base_scale := Vector2(1.0, 1.0)
	if scale_value is Vector2:
		base_scale = scale_value
	return Vector2(base_scale.x * multiplier.x, base_scale.y * multiplier.y)


static func _room_combo_attack_color(room_combo_tag: String) -> Color:
	match room_combo_tag:
		"control":
			return Color(0.78, 0.62, 1.0, 1.0)
		"lane":
			return Color(0.44, 0.92, 1.0, 1.0)
		"zone":
			return Color(1.0, 0.44, 0.22, 1.0)
		"burst":
			return Color(0.64, 1.0, 0.84, 1.0)
		"shield":
			return Color(1.0, 0.78, 0.30, 1.0)
		"support":
			return Color(0.56, 1.0, 0.56, 1.0)
		"ritual":
			return Color(1.0, 0.52, 0.92, 1.0)
	return Color(1.0, 0.64, 0.28, 1.0)


static func _apply_room_combo_attack_animation_overlay(profile: Dictionary, room_combo_tag: String, room_combo_severity: int) -> void:
	if room_combo_tag == "" or room_combo_severity <= 1:
		return
	var severity_scale := clampf(float(room_combo_severity) / 4.0, 0.50, 1.35)
	var combo_color := _room_combo_attack_color(room_combo_tag)
	profile["afterimage_alpha"] = maxf(float(profile.get("afterimage_alpha", 0.20)), 0.20 + severity_scale * 0.08)
	profile["motion_color"] = combo_color
	profile["afterimage_color"] = Color(combo_color.r, combo_color.g, combo_color.b, float(profile.get("afterimage_alpha", 0.24)))
	match room_combo_tag:
		"control":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 0.98
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * (1.04 + severity_scale * 0.08)
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * (1.08 + severity_scale * 0.08)
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 1.02
		"lane":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * (1.06 + severity_scale * 0.05)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 0.92
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.92
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 0.90
		"zone":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.03
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * (1.12 + severity_scale * 0.08)
			profile["strike_scale"] = _scaled_attack_scale(profile.get("strike_scale", Vector2(1.08, 0.94)), Vector2(1.06, 0.96))
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 1.08
		"burst":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * (1.10 + severity_scale * 0.06)
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 0.86
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.78
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 0.82
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 0.84
		"shield":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 1.05
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * (1.18 + severity_scale * 0.08)
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 1.12
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 1.05
		"support":
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.05
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 0.94
			profile["recover_time"] = float(profile.get("recover_time", 0.074)) * 0.92
		"ritual":
			profile["lunge_distance"] = float(profile.get("lunge_distance", 6.0)) * 0.98
			profile["motion_width"] = float(profile.get("motion_width", 1.0)) * 1.08
			profile["windup_time"] = float(profile.get("windup_time", 0.036)) * 1.06
			profile["strike_time"] = float(profile.get("strike_time", 0.060)) * 0.96


static func enemy_attack_motion_marks(role: String, color: Color, width_multiplier: float = 1.0, enemy_type: String = "", elite_trait: String = "", room_combo_tag: String = "", room_combo_severity: int = 0) -> Array[Dictionary]:
	var width_scale := maxf(width_multiplier, 0.2)
	var attack_color := Color(color.r, color.g, color.b, minf(maxf(color.a, 0.0), 0.74))
	var marks: Array[Dictionary] = []
	match role:
		"lancer":
			marks.append(_enemy_attack_motion_mark(4.0, -4.0, 36.0, 2.0, attack_color, 4.5 * width_scale, 0.16))
			marks.append(_enemy_attack_motion_mark(12.0, 0.0, 42.0, 0.0, Color(1.0, 0.84, 0.34, 0.32), 2.5 * width_scale, 0.14))
		"duelist":
			marks.append(_enemy_attack_motion_mark(5.0, 9.0, 30.0, -5.0, attack_color, 3.5 * width_scale, 0.14))
			marks.append(_enemy_attack_motion_mark(8.0, -6.0, 28.0, 7.0, Color(0.72, 0.96, 1.0, 0.28), 2.5 * width_scale, 0.13))
		"breaker", "heavy":
			marks.append(_enemy_attack_motion_mark(2.0, -13.0, 31.0, 14.0, attack_color, 7.0 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(0.0, 11.0, 26.0, -11.0, Color(1.0, 0.58, 0.16, 0.30), 4.0 * width_scale, 0.16))
		"sweeper":
			marks.append(_enemy_attack_motion_mark(8.0, -24.0, 12.0, 24.0, attack_color, 6.5 * width_scale, 0.17))
			marks.append(_enemy_attack_motion_mark(18.0, -17.0, 4.0, 17.0, Color(1.0, 0.84, 0.32, 0.28), 3.5 * width_scale, 0.15))
		"boss":
			marks.append(_enemy_attack_motion_mark(0.0, -20.0, 34.0, 20.0, Color(1.0, 0.46, 0.18, 0.66), 9.0 * width_scale, 0.20))
			marks.append(_enemy_attack_motion_mark(0.0, 18.0, 28.0, -18.0, Color(1.0, 0.82, 0.30, 0.34), 5.0 * width_scale, 0.18))
		_:
			marks.append(_enemy_attack_motion_mark(3.0, -12.0, 25.0, 12.0, Color(attack_color.r, attack_color.g, attack_color.b, 0.52), 5.0 * width_scale, 0.15))
	_apply_enemy_type_attack_motion_marks(marks, enemy_type, width_scale)
	_apply_elite_attack_motion_marks(marks, elite_trait, enemy_type, width_scale)
	_apply_room_combo_attack_motion_marks(marks, room_combo_tag, room_combo_severity, width_scale)
	return marks


static func _apply_enemy_type_attack_motion_marks(marks: Array[Dictionary], enemy_type: String, width_scale: float) -> void:
	if enemy_type == "":
		return
	var profile: Array = ENEMY_TYPE_ATTACK_MOTION_PROFILES.get(enemy_type, [])
	if profile.is_empty():
		return
	for entry in profile:
		if not entry is Dictionary:
			continue
		marks.append(_enemy_attack_motion_mark(
			float(entry.get("from_forward", 0.0)),
			float(entry.get("from_side", 0.0)),
			float(entry.get("to_forward", 24.0)),
			float(entry.get("to_side", 0.0)),
			entry.get("color", Color(1.0, 0.84, 0.30, 0.20)),
			float(entry.get("width", 2.0)) * width_scale,
			float(entry.get("duration", 0.12))
		))


static func _apply_elite_attack_motion_marks(marks: Array[Dictionary], elite_trait: String, enemy_type: String, width_scale: float) -> void:
	match elite_trait:
		"bulwark":
			marks.append(_enemy_attack_motion_mark(-2.0, -16.0, 24.0, 16.0, Color(1.0, 0.72, 0.26, 0.34), 7.5 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(1.0, 15.0, 18.0, -15.0, Color(1.0, 0.88, 0.48, 0.24), 4.5 * width_scale, 0.16))
		"swift":
			marks.append(_enemy_attack_motion_mark(10.0, -8.0, 34.0, 4.0, Color(0.58, 0.94, 1.0, 0.30), 2.5 * width_scale, 0.11))
			marks.append(_enemy_attack_motion_mark(2.0, 8.0, 28.0, -6.0, Color(0.74, 1.0, 0.92, 0.22), 2.0 * width_scale, 0.10))
		"volatile":
			marks.append(_enemy_attack_motion_mark(0.0, -10.0, 26.0, 10.0, Color(1.0, 0.26, 0.18, 0.42), 6.0 * width_scale, 0.15))
			marks.append(_enemy_attack_motion_mark(8.0, 10.0, 20.0, -10.0, Color(1.0, 0.78, 0.24, 0.28), 3.5 * width_scale, 0.12))
		"runebound":
			marks.append(_enemy_attack_motion_mark(8.0, -18.0, 8.0, 18.0, Color(0.60, 0.68, 1.0, 0.36), 4.5 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(16.0, -12.0, 26.0, 12.0, Color(0.86, 0.74, 1.0, 0.24), 3.0 * width_scale, 0.16))
		"commander":
			marks.append(_enemy_attack_motion_mark(3.0, -18.0, 31.0, -6.0, Color(1.0, 0.80, 0.30, 0.34), 4.5 * width_scale, 0.14))
			marks.append(_enemy_attack_motion_mark(3.0, 18.0, 31.0, 6.0, Color(0.38, 0.92, 1.0, 0.22), 3.0 * width_scale, 0.14))
	if enemy_type == "blade_dancer" or enemy_type == "echo_duelist":
		marks.append(_enemy_attack_motion_mark(12.0, -14.0, 30.0, 14.0, Color(0.78, 0.96, 1.0, 0.22), 2.5 * width_scale, 0.12))


static func _apply_room_combo_attack_motion_marks(marks: Array[Dictionary], room_combo_tag: String, room_combo_severity: int, width_scale: float) -> void:
	if room_combo_tag == "" or room_combo_severity <= 1:
		return
	var color := _room_combo_attack_color(room_combo_tag)
	var alpha := 0.18 + float(mini(room_combo_severity, 5)) * 0.025
	match room_combo_tag:
		"control":
			marks.append(_enemy_attack_motion_mark(4.0, -18.0, 20.0, 18.0, Color(color.r, color.g, color.b, alpha), 4.5 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(12.0, -12.0, 12.0, 12.0, Color(0.62, 1.0, 0.88, alpha * 0.72), 3.0 * width_scale, 0.16))
		"lane":
			marks.append(_enemy_attack_motion_mark(10.0, -3.0, 42.0, 2.0, Color(color.r, color.g, color.b, alpha + 0.04), 2.6 * width_scale, 0.13))
			marks.append(_enemy_attack_motion_mark(18.0, 5.0, 46.0, 5.0, Color(1.0, 0.90, 0.42, alpha * 0.62), 1.8 * width_scale, 0.12))
		"zone":
			marks.append(_enemy_attack_motion_mark(-2.0, -16.0, 28.0, 16.0, Color(color.r, color.g, color.b, alpha + 0.03), 6.2 * width_scale, 0.17))
			marks.append(_enemy_attack_motion_mark(0.0, 16.0, 24.0, -16.0, Color(1.0, 0.90, 0.42, alpha * 0.58), 3.2 * width_scale, 0.15))
		"burst":
			marks.append(_enemy_attack_motion_mark(12.0, -10.0, 36.0, 4.0, Color(color.r, color.g, color.b, alpha + 0.02), 2.8 * width_scale, 0.11))
			marks.append(_enemy_attack_motion_mark(3.0, 10.0, 30.0, -8.0, Color(0.82, 0.70, 1.0, alpha * 0.60), 2.2 * width_scale, 0.10))
		"shield":
			marks.append(_enemy_attack_motion_mark(-2.0, -18.0, 25.0, 18.0, Color(color.r, color.g, color.b, alpha + 0.04), 7.0 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(-1.0, 18.0, 20.0, -18.0, Color(0.72, 1.0, 0.92, alpha * 0.58), 4.0 * width_scale, 0.16))
		"support":
			marks.append(_enemy_attack_motion_mark(3.0, -16.0, 33.0, -5.0, Color(color.r, color.g, color.b, alpha), 4.0 * width_scale, 0.14))
			marks.append(_enemy_attack_motion_mark(3.0, 16.0, 33.0, 5.0, Color(1.0, 0.90, 0.42, alpha * 0.56), 3.0 * width_scale, 0.14))
		"ritual":
			marks.append(_enemy_attack_motion_mark(8.0, -18.0, 8.0, 18.0, Color(color.r, color.g, color.b, alpha + 0.02), 4.2 * width_scale, 0.18))
			marks.append(_enemy_attack_motion_mark(16.0, -12.0, 28.0, 12.0, Color(0.62, 1.0, 0.88, alpha * 0.60), 3.0 * width_scale, 0.15))


static func _enemy_attack_motion_mark(from_forward: float, from_side: float, to_forward: float, to_side: float, color: Color, width: float, duration: float) -> Dictionary:
	return {
		"from_forward": from_forward,
		"from_side": from_side,
		"to_forward": to_forward,
		"to_side": to_side,
		"color": color,
		"width": width,
		"duration": duration,
	}


static func close_attack_hint_profile(role: String, enemy_type: String, attack_interval: float, cooldown: float, role_color: Color, elite_trait: String = "", room_combo_tag: String = "", room_combo_severity: int = 0) -> Dictionary:
	var base_color := role_color
	if base_color.a <= 0.0:
		base_color = Color(1.0, 0.42, 0.22, 1.0)
	var hint_window := clampf(maxf(attack_interval, 0.08) * 0.42, 0.18, 0.46)
	var width_bonus := 0.0
	var height_bonus := 0.0
	var spark_bonus := 0.0
	var floor_bonus := 0.0
	var hot_mix := 0.42
	var spark_color := Color(1.0, 0.92, 0.42, 1.0)
	match role:
		"boss":
			hint_window = clampf(maxf(attack_interval, 0.08) * 0.52, 0.28, 0.62)
			width_bonus = 8.0
			height_bonus = 1.6
			spark_bonus = 4.0
			floor_bonus = 8.0
			hot_mix = 0.58
			spark_color = Color(1.0, 0.74, 0.24, 1.0)
		"breaker", "heavy":
			hint_window = clampf(maxf(attack_interval, 0.08) * 0.48, 0.24, 0.54)
			width_bonus = 6.0
			height_bonus = 1.2
			spark_bonus = 3.0
			floor_bonus = 6.0
			hot_mix = 0.56
			spark_color = Color(1.0, 0.66, 0.22, 1.0)
		"sweeper":
			width_bonus = 7.0
			floor_bonus = 7.0
			spark_bonus = 2.0
			hot_mix = 0.48
			spark_color = Color(1.0, 0.82, 0.30, 1.0)
		"lancer":
			hint_window = clampf(maxf(attack_interval, 0.08) * 0.46, 0.20, 0.50)
			width_bonus = 5.0
			floor_bonus = 8.0
			hot_mix = 0.50
			spark_color = Color(1.0, 0.84, 0.34, 1.0)
		"duelist":
			hint_window = clampf(maxf(attack_interval, 0.08) * 0.38, 0.17, 0.42)
			width_bonus = 3.0
			spark_bonus = 1.5
			hot_mix = 0.36
			spark_color = Color(0.72, 0.96, 1.0, 1.0)
		"stalker", "leaper", "dodger":
			hint_window = clampf(maxf(attack_interval, 0.08) * 0.34, 0.15, 0.38)
			width_bonus = -2.0
			spark_bonus = -1.0
			hot_mix = 0.30
			spark_color = Color(0.86, 0.70, 1.0, 1.0)
	if enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or enemy_type == "rail_duelist":
		hint_window = maxf(hint_window - 0.03, 0.14)
		width_bonus += 2.0
		spark_bonus += 1.0
		spark_color = Color(0.68, 1.0, 0.92, 1.0)
	if enemy_type == "gate_lancer" or enemy_type == "pike_captain" or enemy_type == "prism_lancer":
		width_bonus += 3.0
		floor_bonus += 4.0
		spark_color = Color(0.72, 1.0, 0.96, 1.0) if enemy_type == "prism_lancer" else Color(1.0, 0.86, 0.34, 1.0)
	match elite_trait:
		"bulwark":
			hint_window = clampf(hint_window * 1.12, 0.18, 0.66)
			width_bonus += 6.0
			height_bonus += 1.0
			floor_bonus += 7.0
			spark_bonus += 2.0
			hot_mix = maxf(hot_mix, 0.52)
			spark_color = Color(1.0, 0.76, 0.26, 1.0)
		"swift":
			hint_window = clampf(hint_window * 0.78, 0.12, 0.44)
			width_bonus -= 2.0
			floor_bonus += 2.0
			spark_bonus += 2.5
			hot_mix = maxf(hot_mix, 0.38)
			spark_color = Color(0.58, 0.94, 1.0, 1.0)
		"volatile":
			hint_window = clampf(hint_window * 1.02, 0.16, 0.56)
			width_bonus += 3.0
			height_bonus += 0.6
			floor_bonus += 5.0
			spark_bonus += 4.0
			hot_mix = maxf(hot_mix, 0.68)
			spark_color = Color(1.0, 0.40, 0.18, 1.0)
		"runebound":
			hint_window = clampf(hint_window * 1.08, 0.18, 0.58)
			width_bonus += 3.0
			floor_bonus += 5.0
			spark_bonus += 2.0
			hot_mix = maxf(hot_mix, 0.44)
			spark_color = Color(0.66, 0.72, 1.0, 1.0)
		"commander":
			hint_window = clampf(hint_window * 0.94, 0.16, 0.52)
			width_bonus += 4.0
			floor_bonus += 4.0
			spark_bonus += 1.5
			hot_mix = maxf(hot_mix, 0.46)
			spark_color = Color(1.0, 0.82, 0.30, 1.0)
	if room_combo_tag != "" and room_combo_severity > 1:
		var severity_scale := clampf(float(room_combo_severity) / 4.0, 0.45, 1.35)
		var combo_color := _room_combo_attack_color(room_combo_tag)
		base_color = base_color.lerp(combo_color, 0.34 + severity_scale * 0.14)
		spark_color = combo_color
		match room_combo_tag:
			"control":
				hint_window = clampf(hint_window * (1.08 + severity_scale * 0.08), 0.18, 0.70)
				width_bonus += 4.0 + severity_scale * 2.0
				floor_bonus += 5.0 + severity_scale * 2.0
				spark_bonus += 1.0
				hot_mix = maxf(hot_mix, 0.50)
			"lane":
				hint_window = clampf(hint_window * 1.06, 0.16, 0.64)
				width_bonus += 1.0
				floor_bonus += 8.0 + severity_scale * 4.0
				spark_bonus += 1.5
				hot_mix = maxf(hot_mix, 0.46)
			"zone":
				hint_window = clampf(hint_window * (1.04 + severity_scale * 0.04), 0.18, 0.66)
				width_bonus += 6.0 + severity_scale * 3.0
				height_bonus += 0.5
				floor_bonus += 7.0 + severity_scale * 2.0
				spark_bonus += 2.0
				hot_mix = maxf(hot_mix, 0.64)
			"burst":
				hint_window = clampf(hint_window * (0.88 - severity_scale * 0.04), 0.12, 0.50)
				width_bonus -= 1.0
				floor_bonus += 2.0
				spark_bonus += 4.0 + severity_scale * 2.0
				hot_mix = maxf(hot_mix, 0.58)
			"shield":
				hint_window = clampf(hint_window * 1.10, 0.20, 0.70)
				width_bonus += 7.0 + severity_scale * 3.0
				height_bonus += 0.8
				floor_bonus += 6.0
				spark_bonus += 2.5
				hot_mix = maxf(hot_mix, 0.52)
			"support":
				hint_window = clampf(hint_window * 1.02, 0.16, 0.58)
				width_bonus += 3.0
				floor_bonus += 4.0
				spark_bonus += 2.0
				hot_mix = maxf(hot_mix, 0.44)
			"ritual":
				hint_window = clampf(hint_window * (1.10 + severity_scale * 0.06), 0.20, 0.72)
				width_bonus += 4.0 + severity_scale * 1.5
				floor_bonus += 7.0 + severity_scale * 2.0
				spark_bonus += 3.0
				hot_mix = maxf(hot_mix, 0.54)
	if cooldown > hint_window:
		return {"visible": false}
	var readiness := 1.0 - clampf(cooldown / hint_window, 0.0, 1.0)
	var hot_color := base_color.lerp(Color(1.0, 0.34, 0.14, 1.0), hot_mix)
	var profile := {
		"visible": true,
		"readiness": readiness,
		"bar_width": 22.0 + width_bonus + readiness * (16.0 + width_bonus * 0.35),
		"bar_height": 4.0 + height_bonus + readiness * 1.5,
		"bar_y": -18.0 - readiness * (2.0 + height_bonus * 0.4),
		"bar_color": Color(hot_color.r, hot_color.g, hot_color.b, 0.16 + readiness * 0.46),
		"spark_size": maxf(4.0, 6.0 + spark_bonus + readiness * (7.0 + maxf(spark_bonus, 0.0) * 0.35)),
		"spark_y": -25.0 - readiness * 3.0,
		"spark_color": Color(spark_color.r, spark_color.g, spark_color.b, 0.12 + readiness * 0.48),
		"spark_scale": 0.82 + readiness * 0.34,
		"floor_width": 24.0 + floor_bonus + readiness * (12.0 + floor_bonus * 0.35),
		"floor_color": Color(hot_color.r, hot_color.g, hot_color.b, 0.10 + readiness * 0.24),
	}
	profile["pose_visible"] = readiness >= 0.18
	profile["pose_marks"] = close_attack_pose_marks(role, enemy_type, elite_trait, hot_color, spark_color, readiness, room_combo_tag, room_combo_severity)
	return profile


static func close_attack_pose_marks(role: String, enemy_type: String, elite_trait: String, base_color: Color, spark_color: Color, readiness: float, room_combo_tag: String = "", room_combo_severity: int = 0) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var ready := clampf(readiness, 0.0, 1.0)
	var alpha := 0.10 + ready * 0.38
	var heavy := role == "boss" or role == "breaker" or role == "heavy" or role == "sentinel" or elite_trait == "bulwark"
	var quick := role == "duelist" or role == "stalker" or role == "leaper" or role == "dodger" or elite_trait == "swift"
	var reach := role == "lancer" or enemy_type == "gate_lancer" or enemy_type == "pike_captain" or enemy_type == "prism_lancer"
	if heavy:
		marks.append(_close_attack_pose_mark(12.0, -17.0, 32.0 + ready * 10.0, 5.0 + ready * 2.0, Color(base_color.r, base_color.g, base_color.b, alpha + 0.10), -0.18))
		marks.append(_close_attack_pose_mark(9.0, 12.0, 26.0 + ready * 7.0, 4.0, Color(spark_color.r, spark_color.g, spark_color.b, alpha * 0.72), 0.18))
	elif reach:
		marks.append(_close_attack_pose_mark(15.0, -3.0, 38.0 + ready * 14.0, 3.0, Color(base_color.r, base_color.g, base_color.b, alpha + 0.08), 0.0))
		marks.append(_close_attack_pose_mark(26.0 + ready * 5.0, 7.0, 18.0 + ready * 7.0, 2.4, Color(spark_color.r, spark_color.g, spark_color.b, alpha * 0.66), 0.0))
	elif quick:
		marks.append(_close_attack_pose_mark(10.0, -13.0, 27.0 + ready * 9.0, 3.2, Color(base_color.r, base_color.g, base_color.b, alpha), -0.30))
		marks.append(_close_attack_pose_mark(10.0, 11.0, 22.0 + ready * 7.0, 2.6, Color(spark_color.r, spark_color.g, spark_color.b, alpha * 0.62), 0.26))
	elif role == "sweeper":
		marks.append(_close_attack_pose_mark(9.0, -18.0, 30.0 + ready * 7.0, 4.4, Color(base_color.r, base_color.g, base_color.b, alpha), -0.50))
		marks.append(_close_attack_pose_mark(9.0, 18.0, 30.0 + ready * 7.0, 3.8, Color(spark_color.r, spark_color.g, spark_color.b, alpha * 0.66), 0.50))
	else:
		marks.append(_close_attack_pose_mark(12.0, -9.0, 28.0 + ready * 8.0, 3.4, Color(base_color.r, base_color.g, base_color.b, alpha), -0.20))
		marks.append(_close_attack_pose_mark(14.0, 8.0, 18.0 + ready * 5.0, 2.6, Color(spark_color.r, spark_color.g, spark_color.b, alpha * 0.58), 0.18))
	if room_combo_tag != "" and room_combo_severity > 1:
		var combo_color := _room_combo_attack_color(room_combo_tag)
		marks.append(_close_attack_pose_mark(22.0 + ready * 5.0, 0.0, 18.0 + float(mini(room_combo_severity, 5)) * 2.0, 2.4, Color(combo_color.r, combo_color.g, combo_color.b, 0.10 + ready * 0.20), 0.0))
	if elite_trait == "volatile":
		marks.append(_close_attack_pose_mark(3.0, 0.0, 16.0 + ready * 5.0, 2.6, Color(1.0, 0.30, 0.12, 0.18 + ready * 0.22), PI * 0.5))
	return marks


static func _close_attack_pose_mark(forward: float, side: float, length: float, width: float, color: Color, rotation: float) -> Dictionary:
	return {
		"forward": forward,
		"side": side,
		"length": length,
		"width": width,
		"color": color,
		"rotation": rotation,
	}
