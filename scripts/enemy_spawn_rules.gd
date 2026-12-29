extends RefCounted

const BOSS_PRESSURE := 99
const MIN_ROOM_PRESSURE_LIMIT := 2
const MAX_ROOM_PRESSURE_LIMIT := 7
const HIGH_PRESSURE_TYPE_OVERRIDES := {
	"blade_dancer": 3,
	"echo_duelist": 3,
	"combo_wraith": 3,
	"rail_duelist": 3,
	"shadow_fencer": 3,
	"vault_skulker": 3,
	"mist_dancer": 3,
	"gale_harrier": 3,
	"gate_mason": 3,
	"shield_captain": 3,
	"ash_bulwark": 3,
	"crystal_warden": 3,
	"oath_archon": 3,
	"deadeye": 3,
	"pike_captain": 3,
	"gate_lancer": 3,
	"prism_lancer": 3,
	"line_watcher": 3,
	"war_drummer": 3,
	"ember_archon": 3,
	"cinder_bastion": 3,
	"storm_channeler": 3,
	"glass_mender": 3,
	"prism_jailer": 3,
	"rift_harvester": 3,
}
const SPAWN_PRIORITY_TYPE_BONUSES := {
	"blade_dancer": 2,
	"echo_duelist": 2,
	"combo_wraith": 2,
	"rail_duelist": 2,
	"shadow_fencer": 2,
	"vault_skulker": 2,
	"mist_dancer": 2,
	"gale_harrier": 2,
	"gate_mason": 2,
	"shield_captain": 2,
	"ash_bulwark": 2,
	"crystal_warden": 2,
	"oath_archon": 2,
	"deadeye": 2,
	"pike_captain": 2,
	"gate_lancer": 2,
	"prism_lancer": 2,
	"line_watcher": 2,
	"war_drummer": 2,
	"ember_archon": 2,
	"cinder_bastion": 2,
	"storm_channeler": 2,
	"glass_mender": 2,
	"prism_jailer": 2,
	"rift_harvester": 2,
}
const PREFERRED_ROOM_ROLE_PROFILES := {
	"boss": ["exit"],
	"mender": ["fountain"],
	"sentinel": ["bastion", "hazard"],
	"thorn_sentinel": ["bastion", "hazard"],
	"shield_captain": ["bastion", "hazard"],
	"ash_bulwark": ["bastion", "hazard"],
	"warder": ["bastion", "hazard"],
	"gate_mason": ["bastion", "hazard"],
	"standard_bearer": ["command", "bastion", "armory", "ambush"],
	"clockwarden": ["bastion", "waystone", "hazard"],
	"line_watcher": ["gallery", "overlook", "hazard"],
	"gate_lancer": ["gallery", "exit", "hazard"],
	"prism_lancer": ["gallery", "overlook", "hazard"],
	"deadeye": ["overlook", "hazard"],
	"marksman": ["overlook", "hazard"],
	"lancer": ["gallery", "hazard"],
	"pike_captain": ["gallery", "hazard"],
	"breaker": ["gallery", "hazard"],
	"rail_duelist": ["gallery", "dojo", "ambush"],
	"scarab": ["ambush", "dojo", "hazard"],
	"herald": ["command", "armory", "ambush"],
	"war_drummer": ["command", "armory", "ambush"],
	"dojo_adept": ["dojo", "ambush"],
	"blade_dancer": ["dojo", "ambush"],
	"echo_duelist": ["dojo", "ambush"],
	"combo_wraith": ["dojo", "ambush"],
	"shadow_fencer": ["dojo", "ambush"],
	"mist_dancer": ["dojo", "ambush"],
	"vault_skulker": ["ambush", "dojo", "hazard"],
	"bat": ["ambush"],
	"wisp": ["ambush"],
	"leaper": ["ambush"],
	"reaver": ["ambush"],
	"duelist": ["ambush"],
	"mirror": ["ambush"],
	"stalker": ["ambush"],
	"brute": ["hazard"],
	"cultist": ["hazard"],
	"bombardier": ["hazard"],
	"pyromancer": ["hazard"],
	"ember_archon": ["hazard"],
	"cinder_bastion": ["hazard"],
	"conductor": ["hazard"],
	"storm_channeler": ["hazard"],
	"timekeeper": ["hazard"],
	"bonecaller": ["hazard"],
	"siphoner": ["hazard"],
	"hexbinder": ["hazard"],
	"trapper": ["hazard"],
	"frostbinder": ["hazard"],
	"binder": ["hazard"],
	"spore": ["hazard"],
	"plague_bloom": ["hazard"],
	"sapper": ["hazard"],
	"rift_harvester": ["hazard"],
	"runesmith": ["hazard"],
}


