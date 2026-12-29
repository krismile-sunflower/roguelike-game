extends RefCounted

const FAMILY_TEMPO := "tempo"
const FAMILY_COUNTER := "counter"
const FAMILY_RELIEF := "relief"
const FAMILY_SUSTAIN := "sustain"
const COUNTER_CACHE_THREAT_HINTS := [
	{
		"keys": ["rail_duel"],
		"items": ["rail_spike", "line_sigil", "lance_charm", "route_chalk"],
		"label": "Rail answer",
		"motif": "line",
		"color": Color(0.58, 0.96, 1.0, 1.0),
		"accent": Color(1.0, 0.90, 0.42, 1.0),
	},
	{
		"keys": ["gate_lance"],
		"items": ["route_chalk", "lance_charm", "line_sigil", "lockbreaker_key"],
		"label": "Gate answer",
		"motif": "line",
		"color": Color(1.0, 0.82, 0.30, 1.0),
		"accent": Color(0.62, 1.0, 0.88, 1.0),
	},
	{
		"keys": ["prism_lance"],
		"items": ["line_sigil", "lance_charm", "arc_prism", "prism_needle", "glass_prism"],
		"label": "Prism lane answer",
		"motif": "prism",
		"color": Color(0.72, 1.0, 0.96, 1.0),
		"accent": Color(1.0, 0.88, 0.36, 1.0),
	},
	{
		"keys": ["lane_duel", "pressure_pair"],
		"items": ["line_sigil", "lance_charm", "vault_emblem", "wind_pin", "parry_bell", "sweep_seal"],
		"label": "Duel lane answer",
		"motif": "swift",
		"color": Color(0.62, 1.0, 0.86, 1.0),
		"accent": Color(1.0, 0.92, 0.48, 1.0),
	},
	{
		"keys": ["combo", "echo_duel"],
		"items": ["combo_orb", "mirage_fan", "parry_bell", "wind_pin", "shadow_sash", "echo_mark", "sweep_seal", "blade_oil"],
		"label": "Combo answer",
		"motif": "spark",
		"color": Color(1.0, 0.78, 0.24, 1.0),
		"accent": Color(0.62, 1.0, 0.86, 1.0),
	},
	{
		"keys": ["shadow", "mirage", "shadow_blade", "mist_dance"],
		"items": ["shadow_sash", "mirage_fan", "smoke_bomb", "flare", "wind_pin", "vault_emblem", "parry_bell"],
		"label": "Shadow answer",
		"motif": "shadow",
		"color": Color(0.82, 0.68, 1.0, 1.0),
		"accent": Color(0.62, 1.0, 0.90, 1.0),
	},
	{
		"keys": ["aerial", "gale"],
		"items": ["vault_emblem", "wind_pin", "anchor_charm", "parry_bell"],
		"label": "Aerial answer",
		"motif": "swift",
		"color": Color(0.58, 1.0, 0.96, 1.0),
		"accent": Color(1.0, 0.92, 0.48, 1.0),
	},
	{
		"keys": ["deadeye", "watcher", "sightline"],
		"items": ["sight_lens", "line_sigil", "smoke_bomb", "route_chalk", "wind_pin"],
		"label": "Sightline answer",
		"motif": "line",
		"color": Color(0.54, 0.94, 1.0, 1.0),
		"accent": Color(1.0, 0.88, 0.34, 1.0),
	},
]
const OATH_LENS_CONTROL_ROLES := [
	"timekeeper",
	"hexbinder",
	"siphoner",
	"binder",
	"mirror",
	"summoner",
	"mender",
	"herald",
	"runesmith",
]


static func item_family(item_type: String) -> String:
	match item_type:
		"blade_oil", "keen_whetstone", "combo_orb", "tempo_sigil", "line_sigil", "rail_spike", "war_standard", "arc_prism", "storm_glass", "glass_prism", "lance_charm", "vault_emblem", "sweep_seal", "mirage_fan":
			return FAMILY_TEMPO
		"silence_chime", "parry_bell", "guard_lantern", "hex_ward", "oath_lens", "rite_blade", "mender_bell", "sunder_glyph", "shatter_orb", "iron_thorn", "bastion_chisel", "seal_charm", "hourglass", "clock_key", "prism_needle", "lockbreaker_key", "rift_clamp", "mirror_shard", "flare", "grave_salt", "sight_lens", "wind_pin", "shadow_sash":
			return FAMILY_COUNTER
		"lantern", "route_chalk", "stone_salve", "rain_charm", "antidote_herb", "purity_salt", "frost_vial", "thaw_charm", "smoke_bomb", "anchor_charm", "grounding_rod":
			return FAMILY_RELIEF
		"potion", "ward", "shield", "aegis_shard", "battle_charm":
			return FAMILY_SUSTAIN
	return ""


static func item_family_short_label(item_type: String) -> String:
	match item_family(item_type):
		FAMILY_TEMPO:
			return "SPD"
		FAMILY_COUNTER:
			return "ANS"
		FAMILY_RELIEF:
			return "SAFE"
		FAMILY_SUSTAIN:
			return "HP"
	return ""


static func counter_cache_hint_profile(item_type: String, threat_profile: Dictionary) -> Dictionary:
	var hint := _counter_cache_elite_hint(item_type, threat_profile)
	if not hint.is_empty():
		return hint
	hint = _counter_cache_pressure_hint(item_type, threat_profile)
	if not hint.is_empty():
		return hint
	match item_type:
		"lantern", "route_chalk", "stone_salve", "rift_clamp":
			return _counter_cache_hint("Route answer", "route", Color(0.62, 1.0, 0.86, 1.0), Color(1.0, 0.92, 0.44, 1.0))
		"rain_charm", "frost_vial", "thaw_charm":
			return _counter_cache_hint("Hazard answer", "hazard", Color(0.58, 0.96, 1.0, 1.0), Color(1.0, 0.92, 0.48, 1.0))
		"grounding_rod", "storm_glass":
			return _counter_cache_hint("Storm answer", "storm", Color(0.62, 1.0, 1.0, 1.0), Color(1.0, 0.90, 0.42, 1.0))
		"glass_prism", "prism_needle", "lockbreaker_key":
			return _counter_cache_hint("Prism answer", "prism", Color(0.72, 0.92, 1.0, 1.0), Color(1.0, 0.86, 0.42, 1.0))
		"silence_chime", "hex_ward", "oath_lens":
			return _counter_cache_hint("Rite answer", "rite", Color(1.0, 0.54, 0.92, 1.0), Color(0.62, 1.0, 0.86, 1.0))
		"war_standard", "tempo_sigil":
			return _counter_cache_hint("Command answer", "command", Color(1.0, 0.78, 0.30, 1.0), Color(0.62, 1.0, 0.86, 1.0))
		"wind_pin", "vault_emblem", "anchor_charm":
			return _counter_cache_hint("Mobility answer", "swift", Color(0.58, 0.94, 1.0, 1.0), Color(1.0, 0.92, 0.48, 1.0))
		"sunder_glyph", "shatter_orb", "bastion_chisel":
			return _counter_cache_hint("Armor answer", "bulwark", Color(1.0, 0.78, 0.28, 1.0), Color(0.62, 1.0, 0.86, 1.0))
		"arc_prism", "seal_charm":
			return _counter_cache_hint("Rune answer", "rune", Color(0.62, 0.72, 1.0, 1.0), Color(0.62, 1.0, 0.88, 1.0))
		"mirage_fan", "smoke_bomb", "shadow_sash":
			return _counter_cache_hint("Shadow answer", "shadow", Color(0.82, 0.68, 1.0, 1.0), Color(0.62, 1.0, 0.90, 1.0))
	return _counter_cache_hint("Counter answer", "counter", Color(0.72, 0.96, 1.0, 1.0), Color(1.0, 0.90, 0.42, 1.0))


static func _counter_cache_pressure_hint(item_type: String, threat_profile: Dictionary) -> Dictionary:
	for raw_hint in COUNTER_CACHE_THREAT_HINTS:
		var hint: Dictionary = raw_hint
		var items: Array = hint.get("items", [])
		if not items.has(item_type):
			continue
		var keys: Array = hint.get("keys", [])
		for raw_key in keys:
			if int(threat_profile.get(str(raw_key), 0)) > 0:
				return _counter_cache_hint(
					str(hint.get("label", "Pressure answer")),
					str(hint.get("motif", "counter")),
					hint.get("color", Color(0.72, 0.96, 1.0, 1.0)),
					hint.get("accent", Color(1.0, 0.90, 0.42, 1.0))
				)
	return {}


static func _counter_cache_elite_hint(item_type: String, threat_profile: Dictionary) -> Dictionary:
	if int(threat_profile.get("bulwark", 0)) > 0 and (item_type == "shatter_orb" or item_type == "sunder_glyph" or item_type == "bastion_chisel" or item_type == "guard_lantern"):
		return _counter_cache_hint("Bulwark answer", "bulwark", Color(1.0, 0.78, 0.28, 1.0), Color(1.0, 0.92, 0.42, 1.0))
	if int(threat_profile.get("swift", 0)) > 0 and (item_type == "vault_emblem" or item_type == "wind_pin" or item_type == "anchor_charm"):
		return _counter_cache_hint("Swift answer", "swift", Color(0.58, 0.94, 1.0, 1.0), Color(0.74, 1.0, 0.92, 1.0))
	if int(threat_profile.get("volatile", 0)) > 0 and (item_type == "rain_charm" or item_type == "frost_vial" or item_type == "parry_bell"):
		return _counter_cache_hint("Volatile answer", "volatile", Color(1.0, 0.38, 0.18, 1.0), Color(0.72, 1.0, 1.0, 1.0))
	if int(threat_profile.get("runebound", 0)) > 0 and (item_type == "sunder_glyph" or item_type == "seal_charm" or item_type == "arc_prism"):
		return _counter_cache_hint("Rune answer", "rune", Color(0.62, 0.72, 1.0, 1.0), Color(0.62, 1.0, 0.88, 1.0))
	if int(threat_profile.get("commander", 0)) > 0 and (item_type == "silence_chime" or item_type == "war_standard" or item_type == "tempo_sigil"):
		return _counter_cache_hint("Command answer", "command", Color(1.0, 0.78, 0.30, 1.0), Color(0.62, 1.0, 0.86, 1.0))
	if int(threat_profile.get("stormcharged", 0)) > 0 and (item_type == "storm_glass" or item_type == "grounding_rod" or item_type == "arc_prism"):
		return _counter_cache_hint("Storm answer", "storm", Color(0.62, 1.0, 1.0, 1.0), Color(1.0, 0.90, 0.42, 1.0))
	if int(threat_profile.get("frostbound", 0)) > 0 and (item_type == "thaw_charm" or item_type == "frost_vial" or item_type == "guard_lantern"):
		return _counter_cache_hint("Frost answer", "frost", Color(0.58, 0.96, 1.0, 1.0), Color(1.0, 0.92, 0.48, 1.0))
	if int(threat_profile.get("mirage", 0)) > 0 and (item_type == "mirage_fan" or item_type == "smoke_bomb" or item_type == "shadow_sash"):
		return _counter_cache_hint("Mirage answer", "shadow", Color(0.82, 0.68, 1.0, 1.0), Color(0.62, 1.0, 0.90, 1.0))
	if int(threat_profile.get("blightbound", 0)) > 0 and (item_type == "antidote_herb" or item_type == "purity_salt" or item_type == "frost_vial"):
		return _counter_cache_hint("Blight answer", "hazard", Color(0.72, 1.0, 0.36, 1.0), Color(1.0, 0.92, 0.44, 1.0))
	return {}


static func _counter_cache_hint(label: String, motif: String, color: Color, accent: Color) -> Dictionary:
	return {
		"label": label,
		"motif": motif,
		"color": color,
		"accent": accent,
	}


static func room_combo_answer_profile(item_type: String, room_combo_profile: Dictionary) -> Dictionary:
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return {}
	var combo_tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if combo_tag == "" or severity <= 1:
		return {}
	var answer_items := _room_combo_answer_items(combo_tag)
	var family := item_family(item_type)
	var direct_answer := answer_items.has(item_type)
	var family_answer := _room_combo_answer_family(combo_tag, family)
	if not direct_answer and not family_answer:
		return {}
	var strength := severity + (2 if direct_answer else 0) + (1 if family_answer else 0)
	return {
		"active": true,
		"combo_tag": combo_tag,
		"severity": severity,
		"strength": strength,
		"direct": direct_answer,
		"family": family,
		"label": _room_combo_answer_label(combo_tag, direct_answer),
		"motif": _room_combo_answer_motif(combo_tag),
	}


static func room_combo_answer_candidates(combo_tag: String) -> Array[String]:
	return _room_combo_answer_items(combo_tag)


static func room_combo_cache_hint_profile(item_type: String, room_combo_profile: Dictionary) -> Dictionary:
	var answer_profile := room_combo_answer_profile(item_type, room_combo_profile)
	if answer_profile.is_empty():
		return {}
	var combo_tag := str(answer_profile.get("combo_tag", ""))
	return _counter_cache_hint(
		str(answer_profile.get("label", "Pressure answer")),
		str(answer_profile.get("motif", "answer")),
		_room_combo_answer_color(combo_tag),
		_room_combo_answer_accent(combo_tag)
	)


static func room_pacing_forecast_hint_profile(item_type: String, forecast_plan: Dictionary) -> Dictionary:
	var combo_tag := str(forecast_plan.get("combo_tag", ""))
	if combo_tag != "":
		var direct_answer := _room_combo_answer_items(combo_tag).has(item_type)
		return _counter_cache_hint(
			"Ahead: " + _room_combo_answer_label(combo_tag, direct_answer),
			_room_combo_answer_motif(combo_tag),
			_room_combo_answer_color(combo_tag),
			_room_combo_answer_accent(combo_tag)
		)
	var pressure_score := int(forecast_plan.get("pressure_score", 0))
	return _counter_cache_hint(
		"Pressure ahead" if pressure_score >= 11 else "Ahead answer",
		"route",
		Color(0.72, 0.96, 1.0, 1.0),
		Color(1.0, 0.90, 0.42, 1.0)
	)


static func room_pacing_chain_buffer_hint_profile(item_type: String, chain_plan: Dictionary) -> Dictionary:
	var combo_tag := str(chain_plan.get("combo_tag", ""))
	if combo_tag != "":
		var direct_answer := _room_combo_answer_items(combo_tag).has(item_type)
		return _counter_cache_hint(
			"Buffer: " + _room_combo_answer_label(combo_tag, direct_answer),
			"route" if str(chain_plan.get("kind", "")) == "gap_buffer" else _room_combo_answer_motif(combo_tag),
			_room_combo_answer_color(combo_tag).lerp(Color(0.62, 1.0, 0.86, 1.0), 0.28),
			Color(1.0, 0.92, 0.46, 1.0)
		)
	return _counter_cache_hint(
		"Chain buffer",
		"route",
		Color(0.66, 1.0, 0.88, 1.0),
		Color(1.0, 0.92, 0.46, 1.0)
	)


static func _room_combo_answer_items(combo_tag: String) -> Array[String]:
	match combo_tag:
		"control":
			return ["hex_ward", "oath_lens", "clock_key", "hourglass", "anchor_charm", "route_chalk", "smoke_bomb", "lantern", "guard_lantern"]
		"lane":
			return ["line_sigil", "rail_spike", "lance_charm", "sight_lens", "lockbreaker_key", "vault_emblem", "wind_pin", "focus"]
		"zone":
			return ["rain_charm", "grounding_rod", "frost_vial", "thaw_charm", "antidote_herb", "purity_salt", "flare", "rift_clamp", "stone_salve"]
		"burst":
			return ["parry_bell", "guard_lantern", "smoke_bomb", "vault_emblem", "mirage_fan", "wind_pin", "combo_orb", "echo_mark", "shadow_sash", "sweep_seal", "keen_whetstone", "blade_oil"]
		"shield":
			return ["sunder_glyph", "shatter_orb", "iron_thorn", "bastion_chisel", "blade_oil", "battle_charm", "war_standard", "shield"]
		"support":
			return ["mender_bell", "silence_chime", "tempo_sigil", "war_standard", "rite_blade", "prism_needle", "glass_prism", "purity_salt"]
		"ritual":
			return ["seal_charm", "arc_prism", "hex_ward", "oath_lens", "rite_blade", "silence_chime", "purity_salt", "grave_salt", "relic"]
	return []


static func _room_combo_answer_color(combo_tag: String) -> Color:
	match combo_tag:
		"control":
			return Color(0.82, 0.66, 1.0, 1.0)
		"lane":
			return Color(0.50, 0.94, 1.0, 1.0)
		"zone":
			return Color(1.0, 0.54, 0.24, 1.0)
		"burst":
			return Color(0.62, 1.0, 0.84, 1.0)
		"shield":
			return Color(1.0, 0.82, 0.30, 1.0)
		"support":
			return Color(0.62, 1.0, 0.58, 1.0)
		"ritual":
			return Color(1.0, 0.56, 0.92, 1.0)
	return Color(0.72, 0.96, 1.0, 1.0)


static func _room_combo_answer_accent(combo_tag: String) -> Color:
	match combo_tag:
		"control", "ritual":
			return Color(0.62, 1.0, 0.90, 1.0)
		"lane", "burst":
			return Color(1.0, 0.94, 0.50, 1.0)
		"zone", "shield":
			return Color(0.72, 1.0, 0.92, 1.0)
		"support":
			return Color(0.92, 1.0, 0.54, 1.0)
	return Color(1.0, 0.92, 0.44, 1.0)


static func _room_combo_answer_family(combo_tag: String, family: String) -> bool:
	match combo_tag:
		"control", "ritual", "support":
			return family == FAMILY_COUNTER or family == FAMILY_RELIEF
		"lane", "burst":
			return family == FAMILY_TEMPO or family == FAMILY_COUNTER
		"zone":
			return family == FAMILY_RELIEF or family == FAMILY_COUNTER
		"shield":
			return family == FAMILY_COUNTER or family == FAMILY_TEMPO
	return false


static func _room_combo_answer_label(combo_tag: String, direct_answer: bool) -> String:
	var suffix := " answer" if direct_answer else " support"
	match combo_tag:
		"control":
			return "Control" + suffix
		"lane":
			return "Lane" + suffix
		"zone":
			return "Zone" + suffix
		"burst":
			return "Burst" + suffix
		"shield":
			return "Shield" + suffix
		"support":
			return "Support" + suffix
		"ritual":
			return "Rite" + suffix
	return "Pressure" + suffix


static func _room_combo_answer_motif(combo_tag: String) -> String:
	match combo_tag:
		"control":
			return "bind"
		"lane":
			return "line"
		"zone":
			return "field"
		"burst":
			return "spark"
		"shield":
			return "break"
		"support":
			return "cut"
		"ritual":
			return "rune"
	return "answer"


static func pickup_resonance_profile(item_type: String, room_role: String, nearby_enemies: int, active_intents: int, nearby_hazards: int, player_hp: int, player_max_hp: int, nearby_elite_traits: Dictionary = {}, room_combo_profile: Dictionary = {}, nearby_tactical_pressure: Dictionary = {}) -> Dictionary:
	var family := item_family(item_type)
	if family == "":
		return {}

	var pressure := nearby_enemies + active_intents * 2 + nearby_hazards
	var tactical_pressure := _pickup_tactical_pressure_total(nearby_tactical_pressure)
	var elite_pressure := _pickup_elite_pressure(nearby_elite_traits)
	var dominant_elite_trait := _dominant_pickup_elite_trait(nearby_elite_traits)
	var low_health: bool = player_hp <= maxi(2, int(ceil(float(player_max_hp) * 0.34)))
	match family:
		FAMILY_TEMPO:
			if pressure <= 0 and tactical_pressure <= 0 and elite_pressure <= 0 and room_role != "ambush" and room_role != "gallery" and room_role != "command" and room_role != "armory" and room_role != "forge" and room_role != "shrine":
				return {}
			var profile := {
				"label": "Tempo resonance",
				"log": "The pickup snaps into your attack rhythm.",
				"score": 8 + nearby_enemies * 4 + active_intents * 6,
				"momentum": 1 if nearby_enemies >= 2 or room_role == "ambush" or room_role == "command" else 0,
				"edge": 1 if active_intents > 0 or room_role == "armory" else 0,
				"arc": 1 if (room_role == "forge" and active_intents > 0) or room_role == "shrine" or (room_role == "command" and active_intents > 0) else 0,
				"combo_floor": 3 if active_intents >= 2 or room_role == "dojo" else (2 if pressure >= 3 or room_role == "armory" or room_role == "forge" or room_role == "command" else 0),
				"combo_time": 1.78 if active_intents >= 2 or room_role == "dojo" else 1.45,
				"focus_refund": 0.18,
				"crescent_refund": 0.18,
				"feint_refund": 0.18,
				"pulse_radius": 2,
				"spokes": 5,
			}
			return _finalize_pickup_resonance(profile, family, dominant_elite_trait, elite_pressure, room_combo_profile, nearby_tactical_pressure, item_type)
		FAMILY_COUNTER:
			if active_intents <= 0 and nearby_enemies < 2 and tactical_pressure <= 0 and room_role != "shrine" and elite_pressure <= 0:
				return {}
			var profile := {
				"label": "Counter resonance",
				"log": "The pickup rings against hostile intent.",
				"score": 10 + active_intents * 10 + nearby_enemies * 3,
				"guard_time": 0.24 + float(active_intents) * 0.06 if room_role == "shrine" else 0.20 + float(active_intents) * 0.06,
				"guard_refund": 0.30,
				"riposte_refund": 0.35,
				"sunder_refund": 0.18 if active_intents > 1 else 0.0,
				"combo_floor": 2 if active_intents >= 2 else 0,
				"combo_time": 1.42,
				"pulse_radius": 3 if active_intents >= 2 or room_role == "shrine" else 2,
				"spokes": 6,
			}
			return _finalize_pickup_resonance(profile, family, dominant_elite_trait, elite_pressure, room_combo_profile, nearby_tactical_pressure, item_type)
		FAMILY_RELIEF:
			if nearby_hazards <= 0 and tactical_pressure <= 0 and elite_pressure <= 0 and room_role != "hazard" and room_role != "waystone" and room_role != "fountain":
				return {}
			var profile := {
				"label": "Relief resonance",
				"log": "The pickup steadies the route under your feet.",
				"score": 8 + nearby_hazards * 8,
				"dash_refund": 0.30,
				"guard_refund": 0.18,
				"cleanse_slow": true,
				"soothe_burn": 1 if nearby_hazards > 1 else 0,
				"pulse_radius": 3,
				"spokes": 4,
			}
			return _finalize_pickup_resonance(profile, family, dominant_elite_trait, elite_pressure, room_combo_profile, nearby_tactical_pressure, item_type)
		FAMILY_SUSTAIN:
			if not low_health and nearby_enemies <= 0 and tactical_pressure <= 0 and elite_pressure <= 0:
				return {}
			var profile := {
				"label": "Survival resonance",
				"log": "The pickup hardens into a brief survival beat.",
				"score": 8 + nearby_enemies * 4 + (8 if low_health else 0),
				"barrier": 1 if low_health and item_type != "shield" else 0,
				"guard_time": 0.18,
				"dash_refund": 0.18,
				"combo_floor": 1 if nearby_enemies > 0 else 0,
				"combo_time": 1.25,
				"pulse_radius": 2,
				"spokes": 4,
			}
			return _finalize_pickup_resonance(profile, family, dominant_elite_trait, elite_pressure, room_combo_profile, nearby_tactical_pressure, item_type)
	return {}


