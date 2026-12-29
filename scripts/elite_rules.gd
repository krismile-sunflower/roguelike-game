extends RefCounted

const TRAIT_BULWARK := "bulwark"
const TRAIT_SWIFT := "swift"
const TRAIT_VOLATILE := "volatile"
const TRAIT_RUNEBOUND := "runebound"
const TRAIT_COMMANDER := "commander"
const TRAIT_STORMCHARGED := "stormcharged"
const TRAIT_FROSTBOUND := "frostbound"
const TRAIT_MIRAGE := "mirage"
const TRAIT_BLIGHTBOUND := "blightbound"
const SCOUT_COUNTER_ITEM_TYPES: Array[String] = ["shatter_orb", "sunder_glyph", "bastion_chisel", "guard_lantern", "vault_emblem", "wind_pin", "anchor_charm", "rain_charm", "frost_vial", "parry_bell", "seal_charm", "arc_prism", "silence_chime", "war_standard", "tempo_sigil", "storm_glass", "grounding_rod", "thaw_charm", "mirage_fan", "smoke_bomb", "purity_salt", "antidote_herb"]
const TRAIT_SUMMARY_ORDER: Array[String] = [TRAIT_BULWARK, TRAIT_SWIFT, TRAIT_VOLATILE, TRAIT_RUNEBOUND, TRAIT_COMMANDER, TRAIT_STORMCHARGED, TRAIT_FROSTBOUND, TRAIT_MIRAGE, TRAIT_BLIGHTBOUND]


static func pick_trait(role: String, level_index: int, role_roll: float, fallback_roll: float) -> String:
	match role:
		"herald":
			if level_index >= 2 and role_roll < 0.70:
				return TRAIT_COMMANDER
			return TRAIT_SWIFT if role_roll < 0.86 else TRAIT_VOLATILE
		"mender", "support":
			if level_index >= 2 and role_roll < 0.42:
				return TRAIT_COMMANDER
			return TRAIT_BULWARK if role_roll < 0.72 else TRAIT_SWIFT
		"runesmith":
			if level_index >= 2 and role_roll < 0.58:
				return TRAIT_RUNEBOUND
			return TRAIT_BULWARK if role_roll < 0.78 else TRAIT_VOLATILE
		"summoner", "siphoner":
			if level_index >= 3 and role_roll < 0.36:
				return TRAIT_BLIGHTBOUND
			if level_index >= 3 and role_roll < 0.60:
				return TRAIT_RUNEBOUND
			return TRAIT_BULWARK if role_roll < 0.76 else TRAIT_VOLATILE
		"warder", "hexbinder":
			if level_index >= 3 and role_roll < 0.34:
				return TRAIT_RUNEBOUND
			return TRAIT_BULWARK if role_roll < 0.66 else TRAIT_VOLATILE
		"timekeeper", "mirror":
			if level_index >= 3 and role_roll < 0.26:
				return TRAIT_RUNEBOUND
			return TRAIT_VOLATILE if role_roll < 0.58 else TRAIT_SWIFT
		"armored", "heavy", "breaker", "sapper":
			return TRAIT_BULWARK if role_roll < 0.62 else TRAIT_VOLATILE
		"fast", "dodger", "leaper", "duelist":
			if level_index >= 2 and role_roll < 0.30:
				return TRAIT_MIRAGE
			return TRAIT_SWIFT if role_roll < 0.66 else TRAIT_VOLATILE
		"stalker":
			if level_index >= 2 and role_roll < 0.58:
				return TRAIT_MIRAGE
			return TRAIT_SWIFT if role_roll < 0.78 else TRAIT_VOLATILE
		"conductor":
			if level_index >= 2 and role_roll < 0.62:
				return TRAIT_STORMCHARGED
			return TRAIT_VOLATILE if role_roll < 0.82 else TRAIT_SWIFT
		"trapper", "binder":
			if level_index >= 2 and role_roll < 0.56:
				return TRAIT_FROSTBOUND
			return TRAIT_SWIFT if role_roll < 0.78 else TRAIT_VOLATILE
		"spore":
			if level_index >= 2 and role_roll < 0.62:
				return TRAIT_BLIGHTBOUND
			return TRAIT_VOLATILE if role_roll < 0.82 else TRAIT_SWIFT
		"caster", "bombardier", "igniter":
			return TRAIT_VOLATILE if role_roll < 0.58 else TRAIT_SWIFT

	if fallback_roll < 0.34:
		return TRAIT_BULWARK
	if fallback_roll < 0.67:
		return TRAIT_SWIFT
	return TRAIT_VOLATILE


static func pick_room_combo_trait(role: String, level_index: int, combo_profile: Dictionary, room_roll: float, fallback_trait: String) -> String:
	if level_index < 2:
		return fallback_trait
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return fallback_trait
	var severity := int(combo_profile.get("severity", 0))
	if severity < 3:
		return fallback_trait
	var threshold := clampf(0.28 + float(severity - 3) * 0.12, 0.28, 0.68)
	if room_roll > threshold:
		return fallback_trait
	var tag := str(combo_profile.get("dominant_tag", ""))
	match tag:
		"control":
			if role == "timekeeper" or role == "hexbinder" or role == "binder" or role == "mirror":
				return TRAIT_RUNEBOUND
			return TRAIT_FROSTBOUND
		"lane":
			if role == "duelist" or role == "lancer" or role == "marksman":
				return TRAIT_SWIFT
			return TRAIT_STORMCHARGED
		"zone":
			if role == "spore" or role == "trapper":
				return TRAIT_BLIGHTBOUND
			return TRAIT_VOLATILE
		"burst":
			if role == "stalker" or role == "leaper" or role == "duelist":
				return TRAIT_MIRAGE
			return TRAIT_SWIFT
		"shield":
			return TRAIT_BULWARK
		"support":
			return TRAIT_COMMANDER
		"ritual":
			if role == "spore" or role == "siphoner" or role == "summoner":
				return TRAIT_BLIGHTBOUND
			return TRAIT_RUNEBOUND
	return fallback_trait