static func build_spawn_sequence(level_def: Dictionary, enemy_types: Dictionary) -> Array[String]:
	var spawn_types: Array[String] = []
	for group in level_def.get("enemy_groups", []):
		var enemy_type := str(group.get("type", "slime"))
		var count := int(group.get("count", 0))
		for _i in range(maxi(count, 0)):
			spawn_types.append(enemy_type)

	spawn_types = sort_spawn_types(spawn_types, enemy_types)
	var pressure_budget := int(level_def.get("enemy_pressure_budget", 0))
	if pressure_budget > 0:
		spawn_types = limit_by_budget(spawn_types, pressure_budget, enemy_types)
	return spawn_types


static func limit_by_budget(spawn_types: Array[String], pressure_budget: int, enemy_types: Dictionary) -> Array[String]:
	var selected: Array[String] = []
	var boss_types: Array[String] = []
	var high_pressure_types: Array[String] = []
	var low_pressure_types: Array[String] = []
	for enemy_type in spawn_types:
		var pressure := type_pressure(enemy_type, enemy_types)
		if pressure >= BOSS_PRESSURE:
			boss_types.append(enemy_type)
		elif pressure <= 1:
			low_pressure_types.append(enemy_type)
		else:
			high_pressure_types.append(enemy_type)

	var used_pressure := 0
	for enemy_type in boss_types:
		selected.append(enemy_type)

	var low_pressure_reserve := low_pressure_reserve_for_budget(pressure_budget, low_pressure_types.size())
	var high_pressure_budget := maxi(pressure_budget - low_pressure_reserve, 0)
	var deferred_high_pressure: Array[String] = []
	for enemy_type in high_pressure_types:
		var pressure := type_pressure(enemy_type, enemy_types)
		if used_pressure + pressure <= high_pressure_budget:
			selected.append(enemy_type)
			used_pressure += pressure
		else:
			deferred_high_pressure.append(enemy_type)

	var selected_low_pressure := 0
	for enemy_type in low_pressure_types:
		if selected_low_pressure >= low_pressure_reserve:
			break
		var pressure := type_pressure(enemy_type, enemy_types)
		if used_pressure + pressure > pressure_budget:
			break
		selected.append(enemy_type)
		used_pressure += pressure
		selected_low_pressure += 1

	for enemy_type in deferred_high_pressure:
		var pressure := type_pressure(enemy_type, enemy_types)
		if used_pressure + pressure <= pressure_budget:
			selected.append(enemy_type)
			used_pressure += pressure

	for i in range(selected_low_pressure, low_pressure_types.size()):
		var enemy_type := low_pressure_types[i]
		var pressure := type_pressure(enemy_type, enemy_types)
		if used_pressure + pressure > pressure_budget:
			break
		selected.append(enemy_type)
		used_pressure += pressure

	if selected.is_empty() and not spawn_types.is_empty():
		selected.append(spawn_types[0])
	return sort_spawn_types(selected, enemy_types)


static func low_pressure_reserve_for_budget(pressure_budget: int, low_pressure_count: int) -> int:
	if low_pressure_count <= 0 or pressure_budget < 8:
		return 0
	var reserve := 1
	if pressure_budget >= 14:
		reserve = 2
	if pressure_budget >= 24:
		reserve = 3
	if pressure_budget >= 30:
		reserve = 4
	return mini(reserve, low_pressure_count)


static func sort_spawn_types(spawn_types: Array[String], enemy_types: Dictionary) -> Array[String]:
	var sorted_types: Array[String] = []
	for enemy_type in spawn_types:
		var inserted := false
		for index in range(sorted_types.size()):
			if compare_spawn_priority(enemy_type, sorted_types[index], enemy_types):
				sorted_types.insert(index, enemy_type)
				inserted = true
				break
		if not inserted:
			sorted_types.append(enemy_type)
	return sorted_types


static func compare_spawn_priority(a: String, b: String, enemy_types: Dictionary) -> bool:
	var a_priority := spawn_priority(a, enemy_types)
	var b_priority := spawn_priority(b, enemy_types)
	if a_priority == b_priority:
		return a.naturalnocasecmp_to(b) < 0
	return a_priority > b_priority