static func pickup_attack_preload_profile(item_type: String, resonance_profile: Dictionary, room_combo_profile: Dictionary = {}) -> Dictionary:
	var family := item_family(item_type)
	if family == "" or resonance_profile.is_empty():
		return {}
	var profile := _base_pickup_attack_preload(family)
	if profile.is_empty():
		return {}
	profile["item_type"] = item_type
	profile["family"] = family
	profile["active"] = true
	profile["consume_on_attack"] = true
	profile["label"] = str(profile.get("label", "Primed strike"))
	profile["log"] = str(profile.get("log", "The pickup changes your next attack stance."))
	var severity := int(resonance_profile.get("combo_pressure_severity", room_combo_profile.get("severity", 0)))
	var tag := str(resonance_profile.get("combo_pressure_tag", room_combo_profile.get("dominant_tag", "")))
	if severity > 1 and tag != "":
		_apply_pickup_attack_pressure_overlay(profile, tag, severity)
	if int(resonance_profile.get("elite_pressure", 0)) > 0:
		_apply_pickup_attack_elite_overlay(profile, str(resonance_profile.get("elite_trait", "")), int(resonance_profile.get("elite_pressure", 0)))
	if int(resonance_profile.get("combo_floor", 0)) >= 2:
		profile["trail_width_bonus"] = float(profile.get("trail_width_bonus", 0.0)) + 0.10
		profile["lunge_bonus"] = float(profile.get("lunge_bonus", 0.0)) + 0.5
	if int(resonance_profile.get("edge", 0)) > 0:
		profile["impact_sparks_bonus"] = int(profile.get("impact_sparks_bonus", 0)) + 1
	if int(resonance_profile.get("arc", 0)) > 0:
		profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.025
	return profile


static func _base_pickup_attack_preload(family: String) -> Dictionary:
	match family:
		FAMILY_TEMPO:
			return {
				"label": "Tempo primed",
				"log": "The pickup sets your next strike into a faster tempo stance.",
				"weapon_style": "thrust",
				"pose_action": "thrust",
				"slash_color": Color(0.56, 1.0, 0.86, 0.96),
				"afterimage_color": Color(0.56, 1.0, 0.86, 0.28),
				"lunge_bonus": 1.4,
				"trail_width_bonus": 0.18,
				"anticipation_bonus": 1,
				"impact_sparks_bonus": 1,
				"snap_reach_bonus": 1.2,
				"windup_multiplier": 0.90,
				"strike_multiplier": 0.92,
				"recover_multiplier": 0.92,
			}
		FAMILY_COUNTER:
			return {
				"label": "Counter primed",
				"log": "The pickup locks your next strike into a counter stance.",
				"weapon_style": "riposte",
				"pose_action": "riposte",
				"slash_color": Color(0.72, 0.94, 1.0, 0.96),
				"afterimage_color": Color(0.72, 0.94, 1.0, 0.26),
				"lunge_bonus": 0.8,
				"trail_width_bonus": 0.24,
				"impact_sparks_bonus": 2,
				"snap_width_bonus": 0.25,
				"recover_multiplier": 0.88,
			}
		FAMILY_RELIEF:
			return {
				"label": "Relief primed",
				"log": "The pickup turns your next strike into a sweeping route-clear.",
				"weapon_style": "crescent",
				"pose_action": "crescent",
				"slash_color": Color(0.76, 1.0, 0.62, 0.94),
				"afterimage_color": Color(0.76, 1.0, 0.62, 0.24),
				"lunge_bonus": 0.6,
				"trail_width_bonus": 0.36,
				"impact_sparks_bonus": 1,
				"snap_width_bonus": 0.18,
			}
		FAMILY_SUSTAIN:
			return {
				"label": "Ward primed",
				"log": "The pickup braces your next strike with a heavier warding stance.",
				"weapon_style": "sunder",
				"pose_action": "sunder",
				"slash_color": Color(1.0, 0.84, 0.42, 0.96),
				"afterimage_color": Color(1.0, 0.84, 0.42, 0.24),
				"lunge_bonus": 0.7,
				"trail_width_bonus": 0.30,
				"anticipation_bonus": 1,
				"impact_sparks_bonus": 1,
				"snap_width_bonus": 0.34,
				"windup_multiplier": 1.08,
				"strike_multiplier": 1.04,
			}
	return {}


static func _apply_pickup_attack_pressure_overlay(profile: Dictionary, tag: String, severity: int) -> void:
	var pressure_scale := clampf(float(severity) / 4.0, 0.45, 1.35)
	profile["pressure_tag"] = tag
	profile["pressure_severity"] = severity
	profile["trail_width_bonus"] = float(profile.get("trail_width_bonus", 0.0)) + 0.08 + pressure_scale * 0.08
	profile["impact_sparks_bonus"] = int(profile.get("impact_sparks_bonus", 0)) + maxi(1, severity - 2)
	profile["snap_reach_bonus"] = float(profile.get("snap_reach_bonus", 0.0)) + pressure_scale * 0.8
	match tag:
		"control":
			profile["weapon_style"] = "feint"
			profile["pose_action"] = "feint"
			profile["slash_color"] = Color(0.84, 0.68, 1.0, 0.96)
			profile["label"] = "Control primed"
		"lane":
			profile["weapon_style"] = "thrust"
			profile["pose_action"] = "thrust"
			profile["lunge_bonus"] = float(profile.get("lunge_bonus", 0.0)) + 1.0 + pressure_scale
			profile["label"] = "Lane primed"
		"zone":
			profile["weapon_style"] = "crescent"
			profile["pose_action"] = "crescent"
			profile["trail_width_bonus"] = float(profile.get("trail_width_bonus", 0.0)) + 0.22
			profile["label"] = "Zone primed"
		"burst":
			profile["weapon_style"] = "dash"
			profile["pose_action"] = "backstep"
			profile["lunge_bonus"] = float(profile.get("lunge_bonus", 0.0)) + 1.5
			profile["windup_multiplier"] = minf(float(profile.get("windup_multiplier", 1.0)), 0.82)
			profile["strike_multiplier"] = minf(float(profile.get("strike_multiplier", 1.0)), 0.86)
			profile["label"] = "Burst primed"
		"shield":
			profile["weapon_style"] = "sunder"
			profile["pose_action"] = "sunder"
			profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.32
			profile["label"] = "Wall primed"
		"support":
			profile["weapon_style"] = "riposte"
			profile["pose_action"] = "riposte"
			profile["recover_multiplier"] = minf(float(profile.get("recover_multiplier", 1.0)), 0.84)
			profile["label"] = "Support primed"
		"ritual":
			profile["weapon_style"] = "rune_cleave"
			profile["pose_action"] = "rune_cleave"
			profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.035
			profile["label"] = "Rite primed"


static func _apply_pickup_attack_elite_overlay(profile: Dictionary, elite_trait_name: String, elite_pressure: int) -> void:
	if elite_trait_name == "":
		return
	profile["elite_trait"] = elite_trait_name
	profile["elite_pressure"] = elite_pressure
	profile["lunge_bonus"] = float(profile.get("lunge_bonus", 0.0)) + float(elite_pressure) * 0.35
	profile["impact_sparks_bonus"] = int(profile.get("impact_sparks_bonus", 0)) + elite_pressure
	match elite_trait_name:
		"bulwark":
			profile["weapon_style"] = "sunder"
			profile["pose_action"] = "sunder"
			profile["snap_width_bonus"] = float(profile.get("snap_width_bonus", 0.0)) + 0.30
		"swift":
			profile["weapon_style"] = "feint"
			profile["pose_action"] = "feint"
			profile["windup_multiplier"] = minf(float(profile.get("windup_multiplier", 1.0)), 0.84)
			profile["recover_multiplier"] = minf(float(profile.get("recover_multiplier", 1.0)), 0.84)
		"runebound":
			profile["weapon_style"] = "rune_cleave"
			profile["pose_action"] = "rune_cleave"
			profile["snap_alpha_bonus"] = float(profile.get("snap_alpha_bonus", 0.0)) + 0.03


static func _pickup_elite_pressure(nearby_elite_traits: Dictionary) -> int:
	var total := 0
	for trait_name in nearby_elite_traits.keys():
		total += int(nearby_elite_traits.get(trait_name, 0))
	return total


static func _dominant_pickup_elite_trait(nearby_elite_traits: Dictionary) -> String:
	var best_trait := ""
	var best_count := 0
	for trait_name in nearby_elite_traits.keys():
		var count := int(nearby_elite_traits.get(trait_name, 0))
		if count > best_count:
			best_count = count
			best_trait = str(trait_name)
	return best_trait


static func _pickup_tactical_pressure_total(nearby_tactical_pressure: Dictionary) -> int:
	var total := 0
	for key in ["combo", "line", "shadow"]:
		total += int(nearby_tactical_pressure.get(key, 0))
	return total


static func _apply_pickup_tactical_resonance(profile: Dictionary, family: String, item_type: String, nearby_tactical_pressure: Dictionary) -> Dictionary:
	if profile.is_empty() or nearby_tactical_pressure.is_empty():
		return profile
	var best_tag := ""
	var best_score := 0
	for tag in ["combo", "line", "shadow"]:
		var count := int(nearby_tactical_pressure.get(tag, 0))
		if count <= 0:
			continue
		var score := count * 10 + _pickup_tactical_family_weight(family, tag) + _pickup_tactical_item_weight(item_type, tag)
		if score > best_score:
			best_score = score
			best_tag = tag
	if best_tag == "":
		return profile
	var pressure_count := int(nearby_tactical_pressure.get(best_tag, 0))
	var pressure_scale := clampf(float(pressure_count), 1.0, 4.0)
	profile["tactical_tag"] = best_tag
	profile["tactical_pressure"] = pressure_count
	profile["score"] = int(profile.get("score", 0)) + 6 + pressure_count * 4
	profile["pulse_radius"] = maxi(int(profile.get("pulse_radius", 2)), 2 + mini(pressure_count, 2))
	profile["spokes"] = maxi(int(profile.get("spokes", 4)), 5 + mini(pressure_count, 3))
	profile["label"] = _pickup_tactical_resonance_label(best_tag, family)
	profile["log"] = _pickup_tactical_resonance_log(best_tag, family)
	match best_tag:
		"combo":
			profile["combo_floor"] = maxi(int(profile.get("combo_floor", 0)), 2 if pressure_count <= 1 else 3)
			profile["combo_time"] = maxf(float(profile.get("combo_time", 0.0)), 1.48 + pressure_scale * 0.12)
			profile["momentum"] = maxi(int(profile.get("momentum", 0)), 1)
			profile["feint_refund"] = maxf(float(profile.get("feint_refund", 0.0)), 0.18 + pressure_scale * 0.035)
			profile["riposte_refund"] = maxf(float(profile.get("riposte_refund", 0.0)), 0.16 + pressure_scale * 0.03)
			if family == FAMILY_COUNTER:
				profile["edge"] = maxi(int(profile.get("edge", 0)), 1)
		"line":
			profile["focus_refund"] = maxf(float(profile.get("focus_refund", 0.0)), 0.24 + pressure_scale * 0.045)
			profile["dash_refund"] = maxf(float(profile.get("dash_refund", 0.0)), 0.18 + pressure_scale * 0.035)
			profile["guard_refund"] = maxf(float(profile.get("guard_refund", 0.0)), 0.18 + pressure_scale * 0.03)
			profile["edge"] = maxi(int(profile.get("edge", 0)), 1 if pressure_count >= 2 or family == FAMILY_COUNTER else int(profile.get("edge", 0)))
			if family == FAMILY_TEMPO:
				profile["combo_floor"] = maxi(int(profile.get("combo_floor", 0)), 2)
		"shadow":
			profile["backstep_refund"] = maxf(float(profile.get("backstep_refund", 0.0)), 0.24 + pressure_scale * 0.045)
			profile["vault_refund"] = maxf(float(profile.get("vault_refund", 0.0)), 0.22 + pressure_scale * 0.04)
			profile["feint_refund"] = maxf(float(profile.get("feint_refund", 0.0)), 0.22 + pressure_scale * 0.04)
			profile["momentum"] = maxi(int(profile.get("momentum", 0)), 1)
			if family == FAMILY_RELIEF:
				profile["cleanse_slow"] = true
	return profile


static func _pickup_tactical_family_weight(family: String, tag: String) -> int:
	if tag == "combo" and (family == FAMILY_TEMPO or family == FAMILY_COUNTER):
		return 7
	if tag == "line" and (family == FAMILY_COUNTER or family == FAMILY_TEMPO):
		return 7
	if tag == "shadow" and (family == FAMILY_RELIEF or family == FAMILY_TEMPO):
		return 7
	if family == FAMILY_SUSTAIN:
		return 3
	return 0


static func _pickup_tactical_item_weight(item_type: String, tag: String) -> int:
	match tag:
		"combo":
			if ["combo_orb", "echo_mark", "blade_oil", "keen_whetstone", "parry_bell", "mirage_fan"].has(item_type):
				return 8
		"line":
			if ["lance_charm", "line_sigil", "rail_spike", "sight_lens", "route_chalk", "focus", "prism_needle"].has(item_type):
				return 8
		"shadow":
			if ["smoke_bomb", "shadow_sash", "vault_emblem", "wind_pin", "mirage_fan", "parry_bell"].has(item_type):
				return 8
	return 0


static func _pickup_tactical_resonance_label(tag: String, family: String) -> String:
	match tag:
		"combo":
			return "Combo read" if family == FAMILY_TEMPO else "Combo answer"
		"line":
			return "Lane read" if family == FAMILY_TEMPO else "Lane answer"
		"shadow":
			return "Shadow route" if family == FAMILY_RELIEF else "Shadow answer"
	return "Tactical read"


static func _pickup_tactical_resonance_log(tag: String, family: String) -> String:
	match tag:
		"combo":
			return "The pickup reads nearby duel tempo and keeps your chain alive."
		"line":
			return "The pickup reads nearby sight lines and sharpens your next lane answer."
		"shadow":
			return "The pickup reads nearby shadow pressure and opens a cleaner escape beat."
	return "The pickup answers the nearby tactical pressure."


static func _apply_pickup_elite_resonance(profile: Dictionary, family: String, elite_trait_name: String, elite_pressure: int) -> Dictionary:
	if elite_pressure <= 0 or elite_trait_name == "":
		return profile
	profile["elite_pressure"] = elite_pressure
	profile["elite_trait"] = elite_trait_name
	profile["score"] = int(profile.get("score", 0)) + elite_pressure * 10
	profile["pulse_radius"] = maxi(int(profile.get("pulse_radius", 2)), 3 if elite_pressure >= 2 else 2)
	profile["spokes"] = maxi(int(profile.get("spokes", 4)), 6 + mini(elite_pressure, 2))
	profile["label"] = _pickup_elite_resonance_label(family, elite_trait_name)
	profile["log"] = _pickup_elite_resonance_log(family, elite_trait_name)
	match elite_trait_name:
		"bulwark":
			profile["guard_time"] = maxf(float(profile.get("guard_time", 0.0)), 0.26 + float(elite_pressure) * 0.05)
			profile["sunder_refund"] = maxf(float(profile.get("sunder_refund", 0.0)), 0.24 + float(elite_pressure) * 0.06)
			profile["edge"] = maxi(int(profile.get("edge", 0)), 1)
		"swift":
			profile["backstep_refund"] = maxf(float(profile.get("backstep_refund", 0.0)), 0.26 + float(elite_pressure) * 0.05)
			profile["vault_refund"] = maxf(float(profile.get("vault_refund", 0.0)), 0.22 + float(elite_pressure) * 0.05)
			profile["feint_refund"] = maxf(float(profile.get("feint_refund", 0.0)), 0.20 + float(elite_pressure) * 0.04)
			profile["momentum"] = maxi(int(profile.get("momentum", 0)), 1)
		"volatile":
			profile["dash_refund"] = maxf(float(profile.get("dash_refund", 0.0)), 0.24 + float(elite_pressure) * 0.05)
			profile["guard_time"] = maxf(float(profile.get("guard_time", 0.0)), 0.22 + float(elite_pressure) * 0.04)
			profile["crescent_refund"] = maxf(float(profile.get("crescent_refund", 0.0)), 0.18 + float(elite_pressure) * 0.04)
		"runebound":
			profile["rune_cleave_refund"] = maxf(float(profile.get("rune_cleave_refund", 0.0)), 0.28 + float(elite_pressure) * 0.07)
			profile["arc"] = maxi(int(profile.get("arc", 0)), 1)
			profile["focus_refund"] = maxf(float(profile.get("focus_refund", 0.0)), 0.18 + float(elite_pressure) * 0.04)
		"commander":
			profile["riposte_refund"] = maxf(float(profile.get("riposte_refund", 0.0)), 0.22 + float(elite_pressure) * 0.05)
			profile["focus_refund"] = maxf(float(profile.get("focus_refund", 0.0)), 0.16 + float(elite_pressure) * 0.04)
			profile["combo_floor"] = maxi(int(profile.get("combo_floor", 0)), 2)
			profile["combo_time"] = maxf(float(profile.get("combo_time", 0.0)), 1.55)
	return profile


static func _finalize_pickup_resonance(profile: Dictionary, family: String, elite_trait_name: String, elite_pressure: int, room_combo_profile: Dictionary, nearby_tactical_pressure: Dictionary = {}, item_type: String = "") -> Dictionary:
	var tuned_profile := _apply_pickup_elite_resonance(profile, family, elite_trait_name, elite_pressure)
	tuned_profile = _apply_pickup_combo_resonance(tuned_profile, family, room_combo_profile)
	return _apply_pickup_tactical_resonance(tuned_profile, family, item_type, nearby_tactical_pressure)