static func trait_title(elite_trait_name: String) -> String:
	match elite_trait_name:
		TRAIT_BULWARK:
			return "Bulwark"
		TRAIT_SWIFT:
			return "Swift"
		TRAIT_VOLATILE:
			return "Volatile"
		TRAIT_RUNEBOUND:
			return "Runebound"
		TRAIT_COMMANDER:
			return "Commander"
		TRAIT_STORMCHARGED:
			return "Stormcharged"
		TRAIT_FROSTBOUND:
			return "Frostbound"
		TRAIT_MIRAGE:
			return "Mirage"
		TRAIT_BLIGHTBOUND:
			return "Blightbound"
	return "Elite"


static func scout_counter_item_types() -> Array[String]:
	return SCOUT_COUNTER_ITEM_TYPES.duplicate()


static func trait_summary_item_types() -> Array[String]:
	return TRAIT_SUMMARY_ORDER.duplicate()


static func trait_summary_text(trait_counts: Dictionary) -> String:
	var parts: Array[String] = []
	for trait_name in TRAIT_SUMMARY_ORDER:
		var count := int(trait_counts.get(trait_name, 0))
		if count <= 0:
			continue
		parts.append(trait_name + " " + str(count))
	return " ".join(parts)


static func scout_banner_profile(threat_profile: Dictionary, item_counts: Dictionary) -> Dictionary:
	if int(threat_profile.get(TRAIT_COMMANDER, 0)) > 0:
		if int(item_counts.get("silence_chime", 0)) > 0 or int(item_counts.get("war_standard", 0)) > 0 or int(item_counts.get("tempo_sigil", 0)) > 0:
			return {
				"text": "Scout: Break command elite",
				"color": Color(1.0, 0.82, 0.42, 1.0),
			}
		return {
			"text": "Scout: Commander elite",
			"color": Color(1.0, 0.70, 0.28, 1.0),
		}
	if int(threat_profile.get(TRAIT_RUNEBOUND, 0)) > 0:
		if int(item_counts.get("sunder_glyph", 0)) > 0 or int(item_counts.get("seal_charm", 0)) > 0 or int(item_counts.get("arc_prism", 0)) > 0:
			return {
				"text": "Scout: Crack runebound elite",
				"color": Color(1.0, 0.76, 0.36, 1.0),
			}
		return {
			"text": "Scout: Runebound elite",
			"color": Color(1.0, 0.42, 0.20, 1.0),
		}
	if int(threat_profile.get(TRAIT_BULWARK, 0)) > 0:
		if int(item_counts.get("shatter_orb", 0)) > 0 or int(item_counts.get("sunder_glyph", 0)) > 0 or int(item_counts.get("bastion_chisel", 0)) > 0:
			return {
				"text": "Scout: Crack bulwark elite",
				"color": Color(1.0, 0.90, 0.46, 1.0),
			}
		return {
			"text": "Scout: Bulwark elite",
			"color": Color(1.0, 0.82, 0.30, 1.0),
		}
	if int(threat_profile.get(TRAIT_VOLATILE, 0)) > 0:
		if int(item_counts.get("rain_charm", 0)) > 0 or int(item_counts.get("frost_vial", 0)) > 0 or int(item_counts.get("parry_bell", 0)) > 0:
			return {
				"text": "Scout: Cool volatile elite",
				"color": Color(0.78, 1.0, 1.0, 1.0),
			}
		return {
			"text": "Scout: Volatile elite",
			"color": Color(1.0, 0.48, 0.20, 1.0),
		}
	if int(threat_profile.get(TRAIT_SWIFT, 0)) > 0:
		if int(item_counts.get("vault_emblem", 0)) > 0 or int(item_counts.get("wind_pin", 0)) > 0 or int(item_counts.get("anchor_charm", 0)) > 0:
			return {
				"text": "Scout: Pin swift elite",
				"color": Color(0.68, 1.0, 0.92, 1.0),
			}
		return {
			"text": "Scout: Swift elite",
			"color": Color(0.58, 1.0, 0.90, 1.0),
		}
	if int(threat_profile.get(TRAIT_STORMCHARGED, 0)) > 0:
		if int(item_counts.get("storm_glass", 0)) > 0 or int(item_counts.get("grounding_rod", 0)) > 0:
			return {
				"text": "Scout: Ground storm elite",
				"color": Color(0.72, 1.0, 1.0, 1.0),
			}
		return {
			"text": "Scout: Stormcharged elite",
			"color": Color(0.64, 1.0, 1.0, 1.0),
		}
	if int(threat_profile.get(TRAIT_FROSTBOUND, 0)) > 0:
		if int(item_counts.get("thaw_charm", 0)) > 0:
			return {
				"text": "Scout: Thaw frost elite",
				"color": Color(1.0, 0.90, 0.48, 1.0),
			}
		return {
			"text": "Scout: Frostbound elite",
			"color": Color(0.58, 0.96, 1.0, 1.0),
		}
	if int(threat_profile.get(TRAIT_MIRAGE, 0)) > 0:
		if int(item_counts.get("mirage_fan", 0)) > 0 or int(item_counts.get("smoke_bomb", 0)) > 0:
			return {
				"text": "Scout: Reveal mirage elite",
				"color": Color(0.92, 0.76, 1.0, 1.0),
			}
		return {
			"text": "Scout: Mirage elite",
			"color": Color(0.86, 0.70, 1.0, 1.0),
		}
	if int(threat_profile.get(TRAIT_BLIGHTBOUND, 0)) > 0:
		if int(item_counts.get("purity_salt", 0)) > 0 or int(item_counts.get("antidote_herb", 0)) > 0:
			return {
				"text": "Scout: Purge blight elite",
				"color": Color(0.78, 1.0, 0.42, 1.0),
			}
		return {
			"text": "Scout: Blightbound elite",
			"color": Color(0.68, 1.0, 0.34, 1.0),
		}
	return {}


