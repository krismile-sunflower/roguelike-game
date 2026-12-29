extends RefCounted


static func reward_profile(role: String, level_index: int, threat_profile: Dictionary = {}) -> Dictionary:
	var score := _base_score(role) + level_index * _score_per_level(role)
	var profile := {
		"score": score,
		"score_color": _score_color(role),
		"player_label": _player_label(role),
		"player_label_color": _player_label_color(role),
		"log": _clear_log(role, threat_profile),
	}
	var mastery := mastery_profile(role, threat_profile)
	if not mastery.is_empty():
		profile["mastery"] = mastery
	var aerial_pressure := int(threat_profile.get("aerial", 0))
	var gale_pressure := int(threat_profile.get("gale", 0))
	var frost_pressure := int(threat_profile.get("frost", 0))
	var miasma_pressure := int(threat_profile.get("miasma", 0))
	var plague_pressure := int(threat_profile.get("plague", 0))
	var prism_lance_pressure := int(threat_profile.get("prism_lance", 0))
	var rail_duel_pressure := int(threat_profile.get("rail_duel", 0))
	var lane_duel_pressure := int(threat_profile.get("lane_duel", 0))
	var echo_duel_pressure := int(threat_profile.get("echo_duel", 0))
	var shadow_blade_pressure := int(threat_profile.get("shadow_blade", 0))
	var sightline_pressure := int(threat_profile.get("sightline", 0))
	var deadeye_pressure := int(threat_profile.get("deadeye", 0))
	var watcher_pressure := int(threat_profile.get("watcher", 0))
	match role:
		"ambush":
			profile["guard_refund"] = 0.65
			profile["momentum_gain"] = 3
			profile["reset_footwork"] = true
			if shadow_blade_pressure > 0:
				profile["player_label"] = "Shadow read"
				profile["player_label_color"] = Color(0.86, 0.70, 1.0, 1.0)
				profile["feint_refund"] = 0.58
				profile["backstep_refund"] = 0.50
				profile["riposte_refund"] = 0.34
				profile["crescent_refund"] = 0.28
				profile["edge_gain"] = 1
			if gale_pressure > 0 or aerial_pressure >= 2:
				profile["player_label"] = "Wind caught"
				profile["vault_refund"] = 0.70
				profile["backstep_refund"] = 0.50
				profile["feint_refund"] = 0.38
				profile["edge_gain"] = 1
			if int(threat_profile.get("mist_dance", 0)) > 0:
				profile["feint_refund"] = 0.55
				profile["backstep_refund"] = 0.55
				profile["vault_refund"] = 0.45
				profile["crescent_refund"] = 0.30
				profile["edge_gain"] = 1
				profile["player_label"] = "Mist read"
				profile["player_label_color"] = Color(0.76, 1.0, 0.96, 1.0)
		"scout":
			profile["guard_refund"] = 0.50
			profile["focus_refund"] = 0.65
			profile["riposte_refund"] = 0.55
			profile["arc_gain"] = 1
			if sightline_pressure > 0 or deadeye_pressure > 0 or watcher_pressure > 0:
				profile["player_label"] = "Sight mapped"
				profile["player_label_color"] = Color(0.66, 1.0, 0.98, 1.0)
				profile["focus_refund"] = 0.85
				profile["vault_refund"] = 0.34
				profile["backstep_refund"] = 0.24
				profile["riposte_refund"] = 0.62
			if gale_pressure > 0 or aerial_pressure >= 2:
				profile["player_label"] = "Leap mapped"
				profile["vault_refund"] = 0.50
				profile["backstep_refund"] = 0.34
				profile["feint_refund"] = 0.30
		"overlook":
			profile["focus_refund"] = 0.85
			profile["dash_refund"] = 0.55
			profile["vault_refund"] = 0.45
			profile["arc_gain"] = 1
			if deadeye_pressure > 0 or watcher_pressure > 0:
				profile["player_label"] = "Line solved"
				profile["player_label_color"] = Color(0.62, 1.0, 0.98, 1.0)
				profile["focus_refund"] = 1.02
				profile["riposte_refund"] = 0.38
				profile["vault_refund"] = 0.54
				profile["backstep_refund"] = 0.26
				profile["edge_gain"] = 1
			if int(threat_profile.get("ranged", 0)) > 1:
				profile["edge_gain"] = 1
		"gallery":
			profile["focus_refund"] = 0.75
			profile["riposte_refund"] = 0.65
			profile["sunder_refund"] = 0.55
			profile["edge_gain"] = 1
			if int(threat_profile.get("lance", 0)) > 0 or int(threat_profile.get("break", 0)) > 0:
				profile["momentum_gain"] = 1
			if rail_duel_pressure > 0 or lane_duel_pressure > 0:
				profile["player_label"] = "Rail form" if rail_duel_pressure > 0 else "Lane form"
				profile["player_label_color"] = Color(0.62, 1.0, 0.94, 1.0)
				profile["focus_refund"] = 0.96
				profile["riposte_refund"] = 0.82
				profile["feint_refund"] = 0.34
				profile["backstep_refund"] = 0.28
				profile["crescent_refund"] = 0.28
				profile["momentum_gain"] = 1
			if prism_lance_pressure > 0:
				profile["player_label"] = "Prism lane"
				profile["focus_refund"] = 1.02
				profile["riposte_refund"] = 0.72
				profile["vault_refund"] = 0.36
				profile["arc_gain"] = 1
				profile["edge_gain"] = 1
				profile["momentum_gain"] = 1
			if gale_pressure > 0 and prism_lance_pressure <= 0:
				profile["player_label"] = "Gale lane"
				profile["vault_refund"] = 0.52
				profile["backstep_refund"] = 0.34
				profile["momentum_gain"] = 1
		"command":
			var command_pressure := int(threat_profile.get("command", 0))
			profile["guard_refund"] = 0.60
			profile["riposte_refund"] = 0.55
			profile["crescent_refund"] = 0.75 if command_pressure >= 3 else 0.55
			profile["rune_cleave_refund"] = 0.45
			profile["whirl_refund"] = 0.35
			profile["edge_gain"] = 1
			profile["momentum_gain"] = 2 if command_pressure >= 3 else 1
			profile["arc_gain"] = 1 if command_pressure >= 2 else 0
			profile["prime_combo"] = true
			if command_pressure > 0:
				profile["guard_time"] = 0.28
		"forge":
			profile["edge_gain"] = 1
			profile["arc_gain"] = 1
		"armory":
			profile["edge_gain"] = 1
			profile["arc_gain"] = 1
			profile["prime_combo"] = true
			profile["reset_blades"] = true
		"dojo":
			var close_pressure := int(threat_profile.get("close", 0))
			var mist_pressure := int(threat_profile.get("mist_dance", 0))
			profile["edge_gain"] = 1
			profile["momentum_gain"] = 3 if close_pressure >= 4 else 2
			profile["prime_combo"] = true
			profile["sweep_seal_gain"] = 2 if close_pressure >= 5 or mist_pressure > 0 else 1
			profile["whirl_refund"] = 0.85 if close_pressure >= 4 else 0.70
			profile["crescent_refund"] = 1.05 if close_pressure >= 4 else 0.70
			profile["riposte_refund"] = 0.55
			profile["sunder_refund"] = 0.45
			if rail_duel_pressure > 0 or echo_duel_pressure > 0 or int(threat_profile.get("combo", 0)) > 0:
				profile["player_label"] = "Rail drilled" if rail_duel_pressure > 0 else ("Echo drilled" if echo_duel_pressure > 0 else "Combo drilled")
				profile["player_label_color"] = Color(0.62, 1.0, 0.94, 1.0) if rail_duel_pressure > 0 else Color(0.82, 0.74, 1.0, 1.0)
				profile["feint_refund"] = 0.48
				profile["riposte_refund"] = 0.78
				profile["backstep_refund"] = 0.34
				profile["crescent_refund"] = maxf(float(profile.get("crescent_refund", 0.0)), 0.95)
				profile["sweep_seal_gain"] = maxi(int(profile.get("sweep_seal_gain", 1)), 2 if echo_duel_pressure > 0 else 1)
			if mist_pressure > 0:
				profile["player_label"] = "Mist drilled"
				profile["player_label_color"] = Color(0.76, 1.0, 0.96, 1.0)
				profile["feint_refund"] = 0.70
				profile["backstep_refund"] = 0.45
				profile["vault_refund"] = 0.40
				profile["crescent_refund"] = maxf(float(profile.get("crescent_refund", 0.0)), 1.05)
			elif gale_pressure > 0 or aerial_pressure >= 2:
				profile["player_label"] = "Aerial drilled"
				profile["vault_refund"] = 0.68
				profile["backstep_refund"] = 0.42
				profile["feint_refund"] = 0.38
				profile["sweep_seal_gain"] = maxi(int(profile.get("sweep_seal_gain", 1)), 2 if gale_pressure > 0 else 1)
		"waystone":
			profile["guard_refund"] = 0.75
			profile["dash_refund"] = 0.55
			profile["whirl_refund"] = 0.65
			profile["focus_refund"] = 0.65
			profile["riposte_refund"] = 0.55
			profile["sunder_refund"] = 0.55
			profile["cleanse_route"] = true
			profile["barrier_or_momentum"] = true
			if gale_pressure > 0 or aerial_pressure >= 2:
				profile["player_label"] = "Wind anchored"
				profile["vault_refund"] = 0.50
				profile["backstep_refund"] = 0.34
				profile["guard_time"] = 0.26
			if int(threat_profile.get("harvest", 0)) > 0:
				profile["rune_cleave_refund"] = 0.62
				profile["guard_time"] = 0.30
				profile["barrier_gain"] = 1
		"shrine":
			profile["guard_refund"] = 0.70
			profile["focus_refund"] = 0.55
			profile["riposte_refund"] = 0.55
			profile["crescent_refund"] = 0.40
			profile["arc_gain"] = 1
			profile["guard_time"] = 0.36
		"hazard":
			profile["guard_refund"] = 0.45
			if plague_pressure > 0 or miasma_pressure >= 2:
				profile["player_label"] = "Toxin cleared"
				profile["dash_refund"] = 0.42
				profile["whirl_refund"] = 0.36
				profile["guard_time"] = 0.26
				profile["arc_gain"] = 1 if plague_pressure > 0 else 0
				profile["momentum_gain"] = 1
			if frost_pressure > 0:
				profile["player_label"] = "Thawed"
				profile["dash_refund"] = maxf(float(profile.get("dash_refund", 0.0)), 0.38)
				profile["backstep_refund"] = 0.34
				profile["vault_refund"] = 0.30
				profile["guard_time"] = maxf(float(profile.get("guard_time", 0.0)), 0.24)
			if int(threat_profile.get("harvest", 0)) > 0:
				profile["dash_refund"] = 0.45
				profile["rune_cleave_refund"] = 0.62
				profile["sunder_refund"] = 0.45
				profile["arc_gain"] = 1
				profile["momentum_gain"] = 1
			if int(threat_profile.get("break", 0)) > 0 or int(threat_profile.get("brace", 0)) > 0:
				profile["riposte_refund"] = 0.85
				profile["edge_gain"] = 1
		"bastion":
			profile["guard_refund"] = 0.85
			profile["riposte_refund"] = 0.55
			profile["sunder_refund"] = 0.70
			profile["rune_cleave_refund"] = 0.55
			profile["guard_time"] = 0.34
			profile["edge_gain"] = 1
			if int(threat_profile.get("brace", 0)) > 1:
				profile["momentum_gain"] = 1
		"exit":
			var boss_pressure := int(threat_profile.get("boss", 0))
			profile["guard_refund"] = 0.80
			profile["focus_refund"] = 0.70
			profile["riposte_refund"] = 0.70
			profile["sunder_refund"] = 0.80
			profile["crescent_refund"] = 0.65
			profile["rune_cleave_refund"] = 0.55
			profile["whirl_refund"] = 0.45
			profile["edge_gain"] = 1
			profile["arc_gain"] = 2 if boss_pressure > 0 else 1
			profile["momentum_gain"] = 2 if boss_pressure > 0 else 1
			profile["barrier_gain"] = 1 if boss_pressure > 0 else 0
			profile["prime_combo"] = boss_pressure > 0
	return profile