static func _apply_pickup_combo_resonance(profile: Dictionary, family: String, room_combo_profile: Dictionary) -> Dictionary:
	if room_combo_profile.is_empty() or not bool(room_combo_profile.get("active", false)):
		return profile
	var tag := str(room_combo_profile.get("dominant_tag", ""))
	if tag == "":
		return profile
	var secondary_tag := str(room_combo_profile.get("secondary_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if severity <= 1:
		return profile
	profile["combo_pressure_tag"] = tag
	profile["combo_secondary_tag"] = secondary_tag
	profile["combo_pressure_severity"] = severity
	profile["score"] = int(profile.get("score", 0)) + 6 + severity * 4
	profile["pulse_radius"] = maxi(int(profile.get("pulse_radius", 2)), 3 if severity >= 3 else 2)
	profile["spokes"] = maxi(int(profile.get("spokes", 4)), 5 + mini(severity, 3))
	profile["label"] = _pickup_combo_resonance_label(tag, family, secondary_tag)
	profile["log"] = _pickup_combo_resonance_log(tag, family, secondary_tag)
	match tag:
		"control":
			profile["guard_refund"] = maxf(float(profile.get("guard_refund", 0.0)), 0.24 + float(severity) * 0.035)
			profile["riposte_refund"] = maxf(float(profile.get("riposte_refund", 0.0)), 0.24)
			if family == FAMILY_COUNTER or family == FAMILY_RELIEF:
				profile["guard_time"] = maxf(float(profile.get("guard_time", 0.0)), 0.22 + float(severity) * 0.035)
		"lane":
			profile["focus_refund"] = maxf(float(profile.get("focus_refund", 0.0)), 0.24 + float(severity) * 0.035)
			profile["vault_refund"] = maxf(float(profile.get("vault_refund", 0.0)), 0.20)
			if family == FAMILY_TEMPO or family == FAMILY_COUNTER:
				profile["edge"] = maxi(int(profile.get("edge", 0)), 1 if severity >= 3 else 0)
		"zone":
			profile["dash_refund"] = maxf(float(profile.get("dash_refund", 0.0)), 0.24 + float(severity) * 0.025)
			profile["whirl_refund"] = maxf(float(profile.get("whirl_refund", 0.0)), 0.22)
			profile["guard_refund"] = maxf(float(profile.get("guard_refund", 0.0)), 0.18)
			if family == FAMILY_RELIEF:
				profile["cleanse_slow"] = true
				profile["soothe_burn"] = maxi(int(profile.get("soothe_burn", 0)), 1)
		"burst":
			profile["backstep_refund"] = maxf(float(profile.get("backstep_refund", 0.0)), 0.24 + float(severity) * 0.035)
			profile["vault_refund"] = maxf(float(profile.get("vault_refund", 0.0)), 0.22)
			profile["feint_refund"] = maxf(float(profile.get("feint_refund", 0.0)), 0.24)
			profile["momentum"] = maxi(int(profile.get("momentum", 0)), 1)
		"shield":
			profile["sunder_refund"] = maxf(float(profile.get("sunder_refund", 0.0)), 0.28)
			profile["rune_cleave_refund"] = maxf(float(profile.get("rune_cleave_refund", 0.0)), 0.20)
			profile["edge"] = maxi(int(profile.get("edge", 0)), 1)
		"support":
			profile["crescent_refund"] = maxf(float(profile.get("crescent_refund", 0.0)), 0.22)
			profile["rune_cleave_refund"] = maxf(float(profile.get("rune_cleave_refund", 0.0)), 0.18)
			profile["arc"] = maxi(int(profile.get("arc", 0)), 1 if severity >= 3 else 0)
		"ritual":
			profile["rune_cleave_refund"] = maxf(float(profile.get("rune_cleave_refund", 0.0)), 0.30)
			profile["crescent_refund"] = maxf(float(profile.get("crescent_refund", 0.0)), 0.20)
			profile["arc"] = maxi(int(profile.get("arc", 0)), 1)
	if secondary_tag != "":
		profile["combo_floor"] = maxi(int(profile.get("combo_floor", 0)), 2)
		profile["combo_time"] = maxf(float(profile.get("combo_time", 0.0)), 1.45)
	return profile


static func _pickup_combo_resonance_label(tag: String, family: String, secondary_tag: String) -> String:
	var suffix := "+" if secondary_tag != "" else ""
	match tag:
		"control":
			return "Control answer" + suffix
		"lane":
			return "Lane answer" + suffix
		"zone":
			return "Zone answer" + suffix
		"burst":
			return "Burst answer" + suffix
		"shield":
			return "Wall answer" + suffix
		"support":
			return "Support answer" + suffix
		"ritual":
			return "Rite answer" + suffix
	return family.capitalize() + " answer" + suffix


static func _pickup_combo_resonance_log(tag: String, family: String, secondary_tag: String) -> String:
	var blend_text := " and its secondary pressure" if secondary_tag != "" else ""
	match tag:
		"control":
			return "The pickup answers room control" + blend_text + ", tightening guard and counter timing."
		"lane":
			return "The pickup answers room lanes" + blend_text + ", sharpening Focus and movement lines."
		"zone":
			return "The pickup answers room hazards" + blend_text + ", opening a safer route through the floor."
		"burst":
			return "The pickup answers room burst pressure" + blend_text + ", freeing your footwork."
		"shield":
			return "The pickup answers the room's shield wall" + blend_text + ", priming a sunder route."
		"support":
			return "The pickup answers room support pressure" + blend_text + ", cutting the next tempo clean."
		"ritual":
			return "The pickup answers room rites" + blend_text + ", feeding Rune Cleave and Arc tempo."
	return "The pickup resonates with the room pressure."


static func _pickup_elite_resonance_label(family: String, elite_trait_name: String) -> String:
	match elite_trait_name:
		"bulwark":
			return "Bulwark answer"
		"swift":
			return "Swift answer"
		"volatile":
			return "Volatile answer"
		"runebound":
			return "Rune answer"
		"commander":
			return "Command answer"
	return family.capitalize() + " answer"


static func _pickup_elite_resonance_log(family: String, elite_trait_name: String) -> String:
	match elite_trait_name:
		"bulwark":
			return "The pickup braces against bulwark pressure and primes Sunder."
		"swift":
			return "The pickup catches swift pressure and frees your movement cuts."
		"volatile":
			return "The pickup cools volatile pressure and steadies your next guard beat."
		"runebound":
			return "The pickup answers runebound pressure and feeds Rune Cleave."
		"commander":
			return "The pickup cuts through command pressure and sharpens your counter tempo."
	return "The pickup resonates with elite pressure."


static func sparring_idol_profile(room_role: String, level_index: int) -> Dictionary:
	var in_dojo := room_role == "dojo"
	return {
		"score": 40 + level_index * 8 + (18 if in_dojo else 0),
		"combo_floor": 3 if in_dojo else 2,
		"combo_time": 1.9 if in_dojo else 1.6,
		"guard_refund": 0.80,
		"riposte_refund": 0.90 if in_dojo else 0.80,
		"sunder_refund": 0.90 if in_dojo else 0.80,
		"whirl_refund": 0.65 if in_dojo else 0.0,
		"crescent_refund": 0.65 if in_dojo else 0.0,
		"momentum": 2 if in_dojo else 1,
		"arc": 1,
		"edge": 1 if in_dojo else 0,
		"label": "Dojo drill" if in_dojo else "Practice",
		"log": "Dojo idol drills your full combo chain and sharpens Edge." if in_dojo else "Sparring idol primes your combo and steadies Guard/Riposte/Sunder.",
	}


static func sweep_seal_pickup_profile(room_role: String, level_index: int, nearby_combo_pressure: int = 0, nearby_line_pressure: int = 0, nearby_shadow_pressure: int = 0) -> Dictionary:
	var in_dojo := room_role == "dojo"
	var rhythm_pressure := nearby_combo_pressure > 0
	var line_pressure := nearby_line_pressure > 0
	var shadow_pressure := nearby_shadow_pressure > 0
	var contested := rhythm_pressure or line_pressure or shadow_pressure
	return {
		"score": 54 + level_index * 6 + nearby_combo_pressure * 8 + nearby_line_pressure * 7 + nearby_shadow_pressure * 6 + (16 if in_dojo else 0),
		"charges": 2 if in_dojo or (rhythm_pressure and line_pressure) else 1,
		"combo_floor": 3 if in_dojo or contested else 2,
		"combo_time": 1.95 if in_dojo else (1.78 if contested else 1.55),
		"edge": 1 if in_dojo or rhythm_pressure or line_pressure else 0,
		"momentum": 2 if contested else 1,
		"guard_refund": 0.34 if in_dojo or shadow_pressure else 0.22,
		"crescent_refund": 0.35 if in_dojo or rhythm_pressure else (0.26 if line_pressure else 0.18),
		"label": "Line sweep" if line_pressure else ("Shadow sweep" if shadow_pressure else ("Rhythm sweep" if rhythm_pressure else ("Dojo sweep" if in_dojo else "Sweep seal"))),
		"log": "Sweep seal reads the lane pressure and arms a finishing wave for rail/lance lines." if line_pressure else ("Sweep seal catches shadow footwork and steadies your guard." if shadow_pressure else ("Sweep seal catches combo pressure and turns the next finisher into a wider answer." if rhythm_pressure else ("Dojo sweep seal arms two finishing waves and sharpens Edge." if in_dojo else "Sweep seal arms your next finisher wave and steadies the combo chain."))),
	}


static func blade_oil_pickup_profile(room_role: String, nearby_enemies: int, active_intents: int, level_index: int, nearby_combo_pressure: int = 0, nearby_line_pressure: int = 0, nearby_shadow_pressure: int = 0) -> Dictionary:
	var in_ambush := room_role == "ambush"
	var in_armory := room_role == "armory" or room_role == "forge"
	var rhythm_pressure := nearby_combo_pressure > 0
	var line_pressure := nearby_line_pressure > 0
	var shadow_pressure := nearby_shadow_pressure > 0
	var pressure := active_intents >= 2 or nearby_enemies >= 3 or rhythm_pressure or line_pressure or shadow_pressure
	return {
		"score": 58 + level_index * 4 + nearby_enemies * 4 + active_intents * 8 + nearby_combo_pressure * 9 + nearby_line_pressure * 7 + nearby_shadow_pressure * 7 + (12 if in_ambush or in_armory else 0),
		"edge": 3 if pressure or in_armory else 2,
		"momentum": 2 if pressure or in_ambush else 1,
		"combo_floor": 3 if rhythm_pressure else (2 if pressure or in_ambush else 1),
		"combo_time": 1.90 if rhythm_pressure else (1.82 if pressure else 1.55),
		"feint_refund": 0.48 if shadow_pressure else (0.42 if in_ambush or pressure else 0.24),
		"riposte_refund": 0.42 if line_pressure else (0.34 if active_intents > 0 else 0.16),
		"crescent_refund": 0.34 if rhythm_pressure else (0.22 if in_armory else 0.0),
		"label": "Rhythm oil" if rhythm_pressure else ("Rail oil" if line_pressure else ("Shadow oil" if shadow_pressure else ("Ambush oil" if in_ambush else ("Armory oil" if in_armory else ("Pressure oil" if pressure else "Blade oil"))))),
		"log": "Blade oil finds the combo rhythm: your chain starts higher and Crescent recovers." if rhythm_pressure else ("Blade oil catches rail/lance pressure and sharpens Riposte." if line_pressure else ("Blade oil follows shadow footwork, filling Edge and cooling Feint." if shadow_pressure else ("Blade oil bites into the ambush rhythm: Edge is full and Feint recovers faster." if in_ambush else ("Blade oil is honed on the armory rack: Edge is full and Crescent recovers." if in_armory else ("Blade oil answers hostile intent, priming a sharper combo chain." if pressure else "Blade oil primes your combo and adds Edge charges."))))),
	}


static func keen_whetstone_pickup_profile(room_role: String, nearby_enemies: int, active_intents: int, level_index: int) -> Dictionary:
	var in_dojo := room_role == "dojo"
	var in_shrine := room_role == "shrine"
	var pressure := active_intents > 0 or nearby_enemies >= 2
	return {
		"score": 56 + level_index * 5 + nearby_enemies * 3 + active_intents * 9 + (14 if in_dojo or in_shrine else 0),
		"combo_floor": 3 if in_dojo or pressure else 2,
		"combo_time": 1.95 if in_dojo else (1.80 if pressure else 1.60),
		"edge": 2 if in_dojo else 1,
		"momentum": 2 if pressure else 1,
		"arc": 1 if in_shrine or active_intents >= 2 else 0,
		"sweep": 1 if in_dojo else 0,
		"sunder_refund": 0.42 if pressure else 0.22,
		"crescent_refund": 0.34 if in_dojo else 0.20,
		"whirl_refund": 0.32 if nearby_enemies >= 2 else 0.0,
		"label": "Dojo hone" if in_dojo else ("Shrine hone" if in_shrine else ("Intent hone" if pressure else "Keen hone")),
		"log": "Keen whetstone turns the dojo drill into a finishing wave." if in_dojo else ("Keen whetstone catches the shrine oath and stores Arc." if in_shrine else ("Keen whetstone reads hostile intent and readies a cleaner finisher." if pressure else "Keen whetstone hones your stance: the next hit can become a combo finisher.")),
	}


static func combo_orb_pickup_profile(room_role: String, nearby_enemies: int, active_intents: int, level_index: int, current_combo: int, max_combo: int, nearby_combo_pressure: int = 0) -> Dictionary:
	var in_dojo := room_role == "dojo"
	var in_command := room_role == "command" or room_role == "armory"
	var in_shrine := room_role == "shrine" or room_role == "forge"
	var rhythm_pressure := nearby_combo_pressure > 0
	var pressured := nearby_enemies >= 2 or active_intents > 0 or rhythm_pressure
	var combo_floor := mini(max_combo, maxi(current_combo + 1, 2))
	if in_dojo or rhythm_pressure or active_intents >= 2:
		combo_floor = mini(max_combo, maxi(combo_floor, max_combo - 1))
	return {
		"score": 54 + level_index * 5 + nearby_enemies * 4 + active_intents * 9 + nearby_combo_pressure * 8 + (14 if in_dojo or in_command else 0),
		"combo_floor": combo_floor,
		"combo_time": 1.92 if rhythm_pressure else (1.72 if pressured else 1.46),
		"momentum": 2 if pressured or in_command else 1,
		"edge": 1 if active_intents > 0 or rhythm_pressure or in_dojo or in_command else 0,
		"arc": 1 if in_shrine or active_intents >= 2 or nearby_combo_pressure >= 2 else 0,
		"whirl_refund": 0.34 if nearby_enemies >= 2 or in_dojo else 0.18,
		"crescent_refund": 0.32 if in_dojo or in_command else 0.18,
		"focus_refund": 0.26 if active_intents > 0 else 0.12,
		"backstep_refund": 0.36 if rhythm_pressure else 0.0,
		"riposte_refund": 0.38 if rhythm_pressure else 0.0,
		"feint_refund": 0.34 if rhythm_pressure else 0.0,
		"rune_cleave_refund": 0.20 if in_shrine else 0.0,
		"label": "Rhythm combo" if rhythm_pressure else ("Dojo combo" if in_dojo else ("Command combo" if in_command else ("Intent combo" if active_intents > 0 else "Combo Orb"))),
		"log": "Combo orb catches the duel rhythm and primes Backstep, Riposte, and Feint." if rhythm_pressure else ("Combo orb snaps the dojo drill forward and refunds Whirl/Crescent." if in_dojo else ("Combo orb answers command pressure with Momentum and Edge." if in_command else ("Combo orb catches hostile intent and extends your attack chain." if pressured else "Combo orb advances your attack chain and restores tempo."))),
	}


static func arc_prism_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, rune_pressure: bool, radius: int) -> Dictionary:
	if distance > radius:
		return {}
	var control_pressure := role == "runesmith" or role == "warder" or role == "timekeeper" or role == "oracle" or role == "hexbinder" or rune_pressure
	var focus_pressure := control_pressure or role == "caster" or role == "marksman" or role == "conductor" or has_active_intent
	return {
		"control_pressure": control_pressure,
		"focus_pressure": focus_pressure,
		"damage_bonus": (1 if control_pressure else 0) + (1 if has_active_intent and focus_pressure else 0),
		"ignored_armor": 1 if control_pressure or rune_pressure else 0,
		"move_cooldown": 0.50 if control_pressure else 0.36,
		"attack_cooldown": 0.64 if has_active_intent or control_pressure else 0.44,
		"label": "Rune prism" if rune_pressure else ("Arc break" if control_pressure else ("Intent prism" if has_active_intent else "Prism")),
	}


static func arc_prism_player_reward(hits: int, control_hits: int, interrupts: int, kills: int) -> Dictionary:
	if hits <= 0:
		return {
			"arc": 2,
			"momentum": 1,
			"combo_floor": 2,
			"combo_time": 1.50,
			"label": "Arc primed",
		}
	return {
		"arc": 2 + mini(control_hits, 1),
		"edge": 1 if control_hits > 0 or interrupts > 0 else 0,
		"momentum": 1 if hits >= 2 or kills > 0 else 0,
		"focus_refund": 0.40 + float(control_hits) * 0.10,
		"rune_cleave_refund": 0.34 + float(control_hits + interrupts) * 0.08,
		"combo_floor": 2,
		"combo_time": 1.65 + float(mini(hits, 3)) * 0.05,
		"score_bonus": control_hits * 22 + interrupts * 16 + kills * 24,
		"label": "Control prism" if control_hits > 0 else ("Intent prism" if interrupts > 0 else "Arc prism"),
	}


static func storm_glass_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, target_distance: int, has_conduit_windup: bool, has_active_intent: bool, radius: int) -> Dictionary:
	var storm_pressure := enemy_type == "storm_channeler"
	var stormcharged_pressure := elite_trait == "stormcharged"
	var shock_pressure := role == "conductor" or storm_pressure or stormcharged_pressure
	var near_enemy := distance <= radius
	var near_target := has_conduit_windup and target_distance <= radius + 1
	var extended_read := has_active_intent and shock_pressure and distance <= radius + 1
	if not shock_pressure or (not near_enemy and not near_target and not extended_read):
		return {}
	return {
		"storm_pressure": storm_pressure,
		"stormcharged_pressure": stormcharged_pressure,
		"shock_pressure": shock_pressure,
		"near_target": near_target,
		"damage_bonus": (3 if stormcharged_pressure else (2 if storm_pressure else 1)) + (1 if has_conduit_windup or has_active_intent else 0),
		"ignored_armor": 1 if stormcharged_pressure or storm_pressure or has_conduit_windup else 0,
		"move_cooldown": 0.96 if stormcharged_pressure else (0.88 if storm_pressure else 0.66),
		"attack_cooldown": 1.18 if stormcharged_pressure else (1.08 if storm_pressure or has_conduit_windup else 0.78),
		"label": "Stormcharge refracted" if stormcharged_pressure else ("Storm refracted" if storm_pressure else ("Conduit refracted" if has_conduit_windup else "Shock refracted")),
		"color": Color(0.84, 1.0, 1.0, 1.0) if stormcharged_pressure else (Color(0.72, 1.0, 1.0, 1.0) if storm_pressure else Color(0.64, 0.98, 1.0, 1.0)),
		"line_color": Color(0.86, 1.0, 1.0, 0.48) if stormcharged_pressure else (Color(0.76, 1.0, 1.0, 0.44) if storm_pressure else Color(0.54, 0.96, 1.0, 0.36)),
		"burst_color": Color(0.76, 1.0, 1.0, 0.52) if stormcharged_pressure else (Color(0.68, 1.0, 1.0, 0.46) if storm_pressure else Color(0.50, 0.96, 1.0, 0.34)),
	}


static func storm_glass_player_reward(shocks: int, conductors: int, storms: int, stormcharged: int, interrupts: int, hits: int, kills: int) -> Dictionary:
	var pressure := shocks + conductors + storms + stormcharged + interrupts + hits
	if pressure <= 0:
		return {
			"arc": 1,
			"combo_floor": 2,
			"combo_time": 1.45,
			"guard_refund": 0.24,
			"label": "Glass primed",
			"score_bonus": 0,
		}
	return {
		"arc": 1 + mini(storms + stormcharged + interrupts, 2) + (1 if shocks >= 2 else 0),
		"edge": 1 if stormcharged > 0 or storms > 0 or interrupts > 0 else 0,
		"momentum": 1 if shocks + hits >= 2 or kills > 0 else 0,
		"guard_time": 0.24 + float(mini(storms + stormcharged + interrupts, 3)) * 0.06,
		"guard_refund": 0.36 + float(interrupts) * 0.08,
		"riposte_refund": 0.38 + float(storms + stormcharged + interrupts) * 0.08,
		"focus_refund": 0.28 + float(hits) * 0.05,
		"rune_cleave_refund": 0.26 + float(shocks + storms + stormcharged) * 0.05,
		"combo_floor": 2 if pressure < 4 else 3,
		"combo_time": 1.60 + float(mini(pressure, 4)) * 0.05,
		"score_bonus": shocks * 16 + conductors * 18 + storms * 30 + stormcharged * 36 + interrupts * 22 + hits * 12 + kills * 24,
		"label": "Stormcharge tempo" if stormcharged > 0 else ("Storm tempo" if storms > 0 else ("Shock tempo" if shocks > 0 or conductors > 0 else "Arc tempo")),
	}


static func hourglass_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_time_windup: bool, radius: int) -> Dictionary:
	var clockwarden_pressure := enemy_type == "clockwarden"
	var crystal_pressure := enemy_type == "crystal_warden"
	var time_pressure := role == "timekeeper" or has_time_windup or clockwarden_pressure or crystal_pressure
	if distance > radius and not time_pressure:
		return {}
	return {
		"time_pressure": time_pressure,
		"clockwarden_pressure": clockwarden_pressure,
		"crystal_pressure": crystal_pressure,
		"damage_target": time_pressure or has_active_intent,
		"damage_bonus": (1 if role == "timekeeper" and has_active_intent else 0) + (1 if crystal_pressure and has_time_windup else 0),
		"move_cooldown": 0.82 if clockwarden_pressure or crystal_pressure else 0.74,
		"attack_cooldown": 1.02 if clockwarden_pressure or crystal_pressure else 0.94,
		"line_width": 6.0 if clockwarden_pressure or crystal_pressure else 5.0,
		"label": "Prism delayed" if crystal_pressure else ("Clock delayed" if clockwarden_pressure else "Delayed"),
		"text_color": Color(0.86, 1.0, 1.0, 1.0) if crystal_pressure else Color(0.96, 0.84, 1.0, 1.0),
		"line_color": Color(0.78, 1.0, 1.0, 0.38) if crystal_pressure else Color(0.94, 0.78, 1.0, 0.34),
		"burst_color": Color(0.72, 1.0, 1.0, 0.36) if crystal_pressure else Color(0.92, 0.76, 1.0, 0.34),
		"flash_color": Color(0.78, 1.0, 1.0, 1.0) if crystal_pressure else Color(0.94, 0.78, 1.0, 1.0),
	}


static func clock_key_enemy_profile(role: String, enemy_type: String, distance: int, has_time_windup: bool, radius: int) -> Dictionary:
	var clockwarden_pressure := enemy_type == "clockwarden"
	var crystal_pressure := enemy_type == "crystal_warden"
	var time_pressure := role == "timekeeper" or has_time_windup or clockwarden_pressure or crystal_pressure
	if distance > radius and not time_pressure:
		return {}
	return {
		"time_pressure": time_pressure,
		"clockwarden_pressure": clockwarden_pressure,
		"crystal_pressure": crystal_pressure,
		"damage_target": time_pressure,
		"damage_bonus": 2 if clockwarden_pressure else (1 if crystal_pressure or has_time_windup else 0),
		"move_cooldown": 0.92 if clockwarden_pressure or crystal_pressure else 0.86,
		"attack_cooldown": 1.12 if clockwarden_pressure or crystal_pressure else 1.02,
		"line_width": 7.0 if clockwarden_pressure or crystal_pressure else 6.0,
		"label": "Prism unlocked" if crystal_pressure else ("Clock unlocked" if clockwarden_pressure else "Unlocked"),
		"text_color": Color(0.86, 1.0, 1.0, 1.0) if crystal_pressure else Color(1.0, 0.88, 0.46, 1.0),
		"line_color": Color(0.78, 1.0, 1.0, 0.42) if crystal_pressure else Color(1.0, 0.80, 0.28, 0.38),
		"burst_color": Color(0.72, 1.0, 1.0, 0.40) if crystal_pressure else Color(1.0, 0.78, 0.28, 0.38),
		"flash_color": Color(0.78, 1.0, 1.0, 1.0) if crystal_pressure else Color(1.0, 0.84, 0.32, 1.0),
		"cross_color": Color(1.0, 0.92, 0.50, 0.24) if crystal_pressure else Color(0.70, 0.52, 1.0, 0.24),
	}


