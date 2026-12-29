extends RefCounted

const CLEARABLE_ROOM_ROLES: Array[String] = ["treasure", "fountain", "hazard", "ambush", "overlook", "gallery", "command", "bastion", "armory", "dojo", "scout", "forge", "waystone", "shrine", "exit"]
const ROOM_ASSIGNMENT_ORDER: Array[String] = ["treasure", "hazard", "ambush", "overlook", "gallery", "command", "bastion", "armory", "dojo", "scout", "fountain", "forge", "waystone", "shrine"]
const ELITE_TRAIT_COUNTER_CACHE_ITEM_TYPES: Array[String] = ["shatter_orb", "sunder_glyph", "bastion_chisel", "guard_lantern", "vault_emblem", "wind_pin", "anchor_charm", "rain_charm", "frost_vial", "parry_bell", "seal_charm", "arc_prism", "silence_chime", "war_standard", "tempo_sigil", "storm_glass", "grounding_rod", "thaw_charm", "mirage_fan", "smoke_bomb", "shadow_sash", "antidote_herb", "purity_salt"]
const THREAT_RESPONSE_ITEM_TYPES: Array[String] = ["stone_salve", "rift_clamp", "route_chalk", "sunder_glyph", "shatter_orb", "clock_key", "prism_needle", "glass_prism", "hourglass", "flare", "shadow_sash", "smoke_bomb", "parry_bell", "wind_pin", "mirage_fan", "grave_salt", "aegis_shard", "rite_blade", "silence_chime", "hex_ward", "oath_lens", "guard_lantern", "war_standard", "tempo_sigil", "mender_bell", "bastion_chisel", "rain_charm", "iron_thorn", "keen_whetstone", "combo_orb", "echo_mark", "vault_emblem", "sweep_seal", "lance_charm", "line_sigil", "rail_spike", "anchor_charm", "lockbreaker_key", "seal_charm", "arc_prism", "storm_glass", "grounding_rod", "antidote_herb", "purity_salt", "frost_vial", "thaw_charm", "lantern", "sight_lens"]
const THREAT_RESPONSE_ENEMY_ROLES: Array[String] = ["sapper", "timekeeper", "stalker", "summoner", "siphoner", "hexbinder", "oracle", "sentinel", "herald", "mender", "warder", "charger", "breaker", "duelist", "sweeper", "lancer", "leaper", "binder", "runesmith", "conductor", "spore", "igniter", "trapper", "marksman", "bombardier", "caster", "mirror"]
const THREAT_RESPONSE_ENEMY_TYPES: Array[String] = ["rift_harvester", "cinder_bastion", "clockwarden", "crystal_warden", "glass_mender", "shadow_fencer", "mist_dancer", "vault_skulker", "oath_archon", "ash_bulwark", "gate_mason", "shield_captain", "thorn_sentinel", "blade_dancer", "echo_duelist", "combo_wraith", "gate_lancer", "prism_lancer", "rail_duelist", "pike_captain", "line_watcher", "prism_jailer", "storm_channeler", "plague_bloom", "frostbinder", "deadeye"]
const THREAT_RESPONSE_ROOM_ROLES: Array[String] = ["bastion", "dojo", "gallery"]
const ROOM_ENTRY_ELITE_PROFILES := {
	"frostbound": {"label": "Frostbound", "tactic": "thaw break", "kind": "frostbound"},
	"stormcharged": {"label": "Stormcharged", "tactic": "ground surge", "kind": "stormcharged"},
	"blightbound": {"label": "Blightbound", "tactic": "purify bloom", "kind": "blightbound"},
	"volatile": {"label": "Volatile", "tactic": "cool volatile", "kind": "volatile"},
}
const ROOM_ENTRY_TYPE_PROFILES := {
	"frostbinder": {"label": "Frost snare", "tactic": "thaw line", "kind": "frost"},
	"storm_channeler": {"label": "Storm conduit", "tactic": "ground conduit", "kind": "storm"},
	"plague_bloom": {"label": "Plague bloom", "tactic": "purify miasma", "kind": "plague"},
	"prism_jailer": {"label": "Prism jailer", "tactic": "break prism lock", "kind": "jailer"},
	"rift_harvester": {"label": "Rift harvest", "tactic": "clamp rift", "kind": "harvest"},
	"glass_mender": {"label": "Glass mend", "tactic": "break glass support", "kind": "glass_support"},
	"crystal_warden": {"label": "Crystal prism", "tactic": "unlock prism", "kind": "prism"},
	"clockwarden": {"label": "Clock ward", "tactic": "break clock", "kind": "clock"},
	"ember_archon": {"label": "Archfire", "tactic": "douse archfire", "kind": "archfire"},
	"cinder_bastion": {"label": "Cinder bastion", "tactic": "douse crossfire", "kind": "cinder"},
	"ash_bulwark": {"label": "Ash bulwark", "tactic": "chisel ash wall", "kind": "ash"},
	"shadow_fencer": {"label": "Shadow fencer", "tactic": "flare shadow", "kind": "shadow"},
	"vault_skulker": {"label": "Vault skulker", "tactic": "deny vault", "kind": "vault"},
	"mist_dancer": {"label": "Mist dancer", "tactic": "cut mist feint", "kind": "mist"},
	"blade_dancer": {"label": "Blade dancer", "tactic": "parry dance", "kind": "blade"},
	"echo_duelist": {"label": "Echo duel", "tactic": "break echo", "kind": "echo"},
	"combo_wraith": {"label": "Combo wraith", "tactic": "break combo", "kind": "combo"},
	"rail_duelist": {"label": "Rail duel", "tactic": "break rail lane", "kind": "rail"},
	"gate_lancer": {"label": "Gate lance", "tactic": "route gate lance", "kind": "gate_lance"},
	"prism_lancer": {"label": "Prism lance", "tactic": "break prism lane", "kind": "prism_lance"},
	"pike_captain": {"label": "Pike captain", "tactic": "slip pike line", "kind": "pike"},
	"line_watcher": {"label": "Line watcher", "tactic": "break sightline", "kind": "watcher"},
	"deadeye": {"label": "Deadeye", "tactic": "break aim", "kind": "deadeye"},
}


static func is_clearable_room_role(role: String) -> bool:
	return CLEARABLE_ROOM_ROLES.has(role)


static func desired_room_role_counts(level_def: Dictionary, level_index: int, level_count: int) -> Dictionary:
	var gear_items: Array = level_def.get("gear", [])
	var special_items: Array = level_def.get("special_items", [])
	var treasure_count := 0
	if int(level_def.get("chests", 0)) > 0 or not gear_items.is_empty() or not special_items.is_empty():
		treasure_count = 1
	if int(level_def.get("chests", 0)) >= 2:
		treasure_count = 2

	var hazard_count := 0
	if int(level_def.get("traps", 0)) > 0 or int(level_def.get("rune_seals", 0)) > 0 or int(level_def.get("embers", 0)) > 0:
		hazard_count = 1
	if int(level_def.get("traps", 0)) >= 5 or int(level_def.get("rune_seals", 0)) >= 2:
		hazard_count = 2

	var ambush_count := 0
	if level_index >= 1:
		ambush_count = 1
	if level_index >= 4:
		ambush_count = 2

	var overlook_pressure := _enemy_group_count(level_def, ["marksman", "deadeye", "line_watcher", "lancer", "gate_lancer", "prism_lancer", "bombardier", "conductor", "storm_channeler"])
	var overlook_count := 1 if level_index >= 2 and overlook_pressure >= 2 and int(level_def.get("room_count", 0)) >= 9 else 0
	var gallery_pressure := _enemy_group_count(level_def, ["lancer", "pike_captain", "gate_lancer", "prism_lancer", "line_watcher", "rail_duelist", "breaker", "duelist", "blade_dancer", "echo_duelist", "shadow_fencer", "vault_skulker", "mist_dancer"])
	var gallery_count := 1 if level_index >= 2 and gallery_pressure >= 2 and int(level_def.get("room_count", 0)) >= 9 else 0
	var command_pressure := _enemy_group_count(level_def, ["herald", "standard_bearer", "war_drummer"])
	var command_count := 1 if level_index >= 3 and command_pressure >= 2 and int(level_def.get("room_count", 0)) >= 9 else 0
	var bastion_pressure := _enemy_group_count(level_def, ["sentinel", "thorn_sentinel", "shield_captain", "ash_bulwark", "warder", "gate_mason", "clockwarden", "crystal_warden", "prism_jailer"])
	var bastion_count := 1 if level_index >= 3 and bastion_pressure > 0 and int(level_def.get("room_count", 0)) >= 9 else 0
	var dojo_pressure := _enemy_group_count(level_def, ["reaver", "duelist", "dojo_adept", "blade_dancer", "echo_duelist", "rail_duelist", "shadow_fencer", "vault_skulker", "mist_dancer", "breaker", "lancer", "pike_captain", "gate_lancer", "gale_harrier", "scarab"])
	var shrine_pressure := _enemy_group_count(level_def, ["bonecaller", "siphoner", "hexbinder", "oracle", "oath_archon", "runesmith"])

	var fountain_count := 1 if int(level_def.get("fountains", 0)) > 0 else 0
	var forge_count := 1 if int(level_def.get("forges", 0)) > 0 else 0
	var scout_count := 1 if level_index >= 2 and level_index < level_count - 1 else 0
	var waystone_count := 1 if level_index >= 1 and int(level_def.get("room_count", 0)) >= 8 else 0
	var room_capacity := maxi(int(level_def.get("room_count", 0)) - 2, 0)
	var planned_roles := treasure_count + hazard_count + ambush_count + overlook_count + gallery_count + command_count + bastion_count + scout_count + fountain_count + forge_count + waystone_count
	if planned_roles > room_capacity:
		bastion_count = 0
		planned_roles = treasure_count + hazard_count + ambush_count + overlook_count + gallery_count + command_count + scout_count + fountain_count + forge_count + waystone_count
	if planned_roles > room_capacity:
		overlook_count = 0
		planned_roles = treasure_count + hazard_count + ambush_count + gallery_count + command_count + scout_count + fountain_count + forge_count + waystone_count
	if planned_roles > room_capacity:
		gallery_count = 0
		planned_roles = treasure_count + hazard_count + ambush_count + command_count + scout_count + fountain_count + forge_count + waystone_count
	if planned_roles > room_capacity:
		command_count = 0
		planned_roles = treasure_count + hazard_count + ambush_count + scout_count + fountain_count + forge_count + waystone_count
	var armory_count := 1 if level_index >= 1 and int(level_def.get("room_count", 0)) >= 8 and planned_roles < room_capacity else 0
	planned_roles += armory_count
	var dojo_count := 0
	var dojo_requested := level_index >= 2 and int(level_def.get("room_count", 0)) >= 9 and (level_index >= 3 or dojo_pressure >= 2)
	if dojo_requested and planned_roles < room_capacity:
		dojo_count = 1
		planned_roles += dojo_count
	elif dojo_requested and dojo_pressure >= 3 and armory_count > 0:
		armory_count = 0
		dojo_count = 1
	var shrine_count := 0
	var shrine_requested := int(level_def.get("room_count", 0)) >= 9 and (level_index >= 3 or (level_index >= 2 and shrine_pressure >= 2))
	if shrine_requested and planned_roles < room_capacity:
		shrine_count = 1
		planned_roles += shrine_count
	elif shrine_requested and shrine_pressure >= 3 and armory_count > 0:
		armory_count = 0
		shrine_count = 1
	return {
		"treasure": treasure_count,
		"hazard": hazard_count,
		"ambush": ambush_count,
		"overlook": overlook_count,
		"gallery": gallery_count,
		"command": command_count,
		"bastion": bastion_count,
		"armory": armory_count,
		"dojo": dojo_count,
		"scout": scout_count,
		"waystone": waystone_count,
		"fountain": fountain_count,
		"forge": forge_count,
		"shrine": shrine_count,
	}


static func build_room_roles(room_count: int, level_def: Dictionary, level_index: int, level_count: int, shuffled_candidates: Array[int]) -> Dictionary:
	var roles: Dictionary = {}
	if room_count <= 0:
		return roles

	roles[0] = "start"
	if room_count > 1:
		roles[room_count - 1] = "exit"

	var role_counts := desired_room_role_counts(level_def, level_index, level_count)
	var candidates: Array[int] = shuffled_candidates.duplicate()
	for role in ROOM_ASSIGNMENT_ORDER:
		_assign_role_candidates(roles, candidates, role, int(role_counts.get(role, 0)), room_count)
	return roles


static func threat_response_cache_limit(level_index: int, pressure_score: int) -> int:
	if level_index >= 3 and pressure_score >= 9:
		return 2
	return 1


static func route_relief_pressure_score(counter_pressure_score: int, trap_count: int, rune_seal_count: int, elite_count: int) -> int:
	return counter_pressure_score + maxi(trap_count, 0) + maxi(rune_seal_count, 0) * 2 + maxi(elite_count, 0) * 2


static func route_relief_cache_items(level_index: int, pressure_score: int, potion_count: int, planned_potion_count: int, ward_count: int) -> Array[String]:
	var selected: Array[String] = []
	if level_index < 2 or pressure_score < 8:
		return selected
	if potion_count < planned_potion_count + 2:
		selected.append("potion")
	else:
		selected.append("ward")
	if level_index >= 4 and pressure_score >= 14:
		selected.append("ward" if ward_count < 2 else "coin")
	return selected


