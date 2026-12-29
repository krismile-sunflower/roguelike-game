extends RefCounted

const LoadoutRules := preload("res://scripts/loadout_rules.gd")

const CACHE_REWARD_TYPES: Array[String] = [
	"smoke_cache",
	"frost_cache",
	"thaw_cache",
	"rain_cache",
	"antidote_cache",
	"purity_cache",
	"lantern_cache",
	"route_cache",
	"salve_cache",
	"rift_clamp_cache",
	"grounding_cache",
	"storm_cache",
	"mirror_cache",
	"flare_cache",
	"grave_salt_cache",
	"aegis_cache",
	"chime_cache",
	"hex_cache",
	"oath_cache",
	"parry_cache",
	"mender_cache",
	"hourglass_cache",
	"clock_cache",
	"prism_cache",
	"lockbreaker_cache",
	"glass_cache",
	"shatter_cache",
	"iron_thorn_cache",
	"bastion_cache",
	"sunder_cache",
	"seal_cache",
	"lance_cache",
	"line_cache",
	"rail_cache",
	"vault_cache",
	"anchor_cache",
	"blade_cache",
	"tempo_cache",
	"feint_cache",
	"wind_cache",
	"sweep_cache",
	"banner_cache",
	"whetstone_cache",
	"arc_cache",
	"boss_cache",
]

const COUNTER_REWARD_IDS: Array[String] = [
	"smoke_cache",
	"frost_cache",
	"thaw_cache",
	"rain_cache",
	"antidote_cache",
	"purity_cache",
	"lantern_cache",
	"route_cache",
	"salve_cache",
	"rift_clamp_cache",
	"grounding_cache",
	"storm_cache",
	"mirror_cache",
	"flare_cache",
	"grave_salt_cache",
	"aegis_cache",
	"chime_cache",
	"hex_cache",
	"oath_cache",
	"parry_cache",
	"mender_cache",
	"hourglass_cache",
	"clock_cache",
	"prism_cache",
	"lockbreaker_cache",
	"glass_cache",
	"shatter_cache",
	"iron_thorn_cache",
	"bastion_cache",
	"sunder_cache",
	"seal_cache",
	"lance_cache",
	"line_cache",
	"rail_cache",
	"anchor_cache",
	"boss_cache",
	"guard_mastery",
	"riposte_mastery",
	"sunder_mastery",
	"rune_cleave_mastery",
	"riposte_edge",
]

const TEMPO_REWARD_IDS: Array[String] = [
	"attack",
	"crit",
	"cleave",
	"tempo_blade",
	"dash_mastery",
	"whirl_mastery",
	"thrust_mastery",
	"crescent_mastery",
	"backstep_mastery",
	"vault_mastery",
	"feint_mastery",
	"vault_cache",
	"blade_cache",
	"tempo_cache",
	"feint_cache",
	"wind_cache",
	"sweep_cache",
	"banner_cache",
	"whetstone_cache",
	"arc_cache",
]

const SUSTAIN_REWARD_IDS: Array[String] = [
	"max_hp",
	"ward",
	"kill_heal",
	"potion_heal",
]


static func is_cache_reward_type(reward_type: String) -> bool:
	return CACHE_REWARD_TYPES.has(reward_type)


static func cache_item_types(reward: Dictionary) -> Array[String]:
	var item_types: Array[String] = []
	var primary_type := str(reward.get("item_type", ""))
	if primary_type != "":
		item_types.append(primary_type)
	for raw_item_type in reward.get("bonus_item_types", []):
		var item_type := str(raw_item_type)
		if item_type != "" and not item_types.has(item_type):
			item_types.append(item_type)
	if str(reward.get("id", "")) == "boss_cache" and not item_types.has("route_chalk"):
		item_types.append("route_chalk")
	return item_types


static func build_reward_choices(reward_pool: Array, count: int, level_threat_profile: Dictionary) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	if count <= 0:
		return choices

	var available: Array = reward_pool.duplicate(true)
	available.shuffle()
	var suggested_ids := adaptive_reward_ids(level_threat_profile)
	var lanes: Array[String] = ["counter", "tempo", "sustain"]

	for lane in lanes:
		if choices.size() >= count:
			break
		_take_first_suggested_in_lane(choices, available, suggested_ids, lane)

	for reward_id in suggested_ids:
		if choices.size() >= count:
			break
		var suggested_reward := _take_reward_by_id(available, reward_id)
		if suggested_reward.is_empty():
			continue
		_stamp_suggested_reward(suggested_reward, reward_id)
		choices.append(suggested_reward)

	for raw_reward in available:
		if choices.size() >= count:
			break
		var reward: Dictionary = raw_reward
		choices.append(reward.duplicate(true))

	return choices