static func spawn_priority(enemy_type: String, enemy_types: Dictionary) -> int:
	var definition: Dictionary = enemy_types.get(enemy_type, enemy_types.get("slime", {}))
	var role := str(definition.get("role", "normal"))
	if role == "boss":
		return 100
	var priority := type_pressure(enemy_type, enemy_types)
	priority += int(SPAWN_PRIORITY_TYPE_BONUSES.get(enemy_type, 0))
	match role:
		"summoner", "siphoner", "hexbinder", "oracle", "timekeeper", "stalker", "warder", "runesmith", "herald":
			priority += 3
		"marksman", "bombardier", "igniter", "conductor", "mirror", "binder", "breaker", "lancer", "spore", "sapper":
			priority += 2
		"mender", "support", "sentinel", "armored", "heavy":
			priority += 1
	return priority


static func type_pressure(enemy_type: String, enemy_types: Dictionary) -> int:
	if HIGH_PRESSURE_TYPE_OVERRIDES.has(enemy_type):
		return int(HIGH_PRESSURE_TYPE_OVERRIDES[enemy_type])
	var definition: Dictionary = enemy_types.get(enemy_type, enemy_types.get("slime", {}))
	match str(definition.get("role", "normal")):
		"boss":
			return BOSS_PRESSURE
		"summoner", "siphoner", "hexbinder", "oracle", "warder", "runesmith", "herald", "mender", "support", "timekeeper", "stalker", "marksman", "bombardier", "igniter", "conductor", "mirror", "binder", "breaker", "lancer", "spore", "sapper", "sentinel", "armored", "heavy":
			return 2
		"leaper", "charger", "sweeper", "duelist", "dodger":
			return 2
	return 1


static func preferred_room_role(enemy_type: String, available_room_roles: Array[String]) -> String:
	var profiled_role := _preferred_profile_room_role(enemy_type, available_room_roles)
	if profiled_role != "":
		return profiled_role
	if _is_shrine_ritual_enemy_type(enemy_type):
		return "shrine" if _role_available(available_room_roles, "shrine") else "hazard"
	return ""


static func _preferred_profile_room_role(enemy_type: String, available_room_roles: Array[String]) -> String:
	var profile: Array = PREFERRED_ROOM_ROLE_PROFILES.get(enemy_type, [])
	if profile.is_empty():
		return ""
	for index in range(profile.size()):
		var room_role := str(profile[index])
		if index == profile.size() - 1 or _role_available(available_room_roles, room_role):
			return room_role
	return ""