static func combo_clear_bonus_profile(combo_profile: Dictionary, room_role: String, level_index: int) -> Dictionary:
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return {}
	var dominant_tag := str(combo_profile.get("dominant_tag", ""))
	if dominant_tag == "":
		return {}
	var secondary_tag := str(combo_profile.get("secondary_tag", ""))
	var counts: Dictionary = combo_profile.get("counts", {})
	var severity := int(combo_profile.get("severity", 0))
	if severity <= 1 and int(counts.get(dominant_tag, 0)) <= 1:
		return {}

	var count := int(counts.get(dominant_tag, 0))
	var score_bonus := 12 + level_index * 3 + severity * 5 + count * 4
	var profile := {
		"label": _combo_clear_label(dominant_tag, secondary_tag),
		"log": _combo_clear_log(dominant_tag, room_role, secondary_tag),
		"color": _combo_clear_color(dominant_tag),
		"score_bonus": score_bonus,
		"mark": _combo_clear_mark(dominant_tag),
	}
	match dominant_tag:
		"control":
			profile["guard_refund"] = 0.22 + float(severity) * 0.025
			profile["riposte_refund"] = 0.24
			profile["rune_cleave_refund"] = 0.20 if severity >= 3 else 0.0
			profile["barrier"] = 1 if severity >= 4 else 0
		"lane":
			profile["focus_refund"] = 0.28 + float(count) * 0.035
			profile["vault_refund"] = 0.22
			profile["riposte_refund"] = 0.18
			profile["edge"] = 1 if severity >= 3 else 0
		"zone":
			profile["dash_refund"] = 0.24
			profile["guard_refund"] = 0.20
			profile["whirl_refund"] = 0.22 + float(count) * 0.025
			profile["rune_cleave_refund"] = 0.18 if severity >= 3 else 0.0
			profile["arc"] = 1 if severity >= 4 else 0
		"burst":
			profile["backstep_refund"] = 0.28 + float(severity) * 0.025
			profile["vault_refund"] = 0.24
			profile["feint_refund"] = 0.26
			profile["momentum"] = 1
			profile["edge"] = 1 if severity >= 4 else 0
		"shield":
			profile["sunder_refund"] = 0.30
			profile["riposte_refund"] = 0.22
			profile["rune_cleave_refund"] = 0.22
			profile["edge"] = 1
			profile["momentum"] = 1 if room_role == "bastion" or severity >= 4 else 0
		"support":
			profile["crescent_refund"] = 0.24
			profile["guard_refund"] = 0.20
			profile["rune_cleave_refund"] = 0.18
			profile["arc"] = 1 if severity >= 3 else 0
		"ritual":
			profile["rune_cleave_refund"] = 0.30
			profile["crescent_refund"] = 0.22
			profile["guard_refund"] = 0.18
			profile["arc"] = 1
			profile["barrier"] = 1 if room_role == "shrine" and severity >= 4 else 0
	return profile