static func adaptive_reward_ids(level_threat_profile: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	if int(level_threat_profile.get("ranged", 0)) >= 2:
		_append_unique_reward_id(ids, "smoke_cache")
		_append_unique_reward_id(ids, "dash_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "ward")
	if int(level_threat_profile.get("deadeye", 0)) > 0 or int(level_threat_profile.get("watcher", 0)) > 0 or int(level_threat_profile.get("sightline", 0)) > 0:
		_append_unique_reward_id(ids, "thrust_mastery")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "line_cache")
		_append_unique_reward_id(ids, "smoke_cache")
		_append_unique_reward_id(ids, "vault_mastery")
	if int(level_threat_profile.get("fire", 0)) >= 3:
		_append_unique_reward_id(ids, "rain_cache")
		_append_unique_reward_id(ids, "frost_cache")
		_append_unique_reward_id(ids, "max_hp")
	if int(level_threat_profile.get("cinder", 0)) > 0:
		_append_unique_reward_id(ids, "rain_cache")
		_append_unique_reward_id(ids, "frost_cache")
		_append_unique_reward_id(ids, "bastion_cache")
		_append_unique_reward_id(ids, "shatter_cache")
		_append_unique_reward_id(ids, "sunder_cache")
	if int(level_threat_profile.get("shock", 0)) > 0:
		_append_unique_reward_id(ids, "grounding_cache")
		if int(level_threat_profile.get("shock", 0)) >= 2:
			_append_unique_reward_id(ids, "storm_cache")
		_append_unique_reward_id(ids, "ward")
	if int(level_threat_profile.get("storm", 0)) > 0:
		_append_unique_reward_id(ids, "storm_cache")
		_append_unique_reward_id(ids, "grounding_cache")
		_append_unique_reward_id(ids, "arc_cache")
	if int(level_threat_profile.get("stormcharged", 0)) > 0:
		_append_unique_reward_id(ids, "storm_cache")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
	if int(level_threat_profile.get("frostbound", 0)) > 0:
		_append_unique_reward_id(ids, "thaw_cache")
		_append_unique_reward_id(ids, "frost_cache")
		_append_unique_reward_id(ids, "backstep_mastery")
		_append_unique_reward_id(ids, "crescent_mastery")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("miasma", 0)) > 0:
		_append_unique_reward_id(ids, "antidote_cache")
		_append_unique_reward_id(ids, "purity_cache")
		_append_unique_reward_id(ids, "frost_cache")
	if int(level_threat_profile.get("plague", 0)) > 0:
		_append_unique_reward_id(ids, "purity_cache")
		_append_unique_reward_id(ids, "antidote_cache")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("blightbound", 0)) > 0:
		_append_unique_reward_id(ids, "purity_cache")
		_append_unique_reward_id(ids, "antidote_cache")
		_append_unique_reward_id(ids, "whirl_mastery")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("mirror", 0)) > 0:
		_append_unique_reward_id(ids, "mirror_cache")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("shadow", 0)) > 0:
		_append_unique_reward_id(ids, "flare_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "wind_cache")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "backstep_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
	if int(level_threat_profile.get("mist_dance", 0)) > 0:
		_append_unique_reward_id(ids, "flare_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "smoke_cache")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "wind_cache")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "feint_mastery")
		_append_unique_reward_id(ids, "backstep_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
	if int(level_threat_profile.get("mirage", 0)) > 0:
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "wind_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "backstep_mastery")
		_append_unique_reward_id(ids, "feint_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
	if int(level_threat_profile.get("aerial", 0)) > 0:
		_append_unique_reward_id(ids, "wind_cache")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "backstep_mastery")
	if int(level_threat_profile.get("summon", 0)) > 0:
		_append_unique_reward_id(ids, "grave_salt_cache")
		_append_unique_reward_id(ids, "whirl_mastery")
		_append_unique_reward_id(ids, "chime_cache")
	if int(level_threat_profile.get("siphon", 0)) > 0:
		_append_unique_reward_id(ids, "aegis_cache")
		_append_unique_reward_id(ids, "ward")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("hex", 0)) > 0:
		_append_unique_reward_id(ids, "hex_cache")
		_append_unique_reward_id(ids, "chime_cache")
		_append_unique_reward_id(ids, "hourglass_cache")
		_append_unique_reward_id(ids, "guard_mastery")
		_append_unique_reward_id(ids, "tempo_cache")
	if int(level_threat_profile.get("oath", 0)) > 0:
		_append_unique_reward_id(ids, "oath_cache")
		_append_unique_reward_id(ids, "aegis_cache")
		_append_unique_reward_id(ids, "hourglass_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "riposte_mastery")
	if int(level_threat_profile.get("boss", 0)) > 0:
		_append_unique_reward_id(ids, "boss_cache")
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "sunder_cache")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
		_append_unique_reward_id(ids, "crescent_mastery")
	if int(level_threat_profile.get("time", 0)) > 0:
		if int(level_threat_profile.get("ward", 0)) > 0:
			_append_unique_reward_id(ids, "clock_cache")
		if int(level_threat_profile.get("prism", 0)) > 0:
			_append_unique_reward_id(ids, "prism_cache")
		_append_unique_reward_id(ids, "hourglass_cache")
		_append_unique_reward_id(ids, "chime_cache")
		_append_unique_reward_id(ids, "dash_mastery")
		_append_unique_reward_id(ids, "riposte_mastery")
	if int(level_threat_profile.get("prism", 0)) > 0:
		_append_unique_reward_id(ids, "prism_cache")
		if int(level_threat_profile.get("jailer", 0)) > 0:
			_append_unique_reward_id(ids, "lockbreaker_cache")
		if int(level_threat_profile.get("glass_support", 0)) > 0 or int(level_threat_profile.get("support", 0)) > 0:
			_append_unique_reward_id(ids, "glass_cache")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
	if int(level_threat_profile.get("lance", 0)) > 0:
		_append_unique_reward_id(ids, "thrust_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "lance_cache")
		_append_unique_reward_id(ids, "line_cache")
	if int(level_threat_profile.get("gate_lance", 0)) > 0:
		_append_unique_reward_id(ids, "line_cache")
		_append_unique_reward_id(ids, "lance_cache")
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "thrust_mastery")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "sunder_cache")
	if int(level_threat_profile.get("prism_lance", 0)) > 0:
		_append_unique_reward_id(ids, "line_cache")
		_append_unique_reward_id(ids, "lance_cache")
		_append_unique_reward_id(ids, "prism_cache")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "thrust_mastery")
		_append_unique_reward_id(ids, "route_cache")
	if int(level_threat_profile.get("rail_duel", 0)) > 0:
		_append_unique_reward_id(ids, "rail_cache")
		_append_unique_reward_id(ids, "line_cache")
		_append_unique_reward_id(ids, "thrust_mastery")
	if int(level_threat_profile.get("gallery", 0)) > 0:
		_append_unique_reward_id(ids, "line_cache")
		_append_unique_reward_id(ids, "thrust_mastery")
	if int(level_threat_profile.get("close", 0)) >= 3 or int(level_threat_profile.get("dojo", 0)) > 0:
		_append_unique_reward_id(ids, "sweep_cache")
		_append_unique_reward_id(ids, "crescent_mastery")
		_append_unique_reward_id(ids, "whirl_mastery")
		_append_unique_reward_id(ids, "tempo_cache")
	if int(level_threat_profile.get("dance", 0)) > 0:
		_append_unique_reward_id(ids, "sweep_cache")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "whetstone_cache")
	if int(level_threat_profile.get("combo", 0)) > 0:
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "wind_cache")
		_append_unique_reward_id(ids, "whetstone_cache")
	if int(level_threat_profile.get("echo_duel", 0)) > 0:
		_append_unique_reward_id(ids, "mirror_cache")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "crescent_mastery")
	if int(level_threat_profile.get("bind", 0)) > 0:
		_append_unique_reward_id(ids, "anchor_cache")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "smoke_cache")
	if int(level_threat_profile.get("rift", 0)) > 0:
		_append_unique_reward_id(ids, "salve_cache")
		_append_unique_reward_id(ids, "rift_clamp_cache")
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "parry_cache")
	if int(level_threat_profile.get("harvest", 0)) > 0:
		_append_unique_reward_id(ids, "rift_clamp_cache")
		_append_unique_reward_id(ids, "aegis_cache")
		_append_unique_reward_id(ids, "salve_cache")
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "sunder_cache")
		_append_unique_reward_id(ids, "shatter_cache")
		_append_unique_reward_id(ids, "bastion_cache")
	if int(level_threat_profile.get("break", 0)) > 0:
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "guard_mastery")
		_append_unique_reward_id(ids, "ward")
		_append_unique_reward_id(ids, "blade_cache")
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "sweep_cache")
	if int(level_threat_profile.get("brace", 0)) > 0:
		_append_unique_reward_id(ids, "bastion_cache")
		_append_unique_reward_id(ids, "iron_thorn_cache")
		_append_unique_reward_id(ids, "sunder_cache")
		_append_unique_reward_id(ids, "shatter_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "sunder_mastery")
		_append_unique_reward_id(ids, "blade_cache")
	if int(level_threat_profile.get("brace", 0)) > 0 and (int(level_threat_profile.get("ward", 0)) > 0 or int(level_threat_profile.get("command", 0)) > 0 or int(level_threat_profile.get("time", 0)) > 0):
		_append_unique_reward_id(ids, "rune_cleave_mastery")
		_append_unique_reward_id(ids, "guard_mastery")
	if int(level_threat_profile.get("hazard", 0)) >= 3:
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "seal_cache")
		if int(level_threat_profile.get("ward", 0)) > 0:
			_append_unique_reward_id(ids, "sunder_cache")
			_append_unique_reward_id(ids, "sunder_mastery")
			_append_unique_reward_id(ids, "rune_cleave_mastery")
		if int(level_threat_profile.get("rift", 0)) > 0:
			_append_unique_reward_id(ids, "salve_cache")
		_append_unique_reward_id(ids, "lantern_cache")
		_append_unique_reward_id(ids, "ward")
	if int(level_threat_profile.get("control", 0)) > 0:
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "lantern_cache")
		if int(level_threat_profile.get("fire", 0)) > 0:
			_append_unique_reward_id(ids, "rain_cache")
		_append_unique_reward_id(ids, "frost_cache")
		_append_unique_reward_id(ids, "smoke_cache")
		_append_unique_reward_id(ids, "parry_cache")
		_append_unique_reward_id(ids, "chime_cache")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "feint_mastery")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
		_append_unique_reward_id(ids, "feint_cache")
	if int(level_threat_profile.get("frost", 0)) > 0:
		_append_unique_reward_id(ids, "thaw_cache")
		_append_unique_reward_id(ids, "lantern_cache")
		_append_unique_reward_id(ids, "route_cache")
	if int(level_threat_profile.get("commander", 0)) > 0:
		_append_unique_reward_id(ids, "banner_cache")
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "crescent_mastery")
		_append_unique_reward_id(ids, "rune_cleave_mastery")
		_append_unique_reward_id(ids, "arc_cache")
		_append_unique_reward_id(ids, "mender_cache")
	if int(level_threat_profile.get("command", 0)) > 0:
		_append_unique_reward_id(ids, "banner_cache")
		_append_unique_reward_id(ids, "chime_cache")
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "crescent_mastery")
		_append_unique_reward_id(ids, "arc_cache")
	if int(level_threat_profile.get("frontline", 0)) >= 3 or int(level_threat_profile.get("ambush", 0)) > 0:
		_append_unique_reward_id(ids, "backstep_mastery")
		_append_unique_reward_id(ids, "vault_mastery")
		_append_unique_reward_id(ids, "riposte_mastery")
		_append_unique_reward_id(ids, "whirl_mastery")
		_append_unique_reward_id(ids, "tempo_blade")
		_append_unique_reward_id(ids, "cleave")
		_append_unique_reward_id(ids, "route_cache")
		_append_unique_reward_id(ids, "vault_cache")
		_append_unique_reward_id(ids, "blade_cache")
		_append_unique_reward_id(ids, "tempo_cache")
		_append_unique_reward_id(ids, "feint_mastery")
		_append_unique_reward_id(ids, "feint_cache")
		_append_unique_reward_id(ids, "sweep_cache")
		_append_unique_reward_id(ids, "whetstone_cache")
		_append_unique_reward_id(ids, "arc_cache")
	if int(level_threat_profile.get("support", 0)) > 0:
		_append_unique_reward_id(ids, "mender_cache")
		if int(level_threat_profile.get("glass_support", 0)) > 0 or int(level_threat_profile.get("prism", 0)) > 0:
			_append_unique_reward_id(ids, "glass_cache")
		if int(level_threat_profile.get("ward", 0)) > 0:
			_append_unique_reward_id(ids, "shatter_cache")
			_append_unique_reward_id(ids, "sunder_cache")
			_append_unique_reward_id(ids, "seal_cache")
			_append_unique_reward_id(ids, "sunder_mastery")
			_append_unique_reward_id(ids, "rune_cleave_mastery")
			_append_unique_reward_id(ids, "crescent_mastery")
		_append_unique_reward_id(ids, "crit")
		_append_unique_reward_id(ids, "riposte_edge")
	return ids