static func room_affinity_score(enemy_type: String, room_role: String, existing_enemy_types: Array[String], enemy_types: Dictionary) -> int:
	var definition: Dictionary = enemy_types.get(enemy_type, enemy_types.get("slime", {}))
	var role := str(definition.get("role", "normal"))
	var score := 0
	match room_role:
		"command":
			if _is_command_type(enemy_type, role):
				score += 4
			if _has_command_type(existing_enemy_types, enemy_types):
				score += 2
			if role == "mender" or role == "support":
				score += 1
		"bastion":
			if _is_bastion_type(enemy_type, role):
				score += 4
			if role == "mender" or role == "support":
				score += 2
			if existing_enemy_types.has("standard_bearer") and (role == "sentinel" or role == "warder"):
				score += 2
			if enemy_type == "standard_bearer" and _has_any(existing_enemy_types, ["sentinel", "thorn_sentinel", "shield_captain", "ash_bulwark", "warder", "gate_mason"]):
				score += 2
			if enemy_type == "shield_captain" and _has_any(existing_enemy_types, ["standard_bearer", "war_drummer", "warder", "gate_mason", "ash_bulwark"]):
				score += 2
			if enemy_type == "ash_bulwark" and _has_any(existing_enemy_types, ["cinder_bastion", "ember_archon", "standard_bearer", "shield_captain"]):
				score += 2
		"overlook":
			if enemy_type == "deadeye" or enemy_type == "line_watcher" or role == "marksman":
				score += 4
			if role == "bombardier" or role == "conductor" or enemy_type == "ember_archon":
				score += 2
			if existing_enemy_types.has("deadeye") or existing_enemy_types.has("line_watcher"):
				score += 1
		"gallery":
			if enemy_type == "pike_captain" or enemy_type == "gate_lancer" or enemy_type == "prism_lancer" or enemy_type == "line_watcher" or enemy_type == "rail_duelist" or role == "lancer" or role == "breaker":
				score += 4
			if enemy_type == "prism_jailer":
				score += 3
			if existing_enemy_types.has("pike_captain") and (role == "lancer" or enemy_type == "line_watcher"):
				score += 2
			if enemy_type == "gate_lancer" and _has_any(existing_enemy_types, ["pike_captain", "line_watcher", "rail_duelist"]):
				score += 2
			if enemy_type == "prism_lancer" and _has_any(existing_enemy_types, ["line_watcher", "deadeye", "prism_jailer", "rail_duelist"]):
				score += 2
			if enemy_type == "rail_duelist" and _has_any(existing_enemy_types, ["line_watcher", "pike_captain", "deadeye"]):
				score += 2
		"dojo":
			if enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or enemy_type == "combo_wraith" or enemy_type == "rail_duelist" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or role == "duelist" or role == "sweeper" or role == "charger":
				score += 4
			if _has_any(existing_enemy_types, ["blade_dancer", "echo_duelist", "combo_wraith", "rail_duelist", "shadow_fencer", "vault_skulker", "mist_dancer"]):
				score += 1
		"hazard":
			if role == "trapper" or role == "binder" or role == "sapper" or role == "runesmith" or role == "timekeeper" or role == "spore" or role == "warder":
				score += 3
			if enemy_type == "rift_harvester":
				score += 2
			if enemy_type == "prism_jailer" and _has_any(existing_enemy_types, ["crystal_warden", "glass_mender", "hexbinder", "runesmith"]):
				score += 2
			if enemy_type == "rift_harvester" and _has_any(existing_enemy_types, ["sapper", "runesmith", "frostbinder", "prism_jailer"]):
				score += 2
			if _is_fire_zone_type(enemy_type, role):
				score += 3 if enemy_type == "ember_archon" or enemy_type == "cinder_bastion" or enemy_type == "ash_bulwark" else 2
			if _has_fire_zone_type(existing_enemy_types, enemy_types) and _is_fire_zone_type(enemy_type, role):
				score += 2
			if _is_shock_zone_type(enemy_type, role):
				score += 3 if enemy_type == "storm_channeler" else 2
			if _has_shock_zone_type(existing_enemy_types, enemy_types) and _is_shock_zone_type(enemy_type, role):
				score += 2
		"ambush":
			if role == "stalker" or role == "leaper" or role == "mirror" or role == "charger" or enemy_type == "gale_harrier" or enemy_type == "combo_wraith" or enemy_type == "rail_duelist" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer":
				score += 3
		"shrine":
			if _is_shrine_ritual_type(enemy_type, role):
				score += 4
			if _has_shrine_ritual_type(existing_enemy_types, enemy_types):
				score += 2
			if role == "mender" or role == "support":
				score += 1
			if enemy_type == "oath_archon" and _has_any(existing_enemy_types, ["oracle", "hexbinder", "runesmith"]):
				score += 2
			if enemy_type == "runesmith" and _has_any(existing_enemy_types, ["bonecaller", "hexbinder", "oracle", "oath_archon"]):
				score += 1
		"armory", "fountain":
			if role == "mender" or role == "support":
				score += 3
			if enemy_type == "glass_mender":
				score += 1
		"exit":
			if enemy_type == "gate_lancer":
				score += 5
			elif role == "lancer" or enemy_type == "line_watcher" or enemy_type == "rail_duelist":
				score += 2
	if existing_enemy_types.has(enemy_type):
		score -= 1
	if role == "charger" and _has_any(existing_enemy_types, ["scarab"]):
		score -= 2
	score -= room_combo_pressure_penalty(enemy_type, room_role, existing_enemy_types, enemy_types)
	return score


static func room_combo_pressure_penalty(enemy_type: String, room_role: String, existing_enemy_types: Array[String], enemy_types: Dictionary) -> int:
	var profile := room_combo_pressure_profile(enemy_type, room_role, existing_enemy_types, enemy_types)
	return int(profile.get("penalty", 0))