static func stat_bonus(elite_trait_name: String) -> Dictionary:
	match elite_trait_name:
		TRAIT_BULWARK:
			return {
				"hp_bonus": 1,
				"armor_bonus": 1,
				"score_multiplier": 1.0,
				"move_multiplier": 1.0,
				"attack_multiplier": 1.0,
			}
		TRAIT_SWIFT:
			return {
				"hp_bonus": 0,
				"armor_bonus": 0,
				"score_multiplier": 1.0,
				"move_multiplier": 0.82,
				"attack_multiplier": 0.88,
			}
		TRAIT_VOLATILE:
			return {
				"hp_bonus": 0,
				"armor_bonus": 0,
				"score_multiplier": 1.10,
				"move_multiplier": 1.0,
				"attack_multiplier": 1.0,
			}
		TRAIT_RUNEBOUND:
			return {
				"hp_bonus": 1,
				"armor_bonus": 1,
				"score_multiplier": 1.12,
				"move_multiplier": 1.0,
				"attack_multiplier": 1.0,
			}
		TRAIT_COMMANDER:
			return {
				"hp_bonus": 1,
				"armor_bonus": 0,
				"score_multiplier": 1.14,
				"move_multiplier": 0.94,
				"attack_multiplier": 0.92,
				"rally_range_bonus": 1,
				"rally_haste_bonus": 0.10,
				"support_range_bonus": 1,
				"ward_range_bonus": 1,
			}
		TRAIT_STORMCHARGED:
			return {
				"hp_bonus": 1,
				"armor_bonus": 0,
				"score_multiplier": 1.16,
				"move_multiplier": 0.92,
				"attack_multiplier": 0.86,
				"conduit_range_bonus": 1,
			}
		TRAIT_FROSTBOUND:
			return {
				"hp_bonus": 1,
				"armor_bonus": 0,
				"score_multiplier": 1.14,
				"move_multiplier": 0.96,
				"attack_multiplier": 0.90,
				"snare_range_bonus": 1,
				"bind_range_bonus": 1,
			}
		TRAIT_MIRAGE:
			return {
				"hp_bonus": 0,
				"armor_bonus": 0,
				"score_multiplier": 1.15,
				"move_multiplier": 0.82,
				"attack_multiplier": 0.88,
			}
		TRAIT_BLIGHTBOUND:
			return {
				"hp_bonus": 1,
				"armor_bonus": 0,
				"score_multiplier": 1.16,
				"move_multiplier": 0.98,
				"attack_multiplier": 0.90,
				"spore_range_bonus": 1,
				"siphon_range_bonus": 1,
				"summon_range_bonus": 1,
				"miasma_bonus_spill_bonus": 1,
			}
	return {
		"hp_bonus": 0,
		"armor_bonus": 0,
		"score_multiplier": 1.0,
		"move_multiplier": 1.0,
		"attack_multiplier": 1.0,
	}


static func preferred_drop(elite_trait_name: String, level_index: int, roll: float) -> String:
	match elite_trait_name:
		TRAIT_BULWARK:
			if roll < 0.28:
				return "ward" if level_index < 2 else "shatter_orb"
		TRAIT_SWIFT:
			if roll < 0.28:
				return "vault_emblem" if level_index >= 1 else "boots"
		TRAIT_VOLATILE:
			if roll < 0.28:
				return "parry_bell" if level_index >= 2 else "tempo_sigil"
		TRAIT_RUNEBOUND:
			if roll < 0.32:
				return "sunder_glyph" if level_index >= 2 else "seal_charm"
		TRAIT_COMMANDER:
			if roll < 0.36:
				return "war_standard" if level_index >= 3 else "tempo_sigil"
		TRAIT_STORMCHARGED:
			if roll < 0.40:
				return "storm_glass" if level_index >= 3 else "grounding_rod"
		TRAIT_FROSTBOUND:
			if roll < 0.38:
				return "thaw_charm" if level_index >= 3 else "frost_vial"
		TRAIT_MIRAGE:
			if roll < 0.40:
				return "shadow_sash" if level_index >= 3 else "mirage_fan"
		TRAIT_BLIGHTBOUND:
			if roll < 0.42:
				return "purity_salt" if level_index >= 3 else "antidote_herb"
	return ""


