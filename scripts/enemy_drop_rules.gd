extends RefCounted

const SPECIAL_DROP_TYPES: Array[String] = [
	"ash_bulwark",
	"deadeye",
	"line_watcher",
	"shadow_fencer",
	"vault_skulker",
	"mist_dancer",
	"oath_archon",
	"storm_channeler",
	"glass_mender",
	"prism_jailer",
	"rift_harvester",
	"gale_harrier",
	"pike_captain",
	"gate_lancer",
	"prism_lancer",
	"rail_duelist",
	"clockwarden",
	"crystal_warden",
	"blade_dancer",
	"echo_duelist",
	"combo_wraith",
	"standard_bearer",
	"shield_captain",
	"ember_archon",
	"war_drummer",
	"frostbinder",
	"thorn_sentinel",
	"gate_mason",
	"cinder_bastion",
]

const ROLE_DROP_ROLES: Array[String] = [
	"caster",
	"bombardier",
	"igniter",
	"conductor",
	"marksman",
	"timekeeper",
	"stalker",
	"summoner",
	"siphoner",
	"hexbinder",
	"oracle",
	"mirror",
	"splitter",
	"duelist",
	"lancer",
	"breaker",
	"spore",
	"sapper",
	"trapper",
	"binder",
	"sentinel",
	"charger",
	"armored",
	"heavy",
	"sweeper",
	"mender",
	"support",
	"warder",
	"runesmith",
	"herald",
	"dodger",
	"leaper",
]


static func has_special_type_drop(enemy_type: String) -> bool:
	return SPECIAL_DROP_TYPES.has(enemy_type)


static func has_role_drop(role: String) -> bool:
	return ROLE_DROP_ROLES.has(role)


static func combo_pressure_drop(room_combo_profile: Dictionary, level_index: int, roll: float) -> String:
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return ""
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if tag == "" or severity < 3:
		return ""
	var chance := 0.18 + float(mini(severity, 5) - 3) * 0.08
	if roll >= chance:
		return ""
	var pick_roll := roll / maxf(chance, 0.001)
	return _combo_pressure_drop_item(tag, level_index, pick_roll)


static func combo_pressure_drop_chance(base_chance: float, enemy: Dictionary, room_combo_profile: Dictionary) -> float:
	if str(enemy.get("role", "")) == "boss" or str(enemy.get("role", "")) == "summoned":
		return base_chance
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return base_chance
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if tag == "" or severity < 3:
		return base_chance
	var bonus := 0.04 + float(mini(severity, 5) - 3) * 0.045
	if bool(enemy.get("elite", false)):
		bonus += 0.08
	if _is_combo_pressure_anchor(enemy, tag):
		bonus += 0.10
	elif _is_combo_pressure_support(enemy, tag):
		bonus += 0.05
	return clampf(base_chance + bonus, 0.0, 0.78)


static func combo_pressure_drop_profile(enemy: Dictionary, room_combo_profile: Dictionary, level_index: int, roll: float, pick_roll: float) -> Dictionary:
	if str(enemy.get("role", "")) == "boss" or str(enemy.get("role", "")) == "summoned":
		return {}
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return {}
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if tag == "" or severity < 3:
		return {}
	var anchor := _is_combo_pressure_anchor(enemy, tag)
	var support := _is_combo_pressure_support(enemy, tag)
	var chance := 0.22 + float(mini(severity, 5) - 3) * 0.08
	if bool(enemy.get("elite", false)):
		chance += 0.12
	if anchor:
		chance += 0.16
	elif support:
		chance += 0.08
	if roll >= clampf(chance, 0.0, 0.82):
		return {}
	var item_type := _combo_pressure_drop_item(tag, level_index, pick_roll)
	if item_type == "":
		return {}
	return {
		"type": item_type,
		"room_combo_tag": tag,
		"room_combo_severity": severity,
		"room_combo_drop": true,
		"room_combo_drop_reason": _combo_pressure_drop_reason(enemy, tag, anchor, support),
		"room_combo_drop_label": _combo_pressure_drop_label(tag, anchor, support),
		"room_combo_drop_anchor": anchor,
		"room_combo_drop_support": support,
	}