static func clear_cadence_profile(role: String, reward_profile: Dictionary, combo_bonus: Dictionary = {}, level_index: int = 0) -> Dictionary:
	if reward_profile.is_empty():
		return {}
	var kind := _clear_cadence_kind(role, reward_profile)
	var label := _clear_cadence_label(kind, role)
	var resource_score := int(reward_profile.get("momentum_gain", 0)) + int(reward_profile.get("edge_gain", 0)) + int(reward_profile.get("arc_gain", 0)) + int(reward_profile.get("barrier_gain", 0)) + int(reward_profile.get("sweep_seal_gain", 0))
	if bool(reward_profile.get("prime_combo", false)):
		resource_score += 1
	var combo_active := not combo_bonus.is_empty()
	if combo_active:
		resource_score += 1
	var intensity := clampf(0.68 + float(level_index) * 0.035 + float(resource_score) * 0.08, 0.70, 1.36)
	return {
		"active": true,
		"kind": kind,
		"label": label,
		"role": role,
		"intensity": intensity,
		"resource_score": resource_score,
		"combo_active": combo_active,
		"combo_label": str(combo_bonus.get("label", "")),
		"score": int(reward_profile.get("score", 0)),
	}


static func _clear_cadence_kind(role: String, reward_profile: Dictionary) -> String:
	if role == "exit":
		return "boss_ready" if bool(reward_profile.get("prime_combo", false)) or int(reward_profile.get("barrier_gain", 0)) > 0 else "advance"
	if role == "fountain" or role == "waystone" or role == "treasure":
		return "recover"
	if role == "forge" or role == "armory" or role == "dojo" or role == "scout":
		return "prepare"
	if role == "hazard" or role == "overlook" or role == "gallery":
		return "read"
	if role == "ambush" or role == "command":
		return "press"
	if role == "bastion":
		return "breakthrough"
	if role == "shrine":
		return "rite"
	if int(reward_profile.get("momentum_gain", 0)) >= 2:
		return "press"
	if int(reward_profile.get("arc_gain", 0)) > 0 or int(reward_profile.get("edge_gain", 0)) > 0:
		return "prepare"
	return "advance"


static func _clear_cadence_label(kind: String, role: String) -> String:
	match kind:
		"press":
			return "Press"
		"recover":
			return "Recover"
		"prepare":
			return "Ready"
		"read":
			return "Read"
		"breakthrough":
			return "Break"
		"rite":
			return "Rite"
		"boss_ready":
			return "Boss ready"
		"advance":
			return "Advance"
	return role.capitalize()


static func _combo_clear_label(dominant_tag: String, secondary_tag: String) -> String:
	var suffix := "+" if secondary_tag != "" else ""
	match dominant_tag:
		"control":
			return "Control read" + suffix
		"lane":
			return "Lane solved" + suffix
		"zone":
			return "Zone cleared" + suffix
		"burst":
			return "Burst caught" + suffix
		"shield":
			return "Wall split" + suffix
		"support":
			return "Support cut" + suffix
		"ritual":
			return "Rite broken" + suffix
	return "Pressure read" + suffix


static func _combo_clear_log(dominant_tag: String, room_role: String, secondary_tag: String) -> String:
	var blend_text := " with a second pressure axis" if secondary_tag != "" else ""
	match dominant_tag:
		"control":
			return "Room control pressure" + blend_text + " collapses into a cleaner guard and counter rhythm."
		"lane":
			return "Room lane pressure" + blend_text + " resolves into a sharper sightline for the next fight."
		"zone":
			return "Room zone pressure" + blend_text + " is mapped; movement and cleave tempo recover."
		"burst":
			return "Room burst pressure" + blend_text + " is caught in footwork, leaving a faster exit step."
		"shield":
			return "Room shield pressure" + blend_text + " breaks into a better sunder route."
		"support":
			return "Room support pressure" + blend_text + " is cut away before it can set the next tempo."
		"ritual":
			return "Room ritual pressure" + blend_text + " breaks into a cleaner rune and Arc release."
	return "Room pressure is solved."


static func _combo_clear_color(dominant_tag: String) -> Color:
	match dominant_tag:
		"control":
			return Color(0.88, 0.70, 1.0, 1.0)
		"lane":
			return Color(0.58, 0.94, 1.0, 1.0)
		"zone":
			return Color(1.0, 0.54, 0.24, 1.0)
		"burst":
			return Color(0.62, 1.0, 0.90, 1.0)
		"shield":
			return Color(1.0, 0.82, 0.30, 1.0)
		"support":
			return Color(0.74, 1.0, 0.68, 1.0)
		"ritual":
			return Color(1.0, 0.58, 0.92, 1.0)
	return Color(0.92, 0.82, 0.62, 1.0)