static func fallback_drop(level_index: int, roll: float) -> String:
	if roll < 0.10:
		return "echo_mark"
	if roll < 0.15 and level_index >= 1:
		return "tempo_sigil"
	if roll < 0.18 and level_index >= 1:
		return "arc_prism"
	if roll < 0.21 and level_index >= 1:
		return "vault_emblem"
	if roll < 0.23 and level_index >= 2:
		return "anchor_charm"
	if roll < 0.25 and level_index >= 3:
		return "frost_vial"
	if roll < 0.28 and level_index >= 2:
		return "shatter_orb"
	if roll < 0.32 and level_index >= 2:
		return "seal_charm"
	return "coin" if roll < 0.74 else "ember"


static func death_label(elite_trait_name: String, effect_count: int) -> String:
	match elite_trait_name:
		TRAIT_BULWARK:
			return "Bulwark down"
		TRAIT_SWIFT:
			return "Swift down"
		TRAIT_VOLATILE:
			return "Volatile"
		TRAIT_RUNEBOUND:
			return "Runebound" if effect_count <= 0 else "Seal broken"
		TRAIT_COMMANDER:
			return "Command down" if effect_count <= 0 else "Chain broken"
		TRAIT_STORMCHARGED:
			return "Storm down" if effect_count <= 0 else "Charge grounded"
		TRAIT_FROSTBOUND:
			return "Frost down" if effect_count <= 0 else "Snare thawed"
		TRAIT_MIRAGE:
			return "Mirage down"
		TRAIT_BLIGHTBOUND:
			return "Blight down" if effect_count <= 0 else "Miasma purged"
	return trait_title(elite_trait_name)