static func special_type_drop_profile(enemy_type: String, level_index: int, roll: float) -> Dictionary:
	var item_type := special_type_drop(enemy_type, level_index, roll)
	if item_type == "":
		return {}
	var profile := {
		"type": item_type,
	}
	if _has_counter_read_feedback(enemy_type):
		profile["enemy_drop_feedback"] = true
		profile["enemy_drop_feedback_key"] = _counter_read_feedback_key(enemy_type)
		profile["enemy_drop_feedback_label"] = _counter_read_drop_label(enemy_type)
		profile["enemy_drop_feedback_reason"] = _counter_read_drop_reason(enemy_type, item_type)
		profile["enemy_drop_feedback_intensity"] = _counter_read_feedback_intensity(enemy_type, item_type)
	return profile


static func _combo_pressure_drop_item(tag: String, level_index: int, pick_roll: float) -> String:
	match tag:
		"control":
			if pick_roll < 0.22 and level_index >= 2:
				return "hourglass"
			if pick_roll < 0.42 and level_index >= 2:
				return "silence_chime"
			if pick_roll < 0.58 and level_index >= 2:
				return "anchor_charm"
			if pick_roll < 0.74 and level_index >= 1:
				return "route_chalk"
			return "ward"
		"lane":
			if pick_roll < 0.20 and level_index >= 3:
				return "line_sigil"
			if pick_roll < 0.34 and level_index >= 3:
				return "rail_spike"
			if pick_roll < 0.50 and level_index >= 2:
				return "sight_lens"
			if pick_roll < 0.64 and level_index >= 1:
				return "vault_emblem"
			if pick_roll < 0.78 and level_index >= 1:
				return "lance_charm"
			return "smoke_bomb" if level_index >= 2 else "coin"
		"zone":
			if pick_roll < 0.20 and level_index >= 2:
				return "frost_vial"
			if pick_roll < 0.38 and level_index >= 2:
				return "stone_salve"
			if pick_roll < 0.54 and level_index >= 2:
				return "rain_charm"
			if pick_roll < 0.70 and level_index >= 2:
				return "grounding_rod"
			return "lantern"
		"burst":
			if pick_roll < 0.16 and level_index >= 1:
				return "combo_orb"
			if pick_roll < 0.30 and level_index >= 2:
				return "wind_pin"
			if pick_roll < 0.46 and level_index >= 2:
				return "parry_bell"
			if pick_roll < 0.62 and level_index >= 1:
				return "vault_emblem"
			if pick_roll < 0.76 and level_index >= 2:
				return "smoke_bomb"
			if pick_roll < 0.88 and level_index >= 2:
				return "sweep_seal"
			return "mirage_fan" if level_index >= 1 else "coin"
		"shield":
			if pick_roll < 0.22 and level_index >= 2:
				return "sunder_glyph"
			if pick_roll < 0.40 and level_index >= 2:
				return "shatter_orb"
			if pick_roll < 0.56 and level_index >= 3:
				return "bastion_chisel"
			if pick_roll < 0.72 and level_index >= 2:
				return "guard_lantern"
			return "ward"
		"support":
			if pick_roll < 0.24 and level_index >= 2:
				return "silence_chime"
			if pick_roll < 0.42 and level_index >= 3:
				return "mender_bell"
			if pick_roll < 0.58 and level_index >= 2:
				return "war_standard"
			if pick_roll < 0.72 and level_index >= 1:
				return "battle_charm"
			return "potion"
		"ritual":
			if pick_roll < 0.22 and level_index >= 3:
				return "rite_blade"
			if pick_roll < 0.40 and level_index >= 3:
				return "oath_lens"
			if pick_roll < 0.56 and level_index >= 2:
				return "seal_charm"
			if pick_roll < 0.72 and level_index >= 2:
				return "arc_prism"
			return "grave_salt" if level_index >= 2 else "ember"
	return ""