static func _combo_clear_mark(dominant_tag: String) -> String:
	match dominant_tag:
		"control":
			return "route"
		"lane":
			return "lane"
		"zone":
			return "hazard"
		"burst":
			return "flow"
		"shield":
			return "brace"
		"support":
			return "command"
		"ritual":
			return "flow"
	return "flow"


static func mastery_profile(role: String, threat_profile: Dictionary) -> Dictionary:
	var close_pressure := int(threat_profile.get("close", 0))
	var ranged_pressure := int(threat_profile.get("ranged", 0))
	var control_pressure := int(threat_profile.get("control", 0))
	var lane_pressure := int(threat_profile.get("lance", 0)) + int(threat_profile.get("break", 0))
	var rail_duel_pressure := int(threat_profile.get("rail_duel", 0))
	var gate_lance_pressure := int(threat_profile.get("gate_lance", 0))
	var lane_duel_pressure := int(threat_profile.get("lane_duel", 0))
	var sightline_pressure := int(threat_profile.get("sightline", 0))
	var deadeye_pressure := int(threat_profile.get("deadeye", 0))
	var watcher_pressure := int(threat_profile.get("watcher", 0))
	var combo_pressure := int(threat_profile.get("combo", 0))
	var hazard_pressure := int(threat_profile.get("hazard", 0)) + int(threat_profile.get("rift", 0)) + int(threat_profile.get("miasma", 0))
	var echo_pressure := int(threat_profile.get("echo", 0))
	var echo_duel_pressure := int(threat_profile.get("echo_duel", 0))
	var shadow_blade_pressure := int(threat_profile.get("shadow_blade", 0))
	var mist_pressure := int(threat_profile.get("mist_dance", 0))
	var mirage_pressure := int(threat_profile.get("mirage", 0))
	var aerial_pressure := int(threat_profile.get("aerial", 0))
	var gale_pressure := int(threat_profile.get("gale", 0))
	var frost_pressure := int(threat_profile.get("frost", 0))
	var miasma_pressure := int(threat_profile.get("miasma", 0))
	var plague_pressure := int(threat_profile.get("plague", 0))
	var blightbound_pressure := int(threat_profile.get("blightbound", 0))
	var ritual_pressure := int(threat_profile.get("siphon", 0)) + int(threat_profile.get("hex", 0)) + int(threat_profile.get("oath", 0))
	var prism_pressure := int(threat_profile.get("prism", 0))
	var prism_lance_pressure := int(threat_profile.get("prism_lance", 0))
	var shock_pressure := int(threat_profile.get("shock", 0))
	var storm_pressure := int(threat_profile.get("storm", 0))
	var frostbound_pressure := int(threat_profile.get("frostbound", 0))
	var command_pressure := int(threat_profile.get("command", 0)) + int(threat_profile.get("commander", 0))
	var support_pressure := int(threat_profile.get("support", 0)) + int(threat_profile.get("ward", 0))
	var harvest_pressure := int(threat_profile.get("harvest", 0))
	var boss_pressure := int(threat_profile.get("boss", 0))
	match role:
		"ambush":
			if mirage_pressure > 0:
				return {
					"label": "Mirage mastery",
					"log": "Mirage ambush timing resolves into a cleaner feint and safer exit line.",
					"color": Color(0.82, 0.72, 1.0, 1.0),
					"score_bonus": 28 + mirage_pressure * 16,
					"backstep_refund": 0.44,
					"feint_refund": 0.54,
					"vault_refund": 0.34,
					"crescent_refund": 0.20,
					"edge": 1,
					"momentum": 1,
					"mark": "shadow",
				}
			if mist_pressure > 0:
				return {
					"label": "Mist mastery",
					"log": "Mist ambush timing resolves into cleaner feints and safer exits.",
					"color": Color(0.72, 1.0, 0.96, 1.0),
					"score_bonus": 26 + mist_pressure * 14,
					"backstep_refund": 0.38,
					"feint_refund": 0.42,
					"vault_refund": 0.28,
					"edge": 1,
					"momentum": 1,
					"mark": "mist",
				}
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Wind mastery",
					"log": "Aerial ambush timing resolves into a cleaner vault and safer catch step.",
					"color": Color(0.58, 1.0, 0.96, 1.0),
					"score_bonus": 22 + gale_pressure * 14 + aerial_pressure * 4,
					"vault_refund": 0.42,
					"backstep_refund": 0.30,
					"feint_refund": 0.22,
					"edge": 1 if gale_pressure > 0 else 0,
					"momentum": 1,
					"mark": "wind",
				}
			if shadow_blade_pressure > 0:
				return {
					"label": "Shadow mastery",
					"log": "Shadow feints resolve into a cleaner footwork read.",
					"color": Color(0.84, 0.66, 1.0, 1.0),
					"score_bonus": 22 + shadow_blade_pressure * 10,
					"backstep_refund": 0.34,
					"feint_refund": 0.34,
					"vault_refund": 0.22,
					"edge": 1,
					"mark": "shadow",
				}
		"scout":
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Gale scouted",
					"log": "The scouting table resolves leap arcs before the next room opens.",
					"color": Color(0.58, 1.0, 0.96, 1.0),
					"score_bonus": 18 + gale_pressure * 12 + aerial_pressure * 4,
					"vault_refund": 0.32,
					"backstep_refund": 0.24,
					"feint_refund": 0.20,
					"arc": 1 if gale_pressure > 0 else 0,
					"mark": "wind",
				}
			if sightline_pressure > 0 or deadeye_pressure > 0 or watcher_pressure > 0:
				return {
					"label": "Sightline scouted" if deadeye_pressure <= 0 else "Deadeye scouted",
					"log": "The scout table maps the sightline pattern before the next door opens.",
					"color": Color(0.62, 1.0, 0.98, 1.0),
					"score_bonus": 18 + sightline_pressure * 5 + deadeye_pressure * 10 + watcher_pressure * 8,
					"focus_refund": 0.36,
					"vault_refund": 0.24,
					"backstep_refund": 0.18,
					"riposte_refund": 0.18,
					"arc": 1 if deadeye_pressure > 0 or watcher_pressure > 0 else 0,
					"mark": "sight",
				}
			if ranged_pressure >= 4 or int(threat_profile.get("sightline", 0)) >= 3:
				return {
					"label": "Scout mastery",
					"log": "The scouting table resolves the ranged plan before the next door opens.",
					"color": Color(0.62, 1.0, 0.94, 1.0),
					"score_bonus": 16 + ranged_pressure * 3 + int(threat_profile.get("sightline", 0)) * 4,
					"focus_refund": 0.34,
					"vault_refund": 0.20,
					"arc": 1 if int(threat_profile.get("deadeye", 0)) > 0 or int(threat_profile.get("watcher", 0)) > 0 else 0,
					"mark": "sight",
				}
		"overlook":
			if storm_pressure > 0:
				return {
					"label": "Storm sight",
					"log": "The storm lane is solved; Arc and guard timing recover.",
					"color": Color(0.72, 1.0, 1.0, 1.0),
					"score_bonus": 24 + storm_pressure * 12 + shock_pressure * 4,
					"focus_refund": 0.26,
					"guard_refund": 0.24,
					"riposte_refund": 0.24,
					"arc": 1,
					"mark": "storm",
				}
			if deadeye_pressure > 0 or watcher_pressure > 0:
				return {
					"label": "Deadeye read" if deadeye_pressure > 0 else "Watcher read",
					"log": "The overwatch angle is solved; Focus Thrust, Vault, and Riposte recover for the next lane.",
					"color": Color(0.62, 1.0, 0.98, 1.0),
					"score_bonus": 24 + deadeye_pressure * 16 + watcher_pressure * 12 + sightline_pressure * 4,
					"focus_refund": 0.46,
					"vault_refund": 0.30,
					"riposte_refund": 0.24,
					"edge": 1,
					"arc": 1 if deadeye_pressure > 0 else 0,
					"mark": "sight",
				}
			if ranged_pressure >= 3:
				return {
					"label": "Sight mastery",
					"log": "Clear sight lines become a mastered opening: Focus and Vault recover.",
					"color": Color(0.62, 1.0, 0.94, 1.0),
					"score_bonus": 18 + ranged_pressure * 4,
					"focus_refund": 0.38,
					"vault_refund": 0.24,
					"edge": 1,
					"mark": "sight",
				}
		"gallery":
			if prism_lance_pressure > 0:
				return {
					"label": "Prism lane mastery",
					"log": "Refracted gallery lanes resolve into a clean Focus line and Arc recovery.",
					"color": Color(0.74, 1.0, 1.0, 1.0),
					"score_bonus": 26 + prism_lance_pressure * 14 + lane_pressure * 4 + prism_pressure * 2,
					"focus_refund": 0.42,
					"riposte_refund": 0.26,
					"vault_refund": 0.24,
					"sunder_refund": 0.18,
					"arc": 1,
					"edge": 1 if prism_lance_pressure >= 2 or lane_pressure >= 2 else 0,
					"momentum": 1,
					"mark": "lane",
				}
			if gate_lance_pressure > 0:
				return {
					"label": "Gate lane mastery",
					"log": "Gate-lance pressure resolves into a cleaner route line and sunder window.",
					"color": Color(1.0, 0.86, 0.34, 1.0),
					"score_bonus": 26 + gate_lance_pressure * 14 + lane_pressure * 4,
					"focus_refund": 0.40,
					"vault_refund": 0.30,
					"sunder_refund": 0.30,
					"riposte_refund": 0.22,
					"edge": 1,
					"momentum": 1,
					"mark": "lane",
				}
			if rail_duel_pressure > 0 or lane_duel_pressure > 0:
				return {
					"label": "Rail duel mastery" if rail_duel_pressure > 0 else "Lane duel mastery",
					"log": "The dueling lane is solved; Focus, Riposte, and Feint recover into a cleaner chase line.",
					"color": Color(0.58, 1.0, 0.94, 1.0),
					"score_bonus": 24 + rail_duel_pressure * 14 + lane_duel_pressure * 10,
					"focus_refund": 0.36,
					"riposte_refund": 0.34,
					"feint_refund": 0.26,
					"backstep_refund": 0.20,
					"crescent_refund": 0.20,
					"edge": 1,
					"momentum": 1,
					"mark": "lane",
				}
			if gale_pressure > 0:
				return {
					"label": "Gale mastery",
					"log": "The gallery wind lane is solved; Vault and Riposte recover for the next dive.",
					"color": Color(0.58, 1.0, 0.96, 1.0),
					"score_bonus": 22 + gale_pressure * 14 + aerial_pressure * 3,
					"vault_refund": 0.38,
					"riposte_refund": 0.24,
					"backstep_refund": 0.22,
					"momentum": 1,
					"arc": 1 if gale_pressure >= 2 else 0,
					"mark": "wind",
				}
			if lane_pressure >= 2:
				return {
					"label": "Lane mastery",
					"log": "Gallery pressure resolves into a cleaner thrust lane.",
					"color": Color(1.0, 0.86, 0.34, 1.0),
					"score_bonus": 18 + lane_pressure * 5,
					"focus_refund": 0.28,
					"riposte_refund": 0.28,
					"sunder_refund": 0.22,
					"momentum": 1,
					"mark": "lane",
				}
		"command":
			if command_pressure > 0:
				return {
					"label": "Drumline broken" if command_pressure >= 3 else "Command broken",
					"log": "Command pressure breaks into your rhythm: Crescent, Riposte, and Arc recover.",
					"color": Color(1.0, 0.70, 0.34, 1.0),
					"score_bonus": 20 + command_pressure * 8 + support_pressure * 3,
					"guard_refund": 0.22,
					"riposte_refund": 0.28,
					"crescent_refund": 0.34,
					"rune_cleave_refund": 0.24,
					"momentum": 1,
					"edge": 1 if support_pressure > 0 else 0,
					"arc": 1 if command_pressure >= 3 else 0,
					"mark": "command",
				}
		"armory":
			if command_pressure > 0 or close_pressure >= 4 or lane_pressure >= 2:
				return {
					"label": "Command drill" if command_pressure > 0 else "Blade drill",
					"log": "Armory pressure becomes a drilled weapon route: blade skills recover cleanly.",
					"color": Color(1.0, 0.86, 0.34, 1.0) if command_pressure > 0 else Color(0.62, 1.0, 0.86, 1.0),
					"score_bonus": 18 + command_pressure * 8 + close_pressure * 2 + lane_pressure * 4,
					"crescent_refund": 0.28,
					"backstep_refund": 0.26,
					"vault_refund": 0.26,
					"riposte_refund": 0.22,
					"edge": 1,
					"momentum": 1 if command_pressure > 0 else 0,
					"mark": "lane" if lane_pressure >= 2 or command_pressure > 0 else "flow",
				}
		"dojo":
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Aerial form",
					"log": "Dojo wind drills turn leap pressure into Vault, Feint, and sweep timing.",
					"color": Color(0.58, 1.0, 0.96, 1.0),
					"score_bonus": 24 + gale_pressure * 14 + aerial_pressure * 4,
					"vault_refund": 0.44,
					"backstep_refund": 0.28,
					"feint_refund": 0.32,
					"crescent_refund": 0.22,
					"momentum": 1,
					"edge": 1,
					"mark": "wind",
				}
			if mirage_pressure > 0:
				return {
					"label": "Mirage form",
					"log": "Dojo footwork catches the false step: feint, backstep, and crescent timing recover.",
					"color": Color(0.82, 0.72, 1.0, 1.0),
					"score_bonus": 26 + close_pressure * 3 + mirage_pressure * 16,
					"feint_refund": 0.58,
					"backstep_refund": 0.42,
					"vault_refund": 0.32,
					"crescent_refund": 0.36,
					"momentum": 1,
					"edge": 1,
					"mark": "shadow",
				}
			if mist_pressure > 0:
				return {
					"label": "Mist form",
					"log": "Dojo footwork catches the mist rhythm: feint, vault, and crescent timing recover.",
					"color": Color(0.72, 1.0, 0.96, 1.0),
					"score_bonus": 24 + close_pressure * 3 + mist_pressure * 14,
					"feint_refund": 0.55,
					"backstep_refund": 0.30,
					"vault_refund": 0.30,
					"crescent_refund": 0.32,
					"momentum": 1,
					"edge": 1,
					"mark": "mist",
				}
			if rail_duel_pressure > 0 or combo_pressure > 0 or echo_duel_pressure > 0:
				return {
					"label": "Rail form" if rail_duel_pressure > 0 else ("Echo chain" if echo_duel_pressure > 0 else "Combo form"),
					"log": "Dojo pressure turns the duel chain into sharper feints, ripostes, and crescent timing.",
					"color": Color(0.58, 1.0, 0.94, 1.0) if rail_duel_pressure > 0 else Color(0.82, 0.72, 1.0, 1.0),
					"score_bonus": 24 + rail_duel_pressure * 14 + combo_pressure * 8 + echo_duel_pressure * 12,
					"feint_refund": 0.42,
					"riposte_refund": 0.38,
					"backstep_refund": 0.24,
					"crescent_refund": 0.36,
					"whirl_refund": 0.20 if combo_pressure > 0 else 0.0,
					"edge": 1,
					"momentum": 1,
					"mark": "flow" if combo_pressure > 0 or echo_duel_pressure > 0 else "lane",
				}
			if close_pressure >= 5 or echo_pressure > 0 or shadow_blade_pressure > 0 or mirage_pressure > 0:
				return {
					"label": "Mirage mastery" if mirage_pressure > 0 else ("Shadow mastery" if shadow_blade_pressure > 0 else ("Flow mastery" if echo_pressure <= 0 else "Echo mastery")),
					"log": "Dojo pressure drills your close-range chain into a sharper rhythm.",
					"color": Color(0.82, 0.72, 1.0, 1.0) if mirage_pressure > 0 else (Color(0.84, 0.66, 1.0, 1.0) if shadow_blade_pressure > 0 else Color(0.58, 1.0, 0.86, 1.0)),
					"score_bonus": 20 + close_pressure * 3 + echo_pressure * 8 + shadow_blade_pressure * 10 + mirage_pressure * 14,
					"feint_refund": 0.54 if mirage_pressure > 0 else (0.50 if shadow_blade_pressure > 0 else (0.45 if echo_pressure > 0 else 0.20)),
					"backstep_refund": 0.36 if mirage_pressure > 0 else 0.0,
					"crescent_refund": 0.36 if mirage_pressure > 0 else 0.32,
					"whirl_refund": 0.24,
					"momentum": 1,
					"edge": 1 if echo_pressure > 0 or shadow_blade_pressure > 0 or mirage_pressure > 0 else 0,
					"mark": "shadow" if shadow_blade_pressure > 0 or mirage_pressure > 0 else "flow",
				}
		"waystone":
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Wind anchored",
					"log": "The waystone pins leap pressure into a safer route anchor.",
					"color": Color(0.58, 1.0, 0.96, 1.0),
					"score_bonus": 18 + gale_pressure * 12 + aerial_pressure * 3,
					"dash_refund": 0.20,
					"vault_refund": 0.30,
					"backstep_refund": 0.22,
					"guard_refund": 0.18,
					"barrier": 1 if gale_pressure > 0 else 0,
					"mark": "wind",
				}
			if harvest_pressure > 0:
				return {
					"label": "Harvest anchored",
					"log": "The waystone pins the harvest route; guard and Rune Cleave recover cleanly.",
					"color": Color(1.0, 0.76, 0.30, 1.0),
					"score_bonus": 22 + harvest_pressure * 14 + int(threat_profile.get("rift", 0)) * 4,
					"guard_refund": 0.28,
					"dash_refund": 0.20,
					"rune_cleave_refund": 0.34,
					"barrier": 1,
					"arc": 1 if harvest_pressure >= 2 else 0,
					"mark": "route",
				}
			if control_pressure >= 4:
				return {
					"label": "Route mastery",
					"log": "Control pressure collapses into a stable route read.",
					"color": Color(0.72, 1.0, 0.92, 1.0),
					"score_bonus": 16 + control_pressure * 4,
					"dash_refund": 0.28,
					"guard_refund": 0.24,
					"barrier": 1,
					"mark": "route",
				}
		"forge":
			var metal_pressure := lane_pressure + int(threat_profile.get("brace", 0)) + int(threat_profile.get("ward", 0))
			if metal_pressure >= 3 or command_pressure > 0:
				return {
					"label": "Tempered edge" if metal_pressure >= 3 else "Command temper",
					"log": "Forge pressure tempers the next weapon chain into a sharper line.",
					"color": Color(1.0, 0.78, 0.28, 1.0),
					"score_bonus": 18 + metal_pressure * 5 + command_pressure * 7,
					"crescent_refund": 0.30,
					"sunder_refund": 0.28,
					"rune_cleave_refund": 0.22 if int(threat_profile.get("rune", 0)) > 0 or int(threat_profile.get("ward", 0)) > 0 else 0.0,
					"edge": 1,
					"arc": 1 if int(threat_profile.get("rune", 0)) > 0 else 0,
					"mark": "forge",
				}
		"treasure":
			var prize_pressure := ranged_pressure + control_pressure + support_pressure
			if prize_pressure >= 5 or int(threat_profile.get("ambush", 0)) >= 2:
				return {
					"label": "Prize read",
					"log": "The cache is secured under pressure; the next commitment is easier to line up.",
					"color": Color(1.0, 0.86, 0.34, 1.0),
					"score_bonus": 20 + prize_pressure * 3,
					"focus_refund": 0.30,
					"vault_refund": 0.20 if ranged_pressure > 0 else 0.0,
					"guard_refund": 0.18 if control_pressure > 0 else 0.0,
					"momentum": 1,
					"mark": "cache",
				}
		"fountain":
			var affliction_pressure := int(threat_profile.get("frost", 0)) + int(threat_profile.get("fire", 0)) + int(threat_profile.get("miasma", 0)) + int(threat_profile.get("plague", 0)) + int(threat_profile.get("siphon", 0))
			if affliction_pressure >= 2 or support_pressure >= 3:
				return {
					"label": "Clear breath",
					"log": "The fountain steadies lingering afflictions and gives your guard a clean reset.",
					"color": Color(0.58, 1.0, 0.86, 1.0),
					"score_bonus": 16 + affliction_pressure * 6 + support_pressure * 3,
					"guard_refund": 0.26,
					"dash_refund": 0.20,
					"barrier": 1 if affliction_pressure >= 3 else 0,
					"mark": "water",
				}
		"shrine":
			if ritual_pressure >= 2 or prism_pressure > 0 or int(threat_profile.get("rune", 0)) > 0:
				return {
					"label": "Rite mastery" if ritual_pressure > 0 else ("Prism oath" if prism_pressure > 0 else "Seal oath"),
					"log": "Shrine pressure resolves into a steadier oath rhythm and a cleaner Arc release.",
					"color": Color(0.92, 0.78, 1.0, 1.0) if ritual_pressure > 0 else Color(0.78, 1.0, 1.0, 1.0),
					"score_bonus": 18 + ritual_pressure * 7 + prism_pressure * 10 + int(threat_profile.get("rune", 0)) * 5,
					"guard_refund": 0.22,
					"focus_refund": 0.22,
					"crescent_refund": 0.24,
					"rune_cleave_refund": 0.28 if ritual_pressure > 0 or int(threat_profile.get("rune", 0)) > 0 else 0.0,
					"arc": 1,
					"barrier": 1 if prism_pressure > 0 else 0,
					"mark": "route" if prism_pressure > 0 else "flow",
				}
		"hazard":
			if plague_pressure > 0 or miasma_pressure >= 2 or blightbound_pressure > 0:
				return {
					"label": "Blight mastery" if blightbound_pressure > 0 else ("Plague mastery" if plague_pressure > 0 else "Miasma mastery"),
					"log": "The blightbound hazard pattern is solved; miasma pressure turns into cleave tempo." if blightbound_pressure > 0 else "The toxic hazard pattern is solved; Whirl, Guard, and route tempo recover.",
					"color": Color(0.72, 1.0, 0.42, 1.0),
					"score_bonus": 20 + plague_pressure * 14 + miasma_pressure * 6 + blightbound_pressure * 18,
					"guard_refund": 0.32 if blightbound_pressure > 0 else 0.28,
					"dash_refund": 0.24,
					"whirl_refund": 0.38 if blightbound_pressure > 0 else 0.30,
					"crescent_refund": 0.18 if blightbound_pressure > 0 else 0.0,
					"rune_cleave_refund": 0.30 if blightbound_pressure > 0 else (0.20 if plague_pressure > 0 else 0.0),
					"arc": 1 if plague_pressure > 0 or blightbound_pressure > 0 else 0,
					"momentum": 1,
					"mark": "plague",
				}
			if frost_pressure > 0 or frostbound_pressure > 0:
				return {
					"label": "Frostbound mastery" if frostbound_pressure > 0 else "Frost mastery",
					"log": "The frostbound snare pattern is solved; thawed footwork turns into a cleaner counter step." if frostbound_pressure > 0 else "The frost snare pattern is solved; your step thaws into a safer exit.",
					"color": Color(0.58, 0.96, 1.0, 1.0),
					"score_bonus": 18 + frost_pressure * 12 + frostbound_pressure * 16,
					"guard_refund": 0.28 if frostbound_pressure > 0 else 0.24,
					"dash_refund": 0.28,
					"backstep_refund": 0.36 if frostbound_pressure > 0 else 0.28,
					"vault_refund": 0.20,
					"crescent_refund": 0.20 if frostbound_pressure > 0 else 0.0,
					"rune_cleave_refund": 0.12 if frostbound_pressure > 0 else 0.0,
					"edge": 1 if frostbound_pressure > 0 else 0,
					"momentum": 1,
					"mark": "frost",
				}
			if harvest_pressure > 0:
				return {
					"label": "Harvest mastery",
					"log": "The harvest pattern is solved; route pressure turns into Arc and a cleaner cleave.",
					"color": Color(1.0, 0.68, 0.24, 1.0),
					"score_bonus": 22 + harvest_pressure * 14 + int(threat_profile.get("rift", 0)) * 5,
					"guard_refund": 0.26,
					"dash_refund": 0.22,
					"sunder_refund": 0.24,
					"rune_cleave_refund": 0.36,
					"arc": 1,
					"momentum": 1,
					"mark": "hazard",
				}
			if storm_pressure > 0 or shock_pressure >= 2:
				return {
					"label": "Storm mastery" if storm_pressure > 0 else "Shock mastery",
					"log": "The charged floor pattern is grounded; Guard, Riposte, and Arc recover.",
					"color": Color(0.72, 1.0, 1.0, 1.0) if storm_pressure > 0 else Color(0.58, 1.0, 1.0, 1.0),
					"score_bonus": 18 + shock_pressure * 6 + storm_pressure * 12,
					"guard_refund": 0.30,
					"riposte_refund": 0.28,
					"dash_refund": 0.18,
					"arc": 1 if storm_pressure > 0 else 0,
					"momentum": 1,
					"mark": "storm",
				}
			if hazard_pressure >= 5:
				return {
					"label": "Hazard mastery",
					"log": "The hazard pattern is solved; your next counter comes up clean.",
					"color": Color(0.54, 1.0, 0.82, 1.0),
					"score_bonus": 14 + hazard_pressure * 4,
					"guard_refund": 0.26,
					"riposte_refund": 0.24,
					"momentum": 1,
					"mark": "hazard",
				}
		"bastion":
			if int(threat_profile.get("brace", 0)) + int(threat_profile.get("ward", 0)) >= 3:
				return {
					"label": "Brace mastery",
					"log": "Bastion geometry resolves into a stronger guard read.",
					"color": Color(1.0, 0.86, 0.36, 1.0),
					"score_bonus": 20,
					"guard_refund": 0.25,
					"sunder_refund": 0.25,
					"edge": 1,
					"mark": "brace",
				}
		"exit":
			if boss_pressure > 0:
				return {
					"label": "Boss mastery",
					"log": "The boss chamber resolves: counter lanes, Arc, and blade timing carry into the next floor.",
					"color": Color(1.0, 0.86, 0.34, 1.0),
					"score_bonus": 34 + boss_pressure * 18 + int(threat_profile.get("brace", 0)) * 4,
					"guard_refund": 0.30,
					"riposte_refund": 0.34,
					"sunder_refund": 0.28,
					"rune_cleave_refund": 0.24,
					"crescent_refund": 0.24,
					"arc": 1,
					"edge": 1,
					"momentum": 1,
					"barrier": 1,
					"mark": "boss_lane",
				}
	return {}