static func adaptive_reward_reason(reward_id: String) -> String:
	match reward_id:
		"smoke_cache", "dash_mastery", "vault_mastery", "vault_cache":
			return "Vs ranged/control"
		"rain_cache":
			return "Vs fire lanes"
		"frost_cache":
			return "Vs fire/snares"
		"thaw_cache":
			return "Vs frost snares"
		"antidote_cache":
			return "Vs miasma"
		"purity_cache":
			return "Vs plague miasma"
		"route_cache":
			return "Vs pressure"
		"salve_cache":
			return "Vs rifts"
		"rift_clamp_cache":
			return "Vs harvest rifts"
		"lantern_cache":
			return "Vs traps/snares"
		"anchor_cache":
			return "Vs chains"
		"grounding_cache":
			return "Vs shock"
		"storm_cache":
			return "Vs storm conduits"
		"mirror_cache":
			return "Vs mirror"
		"flare_cache":
			return "Vs ambush/mist"
		"grave_salt_cache":
			return "Vs summons"
		"aegis_cache":
			return "Vs siphons"
		"hourglass_cache":
			return "Vs time/hex"
		"clock_cache":
			return "Vs wardens"
		"prism_cache":
			return "Vs prism locks"
		"lockbreaker_cache":
			return "Vs jailer locks"
		"glass_cache":
			return "Vs glass support"
		"chime_cache":
			return "Vs command/hex"
		"banner_cache":
			return "Vs command"
		"hex_cache":
			return "Vs hex marks"
		"oath_cache":
			return "Vs oath pressure"
		"parry_cache":
			return "Vs windups"
		"boss_cache":
			return "Vs boss lanes"
		"mender_cache":
			return "Vs menders"
		"shatter_cache":
			return "Vs wards/brace"
		"iron_thorn_cache":
			return "Vs thorn brace"
		"bastion_cache":
			return "Vs bastions"
		"sunder_cache":
			return "Vs armor/runes"
		"seal_cache":
			return "Vs seals/wards"
		"rail_cache":
			return "Vs rail duels"
		"thrust_mastery", "lance_cache", "line_cache":
			return "Vs lanes"
		"riposte_mastery", "guard_mastery":
			return "Vs counter reads"
		"feint_mastery", "feint_cache", "wind_cache":
			return "Vs close pressure"
		"sunder_mastery", "rune_cleave_mastery":
			return "Vs wards/runes"
		"ward", "max_hp":
			return "Survival"
		"whirl_mastery", "crescent_mastery", "backstep_mastery", "vault_mastery", "tempo_blade", "cleave", "vault_cache", "blade_cache", "tempo_cache", "sweep_cache", "banner_cache", "whetstone_cache", "arc_cache":
			return "Vs packs"
		"crit", "riposte_edge":
			return "对抗回复"
	return "局势推荐"