static func _is_combo_pressure_anchor(enemy: Dictionary, combo_tag: String) -> bool:
	var role := str(enemy.get("role", ""))
	var enemy_type := str(enemy.get("type", ""))
	match combo_tag:
		"control":
			return role == "timekeeper" or role == "hexbinder" or role == "binder" or role == "mirror" or enemy_type == "clockwarden" or enemy_type == "crystal_warden"
		"lane":
			return role == "marksman" or role == "lancer" or role == "duelist" or role == "charger" or enemy_type == "line_watcher" or enemy_type == "deadeye" or enemy_type == "gate_lancer" or enemy_type == "prism_lancer" or enemy_type == "rail_duelist"
		"zone":
			return role == "igniter" or role == "conductor" or role == "spore" or role == "trapper" or enemy_type == "storm_channeler" or enemy_type == "frostbinder" or enemy_type == "plague_bloom" or enemy_type == "rift_harvester"
		"burst":
			return role == "dodger" or role == "leaper" or role == "stalker" or role == "duelist" or enemy_type == "gale_harrier" or enemy_type == "mist_dancer" or enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or enemy_type == "combo_wraith"
		"shield":
			return role == "sentinel" or role == "warder" or role == "armored" or role == "heavy" or role == "breaker" or enemy_type == "ash_bulwark" or enemy_type == "shield_captain" or enemy_type == "cinder_bastion"
		"support":
			return role == "mender" or role == "support" or role == "herald" or role == "runesmith" or enemy_type == "glass_mender" or enemy_type == "standard_bearer" or enemy_type == "war_drummer"
		"ritual":
			return role == "summoner" or role == "siphoner" or role == "hexbinder" or role == "oracle" or role == "runesmith" or enemy_type == "oath_archon" or enemy_type == "prism_jailer"
	return false


static func _is_combo_pressure_support(enemy: Dictionary, combo_tag: String) -> bool:
	var role := str(enemy.get("role", ""))
	match combo_tag:
		"control", "ritual":
			return role == "caster" or role == "support" or role == "mender"
		"lane", "burst":
			return role == "dodger" or role == "leaper" or role == "stalker" or role == "charger"
		"zone":
			return role == "bombardier" or role == "igniter" or role == "conductor" or role == "trapper"
		"shield":
			return role == "sentinel" or role == "warder" or role == "charger"
		"support":
			return role == "herald" or role == "warder" or role == "runesmith"
	return false


static func _combo_pressure_drop_reason(enemy: Dictionary, combo_tag: String, anchor: bool, support: bool) -> String:
	if bool(enemy.get("elite", false)) and anchor:
		return "elite_anchor"
	if bool(enemy.get("elite", false)):
		return "elite"
	if anchor:
		return combo_tag + "_anchor"
	if support:
		return combo_tag + "_support"
	return combo_tag + "_pressure"


static func _combo_pressure_drop_label(combo_tag: String, anchor: bool, support: bool) -> String:
	var prefix := "Anchor" if anchor else ("Support" if support else "Pressure")
	match combo_tag:
		"control":
			return prefix + " control answer"
		"lane":
			return prefix + " lane answer"
		"zone":
			return prefix + " zone answer"
		"burst":
			return prefix + " burst answer"
		"shield":
			return prefix + " shield answer"
		"support":
			return prefix + " support answer"
		"ritual":
			return prefix + " rite answer"
	return prefix + " answer"