static func trait_visual_profile(elite_trait_name: String) -> Dictionary:
	match elite_trait_name:
		TRAIT_BULWARK:
			return {
				"base_color": Color(1.0, 0.86, 0.32, 1.0),
				"accent_color": Color(1.0, 0.92, 0.42, 1.0),
				"base_position": Vector2(-13, 13),
				"base_size": Vector2(26, 4),
				"accent_position": Vector2(-14, 18),
				"accent_size": Vector2(28, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-15, 16), "size": Vector2(30, 4), "alpha": 0.42},
					{"position": Vector2(-17, 20), "size": Vector2(34, 3), "alpha": 0.32, "accent": true},
				],
			}
		TRAIT_SWIFT:
			return {
				"base_color": Color(0.58, 1.0, 0.90, 1.0),
				"accent_color": Color(0.70, 1.0, 0.92, 1.0),
				"base_position": Vector2(-13, 13),
				"base_size": Vector2(26, 4),
				"accent_position": Vector2(-14, 18),
				"accent_size": Vector2(28, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-15, 16), "size": Vector2(30, 4), "alpha": 0.42},
					{"position": Vector2(-18, 20), "size": Vector2(36, 3), "alpha": 0.32, "accent": true},
				],
			}
		TRAIT_VOLATILE:
			return {
				"base_color": Color(1.0, 0.48, 0.18, 1.0),
				"accent_color": Color(1.0, 0.72, 0.28, 1.0),
				"base_position": Vector2(-13, 13),
				"base_size": Vector2(26, 4),
				"accent_position": Vector2(-8, 17),
				"accent_size": Vector2(16, 5),
				"accent_rotation": 0.42,
				"aura_marks": [
					{"position": Vector2(-15, 16), "size": Vector2(30, 4), "alpha": 0.42},
					{"position": Vector2(-2, 16), "size": Vector2(4, 12), "alpha": 0.30, "accent": true},
				],
			}
		TRAIT_RUNEBOUND:
			return {
				"base_color": Color(1.0, 0.34, 0.18, 1.0),
				"accent_color": Color(1.0, 0.72, 0.30, 1.0),
				"base_position": Vector2(-13, 13),
				"base_size": Vector2(26, 4),
				"accent_position": Vector2(-2, 13),
				"accent_size": Vector2(4, 13),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-15, 16), "size": Vector2(30, 4), "alpha": 0.42},
					{"position": Vector2(-18, 20), "size": Vector2(36, 3), "alpha": 0.34},
					{"position": Vector2(-2, 13), "size": Vector2(4, 14), "alpha": 0.28, "accent": true},
				],
			}
		TRAIT_COMMANDER:
			return {
				"base_color": Color(1.0, 0.70, 0.28, 1.0),
				"accent_color": Color(0.62, 1.0, 0.86, 1.0),
				"base_position": Vector2(-14, 13),
				"base_size": Vector2(28, 4),
				"accent_position": Vector2(-12, 18),
				"accent_size": Vector2(24, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-16, 15), "size": Vector2(32, 4), "alpha": 0.40},
					{"position": Vector2(-13, 20), "size": Vector2(26, 3), "alpha": 0.30, "accent": true},
					{"position": Vector2(-2, 11), "size": Vector2(4, 10), "alpha": 0.22, "accent": true},
				],
				"body_marks": [
					{"position": Vector2(10, -21), "size": Vector2(4, 36), "color": Color(1.0, 0.70, 0.28, 0.40)},
					{"position": Vector2(2, -21), "size": Vector2(14, 4), "color": Color(0.62, 1.0, 0.86, 0.42)},
					{"position": Vector2(-15, 8), "size": Vector2(30, 3), "color": Color(1.0, 0.70, 0.28, 0.30), "rotation": -0.22},
					{"position": Vector2(-15, 8), "size": Vector2(30, 3), "color": Color(0.62, 1.0, 0.86, 0.24), "rotation": 0.22},
				],
				"status_badges": [
					Color(1.0, 0.70, 0.28, 0.96),
					Color(0.62, 1.0, 0.86, 0.92),
				],
			}
		TRAIT_STORMCHARGED:
			return {
				"base_color": Color(0.62, 1.0, 1.0, 1.0),
				"accent_color": Color(1.0, 0.90, 0.42, 1.0),
				"base_position": Vector2(-14, 13),
				"base_size": Vector2(28, 4),
				"accent_position": Vector2(-2, 11),
				"accent_size": Vector2(4, 16),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-16, 15), "size": Vector2(32, 4), "alpha": 0.42},
					{"position": Vector2(-18, 20), "size": Vector2(36, 3), "alpha": 0.30, "accent": true},
					{"position": Vector2(-2, 10), "size": Vector2(4, 18), "alpha": 0.28, "accent": true},
				],
				"body_marks": [
					{"position": Vector2(-13, -10), "size": Vector2(26, 3), "color": Color(0.62, 1.0, 1.0, 0.34), "rotation": -0.34},
					{"position": Vector2(-13, -2), "size": Vector2(26, 3), "color": Color(1.0, 0.90, 0.42, 0.28), "rotation": 0.34},
					{"position": Vector2(9, -21), "size": Vector2(4, 36), "color": Color(0.62, 1.0, 1.0, 0.30)},
				],
				"status_badges": [
					Color(0.62, 1.0, 1.0, 0.96),
					Color(1.0, 0.90, 0.42, 0.92),
				],
			}
		TRAIT_FROSTBOUND:
			return {
				"base_color": Color(0.58, 0.96, 1.0, 1.0),
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"base_position": Vector2(-14, 13),
				"base_size": Vector2(28, 4),
				"accent_position": Vector2(-12, 18),
				"accent_size": Vector2(24, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-16, 15), "size": Vector2(32, 4), "alpha": 0.40},
					{"position": Vector2(-18, 20), "size": Vector2(36, 3), "alpha": 0.28, "accent": true},
					{"position": Vector2(-2, 10), "size": Vector2(4, 18), "alpha": 0.20},
				],
				"body_marks": [
					{"position": Vector2(-14, -8), "size": Vector2(28, 3), "color": Color(0.58, 0.96, 1.0, 0.34), "rotation": -0.18},
					{"position": Vector2(-12, 4), "size": Vector2(24, 3), "color": Color(1.0, 0.92, 0.48, 0.24), "rotation": 0.18},
					{"position": Vector2(-3, -20), "size": Vector2(6, 34), "color": Color(0.58, 0.96, 1.0, 0.22)},
				],
				"status_badges": [
					Color(0.58, 0.96, 1.0, 0.96),
					Color(1.0, 0.92, 0.48, 0.88),
				],
			}
		TRAIT_MIRAGE:
			return {
				"base_color": Color(0.82, 0.68, 1.0, 1.0),
				"accent_color": Color(0.62, 1.0, 0.90, 1.0),
				"base_position": Vector2(-14, 13),
				"base_size": Vector2(28, 4),
				"accent_position": Vector2(-16, 18),
				"accent_size": Vector2(32, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-17, 15), "size": Vector2(34, 4), "alpha": 0.38},
					{"position": Vector2(-19, 20), "size": Vector2(38, 3), "alpha": 0.30, "accent": true},
					{"position": Vector2(-11, 9), "size": Vector2(22, 3), "alpha": 0.22, "accent": true, "rotation": -0.48},
					{"position": Vector2(-11, 24), "size": Vector2(22, 3), "alpha": 0.18, "rotation": 0.48},
				],
				"body_marks": [
					{"position": Vector2(-15, -11), "size": Vector2(30, 3), "color": Color(0.82, 0.68, 1.0, 0.30), "rotation": -0.42},
					{"position": Vector2(-15, 3), "size": Vector2(30, 3), "color": Color(0.62, 1.0, 0.90, 0.24), "rotation": 0.42},
					{"position": Vector2(8, -18), "size": Vector2(4, 30), "color": Color(0.82, 0.68, 1.0, 0.20), "rotation": 0.18},
				],
				"status_badges": [
					Color(0.82, 0.68, 1.0, 0.96),
					Color(0.62, 1.0, 0.90, 0.90),
				],
			}
		TRAIT_BLIGHTBOUND:
			return {
				"base_color": Color(0.72, 1.0, 0.36, 1.0),
				"accent_color": Color(1.0, 0.92, 0.44, 1.0),
				"base_position": Vector2(-14, 13),
				"base_size": Vector2(28, 4),
				"accent_position": Vector2(-10, 18),
				"accent_size": Vector2(20, 3),
				"accent_rotation": 0.0,
				"aura_marks": [
					{"position": Vector2(-16, 15), "size": Vector2(32, 4), "alpha": 0.40},
					{"position": Vector2(-18, 20), "size": Vector2(36, 3), "alpha": 0.28, "accent": true},
					{"position": Vector2(-4, 9), "size": Vector2(8, 20), "alpha": 0.20, "accent": true},
				],
				"body_marks": [
					{"position": Vector2(-14, -7), "size": Vector2(28, 3), "color": Color(0.72, 1.0, 0.36, 0.34), "rotation": -0.22},
					{"position": Vector2(-12, 5), "size": Vector2(24, 3), "color": Color(1.0, 0.92, 0.44, 0.24), "rotation": 0.22},
					{"position": Vector2(-3, -18), "size": Vector2(6, 32), "color": Color(0.72, 1.0, 0.36, 0.22)},
				],
				"status_badges": [
					Color(0.72, 1.0, 0.36, 0.96),
					Color(1.0, 0.92, 0.44, 0.88),
				],
			}
	return {
		"base_color": Color(1.0, 0.82, 0.28, 1.0),
		"accent_color": Color(1.0, 0.92, 0.42, 1.0),
		"base_position": Vector2(-13, 13),
		"base_size": Vector2(26, 4),
		"accent_position": Vector2(-5, 18),
		"accent_size": Vector2(10, 3),
		"accent_rotation": 0.0,
		"aura_marks": [
			{"position": Vector2(-15, 16), "size": Vector2(30, 4), "alpha": 0.42},
		],
	}