static func build_curated_reward_choices(core_pool: Array, count: int, slot_c: String, slot_v: String, threat_profile: Dictionary = {}) -> Array[Dictionary]:
	var relevant_core: Array[Dictionary] = []
	for raw in core_pool:
		var item: Dictionary = raw
		var rid := str(item.get("id", ""))
		if not LoadoutRules.is_mastery_relevant(rid, slot_c, slot_v):
			continue
		relevant_core.append(item.duplicate(true))
	relevant_core.shuffle()

	var swap_pool := LoadoutRules.build_slot_swap_rewards(slot_c, slot_v)
	swap_pool.shuffle()

	var choices: Array[Dictionary] = []
	var used_types: Dictionary = {}

	for item in relevant_core:
		if choices.size() >= count:
			break
		var rtype := str(item.get("type", ""))
		if rtype == "attack" or rtype == "crit" or rtype == "cleave" or rtype == "tempo_blade" or rtype == "max_hp" or rtype == "ward":
			var copy := item.duplicate(true)
			if int(threat_profile.get("ranged", 0)) >= 2 and rtype == "ward":
				copy["suggested"] = true
				copy["suggested_reason"] = "远程高压推荐"
			choices.append(copy)
			used_types[_curated_bucket(rtype)] = true
			break

	var picked_skill := false
	if not swap_pool.is_empty() and (randf() < 0.55 or relevant_core.size() < count):
		var swap_card: Dictionary = swap_pool[0].duplicate(true)
		swap_card["suggested"] = true
		swap_card["suggested_reason"] = "战技构筑"
		choices.append(swap_card)
		used_types["skill"] = true
		picked_skill = true
	if not picked_skill:
		for item in relevant_core:
			if _curated_bucket(str(item.get("type", ""))) == "skill" and not _choices_has_id(choices, str(item.get("id", ""))):
				choices.append(item.duplicate(true))
				used_types["skill"] = true
				break

	for item in relevant_core:
		if choices.size() >= count:
			break
		var iid := str(item.get("id", ""))
		if _choices_has_id(choices, iid):
			continue
		var bucket := _curated_bucket(str(item.get("type", "")))
		if used_types.has(bucket):
			continue
		used_types[bucket] = true
		choices.append(item.duplicate(true))

	for item in relevant_core:
		if choices.size() >= count:
			break
		var iid := str(item.get("id", ""))
		if not _choices_has_id(choices, iid):
			choices.append(item.duplicate(true))

	return choices