static func special_type_drop(enemy_type: String, level_index: int, roll: float) -> String:
	match enemy_type:
		"ash_bulwark":
			if roll < 0.18 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.34 and level_index >= 3:
				return "rain_charm"
			if roll < 0.48 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.60 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.72:
				return "ward"
			return "coin" if roll < 0.86 else "ember"
		"deadeye":
			if roll < 0.32 and level_index >= 2:
				return "sight_lens"
			if roll < 0.46 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.58:
				return "lance_charm"
			if roll < 0.70:
				return "echo_mark"
			return "coin" if roll < 0.84 else "ember"
		"line_watcher":
			if roll < 0.20 and level_index >= 3:
				return "line_sigil"
			if roll < 0.38 and level_index >= 2:
				return "sight_lens"
			if roll < 0.52 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.66 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.76:
				return "echo_mark"
			return "coin" if roll < 0.86 else "ember"
		"shadow_fencer":
			if roll < 0.24 and level_index >= 3:
				return "shadow_sash"
			if roll < 0.40 and level_index >= 2:
				return "wind_pin"
			if roll < 0.54 and level_index >= 1:
				return "mirage_fan"
			if roll < 0.66 and level_index >= 2:
				return "flare"
			if roll < 0.76 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.84 and level_index >= 1:
				return "vault_emblem"
			return "coin" if roll < 0.90 else "ember"
		"vault_skulker":
			if roll < 0.24 and level_index >= 2:
				return "vault_emblem"
			if roll < 0.40 and level_index >= 2:
				return "wind_pin"
			if roll < 0.54 and level_index >= 3:
				return "shadow_sash"
			if roll < 0.66 and level_index >= 2:
				return "flare"
			if roll < 0.76 and level_index >= 1:
				return "mirage_fan"
			if roll < 0.84 and level_index >= 1:
				return "smoke_bomb"
			return "coin" if roll < 0.90 else "ember"
		"mist_dancer":
			if roll < 0.24 and level_index >= 3:
				return "shadow_sash"
			if roll < 0.38 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.50 and level_index >= 2:
				return "flare"
			if roll < 0.64 and level_index >= 2:
				return "mirage_fan"
			if roll < 0.76 and level_index >= 2:
				return "wind_pin"
			if roll < 0.84 and level_index >= 1:
				return "tempo_sigil"
			return "coin" if roll < 0.90 else "ember"
		"oath_archon":
			if roll < 0.20 and level_index >= 3:
				return "rite_blade"
			if roll < 0.36 and level_index >= 3:
				return "oath_lens"
			if roll < 0.50 and level_index >= 2:
				return "aegis_shard"
			if roll < 0.64 and level_index >= 2:
				return "arc_prism"
			if roll < 0.76 and level_index >= 2:
				return "parry_bell"
			return "coin" if roll < 0.86 else "ember"
		"storm_channeler":
			if roll < 0.22 and level_index >= 3:
				return "storm_glass"
			if roll < 0.40 and level_index >= 3:
				return "grounding_rod"
			if roll < 0.54 and level_index >= 2:
				return "arc_prism"
			if roll < 0.66 and level_index >= 2:
				return "prism_needle"
			if roll < 0.76 and level_index >= 1:
				return "aegis_shard"
			if roll < 0.84 and level_index >= 1:
				return "focus"
			return "coin" if roll < 0.92 else "ember"
		"glass_mender":
			if roll < 0.22 and level_index >= 3:
				return "glass_prism"
			if roll < 0.34 and level_index >= 3:
				return "mender_bell"
			if roll < 0.52 and level_index >= 3:
				return "prism_needle"
			if roll < 0.64 and level_index >= 2:
				return "silence_chime"
			if roll < 0.74 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.84 and level_index >= 1:
				return "arc_prism"
			return "potion" if roll < 0.90 else "coin"
		"prism_jailer":
			if roll < 0.22 and level_index >= 3:
				return "lockbreaker_key"
			if roll < 0.36 and level_index >= 3:
				return "glass_prism"
			if roll < 0.52 and level_index >= 3:
				return "prism_needle"
			if roll < 0.64 and level_index >= 2:
				return "anchor_charm"
			if roll < 0.74 and level_index >= 2:
				return "arc_prism"
			if roll < 0.84 and level_index >= 1:
				return "hex_ward"
			return "coin" if roll < 0.90 else "ember"
		"rift_harvester":
			if roll < 0.18 and level_index >= 3:
				return "rift_clamp"
			if roll < 0.32 and level_index >= 2:
				return "aegis_shard"
			if roll < 0.46 and level_index >= 2:
				return "stone_salve"
			if roll < 0.58 and level_index >= 1:
				return "route_chalk"
			if roll < 0.68 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.78 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.86 and level_index >= 3:
				return "bastion_chisel"
			return "coin" if roll < 0.92 else "ember"
		"gale_harrier":
			if roll < 0.24 and level_index >= 2:
				return "wind_pin"
			if roll < 0.38 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.50 and level_index >= 1:
				return "mirage_fan"
			if roll < 0.62 and level_index >= 1:
				return "smoke_bomb"
			if roll < 0.72 and level_index >= 1:
				return "boots"
			if roll < 0.82 and level_index >= 2:
				return "parry_bell"
			return "coin" if roll < 0.90 else "ember"
		"pike_captain":
			if roll < 0.18 and level_index >= 3:
				return "line_sigil"
			if roll < 0.34 and level_index >= 1:
				return "lance_charm"
			if roll < 0.48 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.60 and level_index >= 2:
				return "parry_bell"
			if roll < 0.70 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.80 and level_index >= 1:
				return "tempo_sigil"
			return "coin" if roll < 0.88 else "ember"
		"gate_lancer":
			if roll < 0.22 and level_index >= 3:
				return "line_sigil"
			if roll < 0.40 and level_index >= 1:
				return "lance_charm"
			if roll < 0.54 and level_index >= 2:
				return "vault_emblem"
			if roll < 0.66 and level_index >= 2:
				return "parry_bell"
			if roll < 0.78 and level_index >= 1:
				return "keen_whetstone"
			return "coin" if roll < 0.88 else "ember"
		"prism_lancer":
			if roll < 0.22 and level_index >= 3:
				return "line_sigil"
			if roll < 0.38 and level_index >= 2:
				return "prism_needle"
			if roll < 0.54 and level_index >= 1:
				return "lance_charm"
			if roll < 0.66 and level_index >= 2:
				return "arc_prism"
			if roll < 0.78 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.86 and level_index >= 2:
				return "route_chalk"
			return "coin" if roll < 0.92 else "ember"
		"rail_duelist":
			if roll < 0.18 and level_index >= 3:
				return "rail_spike"
			if roll < 0.32 and level_index >= 3:
				return "line_sigil"
			if roll < 0.46 and level_index >= 1:
				return "lance_charm"
			if roll < 0.58 and level_index >= 1:
				return "parry_bell"
			if roll < 0.68 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.78 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.86 and level_index >= 2:
				return "tempo_sigil"
			return "coin" if roll < 0.92 else "ember"
		"clockwarden":
			if roll < 0.18 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.34 and level_index >= 3:
				return "clock_key"
			if roll < 0.50 and level_index >= 2:
				return "hourglass"
			if roll < 0.62 and level_index >= 3:
				return "seal_charm"
			if roll < 0.72 and level_index >= 2:
				return "sweep_seal"
			if roll < 0.80 and level_index >= 1:
				return "arc_prism"
			return "coin" if roll < 0.86 else "ember"
		"crystal_warden":
			if roll < 0.28 and level_index >= 3:
				return "prism_needle"
			if roll < 0.44 and level_index >= 2:
				return "arc_prism"
			if roll < 0.58 and level_index >= 2:
				return "hourglass"
			if roll < 0.70 and level_index >= 2:
				return "silence_chime"
			if roll < 0.80 and level_index >= 1:
				return "tempo_sigil"
			return "coin" if roll < 0.88 else "ember"
		"blade_dancer":
			if roll < 0.18 and level_index >= 1:
				return "mirage_fan"
			if roll < 0.32 and level_index >= 2:
				return "sweep_seal"
			if roll < 0.46 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.58 and level_index >= 1:
				return "blade_oil"
			if roll < 0.70 and level_index >= 1:
				return "parry_bell"
			if roll < 0.80 and level_index >= 2:
				return "vault_emblem"
			return "coin" if roll < 0.86 else "ember"
		"echo_duelist":
			if roll < 0.24 and level_index >= 1:
				return "echo_mark"
			if roll < 0.40 and level_index >= 1:
				return "combo_orb"
			if roll < 0.54 and level_index >= 1:
				return "mirage_fan"
			if roll < 0.66 and level_index >= 2:
				return "parry_bell"
			if roll < 0.78 and level_index >= 2:
				return "sweep_seal"
			if roll < 0.86 and level_index >= 1:
				return "tempo_sigil"
			return "coin" if roll < 0.92 else "ember"
		"combo_wraith":
			if roll < 0.28 and level_index >= 1:
				return "combo_orb"
			if roll < 0.42 and level_index >= 2:
				return "keen_whetstone"
			if roll < 0.56 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.68 and level_index >= 2:
				return "parry_bell"
			if roll < 0.78 and level_index >= 2:
				return "sweep_seal"
			return "coin" if roll < 0.88 else "ember"
		"standard_bearer":
			if roll < 0.18 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.34 and level_index >= 3:
				return "war_standard"
			if roll < 0.46 and level_index >= 2:
				return "silence_chime"
			if roll < 0.58 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.68 and level_index >= 1:
				return "battle_charm"
			if roll < 0.76 and level_index >= 2:
				return "parry_bell"
			return "coin" if roll < 0.82 else "potion"
		"shield_captain":
			if roll < 0.16 and level_index >= 2:
				return "guard_lantern"
			if roll < 0.30 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.44 and level_index >= 2:
				return "iron_thorn"
			if roll < 0.56 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.68 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.80 and level_index >= 1:
				return "parry_bell"
			return "coin" if roll < 0.86 else "ember"
		"ember_archon":
			if roll < 0.24 and level_index >= 3:
				return "rain_charm"
			if roll < 0.42 and level_index >= 3:
				return "frost_vial"
			if roll < 0.56 and level_index >= 2:
				return "flare"
			if roll < 0.68 and level_index >= 2:
				return "arc_prism"
			if roll < 0.78 and level_index >= 1:
				return "blade_oil"
			return "ember" if roll < 0.90 else "coin"
		"war_drummer":
			if roll < 0.22 and level_index >= 3:
				return "war_standard"
			if roll < 0.38 and level_index >= 2:
				return "tempo_sigil"
			if roll < 0.52 and level_index >= 2:
				return "silence_chime"
			if roll < 0.64 and level_index >= 2:
				return "mirage_fan"
			if roll < 0.74 and level_index >= 1:
				return "battle_charm"
			return "coin" if roll < 0.86 else "ember"
		"frostbinder":
			if roll < 0.30 and level_index >= 2:
				return "thaw_charm"
			if roll < 0.48 and level_index >= 1:
				return "frost_vial"
			if roll < 0.62:
				return "lantern"
			if roll < 0.74 and level_index >= 1:
				return "route_chalk"
			return "coin" if roll < 0.84 else "ember"
		"thorn_sentinel":
			if roll < 0.12 and level_index >= 2:
				return "guard_lantern"
			if roll < 0.24 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.34 and level_index >= 3:
				return "iron_thorn"
			if roll < 0.50 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.62 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.74 and level_index >= 1:
				return "parry_bell"
			if roll < 0.82 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.88 else "potion"
		"gate_mason":
			if roll < 0.30 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.48 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.62 and level_index >= 2:
				return "seal_charm"
			if roll < 0.74:
				return "ward"
			if roll < 0.84 and level_index >= 1:
				return "arc_prism"
			return "coin" if roll < 0.90 else "potion"
		"cinder_bastion":
			if roll < 0.18 and level_index >= 3:
				return "rain_charm"
			if roll < 0.34 and level_index >= 2:
				return "frost_vial"
			if roll < 0.46 and level_index >= 2:
				return "bastion_chisel"
			if roll < 0.58 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.70 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.80:
				return "ward"
			return "ember" if roll < 0.90 else "coin"
	return ""