static func phase_pressure_profile(elite_trait_name: String, hp_ratio: float, wound_stage: int, room_combo_profile: Dictionary = {}) -> Dictionary:
	var clamped_hp := clampf(hp_ratio, 0.0, 1.0)
	if elite_trait_name == "" or clamped_hp <= 0.0 or clamped_hp > 0.66:
		return {}
	var visual := trait_visual_profile(elite_trait_name)
	var color: Color = visual.get("base_color", Color(1.0, 0.70, 0.28, 1.0))
	var accent: Color = visual.get("accent_color", Color(1.0, 0.92, 0.42, 1.0))
	var stage := maxi(wound_stage, 1)
	if clamped_hp <= 0.32:
		stage = maxi(stage, 2)
	if clamped_hp <= 0.16:
		stage = maxi(stage, 3)
	var label := trait_title(elite_trait_name) + " break"
	var motif := "break"
	match elite_trait_name:
		TRAIT_BULWARK:
			label = "Guard break"
			motif = "brace"
		TRAIT_SWIFT:
			label = "Pinned"
			motif = "speed"
		TRAIT_VOLATILE:
			label = "Unstable"
			motif = "burst"
		TRAIT_RUNEBOUND:
			label = "Seal crack"
			motif = "rune"
		TRAIT_COMMANDER:
			label = "Order break"
			motif = "command"
		TRAIT_STORMCHARGED:
			label = "Grounded"
			motif = "storm"
		TRAIT_FROSTBOUND:
			label = "Thawing"
			motif = "frost"
		TRAIT_MIRAGE:
			label = "Revealed"
			motif = "mirage"
		TRAIT_BLIGHTBOUND:
			label = "Purged"
			motif = "blight"
	var combo_severity := int(room_combo_profile.get("severity", 0))
	if combo_severity >= 3:
		accent = accent.lerp(Color(1.0, 0.90, 0.42, 1.0), 0.22)
	var intensity := clampf(0.58 + float(stage) * 0.16 + float(combo_severity) * 0.025, 0.62, 1.20)
	return {
		"active": true,
		"stage": stage,
		"label": label,
		"color": color,
		"accent": accent,
		"burst_alpha": 0.18 + intensity * 0.08,
		"cross_alpha": 0.10 + intensity * 0.06,
		"body_marks": _phase_pressure_body_marks(motif, color, accent, intensity, stage),
	}


static func _phase_pressure_body_marks(motif: String, color: Color, accent: Color, intensity: float, stage: int) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	match motif:
		"brace":
			marks.append(_phase_pressure_mark(Vector2(-18, -12), Vector2(36, 5), color, 0.24 + intensity * 0.11))
			marks.append(_phase_pressure_mark(Vector2(-16, 10), Vector2(32, 4), accent, 0.18 + intensity * 0.09))
			marks.append(_phase_pressure_mark(Vector2(-4, -18), Vector2(8, 36), color, 0.16 + intensity * 0.07))
		"speed", "mirage":
			marks.append(_phase_pressure_mark(Vector2(-18, -16), Vector2(36, 3), color, 0.20 + intensity * 0.10, -0.34))
			marks.append(_phase_pressure_mark(Vector2(-16, -2), Vector2(32, 3), accent, 0.17 + intensity * 0.08, 0.28))
			marks.append(_phase_pressure_mark(Vector2(-14, 12), Vector2(28, 3), color, 0.14 + intensity * 0.06, -0.22))
		"burst", "storm", "blight":
			marks.append(_phase_pressure_mark(Vector2(-19, -7), Vector2(38, 5), color, 0.24 + intensity * 0.12, 0.20))
			marks.append(_phase_pressure_mark(Vector2(-4, -21), Vector2(8, 42), accent, 0.16 + intensity * 0.08))
			marks.append(_phase_pressure_mark(Vector2(-15, 10), Vector2(30, 4), color, 0.14 + intensity * 0.07, -0.38))
		"rune", "command", "frost":
			marks.append(_phase_pressure_mark(Vector2(-18, -12), Vector2(36, 4), color, 0.21 + intensity * 0.10, -0.16))
			marks.append(_phase_pressure_mark(Vector2(-18, 8), Vector2(36, 4), accent, 0.16 + intensity * 0.08, 0.16))
			marks.append(_phase_pressure_mark(Vector2(-3, -20), Vector2(6, 40), color, 0.13 + intensity * 0.06))
		_:
			marks.append(_phase_pressure_mark(Vector2(-17, -10), Vector2(34, 4), color, 0.20 + intensity * 0.10))
			marks.append(_phase_pressure_mark(Vector2(-15, 11), Vector2(30, 3), accent, 0.16 + intensity * 0.08))
	if stage >= 3:
		marks.append(_phase_pressure_mark(Vector2(-21, -1), Vector2(42, 4), accent, 0.20 + intensity * 0.08))
	return marks