static func _choices_has_id(choices: Array[Dictionary], target_id: String) -> bool:
	for c in choices:
		if str(c.get("id", "")) == target_id:
			return true
	return false


static func _curated_bucket(reward_type: String) -> String:
	match reward_type:
		"attack", "crit", "cleave", "tempo_blade":
			return "combat"
		"max_hp", "ward", "kill_heal", "potion_heal":
			return "sustain"
		"swap_skill", "dash_mastery", "guard_mastery", "riposte_edge", "whirl_mastery", "thrust_mastery", "crescent_mastery", "backstep_mastery", "vault_mastery", "riposte_mastery", "sunder_mastery", "feint_mastery", "rune_cleave_mastery":
			return "skill"
		"supply_pack":
			return "supply"
	return reward_type


static func reward_card_profile(reward: Dictionary, state: Dictionary) -> Dictionary:
	var reward_type := str(reward.get("type", ""))
	var preview := reward_preview_text(reward, state)
	var suggest_text := str(reward.get("suggested_reason", "")) if bool(reward.get("suggested", false)) else ""
	return {
		"title": reward_title(reward, state),
		"description": reward_description(reward, state),
		"preview": preview,
		"suggest_text": suggest_text,
		"type": reward_type,
	}


static func reward_title(reward: Dictionary, state: Dictionary = {}) -> String:
	var reward_id := str(reward.get("id", ""))
	var item_type := str(reward.get("item_type", ""))
	if reward_id == "boss_cache":
		return "首领战利补给"
	if is_cache_reward_type(str(reward.get("type", ""))):
		return _item_name(item_type, state) + " 补给"
	match reward_id:
		"attack":
			return "锋刃祝福"
		"max_hp":
			return "余烬护身"
		"move_speed":
			return "轻灵步伐"
		"potion_heal":
			return "药剂熟手"
		"kill_heal":
			return "战后喘息"
		"crit":
			return "专注刃路"
		"cleave":
			return "横扫余势"
		"tempo_blade":
			return "节奏终结"
		"dash_mastery":
			return "折步冲刺"
		"ward":
			return "井辉护符"
		"guard_mastery":
			return "固守架势"
		"whirl_mastery":
			return "旋风精通"
		"thrust_mastery":
			return "突刺精通"
		"crescent_mastery":
			return "新月精通"
		"backstep_mastery":
			return "后撤精通"
		"vault_mastery":
			return "跃击精通"
		"riposte_mastery":
			return "反手精通"
		"sunder_mastery":
			return "破甲精通"
		"feint_mastery":
			return "虚晃精通"
		"rune_cleave_mastery":
			return "符文斩精通"
		"riposte_edge":
			return "弹反利刃"
	return str(reward.get("title", "祝福"))