static func _has_counter_read_feedback(enemy_type: String) -> bool:
	match enemy_type:
		"deadeye", "line_watcher", "pike_captain", "gate_lancer", "prism_lancer", "rail_duelist":
			return true
		"gale_harrier", "shadow_fencer", "vault_skulker", "mist_dancer":
			return true
		"blade_dancer", "echo_duelist", "combo_wraith":
			return true
	return false


static func _counter_read_feedback_key(enemy_type: String) -> String:
	match enemy_type:
		"deadeye", "line_watcher":
			return "sight"
		"pike_captain", "gate_lancer", "prism_lancer":
			return "line"
		"rail_duelist":
			return "rail"
		"gale_harrier":
			return "wind"
		"shadow_fencer", "vault_skulker", "mist_dancer":
			return "shadow"
		"blade_dancer":
			return "blade"
		"echo_duelist", "combo_wraith":
			return "echo"
	return "counter"


static func _counter_read_drop_label(enemy_type: String) -> String:
	match enemy_type:
		"deadeye":
			return "Deadeye answer"
		"line_watcher":
			return "Sightline answer"
		"pike_captain":
			return "Pike answer"
		"gate_lancer":
			return "Gate line answer"
		"prism_lancer":
			return "Prism line answer"
		"rail_duelist":
			return "Rail answer"
		"gale_harrier":
			return "Gale answer"
		"shadow_fencer":
			return "Shadow answer"
		"vault_skulker":
			return "Vault answer"
		"mist_dancer":
			return "Mist answer"
		"blade_dancer":
			return "Blade answer"
		"echo_duelist":
			return "Echo answer"
		"combo_wraith":
			return "Combo answer"
	return "Counter answer"