static func hazard_score(level_index: int, disarmed: int, purified: int) -> int:
	return _base_score("hazard") + level_index * _score_per_level("hazard") + disarmed * 20 + purified * 35


static func _base_score(role: String) -> int:
	match role:
		"ambush":
			return 55
		"bastion":
			return 52
		"exit":
			return 68
		"gallery":
			return 49
		"command":
			return 51
		"overlook":
			return 46
		"armory":
			return 48
		"dojo":
			return 50
		"forge":
			return 45
		"treasure":
			return 45
		"scout":
			return 42
		"waystone":
			return 40
		"shrine":
			return 43
		"fountain":
			return 34
		"hazard":
			return 30
	return 28


static func _score_per_level(role: String) -> int:
	match role:
		"ambush":
			return 10
		"exit":
			return 12
		"bastion":
			return 9
		"armory", "dojo", "forge":
			return 9
		"treasure", "scout", "overlook", "gallery", "command", "waystone", "shrine":
			return 8
	return 6


static func _score_color(role: String) -> Color:
	match role:
		"scout", "overlook", "gallery", "waystone", "shrine":
			return Color(0.62, 1.0, 0.86, 1.0)
		"command":
			return Color(1.0, 0.72, 0.30, 1.0)
		"exit":
			return Color(1.0, 0.86, 0.34, 1.0)
		"ambush", "bastion", "armory", "dojo", "forge", "treasure":
			return Color(1.0, 0.82, 0.28, 1.0)
		"hazard":
			return Color(0.52, 1.0, 0.84, 1.0)
		"fountain":
			return Color(0.54, 1.0, 0.78, 1.0)
	return Color(0.90, 0.86, 0.68, 1.0)