static func room_pacing_relief_plans(room_summaries: Array[Dictionary], level_index: int, item_counts: Dictionary, max_owned: int = 2) -> Array[Dictionary]:
	var plans: Array[Dictionary] = []
	if level_index <= 0 or room_summaries.is_empty():
		return plans
	var plan_limit := 2 if level_index >= 4 else 1
	var pending_score := 0
	var pending_tag := ""
	var pending_source_room := -1
	var pending_streak := 0
	var owned_counts := item_counts.duplicate()
	for summary in room_summaries:
		var score := room_pacing_pressure_score(summary, level_index)
		if _is_room_pacing_pressure_peak(summary, score, level_index):
			pending_streak += 1
			if score >= pending_score:
				pending_score = score
				pending_tag = str(summary.get("combo_tag", ""))
				pending_source_room = int(summary.get("room_index", -1))
			continue
		if pending_score > 0 and _can_receive_room_pacing_relief(summary, score):
			var item_type := _room_pacing_relief_item(summary, pending_tag, pending_score, owned_counts, max_owned)
			if item_type != "":
				plans.append({
					"room_index": int(summary.get("room_index", -1)),
					"source_room": pending_source_room,
					"item_type": item_type,
					"pressure_score": pending_score,
					"combo_tag": pending_tag,
					"streak": pending_streak,
					"label": _room_pacing_relief_label(pending_tag, pending_streak),
				})
				owned_counts[item_type] = int(owned_counts.get(item_type, 0)) + 1
				if plans.size() >= plan_limit:
					return plans
			pending_score = 0
			pending_tag = ""
			pending_source_room = -1
			pending_streak = 0
		elif score <= 4:
			pending_score = 0
			pending_tag = ""
			pending_source_room = -1
			pending_streak = 0
	return plans


static func room_pacing_forecast_plans(room_summaries: Array[Dictionary], level_index: int, item_counts: Dictionary, max_owned: int = 2) -> Array[Dictionary]:
	var plans: Array[Dictionary] = []
	if level_index < 2 or room_summaries.size() < 3:
		return plans
	var plan_limit := 2 if level_index >= 5 else 1
	var owned_counts := item_counts.duplicate()
	for pressure_index in range(1, room_summaries.size()):
		var pressure_summary: Dictionary = room_summaries[pressure_index]
		var pressure_score := room_pacing_pressure_score(pressure_summary, level_index)
		if not _is_room_pacing_pressure_peak(pressure_summary, pressure_score, level_index):
			continue
		var room_index := _room_pacing_forecast_receiver_index(room_summaries, pressure_index, level_index)
		if room_index < 0:
			continue
		var receiver_summary: Dictionary = room_summaries[room_index]
		var combo_tag := str(pressure_summary.get("combo_tag", ""))
		var item_type := _room_pacing_relief_item(receiver_summary, combo_tag, pressure_score, owned_counts, max_owned)
		if item_type == "":
			continue
		plans.append({
			"room_index": int(receiver_summary.get("room_index", room_index)),
			"target_room": int(pressure_summary.get("room_index", pressure_index)),
			"item_type": item_type,
			"pressure_score": pressure_score,
			"combo_tag": combo_tag,
			"label": _room_pacing_forecast_label(combo_tag, pressure_score),
		})
		owned_counts[item_type] = int(owned_counts.get(item_type, 0)) + 1
		if plans.size() >= plan_limit:
			return plans
	return plans


static func room_pacing_chain_buffer_plans(room_summaries: Array[Dictionary], level_index: int, item_counts: Dictionary, max_owned: int = 2) -> Array[Dictionary]:
	var plans: Array[Dictionary] = []
	if level_index < 2 or room_summaries.size() < 3:
		return plans
	var plan_limit := 2 if level_index >= 5 else 1
	var owned_counts := item_counts.duplicate()
	var planned_rooms := {}
	for index in range(1, room_summaries.size()):
		var current_summary: Dictionary = room_summaries[index]
		var current_score := room_pacing_pressure_score(current_summary, level_index)
		var current_peak := _is_room_pacing_pressure_peak(current_summary, current_score, level_index)
		var next_index := index + 1
		var next_summary: Dictionary = {}
		var next_score := 0
		var next_peak := false
		if next_index < room_summaries.size():
			next_summary = room_summaries[next_index]
			next_score = room_pacing_pressure_score(next_summary, level_index)
			next_peak = _is_room_pacing_pressure_peak(next_summary, next_score, level_index)
		var previous_summary: Dictionary = room_summaries[index - 1]
		var previous_score := room_pacing_pressure_score(previous_summary, level_index)
		var previous_peak := _is_room_pacing_pressure_peak(previous_summary, previous_score, level_index)
		var plan := _room_pacing_gap_buffer_plan(room_summaries, index, current_summary, current_score, previous_summary, previous_score, previous_peak, next_summary, next_score, next_peak, owned_counts, max_owned)
		if plan.is_empty() and current_peak and next_peak:
			plan = _room_pacing_chain_buffer_plan(room_summaries, index, current_summary, current_score, next_summary, next_score, level_index, owned_counts, max_owned)
		if plan.is_empty():
			continue
		var room_index := int(plan.get("room_index", -1))
		if room_index < 0 or planned_rooms.has(room_index):
			continue
		plans.append(plan)
		planned_rooms[room_index] = true
		var item_type := str(plan.get("item_type", ""))
		if item_type != "":
			owned_counts[item_type] = int(owned_counts.get(item_type, 0)) + 1
		if plans.size() >= plan_limit:
			return plans
	return plans


static func room_pacing_pressure_score(summary: Dictionary, level_index: int) -> int:
	var role := str(summary.get("role", ""))
	var enemy_count := int(summary.get("enemy_count", 0))
	var elite_count := int(summary.get("elite_count", 0))
	var combo_severity := int(summary.get("combo_severity", 0))
	var pressure_ratio := float(summary.get("pressure_ratio", 0.0))
	var score := enemy_count + int(round(pressure_ratio * 4.0)) + combo_severity + elite_count * 2
	if role == "hazard" or role == "ambush" or role == "gallery" or role == "command" or role == "bastion" or role == "dojo" or role == "shrine":
		score += 1
	if bool(summary.get("has_boss", false)):
		score += 3
	if level_index >= 4 and combo_severity >= 3:
		score += 1
	return score


static func room_pacing_entry_profile(room_summaries: Array[Dictionary], room_index: int, level_index: int) -> Dictionary:
	if room_index < 0 or room_index >= room_summaries.size():
		return {}
	var current_summary: Dictionary = room_summaries[room_index]
	var current_score := room_pacing_pressure_score(current_summary, level_index)
	var current_peak := _is_room_pacing_pressure_peak(current_summary, current_score, level_index)
	var next_index := room_index + 1
	var next_summary: Dictionary = {}
	var next_score := 0
	var next_peak := false
	if next_index < room_summaries.size():
		next_summary = room_summaries[next_index]
		next_score = room_pacing_pressure_score(next_summary, level_index)
		next_peak = _is_room_pacing_pressure_peak(next_summary, next_score, level_index)
	var follow_index := room_index + 2
	var follow_summary: Dictionary = {}
	var follow_score := 0
	var follow_peak := false
	if follow_index < room_summaries.size():
		follow_summary = room_summaries[follow_index]
		follow_score = room_pacing_pressure_score(follow_summary, level_index)
		follow_peak = _is_room_pacing_pressure_peak(follow_summary, follow_score, level_index)

	var kind := ""
	var label := ""
	var tactic := ""
	var target_room := -1
	var target_tag := ""
	var target_score := 0
	var chain_count := 0
	var previous_summary: Dictionary = {}
	var previous_score := 0
	var previous_peak := false
	if room_index > 0:
		previous_summary = room_summaries[room_index - 1]
		previous_score = room_pacing_pressure_score(previous_summary, level_index)
		previous_peak = _is_room_pacing_pressure_peak(previous_summary, previous_score, level_index)
	if not current_peak and previous_peak and next_peak and (_can_receive_room_pacing_relief(current_summary, current_score) or _can_receive_room_pacing_forecast(current_summary, current_score)):
		kind = "buffer"
		label = "Chain buffer"
		tactic = "bank one answer"
		target_room = next_index
		target_tag = _stronger_room_pacing_combo_tag(previous_summary, previous_score, next_summary, next_score)
		target_score = maxi(previous_score, next_score)
		chain_count = 2
	elif current_peak and next_peak:
		kind = "chain"
		label = "Chain pressure"
		tactic = "spend answers cleanly"
		target_room = next_index
		target_tag = str(next_summary.get("combo_tag", current_summary.get("combo_tag", "")))
		target_score = next_score
		chain_count = 2 + (1 if follow_peak else 0)
	elif current_peak and follow_peak:
		kind = "aftershock"
		label = "Pressure returns"
		tactic = "save one counter"
		target_room = follow_index
		target_tag = str(follow_summary.get("combo_tag", current_summary.get("combo_tag", "")))
		target_score = follow_score
		chain_count = 2
	elif not current_peak and next_peak:
		kind = "forecast"
		label = "Next room spikes"
		tactic = "enter with tempo"
		target_room = next_index
		target_tag = str(next_summary.get("combo_tag", ""))
		target_score = next_score
		chain_count = 1 + (1 if follow_peak else 0)
	elif not current_peak and follow_peak and _can_receive_room_pacing_forecast(current_summary, current_score):
		kind = "prepare"
		label = "Pressure ahead"
		tactic = "take the route read"
		target_room = follow_index
		target_tag = str(follow_summary.get("combo_tag", ""))
		target_score = follow_score
		chain_count = 1
	if kind == "":
		return {}
	if target_tag == "":
		target_tag = str(current_summary.get("combo_tag", ""))
	var role := str(current_summary.get("role", ""))
	var intensity := clampf(0.64 + float(maxi(current_score, target_score)) * 0.045 + float(chain_count) * 0.08, 0.68, 1.35)
	return {
		"active": true,
		"kind": kind,
		"label": _room_pacing_entry_label(label, target_tag, chain_count),
		"tactic": tactic,
		"room_index": room_index,
		"target_room": target_room,
		"target_tag": target_tag,
		"current_score": current_score,
		"target_score": target_score,
		"chain_count": chain_count,
		"role": role,
		"intensity": intensity,
	}


static func room_entry_read_profile(room_role: String, enemy_count: int, elite_count: int, dominant_role: String, dominant_role_count: int, combo_profile: Dictionary = {}, combo_answer_count: int = 0, dominant_type: String = "", dominant_elite_trait: String = "") -> Dictionary:
	if enemy_count <= 0:
		return {}
	var combo_tag := str(combo_profile.get("dominant_tag", ""))
	var combo_severity := int(combo_profile.get("severity", 0))
	var priority := enemy_count + elite_count * 2 + combo_severity
	if _is_priority_entry_type(dominant_type) or not _room_entry_elite_profile(dominant_elite_trait).is_empty():
		priority += 1
	var label := _room_entry_read_label(room_role, dominant_role, dominant_role_count, elite_count, combo_tag, combo_severity, combo_answer_count, dominant_type, dominant_elite_trait)
	var tactic := _room_entry_read_tactic(room_role, dominant_role, combo_tag, combo_answer_count, dominant_type, dominant_elite_trait)
	var kind := _room_entry_read_kind(room_role, dominant_role, combo_tag, combo_severity, dominant_type, dominant_elite_trait)
	return {
		"active": true,
		"label": label,
		"tactic": tactic,
		"kind": kind,
		"priority_chain": _room_entry_priority_chain(kind, dominant_role, dominant_type, dominant_elite_trait, combo_tag, combo_severity, combo_answer_count, elite_count),
		"priority": priority,
		"dominant_role": dominant_role,
		"dominant_type": dominant_type,
		"dominant_elite_trait": dominant_elite_trait,
		"dominant_role_count": dominant_role_count,
		"elite_count": elite_count,
		"combo_tag": combo_tag,
		"combo_severity": combo_severity,
		"combo_answer_count": combo_answer_count,
		"high_pressure": priority >= 7 or combo_severity >= 3 or elite_count > 0,
	}


static func _room_entry_priority_chain(kind: String, dominant_role: String, dominant_type: String, dominant_elite_trait: String, combo_tag: String, combo_severity: int, combo_answer_count: int, elite_count: int) -> Array[Dictionary]:
	var chain: Array[Dictionary] = []
	if dominant_elite_trait != "" or elite_count > 0:
		chain.append(_room_entry_priority_step("ELT", "elite", "break elite"))
	var threat_label := _room_entry_priority_abbrev(kind, dominant_role, dominant_type)
	if threat_label != "":
		chain.append(_room_entry_priority_step(threat_label, kind, _room_entry_priority_tactic(kind)))
	if combo_tag != "" and combo_severity >= 2:
		chain.append(_room_entry_priority_step(_entry_combo_abbrev(combo_tag), combo_tag, "solve pressure"))
	if combo_answer_count > 0:
		chain.append(_room_entry_priority_step("ANS", "answer", "take answer"))
	if chain.is_empty():
		chain.append(_room_entry_priority_step("CLR", "clear", "clear room"))
	if chain.size() > 4:
		chain = chain.slice(0, 4)
	return chain


static func _room_entry_priority_step(label: String, kind: String, tactic: String) -> Dictionary:
	return {
		"label": label,
		"kind": kind,
		"tactic": tactic,
	}