static func _counter_read_drop_reason(enemy_type: String, item_type: String) -> String:
	return _counter_read_feedback_key(enemy_type) + "_" + item_type


static func _counter_read_feedback_intensity(enemy_type: String, item_type: String) -> int:
	var intensity := 1
	match enemy_type:
		"rail_duelist", "combo_wraith", "mist_dancer", "deadeye":
			intensity = 2
	if item_type == "rail_spike" or item_type == "line_sigil" or item_type == "shadow_sash" or item_type == "combo_orb" or item_type == "sweep_seal":
		intensity += 1
	return mini(intensity, 3)


static func role_drop(role: String, enemy_type: String, level_index: int, roll: float) -> String:
	match role:
		"caster":
			return "ember" if roll < 0.58 else "coin"
		"bombardier":
			if roll < 0.18 and level_index >= 3:
				return "frost_vial"
			if roll < 0.34 and level_index >= 2:
				return "seal_charm"
			return "ember" if roll < 0.78 else "coin"
		"igniter":
			if roll < 0.18 and level_index >= 3:
				return "rain_charm"
			if roll < 0.34 and level_index >= 3:
				return "frost_vial"
			if roll < 0.46:
				return "ward"
			if roll < 0.60 and level_index >= 1:
				return "blade_oil"
			return "ember" if roll < 0.82 else "coin"
		"conductor":
			if roll < 0.16 and level_index >= 3:
				return "storm_glass"
			if roll < 0.32:
				return "grounding_rod"
			if roll < 0.46 and level_index >= 1:
				return "arc_prism"
			if roll < 0.56:
				return "ward"
			return "ember" if roll < 0.76 else "coin"
		"marksman":
			if roll < 0.18 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.30 and level_index >= 2:
				return "sight_lens"
			if roll < 0.42 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.54:
				return "echo_mark"
			return "coin" if roll < 0.76 else "ember"
		"timekeeper":
			if roll < 0.18 and level_index >= 3:
				return "prism_needle"
			if roll < 0.34 and level_index >= 2:
				return "hourglass"
			if roll < 0.50 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.62:
				return "arc_prism"
			return "coin" if roll < 0.78 else "ember"
		"stalker":
			if roll < 0.18 and level_index >= 3:
				return "shadow_sash"
			if roll < 0.34 and level_index >= 2:
				return "flare"
			if roll < 0.48 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.60 and level_index >= 2:
				return "wind_pin"
			if roll < 0.70:
				return "mirror_shard"
			return "coin" if roll < 0.80 else "ember"
		"summoner":
			if roll < 0.28 and level_index >= 2:
				return "grave_salt"
			if roll < 0.42 and level_index >= 2:
				return "silence_chime"
			if roll < 0.54:
				return "echo_mark"
			return "coin" if roll < 0.74 else "ember"
		"siphoner":
			if roll < 0.16 and level_index >= 3:
				return "rite_blade"
			if roll < 0.32 and level_index >= 2:
				return "aegis_shard"
			if roll < 0.46 and level_index >= 1:
				return "arc_prism"
			if roll < 0.58:
				return "ward"
			return "coin" if roll < 0.74 else "ember"
		"hexbinder":
			if roll < 0.16 and level_index >= 3:
				return "rite_blade"
			if roll < 0.30 and level_index >= 3:
				return "hex_ward"
			if roll < 0.48 and level_index >= 2:
				return "silence_chime"
			if roll < 0.60 and level_index >= 2:
				return "hourglass"
			if roll < 0.72 and level_index >= 1:
				return "tempo_sigil"
			return "coin" if roll < 0.78 else "ember"
		"oracle":
			if roll < 0.16 and level_index >= 3:
				return "rite_blade"
			if roll < 0.32 and level_index >= 3:
				return "oath_lens"
			if roll < 0.48 and level_index >= 2:
				return "hourglass"
			if roll < 0.62 and level_index >= 2:
				return "parry_bell"
			if roll < 0.74 and level_index >= 1:
				return "arc_prism"
			return "coin" if roll < 0.80 else "ember"
		"mirror":
			if roll < 0.26:
				return "mirror_shard"
			if roll < 0.42:
				return "echo_mark"
			if roll < 0.54 and level_index >= 2:
				return "smoke_bomb"
			return "coin" if roll < 0.74 else "ember"
		"splitter":
			return "potion" if roll < 0.48 else "coin"
		"duelist":
			if roll < 0.12 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.24 and level_index >= 1:
				return "arc_prism"
			if roll < 0.34 and level_index >= 2:
				return "parry_bell"
			if roll < 0.44:
				return "battle_charm"
			if roll < 0.56 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.70 else "ember"
		"lancer":
			if roll < 0.12 and level_index >= 3:
				return "line_sigil"
			if roll < 0.24 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.34 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.48 and level_index >= 1:
				return "lance_charm"
			if roll < 0.60 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.70 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.76 else "ember"
		"breaker":
			if roll < 0.10 and level_index >= 1:
				return "route_chalk"
			if roll < 0.20 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.30 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.42 and level_index >= 2:
				return "parry_bell"
			if roll < 0.54 and level_index >= 1:
				return "blade_oil"
			if roll < 0.64:
				return "ward"
			if roll < 0.72 and level_index >= 2:
				return "anchor_charm"
			return "coin" if roll < 0.72 else "potion"
		"spore":
			if enemy_type == "plague_bloom" and roll < 0.34 and level_index >= 2:
				return "purity_salt"
			if roll < 0.28:
				return "antidote_herb"
			if roll < 0.42 and level_index >= 2:
				return "frost_vial"
			if roll < 0.54:
				return "ward"
			return "coin" if roll < 0.72 else "ember"
		"sapper":
			if roll < 0.22 and level_index >= 2:
				return "stone_salve"
			if roll < 0.38 and level_index >= 1:
				return "route_chalk"
			if roll < 0.52 and level_index >= 2:
				return "frost_vial"
			if roll < 0.64 and level_index >= 1:
				return "parry_bell"
			if roll < 0.74:
				return "ward"
			return "coin" if roll < 0.84 else "ember"
		"trapper":
			if roll < 0.14 and level_index >= 1:
				return "route_chalk"
			if roll < 0.34:
				return "lantern"
			if roll < 0.46 and level_index >= 2:
				return "frost_vial"
			if roll < 0.58 and level_index >= 2:
				return "smoke_bomb"
			return "coin" if roll < 0.70 else "ember"
		"binder":
			if roll < 0.10 and level_index >= 1:
				return "route_chalk"
			if roll < 0.24 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.38 and level_index >= 2:
				return "anchor_charm"
			if roll < 0.50 and level_index >= 2:
				return "smoke_bomb"
			if roll < 0.62:
				return "lantern"
			if roll < 0.70 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.78 else "ember"
		"sentinel":
			if roll < 0.14 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.28 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.44 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.56 and level_index >= 1:
				return "parry_bell"
			if roll < 0.68 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.80 else "potion"
		"charger", "armored", "heavy":
			if roll < 0.16 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.26 and level_index >= 1:
				return "arc_prism"
			if roll < 0.38 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.70 else "potion"
		"sweeper":
			if roll < 0.12 and level_index >= 1:
				return "route_chalk"
			if roll < 0.24 and level_index >= 1:
				return "keen_whetstone"
			if roll < 0.36 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.48 and level_index >= 1:
				return "arc_prism"
			if roll < 0.58 and level_index >= 1:
				return "blade_oil"
			return "coin" if roll < 0.64 else "potion"
		"mender", "support":
			if role == "mender" and roll < 0.20:
				return "mender_bell"
			if roll < 0.18:
				return "echo_mark"
			if roll < 0.28 and level_index >= 2:
				return "seal_charm"
			return "potion" if roll < 0.68 else "coin"
		"warder":
			if roll < 0.16 and level_index >= 3:
				return "bastion_chisel"
			if roll < 0.34 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.48:
				return "ward"
			if roll < 0.60 and level_index >= 1:
				return "arc_prism"
			return "coin" if roll < 0.76 else "potion"
		"runesmith":
			if roll < 0.22 and level_index >= 2:
				return "sunder_glyph"
			if roll < 0.38 and level_index >= 2:
				return "seal_charm"
			if roll < 0.52 and level_index >= 2:
				return "shatter_orb"
			if roll < 0.64:
				return "ward"
			return "coin" if roll < 0.74 else "ember"
		"herald":
			if roll < 0.20 and level_index >= 2:
				return "silence_chime"
			if roll < 0.28 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.42:
				return "battle_charm"
			if roll < 0.56 and level_index >= 1:
				return "blade_oil"
			if roll < 0.68 and level_index >= 2:
				return "echo_mark"
			return "coin" if roll < 0.78 else "potion"
		"dodger":
			if roll < 0.18:
				return "echo_mark"
			if roll < 0.30 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.40 and level_index >= 1:
				return "arc_prism"
			return "coin" if roll < 0.68 else "ember"
		"leaper":
			if roll < 0.16 and level_index >= 1:
				return "vault_emblem"
			if roll < 0.28 and level_index >= 2:
				return "wind_pin"
			if roll < 0.40 and level_index >= 1:
				return "blade_oil"
			if roll < 0.52 and level_index >= 1:
				return "tempo_sigil"
			if roll < 0.64:
				return "boots"
			return "coin" if roll < 0.70 else "ember"
	return ""