static func _player_label(role: String) -> String:
	match role:
		"ambush":
			return "Momentum"
		"bastion":
			return "Bastion broken"
		"exit":
			return "Gate opened"
		"scout":
			return "Scouted"
		"overlook":
			return "Sight read"
		"gallery":
			return "Line drilled"
		"command":
			return "Command broken"
		"forge":
			return "Edge"
		"armory":
			return "Blades ready"
		"dojo":
			return "Combo drilled"
		"waystone":
			return "Route stable"
		"shrine":
			return "Oath bound"
		"hazard":
			return "Riposte"
	return ""


static func _player_label_color(role: String) -> Color:
	match role:
		"scout", "overlook", "gallery", "waystone", "shrine":
			return Color(0.62, 1.0, 0.86, 1.0)
		"command":
			return Color(1.0, 0.70, 0.34, 1.0)
		"ambush", "bastion", "armory", "dojo", "forge", "exit":
			return Color(1.0, 0.82, 0.28, 1.0)
		"hazard":
			return Color(1.0, 0.72, 0.28, 1.0)
	return Color(0.90, 0.86, 0.68, 1.0)


static func _clear_log(role: String, threat_profile: Dictionary) -> String:
	match role:
		"ambush":
			if int(threat_profile.get("mist_dance", 0)) > 0:
				return "Mist ambush cleared: the veil breaks, footwork resets, and feint timing sharpens."
			if int(threat_profile.get("gale", 0)) > 0 or int(threat_profile.get("aerial", 0)) >= 2:
				return "Aerial ambush cleared: leap angles are caught, Vault recovers, and footwork resets."
			return "Ambush cleared: momentum surges, footwork resets, and Guard recovers."
		"bastion":
			return "Bastion cleared: shield pressure breaks, Guard steadies, and Sunder/Rune Cleave recover."
		"exit":
			if int(threat_profile.get("boss", 0)) > 0:
				return "Boss chamber cleared: the gate opens with Arc, guard, and blade timing restored."
			return "Exit room cleared: the gate steadies and your route opens."
		"scout":
			if int(threat_profile.get("gale", 0)) > 0 or int(threat_profile.get("aerial", 0)) >= 2:
				return "Scout room cleared: leap arcs are mapped and your next Vault route steadies."
			return "Scout room cleared: lanes are mapped and your next action steadies."
		"overlook":
			return "Overlook cleared: sight lines are mapped and Focus Thrust comes back online."
		"gallery":
			if int(threat_profile.get("gale", 0)) > 0:
				return "Gallery cleared: gale lanes are solved, Vault recovers, and the next landing is readable."
			return "Gallery cleared: lane pressure is drilled, Focus Thrust and Riposte recover."
		"command":
			if int(threat_profile.get("command", 0)) >= 3:
				return "Command room cleared: the drumline breaks, Crescent recovers, and tempo turns in your favor."
			return "Command room cleared: rally orders break, Riposte steadies, and Crescent recovers."
		"forge":
			return "Forge room cleared: your edge is honed and Arc charge rises."
		"armory":
			return "Armory cleared: blade skills are ready, and your next combo is armed."
		"dojo":
			if int(threat_profile.get("mist_dance", 0)) > 0:
				return "Dojo cleared: mist footwork becomes a drilled feint route, sweep seal, and sharper combo."
			if int(threat_profile.get("gale", 0)) > 0 or int(threat_profile.get("aerial", 0)) >= 2:
				return "Dojo cleared: aerial pressure becomes a drilled catch step, Vault route, and sweep timing."
			if int(threat_profile.get("close", 0)) >= 4:
				return "Dojo cleared: close pressure becomes Crescent Flow, sweep seals, and a drilled combo."
			return "Dojo cleared: your combo is drilled, a sweep seal is armed, and attack skills recover."
		"waystone":
			if int(threat_profile.get("gale", 0)) > 0 or int(threat_profile.get("aerial", 0)) >= 2:
				return "Waystone room cleared: wind pressure anchors into a safer route."
			if int(threat_profile.get("control", 0)) > 0:
				return "Waystone room cleared: the route steadies against control pressure."
			return "Waystone room cleared: the route steadies and your cooldowns ease."
		"shrine":
			return "Shrine room cleared: your oath rhythm restores guard, focus, and arc."
		"hazard":
			if int(threat_profile.get("plague", 0)) > 0:
				return "Hazard room cleared: the plague bloom pattern collapses and the route clears."
			if int(threat_profile.get("miasma", 0)) >= 2:
				return "Hazard room cleared: miasma pockets thin out and your next route steadies."
			if int(threat_profile.get("frost", 0)) > 0:
				return "Hazard room cleared: frost snares thaw and your footwork recovers."
			if int(threat_profile.get("harvest", 0)) > 0:
				return "Hazard room cleared: the harvest line collapses, Arc rises, and Rune Cleave recovers."
			return "Hazard room cleared: traps quiet down and your guard recovers."
	return ""