static func _room_entry_priority_abbrev(kind: String, dominant_role: String, dominant_type: String) -> String:
	if dominant_type != "":
		match dominant_type:
			"deadeye", "line_watcher":
				return "AIM"
			"gate_lancer", "prism_lancer", "rail_duelist", "pike_captain":
				return "LIN"
			"combo_wraith", "echo_duelist", "blade_dancer":
				return "CMB"
			"shadow_fencer", "vault_skulker", "mist_dancer":
				return "SHD"
			"glass_mender", "standard_bearer", "war_drummer":
				return "SUP"
			"frostbinder":
				return "ICE"
			"plague_bloom":
				return "TOX"
	match kind:
		"line", "lane":
			return "LIN"
		"control":
			return "CTL"
		"ritual":
			return "RIT"
		"support":
			return "SUP"
		"shield":
			return "BRK"
		"burst":
			return "MOV"
		"zone", "hazard", "plague":
			return "ZONE"
	if dominant_role != "":
		return dominant_role.substr(0, mini(dominant_role.length(), 3)).to_upper()
	return ""


static func _entry_combo_abbrev(combo_tag: String) -> String:
	match combo_tag:
		"control":
			return "CT"
		"lane":
			return "LN"
		"zone":
			return "ZN"
		"burst":
			return "BR"
		"shield":
			return "WL"
		"support":
			return "SP"
		"ritual":
			return "RT"
	return combo_tag.substr(0, mini(combo_tag.length(), 3)).to_upper()


static func _room_entry_priority_tactic(kind: String) -> String:
	match kind:
		"line", "lane":
			return "break line"
		"control":
			return "interrupt"
		"ritual":
			return "cut rite"
		"support":
			return "break support"
		"shield":
			return "sunder"
		"burst":
			return "hold step"
		"zone", "hazard", "plague":
			return "clear floor"
	return "focus"


static func _room_entry_read_label(room_role: String, dominant_role: String, dominant_role_count: int, elite_count: int, combo_tag: String, combo_severity: int, combo_answer_count: int, dominant_type: String = "", dominant_elite_trait: String = "") -> String:
	var role_label := _entry_type_label(dominant_type, dominant_elite_trait)
	if role_label == "":
		role_label = _entry_role_label(dominant_role)
	if role_label == "":
		role_label = _entry_room_label(room_role)
	var count_suffix := " x" + str(dominant_role_count) if dominant_role_count > 1 else ""
	if elite_count > 0:
		return "First: " + role_label + count_suffix + " / elite"
	if combo_answer_count > 0 and combo_tag != "" and combo_severity >= 2:
		return "Answer: " + _entry_combo_label(combo_tag)
	if role_label != "":
		return "First: " + role_label + count_suffix
	return "Read the room"


static func _room_entry_read_tactic(room_role: String, dominant_role: String, combo_tag: String, combo_answer_count: int, dominant_type: String = "", dominant_elite_trait: String = "") -> String:
	if combo_answer_count > 0 and combo_tag != "":
		return "take answer cache"
	var elite_profile := _room_entry_elite_profile(dominant_elite_trait)
	if not elite_profile.is_empty():
		return str(elite_profile.get("tactic", ""))
	var type_profile := _room_entry_type_profile(dominant_type)
	if not type_profile.is_empty():
		return str(type_profile.get("tactic", ""))
	match dominant_role:
		"marksman", "lancer":
			return "break sightline"
		"binder", "timekeeper":
			return "interrupt control"
		"summoner", "siphoner", "hexbinder", "oracle", "runesmith":
			return "cut ritual"
		"herald", "mender", "support", "warder":
			return "break support"
		"breaker", "sentinel", "heavy", "armored":
			return "sunder brace"
		"duelist", "sweeper", "leaper", "charger", "stalker":
			return "hold footwork"
		"spore":
			return "vault bloom"
		"trapper", "igniter", "conductor":
			return "read floor"
	match room_role:
		"hazard":
			return "watch floor"
		"ambush":
			return "hold center"
		"gallery", "overlook":
			return "use cover"
		"command":
			return "break rally"
		"bastion":
			return "split wall"
		"dojo":
			return "chain clean"
	return "clear room"


static func _room_entry_read_kind(room_role: String, dominant_role: String, combo_tag: String, combo_severity: int, dominant_type: String = "", dominant_elite_trait: String = "") -> String:
	if combo_tag != "" and combo_severity >= 3:
		return combo_tag
	var elite_profile := _room_entry_elite_profile(dominant_elite_trait)
	if not elite_profile.is_empty():
		return str(elite_profile.get("kind", ""))
	var type_profile := _room_entry_type_profile(dominant_type)
	if not type_profile.is_empty():
		return str(type_profile.get("kind", ""))
	match dominant_role:
		"marksman", "lancer":
			return "line"
		"binder", "timekeeper", "hexbinder", "oracle":
			return "control"
		"summoner", "siphoner", "runesmith":
			return "ritual"
		"herald", "mender", "support", "warder":
			return "support"
		"breaker", "sentinel", "heavy", "armored":
			return "shield"
		"duelist", "sweeper", "leaper", "charger", "stalker":
			return "burst"
		"spore":
			return "plague"
		"trapper", "igniter", "conductor", "bombardier", "caster":
			return "zone"
	return room_role


static func _entry_type_label(enemy_type: String, elite_trait: String = "") -> String:
	var elite_profile := _room_entry_elite_profile(elite_trait)
	if not elite_profile.is_empty():
		return str(elite_profile.get("label", ""))
	var type_profile := _room_entry_type_profile(enemy_type)
	if not type_profile.is_empty():
		return str(type_profile.get("label", ""))
	return ""


static func _is_priority_entry_type(enemy_type: String) -> bool:
	return ROOM_ENTRY_TYPE_PROFILES.has(enemy_type)


static func _room_entry_type_profile(enemy_type: String) -> Dictionary:
	return ROOM_ENTRY_TYPE_PROFILES.get(enemy_type, {})


static func _room_entry_elite_profile(elite_trait: String) -> Dictionary:
	return ROOM_ENTRY_ELITE_PROFILES.get(elite_trait, {})


static func _entry_role_label(role: String) -> String:
	match role:
		"marksman":
			return "Aim"
		"lancer":
			return "Lance"
		"binder":
			return "Bind"
		"timekeeper":
			return "Clock"
		"summoner":
			return "Summon"
		"siphoner":
			return "Siphon"
		"hexbinder":
			return "Hex"
		"oracle":
			return "Oath"
		"runesmith":
			return "Rune"
		"herald":
			return "Rally"
		"mender", "support":
			return "Support"
		"warder":
			return "Ward"
		"breaker":
			return "Break"
		"sentinel", "heavy", "armored":
			return "Brace"
		"duelist", "sweeper":
			return "Duel"
		"leaper", "charger", "stalker":
			return "Close"
		"spore":
			return "Miasma"
		"trapper":
			return "Trap"
		"igniter":
			return "Fire"
		"conductor":
			return "Shock"
		"bombardier":
			return "Bomb"
		"caster":
			return "Cast"
	return ""


static func _entry_room_label(room_role: String) -> String:
	match room_role:
		"hazard":
			return "Hazard"
		"ambush":
			return "Ambush"
		"gallery":
			return "Lane"
		"overlook":
			return "Sight"
		"command":
			return "Command"
		"bastion":
			return "Wall"
		"dojo":
			return "Chain"
		"shrine":
			return "Rite"
	return ""


static func _entry_combo_label(combo_tag: String) -> String:
	match combo_tag:
		"control":
			return "control"
		"lane":
			return "lane"
		"zone":
			return "zone"
		"burst":
			return "burst"
		"shield":
			return "wall"
		"support":
			return "support"
		"ritual":
			return "rite"
	return combo_tag


static func _is_room_pacing_pressure_peak(summary: Dictionary, score: int, level_index: int) -> bool:
	var severity := int(summary.get("combo_severity", 0))
	var enemy_count := int(summary.get("enemy_count", 0))
	var elite_count := int(summary.get("elite_count", 0))
	var threshold := 8 if level_index >= 3 else 7
	if score >= threshold:
		return true
	if severity >= 4 and enemy_count >= 2:
		return true
	return elite_count > 0 and severity >= 3


static func _can_receive_room_pacing_relief(summary: Dictionary, score: int) -> bool:
	var role := str(summary.get("role", ""))
	if role == "" or role == "start" or role == "exit":
		return false
	if role == "fountain" or role == "waystone" or role == "scout" or role == "treasure" or role == "forge":
		return true
	return score <= 6 and int(summary.get("enemy_count", 0)) <= 1


static func _room_pacing_forecast_receiver_index(room_summaries: Array[Dictionary], pressure_index: int, level_index: int) -> int:
	var earliest := maxi(0, pressure_index - 3)
	for index in range(pressure_index - 1, earliest - 1, -1):
		var summary: Dictionary = room_summaries[index]
		var score := room_pacing_pressure_score(summary, level_index)
		if _can_receive_room_pacing_forecast(summary, score):
			return index
	return -1


static func _can_receive_room_pacing_forecast(summary: Dictionary, score: int) -> bool:
	var role := str(summary.get("role", ""))
	if role == "" or role == "exit":
		return false
	if int(summary.get("enemy_count", 0)) > 1:
		return false
	if score > 5:
		return false
	if role == "start" or role == "scout" or role == "waystone" or role == "treasure" or role == "fountain" or role == "forge" or role == "armory":
		return true
	return score <= 3


static func _room_pacing_gap_buffer_plan(room_summaries: Array[Dictionary], index: int, current_summary: Dictionary, current_score: int, previous_summary: Dictionary, previous_score: int, previous_peak: bool, next_summary: Dictionary, next_score: int, next_peak: bool, item_counts: Dictionary, max_owned: int) -> Dictionary:
	if not previous_peak or not next_peak:
		return {}
	if not (_can_receive_room_pacing_relief(current_summary, current_score) or _can_receive_room_pacing_forecast(current_summary, current_score)):
		return {}
	var pressure_score := maxi(previous_score, next_score)
	var combo_tag := _stronger_room_pacing_combo_tag(previous_summary, previous_score, next_summary, next_score)
	var item_type := _room_pacing_relief_item(current_summary, combo_tag, pressure_score, item_counts, max_owned)
	if item_type == "":
		return {}
	return {
		"kind": "gap_buffer",
		"room_index": int(current_summary.get("room_index", index)),
		"source_room": int(previous_summary.get("room_index", index - 1)),
		"target_room": int(next_summary.get("room_index", index + 1)),
		"item_type": item_type,
		"pressure_score": pressure_score,
		"combo_tag": combo_tag,
		"chain_count": 2,
		"label": _room_pacing_chain_buffer_label(combo_tag, 2, true),
	}


static func _room_pacing_chain_buffer_plan(room_summaries: Array[Dictionary], pressure_index: int, current_summary: Dictionary, current_score: int, next_summary: Dictionary, next_score: int, level_index: int, item_counts: Dictionary, max_owned: int) -> Dictionary:
	var receiver_index := _room_pacing_chain_buffer_receiver_index(room_summaries, pressure_index, level_index)
	if receiver_index < 0:
		return {}
	var receiver_summary: Dictionary = room_summaries[receiver_index]
	var pressure_score := maxi(current_score, next_score)
	var combo_tag := _stronger_room_pacing_combo_tag(current_summary, current_score, next_summary, next_score)
	var item_type := _room_pacing_relief_item(receiver_summary, combo_tag, pressure_score, item_counts, max_owned)
	if item_type == "":
		return {}
	var chain_count := 2
	var follow_index := pressure_index + 2
	if follow_index < room_summaries.size():
		var follow_summary: Dictionary = room_summaries[follow_index]
		var follow_score := room_pacing_pressure_score(follow_summary, level_index)
		if _is_room_pacing_pressure_peak(follow_summary, follow_score, level_index):
			chain_count += 1
			if follow_score > pressure_score:
				pressure_score = follow_score
				combo_tag = str(follow_summary.get("combo_tag", combo_tag))
	return {
		"kind": "chain_buffer",
		"room_index": int(receiver_summary.get("room_index", receiver_index)),
		"source_room": int(current_summary.get("room_index", pressure_index)),
		"target_room": int(next_summary.get("room_index", pressure_index + 1)),
		"item_type": item_type,
		"pressure_score": pressure_score,
		"combo_tag": combo_tag,
		"chain_count": chain_count,
		"label": _room_pacing_chain_buffer_label(combo_tag, chain_count, false),
	}


static func _room_pacing_chain_buffer_receiver_index(room_summaries: Array[Dictionary], pressure_index: int, level_index: int) -> int:
	var earliest := maxi(0, pressure_index - 3)
	for index in range(pressure_index - 1, earliest - 1, -1):
		var summary: Dictionary = room_summaries[index]
		var score := room_pacing_pressure_score(summary, level_index)
		if _can_receive_room_pacing_forecast(summary, score) or _can_receive_room_pacing_relief(summary, score):
			return index
	return -1


static func _stronger_room_pacing_combo_tag(first_summary: Dictionary, first_score: int, second_summary: Dictionary, second_score: int) -> String:
	if second_score > first_score:
		var second_tag := str(second_summary.get("combo_tag", ""))
		return second_tag if second_tag != "" else str(first_summary.get("combo_tag", ""))
	var first_tag := str(first_summary.get("combo_tag", ""))
	return first_tag if first_tag != "" else str(second_summary.get("combo_tag", ""))