static func reward_description(reward: Dictionary, state: Dictionary = {}) -> String:
	var reward_id := str(reward.get("id", ""))
	var reward_type := str(reward.get("type", ""))
	if reward_type == "swap_skill" or reward_type == "supply_pack":
		return str(reward.get("description", ""))
	var amount: Variant = reward.get("amount", 0)
	var item_type := str(reward.get("item_type", ""))
	if reward_id == "boss_cache":
		return "下层入口准备弧光棱镜与行路粉笔。"
	if is_cache_reward_type(reward_type):
		return "下层入口额外放置 1 份" + _item_name(item_type, state) + "。"
	match reward_id:
		"attack":
			return "基础近战攻击力 +" + str(amount) + "。"
		"max_hp":
			return "最大生命 +" + str(amount) + "，并等量恢复当前生命。"
		"move_speed":
			return "连续移动步进间隔 -" + str(snappedf(float(amount), 0.001)) + " 秒。"
		"potion_heal":
			return "生命药水恢复量额外 +" + str(amount) + "。"
		"kill_heal":
			return "击杀敌人有 " + str(int(round(float(amount) * 100.0))) + "% 概率恢复 1 点生命。"
		"crit":
			return "近战命中暴击概率提升 +" + str(int(round(float(amount) * 100.0))) + "%。"
		"cleave":
			return "近战命中时对目标相邻敌人溅射 +" + str(amount) + " 点伤害。"
		"tempo_blade":
			return "第 3 段终结技额外溅射 1 点伤害，并缩短格挡冷却。"
		"dash_mastery":
			return "短冲刺冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"ward":
			return "立刻获得 " + str(amount) + " 层伤害屏障。"
		"guard_mastery":
			return "[F] 举盾格挡冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"whirl_mastery":
			return "[E] 旋风斩冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"thrust_mastery":
			return "[Q] 专注突刺冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"crescent_mastery":
			return "新月斩冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"backstep_mastery":
			return "后撤斩冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"vault_mastery":
			return "跃击冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"riposte_mastery":
			return "反手斩冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"sunder_mastery":
			return "破甲击冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"feint_mastery":
			return "空步虚晃冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"rune_cleave_mastery":
			return "符文斩冷却 -" + str(snappedf(float(amount), 0.01)) + " 秒。"
		"riposte_edge":
			return "格挡弹反成功时的反击伤害 +" + str(amount) + "。"
	return str(reward.get("description", ""))