static func _phase_pressure_mark(position: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"position": position,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func death_visual_profile(elite_trait_name: String) -> Dictionary:
	var visual := trait_visual_profile(elite_trait_name)
	match elite_trait_name:
		TRAIT_BULWARK:
			return {
				"burst_color": Color(1.0, 0.86, 0.32, 0.34),
				"label_color": Color(1.0, 0.86, 0.32, 1.0),
				"label_offset": Vector2(-34, -52),
				"cross": false,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_SWIFT:
			return {
				"burst_color": Color(0.58, 1.0, 0.90, 0.30),
				"label_color": Color(0.58, 1.0, 0.90, 1.0),
				"label_offset": Vector2(-28, -52),
				"cross": false,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_VOLATILE:
			return {
				"burst_color": Color(1.0, 0.42, 0.18, 0.48),
				"label_color": Color(1.0, 0.56, 0.24, 1.0),
				"label_offset": Vector2(-28, -52),
				"line_color": Color(1.0, 0.36, 0.16, 0.28),
				"line_width": 5.0,
				"cross": false,
				"crack_adjacent": true,
				"purify_runes": false,
			}
		TRAIT_RUNEBOUND:
			return {
				"burst_color": Color(1.0, 0.34, 0.18, 0.46),
				"label_color": Color(1.0, 0.44, 0.24, 1.0),
				"label_offset": Vector2(-34, -52),
				"cross_color": Color(1.0, 0.34, 0.18, 0.28),
				"cross_radius": 1,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": true,
			}
		TRAIT_COMMANDER:
			return {
				"burst_color": Color(1.0, 0.70, 0.28, 0.46),
				"label_color": Color(1.0, 0.78, 0.34, 1.0),
				"label_offset": Vector2(-36, -52),
				"cross_color": Color(0.62, 1.0, 0.86, 0.28),
				"cross_radius": 1,
				"line_color": Color(1.0, 0.70, 0.28, 0.25),
				"line_width": 4.5,
				"command_break_radius": 2,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_STORMCHARGED:
			return {
				"burst_color": Color(0.62, 1.0, 1.0, 0.48),
				"label_color": Color(0.72, 1.0, 1.0, 1.0),
				"label_offset": Vector2(-42, -52),
				"cross_color": Color(1.0, 0.90, 0.42, 0.26),
				"cross_radius": 2,
				"line_color": Color(0.62, 1.0, 1.0, 0.30),
				"line_width": 5.0,
				"clear_shocks_radius": 2,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_FROSTBOUND:
			return {
				"burst_color": Color(0.58, 0.96, 1.0, 0.44),
				"label_color": Color(0.72, 1.0, 1.0, 1.0),
				"label_offset": Vector2(-40, -52),
				"cross_color": Color(1.0, 0.92, 0.48, 0.24),
				"cross_radius": 2,
				"line_color": Color(0.58, 0.96, 1.0, 0.28),
				"line_width": 4.5,
				"clear_snares_radius": 2,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_MIRAGE:
			return {
				"burst_color": Color(0.82, 0.68, 1.0, 0.44),
				"label_color": Color(0.82, 0.72, 1.0, 1.0),
				"label_offset": Vector2(-36, -52),
				"cross_color": Color(0.62, 1.0, 0.90, 0.24),
				"cross_radius": 1,
				"line_color": Color(0.82, 0.68, 1.0, 0.24),
				"line_width": 4.0,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": false,
			}
		TRAIT_BLIGHTBOUND:
			return {
				"burst_color": Color(0.72, 1.0, 0.36, 0.46),
				"label_color": Color(0.78, 1.0, 0.46, 1.0),
				"label_offset": Vector2(-42, -52),
				"cross_color": Color(1.0, 0.92, 0.44, 0.24),
				"cross_radius": 2,
				"line_color": Color(0.72, 1.0, 0.36, 0.28),
				"line_width": 4.8,
				"clear_miasma_radius": 2,
				"cross": true,
				"crack_adjacent": false,
				"purify_runes": false,
			}
	return {
		"burst_color": Color(visual.get("base_color", Color(1.0, 0.82, 0.28, 1.0)).r, visual.get("base_color", Color(1.0, 0.82, 0.28, 1.0)).g, visual.get("base_color", Color(1.0, 0.82, 0.28, 1.0)).b, 0.34),
		"label_color": visual.get("base_color", Color(1.0, 0.82, 0.28, 1.0)),
		"label_offset": Vector2(-28, -52),
		"cross": false,
		"crack_adjacent": false,
		"purify_runes": false,
	}


static func death_reward_profile(elite_trait_name: String, effect_count: int, level_index: int) -> Dictionary:
	var depth_bonus := 1 if level_index >= 3 else 0
	match elite_trait_name:
		TRAIT_BULWARK:
			return {
				"label": "Guard break",
				"log": "Bulwark elite falls: Sunder and Riposte are ready for the next armored threat.",
				"combo_floor": 2,
				"combo_time": 1.55 + float(depth_bonus) * 0.12,
				"edge": 1,
				"guard_refund": 0.36,
				"riposte_refund": 0.48,
				"sunder_refund": 0.52,
				"color": Color(1.0, 0.86, 0.32, 1.0),
			}
		TRAIT_SWIFT:
			return {
				"label": "Step read",
				"log": "Swift elite falls: the chase line opens and mobility attacks recover.",
				"combo_floor": 2,
				"combo_time": 1.50 + float(depth_bonus) * 0.10,
				"momentum": 1 + depth_bonus,
				"backstep_refund": 0.46,
				"vault_refund": 0.54,
				"feint_refund": 0.32,
				"color": Color(0.58, 1.0, 0.90, 1.0),
			}
		TRAIT_VOLATILE:
			return {
				"label": "Blast window",
				"log": "Volatile elite collapses into a burst window. Spend it on a sweeping finisher.",
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.55 + float(depth_bonus) * 0.16,
				"momentum": 2,
				"edge": 1 if depth_bonus > 0 else 0,
				"whirl_refund": 0.46,
				"crescent_refund": 0.38,
				"guard_refund": 0.18,
				"color": Color(1.0, 0.56, 0.24, 1.0),
			}
		TRAIT_RUNEBOUND:
			return {
				"label": "Seal turn",
				"log": "Runebound elite breaks: rune pressure turns into Arc and cleave timing.",
				"combo_floor": 2 + mini(effect_count, 1),
				"combo_time": 1.55 + float(effect_count + depth_bonus) * 0.10,
				"arc": 1,
				"edge": 1 if effect_count > 0 else 0,
				"rune_cleave_refund": 0.40 + float(effect_count) * 0.08,
				"sunder_refund": 0.28,
				"focus_refund": 0.22,
				"color": Color(1.0, 0.44, 0.24, 1.0),
			}
		TRAIT_COMMANDER:
			return {
				"label": "Command turn",
				"log": "Commander elite falls: the command chain breaks and your tempo skills come back online.",
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.62 + float(depth_bonus) * 0.12,
				"momentum": 1 + mini(effect_count, 1),
				"arc": 1 if effect_count > 0 or depth_bonus > 0 else 0,
				"guard_refund": 0.30,
				"crescent_refund": 0.46,
				"whirl_refund": 0.34,
				"rune_cleave_refund": 0.24,
				"color": Color(1.0, 0.74, 0.30, 1.0),
			}
		TRAIT_STORMCHARGED:
			return {
				"label": "Storm turn",
				"log": "Stormcharged elite grounds out: the shock pattern becomes Arc and focus tempo.",
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.58 + float(effect_count + depth_bonus) * 0.10,
				"arc": 1 + mini(effect_count, 2),
				"edge": 1 if effect_count > 0 or depth_bonus > 0 else 0,
				"momentum": 1 if effect_count > 0 else 0,
				"guard_refund": 0.26,
				"focus_refund": 0.34 + float(effect_count) * 0.05,
				"riposte_refund": 0.24 + float(depth_bonus) * 0.08,
				"rune_cleave_refund": 0.32 + float(effect_count) * 0.06,
				"color": Color(0.72, 1.0, 1.0, 1.0),
			}
		TRAIT_FROSTBOUND:
			return {
				"label": "Thaw turn",
				"log": "Frostbound elite thaws out: snare pressure turns into footwork and crescent timing.",
				"combo_floor": 2 + mini(depth_bonus, 1),
				"combo_time": 1.54 + float(effect_count + depth_bonus) * 0.10,
				"momentum": 1 if effect_count > 0 else 0,
				"edge": 1 if depth_bonus > 0 else 0,
				"guard_refund": 0.28 + float(effect_count) * 0.04,
				"backstep_refund": 0.46 + float(effect_count) * 0.06,
				"crescent_refund": 0.34 + float(depth_bonus) * 0.08,
				"rune_cleave_refund": 0.18 if effect_count > 0 else 0.0,
				"color": Color(0.72, 1.0, 1.0, 1.0),
			}
		TRAIT_MIRAGE:
			return {
				"label": "Mirage turn",
				"log": "Mirage elite breaks: the false step becomes a clean feint and exit line.",
				"combo_floor": 2 + depth_bonus,
				"combo_time": 1.58 + float(depth_bonus) * 0.12,
				"momentum": 1 + depth_bonus,
				"edge": 1 if depth_bonus > 0 else 0,
				"backstep_refund": 0.42,
				"vault_refund": 0.36,
				"feint_refund": 0.54,
				"crescent_refund": 0.24,
				"riposte_refund": 0.22,
				"color": Color(0.82, 0.72, 1.0, 1.0),
			}
		TRAIT_BLIGHTBOUND:
			return {
				"label": "Purity turn",
				"log": "Blightbound elite collapses: miasma pressure turns into Guard, Whirl, and Rune Cleave timing.",
				"combo_floor": 2 + mini(depth_bonus, 1),
				"combo_time": 1.56 + float(effect_count + depth_bonus) * 0.10,
				"arc": 1 if effect_count > 0 or depth_bonus > 0 else 0,
				"momentum": 1 if effect_count > 0 else 0,
				"guard_refund": 0.34 + float(effect_count) * 0.04,
				"whirl_refund": 0.38 + float(depth_bonus) * 0.08,
				"crescent_refund": 0.22,
				"rune_cleave_refund": 0.30 + float(effect_count) * 0.05,
				"color": Color(0.78, 1.0, 0.46, 1.0),
			}
	return {
		"label": "Elite window",
		"log": "Elite pressure breaks into a counter window.",
		"combo_floor": 1,
		"combo_time": 1.35,
		"momentum": 1,
		"color": Color(1.0, 0.82, 0.28, 1.0),
	}