static func _room_pacing_relief_item(summary: Dictionary, pressure_tag: String, pressure_score: int, item_counts: Dictionary, max_owned: int) -> String:
	var candidates: Array[String] = []
	match pressure_tag:
		"control":
			candidates = ["route_chalk", "anchor_charm", "smoke_bomb", "potion", "ward"]
		"lane":
			candidates = ["route_chalk", "smoke_bomb", "sight_lens", "potion", "ward"]
		"zone":
			candidates = ["potion", "stone_salve", "rain_charm", "grounding_rod", "ward"]
		"burst":
			candidates = ["smoke_bomb", "wind_pin", "parry_bell", "potion", "ward"]
		"shield":
			candidates = ["ward", "stone_salve", "guard_lantern", "potion", "sunder_glyph"]
		"support":
			candidates = ["silence_chime", "potion", "war_standard", "ward"]
		"ritual":
			candidates = ["grave_salt", "purity_salt", "hex_ward", "potion", "ward"]
		_:
			candidates = ["potion", "ward", "route_chalk"]
	var role := str(summary.get("role", ""))
	if role == "fountain" and not candidates.has("potion"):
		candidates.insert(0, "potion")
	if role == "waystone" and not candidates.has("route_chalk"):
		candidates.insert(0, "route_chalk")
	if pressure_score >= 11 and not candidates.has("ward"):
		candidates.append("ward")
	for item_type in candidates:
		if int(item_counts.get(item_type, 0)) < max_owned:
			return item_type
	return ""


static func _room_pacing_relief_label(combo_tag: String, streak: int) -> String:
	var prefix := "Pace relief"
	if streak >= 2:
		prefix = "Chain relief"
	match combo_tag:
		"control":
			return prefix + ": control"
		"lane":
			return prefix + ": lanes"
		"zone":
			return prefix + ": hazards"
		"burst":
			return prefix + ": burst"
		"shield":
			return prefix + ": armor"
		"support":
			return prefix + ": support"
		"ritual":
			return prefix + ": rites"
	return prefix


static func _room_pacing_forecast_label(combo_tag: String, pressure_score: int) -> String:
	var prefix := "Ahead"
	if pressure_score >= 11:
		prefix = "Brace ahead"
	match combo_tag:
		"control":
			return prefix + ": control"
		"lane":
			return prefix + ": lanes"
		"zone":
			return prefix + ": hazards"
		"burst":
			return prefix + ": burst"
		"shield":
			return prefix + ": armor"
		"support":
			return prefix + ": support"
		"ritual":
			return prefix + ": rites"
	return prefix + ": pressure"


static func _room_pacing_chain_buffer_label(combo_tag: String, chain_count: int, is_gap: bool) -> String:
	var prefix := "Buffer"
	if is_gap:
		prefix = "Bridge buffer"
	elif chain_count >= 3:
		prefix = "Chain buffer x" + str(chain_count)
	match combo_tag:
		"control":
			return prefix + ": control"
		"lane":
			return prefix + ": lanes"
		"zone":
			return prefix + ": hazards"
		"burst":
			return prefix + ": burst"
		"shield":
			return prefix + ": armor"
		"support":
			return prefix + ": support"
		"ritual":
			return prefix + ": rites"
	return prefix + ": pressure"


static func _room_pacing_entry_label(prefix: String, combo_tag: String, chain_count: int) -> String:
	var suffix := ""
	match combo_tag:
		"control":
			suffix = "control"
		"lane":
			suffix = "lanes"
		"zone":
			suffix = "hazards"
		"burst":
			suffix = "burst"
		"shield":
			suffix = "armor"
		"support":
			suffix = "support"
		"ritual":
			suffix = "rites"
	if suffix == "":
		suffix = "pressure"
	var chain_suffix := " x" + str(chain_count) if chain_count >= 2 else ""
	return prefix + chain_suffix + ": " + suffix


static func room_combo_pressure_cache_limit(level_index: int, max_severity: int) -> int:
	if level_index < 2 or max_severity < 3:
		return 0
	if level_index >= 5 and max_severity >= 5:
		return 2
	return 1


static func room_combo_pressure_cache_item(combo_profile: Dictionary, candidate_items: Array[String], item_counts: Dictionary, max_owned: int = 2) -> String:
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return ""
	if int(combo_profile.get("severity", 0)) < 3:
		return ""
	for item_type in candidate_items:
		if int(item_counts.get(item_type, 0)) < max_owned:
			return item_type
	return ""


static func elite_trait_counter_cache_item_types() -> Array[String]:
	return ELITE_TRAIT_COUNTER_CACHE_ITEM_TYPES.duplicate()


static func threat_response_cache_item_types() -> Array[String]:
	return THREAT_RESPONSE_ITEM_TYPES.duplicate()


static func threat_response_enemy_role_keys() -> Array[String]:
	return THREAT_RESPONSE_ENEMY_ROLES.duplicate()


static func threat_response_enemy_type_keys() -> Array[String]:
	return THREAT_RESPONSE_ENEMY_TYPES.duplicate()


static func threat_response_room_role_keys() -> Array[String]:
	return THREAT_RESPONSE_ROOM_ROLES.duplicate()