static func prism_needle_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, rune_pressure: bool, radius: int) -> Dictionary:
	var glass_mender_pressure := enemy_type == "glass_mender"
	var prism_jailer_pressure := enemy_type == "prism_jailer"
	var prism_lancer_pressure := enemy_type == "prism_lancer"
	var prism_pressure := enemy_type == "crystal_warden" or glass_mender_pressure or prism_jailer_pressure or prism_lancer_pressure
	var clock_pressure := role == "timekeeper" or enemy_type == "clockwarden"
	var control_pressure := prism_pressure or clock_pressure or role == "runesmith" or role == "oracle" or role == "hexbinder" or rune_pressure
	var extended_read := has_active_intent and control_pressure and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not control_pressure and not has_active_intent:
		return {}
	return {
		"prism_pressure": prism_pressure,
		"clock_pressure": clock_pressure,
		"control_pressure": control_pressure,
		"glass_mender_pressure": glass_mender_pressure,
		"prism_jailer_pressure": prism_jailer_pressure,
		"prism_lancer_pressure": prism_lancer_pressure,
		"damage_bonus": (2 if prism_pressure else (1 if clock_pressure or rune_pressure else 0)) + (1 if has_active_intent else 0),
		"ignored_armor": 1 if prism_pressure or rune_pressure else 0,
		"move_cooldown": 0.72 if prism_pressure or clock_pressure else 0.54,
		"attack_cooldown": 0.92 if has_active_intent or prism_pressure else 0.66,
		"label": "Glass pinned" if glass_mender_pressure else ("Jailer pinned" if prism_jailer_pressure else ("Prism lance pinned" if prism_lancer_pressure else ("Prism pinned" if prism_pressure else ("Clock pinned" if clock_pressure else ("Rune pinned" if rune_pressure or role == "runesmith" else "Intent pinned"))))),
	}


static func prism_needle_player_reward(affected: int, prism_hits: int, clock_hits: int, interrupts: int, kills: int) -> Dictionary:
	if affected <= 0:
		return {
			"guard_refund": 0.24,
			"riposte_refund": 0.24,
			"focus_refund": 0.18,
			"label": "Needle readied",
		}
	return {
		"guard_refund": 0.42 + float(interrupts + prism_hits) * 0.08,
		"riposte_refund": 0.40 + float(interrupts) * 0.08,
		"focus_refund": 0.30 + float(clock_hits + prism_hits) * 0.08,
		"rune_cleave_refund": 0.30 + float(affected) * 0.06,
		"arc": 1 if prism_hits > 0 or kills > 0 else 0,
		"edge": 1 if interrupts > 0 or prism_hits > 0 else 0,
		"momentum": 1 if affected >= 2 else 0,
		"score_bonus": affected * 16 + prism_hits * 30 + clock_hits * 20 + interrupts * 22 + kills * 26,
		"label": "Prism skewered" if prism_hits > 0 else ("Clock skewered" if clock_hits > 0 else "Needle counter"),
	}


static func lockbreaker_key_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, radius: int) -> Dictionary:
	var jailer_pressure := enemy_type == "prism_jailer"
	var bind_pressure := role == "binder" or role == "hexbinder" or jailer_pressure
	var control_pressure := bind_pressure or role == "timekeeper" or role == "oracle" or role == "runesmith" or enemy_type == "clockwarden" or enemy_type == "crystal_warden"
	var extended_read := has_active_intent and control_pressure and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not control_pressure and not has_active_intent:
		return {}
	return {
		"jailer_pressure": jailer_pressure,
		"bind_pressure": bind_pressure,
		"control_pressure": control_pressure,
		"damage_bonus": (2 if jailer_pressure else (1 if bind_pressure or has_active_intent else 0)),
		"ignored_armor": 1 if jailer_pressure or role == "binder" else 0,
		"move_cooldown": 0.84 if jailer_pressure else (0.68 if control_pressure else 0.54),
		"attack_cooldown": 1.04 if jailer_pressure or has_active_intent else 0.72,
		"label": "Lock broken" if jailer_pressure else ("Chain broken" if bind_pressure else ("Control cut" if control_pressure else "Intent keyed")),
	}


static func lockbreaker_key_player_reward(affected: int, jailers: int, binders: int, interrupts: int, kills: int) -> Dictionary:
	if affected <= 0:
		return {
			"guard_refund": 0.28,
			"rune_cleave_refund": 0.20,
			"label": "Key held",
		}
	var pressure := jailers * 2 + binders + interrupts + kills
	return {
		"guard_time": 0.28 + float(mini(jailers + interrupts, 3)) * 0.07,
		"guard_refund": 0.42 + float(jailers + interrupts) * 0.08,
		"rune_cleave_refund": 0.38 + float(affected + jailers) * 0.07,
		"sunder_refund": 0.24 + float(jailers + binders) * 0.06,
		"riposte_refund": 0.26 + float(interrupts) * 0.05,
		"arc": 1 if jailers > 0 or kills > 0 else 0,
		"edge": 1 if jailers > 0 or interrupts >= 2 else 0,
		"momentum": 1 if pressure >= 2 else 0,
		"score_bonus": jailers * 34 + binders * 18 + interrupts * 20 + kills * 28,
		"label": "Jailer unlocked" if jailers > 0 else ("Chains opened" if binders > 0 else "Key counter"),
	}


static func rift_clamp_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_rift_target: bool, radius: int) -> Dictionary:
	var harvester_pressure := enemy_type == "rift_harvester"
	var rift_pressure := role == "sapper" or harvester_pressure
	var extended_read := has_active_intent and rift_pressure and distance <= radius + 1
	if distance > radius and not extended_read and not has_rift_target:
		return {}
	if not rift_pressure and not has_active_intent and not has_rift_target:
		return {}
	return {
		"harvester_pressure": harvester_pressure,
		"rift_pressure": rift_pressure,
		"damage_bonus": (2 if harvester_pressure else (1 if rift_pressure or has_rift_target else 0)) + (1 if has_active_intent and rift_pressure else 0),
		"ignored_armor": 1 if harvester_pressure or has_rift_target else 0,
		"move_cooldown": 0.92 if harvester_pressure else (0.72 if rift_pressure else 0.54),
		"attack_cooldown": 1.12 if harvester_pressure or has_active_intent else 0.82,
		"label": "Harvest clamped" if harvester_pressure else ("Rift clamped" if rift_pressure else "Intent clamped"),
	}


static func rift_clamp_player_reward(sealed: int, affected: int, harvesters: int, interrupts: int, kills: int) -> Dictionary:
	if sealed + affected <= 0:
		return {
			"guard_refund": 0.30,
			"backstep_refund": 0.20,
			"label": "Clamp set",
		}
	var pressure := sealed + affected + harvesters * 2 + interrupts + kills
	return {
		"guard_time": 0.20 + float(mini(sealed + harvesters + interrupts, 4)) * 0.06,
		"guard_refund": 0.42 + float(sealed + harvesters + interrupts) * 0.06,
		"backstep_refund": 0.34 + float(sealed + affected) * 0.04,
		"sunder_refund": 0.28 + float(harvesters + interrupts) * 0.08,
		"riposte_refund": 0.20 + float(interrupts) * 0.05,
		"edge": 1 if harvesters > 0 or interrupts > 0 else 0,
		"momentum": 1 if pressure >= 3 else 0,
		"score_bonus": sealed * 18 + harvesters * 34 + interrupts * 16 + kills * 24,
		"label": "Harvest locked" if harvesters > 0 else ("Rifts clamped" if sealed > 0 else "Clamp counter"),
	}


static func route_chalk_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_lance_windup: bool, room_role: String, radius: int) -> Dictionary:
	var gate_lance_pressure := enemy_type == "gate_lancer"
	var prism_lance_pressure := enemy_type == "prism_lancer"
	var rail_pressure := enemy_type == "rail_duelist"
	var combo_pressure := enemy_type == "combo_wraith"
	var wind_pressure := role == "leaper" or enemy_type == "gale_harrier"
	var sight_pressure := enemy_type == "deadeye" or enemy_type == "line_watcher" or role == "marksman"
	var lane_pressure := role == "lancer" or role == "breaker" or enemy_type == "pike_captain" or gate_lance_pressure or prism_lance_pressure or rail_pressure or combo_pressure or wind_pressure or sight_pressure
	var route_room_pressure := room_role == "gallery" or room_role == "overlook" or room_role == "exit" or (combo_pressure and (room_role == "ambush" or room_role == "dojo")) or (wind_pressure and (room_role == "ambush" or room_role == "dojo"))
	var extended_read := (has_active_intent or has_lance_windup or gate_lance_pressure or combo_pressure or wind_pressure) and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not lane_pressure and not route_room_pressure and not has_active_intent:
		return {}
	return {
		"lane_pressure": lane_pressure,
		"gate_lance_pressure": gate_lance_pressure,
		"prism_lance_pressure": prism_lance_pressure,
		"rail_pressure": rail_pressure,
		"combo_pressure": combo_pressure,
		"wind_pressure": wind_pressure,
		"sight_pressure": sight_pressure,
		"route_room_pressure": route_room_pressure,
		"windup_pressure": has_active_intent or has_lance_windup,
		"move_cooldown": 0.82 if gate_lance_pressure else (0.78 if prism_lance_pressure or wind_pressure else (0.76 if combo_pressure else (0.70 if rail_pressure or sight_pressure else 0.58))),
		"attack_cooldown": 0.96 if gate_lance_pressure else (0.90 if combo_pressure else (0.86 if wind_pressure else (0.82 if has_active_intent or has_lance_windup else 0.66))),
		"line_color": Color(1.0, 0.78, 0.24, 0.38) if combo_pressure else (Color(0.66, 1.0, 0.92, 0.36) if wind_pressure else (Color(0.72, 1.0, 0.96, 0.36) if prism_lance_pressure else (Color(1.0, 0.88, 0.32, 0.36) if gate_lance_pressure else (Color(0.62, 1.0, 0.92, 0.32) if rail_pressure else Color(0.90, 1.0, 0.54, 0.30))))),
		"burst_color": Color(1.0, 0.72, 0.22, 0.36) if combo_pressure else (Color(0.58, 1.0, 0.86, 0.34) if wind_pressure else (Color(0.92, 0.78, 1.0, 0.32) if prism_lance_pressure else (Color(1.0, 0.84, 0.30, 0.34) if gate_lance_pressure else (Color(0.62, 1.0, 0.92, 0.30) if rail_pressure else Color(0.90, 1.0, 0.54, 0.26))))),
		"text_color": Color(1.0, 0.86, 0.36, 1.0) if combo_pressure else (Color(0.72, 1.0, 0.90, 1.0) if wind_pressure else (Color(0.78, 1.0, 0.96, 1.0) if prism_lance_pressure else (Color(1.0, 0.90, 0.42, 1.0) if gate_lance_pressure else (Color(0.70, 1.0, 0.94, 1.0) if rail_pressure else Color(0.92, 1.0, 0.58, 1.0))))),
		"label": "Gale routed" if enemy_type == "gale_harrier" else ("Leap routed" if wind_pressure else ("Combo routed" if combo_pressure else ("Prism rerouted" if prism_lance_pressure else ("Gate rerouted" if gate_lance_pressure else ("Rail rerouted" if rail_pressure else ("Sight chalked" if sight_pressure else ("Lane chalked" if lane_pressure else "Route held"))))))),
	}


static func route_chalk_player_reward(affected: int, lane_reads: int, gate_reads: int, rail_reads: int, interrupts: int, hazards: int, boss_reads: int = 0, combo_reads: int = 0, wind_reads: int = 0, prism_reads: int = 0, boss_deep_reads: int = 0) -> Dictionary:
	if affected + hazards <= 0:
		return {
			"momentum": 1,
			"dash_refund": 0.55,
			"backstep_refund": 0.65,
			"vault_refund": 0.65,
			"riposte_refund": 0.45,
			"guard_refund": 0.35,
			"label": "Route set",
		}
	var pressure := affected + hazards + interrupts + gate_reads * 2 + prism_reads * 2 + rail_reads + boss_reads * 2 + boss_deep_reads * 2 + combo_reads * 2 + wind_reads * 2
	return {
		"edge": 1 if affected > 0 or hazards > 0 or prism_reads > 0 else 0,
		"momentum": 2 if boss_deep_reads > 0 else (1 if affected >= 2 or interrupts > 0 or boss_reads > 0 or combo_reads > 0 or wind_reads > 0 or prism_reads > 0 else 0),
		"arc": 1 if gate_reads > 0 or prism_reads > 0 or rail_reads > 0 or boss_reads > 0 or combo_reads >= 2 or wind_reads >= 2 else 0,
		"dash_refund": 0.55 + float(mini(pressure, 3)) * 0.05,
		"backstep_refund": 0.65 + float(lane_reads + combo_reads + wind_reads + prism_reads) * 0.05,
		"vault_refund": 0.65 + float(gate_reads + prism_reads + rail_reads + boss_reads + wind_reads) * 0.08,
		"riposte_refund": 0.45 + float(interrupts + combo_reads + wind_reads + prism_reads) * 0.08,
		"guard_refund": 0.35 + float(hazards + interrupts + combo_reads + wind_reads) * 0.05,
		"focus_refund": 0.48 if boss_deep_reads > 0 else (0.42 if prism_reads > 0 else (0.26 if gate_reads > 0 or lane_reads >= 2 or combo_reads > 0 or wind_reads > 0 else 0.0)),
		"crescent_refund": 0.42 if boss_deep_reads > 0 else (0.30 if boss_reads > 0 else 0.0),
		"sunder_refund": 0.30 if boss_deep_reads > 0 else (0.22 if boss_reads > 0 and interrupts > 0 else 0.0),
		"rune_cleave_refund": 0.34 if boss_deep_reads > 0 and interrupts > 0 else (0.24 if boss_reads > 0 and interrupts > 0 else 0.0),
		"label": "Deep boss route" if boss_deep_reads > 0 else ("Boss route set" if boss_reads > 0 else ("Prism route set" if prism_reads > 0 else ("Wind route set" if wind_reads > 0 else ("Combo route set" if combo_reads > 0 else ("Gate route set" if gate_reads > 0 else ("Rail route set" if rail_reads > 0 else ("Lane route set" if lane_reads > 0 else "Route steadied"))))))),
	}


static func glass_prism_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_mender_windup: bool, support_armor: int, radius: int) -> Dictionary:
	var glass_pressure := enemy_type == "glass_mender"
	var support_pressure := glass_pressure or role == "mender" or role == "support"
	var prism_pressure := enemy_type == "crystal_warden" or enemy_type == "prism_jailer" or role == "timekeeper"
	var ward_pressure := role == "warder" or support_armor > 0
	var readable_pressure := support_pressure or prism_pressure or ward_pressure or has_active_intent
	var extended_glass_read := glass_pressure and distance <= radius + 1
	if distance > radius and not extended_glass_read:
		return {}
	if not readable_pressure:
		return {}
	return {
		"glass_pressure": glass_pressure,
		"support_pressure": support_pressure,
		"prism_pressure": prism_pressure,
		"ward_pressure": ward_pressure,
		"strip_support": support_armor > 0 or glass_pressure or has_mender_windup,
		"damage_bonus": (2 if glass_pressure else (1 if support_pressure or prism_pressure else 0)) + (1 if has_active_intent else 0),
		"ignored_armor": 1 if glass_pressure or support_armor > 0 else 0,
		"move_cooldown": 0.82 if glass_pressure else (0.66 if support_pressure or prism_pressure else 0.48),
		"attack_cooldown": 1.00 if has_active_intent or glass_pressure else 0.70,
		"label": "Glass refracted" if glass_pressure else ("Mend refracted" if support_pressure else ("Prism refracted" if prism_pressure else ("Ward refracted" if ward_pressure else "Intent refracted"))),
	}


static func glass_prism_player_reward(affected: int, glass_hits: int, support_hits: int, prism_hits: int, stripped: int, interrupts: int, kills: int) -> Dictionary:
	if affected <= 0:
		return {
			"guard_refund": 0.22,
			"feint_refund": 0.20,
			"rune_cleave_refund": 0.18,
			"label": "Prism held",
		}
	var pressure := glass_hits * 2 + support_hits + prism_hits + stripped + interrupts + kills
	return {
		"guard_refund": 0.34 + float(glass_hits + stripped + interrupts) * 0.08,
		"feint_refund": 0.34 + float(glass_hits + support_hits) * 0.08,
		"rune_cleave_refund": 0.30 + float(prism_hits + stripped + interrupts) * 0.07,
		"sunder_refund": 0.18 + float(stripped) * 0.08,
		"arc": 1 if glass_hits > 0 or prism_hits > 0 or kills > 0 else 0,
		"edge": 1 if interrupts > 0 or stripped > 0 else 0,
		"momentum": 1 if pressure >= 2 else 0,
		"score_bonus": glass_hits * 30 + support_hits * 16 + prism_hits * 18 + stripped * 16 + interrupts * 20 + kills * 28,
		"label": "Glass shattered" if glass_hits > 0 else ("Support refracted" if support_hits > 0 else ("Prism turned" if prism_hits > 0 else "Refraction")),
	}


static func shatter_orb_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, ward_windup: bool, support_armor: int, radius: int) -> Dictionary:
	var warder_pressure := role == "warder" and (distance <= radius + 1 or ward_windup)
	var shield_pressure := role == "sentinel" or role == "armored" or role == "heavy" or enemy_type == "shield_captain" or enemy_type == "ash_bulwark"
	var armor_pressure := support_armor > 0
	var in_radius := distance <= radius
	if not in_radius and not warder_pressure:
		return {}
	return {
		"warder_pressure": warder_pressure,
		"shield_pressure": shield_pressure,
		"armor_pressure": armor_pressure,
		"damage_bonus": 1 if warder_pressure or shield_pressure or armor_pressure else 0,
		"move_cooldown": 0.64 if warder_pressure or shield_pressure else 0.48,
		"attack_cooldown": 0.86 if has_active_intent or warder_pressure else 0.62,
		"label": "Ward shatter" if warder_pressure else ("Shield shatter" if shield_pressure else ("Armor shatter" if armor_pressure else "Shatter")),
	}


static func shatter_orb_player_reward(affected: int, stripped: int, interrupts: int, kills: int) -> Dictionary:
	if affected <= 0 and stripped <= 0 and interrupts <= 0:
		return {
			"barrier": 1,
			"guard_refund": 0.45,
			"label": "Barrier",
		}
	var pressure := affected + stripped + interrupts + kills
	return {
		"arc": 1,
		"edge": 1 if stripped > 0 or interrupts > 0 else 0,
		"momentum": 1 if pressure >= 3 or kills > 0 else 0,
		"guard_refund": 0.18 + float(stripped + interrupts) * 0.06,
		"sunder_refund": 0.20 + float(stripped) * 0.10,
		"score_bonus": affected * 18 + stripped * 24 + interrupts * 18 + kills * 26,
		"label": "Wards shattered" if stripped > 0 else ("Intent shattered" if interrupts > 0 else "Orb crack"),
	}


static func clock_key_player_reward(affected: int, wardens: int, crystals: int, interrupts: int) -> Dictionary:
	var pressure_bonus := mini(affected + interrupts, 3)
	var lock_reads := wardens + crystals
	return {
		"dash_refund": 0.55 + float(pressure_bonus) * 0.12,
		"guard_refund": 0.45 + float(lock_reads) * 0.12,
		"riposte_refund": 0.45 + float(interrupts) * 0.10,
		"sunder_refund": 0.25 + float(lock_reads) * 0.10,
		"rune_cleave_refund": 0.18 + float(crystals) * 0.10,
		"arc": 1 if affected > 0 else 0,
		"edge": 1 if lock_reads > 0 else 0,
		"momentum": 1 if affected <= 0 else mini(1 + lock_reads, 2),
		"label": "Prism unlocked" if crystals > 0 else ("Clock unlocked" if wardens > 0 else ("Unlocked" if affected > 0 else "Keyed")),
	}


static func iron_thorn_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, armor: int, support_armor: int, radius: int) -> Dictionary:
	var captain_pressure := enemy_type == "shield_captain"
	var ash_pressure := enemy_type == "ash_bulwark"
	var brace_pressure := role == "sentinel" or enemy_type == "thorn_sentinel" or captain_pressure or ash_pressure
	var armor_pressure := armor > 0 or support_armor > 0
	var windup_pressure := has_active_intent and distance <= radius + 1
	if distance > radius and not (brace_pressure and distance <= radius + 1) and not windup_pressure:
		return {}
	if not brace_pressure and not armor_pressure and not windup_pressure:
		return {}
	return {
		"brace_pressure": brace_pressure,
		"thorn_pressure": enemy_type == "thorn_sentinel",
		"captain_pressure": captain_pressure,
		"ash_pressure": ash_pressure,
		"armor_pressure": armor_pressure,
		"move_cooldown": 0.76 if ash_pressure else (0.70 if captain_pressure else (0.62 if brace_pressure else 0.46)),
		"attack_cooldown": 0.96 if ash_pressure else (0.90 if captain_pressure else (0.82 if brace_pressure or windup_pressure else 0.58)),
		"damage_bonus": (2 if enemy_type == "thorn_sentinel" or captain_pressure or ash_pressure else (1 if brace_pressure or armor_pressure else 0)) + (1 if has_active_intent else 0),
		"label": "Ash break" if ash_pressure else ("Captain break" if captain_pressure else ("Thorn break" if enemy_type == "thorn_sentinel" else ("Brace crack" if brace_pressure else "Iron check"))),
	}