static func room_combo_pressure_allowed(enemy_type: String, room_role: String, existing_enemy_types: Array[String], enemy_types: Dictionary) -> bool:
	if enemy_type == "boss" or existing_enemy_types.is_empty():
		return true
	var profile := room_combo_pressure_profile(enemy_type, room_role, existing_enemy_types, enemy_types)
	var incoming_tags: Array[String] = profile.get("incoming_tags", [])
	var counts: Dictionary = profile.get("existing_counts", {})
	var pressure := type_pressure(enemy_type, enemy_types)
	if int(profile.get("exact_matches", 0)) >= 2 and pressure >= 3:
		return false
	if incoming_tags.has("control") and int(counts.get("control", 0)) >= 2 and room_role != "shrine" and room_role != "command":
		return false
	if incoming_tags.has("lane") and int(counts.get("lane", 0)) >= 2 and room_role != "gallery" and room_role != "overlook" and room_role != "exit":
		return false
	if incoming_tags.has("zone") and int(counts.get("zone", 0)) >= 2 and room_role != "hazard":
		return false
	if incoming_tags.has("burst") and int(counts.get("burst", 0)) >= 2 and room_role != "dojo" and room_role != "ambush":
		return false
	return int(profile.get("penalty", 0)) < 7


static func room_combo_mix_profile(room_role: String, room_enemy_types: Array[String], enemy_types: Dictionary) -> Dictionary:
	var counts := {
		"control": 0,
		"lane": 0,
		"zone": 0,
		"burst": 0,
		"shield": 0,
		"support": 0,
		"ritual": 0,
	}
	var total_tags := 0
	for enemy_type in room_enemy_types:
		var definition: Dictionary = enemy_types.get(enemy_type, {})
		var role := str(definition.get("role", "normal"))
		for tag in _combo_pressure_tags(enemy_type, role):
			counts[tag] = int(counts.get(tag, 0)) + 1
			total_tags += 1

	var dominant_tag := ""
	var secondary_tag := ""
	var dominant_count := 0
	var secondary_count := 0
	var axis_count := 0
	for tag in counts.keys():
		var count := int(counts[tag])
		if count <= 0:
			continue
		axis_count += 1
		if count > dominant_count:
			secondary_tag = dominant_tag
			secondary_count = dominant_count
			dominant_tag = str(tag)
			dominant_count = count
		elif count > secondary_count:
			secondary_tag = str(tag)
			secondary_count = count

	var severity := axis_count + maxi(dominant_count - 1, 0)
	if room_role == "hazard" and dominant_tag == "zone":
		severity = maxi(severity - 1, 0)
	if room_role == "gallery" and dominant_tag == "lane":
		severity = maxi(severity - 1, 0)
	if room_role == "shrine" and dominant_tag == "ritual":
		severity = maxi(severity - 1, 0)
	return {
		"active": total_tags > 0 and dominant_tag != "",
		"counts": counts,
		"dominant_tag": dominant_tag,
		"secondary_tag": secondary_tag,
		"axis_count": axis_count,
		"severity": clampi(severity, 0, 6),
	}