static func elite_trait_counter_cache_items(threat_profile: Dictionary, item_counts: Dictionary, max_owned: int = 2) -> Array[String]:
	var selected: Array[String] = []
	if int(threat_profile.get("bulwark", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "shatter_orb", max_owned)
		_append_counter_cache_item(selected, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(selected, item_counts, "bastion_chisel", max_owned)
		_append_counter_cache_item(selected, item_counts, "guard_lantern", max_owned)
	if int(threat_profile.get("swift", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "vault_emblem", max_owned)
		_append_counter_cache_item(selected, item_counts, "wind_pin", max_owned)
		_append_counter_cache_item(selected, item_counts, "anchor_charm", max_owned)
	if int(threat_profile.get("volatile", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "rain_charm", max_owned)
		_append_counter_cache_item(selected, item_counts, "frost_vial", max_owned)
		_append_counter_cache_item(selected, item_counts, "parry_bell", max_owned)
	if int(threat_profile.get("runebound", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(selected, item_counts, "seal_charm", max_owned)
		_append_counter_cache_item(selected, item_counts, "arc_prism", max_owned)
	if int(threat_profile.get("commander", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "silence_chime", max_owned)
		_append_counter_cache_item(selected, item_counts, "war_standard", max_owned)
		_append_counter_cache_item(selected, item_counts, "tempo_sigil", max_owned)
	if int(threat_profile.get("stormcharged", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "storm_glass", max_owned)
		_append_counter_cache_item(selected, item_counts, "grounding_rod", max_owned)
		_append_counter_cache_item(selected, item_counts, "arc_prism", max_owned)
	if int(threat_profile.get("frostbound", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "thaw_charm", max_owned)
		_append_counter_cache_item(selected, item_counts, "frost_vial", max_owned)
		_append_counter_cache_item(selected, item_counts, "guard_lantern", max_owned)
	if int(threat_profile.get("mirage", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "mirage_fan", max_owned)
		_append_counter_cache_item(selected, item_counts, "smoke_bomb", max_owned)
		_append_counter_cache_item(selected, item_counts, "shadow_sash", max_owned)
	if int(threat_profile.get("blightbound", 0)) > 0:
		_append_counter_cache_item(selected, item_counts, "antidote_herb", max_owned)
		_append_counter_cache_item(selected, item_counts, "purity_salt", max_owned)
		_append_counter_cache_item(selected, item_counts, "frost_vial", max_owned)
	return selected


static func threat_response_cache_items(level_def: Dictionary, threat_profile: Dictionary, enemy_role_counts: Dictionary, enemy_type_counts: Dictionary, room_role_counts: Dictionary, item_counts: Dictionary, level_index: int, pressure_score: int, max_owned: int = 2) -> Array[String]:
	var candidates: Array[String] = []
	var harvester_count := _count_key(enemy_type_counts, "rift_harvester")
	var cinder_count := _count_key(enemy_type_counts, "cinder_bastion")
	var sapper_count := _count_key(enemy_role_counts, "sapper")
	if sapper_count > 0:
		_append_counter_cache_item(candidates, item_counts, "stone_salve", max_owned)
	if harvester_count > 0:
		_append_counter_cache_item(candidates, item_counts, "rift_clamp", max_owned)
		_append_counter_cache_item(candidates, item_counts, "route_chalk", max_owned)
		_append_counter_cache_item(candidates, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shatter_orb", max_owned)
		_append_counter_cache_item(candidates, item_counts, "aegis_shard", max_owned)
	if _count_key(enemy_type_counts, "clockwarden") > 0:
		_append_counter_cache_item(candidates, item_counts, "clock_key", max_owned)
	if _count_key(enemy_type_counts, "crystal_warden") > 0:
		_append_counter_cache_item(candidates, item_counts, "prism_needle", max_owned)
	if _count_key(enemy_type_counts, "glass_mender") > 0:
		_append_counter_cache_item(candidates, item_counts, "prism_needle", max_owned)
		_append_counter_cache_item(candidates, item_counts, "glass_prism", max_owned)
	if _count_key(enemy_role_counts, "timekeeper") > 0:
		_append_counter_cache_item(candidates, item_counts, "hourglass", max_owned)
	if _count_key(enemy_role_counts, "stalker") > 0:
		_append_counter_cache_item(candidates, item_counts, "flare", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shadow_sash", max_owned)
		_append_counter_cache_item(candidates, item_counts, "smoke_bomb", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	if _count_key(enemy_type_counts, "shadow_fencer") > 0:
		_append_counter_cache_item(candidates, item_counts, "wind_pin", max_owned)
		_append_counter_cache_item(candidates, item_counts, "mirage_fan", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shadow_sash", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	if _count_key(enemy_type_counts, "mist_dancer") > 0:
		_append_counter_cache_item(candidates, item_counts, "mirage_fan", max_owned)
		_append_counter_cache_item(candidates, item_counts, "smoke_bomb", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shadow_sash", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	if _count_key(enemy_type_counts, "vault_skulker") > 0:
		_append_counter_cache_item(candidates, item_counts, "vault_emblem", max_owned)
		_append_counter_cache_item(candidates, item_counts, "wind_pin", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shadow_sash", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	if _count_key(enemy_role_counts, "summoner") > 0:
		_append_counter_cache_item(candidates, item_counts, "grave_salt", max_owned)
	if _count_key(enemy_role_counts, "siphoner") > 0:
		_append_counter_cache_item(candidates, item_counts, "aegis_shard", max_owned)
	var ritual_pressure := _count_key(enemy_role_counts, "siphoner") + _count_key(enemy_role_counts, "hexbinder") + _count_key(enemy_role_counts, "oracle")
	if ritual_pressure >= 2:
		_append_counter_cache_item(candidates, item_counts, "rite_blade", max_owned)
	if _count_key(enemy_role_counts, "hexbinder") > 0:
		_append_counter_cache_item(candidates, item_counts, "silence_chime", max_owned)
		_append_counter_cache_item(candidates, item_counts, "hex_ward", max_owned)
		_append_counter_cache_item(candidates, item_counts, "hourglass", max_owned)
	if _count_key(enemy_role_counts, "oracle") > 0:
		_append_counter_cache_item(candidates, item_counts, "hourglass", max_owned)
		_append_counter_cache_item(candidates, item_counts, "oath_lens", max_owned)
		_append_counter_cache_item(candidates, item_counts, "silence_chime", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	if _count_key(enemy_type_counts, "oath_archon") > 0:
		_append_counter_cache_item(candidates, item_counts, "aegis_shard", max_owned)
	if _count_key(enemy_role_counts, "sentinel") > 0:
		_append_counter_cache_item(candidates, item_counts, "guard_lantern", max_owned)
	if _count_key(enemy_role_counts, "herald") > 0:
		_append_counter_cache_item(candidates, item_counts, "war_standard", max_owned)
		_append_counter_cache_item(candidates, item_counts, "silence_chime", max_owned)
	var mender_pressure := _count_key(enemy_role_counts, "mender")
	if mender_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "mender_bell", max_owned)
		_append_counter_cache_item(candidates, item_counts, "silence_chime", max_owned)
	var sentinel_pressure := _count_key(enemy_role_counts, "sentinel")
	var ash_count := _count_key(enemy_type_counts, "ash_bulwark")
	var bastion_pressure := sentinel_pressure + cinder_count + ash_count + _count_key(enemy_role_counts, "warder") + _count_key(enemy_type_counts, "gate_mason") + _count_key(enemy_role_counts, "herald") + _count_key(enemy_type_counts, "clockwarden")
	if _count_key(room_role_counts, "bastion") > 0 or bastion_pressure >= 3:
		_append_counter_cache_item(candidates, item_counts, "bastion_chisel", max_owned)
	if ash_count > 0:
		_append_counter_cache_item(candidates, item_counts, "rain_charm", max_owned)
		_append_counter_cache_item(candidates, item_counts, "bastion_chisel", max_owned)
		_append_counter_cache_item(candidates, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shatter_orb", max_owned)
	if cinder_count > 0:
		_append_counter_cache_item(candidates, item_counts, "bastion_chisel", max_owned)
		_append_counter_cache_item(candidates, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shatter_orb", max_owned)
	var captain_pressure := _count_key(enemy_type_counts, "shield_captain")
	if _count_key(enemy_type_counts, "thorn_sentinel") > 0 or captain_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "iron_thorn", max_owned)
	if sentinel_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "sunder_glyph", max_owned)
		_append_counter_cache_item(candidates, item_counts, "shatter_orb", max_owned)
	var charger_pressure := _count_key(enemy_role_counts, "charger")
	if charger_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
		_append_counter_cache_item(candidates, item_counts, "guard_lantern", max_owned)
	var prism_lance_pressure := _count_key(enemy_type_counts, "prism_lancer") + int(threat_profile.get("prism_lance", 0))
	var windup_pressure := _count_key(enemy_role_counts, "breaker") + _count_key(enemy_role_counts, "duelist") + _count_key(enemy_role_counts, "sweeper") + _count_key(enemy_role_counts, "lancer") + prism_lance_pressure + sapper_count + _count_key(enemy_role_counts, "hexbinder") + _count_key(enemy_role_counts, "oracle") + _count_key(enemy_role_counts, "herald") + charger_pressure + sentinel_pressure + mender_pressure
	if windup_pressure >= 2:
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
		_append_counter_cache_item(candidates, item_counts, "guard_lantern", max_owned)
	if windup_pressure >= 3:
		_append_counter_cache_item(candidates, item_counts, "keen_whetstone", max_owned)
	var close_skill_pressure := _count_key(enemy_role_counts, "duelist") + _count_key(enemy_role_counts, "sweeper") + _count_key(enemy_role_counts, "breaker") + charger_pressure
	if _count_key(enemy_type_counts, "blade_dancer") > 0:
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
		_append_counter_cache_item(candidates, item_counts, "keen_whetstone", max_owned)
		_append_counter_cache_item(candidates, item_counts, "mirage_fan", max_owned)
	if close_skill_pressure >= 2 or windup_pressure >= 4 or (_count_key(room_role_counts, "dojo") > 0 and close_skill_pressure > 0):
		_append_counter_cache_item(candidates, item_counts, "combo_orb", max_owned)
	if _count_key(enemy_type_counts, "echo_duelist") > 0:
		_append_counter_cache_item(candidates, item_counts, "echo_mark", max_owned)
		_append_counter_cache_item(candidates, item_counts, "mirage_fan", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
	var combo_wraith_pressure := _count_key(enemy_type_counts, "combo_wraith")
	if combo_wraith_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "combo_orb", max_owned)
		_append_counter_cache_item(candidates, item_counts, "parry_bell", max_owned)
		_append_counter_cache_item(candidates, item_counts, "mirage_fan", max_owned)
		_append_counter_cache_item(candidates, item_counts, "wind_pin", max_owned)
		_append_counter_cache_item(candidates, item_counts, "route_chalk", max_owned)
	var aerial_pressure := _count_key(enemy_role_counts, "leaper") + _count_key(enemy_role_counts, "stalker")
	if _count_key(enemy_role_counts, "leaper") > 0:
		_append_counter_cache_item(candidates, item_counts, "vault_emblem", max_owned)
	if aerial_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "wind_pin", max_owned)
	if aerial_pressure >= 2:
		_append_counter_cache_item(candidates, item_counts, "vault_emblem", max_owned)
	if close_skill_pressure >= 2 or (_count_key(room_role_counts, "dojo") > 0 and close_skill_pressure > 0):
		_append_counter_cache_item(candidates, item_counts, "sweep_seal", max_owned)
	if _count_key(enemy_role_counts, "lancer") > 0 or _count_key(enemy_type_counts, "gate_lancer") > 0 or prism_lance_pressure > 0 or _count_key(enemy_type_counts, "rail_duelist") > 0 or _count_key(room_role_counts, "gallery") > 0:
		_append_counter_cache_item(candidates, item_counts, "lance_charm", max_owned)
	if _count_key(enemy_type_counts, "pike_captain") > 0 or _count_key(enemy_type_counts, "gate_lancer") > 0 or prism_lance_pressure > 0 or _count_key(enemy_type_counts, "line_watcher") > 0 or _count_key(enemy_type_counts, "rail_duelist") > 0 or _count_key(room_role_counts, "gallery") > 0:
		_append_counter_cache_item(candidates, item_counts, "line_sigil", max_owned)
	if _count_key(enemy_type_counts, "gate_lancer") > 0 or int(threat_profile.get("gate_lance", 0)) > 0 or prism_lance_pressure > 0 or _count_key(room_role_counts, "gallery") > 0:
		_append_counter_cache_item(candidates, item_counts, "route_chalk", max_owned)
	if _count_key(enemy_type_counts, "rail_duelist") > 0 or int(threat_profile.get("rail_duel", 0)) > 0:
		_append_counter_cache_item(candidates, item_counts, "rail_spike", max_owned)
	if _count_key(enemy_role_counts, "binder") > 0 or charger_pressure > 0:
		_append_counter_cache_item(candidates, item_counts, "anchor_charm", max_owned)
	if _count_key(enemy_type_counts, "prism_jailer") > 0 or int(threat_profile.get("jailer", 0)) > 0:
		_append_counter_cache_item(candidates, item_counts, "lockbreaker_key", max_owned)
	if _count_key(enemy_type_counts, "prism_jailer") > 0:
		_append_counter_cache_item(candidates, item_counts, "glass_prism", max_owned)
		_append_counter_cache_item(candidates, item_counts, "prism_needle", max_owned)
	if _count_key(enemy_role_counts, "warder") > 0:
		_append_counter_cache_item(candidates, item_counts, "shatter_orb", max_owned)
	var rune_seal_count := int(level_def.get("rune_seals", 0))
	if _count_key(enemy_role_counts, "runesmith") > 0 or rune_seal_count > 0:
		_append_counter_cache_item(candidates, item_counts, "sunder_glyph", max_owned)
	if rune_seal_count > 0 or _count_key(enemy_role_counts, "warder") > 0 or _count_key(enemy_role_counts, "runesmith") > 0:
		_append_counter_cache_item(candidates, item_counts, "seal_charm", max_owned)
	if _count_key(enemy_role_counts, "runesmith") > 0 or _count_key(enemy_role_counts, "warder") > 0 or _count_key(enemy_role_counts, "timekeeper") > 0 or _count_key(enemy_role_counts, "oracle") > 0 or _count_key(enemy_role_counts, "hexbinder") > 0 or _count_key(enemy_type_counts, "prism_jailer") > 0 or prism_lance_pressure > 0 or rune_seal_count > 0:
		_append_counter_cache_item(candidates, item_counts, "arc_prism", max_owned)
	if _count_key(enemy_type_counts, "crystal_warden") > 0 or _count_key(enemy_type_counts, "glass_mender") > 0 or _count_key(enemy_type_counts, "prism_jailer") > 0 or prism_lance_pressure > 0 or _count_key(enemy_role_counts, "timekeeper") > 1 or _count_key(enemy_role_counts, "runesmith") > 0 or _count_key(enemy_role_counts, "oracle") > 0:
		_append_counter_cache_item(candidates, item_counts, "prism_needle", max_owned)
	if int(threat_profile.get("glass_support", 0)) > 0 or (_count_key(enemy_type_counts, "glass_mender") > 0 and mender_pressure > 0):
		_append_counter_cache_item(candidates, item_counts, "glass_prism", max_owned)
	if _count_key(enemy_type_counts, "storm_channeler") > 0 or _count_key(enemy_role_counts, "conductor") >= 2:
		_append_counter_cache_item(candidates, item_counts, "storm_glass", max_owned)
	if _count_key(enemy_role_counts, "conductor") > 0:
		_append_counter_cache_item(candidates, item_counts, "grounding_rod", max_owned)
	for item_type in elite_trait_counter_cache_items(threat_profile, item_counts, max_owned):
		_append_counter_cache_item(candidates, item_counts, item_type, max_owned)
	if _count_key(enemy_role_counts, "spore") > 0:
		_append_counter_cache_item(candidates, item_counts, "antidote_herb", max_owned)
	if _count_key(enemy_type_counts, "plague_bloom") > 0 or _count_key(enemy_role_counts, "spore") >= 2 or int(threat_profile.get("blightbound", 0)) > 0:
		_append_counter_cache_item(candidates, item_counts, "purity_salt", max_owned)
	if _count_key(enemy_role_counts, "igniter") > 0:
		_append_counter_cache_item(candidates, item_counts, "rain_charm", max_owned)
		_append_counter_cache_item(candidates, item_counts, "frost_vial", max_owned)
	if _count_key(enemy_type_counts, "frostbinder") > 0:
		_append_counter_cache_item(candidates, item_counts, "thaw_charm", max_owned)
	if sapper_count > 0:
		_append_counter_cache_item(candidates, item_counts, "route_chalk", max_owned)
	var hazard_pressure := int(level_def.get("traps", 0)) + rune_seal_count
	var anchor_pressure := hazard_pressure + _count_key(enemy_role_counts, "trapper") + _count_key(enemy_role_counts, "breaker") + _count_key(enemy_role_counts, "binder") + _count_key(enemy_role_counts, "lancer") + prism_lance_pressure
	if anchor_pressure >= 5:
		_append_counter_cache_item(candidates, item_counts, "route_chalk", max_owned)
	if hazard_pressure >= 4:
		_append_counter_cache_item(candidates, item_counts, "lantern", max_owned)
	var ranged_pressure := _count_key(enemy_role_counts, "marksman") + _count_key(enemy_role_counts, "bombardier") + _count_key(enemy_role_counts, "igniter") + _count_key(enemy_role_counts, "caster")
	if _count_key(enemy_type_counts, "deadeye") > 0 or _count_key(enemy_type_counts, "line_watcher") > 0 or _count_key(enemy_role_counts, "marksman") >= 2:
		_append_counter_cache_item(candidates, item_counts, "sight_lens", max_owned)
	var smoke_pressure := ranged_pressure + _count_key(enemy_role_counts, "conductor") + _count_key(enemy_role_counts, "mirror") + _count_key(enemy_role_counts, "lancer") + prism_lance_pressure + _count_key(enemy_type_counts, "deadeye") + _count_key(enemy_type_counts, "line_watcher") + _count_key(enemy_type_counts, "shadow_fencer") + _count_key(enemy_type_counts, "vault_skulker") + _count_key(enemy_type_counts, "mist_dancer")
	if smoke_pressure >= 2:
		_append_counter_cache_item(candidates, item_counts, "smoke_bomb", max_owned)

	var max_caches := threat_response_cache_limit(level_index, pressure_score)
	var selected: Array[String] = []
	for item_type in candidates:
		if selected.size() >= max_caches:
			break
		selected.append(item_type)
	return selected


static func room_entry_tempo_profile(role: String, enemy_count: int, pressure_ratio: float, level_index: int, threat_profile: Dictionary = {}) -> Dictionary:
	if enemy_count <= 0:
		return {}
	var intensity := clampf(pressure_ratio, 0.0, 1.35)
	var pressure_bonus := 1 if intensity >= 0.85 or enemy_count >= 3 else 0
	var depth_bonus := 1 if level_index >= 3 and intensity >= 0.70 else 0
	var storm_pressure := int(threat_profile.get("storm", 0))
	var shock_pressure := int(threat_profile.get("shock", 0))
	var lane_duel_pressure := int(threat_profile.get("lane_duel", 0))
	var rail_duel_pressure := int(threat_profile.get("rail_duel", 0))
	var gate_lance_pressure := int(threat_profile.get("gate_lance", 0))
	var prism_lance_pressure := int(threat_profile.get("prism_lance", 0))
	var pressure_pair := int(threat_profile.get("pressure_pair", 0))
	var jailer_pressure := int(threat_profile.get("jailer", 0))
	var harvest_pressure := int(threat_profile.get("harvest", 0))
	var rift_pressure := int(threat_profile.get("rift", 0))
	var ash_pressure := int(threat_profile.get("ash", 0))
	var mist_pressure := int(threat_profile.get("mist_dance", 0))
	var mirage_pressure := int(threat_profile.get("mirage", 0))
	var aerial_pressure := int(threat_profile.get("aerial", 0))
	var gale_pressure := int(threat_profile.get("gale", 0))
	var frost_pressure := int(threat_profile.get("frost", 0))
	var frostbound_pressure := int(threat_profile.get("frostbound", 0))
	var miasma_pressure := int(threat_profile.get("miasma", 0))
	var plague_pressure := int(threat_profile.get("plague", 0))
	var blightbound_pressure := int(threat_profile.get("blightbound", 0))
	var boss_pressure := int(threat_profile.get("boss", 0))
	match role:
		"ambush":
			if mirage_pressure > 0:
				return {
					"label": "Mirage break",
					"log": "Mirage marks split the false step before the ambush commits.",
					"momentum": 1 + pressure_bonus,
					"edge": 1 if pressure_bonus > 0 or depth_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.72 + intensity * 0.18,
					"dash_refund": 0.42 + intensity * 0.12,
					"feint_refund": 0.54 + intensity * 0.14,
					"backstep_refund": 0.46 + intensity * 0.14,
					"vault_refund": 0.30 + intensity * 0.10,
					"crescent_refund": 0.20 + intensity * 0.08,
				}
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Crosswind read",
					"log": "Crosswind marks expose the leap angle before the aerial strike lands.",
					"momentum": 1 + pressure_bonus,
					"edge": 1 if gale_pressure > 0 or pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.64 + intensity * 0.18,
					"dash_refund": 0.44 + intensity * 0.16,
					"vault_refund": 0.54 + intensity * 0.16,
					"backstep_refund": 0.38 + intensity * 0.12,
					"feint_refund": 0.30 + intensity * 0.10,
				}
			if mist_pressure > 0:
				return {
					"label": "Mist break",
					"log": "Mist-laced ambush marks cue a sidestep dash before the dancer vanishes.",
					"momentum": 1 + pressure_bonus,
					"edge": 1 if pressure_bonus > 0 or depth_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.68 + intensity * 0.18,
					"dash_refund": 0.50 + intensity * 0.16,
					"feint_refund": 0.44 + intensity * 0.14,
					"backstep_refund": 0.40 + intensity * 0.14,
				}
			if lane_duel_pressure > 0 or pressure_pair > 0:
				return {
					"label": "Angle break",
					"log": "Ambush lanes reveal a dash-and-cut opening before the close threat arrives.",
					"momentum": 1 + pressure_bonus,
					"edge": 1 if pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.66 + intensity * 0.18,
					"dash_refund": 0.48 + intensity * 0.16,
					"backstep_refund": 0.42 + intensity * 0.16,
					"riposte_refund": 0.36 + intensity * 0.14,
				}
			return {
				"label": "Adrenaline",
				"log": "Ambush pressure sharpens your opening movement.",
				"momentum": 1 + pressure_bonus,
				"combo_floor": 2 if pressure_bonus > 0 else 1,
				"combo_time": 1.55 + intensity * 0.18,
				"backstep_refund": 0.45 + intensity * 0.20,
				"vault_refund": 0.35 + intensity * 0.18,
				"riposte_refund": 0.30 + intensity * 0.16,
			}
		"hazard":
			if plague_pressure > 0 or miasma_pressure >= 2 or blightbound_pressure > 0:
				return {
					"label": "Blight read" if blightbound_pressure > 0 else ("Plague read" if plague_pressure > 0 else "Miasma read"),
					"log": "Blightbound marks reveal the miasma pockets before the floor fills." if blightbound_pressure > 0 else "Toxic hazard marks reveal the bloom pockets before the floor fills.",
					"guard_time": 0.30 + intensity * 0.12,
					"guard_refund": 0.38 + intensity * 0.12 if blightbound_pressure > 0 else 0.32 + intensity * 0.10,
					"dash_refund": 0.38 + intensity * 0.14,
					"whirl_refund": 0.38 + intensity * 0.12 if blightbound_pressure > 0 else 0.28 + intensity * 0.12,
					"rune_cleave_refund": 0.34 + intensity * 0.12 if blightbound_pressure > 0 else 0.22 + intensity * 0.10,
					"combo_floor": 1 + pressure_bonus,
					"combo_time": 1.42 + intensity * 0.12,
					"arc": 1 if (plague_pressure > 0 or blightbound_pressure > 0) and level_index >= 3 else 0,
				}
			if frost_pressure > 0 or frostbound_pressure > 0:
				return {
					"label": "Thaw break" if frostbound_pressure > 0 else "Thaw line",
					"log": "Frostbound lane marks show the bind angle before the room locks your step." if frostbound_pressure > 0 else "Frost hazard cuts show the snare lanes before they lock your step.",
					"guard_time": 0.32 + intensity * 0.12,
					"guard_refund": 0.40 + intensity * 0.12 if frostbound_pressure > 0 else 0.34 + intensity * 0.10,
					"dash_refund": 0.44 + intensity * 0.14,
					"backstep_refund": 0.44 + intensity * 0.14 if frostbound_pressure > 0 else 0.34 + intensity * 0.12,
					"vault_refund": 0.30 + intensity * 0.10,
					"crescent_refund": 0.24 + intensity * 0.08 if frostbound_pressure > 0 else 0.0,
					"rune_cleave_refund": 0.16 + intensity * 0.06 if frostbound_pressure > 0 else 0.0,
					"edge": 1 if frostbound_pressure > 0 and (pressure_bonus > 0 or level_index >= 3) else 0,
					"combo_floor": 2 if frostbound_pressure > 0 else 1 + pressure_bonus,
					"combo_time": 1.50 + intensity * 0.14 if frostbound_pressure > 0 else 1.40 + intensity * 0.12,
				}
			if harvest_pressure > 0:
				return {
					"label": "Harvest line",
					"log": "Rift harvest marks expose the safe cut before the floor is stripped.",
					"guard_time": 0.36 + intensity * 0.14,
					"guard_refund": 0.40 + intensity * 0.12,
					"dash_refund": 0.36 + intensity * 0.12,
					"rune_cleave_refund": 0.36 + intensity * 0.14,
					"sunder_refund": 0.30 + intensity * 0.12,
					"arc": 1 if pressure_bonus > 0 or level_index >= 4 else 0,
					"combo_floor": 2,
					"combo_time": 1.52 + intensity * 0.14,
				}
			if rift_pressure >= 2:
				return {
					"label": "Rift footing",
					"log": "Rift-scored floor marks the stable route before the blast widens.",
					"guard_time": 0.32 + intensity * 0.12,
					"guard_refund": 0.34 + intensity * 0.10,
					"dash_refund": 0.44 + intensity * 0.16,
					"rune_cleave_refund": 0.28 + intensity * 0.10,
					"combo_floor": 1 + pressure_bonus,
					"combo_time": 1.42 + intensity * 0.12,
				}
			if jailer_pressure > 0:
				return {
					"label": "Lock read",
					"log": "Hazard lines trace the prism bind before the pull lands.",
					"guard_time": 0.34 + intensity * 0.16,
					"guard_refund": 0.34 + intensity * 0.12,
					"sunder_refund": 0.28 + intensity * 0.12,
					"rune_cleave_refund": 0.34 + intensity * 0.14,
					"combo_floor": 2,
					"combo_time": 1.48 + intensity * 0.14,
				}
			if storm_pressure > 0 or shock_pressure >= 2:
				return {
					"label": "Grounding read" if storm_pressure > 0 else "Shock read",
					"log": "Shock markings prime your guard and Arc timing before the floor closes.",
					"guard_time": 0.34 + intensity * 0.16,
					"guard_refund": 0.34 + intensity * 0.12,
					"arc": 1 if storm_pressure > 0 or intensity >= 0.70 else 0,
					"dash_refund": 0.38 + intensity * 0.14,
					"riposte_refund": 0.28 + intensity * 0.12,
				}
			return {
				"label": "Careful footing",
				"log": "Hazard marks steady your guard and reset a step.",
				"guard_time": 0.28 + intensity * 0.16,
				"dash_refund": 0.50 + intensity * 0.18,
				"focus_refund": 0.25,
			}
		"overlook":
			if prism_lance_pressure > 0:
				return {
					"label": "Prism sight",
					"log": "Overlook prism lanes reveal the refracted thrust before it splits.",
					"arc": 1,
					"edge": 1 if depth_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.54 + intensity * 0.14,
					"focus_refund": 0.60 + intensity * 0.18,
					"dash_refund": 0.38 + intensity * 0.12,
					"vault_refund": 0.28 + intensity * 0.10,
				}
			if lane_duel_pressure > 0:
				return {
					"label": "Angle read",
					"log": "Overlook lanes map the shot angle into a close-range counter route.",
					"arc": 1 if pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.50 + intensity * 0.14,
					"focus_refund": 0.52 + intensity * 0.18,
					"dash_refund": 0.42 + intensity * 0.14,
					"riposte_refund": 0.34 + intensity * 0.12,
				}
			if storm_pressure > 0:
				return {
					"label": "Storm sight",
					"log": "Overlook storm lanes reveal the conduit line before it lands.",
					"arc": 1,
					"combo_floor": 2,
					"combo_time": 1.45 + intensity * 0.12,
					"focus_refund": 0.48 + intensity * 0.18,
					"riposte_refund": 0.32,
					"guard_refund": 0.24,
				}
			return {
				"label": "Sight read",
				"log": "Overlook lanes reveal the shot angles before the room closes.",
				"arc": 1 if pressure_bonus > 0 else 0,
				"combo_floor": 2 if pressure_bonus > 0 else 0,
				"combo_time": 1.35 + intensity * 0.12,
				"focus_refund": 0.56 + intensity * 0.20,
				"dash_refund": 0.32 + intensity * 0.12,
				"vault_refund": 0.26 + intensity * 0.10,
			}
		"gallery":
			if gale_pressure > 0:
				return {
					"label": "Gale lane",
					"log": "Gallery wind cuts reveal the harrier's landing lane before the dive.",
					"momentum": 1 + pressure_bonus,
					"arc": 1 if depth_bonus > 0 or pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.58 + intensity * 0.16,
					"focus_refund": 0.38 + intensity * 0.14,
					"vault_refund": 0.50 + intensity * 0.16,
					"riposte_refund": 0.32 + intensity * 0.12,
					"backstep_refund": 0.30 + intensity * 0.10,
				}
			if prism_lance_pressure > 0:
				return {
					"label": "Prism lane",
					"log": "Gallery prism cuts teach the side break before the refracted thrust lands.",
					"momentum": 1 + pressure_bonus,
					"arc": 1,
					"edge": 1 if depth_bonus > 0 or prism_lance_pressure >= 2 else 0,
					"combo_floor": 2,
					"combo_time": 1.68 + intensity * 0.16,
					"focus_refund": 0.68 + intensity * 0.18,
					"dash_refund": 0.36 + intensity * 0.12,
					"vault_refund": 0.30 + intensity * 0.10,
					"riposte_refund": 0.40 + intensity * 0.14,
				}
			if gate_lance_pressure > 0:
				return {
					"label": "Gate lane",
					"log": "Gallery floor cuts reveal the gate lance line before it pins the route.",
					"momentum": 1,
					"arc": 1 if pressure_bonus > 0 else 0,
					"edge": 1 if depth_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.66 + intensity * 0.16,
					"focus_refund": 0.64 + intensity * 0.18,
					"dash_refund": 0.34 + intensity * 0.12,
					"riposte_refund": 0.42 + intensity * 0.14,
					"sunder_refund": 0.30 + intensity * 0.12,
				}
			if rail_duel_pressure > 0:
				return {
					"label": "Rail read",
					"log": "Gallery rails teach the extended thrust line before the duelist commits.",
					"momentum": 1,
					"arc": 1 if pressure_bonus > 0 else 0,
					"edge": 1 if depth_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.64 + intensity * 0.16,
					"focus_refund": 0.62 + intensity * 0.18,
					"dash_refund": 0.32 + intensity * 0.12,
					"riposte_refund": 0.38 + intensity * 0.14,
				}
			if lane_duel_pressure > 0 or pressure_pair > 0:
				return {
					"label": "Duel lane",
					"log": "Gallery lanes drill the first angle into a dash slash or riposte.",
					"momentum": 1,
					"edge": 1 if depth_bonus > 0 or pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.58 + intensity * 0.16,
					"dash_refund": 0.40 + intensity * 0.16,
					"focus_refund": 0.46 + intensity * 0.16,
					"riposte_refund": 0.40 + intensity * 0.14,
					"sunder_refund": 0.24 + intensity * 0.10,
				}
			return {
				"label": "Line drill",
				"log": "Gallery lanes turn the first thrust into a measured counter.",
				"momentum": 1 if pressure_bonus > 0 else 0,
				"edge": 1 if depth_bonus > 0 else 0,
				"combo_floor": 2 if pressure_bonus > 0 else 1,
				"combo_time": 1.45 + intensity * 0.16,
				"focus_refund": 0.48 + intensity * 0.18,
				"riposte_refund": 0.34 + intensity * 0.14,
				"sunder_refund": 0.24 + intensity * 0.12,
			}
		"bastion":
			if jailer_pressure > 0:
				return {
					"label": "Prism lock",
					"log": "Bastion geometry exposes the lock bars before the jailer commits.",
					"guard_time": 0.38 + intensity * 0.14,
					"guard_refund": 0.44,
					"sunder_refund": 0.44 + intensity * 0.14,
					"rune_cleave_refund": 0.36 + intensity * 0.12,
					"arc": 1 if pressure_bonus > 0 or level_index >= 4 else 0,
					"combo_floor": 2,
					"combo_time": 1.56 + intensity * 0.14,
				}
			if ash_pressure > 0:
				return {
					"label": "Ash brace",
					"log": "Ash-braced floor seams show where the wall will split.",
					"guard_time": 0.36 + intensity * 0.16,
					"guard_refund": 0.46 + intensity * 0.10,
					"sunder_refund": 0.46 + intensity * 0.14,
					"rune_cleave_refund": 0.30 + intensity * 0.10,
					"edge": 1 if pressure_bonus > 0 else 0,
					"combo_floor": 2,
					"combo_time": 1.62 + intensity * 0.14,
				}
			return {
				"label": "Shield read",
				"log": "Bastion geometry exposes brace lanes and steels your counter timing.",
				"guard_time": 0.32 + intensity * 0.14,
				"guard_refund": 0.42,
				"sunder_refund": 0.34 + intensity * 0.12,
				"riposte_refund": 0.28,
				"edge": 1 if pressure_bonus > 0 else 0,
			}
		"command":
			return {
				"label": "Command read",
				"log": "Command markings reveal the rally beat before it lands.",
				"momentum": 1 + pressure_bonus,
				"arc": 1 if pressure_bonus > 0 or level_index >= 4 else 0,
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.58 + intensity * 0.18,
				"guard_refund": 0.34 + intensity * 0.12,
				"crescent_refund": 0.42 + intensity * 0.18,
				"riposte_refund": 0.30 + intensity * 0.12,
			}
		"armory":
			return {
				"label": "Armed stance",
				"log": "Armory discipline primes the next clean strike.",
				"edge": 1 + depth_bonus,
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.50 + intensity * 0.12,
				"guard_refund": 0.35,
				"sunder_refund": 0.28 + intensity * 0.14,
			}
		"dojo":
			var close_drill := enemy_count >= 3 or intensity >= 0.85
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Aerial drill",
					"log": "Dojo wind marks rehearse the catch step against leap pressure.",
					"momentum": 1 + pressure_bonus,
					"edge": 1 if pressure_bonus > 0 or gale_pressure > 0 else 0,
					"sweep_seal": 1 if gale_pressure > 0 and level_index >= 3 else 0,
					"combo_floor": 3 if close_drill or gale_pressure > 0 else 2,
					"combo_time": 1.84 + intensity * 0.18,
					"vault_refund": 0.58 + intensity * 0.18,
					"backstep_refund": 0.42 + intensity * 0.14,
					"feint_refund": 0.36 + intensity * 0.12,
					"dash_refund": 0.30 + intensity * 0.10,
				}
			if rail_duel_pressure > 0:
				return {
					"label": "Rail drill",
					"log": "Dojo rails rehearse the fourth-step thrust read.",
					"momentum": 1 + pressure_bonus,
					"edge": 1,
					"arc": 1 if pressure_bonus > 0 or level_index >= 3 else 0,
					"combo_floor": 3 if close_drill else 2,
					"combo_time": 1.86 + intensity * 0.18,
					"focus_refund": 0.58 + intensity * 0.18,
					"dash_refund": 0.34 + intensity * 0.12,
					"riposte_refund": 0.42 + intensity * 0.14,
				}
			if lane_duel_pressure > 0 or pressure_pair > 0:
				return {
					"label": "Angle drill",
					"log": "Dojo marks rehearse the lane-to-duel handoff.",
					"momentum": 1 + pressure_bonus,
					"edge": 1,
					"sweep_seal": 1 if pressure_bonus > 0 and level_index >= 3 else 0,
					"combo_floor": 3 if close_drill else 2,
					"combo_time": 1.82 + intensity * 0.18,
					"dash_refund": 0.42 + intensity * 0.14,
					"whirl_refund": 0.36 + intensity * 0.16,
					"crescent_refund": 0.44 + intensity * 0.18,
					"riposte_refund": 0.34 + intensity * 0.14,
				}
			return {
				"label": "Drilled rhythm",
				"log": "Dojo marks pull your next attack chain into shape.",
				"momentum": 1 + pressure_bonus,
				"edge": 1,
				"sweep_seal": 1 if pressure_bonus > 0 and (level_index >= 3 or close_drill) else 0,
				"combo_floor": 3 if close_drill else 2,
				"combo_time": 1.75 + intensity * 0.18,
				"whirl_refund": 0.36 + intensity * 0.16,
				"crescent_refund": 0.42 + intensity * 0.20,
				"riposte_refund": 0.28 + intensity * 0.14,
			}
		"forge":
			return {
				"label": "Hot edge",
				"log": "Forge heat wakes a cutting charge.",
				"arc": 1,
				"edge": depth_bonus,
				"combo_floor": 2 if depth_bonus > 0 or pressure_bonus > 0 else 1,
				"combo_time": 1.45 + intensity * 0.14,
				"crescent_refund": 0.35 + intensity * 0.18,
				"focus_refund": 0.30,
			}
		"scout":
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Gale read",
					"log": "Scout markings map the leap arcs and mark where the harrier lands.",
					"arc": 1 if gale_pressure > 0 else 0,
					"dash_refund": 0.30 + intensity * 0.12,
					"vault_refund": 0.42 + intensity * 0.14,
					"backstep_refund": 0.28 + intensity * 0.10,
					"feint_refund": 0.26 + intensity * 0.10,
				}
			if harvest_pressure > 0:
				return {
					"label": "Harvest read",
					"log": "Scout markings trace the harvest pull before it reaches your route.",
					"arc": 1,
					"dash_refund": 0.34 + intensity * 0.12,
					"rune_cleave_refund": 0.36 + intensity * 0.14,
					"sunder_refund": 0.28 + intensity * 0.12,
					"guard_refund": 0.26,
				}
			if jailer_pressure > 0:
				return {
					"label": "Jailer read",
					"log": "Scout markings name the lock angle before the route turns hostile.",
					"arc": 1,
					"focus_refund": 0.42 + intensity * 0.16,
					"sunder_refund": 0.24 + intensity * 0.10,
					"rune_cleave_refund": 0.32 + intensity * 0.12,
					"riposte_refund": 0.28,
				}
			return {
				"label": "Read lanes",
				"log": "Scout markings shorten your first commitment.",
				"arc": 1 if intensity >= 0.50 else 0,
				"focus_refund": 0.45 + intensity * 0.18,
				"riposte_refund": 0.35,
			}
		"waystone":
			if gale_pressure > 0 or aerial_pressure >= 2:
				return {
					"label": "Wind anchor",
					"log": "The waystone weighs the room against leap pressure and steadies your landing.",
					"guard_time": 0.30 + intensity * 0.12,
					"dash_refund": 0.28,
					"vault_refund": 0.44,
					"backstep_refund": 0.30,
					"guard_refund": 0.34,
					"barrier": 1 if pressure_bonus > 0 and gale_pressure > 0 else 0,
				}
			if harvest_pressure > 0:
				return {
					"label": "Anchor route",
					"log": "The waystone anchors the harvest pull and steadies your first counter.",
					"guard_time": 0.38 + intensity * 0.14,
					"dash_refund": 0.32,
					"guard_refund": 0.50,
					"rune_cleave_refund": 0.32,
					"barrier": 1 if pressure_bonus > 0 else 0,
				}
			if jailer_pressure > 0:
				return {
					"label": "Unlock route",
					"log": "The waystone hums against the prism bind and steadies your first guard.",
					"guard_time": 0.36 + intensity * 0.14,
					"dash_refund": 0.28,
					"guard_refund": 0.46,
					"rune_cleave_refund": 0.26,
				}
			return {
				"label": "Route steady",
				"log": "The waystone steadies your guard before the room closes.",
				"guard_time": 0.34 + intensity * 0.14,
				"dash_refund": 0.30,
				"guard_refund": 0.42,
			}
		"shrine":
			return {
				"label": "Oath rhythm",
				"log": "Shrine marks turn pressure into a measured opening.",
				"guard_time": 0.30 + intensity * 0.16,
				"guard_refund": 0.35,
				"focus_refund": 0.32 + intensity * 0.12,
				"riposte_refund": 0.28 + intensity * 0.12,
				"arc": 1 if intensity >= 0.75 or level_index >= 4 else 0,
				"combo_floor": 2 if intensity >= 0.75 else 0,
				"combo_time": 1.42 + intensity * 0.10,
			}
		"fountain":
			return {
				"label": "Clear breath",
				"log": "The fountain hush clears your footing.",
				"cleanse_slow": true,
				"guard_time": 0.24,
				"dash_refund": 0.25,
			}
		"exit":
			if boss_pressure > 0:
				return {
					"label": "Gate read",
					"log": "The Deep Gate maps the boss counter lane before the first slam lands.",
					"guard_time": 0.40 + intensity * 0.16,
					"guard_refund": 0.48 + intensity * 0.14,
					"riposte_refund": 0.40 + intensity * 0.14,
					"sunder_refund": 0.36 + intensity * 0.14,
					"rune_cleave_refund": 0.30 + intensity * 0.12,
					"crescent_refund": 0.28 + intensity * 0.12,
					"arc": 1,
					"edge": 1 if pressure_bonus > 0 or level_index >= 4 else 0,
					"combo_floor": 2 + depth_bonus,
					"combo_time": 1.72 + intensity * 0.18,
				}
			return {
				"label": "Gate steady",
				"log": "The exit route steadies your guard for the last room.",
				"guard_time": 0.28,
				"guard_refund": 0.30,
				"dash_refund": 0.24,
			}
		"treasure":
			if intensity >= 0.65:
				return {
					"label": "Prize focus",
					"log": "Treasure pressure turns into a focused opening.",
					"momentum": 1,
					"focus_refund": 0.24,
				}
	return {}


static func route_segment_profile(from_role: String, to_role: String, route_index: int, room_count: int, threat_profile: Dictionary = {}) -> Dictionary:
	var route_kind := "main"
	if route_index <= 1:
		route_kind = "opening"
	if to_role == "exit" or route_index >= room_count - 1:
		route_kind = "exit"
	elif to_role == "hazard" or to_role == "ambush" or to_role == "overlook" or to_role == "gallery" or to_role == "command" or to_role == "bastion":
		route_kind = "danger"
	elif to_role == "fountain" or to_role == "treasure" or to_role == "waystone" or to_role == "scout":
		route_kind = "relief"
	elif to_role == "armory" or to_role == "forge" or to_role == "dojo":
		route_kind = "prepare"
	elif to_role == "shrine":
		route_kind = "rite"
	elif from_role == "hazard" or from_role == "ambush" or from_role == "command":
		route_kind = "recovery"
	var profile := {
		"kind": route_kind,
		"mark_stride": 2 if route_kind == "exit" or route_kind == "danger" else 3,
		"accent_stride": 2 if route_kind == "prepare" or route_kind == "relief" else 3,
		"wide": route_kind == "exit" or route_kind == "danger",
	}
	return _apply_route_threat_overlay(profile, from_role, to_role, route_index, threat_profile)


static func route_entry_glint_profile(from_role: String, to_role: String, route_index: int, room_count: int, threat_profile: Dictionary = {}) -> Dictionary:
	var segment_profile := route_segment_profile(from_role, to_role, route_index, room_count, threat_profile)
	var route_kind := str(segment_profile.get("kind", "main"))
	var base_kind := str(segment_profile.get("base_kind", route_kind))
	var threat_overlay := bool(segment_profile.get("threat_overlay", false))
	var profile := {
		"kind": route_kind,
		"base_kind": base_kind,
		"threat_overlay": threat_overlay,
		"stride": 2,
		"max_count": 5,
		"delay_step": 0.045,
		"alpha": 0.62,
		"spark_alpha": 0.48,
		"length": 24.0,
		"thickness": 5.0,
		"spark_size": 8.0,
	}
	if to_role == "exit" or route_kind == "exit":
		profile["max_count"] = 6
		profile["alpha"] = 0.72
		profile["spark_alpha"] = 0.58
		profile["length"] = 28.0
	elif threat_overlay:
		profile["stride"] = 1
		profile["max_count"] = 6
		profile["delay_step"] = 0.038
		profile["alpha"] = 0.70
		profile["spark_alpha"] = 0.56
		profile["length"] = 28.0
		profile["thickness"] = 6.0
	elif base_kind == "relief" or route_kind == "relief":
		profile["max_count"] = 4
		profile["alpha"] = 0.52
		profile["spark_alpha"] = 0.42
		profile["length"] = 22.0
	elif base_kind == "prepare" or route_kind == "prepare":
		profile["max_count"] = 4
		profile["alpha"] = 0.58
		profile["spark_alpha"] = 0.50
	elif route_kind == "danger":
		profile["max_count"] = 6
		profile["alpha"] = 0.68
		profile["spark_alpha"] = 0.54
		profile["length"] = 27.0
	return profile


static func route_entry_prompt_profile(segment_profile: Dictionary, from_role: String, to_role: String, route_index: int, room_count: int, threat_profile: Dictionary = {}) -> Dictionary:
	if segment_profile.is_empty():
		return {}
	if route_index <= 0 or room_count <= 1:
		return {}
	var route_kind := str(segment_profile.get("kind", "main"))
	var base_kind := str(segment_profile.get("base_kind", route_kind))
	var prompt_kind := _route_entry_prompt_kind(route_kind, base_kind, from_role, to_role)
	if prompt_kind == "":
		return {}
	var pressure_score := _route_prompt_pressure_score(prompt_kind, threat_profile)
	var priority := pressure_score
	if bool(segment_profile.get("threat_overlay", false)):
		priority += 3
	if route_kind == "danger" or base_kind == "danger":
		priority += 2
	if route_kind == "exit" or to_role == "exit":
		priority += 3
	var intensity := clampf(0.55 + float(priority) * 0.055, 0.56, 1.18)
	return {
		"active": true,
		"kind": prompt_kind,
		"label": _route_entry_prompt_label(prompt_kind),
		"route_kind": route_kind,
		"base_kind": base_kind,
		"from_role": from_role,
		"to_role": to_role,
		"route_index": route_index,
		"priority": priority,
		"intensity": intensity,
		"emphasis": _route_entry_prompt_emphasis(prompt_kind, priority, route_kind, base_kind),
		"threat_overlay": bool(segment_profile.get("threat_overlay", false)),
	}


static func _route_entry_prompt_kind(route_kind: String, base_kind: String, from_role: String, to_role: String) -> String:
	match route_kind:
		"boss_route":
			return "boss_counter"
		"gate_lance_route", "prism_lance_route", "rail_duel_route", "duel_lane_route", "sight_route":
			return "lane_break"
		"shadow_route", "mirage_route", "combo_route", "wind_route":
			return "footwork"
		"command_route", "support_route", "glass_support_route":
			return "support_break"
		"jailer_route", "frost_route", "frostbound_route", "storm_route", "prism_route", "control_route":
			return "control_answer"
		"harvest_route", "plague_route", "blight_route", "summon_route", "siphon_route", "hex_route", "oath_route", "rune_route":
			return "ritual_answer"
		"bastion_route":
			return "brace_break"
	if route_kind == "danger" or base_kind == "danger":
		match to_role:
			"overlook", "gallery":
				return "lane_break"
			"command":
				return "support_break"
			"bastion":
				return "brace_break"
			"hazard":
				return "control_answer"
			"ambush", "dojo":
				return "footwork"
		return "danger_read"
	if route_kind == "exit" or to_role == "exit":
		return "exit_commit"
	if route_kind == "prepare" or base_kind == "prepare":
		return "prepare"
	if route_kind == "relief" or base_kind == "relief":
		return "relief"
	if route_kind == "rite" or base_kind == "rite" or to_role == "shrine":
		return "ritual_answer"
	if from_role == "hazard" or from_role == "ambush" or from_role == "command":
		return "recovery"
	return ""


static func _route_entry_prompt_label(prompt_kind: String) -> String:
	match prompt_kind:
		"boss_counter":
			return "BOSS"
		"lane_break":
			return "LINE"
		"footwork":
			return "MOVE"
		"support_break":
			return "RALLY"
		"control_answer":
			return "CTRL"
		"ritual_answer":
			return "RITE"
		"brace_break":
			return "ARMOR"
		"danger_read":
			return "DANGER"
		"exit_commit":
			return "EXIT"
		"prepare":
			return "KIT"
		"relief":
			return "SAFE"
		"recovery":
			return "REST"
	return ""


static func _route_entry_prompt_emphasis(prompt_kind: String, priority: int, route_kind: String, base_kind: String) -> int:
	var emphasis := 1
	if priority >= 6:
		emphasis += 1
	if route_kind == "exit" or route_kind == "danger" or route_kind == "boss_route":
		emphasis += 1
	if base_kind == "danger":
		emphasis += 1
	if prompt_kind == "boss_counter" or prompt_kind == "exit_commit":
		emphasis += 1
	return mini(emphasis, 4)


static func _route_prompt_pressure_score(prompt_kind: String, threat_profile: Dictionary) -> int:
	match prompt_kind:
		"boss_counter":
			return int(threat_profile.get("boss", 0)) * 3 + int(threat_profile.get("gate_lance", 0)) + int(threat_profile.get("prism_lance", 0))
		"lane_break":
			return int(threat_profile.get("sightline", 0)) + int(threat_profile.get("deadeye", 0)) * 2 + int(threat_profile.get("watcher", 0)) * 2 + int(threat_profile.get("lance", 0)) + int(threat_profile.get("gate_lance", 0)) * 2 + int(threat_profile.get("prism_lance", 0)) * 2 + int(threat_profile.get("rail_duel", 0)) * 2 + int(threat_profile.get("lane_duel", 0)) * 2
		"footwork":
			return int(threat_profile.get("close", 0)) + int(threat_profile.get("aerial", 0)) + int(threat_profile.get("shadow_blade", 0)) * 2 + int(threat_profile.get("vault_shadow", 0)) * 2 + int(threat_profile.get("mist_dance", 0)) * 2 + int(threat_profile.get("combo", 0)) * 2
		"support_break":
			return int(threat_profile.get("support", 0)) + int(threat_profile.get("command", 0)) * 2 + int(threat_profile.get("commander", 0)) * 2 + int(threat_profile.get("glass_support", 0)) * 2
		"control_answer":
			return int(threat_profile.get("control", 0)) + int(threat_profile.get("time", 0)) + int(threat_profile.get("bind", 0)) + int(threat_profile.get("jailer", 0)) * 2 + int(threat_profile.get("frost", 0)) + int(threat_profile.get("storm", 0)) + int(threat_profile.get("prism", 0))
		"ritual_answer":
			return int(threat_profile.get("rune", 0)) + int(threat_profile.get("summon", 0)) + int(threat_profile.get("siphon", 0)) + int(threat_profile.get("hex", 0)) + int(threat_profile.get("oath", 0)) + int(threat_profile.get("plague", 0)) + int(threat_profile.get("blightbound", 0)) * 2 + int(threat_profile.get("harvest", 0)) * 2
		"brace_break":
			return int(threat_profile.get("brace", 0)) + int(threat_profile.get("ward", 0)) + int(threat_profile.get("ash", 0)) * 2
	return 0


static func _apply_route_threat_overlay(profile: Dictionary, from_role: String, to_role: String, route_index: int, threat_profile: Dictionary) -> Dictionary:
	if threat_profile.is_empty():
		return profile
	var route_kind := str(profile.get("kind", "main"))
	if route_kind == "exit" and int(threat_profile.get("gate_lance", 0)) <= 0 and int(threat_profile.get("prism_lance", 0)) <= 0 and int(threat_profile.get("boss", 0)) <= 0:
		return profile
	if route_kind == "relief" and int(threat_profile.get("support", 0)) <= 0:
		return profile

	var overlay_kind := _route_threat_kind(route_kind, from_role, to_role, route_index, threat_profile)
	if overlay_kind == "":
		return profile

	profile["base_kind"] = route_kind
	profile["kind"] = overlay_kind
	profile["mark_stride"] = mini(int(profile.get("mark_stride", 3)), 2)
	profile["accent_stride"] = 2
	profile["wide"] = true
	profile["threat_overlay"] = true
	return profile


static func _route_threat_kind(route_kind: String, from_role: String, to_role: String, route_index: int, threat_profile: Dictionary) -> String:
	var leads_to_pressure := route_kind == "danger" or route_kind == "rite" or to_role == "dojo" or from_role == "hazard" or from_role == "ambush" or from_role == "command"
	var mid_route := route_index >= 2
	if int(threat_profile.get("boss", 0)) > 0 and (to_role == "exit" or route_kind == "exit" or to_role == "bastion" or to_role == "command" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "boss_route"
	if int(threat_profile.get("gate_lance", 0)) > 0 and (to_role == "exit" or to_role == "gallery" or to_role == "overlook" or route_kind == "exit" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "gate_lance_route"
	if int(threat_profile.get("prism_lance", 0)) > 0 and (to_role == "exit" or to_role == "gallery" or to_role == "overlook" or route_kind == "exit" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "prism_lance_route"
	if int(threat_profile.get("combo", 0)) > 0 and (to_role == "ambush" or to_role == "dojo" or to_role == "gallery" or from_role == "ambush" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "combo_route"
	if int(threat_profile.get("mirage", 0)) > 0 and (to_role == "ambush" or to_role == "dojo" or to_role == "gallery" or from_role == "ambush" or (mid_route and route_kind == "main")):
		return "mirage_route"
	if (int(threat_profile.get("shadow_blade", 0)) > 0 or int(threat_profile.get("vault_shadow", 0)) > 0 or int(threat_profile.get("mist_dance", 0)) > 0) and (to_role == "ambush" or to_role == "dojo" or to_role == "gallery" or from_role == "ambush"):
		return "shadow_route"
	if int(threat_profile.get("rail_duel", 0)) > 0 and (to_role == "gallery" or to_role == "dojo" or to_role == "overlook" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "rail_duel_route"
	if (int(threat_profile.get("lane_duel", 0)) > 0 or int(threat_profile.get("pressure_pair", 0)) > 0) and (to_role == "gallery" or to_role == "overlook" or to_role == "dojo" or to_role == "ambush" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "duel_lane_route"
	if (int(threat_profile.get("deadeye", 0)) > 0 or int(threat_profile.get("watcher", 0)) > 0 or int(threat_profile.get("sightline", 0)) >= 2) and (to_role == "overlook" or to_role == "gallery" or route_kind == "danger" or (mid_route and route_kind == "main")):
		return "sight_route"
	if (int(threat_profile.get("gale", 0)) > 0 or int(threat_profile.get("aerial", 0)) >= 2) and (to_role == "ambush" or to_role == "dojo" or to_role == "gallery" or from_role == "ambush" or (mid_route and route_kind == "main")):
		return "wind_route"
	if int(threat_profile.get("rune", 0)) > 0 and (to_role == "hazard" or to_role == "shrine" or route_kind == "danger"):
		return "rune_route"
	if int(threat_profile.get("summon", 0)) > 0 and (to_role == "hazard" or to_role == "shrine" or route_kind == "danger" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "summon_route"
	if int(threat_profile.get("ash", 0)) > 0 and (to_role == "bastion" or to_role == "hazard" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "bastion_route"
	if int(threat_profile.get("ward", 0)) + int(threat_profile.get("brace", 0)) >= 2 and (to_role == "bastion" or leads_to_pressure):
		return "bastion_route"
	var command_score := int(threat_profile.get("command", 0)) + int(threat_profile.get("commander", 0))
	if command_score > 0 and (to_role == "ambush" or to_role == "armory" or to_role == "command" or to_role == "bastion" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "command_route"
	var glass_support_score := int(threat_profile.get("glass_support", 0))
	var jailer_score := int(threat_profile.get("jailer", 0))
	if jailer_score > 0 and (to_role == "bastion" or to_role == "hazard" or to_role == "scout" or to_role == "waystone" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "jailer_route"
	var harvest_score := int(threat_profile.get("harvest", 0))
	if harvest_score > 0 and (to_role == "hazard" or to_role == "waystone" or to_role == "scout" or to_role == "bastion" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "harvest_route"
	if int(threat_profile.get("rift", 0)) >= 2 and (to_role == "hazard" or to_role == "waystone" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "harvest_route"
	var blight_score := int(threat_profile.get("blightbound", 0))
	if blight_score > 0 and (to_role == "hazard" or to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "bastion" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "blight_route"
	var toxic_score := int(threat_profile.get("plague", 0)) + int(threat_profile.get("miasma", 0))
	if toxic_score > 0 and (to_role == "hazard" or to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "bastion" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "plague_route"
	var frostbound_score := int(threat_profile.get("frostbound", 0))
	if frostbound_score > 0 and (to_role == "hazard" or to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "overlook" or to_role == "gallery" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "frostbound_route"
	if int(threat_profile.get("frost", 0)) > 0 and (to_role == "hazard" or to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "overlook" or to_role == "gallery" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "frost_route"
	var storm_score := int(threat_profile.get("storm", 0)) + int(threat_profile.get("shock", 0))
	if storm_score > 0 and (to_role == "hazard" or to_role == "overlook" or to_role == "gallery" or to_role == "waystone" or to_role == "scout" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "storm_route"
	if glass_support_score <= 0 and int(threat_profile.get("support", 0)) > 0 and int(threat_profile.get("prism", 0)) > 0:
		glass_support_score = 1
	if glass_support_score > 0 and (to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "armory" or to_role == "bastion" or to_role == "command" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "glass_support_route"
	if int(threat_profile.get("support", 0)) > 0 and (to_role == "fountain" or to_role == "scout" or to_role == "waystone" or to_role == "armory" or to_role == "bastion" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "support_route"
	if int(threat_profile.get("oath", 0)) > 0 and (to_role == "shrine" or route_kind == "rite" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "oath_route"
	if int(threat_profile.get("hex", 0)) > 0 and (to_role == "hazard" or to_role == "shrine" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "hex_route"
	if int(threat_profile.get("siphon", 0)) > 0 and (to_role == "hazard" or to_role == "fountain" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "siphon_route"
	if int(threat_profile.get("prism", 0)) > 0 and (to_role == "hazard" or to_role == "shrine" or leads_to_pressure or (mid_route and route_kind == "main")):
		return "prism_route"
	var control_score := int(threat_profile.get("control", 0)) + int(threat_profile.get("time", 0)) + int(threat_profile.get("hex", 0)) + int(threat_profile.get("oath", 0)) + int(threat_profile.get("bind", 0))
	if control_score >= 3 and (leads_to_pressure or (mid_route and route_kind == "main")):
		return "control_route"
	return ""


static func _assign_role_candidates(roles: Dictionary, candidates: Array[int], role: String, count: int, room_count: int) -> void:
	for _i in range(maxi(count, 0)):
		if candidates.is_empty():
			return
		roles[_take_role_candidate(candidates, role, room_count)] = role


static func _append_counter_cache_item(selected: Array[String], item_counts: Dictionary, item_type: String, max_owned: int) -> void:
	if selected.has(item_type):
		return
	if int(item_counts.get(item_type, 0)) >= max_owned:
		return
	selected.append(item_type)


static func _count_key(counts: Dictionary, key: String) -> int:
	return int(counts.get(key, 0))


static func _take_role_candidate(candidates: Array[int], role: String, room_count: int) -> int:
	if candidates.size() <= 1:
		return candidates.pop_front()

	var target := _role_target_index(role, room_count)
	var best_candidate_index := -1
	var best_score := INF
	for candidate_index in range(candidates.size()):
		var candidate := int(candidates[candidate_index])
		if not _role_allows_index(role, candidate, room_count):
			continue
		var score := absf(float(candidate) - target) + float(candidate_index) * 0.01
		if score < best_score:
			best_score = score
			best_candidate_index = candidate_index

	if best_candidate_index < 0:
		best_candidate_index = 0
	var selected := int(candidates[best_candidate_index])
	candidates.remove_at(best_candidate_index)
	return selected


static func _role_target_index(role: String, room_count: int) -> float:
	var last_inner_index := maxf(float(room_count - 2), 1.0)
	match role:
		"scout", "waystone":
			return last_inner_index * 0.32
		"treasure":
			return last_inner_index * 0.42
		"armory":
			return last_inner_index * 0.50
		"overlook":
			return last_inner_index * 0.60
		"gallery":
			return last_inner_index * 0.58
		"command":
			return last_inner_index * 0.64
		"bastion":
			return last_inner_index * 0.62
		"dojo":
			return last_inner_index * 0.56
		"fountain", "forge":
			return last_inner_index * 0.58
		"shrine":
			return last_inner_index * 0.68
		"hazard":
			return last_inner_index * 0.66
		"ambush":
			return last_inner_index * 0.76
	return last_inner_index * 0.50


static func _role_allows_index(role: String, room_index: int, room_count: int) -> bool:
	if room_count <= 5:
		return true
	if (role == "hazard" or role == "ambush") and room_index <= 1:
		return false
	if role == "overlook" and (room_index <= 1 or room_index >= room_count - 1):
		return false
	if role == "gallery" and (room_index <= 1 or room_index >= room_count - 1):
		return false
	if role == "command" and (room_index <= 1 or room_index >= room_count - 1):
		return false
	if role == "bastion" and (room_index <= 1 or room_index >= room_count - 1):
		return false
	if role == "dojo" and (room_index <= 1 or room_index >= room_count - 1):
		return false
	if (role == "scout" or role == "waystone") and room_index >= room_count - 2:
		return false
	if role == "shrine" and (room_index <= 2 or room_index >= room_count - 1):
		return false
	return true


static func _enemy_group_count(level_def: Dictionary, enemy_type_names: Array[String]) -> int:
	var count := 0
	for group in level_def.get("enemy_groups", []):
		if enemy_type_names.has(str(group.get("type", ""))):
			count += int(group.get("count", 0))
	return count