static func reward_preview_text(reward: Dictionary, state: Dictionary) -> String:
	var reward_type := str(reward.get("type", ""))
	if reward_type == "swap_skill":
		var target_key := "C" if str(reward.get("target_slot", "c")) == "c" else "V"
		var skill_meta := LoadoutRules.get_skill_meta(str(reward.get("skill_id", "")))
		return "装配至 [" + target_key + "] 槽 · 冷却 " + str(snappedf(maxf(1.0, float(skill_meta.get("cooldown", 2.0)) - float(reward.get("cooldown_bonus", 0.25))), 0.1)) + "s"
	if reward_type == "supply_pack":
		return "立即放入 1/2/3 消耗品快捷槽"
	if str(reward.get("id", "")) == "boss_cache":
		return "下层入口：弧光棱镜 + 行路粉笔"
	if is_cache_reward_type(reward_type):
		return "下层入口：" + _cache_item_names(reward, state)

	var reward_id := str(reward.get("id", ""))
	var amount: Variant = reward.get("amount", 0)
	match reward_id:
		"attack":
			return "攻击 " + str(int(state.get("player_attack", 0))) + " → " + str(int(state.get("player_attack", 0)) + int(amount))
		"max_hp":
			return "生命上限 " + str(int(state.get("player_max_hp", 0))) + " → " + str(int(state.get("player_max_hp", 0)) + int(amount))
		"move_speed":
			return "步进 " + str(snappedf(float(state.get("player_step_interval", 0.0)), 0.001)) + "s → " + str(snappedf(maxf(float(state.get("min_player_step_interval", 0.0)), float(state.get("player_step_interval", 0.0)) - float(amount)), 0.001)) + "s"
		"potion_heal":
			return "药水 +" + str(int(state.get("potion_heal_amount", 0))) + " → +" + str(int(state.get("potion_heal_amount", 0)) + int(amount))
		"kill_heal":
			return "击杀回血 " + str(int(round(float(state.get("kill_heal_chance", 0.0)) * 100.0))) + "% → " + str(int(round((float(state.get("kill_heal_chance", 0.0)) + float(amount)) * 100.0))) + "%"
		"crit":
			return "暴击 " + str(int(round(float(state.get("player_crit_chance", 0.0)) * 100.0))) + "% → " + str(int(round((float(state.get("player_crit_chance", 0.0)) + float(amount)) * 100.0))) + "%"
		"cleave":
			return "溅射 +" + str(int(state.get("player_cleave_damage", 0))) + " → +" + str(int(state.get("player_cleave_damage", 0)) + int(amount))
		"tempo_blade":
			return "终结溅射 +" + str(int(state.get("player_finisher_cleave_bonus", 0))) + " → +" + str(int(state.get("player_finisher_cleave_bonus", 0)) + int(amount))
		"dash_mastery":
			return _cooldown_preview("冲刺", state, "dash_cooldown_max", amount, 0.8)
		"guard_mastery":
			return _cooldown_preview("格挡", state, "player_guard_cooldown_max", amount, 1.15)
		"whirl_mastery":
			return _cooldown_preview("旋风", state, "whirl_cooldown_max", amount, 1.45)
		"thrust_mastery":
			return _cooldown_preview("突刺", state, "focus_thrust_cooldown_max", amount, 1.05)
		"crescent_mastery":
			return _cooldown_preview("新月", state, "crescent_cooldown_max", amount, 1.35)
		"backstep_mastery":
			return _cooldown_preview("后撤", state, "backstep_cooldown_max", amount, 1.10)
		"vault_mastery":
			return _cooldown_preview("跃击", state, "vault_cooldown_max", amount, 1.20)
		"riposte_mastery":
			return _cooldown_preview("反手", state, "riposte_cooldown_max", amount, 0.95)
		"sunder_mastery":
			return _cooldown_preview("破甲", state, "sunder_cooldown_max", amount, 1.15)
		"feint_mastery":
			return _cooldown_preview("虚晃", state, "feint_cooldown_max", amount, 0.95)
		"rune_cleave_mastery":
			return _cooldown_preview("符文斩", state, "rune_cleave_cooldown_max", amount, 1.05)
		"riposte_edge":
			return "弹反加伤 +" + str(int(state.get("player_guard_counter_bonus", 0))) + " → +" + str(int(state.get("player_guard_counter_bonus", 0)) + int(amount))
		"ward":
			return "屏障 " + str(int(state.get("player_barrier_charges", 0))) + " → " + str(int(state.get("player_barrier_charges", 0)) + int(amount))
	return ""