static func iron_thorn_player_reward(affected: int, thorns: int, interrupts: int, stripped: int, kills: int) -> Dictionary:
	return {
		"guard_time": 0.30 + float(thorns) * 0.10,
		"guard_refund": 0.55 + float(interrupts + stripped) * 0.08,
		"sunder_refund": 0.42 + float(thorns) * 0.12,
		"rune_cleave_refund": 0.38 + float(affected) * 0.08,
		"edge": 1 if thorns > 0 or stripped > 0 else 0,
		"momentum": 1 if affected > 0 else 0,
		"score_bonus": thorns * 30 + stripped * 20 + affected * 16 + interrupts * 20 + kills * 28,
		"label": "Barbs turned" if thorns > 0 else ("Iron guard" if affected > 0 else "Iron held"),
	}


static func guard_lantern_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, radius: int) -> Dictionary:
	var charge_pressure := role == "charger"
	var sweep_pressure := role == "sweeper"
	var close_pressure := charge_pressure or sweep_pressure or role == "breaker" or role == "duelist" or role == "lancer" or role == "sentinel" or enemy_type == "shield_captain" or enemy_type == "thorn_sentinel"
	var control_pressure := role == "hexbinder" or role == "oracle" or role == "timekeeper" or role == "marksman" or role == "runesmith"
	var in_radius := distance <= radius
	var read_radius := distance <= radius + 1 and has_active_intent
	if not in_radius and not read_radius:
		return {}
	if not close_pressure and not control_pressure and not has_active_intent:
		return {}
	var guard_target := close_pressure or has_active_intent
	return {
		"close_pressure": close_pressure,
		"charge_pressure": charge_pressure,
		"sweep_pressure": sweep_pressure,
		"control_pressure": control_pressure,
		"guard_target": guard_target,
		"move_cooldown": 0.78 if charge_pressure else (0.72 if sweep_pressure else (0.66 if guard_target else 0.48)),
		"attack_cooldown": 1.00 if charge_pressure and has_active_intent else (0.94 if sweep_pressure and has_active_intent else (0.88 if has_active_intent else 0.68)),
		"damage_bonus": (2 if charge_pressure or sweep_pressure else (1 if close_pressure else 0)) + (1 if has_active_intent else 0),
		"flash_color": Color(1.0, 0.78, 0.34, 1.0) if charge_pressure or sweep_pressure else Color(0.70, 1.0, 0.92, 1.0),
		"line_color": Color(1.0, 0.72, 0.28, 0.38) if charge_pressure or sweep_pressure else Color(0.62, 1.0, 0.90, 0.34),
		"burst_color": Color(1.0, 0.68, 0.24, 0.38) if charge_pressure or sweep_pressure else Color(0.62, 1.0, 0.90, 0.36),
		"text_color": Color(1.0, 0.86, 0.42, 1.0) if charge_pressure or sweep_pressure else Color(0.72, 1.0, 0.94, 1.0),
		"label": "Charge guarded" if charge_pressure else ("Sweep guarded" if sweep_pressure else ("Guard read" if guard_target else "Lantern read")),
	}


static func guard_lantern_player_reward(affected: int, close_reads: int, control_reads: int, interrupts: int, kills: int, charge_reads: int = 0, sweep_reads: int = 0) -> Dictionary:
	var pressure := close_reads + control_reads + interrupts + charge_reads + sweep_reads
	return {
		"guard_time": 0.52 + float(mini(pressure, 4)) * 0.08,
		"guard_refund": 0.86 + float(interrupts + charge_reads + sweep_reads) * 0.08,
		"riposte_refund": 1.0,
		"edge": 1 if close_reads > 0 or interrupts > 0 or charge_reads > 0 or sweep_reads > 0 else 0,
		"arc": 1 if control_reads > 0 or kills > 0 else 0,
		"momentum": 1 if affected > 0 else 0,
		"barrier": 1 if affected <= 0 else 0,
		"label": "Charge guarded" if charge_reads > 0 else ("Sweep guarded" if sweep_reads > 0 else ("Guard lit" if affected > 0 else "Lantern held")),
	}


static func anchor_charm_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_bind_windup: bool, has_charge_windup: bool, radius: int) -> Dictionary:
	var binder_pressure := role == "binder" or has_bind_windup
	var charge_pressure := role == "charger" or has_charge_windup
	var lane_pressure := charge_pressure or enemy_type == "gate_lancer" or enemy_type == "rail_duelist" or role == "lancer" or role == "breaker"
	var in_anchor_range := distance <= radius + (1 if has_active_intent or has_charge_windup else 0)
	if not in_anchor_range:
		return {}
	if not binder_pressure and not lane_pressure and not has_active_intent:
		return {}
	var hard_lock := has_bind_windup or has_charge_windup or (has_active_intent and (binder_pressure or charge_pressure))
	return {
		"binder_pressure": binder_pressure,
		"charge_pressure": charge_pressure,
		"lane_pressure": lane_pressure,
		"hard_lock": hard_lock,
		"move_cooldown": 0.96 if charge_pressure and hard_lock else (0.82 if charge_pressure or binder_pressure else 0.62),
		"attack_cooldown": 1.12 if charge_pressure and hard_lock else (0.92 if charge_pressure or binder_pressure else 0.74),
		"damage_bonus": (2 if charge_pressure and hard_lock else (1 if charge_pressure or binder_pressure else 0)) + (1 if has_active_intent else 0),
		"flash_color": Color(1.0, 0.78, 0.34, 1.0) if charge_pressure else Color(0.72, 1.0, 0.94, 1.0),
		"line_color": Color(1.0, 0.72, 0.28, 0.38) if charge_pressure else Color(0.62, 1.0, 0.90, 0.36),
		"burst_color": Color(1.0, 0.66, 0.24, 0.40) if charge_pressure else Color(0.62, 1.0, 0.90, 0.34),
		"text_color": Color(1.0, 0.86, 0.42, 1.0) if charge_pressure else Color(0.72, 1.0, 0.94, 1.0),
		"label": "Charge anchored" if charge_pressure else ("Bind snapped" if binder_pressure else "Lane anchored"),
	}


static func anchor_charm_player_reward(affected: int, binders: int, charge_reads: int, interrupts: int, snares: int, kills: int) -> Dictionary:
	var pressure := binders + charge_reads + interrupts + snares
	return {
		"guard_time": 0.48 + float(mini(pressure, 4)) * 0.08,
		"guard_refund": 0.85 + float(interrupts + charge_reads) * 0.08,
		"backstep_refund": 0.66 + float(charge_reads) * 0.08,
		"vault_refund": 0.66 + float(charge_reads) * 0.08,
		"riposte_refund": 1.0,
		"edge": 1 if affected > 0 or charge_reads > 0 or snares > 0 else 0,
		"momentum": 1 if pressure > 0 else 0,
		"score_bonus": binders * 24 + charge_reads * 28 + interrupts * 18 + snares * 12 + kills * 30,
		"label": "Charge anchored" if charge_reads > 0 else ("Chainbreak" if binders > 0 or snares > 0 else "Braced"),
	}


static func parry_bell_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_shadow_windup: bool, radius: int) -> Dictionary:
	var mist_pressure := enemy_type == "mist_dancer"
	var combo_pressure := enemy_type == "combo_wraith"
	var shadow_pressure := role == "stalker" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or mist_pressure or combo_pressure or has_shadow_windup
	var charge_pressure := role == "charger"
	var sweep_pressure := role == "sweeper"
	var close_pressure := charge_pressure or sweep_pressure or role == "breaker" or role == "duelist" or role == "lancer" or role == "sentinel" or enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or combo_pressure or enemy_type == "dojo_adept"
	var lane_pressure := role == "lancer" or role == "breaker" or enemy_type == "pike_captain" or enemy_type == "gate_lancer" or enemy_type == "rail_duelist" or enemy_type == "line_watcher"
	var windup_read := has_active_intent and distance <= radius + 1
	var shadow_read := shadow_pressure and distance <= radius + (1 if has_active_intent or mist_pressure else 0)
	var in_radius := distance <= radius
	if not in_radius and not windup_read and not shadow_read:
		return {}
	if not close_pressure and not lane_pressure and not shadow_pressure and not has_active_intent:
		return {}

	var counter_pressure := has_active_intent or close_pressure or lane_pressure or shadow_pressure
	return {
		"in_radius": in_radius,
		"counter_pressure": counter_pressure,
		"close_pressure": close_pressure,
		"charge_pressure": charge_pressure,
		"sweep_pressure": sweep_pressure,
		"lane_pressure": lane_pressure,
		"shadow_pressure": shadow_pressure,
		"mist_pressure": mist_pressure,
		"combo_pressure": combo_pressure,
		"windup_pressure": has_active_intent or has_shadow_windup,
		"damage_allowed": counter_pressure,
		"damage_bonus": (2 if mist_pressure or combo_pressure or charge_pressure or sweep_pressure else (1 if lane_pressure or shadow_pressure or role == "breaker" else 0)) + (1 if has_active_intent else 0),
		"move_cooldown": 0.88 if charge_pressure else (0.84 if sweep_pressure else (0.82 if mist_pressure else (0.74 if shadow_pressure or lane_pressure else (0.64 if close_pressure else 0.56)))),
		"attack_cooldown": 1.02 if charge_pressure else (0.98 if sweep_pressure else (0.96 if mist_pressure or combo_pressure else (0.88 if shadow_pressure or lane_pressure or has_active_intent else 0.72))),
		"flash_color": Color(1.0, 0.78, 0.34, 1.0) if charge_pressure or sweep_pressure or combo_pressure else (Color(0.72, 1.0, 0.96, 1.0) if mist_pressure else (Color(0.86, 0.72, 1.0, 1.0) if shadow_pressure else (Color(1.0, 0.86, 0.36, 1.0) if lane_pressure else Color(0.76, 0.96, 1.0, 1.0)))),
		"burst_color": Color(1.0, 0.68, 0.24, 0.40) if charge_pressure or sweep_pressure or combo_pressure else (Color(0.72, 1.0, 0.96, 0.40) if mist_pressure else (Color(0.84, 0.62, 1.0, 0.34) if shadow_pressure else (Color(1.0, 0.84, 0.34, 0.34) if lane_pressure else Color(0.70, 0.94, 1.0, 0.34)))),
		"text_color": Color(1.0, 0.86, 0.42, 1.0) if charge_pressure or sweep_pressure or combo_pressure else (Color(0.80, 1.0, 0.96, 1.0) if mist_pressure else (Color(0.92, 0.80, 1.0, 1.0) if shadow_pressure else (Color(1.0, 0.90, 0.46, 1.0) if lane_pressure else Color(0.82, 0.98, 1.0, 1.0)))),
		"line_color": Color(1.0, 0.72, 0.28, 0.38) if charge_pressure or sweep_pressure or combo_pressure else (Color(0.72, 1.0, 0.96, 0.36) if mist_pressure else (Color(0.84, 0.62, 1.0, 0.32) if shadow_pressure else (Color(1.0, 0.82, 0.32, 0.30) if lane_pressure else Color(0.66, 0.94, 1.0, 0.34)))),
		"line_width": 6.2 if charge_pressure or sweep_pressure or combo_pressure else (5.8 if mist_pressure else (5.4 if shadow_pressure or lane_pressure else 5.0)),
		"label": "Combo parried" if combo_pressure else ("Charge parried" if charge_pressure else ("Sweep parried" if sweep_pressure else ("Mist parried" if mist_pressure else ("Shadow parried" if shadow_pressure else ("Line parried" if lane_pressure else ("Windup parried" if has_active_intent else "Parried")))))),
	}


static func parry_bell_player_reward(affected: int, close_reads: int, lane_reads: int, shadow_reads: int, mists: int, interrupts: int, kills: int, sweep_reads: int = 0, charge_reads: int = 0, combo_reads: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"guard_time": 0.48,
			"guard_refund": 0.75,
			"riposte_refund": 1.0,
			"momentum": 1,
			"label": "Bell ready",
		}
	var pressure := close_reads + lane_reads + shadow_reads + mists + interrupts + sweep_reads + charge_reads + combo_reads
	return {
		"guard_time": 0.54 + float(mini(pressure, 5)) * 0.07,
		"guard_refund": 0.82 + float(interrupts + sweep_reads + charge_reads + combo_reads) * 0.08,
		"riposte_refund": 1.0,
		"feint_refund": 0.16 + float(shadow_reads + mists + combo_reads) * 0.08,
		"backstep_refund": 0.12 + float(mists + combo_reads) * 0.10,
		"vault_refund": 0.10 + float(lane_reads) * 0.08,
		"edge": 1 if close_reads > 0 or lane_reads > 0 or shadow_reads > 0 or interrupts > 0 or sweep_reads > 0 or charge_reads > 0 or combo_reads > 0 else 0,
		"momentum": 1 if affected > 0 or kills > 0 else 0,
		"score_bonus": combo_reads * 28 + mists * 24 + sweep_reads * 18 + charge_reads * 18 + shadow_reads * 12 + lane_reads * 10 + interrupts * 10 + kills * 24,
		"label": "Combo parry" if combo_reads > 0 else ("Mist parry" if mists > 0 else ("Sweep parry" if sweep_reads > 0 else ("Charge parry" if charge_reads > 0 else ("Shadow parry" if shadow_reads > 0 else ("Line parry" if lane_reads > 0 else "Riposte ready"))))),
	}


static func purity_salt_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, has_active_intent: bool, has_spore_windup: bool, bloom_target_distance: int, radius: int, base_damage: int) -> Dictionary:
	var spore_pressure := role == "spore"
	var plague_pressure := enemy_type == "plague_bloom"
	var blight_pressure := elite_trait == "blightbound"
	var blooming_nearby := has_spore_windup and bloom_target_distance <= radius + 1
	var in_radius := distance <= radius
	if not spore_pressure and not blight_pressure and not blooming_nearby:
		return {}
	if not in_radius and not blooming_nearby:
		return {}

	var damage := base_damage
	if plague_pressure:
		damage += 1
	if blight_pressure:
		damage += 1
	var label := "Purified"
	var color := Color(0.86, 1.0, 0.48, 1.0)
	if blight_pressure:
		label = "Blight purged"
		color = Color(0.78, 1.0, 0.42, 1.0)
	elif plague_pressure:
		label = "Plague salted"
		color = Color(0.82, 1.0, 0.38, 1.0)
	return {
		"spore_pressure": spore_pressure,
		"plague_pressure": plague_pressure,
		"blight_pressure": blight_pressure,
		"windup_pressure": has_active_intent or has_spore_windup,
		"damage": damage,
		"move_cooldown": 0.94 if blight_pressure else (0.82 if plague_pressure else 0.72),
		"attack_cooldown": 1.08 if blight_pressure else (0.96 if plague_pressure or has_active_intent else 0.84),
		"label": label,
		"color": color,
		"line_color": Color(color.r, color.g, color.b, 0.34),
		"burst_color": Color(color.r, color.g, color.b, 0.40),
		"line_width": 6.0 if blight_pressure else 5.0,
	}


static func antidote_herb_player_reward(miasma: int, slow: int, burn: int) -> Dictionary:
	var relief := miasma + slow + burn
	if relief <= 0:
		return {
			"barrier": 1,
			"momentum": 1,
			"label": "Bolstered",
			"score_bonus": 0,
		}

	var deep_cleanse := miasma >= 2
	var mixed_affliction := slow > 0 and burn > 0
	return {
		"momentum": 1,
		"edge": 1 if deep_cleanse or mixed_affliction else 0,
		"guard_refund": 0.22 + float(miasma) * 0.04 + float(slow + burn) * 0.08,
		"score_bonus": miasma * 22 + slow * 14 + burn * 14 + (8 if deep_cleanse or mixed_affliction else 0),
		"label": "Deep cleanse" if deep_cleanse else ("Steady breath" if mixed_affliction else "Steady"),
	}


static func purity_salt_player_reward(miasma: int, spores: int, plague: int, blight: int, interrupts: int, kills: int) -> Dictionary:
	var pressure := miasma + spores + plague * 2 + blight * 2 + interrupts
	if pressure <= 0:
		return {
			"barrier": 1,
			"label": "Ward salt",
			"score_bonus": 0,
		}
	return {
		"momentum": 1,
		"arc": 1 if plague > 0 or blight > 0 else 0,
		"edge": 1 if blight > 0 or kills > 0 else 0,
		"guard_refund": 0.45 + float(blight) * 0.08,
		"whirl_refund": 0.18 + float(spores + plague + blight) * 0.05,
		"rune_cleave_refund": 0.18 + float(plague + blight) * 0.08,
		"score_bonus": miasma * 24 + spores * 18 + plague * 28 + blight * 34 + interrupts * 22 + kills * 30,
		"label": "Blight purged" if blight > 0 else ("Plague salted" if plague > 0 else "Purity turn"),
	}


static func frost_vial_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, has_active_intent: bool, radius: int) -> Dictionary:
	if distance > radius:
		return {}
	var archfire_pressure := enemy_type == "ember_archon"
	var cinder_pressure := enemy_type == "cinder_bastion"
	var ash_pressure := enemy_type == "ash_bulwark"
	var volatile_pressure := elite_trait == "volatile"
	var fire_pressure := role == "igniter" or archfire_pressure or cinder_pressure or ash_pressure or volatile_pressure
	var heavy_fire_pressure := archfire_pressure or cinder_pressure or ash_pressure or volatile_pressure
	return {
		"archfire_pressure": archfire_pressure or cinder_pressure,
		"ash_pressure": ash_pressure,
		"volatile_pressure": volatile_pressure,
		"fire_pressure": fire_pressure,
		"move_cooldown": 1.02 if volatile_pressure else (0.92 if heavy_fire_pressure else (0.70 if fire_pressure else 0.62)),
		"attack_cooldown": 1.26 if volatile_pressure else (1.18 if heavy_fire_pressure else (0.88 if fire_pressure or has_active_intent else 0.72)),
		"label": "Volatile iced" if volatile_pressure else ("Ash cooled" if ash_pressure else ("Cinder iced" if cinder_pressure else ("Archfire iced" if archfire_pressure else ("Fire chilled" if fire_pressure else "Chill")))),
		"color": Color(0.82, 1.0, 1.0, 1.0) if volatile_pressure else (Color(0.72, 0.98, 1.0, 1.0) if heavy_fire_pressure else Color(0.68, 0.96, 1.0, 1.0)),
		"burst_color": Color(0.62, 1.0, 1.0, 0.46) if volatile_pressure else (Color(0.56, 0.94, 1.0, 0.42) if heavy_fire_pressure else Color(0.52, 0.92, 1.0, 0.34)),
	}


static func frost_vial_player_reward(fires: int, snares: int, miasma: int, enemies: int, archons: int, ashes: int, volatile: int, interrupts: int) -> Dictionary:
	var pressure := fires + snares + miasma + enemies + archons * 2 + ashes * 2 + volatile * 2 + interrupts
	if pressure <= 0:
		return {
			"barrier": 1,
			"label": "Barrier",
			"score_bonus": 0,
		}
	return {
		"momentum": 1 if fires + snares + miasma > 0 or enemies >= 2 else 0,
		"edge": 1 if ashes > 0 or volatile > 0 else 0,
		"arc": 1 if archons > 0 or volatile > 0 else 0,
		"guard_refund": 0.18 + float(interrupts + ashes + volatile) * 0.05,
		"backstep_refund": 0.14 + float(snares + volatile) * 0.05,
		"score_bonus": fires * 18 + snares * 16 + miasma * 16 + enemies * 14 + archons * 22 + ashes * 20 + volatile * 24 + interrupts * 18,
		"label": "Volatile iced" if volatile > 0 else ("Ash cooled" if ashes > 0 else ("Archfire iced" if archons > 0 else ("Frost vial" if enemies > 0 else "Frost clear"))),
	}


static func thaw_charm_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, snare_target_distance: int, bind_target_distance: int, has_snare_windup: bool, has_bind_windup: bool, radius: int) -> Dictionary:
	var frostbinder_pressure := enemy_type == "frostbinder"
	var trapper_pressure := role == "trapper" or frostbinder_pressure
	var binder_pressure := role == "binder"
	var frostbound_pressure := elite_trait == "frostbound"
	var near_enemy := distance <= radius
	var near_snare_target := has_snare_windup and snare_target_distance <= radius + 1
	var near_bind_target := has_bind_windup and bind_target_distance <= radius + 1
	var thaw_pressure := frostbinder_pressure or trapper_pressure or binder_pressure or frostbound_pressure or has_snare_windup or has_bind_windup
	if not thaw_pressure or (not near_enemy and not near_snare_target and not near_bind_target):
		return {}
	return {
		"frostbinder_pressure": frostbinder_pressure,
		"trapper_pressure": trapper_pressure,
		"binder_pressure": binder_pressure,
		"frostbound_pressure": frostbound_pressure,
		"snare_pressure": has_snare_windup or trapper_pressure,
		"bind_pressure": has_bind_windup or binder_pressure,
		"near_enemy": near_enemy,
		"near_snare_target": near_snare_target,
		"near_bind_target": near_bind_target,
		"move_cooldown": 1.02 if frostbound_pressure else (0.86 if frostbinder_pressure or binder_pressure else 0.76),
		"attack_cooldown": 1.18 if frostbound_pressure else (1.02 if frostbinder_pressure or binder_pressure else 0.96),
		"label": "Frostbound thawed" if frostbound_pressure else ("Bind thawed" if binder_pressure or has_bind_windup else ("Frost thawed" if frostbinder_pressure else "Snare thawed")),
		"color": Color(1.0, 0.92, 0.54, 1.0) if frostbound_pressure else Color(1.0, 0.88, 0.46, 1.0),
		"line_color": Color(1.0, 0.88, 0.46, 0.36) if frostbound_pressure else Color(1.0, 0.86, 0.42, 0.30),
		"burst_color": Color(1.0, 0.90, 0.50, 0.40) if frostbound_pressure else Color(1.0, 0.88, 0.46, 0.34),
	}