static func room_combo_pressure_profile(enemy_type: String, room_role: String, existing_enemy_types: Array[String], enemy_types: Dictionary) -> Dictionary:
	var definition: Dictionary = enemy_types.get(enemy_type, enemy_types.get("slime", {}))
	var role := str(definition.get("role", "normal"))
	var incoming_tags := _combo_pressure_tags(enemy_type, role)
	var pressure := type_pressure(enemy_type, enemy_types)
	var penalty := 0
	var exact_matches := 0
	var control_count := 0
	var lane_count := 0
	var zone_count := 0
	var burst_count := 0
	var shield_count := 0
	var support_count := 0
	var ritual_count := 0

	for existing_type in existing_enemy_types:
		var existing_definition: Dictionary = enemy_types.get(existing_type, {})
		var existing_role := str(existing_definition.get("role", "normal"))
		var existing_tags := _combo_pressure_tags(existing_type, existing_role)
		if existing_type == enemy_type:
			exact_matches += 1
		if existing_tags.has("control"):
			control_count += 1
		if existing_tags.has("lane"):
			lane_count += 1
		if existing_tags.has("zone"):
			zone_count += 1
		if existing_tags.has("burst"):
			burst_count += 1
		if existing_tags.has("shield"):
			shield_count += 1
		if existing_tags.has("support"):
			support_count += 1
		if existing_tags.has("ritual"):
			ritual_count += 1
		penalty += _shared_combo_tag_penalty(incoming_tags, existing_tags, room_role)

	if exact_matches > 0:
		penalty += exact_matches * (2 if pressure >= 3 else 1)
	if incoming_tags.has("control"):
		penalty += control_count * (2 if room_role != "shrine" and room_role != "command" else 1)
		if lane_count > 0:
			penalty += 1
		if zone_count > 0:
			penalty += 1
	if incoming_tags.has("lane"):
		penalty += lane_count * (1 if room_role == "gallery" or room_role == "overlook" else 2)
		if control_count > 0 and room_role != "gallery":
			penalty += 1
	if incoming_tags.has("zone"):
		penalty += zone_count * (1 if room_role == "hazard" else 2)
		if control_count > 0:
			penalty += 1
	if incoming_tags.has("burst"):
		penalty += burst_count * (1 if room_role == "dojo" or room_role == "ambush" else 2)
		if control_count > 0 or lane_count > 0:
			penalty += 1
	if incoming_tags.has("shield") and shield_count > 0 and room_role != "bastion":
		penalty += shield_count
	if incoming_tags.has("support") and (shield_count > 0 or control_count > 0):
		penalty += 1
	if incoming_tags.has("ritual"):
		penalty += ritual_count * (1 if room_role == "shrine" else 2)

	penalty = maxi(penalty - _room_combo_theme_relief(room_role, incoming_tags), 0)
	return {
		"penalty": clampi(penalty, 0, 8),
		"incoming_tags": incoming_tags,
		"existing_counts": {
			"control": control_count,
			"lane": lane_count,
			"zone": zone_count,
			"burst": burst_count,
			"shield": shield_count,
			"support": support_count,
			"ritual": ritual_count,
		},
		"exact_matches": exact_matches,
	}


static func _is_command_type(enemy_type: String, role: String) -> bool:
	return role == "herald" or enemy_type == "standard_bearer" or enemy_type == "war_drummer"


static func _is_bastion_type(enemy_type: String, role: String) -> bool:
	return role == "sentinel" or role == "warder" or enemy_type == "gate_mason" or enemy_type == "thorn_sentinel" or enemy_type == "shield_captain" or enemy_type == "ash_bulwark" or enemy_type == "standard_bearer"


static func _is_fire_zone_type(enemy_type: String, role: String) -> bool:
	return role == "igniter" or role == "bombardier" or enemy_type == "ember_archon" or enemy_type == "cinder_bastion" or enemy_type == "ash_bulwark" or enemy_type == "pyromancer"


static func _is_shock_zone_type(enemy_type: String, role: String) -> bool:
	return role == "conductor" or enemy_type == "storm_channeler"


static func _is_shrine_ritual_enemy_type(enemy_type: String) -> bool:
	return enemy_type == "bonecaller" or enemy_type == "siphoner" or enemy_type == "hexbinder" or enemy_type == "oracle" or enemy_type == "oath_archon" or enemy_type == "runesmith"


static func _is_shrine_ritual_type(enemy_type: String, role: String) -> bool:
	return _is_shrine_ritual_enemy_type(enemy_type) or role == "summoner" or role == "siphoner" or role == "hexbinder" or role == "oracle" or role == "runesmith"


static func _has_command_type(enemy_types_in_room: Array[String], enemy_types: Dictionary) -> bool:
	for existing_type in enemy_types_in_room:
		var definition: Dictionary = enemy_types.get(existing_type, {})
		if _is_command_type(existing_type, str(definition.get("role", ""))):
			return true
	return false


static func _has_fire_zone_type(enemy_types_in_room: Array[String], enemy_types: Dictionary) -> bool:
	for existing_type in enemy_types_in_room:
		var definition: Dictionary = enemy_types.get(existing_type, {})
		if _is_fire_zone_type(existing_type, str(definition.get("role", ""))):
			return true
	return false


static func _has_shock_zone_type(enemy_types_in_room: Array[String], enemy_types: Dictionary) -> bool:
	for existing_type in enemy_types_in_room:
		var definition: Dictionary = enemy_types.get(existing_type, {})
		if _is_shock_zone_type(existing_type, str(definition.get("role", ""))):
			return true
	return false


static func _has_shrine_ritual_type(enemy_types_in_room: Array[String], enemy_types: Dictionary) -> bool:
	for existing_type in enemy_types_in_room:
		var definition: Dictionary = enemy_types.get(existing_type, {})
		if _is_shrine_ritual_type(existing_type, str(definition.get("role", ""))):
			return true
	return false