static func reward_apply_log(reward: Dictionary, state: Dictionary = {}) -> String:
	var reward_id := str(reward.get("id", ""))
	if reward_id == "boss_cache":
		return "已备好首领战利补给，将在下层入口等待。"
	if is_cache_reward_type(str(reward.get("type", ""))):
		return "已备好" + _cache_item_names(reward, state) + "，将在下层入口等待。"
	match reward_id:
		"attack":
			return "祝福生效：攻击力 +" + str(reward.get("amount", 0)) + "。"
		"max_hp":
			return "祝福生效：最大生命 +" + str(reward.get("amount", 0)) + "。"
		"move_speed":
			return "祝福生效：移动步伐更轻快。"
		"potion_heal":
			return "祝福生效：药水恢复 +" + str(reward.get("amount", 0)) + "。"
		"kill_heal":
			return "祝福生效：击杀有概率回血。"
		"crit":
			return "祝福生效：暴击概率提升。"
		"cleave":
			return "祝福生效：近战会溅射相邻敌人。"
		"ward":
			return "祝福生效：获得 " + str(reward.get("amount", 0)) + " 层屏障。"
	return "祝福生效：" + reward_title(reward, state) + "。"


static func _append_unique_reward_id(ids: Array[String], reward_id: String) -> void:
	if not ids.has(reward_id):
		ids.append(reward_id)


static func _take_first_suggested_in_lane(choices: Array[Dictionary], available: Array, suggested_ids: Array[String], lane: String) -> void:
	for reward_id in suggested_ids:
		if _reward_lane(reward_id) != lane:
			continue
		var reward := _take_reward_by_id(available, reward_id)
		if reward.is_empty():
			continue
		_stamp_suggested_reward(reward, reward_id)
		choices.append(reward)
		return


static func _reward_lane(reward_id: String) -> String:
	if COUNTER_REWARD_IDS.has(reward_id):
		return "counter"
	if TEMPO_REWARD_IDS.has(reward_id):
		return "tempo"
	if SUSTAIN_REWARD_IDS.has(reward_id):
		return "sustain"
	return "general"


static func _take_reward_by_id(available: Array, reward_id: String) -> Dictionary:
	for i in range(available.size()):
		var reward: Dictionary = available[i]
		if str(reward.get("id", "")) == reward_id:
			available.remove_at(i)
			return reward.duplicate(true)
	return {}


static func _stamp_suggested_reward(reward: Dictionary, reward_id: String) -> void:
	reward["suggested"] = true
	reward["suggested_reason"] = adaptive_reward_reason(reward_id)
	reward["suggested_lane"] = _reward_lane(reward_id)


static func _cooldown_preview(label: String, state: Dictionary, key: String, amount, floor_value: float) -> String:
	var current := float(state.get(key, 0.0))
	var next_value := maxf(floor_value, current - float(amount))
	return label + " " + str(snappedf(current, 0.1)) + "s -> " + str(snappedf(next_value, 0.1)) + "s"


static func _cache_item_names(reward: Dictionary, state: Dictionary) -> String:
	var names := PackedStringArray()
	for item_type in cache_item_types(reward):
		names.append(_item_name(item_type, state))
	return " + ".join(names)


static func _item_name(item_type: String, state: Dictionary) -> String:
	var item_names: Dictionary = state.get("item_names", {})
	return str(item_names.get(item_type, item_type.capitalize()))