static func thaw_charm_player_reward(snares: int, frostbinders: int, binders: int, frostbound: int, interrupts: int, slow_clear: int) -> Dictionary:
	var pressure := snares + frostbinders + binders + frostbound * 2 + interrupts + slow_clear
	if pressure <= 0:
		return {
			"barrier": 1,
			"dash_refund": 0.35,
			"backstep_refund": 0.45,
			"vault_refund": 0.45,
			"feint_refund": 0.45,
			"label": "Warmth",
			"score_bonus": 0,
		}
	return {
		"momentum": 1,
		"edge": 1 if frostbound > 0 or binders > 0 else 0,
		"dash_refund": 0.35 + float(snares + slow_clear) * 0.04,
		"backstep_refund": 0.45 + float(frostbound + frostbinders) * 0.08,
		"vault_refund": 0.45 + float(binders + interrupts) * 0.06,
		"feint_refund": 0.45 + float(interrupts) * 0.06,
		"crescent_refund": 0.12 if frostbound > 0 else 0.0,
		"rune_cleave_refund": 0.10 if frostbound > 0 or binders > 0 else 0.0,
		"guard_refund": 0.16 + float(frostbound + binders) * 0.05,
		"score_bonus": snares * 18 + frostbinders * 26 + binders * 22 + frostbound * 32 + interrupts * 22 + slow_clear * 18,
		"label": "Frostbound thawed" if frostbound > 0 else ("Bind thawed" if binders > 0 else ("Thawed footing" if snares > 0 or slow_clear > 0 else "Thaw charm")),
	}


static func rain_charm_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, target_distance: int, has_ignite_windup: bool, radius: int) -> Dictionary:
	var archfire_pressure := enemy_type == "ember_archon"
	var cinder_pressure := enemy_type == "cinder_bastion"
	var ash_pressure := enemy_type == "ash_bulwark"
	var volatile_pressure := elite_trait == "volatile"
	var fire_pressure := role == "igniter" or archfire_pressure or cinder_pressure or ash_pressure or volatile_pressure
	var heavy_fire_pressure := archfire_pressure or cinder_pressure or ash_pressure or volatile_pressure
	var near_enemy := distance <= radius
	var near_target := has_ignite_windup and target_distance <= radius + 1
	if not fire_pressure or (not near_enemy and not near_target):
		return {}
	return {
		"archfire_pressure": archfire_pressure or cinder_pressure,
		"ash_pressure": ash_pressure,
		"volatile_pressure": volatile_pressure,
		"near_enemy": near_enemy,
		"near_target": near_target,
		"move_cooldown": 1.02 if heavy_fire_pressure else 0.82,
		"attack_cooldown": 1.34 if heavy_fire_pressure else 1.02,
		"label": "Volatile cooled" if volatile_pressure else ("Ash quenched" if ash_pressure else ("Cinder out" if cinder_pressure else ("Archfire out" if archfire_pressure else "Doused"))),
		"color": Color(0.82, 1.0, 1.0, 1.0) if volatile_pressure else (Color(0.72, 0.98, 1.0, 1.0) if heavy_fire_pressure else Color(0.62, 0.96, 1.0, 1.0)),
		"line_color": Color(0.72, 1.0, 1.0, 0.42) if volatile_pressure else (Color(0.62, 0.96, 1.0, 0.38) if heavy_fire_pressure else Color(0.46, 0.90, 1.0, 0.32)),
		"burst_color": Color(0.62, 1.0, 1.0, 0.48) if volatile_pressure else (Color(0.50, 0.92, 1.0, 0.44) if heavy_fire_pressure else Color(0.42, 0.88, 1.0, 0.36)),
	}


static func rain_charm_player_reward(fires: int, igniters: int, archons: int, ashes: int, volatile: int, interrupts: int, burn: int) -> Dictionary:
	var pressure := fires + igniters + archons * 2 + ashes * 2 + volatile * 2 + interrupts + burn
	if pressure <= 0:
		return {
			"barrier": 1,
			"guard_refund": 0.45,
			"label": "Barrier",
			"score_bonus": 0,
		}

	var heavy_cool := archons + ashes + volatile
	return {
		"momentum": 1,
		"edge": 1 if volatile > 0 or ashes > 0 else 0,
		"guard_refund": 0.65 + float(archons) * 0.12 + float(ashes) * 0.10 + float(volatile) * 0.10 + float(interrupts) * 0.04,
		"score_bonus": fires * 20 + igniters * 16 + archons * 24 + ashes * 24 + volatile * 26 + interrupts * 22 + burn * 12,
		"label": "Volatile cooled" if volatile > 0 else ("Ash quenched" if ashes > 0 else ("Archfire checked" if archons > 0 else ("Rainfall" if fires > 0 or burn > 0 else ("Fire checked" if igniters > 0 else "Rainfall")))),
		"shake_strength": 1.18 if heavy_cool > 0 else 1.05,
	}


static func grounding_rod_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, target_distance: int, has_conduit_windup: bool, radius: int) -> Dictionary:
	var storm_pressure := enemy_type == "storm_channeler"
	var stormcharged_pressure := elite_trait == "stormcharged"
	var shock_pressure := role == "conductor" or storm_pressure or stormcharged_pressure
	var near_enemy := distance <= radius
	var near_target := has_conduit_windup and target_distance <= radius + 1
	if not shock_pressure or (not near_enemy and not near_target):
		return {}
	return {
		"storm_pressure": storm_pressure,
		"stormcharged_pressure": stormcharged_pressure,
		"near_enemy": near_enemy,
		"near_target": near_target,
		"move_cooldown": 1.08 if stormcharged_pressure else (1.00 if storm_pressure else 0.76),
		"attack_cooldown": 1.42 if stormcharged_pressure else (1.32 if storm_pressure else 0.96),
		"label": "Stormcharge grounded" if stormcharged_pressure else ("Storm grounded" if storm_pressure else "Conduit grounded"),
		"color": Color(0.92, 1.0, 1.0, 1.0) if stormcharged_pressure else (Color(0.82, 1.0, 1.0, 1.0) if storm_pressure else Color(0.72, 1.0, 1.0, 1.0)),
		"line_color": Color(0.86, 1.0, 1.0, 0.44) if stormcharged_pressure else (Color(0.72, 1.0, 1.0, 0.40) if storm_pressure else Color(0.54, 0.96, 1.0, 0.32)),
		"burst_color": Color(0.72, 1.0, 1.0, 0.50) if stormcharged_pressure else (Color(0.62, 1.0, 1.0, 0.46) if storm_pressure else Color(0.50, 0.96, 1.0, 0.36)),
	}


static func grounding_rod_player_reward(shocks: int, conductors: int, storms: int, stormcharged: int, interrupts: int) -> Dictionary:
	var pressure := shocks + conductors + storms * 2 + stormcharged * 2 + interrupts
	if pressure <= 0:
		return {
			"barrier": 1,
			"arc": 1,
			"label": "Grounded",
			"score_bonus": 0,
		}
	return {
		"arc": 1 if storms > 0 or stormcharged > 0 or interrupts > 0 else 0,
		"edge": 1 if stormcharged > 0 else 0,
		"momentum": 1 if shocks >= 2 or conductors + storms + stormcharged >= 2 else 0,
		"guard_refund": 0.18 + float(interrupts + stormcharged) * 0.06,
		"score_bonus": shocks * 22 + conductors * 16 + storms * 26 + stormcharged * 34 + interrupts * 20,
		"label": "Stormcharge grounded" if stormcharged > 0 else ("Storm grounded" if storms > 0 else "Conduit grounded"),
	}


static func bastion_chisel_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, armor: int, support_armor: int, radius: int) -> Dictionary:
	var captain_pressure := enemy_type == "shield_captain"
	var ash_pressure := enemy_type == "ash_bulwark"
	var brace_pressure := role == "sentinel" or enemy_type == "thorn_sentinel" or captain_pressure or ash_pressure
	var ward_pressure := role == "warder" or support_armor > 0
	var command_pressure := role == "herald" or enemy_type == "standard_bearer" or enemy_type == "war_drummer"
	var time_pressure := role == "timekeeper" or enemy_type == "clockwarden"
	var armor_pressure := armor > 0 or support_armor > 0
	var bastion_pressure := brace_pressure or ward_pressure or command_pressure or time_pressure
	var extended_read := bastion_pressure and has_active_intent and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not bastion_pressure and not armor_pressure and not has_active_intent:
		return {}
	return {
		"brace_pressure": brace_pressure,
		"captain_pressure": captain_pressure,
		"ash_pressure": ash_pressure,
		"ward_pressure": ward_pressure,
		"command_pressure": command_pressure,
		"time_pressure": time_pressure,
		"armor_pressure": armor_pressure,
		"move_cooldown": 0.78 if ash_pressure else (0.74 if captain_pressure else (0.64 if brace_pressure or ward_pressure else 0.46)),
		"attack_cooldown": 0.98 if ash_pressure else (0.92 if captain_pressure else (0.84 if has_active_intent or command_pressure or time_pressure else 0.60)),
		"damage_bonus": (2 if captain_pressure or ash_pressure else (1 if brace_pressure or ward_pressure else 0)) + (1 if command_pressure or time_pressure else 0) + (1 if has_active_intent else 0),
		"label": "Ash split" if ash_pressure else ("Captain split" if captain_pressure else ("Brace split" if brace_pressure else ("Ward cut" if ward_pressure else ("Command cut" if command_pressure else ("Clock split" if time_pressure else "Chiseled"))))),
	}


static func bastion_chisel_player_reward(affected: int, brace_hits: int, ward_hits: int, command_hits: int, time_hits: int, interrupts: int, stripped: int, kills: int) -> Dictionary:
	var shield_reads := brace_hits + ward_hits
	var control_reads := command_hits + time_hits
	return {
		"guard_time": 0.34 + float(shield_reads) * 0.06,
		"guard_refund": 0.62 + float(interrupts + stripped) * 0.07,
		"riposte_refund": 0.45 + float(control_reads) * 0.05,
		"sunder_refund": 0.54 + float(shield_reads) * 0.08,
		"rune_cleave_refund": 0.46 + float(affected) * 0.06,
		"edge": 1 if shield_reads > 0 or stripped > 0 else 0,
		"arc": 1 if time_hits > 0 or command_hits > 0 else 0,
		"momentum": 1 if affected > 1 else 0,
		"score_bonus": brace_hits * 24 + ward_hits * 22 + command_hits * 24 + time_hits * 24 + interrupts * 22 + kills * 30,
		"label": "Bastion split" if affected > 0 else "Chisel held",
	}


static func sunder_glyph_enemy_profile(role: String, distance: int, has_rune_windup: bool, rune_protected: bool, support_armor: int, radius: int) -> Dictionary:
	var in_radius := distance <= radius
	var rune_pressure := distance <= radius + 1 and (role == "runesmith" or has_rune_windup or rune_protected)
	var temporary_warded := support_armor > 0 and distance <= radius + 1
	if not in_radius and not rune_pressure and not temporary_warded:
		return {}
	return {
		"rune_pressure": rune_pressure,
		"temporary_warded": temporary_warded,
		"damage_bonus": 1 if rune_pressure or temporary_warded else 0,
		"label": "Rune sunder" if rune_pressure else ("Ward sunder" if temporary_warded else "Sunder"),
	}


static func sunder_glyph_player_reward(purified: int, stripped: int, interrupts: int, hits: int) -> Dictionary:
	var pressure := purified + stripped + interrupts + hits
	return {
		"edge": 1 + (1 if pressure <= 0 else 0),
		"momentum": 1,
		"score_bonus": purified * 34 + stripped * 20 + interrupts * 20 + hits * 16,
		"label": "T ready" if pressure > 0 else "Edge",
	}


static func seal_charm_enemy_profile(role: String, distance: int, ward_windup: bool, rune_protected: bool, support_armor: int, radius: int) -> Dictionary:
	var in_radius := distance <= radius
	var warder_pressure := role == "warder" and (in_radius or ward_windup)
	var temporary_warded := support_armor > 0 and distance <= radius + 1
	var rune_read := rune_protected and distance <= radius + 1
	if not in_radius and not warder_pressure and not temporary_warded and not rune_read:
		return {}
	var breaks_protection := rune_protected or warder_pressure or temporary_warded
	return {
		"rune_pressure": rune_protected,
		"warder_pressure": warder_pressure,
		"temporary_warded": temporary_warded,
		"breaks_protection": breaks_protection,
		"move_cooldown": 0.56 if breaks_protection else 0.48,
		"attack_cooldown": 0.74 if breaks_protection else 0.62,
		"label": "Rune sealed" if rune_protected else ("Ward sealed" if warder_pressure or temporary_warded else "Seal"),
	}


static func seal_charm_player_reward(purified: int, stripped: int, interrupts: int, hits: int) -> Dictionary:
	var pressure := purified + stripped + interrupts + hits
	return {
		"barrier": 1,
		"momentum": 1 if pressure <= 0 else 0,
		"guard_time_scale": 0.72 if pressure > 0 else 0.0,
		"guard_refund": 0.70 if pressure > 0 else 0.0,
		"score_bonus": purified * 42 + stripped * 24 + interrupts * 20 + hits * 18,
		"label": "Ward +1" if pressure > 0 else "Barrier",
	}


static func oath_lens_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_oracle_windup: bool, oracle_target_distance: int, radius: int) -> Dictionary:
	var archon_pressure := enemy_type == "oath_archon"
	var oracle_pressure := (role == "oracle" or archon_pressure) and (distance <= radius + 1 or has_oracle_windup or oracle_target_distance <= radius + 1)
	var control_pressure := has_active_intent and distance <= radius and OATH_LENS_CONTROL_ROLES.has(role)
	if distance > radius and not oracle_pressure and not control_pressure:
		return {}
	return {
		"oracle_pressure": oracle_pressure,
		"archon_pressure": archon_pressure,
		"control_pressure": control_pressure,
		"move_cooldown": 0.78 if archon_pressure else 0.66,
		"attack_cooldown": 1.02 if archon_pressure else 0.86,
		"damage_bonus": (2 if archon_pressure else (1 if role == "oracle" and has_active_intent else 0)),
		"label": "Archon unsworn" if archon_pressure else ("Unsworn" if oracle_pressure else "Refracted"),
		"color": Color(1.0, 0.86, 0.46, 1.0) if archon_pressure else Color(0.92, 0.78, 1.0, 1.0),
		"line_color": Color(1.0, 0.82, 0.34, 0.40) if archon_pressure else Color(0.90, 0.68, 1.0, 0.34),
		"burst_color": Color(1.0, 0.86, 0.42, 0.38) if archon_pressure else Color(0.92, 0.72, 1.0, 0.34),
		"cross_color": Color(0.62, 1.0, 0.86, 0.24) if archon_pressure else Color(1.0, 0.86, 0.42, 0.22),
		"line_width": 6.2 if archon_pressure else 5.0,
	}


static func oath_lens_player_reward(affected: int, oracles: int = 0, archons: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"barrier": 1,
			"momentum": 1,
			"label": "Lens held",
		}
	return {
		"riposte_ready": true,
		"focus_refund": 0.45 + float(archons) * 0.12,
		"crescent_refund": 0.45 + float(oracles + archons) * 0.08,
		"guard_refund": 0.55 + float(archons) * 0.10,
		"arc": 1 + mini(archons, 1),
		"edge": 1 if archons > 0 else 0,
		"momentum": 1 + mini(archons, 1),
		"label": "Archon unsworn" if archons > 0 else "Oath refracted",
	}


static func aegis_shard_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_siphon_windup: bool, radius: int) -> Dictionary:
	var siphon_pressure := role == "siphoner" or enemy_type == "siphoner" or has_siphon_windup
	var harvester_pressure := enemy_type == "rift_harvester"
	var archon_pressure := enemy_type == "oath_archon"
	var resource_pressure := siphon_pressure or harvester_pressure or archon_pressure
	var extended_read := resource_pressure and (has_active_intent or has_siphon_windup) and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not resource_pressure and not has_active_intent:
		return {}

	var color := Color(0.88, 1.0, 0.58, 1.0)
	var label := "Aegis"
	if harvester_pressure:
		color = Color(1.0, 0.74, 0.36, 1.0)
		label = "Rift warded"
	elif archon_pressure:
		color = Color(1.0, 0.88, 0.46, 1.0)
		label = "Oath warded"
	elif siphon_pressure:
		color = Color(0.88, 1.0, 0.46, 1.0)
		label = "Siphon warded"
	return {
		"resource_pressure": resource_pressure,
		"siphon_pressure": siphon_pressure,
		"harvester_pressure": harvester_pressure,
		"archon_pressure": archon_pressure,
		"windup_pressure": has_active_intent or has_siphon_windup,
		"damage_allowed": resource_pressure,
		"damage_bonus": (2 if harvester_pressure or archon_pressure else (1 if siphon_pressure else 0)) + (1 if has_siphon_windup else 0),
		"move_cooldown": 0.86 if harvester_pressure or archon_pressure else (0.74 if siphon_pressure else 0.58),
		"attack_cooldown": 1.02 if harvester_pressure or archon_pressure else (0.88 if siphon_pressure or has_active_intent else 0.72),
		"flash_color": color,
		"burst_color": Color(color.r, color.g, color.b, 0.36),
		"text_color": Color(color.r, color.g, color.b, 1.0),
		"line_color": Color(color.r, color.g, color.b, 0.34),
		"seal_color": Color(0.62, 1.0, 0.86, 0.20) if siphon_pressure else Color(0.92, 0.76, 1.0, 0.18),
		"line_width": 5.8 if harvester_pressure or archon_pressure else 5.0,
		"label": label,
	}


static func aegis_shard_player_reward(affected: int, siphons: int, harvesters: int, archons: int, interrupts: int, kills: int, restored: int) -> Dictionary:
	var pressure := siphons + harvesters + archons + interrupts
	return {
		"barrier": 1 if affected <= 0 or pressure > 0 else 0,
		"arc": 1 if affected > 0 or archons > 0 else 0,
		"momentum": 1 if affected > 0 or harvesters > 0 else 0,
		"edge": 1 if harvesters > 0 or archons > 0 or kills > 0 else 0,
		"guard_refund": 0.28 + float(interrupts + archons) * 0.08,
		"riposte_refund": 0.20 + float(siphons + harvesters + archons) * 0.06,
		"rune_cleave_refund": 0.18 + float(archons + harvesters) * 0.08,
		"score_bonus": siphons * 18 + harvesters * 26 + archons * 30 + interrupts * 10 + kills * 24 + restored * 8,
		"label": "Rift ward" if harvesters > 0 else ("Oath ward" if archons > 0 else ("Siphon ward" if siphons > 0 else "Aegis ready")),
	}


static func rite_blade_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_siphon_windup: bool, has_hex_windup: bool, has_oracle_windup: bool, radius: int) -> Dictionary:
	var siphon_pressure := role == "siphoner" or enemy_type == "siphoner" or has_siphon_windup
	var hex_pressure := role == "hexbinder" or enemy_type == "hexbinder" or has_hex_windup
	var archon_pressure := enemy_type == "oath_archon"
	var oath_pressure := role == "oracle" or enemy_type == "oracle" or archon_pressure or has_oracle_windup
	var ritual_pressure := siphon_pressure or hex_pressure or oath_pressure
	var extended_read := ritual_pressure and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not ritual_pressure and not has_active_intent:
		return {}
	var label := "Rite cut"
	var color := Color(0.92, 0.78, 1.0, 1.0)
	if siphon_pressure:
		label = "Siphon cut"
		color = Color(0.88, 1.0, 0.46, 1.0)
	elif hex_pressure:
		label = "Hex cut"
		color = Color(1.0, 0.54, 0.92, 1.0)
	elif oath_pressure:
		label = "Oath cut"
		color = Color(0.92, 0.78, 1.0, 1.0)
	if archon_pressure:
		label = "Archon cut"
		color = Color(1.0, 0.86, 0.46, 1.0)
	return {
		"ritual_pressure": ritual_pressure,
		"siphon_pressure": siphon_pressure,
		"hex_pressure": hex_pressure,
		"oath_pressure": oath_pressure,
		"archon_pressure": archon_pressure,
		"damage_bonus": (2 if archon_pressure else (1 if ritual_pressure else 0)) + (1 if has_active_intent and ritual_pressure else 0),
		"move_cooldown": 0.84 if archon_pressure else (0.72 if ritual_pressure else 0.52),
		"attack_cooldown": 1.04 if archon_pressure else (0.92 if has_active_intent or ritual_pressure else 0.62),
		"line_width": 6.5 if archon_pressure else 5.5,
		"label": label,
		"color": color,
	}


static func rite_blade_player_reward(affected: int, siphons: int, hexes: int, oracles: int, interrupts: int, kills: int, archons: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"rune_cleave_refund": 0.80,
			"combo_floor": 2,
			"combo_time": 1.45,
			"label": "Blade readied",
		}
	var ritual_types := (1 if siphons > 0 else 0) + (1 if hexes > 0 else 0) + (1 if oracles > 0 else 0)
	var archon_bonus := mini(archons, 2)
	return {
		"rune_cleave_refund": 1.05 + float(affected + ritual_types + archon_bonus) * 0.08,
		"guard_refund": 0.34 + float(interrupts + archons) * 0.08,
		"combo_floor": 2 + mini(ritual_types + archon_bonus, 1),
		"combo_time": 1.70 + float(mini(affected + archons, 4)) * 0.06,
		"arc": (1 if oracles > 0 or ritual_types >= 2 else 0) + archon_bonus,
		"edge": 1 if hexes > 0 or interrupts > 0 or archons > 0 else 0,
		"momentum": 1 if siphons > 0 or affected >= 2 or kills > 0 or archons > 0 else 0,
		"score_bonus": siphons * 18 + hexes * 18 + oracles * 20 + archons * 28 + interrupts * 12 + kills * 24,
		"label": "Archon severed" if archons > 0 else ("Rites severed" if ritual_types >= 2 else ("Siphon severed" if siphons > 0 else ("Hex severed" if hexes > 0 else ("Oath severed" if oracles > 0 else "Rite cut")))),
	}