static func _has_any(values: Array[String], candidates: Array[String]) -> bool:
	for candidate in candidates:
		if values.has(candidate):
			return true
	return false


static func _combo_pressure_tags(enemy_type: String, role: String) -> Array[String]:
	var tags: Array[String] = []
	if role == "binder" or role == "hexbinder" or role == "timekeeper" or role == "oracle" or role == "runesmith" or role == "warder" or enemy_type == "prism_jailer" or enemy_type == "clockwarden":
		tags.append("control")
	if role == "marksman" or role == "lancer" or role == "breaker" or enemy_type == "deadeye" or enemy_type == "line_watcher" or enemy_type == "gate_lancer" or enemy_type == "pike_captain" or enemy_type == "rail_duelist":
		tags.append("lane")
	if role == "igniter" or role == "conductor" or role == "spore" or role == "sapper" or role == "trapper" or role == "bombardier" or enemy_type == "rift_harvester" or enemy_type == "cinder_bastion" or enemy_type == "storm_channeler":
		tags.append("zone")
	if role == "charger" or role == "leaper" or role == "stalker" or role == "duelist" or role == "sweeper" or enemy_type == "blade_dancer" or enemy_type == "combo_wraith" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or enemy_type == "gale_harrier":
		tags.append("burst")
	if role == "sentinel" or role == "heavy" or role == "armored" or enemy_type == "shield_captain" or enemy_type == "ash_bulwark" or enemy_type == "gate_mason" or enemy_type == "crystal_warden":
		tags.append("shield")
	if role == "mender" or role == "support" or role == "herald" or enemy_type == "standard_bearer" or enemy_type == "war_drummer" or enemy_type == "glass_mender":
		tags.append("support")
	if _is_shrine_ritual_type(enemy_type, role) or role == "summoner" or role == "siphoner":
		tags.append("ritual")
	return tags


static func _shared_combo_tag_penalty(incoming_tags: Array[String], existing_tags: Array[String], room_role: String) -> int:
	var penalty := 0
	for tag in incoming_tags:
		if not existing_tags.has(tag):
			continue
		match tag:
			"control":
				penalty += 1 if room_role == "shrine" or room_role == "command" else 2
			"lane":
				penalty += 1 if room_role == "gallery" or room_role == "overlook" else 2
			"zone":
				penalty += 1 if room_role == "hazard" else 2
			"burst":
				penalty += 1 if room_role == "dojo" or room_role == "ambush" else 2
			"ritual":
				penalty += 1 if room_role == "shrine" else 2
			_:
				penalty += 1
	return penalty


static func _room_combo_theme_relief(room_role: String, incoming_tags: Array[String]) -> int:
	match room_role:
		"command":
			return 2 if incoming_tags.has("support") else (1 if incoming_tags.has("control") else 0)
		"bastion":
			return 2 if incoming_tags.has("shield") else (1 if incoming_tags.has("support") else 0)
		"gallery", "overlook", "exit":
			return 2 if incoming_tags.has("lane") else 0
		"dojo", "ambush":
			return 2 if incoming_tags.has("burst") else 0
		"hazard":
			return 2 if incoming_tags.has("zone") else 1 if incoming_tags.has("control") else 0
		"shrine":
			return 2 if incoming_tags.has("ritual") else 1 if incoming_tags.has("control") else 0
	return 0


static func _role_available(available_room_roles: Array[String], role: String) -> bool:
	return available_room_roles.has(role)


static func room_pressure_limit(room_area: int, role: String, level_index: int) -> int:
	var limit := MIN_ROOM_PRESSURE_LIMIT
	if room_area >= 26:
		limit += 1
	if room_area >= 38:
		limit += 1
	if role == "hazard" or role == "ambush" or role == "overlook" or role == "gallery" or role == "command" or role == "dojo" or role == "shrine":
		limit += 1
	if role == "exit":
		limit += 1
	if level_index >= 3:
		limit += 1
	if role == "treasure" or role == "fountain" or role == "scout" or role == "waystone":
		limit = mini(limit, 3)
	if level_index <= 0:
		limit = mini(limit, 2)
	return clampi(limit, MIN_ROOM_PRESSURE_LIMIT, MAX_ROOM_PRESSURE_LIMIT)