static func sight_lens_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_aim_windup: bool, has_line_of_sight: bool, radius: int) -> Dictionary:
	var aim_pressure := role == "marksman" and (has_aim_windup or has_line_of_sight)
	var beam_pressure := role == "caster" or role == "bombardier" or role == "igniter" or role == "conductor" or role == "mirror" or role == "lancer"
	var extended_read := aim_pressure and distance <= radius + 2
	if distance > radius and not extended_read:
		return {}
	if not aim_pressure and not (beam_pressure and has_line_of_sight) and not (has_active_intent and distance <= radius):
		return {}
	return {
		"aim_pressure": aim_pressure,
		"deadeye_pressure": enemy_type == "deadeye",
		"watcher_pressure": enemy_type == "line_watcher",
		"beam_pressure": beam_pressure,
		"damage_bonus": (2 if enemy_type == "deadeye" else (1 if enemy_type == "line_watcher" or aim_pressure else 0)) + (1 if has_active_intent else 0),
		"move_cooldown": 0.76 if aim_pressure else 0.52,
		"attack_cooldown": 0.92 if aim_pressure or has_active_intent else 0.64,
		"label": "Deadeye read" if enemy_type == "deadeye" else ("Watcher read" if enemy_type == "line_watcher" else ("Sight cut" if aim_pressure else "Line broken")),
	}


static func sight_lens_player_reward(affected: int, aim_hits: int, deadeye_hits: int, watcher_hits: int, interrupts: int) -> Dictionary:
	if affected <= 0:
		return {
			"barrier": 1,
			"focus_refund": 0.35,
			"label": "Lens held",
		}
	var precision_hits := deadeye_hits + watcher_hits
	return {
		"focus_refund": 0.62 + float(aim_hits + precision_hits) * 0.12,
		"dash_refund": 0.42 + float(aim_hits) * 0.06,
		"vault_refund": 0.34 + float(aim_hits) * 0.05,
		"edge": 1 if interrupts > 0 or precision_hits > 0 else 0,
		"momentum": 1 if aim_hits > 0 else 0,
		"arc": 1 if precision_hits > 0 else 0,
		"label": "Deadeye read" if deadeye_hits > 0 else ("Watcher read" if watcher_hits > 0 else ("Sight read" if aim_hits > 0 else "Line read")),
	}


static func smoke_bomb_enemy_profile(role: String, enemy_type: String, elite_trait: String, distance: int, has_active_intent: bool, has_shadow_windup: bool, has_line_of_sight: bool, radius: int) -> Dictionary:
	var ranged_pressure := role == "marksman" or role == "caster" or role == "bombardier" or role == "igniter" or role == "conductor" or role == "mirror" or role == "lancer"
	var deadeye_pressure := enemy_type == "deadeye"
	var watcher_pressure := enemy_type == "line_watcher"
	var mist_pressure := enemy_type == "mist_dancer"
	var mirage_pressure := elite_trait == "mirage"
	var shadow_pressure := role == "stalker" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or mist_pressure or mirage_pressure or has_shadow_windup
	var in_cloud := distance <= radius
	var sight_pressure := has_line_of_sight and (ranged_pressure or deadeye_pressure or watcher_pressure)
	var shadow_read := (has_active_intent and shadow_pressure and distance <= radius + 1) or (mist_pressure and distance <= radius + 1) or (mirage_pressure and distance <= radius + 1)
	if not in_cloud and not sight_pressure and not shadow_read:
		return {}

	var precision_pressure := deadeye_pressure or watcher_pressure
	return {
		"in_cloud": in_cloud,
		"ranged_pressure": ranged_pressure,
		"sight_pressure": sight_pressure,
		"deadeye_pressure": deadeye_pressure,
		"watcher_pressure": watcher_pressure,
		"mist_pressure": mist_pressure,
		"mirage_pressure": mirage_pressure,
		"shadow_pressure": shadow_pressure,
		"shadow_read": shadow_read,
		"windup_pressure": has_shadow_windup,
		"move_cooldown": 0.98 if mirage_pressure else (0.92 if mist_pressure else (0.86 if deadeye_pressure else (0.80 if watcher_pressure else (0.78 if shadow_read else 0.72)))),
		"attack_cooldown": 1.08 if mirage_pressure else (1.02 if mist_pressure else (0.96 if precision_pressure else (0.90 if shadow_read or has_active_intent else 0.82))),
		"flash_color": Color(0.88, 0.74, 1.0, 1.0) if mirage_pressure else (Color(0.72, 1.0, 0.96, 1.0) if mist_pressure else (Color(0.62, 0.92, 1.0, 1.0) if precision_pressure else (Color(0.78, 0.70, 1.0, 1.0) if shadow_read else Color(0.72, 0.86, 0.92, 1.0)))),
		"burst_color": Color(0.84, 0.62, 1.0, 0.40) if mirage_pressure else (Color(0.72, 1.0, 0.96, 0.38) if mist_pressure else (Color(0.54, 0.90, 1.0, 0.36) if precision_pressure else (Color(0.72, 0.58, 1.0, 0.32) if shadow_read else Color(0.64, 0.74, 0.78, 0.34)))),
		"text_color": Color(0.94, 0.82, 1.0, 1.0) if mirage_pressure else (Color(0.78, 1.0, 0.96, 1.0) if mist_pressure else (Color(0.76, 1.0, 1.0, 1.0) if precision_pressure else (Color(0.88, 0.78, 1.0, 1.0) if shadow_read else Color(0.78, 0.90, 0.94, 1.0)))),
		"line_color": Color(0.86, 0.62, 1.0, 0.34) if mirage_pressure else (Color(0.72, 1.0, 0.96, 0.30) if mist_pressure else (Color(0.62, 0.94, 1.0, 0.26) if sight_pressure else (Color(0.80, 0.62, 1.0, 0.22) if shadow_read else Color(0.62, 0.72, 0.76, 0.18)))),
		"line_width": 6.0 if mirage_pressure else (5.8 if mist_pressure else (5.2 if precision_pressure else (4.8 if shadow_read else 4.0))),
		"veil_color": Color(0.88, 0.68, 1.0, 0.20) if mirage_pressure else (Color(0.82, 0.70, 1.0, 0.18) if mist_pressure else Color(0.80, 0.62, 1.0, 0.14)),
		"label": "Mirage smoked" if mirage_pressure else ("Mist veiled" if mist_pressure else ("Deadeye smoked" if deadeye_pressure else ("Watcher smoked" if watcher_pressure else ("Shadow smoked" if shadow_read else ("Sight smoked" if sight_pressure else "Smoke"))))),
	}


static func smoke_bomb_player_reward(affected: int, sight_reads: int, deadeyes: int, watchers: int, shadows: int, mists: int, interrupts: int, mirages: int = 0, windup_breaks: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"guard_refund": 0.45,
			"barrier": 1,
			"label": "Cover",
			"score_bonus": 0,
		}
	return {
		"guard_refund": 0.45 + float(sight_reads + interrupts + windup_breaks) * 0.04,
		"feint_refund": 0.18 + float(shadows + mists + mirages) * 0.10,
		"backstep_refund": 0.16 + float(mists + mirages) * 0.12,
		"vault_refund": 0.12 + float(deadeyes + watchers + mists) * 0.06,
		"momentum": 1 if mists > 0 or mirages > 0 or shadows >= 2 or sight_reads >= 2 else 0,
		"edge": 1 if mirages > 0 or mists > 0 or deadeyes > 0 or watchers > 0 else 0,
		"score_bonus": affected * 18 + interrupts * 16 + sight_reads * 10 + deadeyes * 18 + watchers * 16 + shadows * 12 + mists * 24 + mirages * 28 + windup_breaks * 18,
		"label": "Mirage veiled" if mirages > 0 else ("Mist veiled" if mists > 0 else ("Sight broken" if sight_reads > 0 else "Smoke cover")),
	}


static func flare_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_shadow_windup: bool, radius: int) -> Dictionary:
	var mist_pressure := enemy_type == "mist_dancer"
	var shadow_duelist := enemy_type == "shadow_fencer" or enemy_type == "vault_skulker"
	var shadow_pressure := role == "stalker" or shadow_duelist or mist_pressure or has_shadow_windup
	var in_radius := distance <= radius
	var extended_read := shadow_pressure and distance <= radius + (2 if mist_pressure else 1)
	if not in_radius and not extended_read:
		return {}

	var reveal_pressure := shadow_pressure or has_active_intent
	if not reveal_pressure and not in_radius:
		return {}

	return {
		"in_radius": in_radius,
		"mist_pressure": mist_pressure,
		"shadow_pressure": shadow_pressure,
		"shadow_duelist": shadow_duelist,
		"extended_read": extended_read,
		"windup_pressure": has_shadow_windup or has_active_intent,
		"damage_allowed": shadow_pressure,
		"damage_bonus": (2 if mist_pressure else (1 if shadow_duelist or role == "stalker" else 0)) + (1 if has_shadow_windup else 0),
		"move_cooldown": 0.86 if mist_pressure else (0.76 if shadow_duelist else (0.70 if shadow_pressure else 0.62)),
		"attack_cooldown": 0.96 if mist_pressure else (0.84 if shadow_duelist or has_shadow_windup else (0.76 if shadow_pressure else 0.68)),
		"flash_color": Color(0.76, 1.0, 0.92, 1.0) if mist_pressure else (Color(0.92, 0.76, 1.0, 1.0) if shadow_duelist else Color(1.0, 0.86, 0.48, 1.0)),
		"burst_color": Color(0.74, 1.0, 0.92, 0.38) if mist_pressure else (Color(0.86, 0.64, 1.0, 0.34) if shadow_duelist or has_shadow_windup else Color(1.0, 0.82, 0.34, 0.34)),
		"text_color": Color(0.80, 1.0, 0.94, 1.0) if mist_pressure else (Color(0.92, 0.78, 1.0, 1.0) if shadow_duelist or has_shadow_windup else Color(1.0, 0.88, 0.54, 1.0)),
		"line_color": Color(0.72, 1.0, 0.92, 0.36) if mist_pressure else (Color(0.86, 0.62, 1.0, 0.32) if shadow_duelist or has_shadow_windup else Color(1.0, 0.78, 0.30, 0.34)),
		"line_width": 5.8 if mist_pressure else (5.3 if shadow_duelist or has_shadow_windup else 5.0),
		"echo_color": Color(0.72, 1.0, 0.92, 0.18) if mist_pressure else Color(0.92, 0.70, 1.0, 0.14),
		"label": "Mist revealed" if mist_pressure else ("Skulker revealed" if enemy_type == "vault_skulker" else ("Fencer revealed" if enemy_type == "shadow_fencer" else ("Shadow revealed" if shadow_pressure else "Revealed"))),
	}


static func flare_player_reward(affected: int, shadows: int, mists: int, interrupts: int, kills: int) -> Dictionary:
	if affected <= 0:
		return {
			"guard_refund": 0.35,
			"momentum": 1,
			"label": "Lit",
		}
	return {
		"guard_refund": 0.18 + float(interrupts) * 0.04,
		"riposte_refund": 0.22 + float(shadows + mists) * 0.05,
		"feint_refund": 0.16 + float(shadows + mists) * 0.06,
		"backstep_refund": 0.12 + float(mists) * 0.10,
		"arc": 1 if affected > 0 else 0,
		"momentum": 1 if mists > 0 or shadows >= 2 else 0,
		"edge": 1 if mists > 0 or interrupts >= 2 or kills > 0 else 0,
		"shake_duration": 0.058 if mists > 0 else 0.048,
		"shake_strength": 1.34 if mists > 0 else 1.20,
		"score_bonus": mists * 28 + shadows * 12 + interrupts * 8 + kills * 22,
		"label": "Mist exposed" if mists > 0 else ("Shadow exposed" if shadows > 0 else "Flare ready"),
	}


static func lance_charm_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_lance_windup: bool, in_gallery: bool, radius: int) -> Dictionary:
	var rail_pressure := enemy_type == "rail_duelist"
	var gate_lance_pressure := enemy_type == "gate_lancer"
	var prism_lance_pressure := enemy_type == "prism_lancer"
	var lane_pressure := role == "lancer" or role == "breaker" or enemy_type == "pike_captain" or enemy_type == "line_watcher" or rail_pressure or gate_lance_pressure or prism_lance_pressure
	var extended_read := lane_pressure and (has_active_intent or has_lance_windup or in_gallery) and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not lane_pressure and not has_active_intent:
		return {}
	return {
		"lane_pressure": lane_pressure,
		"captain_pressure": enemy_type == "pike_captain",
		"rail_pressure": rail_pressure,
		"gate_lance_pressure": gate_lance_pressure,
		"prism_lance_pressure": prism_lance_pressure,
		"gallery_pressure": in_gallery and lane_pressure,
		"move_cooldown": 0.72 if enemy_type == "pike_captain" or gate_lance_pressure or prism_lance_pressure else (0.66 if rail_pressure else (0.60 if lane_pressure else 0.44)),
		"attack_cooldown": 0.86 if has_active_intent or has_lance_windup else (0.66 if lane_pressure else 0.48),
		"damage_bonus": (2 if enemy_type == "pike_captain" or rail_pressure or gate_lance_pressure or prism_lance_pressure else (1 if lane_pressure else 0)) + (1 if has_active_intent else 0),
		"ignored_armor": 1 if lane_pressure else 0,
		"label": "Prism checked" if prism_lance_pressure else ("Gate checked" if gate_lance_pressure else ("Rail checked" if rail_pressure else ("Captain checked" if enemy_type == "pike_captain" else ("Lance checked" if role == "lancer" else ("Break checked" if role == "breaker" else "Line checked"))))),
	}


static func lance_charm_player_reward(affected: int, lane_hits: int, captains: int, interrupts: int, kills: int, rail_reads: int = 0, gate_reads: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"combo_floor": 2,
			"combo_time": 1.35,
			"focus_ready": true,
			"score_bonus": 0,
			"label": "Charm readied",
		}
	return {
		"combo_floor": 2 + mini(captains + gate_reads, 1),
		"combo_time": 1.55 + float(lane_hits) * 0.08,
		"focus_ready": true,
		"riposte_refund": 0.32 + float(interrupts) * 0.08,
		"vault_refund": 0.24 + float(lane_hits) * 0.05,
		"edge": 1 if lane_hits > 0 else 0,
		"arc": 1 if captains > 0 or rail_reads > 0 or gate_reads > 0 else 0,
		"momentum": 1 if affected > 1 or interrupts > 0 else 0,
		"score_bonus": lane_hits * 18 + captains * 28 + interrupts * 20 + kills * 26 + rail_reads * 18 + gate_reads * 18,
		"label": "Gate read" if gate_reads > 0 else ("Captain read" if captains > 0 else ("Rail read" if rail_reads > 0 else ("Lance read" if lane_hits > 0 else "Line read"))),
	}


static func line_sigil_enemy_profile(role: String, enemy_type: String, step_index: int, has_active_intent: bool, in_gallery: bool, max_range: int) -> Dictionary:
	var rail_pressure := enemy_type == "rail_duelist"
	var gate_lance_pressure := enemy_type == "gate_lancer"
	var prism_lance_pressure := enemy_type == "prism_lancer"
	var lane_pressure := role == "lancer" or role == "breaker" or enemy_type == "pike_captain" or enemy_type == "line_watcher" or rail_pressure or gate_lance_pressure or prism_lance_pressure
	var precision_pressure := in_gallery or lane_pressure or has_active_intent
	if step_index <= 0 or step_index > max_range:
		return {}
	return {
		"lane_pressure": lane_pressure,
		"captain_pressure": enemy_type == "pike_captain",
		"rail_pressure": rail_pressure,
		"gate_lance_pressure": gate_lance_pressure,
		"prism_lance_pressure": prism_lance_pressure,
		"gallery_pressure": in_gallery,
		"damage_bonus": (2 if enemy_type == "pike_captain" or rail_pressure or gate_lance_pressure or prism_lance_pressure else (1 if lane_pressure else 0)) + (1 if has_active_intent and precision_pressure else 0),
		"ignored_armor": 1 if precision_pressure else 0,
		"move_cooldown": 0.62 if gate_lance_pressure or prism_lance_pressure else (0.60 if rail_pressure else (0.54 if precision_pressure else 0.36)),
		"attack_cooldown": 0.72 if has_active_intent or lane_pressure else 0.48,
		"label": "Prism sealed" if prism_lance_pressure else ("Gate sealed" if gate_lance_pressure else ("Rail sealed" if rail_pressure else ("Line sealed" if not lane_pressure else ("Captain sealed" if enemy_type == "pike_captain" else ("Watcher sealed" if enemy_type == "line_watcher" else "Lane sealed"))))),
	}


static func line_sigil_player_reward(hits: int, lane_hits: int, captains: int, interrupts: int, kills: int, rail_reads: int = 0, gate_reads: int = 0) -> Dictionary:
	if hits <= 0:
		return {
			"focus_refund": 0.35,
			"combo_floor": 1,
			"combo_time": 1.20,
			"score_bonus": 0,
			"label": "Line set",
		}
	return {
		"focus_refund": 0.55 + float(lane_hits) * 0.10,
		"riposte_refund": 0.28 + float(interrupts) * 0.06,
		"sunder_refund": 0.18 + float(captains + gate_reads) * 0.08,
		"combo_floor": 2 + mini(captains + gate_reads, 1),
		"combo_time": 1.45 + float(hits) * 0.06,
		"edge": 1 if lane_hits > 0 else 0,
		"arc": 1 if captains > 0 or rail_reads > 0 or gate_reads > 0 else 0,
		"momentum": 1 if hits >= 2 or interrupts > 0 else 0,
		"score_bonus": hits * 18 + lane_hits * 18 + captains * 28 + interrupts * 18 + kills * 25 + rail_reads * 18 + gate_reads * 18,
		"label": "Gate line" if gate_reads > 0 else ("Captain line" if captains > 0 else ("Rail line" if rail_reads > 0 else ("Line cut" if lane_hits > 0 else "Sigil cut"))),
	}


static func rail_spike_enemy_profile(role: String, enemy_type: String, step_index: int, has_active_intent: bool, in_gallery: bool, max_range: int) -> Dictionary:
	var rail_pressure := enemy_type == "rail_duelist"
	var lane_pressure := rail_pressure or enemy_type == "line_watcher" or enemy_type == "pike_captain" or role == "lancer" or role == "marksman"
	var precision_pressure := rail_pressure or in_gallery or has_active_intent
	if step_index <= 0 or step_index > max_range:
		return {}
	if not lane_pressure and not precision_pressure:
		return {}
	return {
		"rail_pressure": rail_pressure,
		"lane_pressure": lane_pressure,
		"precision_pressure": precision_pressure,
		"damage_bonus": (2 if rail_pressure else (1 if lane_pressure else 0)) + (1 if has_active_intent and precision_pressure else 0),
		"ignored_armor": 1 if precision_pressure else 0,
		"move_cooldown": 0.68 if rail_pressure else (0.56 if lane_pressure else 0.42),
		"attack_cooldown": 0.82 if rail_pressure or has_active_intent else (0.66 if lane_pressure else 0.48),
		"label": "Rail pinned" if rail_pressure else ("Lane pinned" if lane_pressure else "Spike set"),
	}


static func rail_spike_player_reward(hits: int, lane_hits: int, rail_reads: int, interrupts: int, kills: int) -> Dictionary:
	if hits <= 0:
		return {
			"focus_ready": true,
			"combo_floor": 1,
			"combo_time": 1.25,
			"score_bonus": 0,
			"label": "Spike set",
		}
	return {
		"focus_ready": true,
		"focus_refund": 0.45 + float(rail_reads) * 0.15,
		"riposte_refund": 0.24 + float(interrupts) * 0.08,
		"combo_floor": 2 + mini(rail_reads, 1),
		"combo_time": 1.45 + float(hits) * 0.06,
		"arc": 1 if rail_reads > 0 or interrupts > 0 else 0,
		"edge": 1 if lane_hits > 0 else 0,
		"momentum": 1 if hits >= 2 or kills > 0 else 0,
		"score_bonus": hits * 18 + lane_hits * 16 + rail_reads * 30 + interrupts * 20 + kills * 26,
		"label": "Rail pinned" if rail_reads > 0 else ("Lane pinned" if lane_hits > 0 else "Spike cut"),
	}


static func tempo_sigil_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_rally_windup: bool, has_rally_boost: bool, radius: int) -> Dictionary:
	var drum_pressure := enemy_type == "war_drummer" and (distance <= radius + 1 or has_rally_windup or has_rally_boost)
	var command_pressure := (role == "herald" and (distance <= radius or has_rally_windup or has_rally_boost)) or drum_pressure
	var catch_radius := radius + (1 if drum_pressure and (has_rally_windup or has_active_intent) else 0)
	if distance > catch_radius:
		return {}
	return {
		"command_pressure": command_pressure,
		"drum_pressure": drum_pressure,
		"windup_pressure": has_active_intent or has_rally_windup,
		"damage_bonus": 1 if drum_pressure and (has_active_intent or has_rally_windup) else 0,
		"move_cooldown": 0.58 if drum_pressure else (0.42 if command_pressure else 0.34),
		"attack_cooldown": 0.62 if drum_pressure else (0.46 if command_pressure else 0.34),
		"label": "Drum clipped" if drum_pressure else ("Command clipped" if command_pressure else "Tempo clipped"),
	}


static func tempo_sigil_player_reward(hits: int, command_hits: int, drum_hits: int, interrupts: int) -> Dictionary:
	if hits <= 0:
		return {
			"combo_floor": 2,
			"combo_time": 1.35,
			"guard_refund": 0.75,
			"arc": 1,
			"label": "Finisher ready",
			"log_suffix": "no enemies",
		}
	return {
		"combo_floor": 3 if drum_hits > 0 or command_hits >= 2 else 2,
		"combo_time": 1.55 + float(hits) * 0.06 + float(interrupts) * 0.08,
		"guard_refund": 0.75 + float(command_hits) * 0.08,
		"crescent_refund": 0.18 if command_hits > 0 else 0.0,
		"arc": 1 + mini(drum_hits, 1),
		"momentum": 1 if drum_hits > 0 or interrupts > 0 else 0,
		"label": "Drum beat stolen" if drum_hits > 0 else ("Command rhythm" if command_hits > 0 else "Tempo snapped"),
		"log_suffix": str(hits) + " enemies, " + str(command_hits) + " command targets, " + str(interrupts) + " interrupts",
	}


static func war_standard_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_rally_windup: bool, has_rally_boost: bool, radius: int) -> Dictionary:
	var drum_pressure := enemy_type == "war_drummer" and (distance <= radius + 1 or has_rally_windup or has_rally_boost)
	var standard_pressure := enemy_type == "standard_bearer" and (distance <= radius + 1 or has_rally_windup or has_rally_boost)
	var command_pressure := (role == "herald" and (distance <= radius + 1 or has_rally_windup)) or drum_pressure or standard_pressure
	var pack_pressure := has_rally_boost and distance <= radius
	var windup_pressure := has_active_intent and distance <= radius
	if distance > radius and not command_pressure and not pack_pressure:
		return {}
	return {
		"command_pressure": command_pressure,
		"drum_pressure": drum_pressure,
		"standard_pressure": standard_pressure,
		"pack_pressure": pack_pressure,
		"windup_pressure": windup_pressure,
		"move_cooldown": 0.76 if drum_pressure else (0.64 if standard_pressure else (0.58 if command_pressure else 0.42)),
		"attack_cooldown": 0.82 if drum_pressure else (0.72 if standard_pressure else (0.66 if command_pressure else 0.48)),
		"damage_bonus": (2 if drum_pressure and (has_active_intent or has_rally_windup) else (1 if command_pressure and (has_active_intent or standard_pressure or drum_pressure) else 0)),
		"label": "Drum silenced" if drum_pressure and (has_active_intent or has_rally_windup) else ("Drum checked" if drum_pressure else ("Standard cut" if standard_pressure or command_pressure else "Tempo checked")),
	}


static func war_standard_player_reward(affected: int, command_hits: int, drum_hits: int = 0) -> Dictionary:
	return {
		"combo_floor": 3 if drum_hits > 0 else 2,
		"combo_time": 1.75 if drum_hits > 0 else 1.6,
		"momentum": 1 + mini(command_hits, 1),
		"arc": 1 if affected > 0 else 0,
		"guard_refund": 0.45 + float(command_hits) * 0.10 + float(drum_hits) * 0.08,
		"crescent_refund": 0.45 if drum_hits > 0 else 0.35,
		"whirl_refund": 0.35,
		"label": "Drumline broken" if drum_hits > 0 else ("War rhythm" if affected > 0 else "Banner set"),
	}


static func mender_bell_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_mender_windup: bool, support_armor: int, radius: int) -> Dictionary:
	if distance > radius:
		return {}
	var mender_pressure := role == "mender" or role == "support"
	var glass_pressure := enemy_type == "glass_mender"
	var strip_pressure := support_armor > 0
	if not mender_pressure and not strip_pressure:
		return {}
	return {
		"mender_pressure": mender_pressure,
		"glass_pressure": glass_pressure,
		"strip_pressure": strip_pressure,
		"interrupt_pressure": has_mender_windup or (mender_pressure and has_active_intent),
		"damage_bonus": (1 if glass_pressure else 0) + (1 if has_mender_windup and mender_pressure else 0),
		"move_cooldown": 0.84 if glass_pressure else (0.72 if mender_pressure else 0.48),
		"attack_cooldown": 1.02 if glass_pressure else (0.92 if mender_pressure else 0.58),
		"line_color": Color(0.74, 1.0, 0.96, 0.36) if glass_pressure else Color(0.58, 1.0, 0.66, 0.30),
		"line_width": 5.8 if glass_pressure or has_mender_windup else 5.0,
		"burst_color": Color(0.72, 1.0, 0.96, 0.38) if glass_pressure else Color(0.58, 1.0, 0.66, 0.36),
		"flash_color": Color(0.78, 1.0, 0.96, 1.0) if glass_pressure else Color(0.58, 1.0, 0.66, 1.0),
		"text_color": Color(0.78, 1.0, 0.96, 1.0) if glass_pressure else Color(0.72, 1.0, 0.76, 1.0),
		"label": "Glass mend cut" if glass_pressure else ("Mend break" if has_mender_windup else ("Mender checked" if mender_pressure else "Support stripped")),
	}


static func mender_bell_player_reward(affected: int, menders: int, glass_hits: int, interrupts: int, stripped: int, kills: int) -> Dictionary:
	if affected <= 0 and menders <= 0 and interrupts <= 0 and stripped <= 0:
		return {
			"combo_floor": 1,
			"combo_time": 1.25,
			"momentum": 1,
			"label": "Tone held",
			"text_color": Color(0.72, 1.0, 0.76, 1.0),
			"shake_duration": 0.018,
			"shake_strength": 0.36,
		}
	var glass_read := glass_hits > 0
	return {
		"combo_floor": 3 if glass_read or interrupts > 0 else 2,
		"combo_time": 1.65 + float(menders + stripped) * 0.06 + float(glass_hits) * 0.12,
		"momentum": 1 + mini(glass_hits + kills, 1),
		"arc": 1 + mini(glass_hits, 1),
		"guard_refund": 0.24 + float(interrupts) * 0.08,
		"crescent_refund": 0.22 + float(glass_hits) * 0.10,
		"feint_refund": 0.28 + float(stripped) * 0.08,
		"score_bonus": glass_hits * 32 + interrupts * 18 + stripped * 12 + kills * 26,
		"label": "Glass choir cut" if glass_read else ("Mend cut" if menders > 0 else "Support stripped"),
		"text_color": Color(0.78, 1.0, 0.96, 1.0) if glass_read else Color(0.72, 1.0, 0.76, 1.0),
		"shake_duration": 0.065 if glass_read or interrupts > 0 else 0.050,
		"shake_strength": 1.38 if glass_read else 1.20,
	}


static func mirage_fan_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, radius: int) -> Dictionary:
	var combo_pressure := enemy_type == "combo_wraith"
	var close_pressure := role == "duelist" or role == "sweeper" or role == "breaker" or role == "lancer" or enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer"
	var skirmisher_pressure := role == "dodger" or role == "leaper" or role == "stalker"
	if distance > radius and not (has_active_intent and close_pressure):
		return {}
	if not close_pressure and not skirmisher_pressure and not has_active_intent:
		return {}
	return {
		"close_pressure": close_pressure,
		"skirmisher_pressure": skirmisher_pressure,
		"combo_pressure": combo_pressure,
		"damage_bonus": 1 if enemy_type == "blade_dancer" or enemy_type == "echo_duelist" or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or (has_active_intent and close_pressure) else 0,
		"move_cooldown": 0.58 if close_pressure else 0.42,
		"attack_cooldown": 0.70 if has_active_intent else 0.48,
		"label": "Combo cut" if combo_pressure else ("Mist cut" if enemy_type == "mist_dancer" else ("Vault cut" if enemy_type == "vault_skulker" else ("Shadow cut" if enemy_type == "shadow_fencer" else ("Echo cut" if enemy_type == "echo_duelist" else ("Mirage cut" if enemy_type == "blade_dancer" else ("Feinted" if has_active_intent else "Off-balance")))))),
	}


static func mirage_fan_player_reward(affected: int, interrupts: int, dancers: int, mists: int = 0, combos: int = 0) -> Dictionary:
	return {
		"combo_floor": 2 if affected > 0 else 1,
		"combo_time": 1.86 if combos > 0 else (1.82 if mists > 0 else (1.7 if dancers > 0 else 1.45)),
		"momentum": 1 + mini(dancers + combos, 1) + mini(mists, 1),
		"edge": 1 if interrupts > 0 or dancers > 0 or mists > 0 or combos > 0 else 0,
		"guard_refund": 0.36 + float(interrupts) * 0.08,
		"riposte_refund": 0.28 + float(interrupts + combos) * 0.08,
		"feint_refund": 1.15 + float(affected) * 0.10 + float(mists) * 0.12 + float(combos) * 0.10,
		"score_bonus": combos * 24 + mists * 18,
		"label": "Combo feint" if combos > 0 else ("Mist read" if mists > 0 else ("Mirage ready" if affected <= 0 else ("Dance read" if dancers > 0 else "Feint read"))),
	}


static func vault_emblem_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_leap_windup: bool, has_shadow_windup: bool, range_limit: int) -> Dictionary:
	if distance <= 0 or distance > range_limit:
		return {}
	var leap_pressure := role == "leaper" or enemy_type == "gale_harrier" or has_leap_windup
	var shadow_pressure := role == "stalker" or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or has_shadow_windup
	var active_pressure := has_active_intent or has_leap_windup or has_shadow_windup
	var damage_bonus := 0
	if enemy_type == "gale_harrier" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer":
		damage_bonus += 1
	if has_leap_windup or has_shadow_windup:
		damage_bonus += 1
	var flash_color := Color(0.70, 1.0, 0.90, 1.0)
	var line_color := Color(0.64, 1.0, 0.86, 0.40)
	var burst_color := Color(0.64, 1.0, 0.86, 0.40)
	var text_color := Color(0.76, 1.0, 0.90, 1.0)
	if enemy_type == "gale_harrier":
		flash_color = Color(0.58, 1.0, 0.96, 1.0)
		line_color = Color(0.52, 1.0, 0.94, 0.48)
		burst_color = Color(0.42, 0.92, 1.0, 0.44)
		text_color = Color(0.70, 1.0, 0.98, 1.0)
	elif shadow_pressure:
		flash_color = Color(0.82, 0.70, 1.0, 1.0)
		line_color = Color(0.76, 0.62, 1.0, 0.42)
		burst_color = Color(0.74, 0.62, 1.0, 0.38)
		text_color = Color(0.90, 0.78, 1.0, 1.0)
	return {
		"leap_pressure": leap_pressure,
		"shadow_pressure": shadow_pressure,
		"active_pressure": active_pressure,
		"damage_bonus": damage_bonus,
		"move_cooldown": 0.72 if enemy_type == "gale_harrier" else (0.66 if leap_pressure or shadow_pressure else 0.40),
		"attack_cooldown": 0.86 if active_pressure else (0.62 if leap_pressure or shadow_pressure else 0.48),
		"line_width": 6.4 if leap_pressure or shadow_pressure else 6.0,
		"flash_color": flash_color,
		"line_color": line_color,
		"burst_color": burst_color,
		"text_color": text_color,
		"label": "Gale clipped" if enemy_type == "gale_harrier" else ("Mist clipped" if enemy_type == "mist_dancer" else ("Vault clipped" if enemy_type == "vault_skulker" else ("Leap checked" if leap_pressure else ("Shadow checked" if shadow_pressure else "Checked")))),
	}


static func vault_emblem_player_reward(hits: int, interrupts: int, leapers: int, harriers: int, shadows: int, kills: int) -> Dictionary:
	var pressure_reads := leapers + harriers + shadows + interrupts
	return {
		"vault_cooldown": 0.0,
		"dash_refund": 0.55 + float(harriers + shadows) * 0.08,
		"backstep_refund": 0.55 + float(leapers + interrupts) * 0.08,
		"combo_floor": 2 if hits <= 0 else 3,
		"combo_time": 1.60 + float(mini(pressure_reads, 3)) * 0.08,
		"edge": 1 + mini(harriers + shadows + interrupts, 1),
		"momentum": 1 if hits <= 0 else mini(harriers + kills, 1),
		"score_bonus": leapers * 14 + harriers * 28 + shadows * 18 + interrupts * 16 + kills * 24,
		"label": "Gale vaulted" if harriers > 0 else ("Shadow vaulted" if shadows > 0 else ("Leap read" if leapers > 0 else ("Vault ready" if hits <= 0 else "Vault line"))),
	}


static func echo_mark_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool) -> Dictionary:
	if distance > 2:
		return {}
	var combo_pressure := enemy_type == "combo_wraith"
	var echo_pressure := enemy_type == "echo_duelist"
	var blade_pressure := enemy_type == "blade_dancer"
	var rail_pressure := enemy_type == "rail_duelist"
	var line_pressure := rail_pressure or enemy_type == "pike_captain" or enemy_type == "prism_lancer" or enemy_type == "line_watcher"
	var shadow_pressure := enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer"
	var duel_pressure := role == "duelist" or role == "sweeper" or blade_pressure or echo_pressure or combo_pressure or shadow_pressure or line_pressure
	var hard_read := echo_pressure or combo_pressure or shadow_pressure
	return {
		"duel_pressure": duel_pressure,
		"echo_pressure": echo_pressure,
		"combo_pressure": combo_pressure,
		"blade_pressure": blade_pressure,
		"rail_pressure": rail_pressure,
		"line_pressure": line_pressure,
		"shadow_pressure": shadow_pressure,
		"move_cooldown": 0.72 if hard_read else (0.66 if line_pressure else (0.60 if blade_pressure or duel_pressure else 0.50)),
		"attack_cooldown": 0.80 if hard_read or has_active_intent else (0.70 if line_pressure else (0.62 if blade_pressure or duel_pressure else 0.45)),
		"damage": 2 if hard_read else (1 if blade_pressure or line_pressure or (duel_pressure and has_active_intent) else 0),
		"push_steps": 2 if hard_read or line_pressure else 1,
		"label": "Combo split" if combo_pressure else ("Mist split" if enemy_type == "mist_dancer" else ("Vault split" if enemy_type == "vault_skulker" else ("Shadow split" if enemy_type == "shadow_fencer" else ("Rail split" if rail_pressure else ("Line split" if line_pressure else ("Blade split" if blade_pressure else ("Echo split" if echo_pressure else ("Rhythm split" if duel_pressure else "Echoed")))))))),
	}


static func echo_mark_player_reward(affected: int, echoes: int, interrupts: int, kills: int, combos: int = 0, blades: int = 0, rails: int = 0, shadows: int = 0) -> Dictionary:
	var special_reads := combos + echoes + blades + rails + shadows
	return {
		"guard_refund": 0.30 + float(interrupts + shadows) * 0.08,
		"feint_refund": 0.40 + float(echoes) * 0.18 + float(combos + shadows) * 0.14,
		"riposte_refund": 0.24 + float(interrupts + rails) * 0.08,
		"backstep_refund": 0.20 + float(blades + shadows) * 0.10,
		"crescent_refund": 0.16 + float(combos + blades) * 0.08,
		"momentum": 1 if affected > 0 else 0,
		"edge": 1 if special_reads > 0 or interrupts > 0 else 0,
		"score_bonus": combos * 26 + echoes * 22 + blades * 18 + rails * 18 + shadows * 20 + interrupts * 14 + kills * 26,
		"label": "Combo echoed" if combos > 0 else ("Shadow echoed" if shadows > 0 else ("Rail echoed" if rails > 0 else ("Blade echoed" if blades > 0 else ("Echo read" if echoes > 0 else ("Intent echo" if interrupts > 0 else "Echo mark"))))),
	}


static func wind_pin_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_leap_windup: bool, has_shadow_windup: bool, radius: int) -> Dictionary:
	var combo_pressure := enemy_type == "combo_wraith"
	var aerial_pressure := role == "leaper" or role == "stalker" or enemy_type == "gale_harrier" or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer"
	var windup_pressure := has_leap_windup or has_shadow_windup
	if distance > radius and not (windup_pressure and distance <= radius + 1):
		return {}
	if not aerial_pressure and not windup_pressure:
		return {}
	var flash_color := Color(0.58, 1.0, 0.96, 1.0) if aerial_pressure else Color(0.82, 0.96, 1.0, 1.0)
	var line_color := Color(flash_color.r, flash_color.g, flash_color.b, 0.34)
	var burst_color := Color(flash_color.r, flash_color.g, flash_color.b, 0.32)
	var cross_color := Color(flash_color.r, flash_color.g, flash_color.b, 0.24)
	if enemy_type == "gale_harrier":
		flash_color = Color(0.62, 1.0, 0.94, 1.0)
		line_color = Color(0.52, 1.0, 0.94, 0.42)
		burst_color = Color(0.42, 0.92, 1.0, 0.36)
		cross_color = Color(1.0, 0.86, 0.34, 0.28)
	elif combo_pressure:
		flash_color = Color(1.0, 0.84, 0.32, 1.0)
		line_color = Color(1.0, 0.76, 0.28, 0.42)
		burst_color = Color(1.0, 0.68, 0.24, 0.36)
		cross_color = Color(0.62, 1.0, 0.86, 0.28)
	elif windup_pressure:
		line_color = Color(flash_color.r, flash_color.g, flash_color.b, 0.42)
		burst_color = Color(flash_color.r, flash_color.g, flash_color.b, 0.36)
	return {
		"aerial_pressure": aerial_pressure,
		"combo_pressure": combo_pressure,
		"windup_pressure": windup_pressure,
		"damage_bonus": 1 if enemy_type == "gale_harrier" or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or windup_pressure else 0,
		"move_cooldown": 0.66 if enemy_type == "gale_harrier" else (0.62 if aerial_pressure else 0.44),
		"attack_cooldown": 0.82 if enemy_type == "gale_harrier" and (windup_pressure or has_active_intent) else (0.78 if windup_pressure else 0.52),
		"flash_color": flash_color,
		"line_color": line_color,
		"burst_color": burst_color,
		"cross_color": cross_color,
		"text_color": flash_color,
		"label": "Combo pinned" if combo_pressure else ("Gale pinned" if enemy_type == "gale_harrier" else ("Mist pinned" if enemy_type == "mist_dancer" else ("Skulker pinned" if enemy_type == "vault_skulker" else ("Shadow pinned" if enemy_type == "shadow_fencer" else ("Pinned" if windup_pressure else ("Wind cut" if aerial_pressure else "Checked")))))),
	}


static func wind_pin_player_reward(affected: int, interrupts: int, harriers: int, shadows: int = 0, mists: int = 0, combos: int = 0) -> Dictionary:
	var label := "Wind ready"
	if combos > 0:
		label = "Combo pinned"
	elif mists > 0:
		label = "Mist pinned"
	elif harriers > 0:
		label = "Harrier pinned"
	elif shadows > 0:
		label = "Shadow pinned"
	elif affected > 0:
		label = "Wind pinned"
	return {
		"combo_floor": 2 if affected > 0 else 1,
		"combo_time": 1.60 + float(mini(affected, 3)) * 0.08 + float(mini(mists + combos, 1)) * 0.08,
		"momentum": 1 + mini(mists + harriers + combos, 1) if affected > 0 else 0,
		"edge": 1 if harriers > 0 or shadows > 0 or mists > 0 or combos > 0 or interrupts > 0 else 0,
		"guard_refund": 0.32 + float(interrupts) * 0.08,
		"vault_refund": 0.75 + float(harriers) * 0.16 + float(mists) * 0.08,
		"backstep_refund": 0.55 + float(mists + combos) * 0.08,
		"feint_refund": 0.55 + float(interrupts + shadows + mists + combos) * 0.10,
		"score_bonus": combos * 28 + harriers * 24 + shadows * 18 + mists * 24 + interrupts * 12,
		"label": label,
	}


static func shadow_sash_enemy_profile(role: String, enemy_type: String, distance: int, has_active_intent: bool, has_shadow_windup: bool, radius: int) -> Dictionary:
	var combo_pressure := enemy_type == "combo_wraith"
	var shadow_pressure := role == "stalker" or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" or has_shadow_windup
	var duel_pressure := combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "mist_dancer" or role == "duelist"
	var extended_read := has_shadow_windup and distance <= radius + 1
	if distance > radius and not extended_read:
		return {}
	if not shadow_pressure and not (duel_pressure and has_active_intent):
		return {}
	return {
		"shadow_pressure": shadow_pressure,
		"combo_pressure": combo_pressure,
		"fencer_pressure": combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer",
		"windup_pressure": has_shadow_windup,
		"damage_bonus": (2 if combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" else (1 if shadow_pressure else 0)) + (1 if has_shadow_windup else 0),
		"move_cooldown": 0.72 if combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" else 0.58,
		"attack_cooldown": 0.84 if has_shadow_windup or combo_pressure or enemy_type == "shadow_fencer" or enemy_type == "vault_skulker" or enemy_type == "mist_dancer" else 0.62,
		"label": "Combo snag" if combo_pressure else ("Mist snag" if enemy_type == "mist_dancer" else ("Skulker snag" if enemy_type == "vault_skulker" else ("Sash cut" if enemy_type == "shadow_fencer" else ("Shadow snag" if shadow_pressure else "Sash read")))),
	}


static func shadow_sash_player_reward(affected: int, fencers: int, interrupts: int, kills: int, mists: int = 0, combos: int = 0) -> Dictionary:
	if affected <= 0:
		return {
			"backstep_refund": 0.45,
			"feint_refund": 0.35,
			"label": "Sash ready",
		}
	return {
		"backstep_refund": 0.78 + float(fencers) * 0.14 + float(mists) * 0.18 + float(combos) * 0.18,
		"feint_refund": 0.62 + float(interrupts + fencers + mists + combos) * 0.10,
		"vault_refund": 0.32 + float(fencers) * 0.08 + float(mists) * 0.10 + float(combos) * 0.08,
		"guard_refund": 0.20 + float(interrupts) * 0.08,
		"edge": 1 if fencers > 0 or mists > 0 or combos > 0 or interrupts > 0 else 0,
		"momentum": 1 + mini(mists + combos, 1) if affected >= 2 or kills > 0 or mists > 0 or combos > 0 else 0,
		"score_bonus": combos * 34 + fencers * 28 + mists * 34 + interrupts * 18 + kills * 30,
		"label": "Combo caught" if combos > 0 else ("Mist caught" if mists > 0 else ("Fencer read" if fencers > 0 else ("Shadow read" if affected > 0 else "Sash ready"))),
	}
