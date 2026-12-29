extends RefCounted

const ROOM_LEGEND_PRIORITY: Array[String] = ["hazard", "ambush", "overlook", "gallery", "command", "bastion", "armory", "dojo", "forge", "shrine", "scout", "waystone", "treasure", "fountain"]


static func reward_type_color(reward_type: String) -> Color:
	match reward_type:
		"attack", "crit", "cleave", "tempo_blade":
			return Color(1.0, 0.46, 0.30, 1.0)
		"max_hp", "ward", "kill_heal", "potion_heal":
			return Color(1.0, 0.82, 0.28, 1.0)
		"move_speed", "dash_mastery":
			return Color(0.48, 0.94, 0.86, 1.0)
		"guard_mastery", "riposte_edge", "whirl_mastery", "thrust_mastery", "crescent_mastery", "backstep_mastery", "vault_mastery", "riposte_mastery", "sunder_mastery", "feint_mastery", "rune_cleave_mastery":
			return Color(0.54, 0.94, 1.0, 1.0)
		"swap_skill":
			return Color(0.98, 0.78, 0.34, 1.0)
		"supply_pack":
			return Color(0.46, 0.88, 0.56, 1.0)
		"smoke_cache", "frost_cache", "thaw_cache", "rain_cache", "antidote_cache", "purity_cache", "lantern_cache", "route_cache", "salve_cache", "rift_clamp_cache", "grounding_cache", "storm_cache", "mirror_cache", "flare_cache", "grave_salt_cache", "aegis_cache", "chime_cache", "hex_cache", "oath_cache", "parry_cache", "mender_cache", "hourglass_cache", "clock_cache", "prism_cache", "lockbreaker_cache", "glass_cache", "shatter_cache", "iron_thorn_cache", "bastion_cache", "sunder_cache", "seal_cache", "lance_cache", "line_cache", "rail_cache", "vault_cache", "anchor_cache", "blade_cache", "tempo_cache", "feint_cache", "wind_cache", "sweep_cache", "banner_cache", "whetstone_cache", "arc_cache", "boss_cache":
			return Color(0.72, 1.0, 0.86, 1.0)
		_:
			return Color(0.82, 0.76, 0.96, 1.0)


static func reward_type_label(reward_type: String) -> String:
	match reward_type:
		"attack", "crit", "cleave", "tempo_blade":
			return "战斗"
		"max_hp", "ward":
			return "防御"
		"kill_heal", "potion_heal":
			return "续航"
		"move_speed", "dash_mastery":
			return "机动"
		"whirl_mastery", "thrust_mastery", "crescent_mastery", "backstep_mastery", "vault_mastery", "riposte_mastery", "sunder_mastery", "feint_mastery", "rune_cleave_mastery":
			return "战技专精"
		"guard_mastery", "riposte_edge":
			return "格挡反制"
		"swap_skill":
			return "战技换装"
		"supply_pack":
			return "战术补给"
		"smoke_cache", "frost_cache", "thaw_cache", "rain_cache", "antidote_cache", "purity_cache", "lantern_cache", "route_cache", "salve_cache", "rift_clamp_cache", "grounding_cache", "storm_cache", "mirror_cache", "flare_cache", "grave_salt_cache", "aegis_cache", "chime_cache", "hex_cache", "oath_cache", "parry_cache", "mender_cache", "hourglass_cache", "clock_cache", "prism_cache", "lockbreaker_cache", "glass_cache", "shatter_cache", "iron_thorn_cache", "bastion_cache", "sunder_cache", "seal_cache", "lance_cache", "line_cache", "rail_cache", "vault_cache", "anchor_cache", "blade_cache", "tempo_cache", "feint_cache", "wind_cache", "sweep_cache", "banner_cache", "whetstone_cache", "arc_cache", "boss_cache":
			return "备战补给"
		_:
			return "祝福"


static func normal_attack_read_flourish_profile(read_style: String, base_color: Color, alpha: float, width: float) -> Dictionary:
	var slash_color := Color(base_color.r, base_color.g, base_color.b, alpha)
	var accent_color := Color(1.0, 0.90, 0.42, alpha * 0.62)
	match read_style:
		"jailer_break":
			return {
				"marks": [
					_read_flourish_mark(-19.0, -12.0, -19.0, 20.0, slash_color, width, 0.18),
					_read_flourish_mark(19.0, -12.0, 19.0, 20.0, slash_color, width, 0.18),
					_read_flourish_mark(-24.0, 3.0, 24.0, 3.0, accent_color, width * 0.78, 0.16),
				],
			}
		"glass_mender_break":
			return {
				"marks": [
					_read_flourish_mark(-22.0, -5.0, 22.0, 13.0, slash_color, width, 0.18),
					_read_flourish_mark(18.0, -11.0, -18.0, 17.0, Color(0.62, 1.0, 0.86, alpha * 0.72), width * 0.72, 0.16),
					_read_flourish_mark(-14.0, 2.0, 14.0, 2.0, accent_color, width * 0.54, 0.14),
				],
			}
		"support_break":
			return {
				"marks": [
					_read_flourish_mark(-24.0, 0.0, 24.0, 8.0, slash_color, width, 0.17),
					_read_flourish_mark(-14.0, -9.0, 14.0, -3.0, Color(0.72, 1.0, 0.70, alpha * 0.60), width * 0.62, 0.15),
				],
			}
		"prism_break":
			return {
				"marks": [
					_read_flourish_mark(-24.0, 0.0, 0.0, 22.0, slash_color, width, 0.18),
					_read_flourish_mark(24.0, 0.0, 0.0, 22.0, Color(base_color.r, base_color.g, base_color.b, alpha * 0.72), width * 0.72, 0.16),
					_read_flourish_mark(0.0, -18.0, 18.0, 0.0, accent_color, width * 0.58, 0.15),
				],
			}
		"command_break", "commander_cut":
			return {
				"marks": [
					_read_flourish_mark(-22.0, -10.0, 20.0, 14.0, slash_color, width, 0.17),
					_read_flourish_mark(-8.0, 18.0, 22.0, 2.0, Color(1.0, 0.70, 0.92, alpha * 0.66), width * 0.68, 0.15),
				],
			}
		"rift_break", "runebound_cut":
			return {
				"marks": [
					_read_flourish_mark(-24.0, -7.0, 20.0, 17.0, slash_color, width, 0.18),
					_read_flourish_mark(14.0, -13.0, -16.0, 19.0, Color(1.0, 0.72, 0.24, alpha * 0.72), width * 0.74, 0.16),
					_read_flourish_mark(0.0, -18.0, 0.0, 22.0, Color(0.92, 0.72, 1.0, alpha * 0.52), width * 0.56, 0.15),
				],
			}
		"cinder_break", "ash_bulwark_break", "gate_lance_break", "bulwark_cut":
			return {
				"marks": [
					_read_flourish_mark(-25.0, -10.0, 23.0, 16.0, slash_color, width, 0.18),
					_read_flourish_mark(20.0, -11.0, -18.0, 19.0, Color(1.0, 0.84, 0.30, alpha * 0.70), width * 0.76, 0.16),
					_read_flourish_mark(-3.0, -22.0, 3.0, 24.0, Color(0.92, 0.72, 1.0, alpha * 0.48), width * 0.58, 0.15),
				],
			}
		"rail_duel_break", "pike_line_break", "deadeye_break", "prism_lance_break":
			return {
				"marks": [
					_read_flourish_mark(0.0, -28.0, 0.0, 32.0, slash_color, width * 0.95, 0.17),
					_read_flourish_mark(-9.0, -23.0, -9.0, 27.0, Color(base_color.r, base_color.g, base_color.b, alpha * 0.58), width * 0.56, 0.15),
					_read_flourish_mark(9.0, -21.0, 9.0, 25.0, Color(1.0, 0.90, 0.42, alpha * 0.48), width * 0.48, 0.14),
					_read_flourish_mark(-21.0, 2.0, 21.0, 2.0, accent_color, width * 0.42, 0.13),
				],
			}
		"echo_duelist_break", "blade_dancer_break", "shadow_fencer_break", "vault_skulker_break":
			return {
				"marks": [
					_read_flourish_mark(-25.0, -14.0, 21.0, 18.0, slash_color, width * 0.86, 0.15),
					_read_flourish_mark(21.0, -13.0, -17.0, 16.0, Color(0.72, 1.0, 0.92, alpha * 0.62), width * 0.64, 0.14),
					_read_flourish_mark(-18.0, 7.0, 18.0, 7.0, Color(0.92, 0.74, 1.0, alpha * 0.48), width * 0.46, 0.12),
				],
			}
		"plague_cut", "miasma_cut", "blight_cut":
			return {
				"marks": [
					_read_flourish_mark(-25.0, -5.0, 23.0, 15.0, slash_color, width, 0.18),
					_read_flourish_mark(18.0, -14.0, -18.0, 18.0, Color(0.58, 1.0, 0.36, alpha * 0.72), width * 0.74, 0.16),
					_read_flourish_mark(0.0, -19.0, 0.0, 20.0, Color(1.0, 0.92, 0.42, alpha * 0.46), width * 0.54, 0.15),
				],
			}
		"mirage_cut", "mist_dancer_break", "swift_cut":
			return {
				"marks": [
					_read_flourish_mark(-24.0, -13.0, 18.0, 17.0, slash_color, width, 0.15),
					_read_flourish_mark(23.0, -10.0, -16.0, 15.0, Color(0.92, 0.74, 1.0, alpha * 0.68), width * 0.70, 0.14),
					_read_flourish_mark(-5.0, -22.0, 9.0, 23.0, Color(0.72, 1.0, 0.96, alpha * 0.42), width * 0.48, 0.12),
				],
			}
		"frost_cut", "thaw_cut", "snare_cut", "frostbound_cut", "volatile_cut":
			return {
				"marks": [
					_read_flourish_mark(0.0, -22.0, 0.0, 26.0, slash_color, width, 0.18),
					_read_flourish_mark(-16.0, -10.0, 16.0, 20.0, Color(0.72, 1.0, 0.94, alpha * 0.64), width * 0.64, 0.16),
					_read_flourish_mark(18.0, -8.0, -18.0, 14.0, Color(1.0, 0.92, 0.50, alpha * 0.38), width * 0.48, 0.14),
				],
			}
		"storm_cut":
			return {
				"marks": [
					_read_flourish_mark(0.0, -24.0, 0.0, 28.0, slash_color, width, 0.18),
					_read_flourish_mark(-22.0, -7.0, 20.0, 18.0, Color(0.72, 1.0, 1.0, alpha * 0.70), width * 0.74, 0.16),
					_read_flourish_mark(21.0, -10.0, -19.0, 16.0, Color(1.0, 0.90, 0.42, alpha * 0.50), width * 0.58, 0.15),
				],
			}
		"conduit_cut":
			return {
				"marks": [
					_read_flourish_mark(0.0, -20.0, 0.0, 24.0, slash_color, width, 0.17),
					_read_flourish_mark(-18.0, -6.0, 18.0, 13.0, Color(0.72, 1.0, 1.0, alpha * 0.58), width * 0.66, 0.15),
					_read_flourish_mark(16.0, -9.0, -14.0, 12.0, Color(1.0, 0.90, 0.42, alpha * 0.34), width * 0.44, 0.13),
				],
			}
		"boss_counter_read":
			return {
				"marks": [
					_read_flourish_mark(-27.0, -14.0, 25.0, 18.0, slash_color, width * 1.08, 0.19),
					_read_flourish_mark(25.0, -14.0, -23.0, 20.0, Color(1.0, 0.78, 0.24, alpha * 0.82), width * 0.92, 0.17),
					_read_flourish_mark(0.0, -27.0, 0.0, 30.0, Color(0.70, 1.0, 0.92, alpha * 0.66), width * 0.66, 0.15),
					_read_flourish_mark(-19.0, 8.0, 19.0, 8.0, Color(1.0, 0.92, 0.48, alpha * 0.48), width * 0.54, 0.14),
				],
			}
		_:
			return {}


static func item_resource_feedback_profile(item_type: String, resource_key: String, amount: int, index: int = 0) -> Dictionary:
	if amount <= 0:
		return {}
	var item_bias := 0.0
	if item_type == "route_chalk":
		item_bias = 0.16
	elif item_type == "arc_prism":
		item_bias = 0.24
	elif item_type == "glass_prism":
		item_bias = 0.22
	elif item_type == "prism_needle":
		item_bias = 0.24
	elif item_type == "lockbreaker_key":
		item_bias = 0.18
	elif item_type == "storm_glass":
		item_bias = 0.34
	elif item_type == "shatter_orb":
		item_bias = 0.26
	elif item_type == "iron_thorn":
		item_bias = 0.24
	elif item_type == "bastion_chisel":
		item_bias = 0.28
	elif item_type == "sunder_glyph":
		item_bias = 0.30
	elif item_type == "seal_charm":
		item_bias = 0.22
	elif item_type == "lance_charm":
		item_bias = 0.22
	elif item_type == "line_sigil":
		item_bias = 0.24
	elif item_type == "rail_spike":
		item_bias = 0.28
	elif item_type == "grounding_rod":
		item_bias = 0.28
	elif item_type == "rain_charm":
		item_bias = 0.24
	elif item_type == "frost_vial":
		item_bias = 0.24
	elif item_type == "thaw_charm":
		item_bias = 0.20
	elif item_type == "smoke_bomb":
		item_bias = 0.22
	elif item_type == "antidote_herb":
		item_bias = 0.18
	elif item_type == "purity_salt":
		item_bias = 0.26
	elif item_type == "combo_orb":
		item_bias = 0.30
	elif item_type == "echo_mark":
		item_bias = 0.28
	elif item_type == "blade_oil":
		item_bias = 0.26
	elif item_type == "sweep_seal":
		item_bias = 0.24
	var accent_color := Color(0.70, 1.0, 0.92, 1.0)
	if item_type == "arc_prism":
		accent_color = Color(0.92, 0.78, 1.0, 1.0)
	elif item_type == "glass_prism":
		accent_color = Color(0.82, 1.0, 1.0, 1.0)
	elif item_type == "prism_needle":
		accent_color = Color(0.86, 1.0, 1.0, 1.0)
	elif item_type == "lockbreaker_key":
		accent_color = Color(1.0, 0.88, 0.42, 1.0)
	elif item_type == "storm_glass":
		accent_color = Color(0.62, 1.0, 1.0, 1.0)
	elif item_type == "shatter_orb":
		accent_color = Color(1.0, 0.82, 0.28, 1.0)
	elif item_type == "iron_thorn":
		accent_color = Color(1.0, 0.58, 0.24, 1.0)
	elif item_type == "bastion_chisel":
		accent_color = Color(1.0, 0.70, 0.24, 1.0)
	elif item_type == "sunder_glyph":
		accent_color = Color(1.0, 0.40, 0.22, 1.0)
	elif item_type == "seal_charm":
		accent_color = Color(0.58, 1.0, 0.74, 1.0)
	elif item_type == "lance_charm":
		accent_color = Color(0.68, 1.0, 0.90, 1.0)
	elif item_type == "line_sigil":
		accent_color = Color(1.0, 0.84, 0.30, 1.0)
	elif item_type == "rail_spike":
		accent_color = Color(0.58, 0.96, 1.0, 1.0)
	elif item_type == "grounding_rod":
		accent_color = Color(0.72, 1.0, 1.0, 1.0)
	elif item_type == "rain_charm":
		accent_color = Color(0.56, 0.94, 1.0, 1.0)
	elif item_type == "frost_vial":
		accent_color = Color(0.62, 0.96, 1.0, 1.0)
	elif item_type == "thaw_charm":
		accent_color = Color(1.0, 0.88, 0.46, 1.0)
	elif item_type == "smoke_bomb":
		accent_color = Color(0.88, 0.74, 1.0, 1.0)
	elif item_type == "antidote_herb":
		accent_color = Color(0.68, 1.0, 0.46, 1.0)
	elif item_type == "purity_salt":
		accent_color = Color(0.78, 1.0, 0.42, 1.0)
	elif item_type == "combo_orb":
		accent_color = Color(1.0, 0.86, 0.30, 1.0)
	elif item_type == "echo_mark":
		accent_color = Color(0.58, 1.0, 0.86, 1.0)
	elif item_type == "blade_oil":
		accent_color = Color(1.0, 0.70, 0.20, 1.0)
	elif item_type == "sweep_seal":
		accent_color = Color(1.0, 0.90, 0.36, 1.0)
	var offset := Vector2(-22, -76 - index * 14)
	match resource_key:
		"arc":
			return {
				"label": "Arc +" + str(amount),
				"offset": offset,
				"color": Color(1.0, 0.92, 0.48, 1.0).lerp(accent_color, item_bias),
				"burst_color": Color(1.0, 0.88, 0.34, 0.30),
			}
		"edge":
			return {
				"label": "Edge +" + str(amount),
				"offset": offset,
				"color": Color(1.0, 0.82, 0.30, 1.0).lerp(accent_color, item_bias),
				"burst_color": Color(1.0, 0.74, 0.24, 0.24),
			}
		"momentum":
			return {
				"label": "Tempo +" + str(amount),
				"offset": offset,
				"color": Color(0.86, 1.0, 0.58, 1.0).lerp(accent_color, item_bias),
				"burst_color": Color(0.82, 1.0, 0.44, 0.22),
			}
	return {}


static func normal_attack_refund_feedbacks(target_profile: Dictionary) -> Array[Dictionary]:
	var feedbacks: Array[Dictionary] = []
	var read_style := str(target_profile.get("read_style", ""))
	var keys: Array[String] = []
	match read_style:
		"plague_cut", "miasma_cut", "blight_cut":
			keys = ["crescent_refund", "rune_cleave_refund", "guard_refund"]
		"frost_cut", "thaw_cut", "snare_cut", "frostbound_cut", "volatile_cut":
			keys = ["backstep_refund", "guard_refund", "crescent_refund"]
		"mirage_cut", "swift_cut":
			keys = ["backstep_refund", "focus_refund", "riposte_refund", "guard_refund"]
		"rail_duel_break", "pike_line_break", "deadeye_break", "prism_lance_break":
			keys = ["riposte_refund", "focus_refund", "sunder_refund", "guard_refund"]
		"echo_duelist_break", "blade_dancer_break", "shadow_fencer_break", "vault_skulker_break":
			keys = ["backstep_refund", "crescent_refund", "focus_refund", "riposte_refund"]
		"boss_counter_read":
			keys = ["sunder_refund", "guard_refund", "crescent_refund", "rune_cleave_refund"]
		"ash_bulwark_break", "cinder_break", "gate_lance_break", "bulwark_cut":
			keys = ["sunder_refund", "guard_refund"]
		"runebound_cut":
			keys = ["rune_cleave_refund", "sunder_refund", "focus_refund"]
		"commander_cut":
			keys = ["riposte_refund", "focus_refund", "guard_refund", "sunder_refund"]
		"storm_cut", "conduit_cut":
			keys = ["focus_refund", "rune_cleave_refund"]
		_:
			keys = ["focus_refund", "guard_refund", "rune_cleave_refund"]
	for key in keys:
		if feedbacks.size() >= 2:
			break
		var amount := float(target_profile.get(key, 0.0))
		if amount <= 0.001:
			continue
		feedbacks.append(_normal_attack_refund_feedback(key, amount, feedbacks.size()))
	return feedbacks


static func room_legend_priority() -> Array[String]:
	return ROOM_LEGEND_PRIORITY.duplicate()


static func minimap_room_role_abbrev(role: String) -> String:
	match role:
		"hazard":
			return "Haz"
		"ambush":
			return "Amb"
		"overlook":
			return "Ovl"
		"gallery":
			return "Gal"
		"command":
			return "Cmd"
		"bastion":
			return "Bas"
		"armory":
			return "Arm"
		"dojo":
			return "Doj"
		"forge":
			return "For"
		"scout":
			return "Scu"
		"waystone":
			return "Way"
		"shrine":
			return "Shr"
		"treasure":
			return "Trs"
		"fountain":
			return "Ftn"
		"exit":
			return "Ext"
		"start":
			return "St"
		_:
			return role.substr(0, 3).capitalize() if role.length() > 0 else ""


static func room_role_name(role: String) -> String:
	match role:
		"treasure":
			return "Treasure Room"
		"fountain":
			return "Fountain Room"
		"hazard":
			return "Hazard Room"
		"ambush":
			return "Ambush Room"
		"overlook":
			return "Overlook Room"
		"gallery":
			return "Gallery Room"
		"command":
			return "Command Room"
		"bastion":
			return "Bastion Room"
		"armory":
			return "Armory Room"
		"dojo":
			return "Dojo Room"
		"scout":
			return "Scout Room"
		"waystone":
			return "Waystone Room"
		"shrine":
			return "Shrine Room"
		"forge":
			return "Forge Room"
		"exit":
			return "Deep Gate"
	return ""


static func room_role_entry_log(role: String) -> String:
	match role:
		"treasure":
			return "Gold glints from the walls. This room is worth clearing."
		"fountain":
			return "Cool water quiets the room. Clear it to catch your breath."
		"hazard":
			return "The floor is marked with danger. Watch your footing."
		"ambush":
			return "The room goes quiet. Expect a close fight."
		"overlook":
			return "Sight lines cross the floor. Break aim lanes or use cover before the shot lands."
		"gallery":
			return "Long floor cuts mark a dueling lane. Read the thrust line before committing."
		"command":
			return "Drum and banner marks cross the floor. Break the rally beat before it spreads."
		"bastion":
			return "Shield marks lock the floor into lanes. Break the brace line to claim the room."
		"armory":
			return "Weapon racks line the wall; a combat technique can be prepared here."
		"dojo":
			return "Training cuts mark the floor. Clear the room to drill your next chain."
		"scout":
			return "A marked table maps enemy lanes and supply pockets."
		"waystone":
			return "A quiet waystone hums with the route ahead."
		"shrine":
			return "A low shrine answers your stance. Clear the room to bind its rhythm."
		"forge":
			return "A dull anvil glow hints at sharper strikes ahead."
		"exit":
			return "The Deep Gate waits ahead. The floor answers when the room is secure."
	return ""


static func elite_trait_color(elite_trait_name: String) -> Color:
	match elite_trait_name:
		"bulwark":
			return Color(1.0, 0.86, 0.32, 1.0)
		"swift":
			return Color(0.58, 1.0, 0.90, 1.0)
		"volatile":
			return Color(1.0, 0.42, 0.18, 1.0)
		"runebound":
			return Color(1.0, 0.34, 0.18, 1.0)
		"commander":
			return Color(1.0, 0.70, 0.28, 1.0)
		"stormcharged":
			return Color(0.62, 1.0, 1.0, 1.0)
		"frostbound":
			return Color(0.58, 0.96, 1.0, 1.0)
		"mirage":
			return Color(0.82, 0.68, 1.0, 1.0)
		"blightbound":
			return Color(0.72, 1.0, 0.36, 1.0)
	return Color(1.0, 0.68, 0.18, 1.0)


static func elite_room_combo_marker_profile(combo_tag: String, severity: int) -> Dictionary:
	if combo_tag == "" or severity <= 1:
		return {}
	var color := _room_combo_pressure_color(combo_tag)
	var accent := _room_combo_answer_accent_color(combo_tag, 1.0)
	return {
		"color": Color(color.r, color.g, color.b, 0.84),
		"accent": Color(accent.r, accent.g, accent.b, 0.68),
		"bar_position": Vector2(-16, 22),
		"bar_size": Vector2(32.0 + float(mini(severity, 5)) * 2.0, 3),
		"tick_count": maxi(2, mini(severity, 5)),
		"tick_position": Vector2(-12, 26),
		"tick_size": Vector2(4, 3),
	}


static func room_entry_read_visual_profile(read_profile: Dictionary, room_color: Color, threat_color: Color) -> Dictionary:
	if read_profile.is_empty() or not bool(read_profile.get("active", false)):
		return {}
	var kind := str(read_profile.get("kind", ""))
	var base := _room_entry_read_kind_color(kind, room_color, threat_color)
	var accent := base.lerp(Color(1.0, 0.90, 0.42, 1.0), 0.34)
	var high_pressure := bool(read_profile.get("high_pressure", false))
	var width := 42.0 + float(mini(str(read_profile.get("label", "")).length(), 18)) * 2.2
	return {
		"label_color": Color(base.r, base.g, base.b, 1.0),
		"tactic_color": Color(accent.r, accent.g, accent.b, 0.94),
		"line_color": Color(base.r, base.g, base.b, 0.30 if high_pressure else 0.22),
		"burst_color": Color(base.r, base.g, base.b, 0.32 if high_pressure else 0.24),
		"cross_color": Color(accent.r, accent.g, accent.b, 0.24 if high_pressure else 0.17),
		"label_offset": Vector2(-44, -72 if high_pressure else -66),
		"tactic_offset": Vector2(-38, -56 if high_pressure else -51),
		"label_width": clampf(width, 76.0, 128.0),
		"mark_color": Color(base.r, base.g, base.b, 0.18 if high_pressure else 0.12),
		"accent_mark_color": Color(accent.r, accent.g, accent.b, 0.15 if high_pressure else 0.10),
		"mark_width": 4.0 if high_pressure else 3.0,
		"marks": _room_entry_read_marks(kind, high_pressure),
	}


static func room_entry_priority_chain_visual_profile(read_profile: Dictionary, room_color: Color, threat_color: Color) -> Dictionary:
	if read_profile.is_empty() or not bool(read_profile.get("active", false)):
		return {}
	var chain: Array = read_profile.get("priority_chain", [])
	if chain.is_empty():
		return {}
	var high_pressure := bool(read_profile.get("high_pressure", false))
	var base_kind := str(read_profile.get("kind", ""))
	var base := _room_entry_read_kind_color(base_kind, room_color, threat_color)
	var chain_text := _room_entry_priority_chain_text(chain)
	var width := clampf(34.0 + float(chain_text.length()) * 5.0, 82.0, 156.0)
	return {
		"active": true,
		"text": chain_text,
		"chain": chain,
		"back_color": Color(0.018, 0.020, 0.018, 0.70 if high_pressure else 0.58),
		"text_color": Color(1.0, 0.92, 0.48, 0.96),
		"rail_color": Color(base.r, base.g, base.b, 0.50 if high_pressure else 0.38),
		"link_color": Color(base.r, base.g, base.b, 0.18 if high_pressure else 0.12),
		"accent_color": Color(1.0, 0.90, 0.42, 0.18 if high_pressure else 0.12),
		"position": Vector2(-width * 0.5, -91.0 if high_pressure else -86.0),
		"size": Vector2(width, 12.0),
		"font_size": 6 if chain_text.length() > 14 else 7,
		"segment_width": maxf(18.0, width / float(maxi(chain.size(), 1)) - 5.0),
		"segment_gap": 5.0,
	}


static func _room_entry_priority_chain_text(chain: Array) -> String:
	var parts: Array[String] = []
	for raw_step in chain:
		var step: Dictionary = raw_step
		var label := str(step.get("label", ""))
		if label != "":
			parts.append(label)
	return " > ".join(parts)


static func room_pacing_entry_visual_profile(pacing_profile: Dictionary, room_color: Color) -> Dictionary:
	if pacing_profile.is_empty() or not bool(pacing_profile.get("active", false)):
		return {}
	var kind := str(pacing_profile.get("kind", "forecast"))
	var tag := str(pacing_profile.get("target_tag", ""))
	var intensity := clampf(float(pacing_profile.get("intensity", 1.0)), 0.55, 1.45)
	var color := _room_combo_pressure_color(tag) if tag != "" else room_color
	var accent := Color(1.0, 0.90, 0.42, 1.0)
	match kind:
		"chain":
			accent = Color(1.0, 0.66, 0.28, 1.0)
		"aftershock":
			accent = Color(0.92, 0.78, 1.0, 1.0)
		"buffer":
			accent = Color(0.62, 1.0, 0.86, 1.0)
		"prepare":
			accent = Color(0.62, 1.0, 0.88, 1.0)
	return {
		"color": Color(color.r, color.g, color.b, 0.18 + intensity * 0.06),
		"accent": Color(accent.r, accent.g, accent.b, 0.22 + intensity * 0.08),
		"label_color": Color(color.r, color.g, color.b, 1.0),
		"tactic_color": Color(accent.r, accent.g, accent.b, 0.94),
		"label_offset": Vector2(-46, -112 if kind == "chain" else (-110 if kind == "buffer" else -106)),
		"tactic_offset": Vector2(-42, -96 if kind == "chain" else (-94 if kind == "buffer" else -91)),
		"ring_alpha": 0.10 + intensity * 0.025,
		"stripe_alpha": 0.08 + intensity * 0.024 if kind == "buffer" else 0.07 + intensity * 0.022,
		"stripe_count": maxi(3 if kind == "buffer" else 2, mini(int(pacing_profile.get("chain_count", 1)) + 1, 4)),
		"spoke_count": 4 if kind == "chain" else (3 if kind == "aftershock" or kind == "buffer" else 2),
		"spoke_length": 28.0 + intensity * 8.0,
		"bar_width": 52.0 + intensity * 18.0,
		"kind": kind,
	}


static func room_entry_threat_override_profile(enemy_type: String, elite_trait: String = "") -> Dictionary:
	if elite_trait == "frostbound":
		return {
			"label": "Frostbound",
			"color": Color(0.78, 1.0, 1.0, 1.0),
			"count_by_type": false,
		}
	if elite_trait == "stormcharged":
		return {
			"label": "Stormcharged",
			"color": Color(0.92, 1.0, 0.46, 1.0),
			"count_by_type": false,
		}
	if elite_trait == "blightbound":
		return {
			"label": "Blightbound",
			"color": Color(0.88, 1.0, 0.34, 1.0),
			"count_by_type": false,
		}
	if elite_trait == "volatile":
		return {
			"label": "Volatile",
			"color": Color(1.0, 0.42, 0.18, 1.0),
			"count_by_type": false,
		}
	match enemy_type:
		"frostbinder":
			return {
				"label": "Frost",
				"color": Color(0.62, 0.96, 1.0, 1.0),
				"count_by_type": true,
			}
		"storm_channeler":
			return {
				"label": "Storm",
				"color": Color(0.50, 1.0, 1.0, 1.0),
				"count_by_type": true,
			}
		"plague_bloom":
			return {
				"label": "Plague",
				"color": Color(0.72, 1.0, 0.36, 1.0),
				"count_by_type": true,
			}
		"prism_jailer":
			return {
				"label": "Jailer",
				"color": Color(0.78, 1.0, 1.0, 1.0),
				"count_by_type": true,
			}
		"rift_harvester":
			return {
				"label": "Harvest",
				"color": Color(1.0, 0.54, 0.92, 1.0),
				"count_by_type": true,
			}
		"glass_mender":
			return {
				"label": "Glass",
				"color": Color(0.76, 1.0, 0.92, 1.0),
				"count_by_type": true,
			}
		"crystal_warden":
			return {
				"label": "Prism",
				"color": Color(0.72, 1.0, 1.0, 1.0),
				"count_by_type": true,
			}
		"clockwarden":
			return {
				"label": "Clock",
				"color": Color(0.92, 0.82, 1.0, 1.0),
				"count_by_type": true,
			}
		"ember_archon":
			return {
				"label": "Archfire",
				"color": Color(1.0, 0.58, 0.18, 1.0),
				"count_by_type": true,
			}
		"cinder_bastion":
			return {
				"label": "Cinder",
				"color": Color(1.0, 0.42, 0.14, 1.0),
				"count_by_type": true,
			}
		"ash_bulwark":
			return {
				"label": "Ash",
				"color": Color(1.0, 0.72, 0.28, 1.0),
				"count_by_type": true,
			}
		"shadow_fencer":
			return {
				"label": "Shadow",
				"color": Color(0.74, 0.54, 1.0, 1.0),
				"count_by_type": true,
			}
		"vault_skulker":
			return {
				"label": "Vault",
				"color": Color(0.58, 1.0, 0.92, 1.0),
				"count_by_type": true,
			}
		"mist_dancer":
			return {
				"label": "Mist",
				"color": Color(0.78, 0.72, 1.0, 1.0),
				"count_by_type": true,
			}
		"blade_dancer":
			return {
				"label": "Blade",
				"color": Color(0.62, 1.0, 0.92, 1.0),
				"count_by_type": true,
			}
		"echo_duelist":
			return {
				"label": "Echo",
				"color": Color(0.50, 1.0, 0.84, 1.0),
				"count_by_type": true,
			}
		"combo_wraith":
			return {
				"label": "Combo",
				"color": Color(1.0, 0.78, 0.24, 1.0),
				"count_by_type": true,
			}
		"rail_duelist":
			return {
				"label": "Rail",
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"count_by_type": true,
			}
		"gate_lancer":
			return {
				"label": "Gate",
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"count_by_type": true,
			}
		"prism_lancer":
			return {
				"label": "Prism lane",
				"color": Color(0.72, 1.0, 0.96, 1.0),
				"count_by_type": true,
			}
		"pike_captain":
			return {
				"label": "Pike",
				"color": Color(1.0, 0.78, 0.24, 1.0),
				"count_by_type": true,
			}
		"line_watcher":
			return {
				"label": "Line",
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"count_by_type": true,
			}
		"deadeye":
			return {
				"label": "Deadeye",
				"color": Color(0.54, 0.94, 1.0, 1.0),
				"count_by_type": true,
			}
	return {}


static func _room_entry_read_kind_color(kind: String, room_color: Color, threat_color: Color) -> Color:
	match kind:
		"control":
			return Color(0.82, 0.66, 1.0, 1.0)
		"line", "lane":
			return Color(0.52, 0.94, 1.0, 1.0)
		"zone", "hazard":
			return Color(1.0, 0.54, 0.24, 1.0)
		"frost":
			return Color(0.62, 0.96, 1.0, 1.0)
		"frostbound":
			return Color(0.78, 1.0, 1.0, 1.0)
		"storm":
			return Color(0.50, 1.0, 1.0, 1.0)
		"stormcharged":
			return Color(0.92, 1.0, 0.46, 1.0)
		"plague":
			return Color(0.72, 1.0, 0.36, 1.0)
		"blightbound":
			return Color(0.88, 1.0, 0.34, 1.0)
		"jailer":
			return Color(0.78, 1.0, 1.0, 1.0)
		"harvest":
			return Color(1.0, 0.54, 0.92, 1.0)
		"glass_support":
			return Color(0.76, 1.0, 0.92, 1.0)
		"prism":
			return Color(0.72, 1.0, 1.0, 1.0)
		"clock":
			return Color(0.92, 0.82, 1.0, 1.0)
		"archfire":
			return Color(1.0, 0.58, 0.18, 1.0)
		"cinder":
			return Color(1.0, 0.42, 0.14, 1.0)
		"ash":
			return Color(1.0, 0.72, 0.28, 1.0)
		"volatile":
			return Color(1.0, 0.38, 0.14, 1.0)
		"shadow":
			return Color(0.74, 0.54, 1.0, 1.0)
		"vault":
			return Color(0.58, 1.0, 0.92, 1.0)
		"mist":
			return Color(0.78, 0.72, 1.0, 1.0)
		"blade":
			return Color(0.62, 1.0, 0.92, 1.0)
		"echo":
			return Color(0.50, 1.0, 0.84, 1.0)
		"combo":
			return Color(1.0, 0.78, 0.24, 1.0)
		"rail":
			return Color(0.58, 0.96, 1.0, 1.0)
		"gate_lance", "pike", "watcher":
			return Color(1.0, 0.84, 0.30, 1.0)
		"prism_lance":
			return Color(0.72, 1.0, 0.96, 1.0)
		"deadeye":
			return Color(0.54, 0.94, 1.0, 1.0)
		"burst", "ambush":
			return Color(0.62, 1.0, 0.84, 1.0)
		"shield", "bastion":
			return Color(1.0, 0.82, 0.30, 1.0)
		"support", "command":
			return Color(0.70, 1.0, 0.58, 1.0)
		"ritual", "shrine":
			return Color(1.0, 0.56, 0.92, 1.0)
	if threat_color.a > 0.0:
		return threat_color
	return room_color


static func _room_entry_read_marks(kind: String, high_pressure: bool) -> Array[Dictionary]:
	var reach := 26.0 if high_pressure else 20.0
	var side := 18.0 if high_pressure else 14.0
	match kind:
		"line", "lane":
			return [
				_room_entry_read_mark(0.0, -reach, 0.0, reach + 8.0, 1.0, 0.0),
				_room_entry_read_mark(-7.0, -reach * 0.65, -7.0, reach * 0.75, 0.58, 0.0),
			]
		"control":
			return [
				_room_entry_read_mark(-side, -8.0, side * 0.5, reach * 0.55, 1.0, 0.0),
				_room_entry_read_mark(side, -reach * 0.55, -side * 0.2, 8.0, 0.64, 0.0),
			]
		"zone", "hazard":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.62, 0.0),
			]
		"frost":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.74, 0.0),
				_room_entry_read_mark(-side * 0.72, -side * 0.72, side * 0.72, side * 0.72, 0.46, 0.0),
			]
		"frostbound":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.82, 0.0),
				_room_entry_read_mark(-side * 0.82, -side * 0.82, side * 0.82, side * 0.82, 0.58, 0.0),
				_room_entry_read_mark(side * 0.82, -side * 0.82, -side * 0.82, side * 0.82, 0.46, 0.0),
			]
		"storm":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.74, 0.0),
				_room_entry_read_mark(-side * 0.52, -reach * 0.72, side * 0.24, 0.0, 0.54, 0.0),
				_room_entry_read_mark(side * 0.24, 0.0, -side * 0.42, reach * 0.70, 0.42, 0.0),
			]
		"stormcharged":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.82, 0.0),
				_room_entry_read_mark(-side * 0.60, -reach * 0.76, side * 0.30, -2.0, 0.66, 0.0),
				_room_entry_read_mark(side * 0.30, -2.0, -side * 0.52, reach * 0.72, 0.54, 0.0),
				_room_entry_read_mark(-side * 0.70, side * 0.58, side * 0.70, -side * 0.58, 0.40, 0.0),
			]
		"plague":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.74, 0.0),
				_room_entry_read_mark(-side * 0.62, -side * 0.62, side * 0.62, side * 0.62, 0.56, 0.0),
			]
		"blightbound":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.82, 0.0),
				_room_entry_read_mark(-side * 0.72, -side * 0.72, side * 0.72, side * 0.72, 0.62, 0.0),
				_room_entry_read_mark(side * 0.72, -side * 0.72, -side * 0.72, side * 0.72, 0.48, 0.0),
			]
		"jailer":
			return [
				_room_entry_read_mark(-side, -side * 0.55, side, -side * 0.55, 1.0, 0.0),
				_room_entry_read_mark(-side, side * 0.55, side, side * 0.55, 0.78, 0.0),
				_room_entry_read_mark(-side, -side * 0.55, -side, side * 0.55, 0.62, 0.0),
				_room_entry_read_mark(side, -side * 0.55, side, side * 0.55, 0.62, 0.0),
			]
		"harvest":
			return [
				_room_entry_read_mark(-side, -reach * 0.56, side * 0.78, reach * 0.62, 1.0, 0.0),
				_room_entry_read_mark(side, -reach * 0.42, -side * 0.62, reach * 0.52, 0.66, 0.0),
				_room_entry_read_mark(-side * 0.35, -side, side * 0.35, side, 0.52, 0.0),
			]
		"glass_support":
			return [
				_room_entry_read_mark(-side, -6.0, side, 6.0, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.68, 10.0, side * 0.68, -10.0, 0.72, 0.0),
				_room_entry_read_mark(0.0, -reach * 0.72, 0.0, reach * 0.72, 0.45, 0.0),
			]
		"prism":
			return [
				_room_entry_read_mark(-side, 0.0, 0.0, -reach * 0.70, 1.0, 0.0),
				_room_entry_read_mark(0.0, -reach * 0.70, side, 0.0, 0.78, 0.0),
				_room_entry_read_mark(side, 0.0, 0.0, reach * 0.70, 0.62, 0.0),
				_room_entry_read_mark(0.0, reach * 0.70, -side, 0.0, 0.52, 0.0),
			]
		"clock":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.74, 0.0),
				_room_entry_read_mark(0.0, 0.0, side * 0.66, -side * 0.44, 0.56, 0.0),
			]
		"archfire":
			return [
				_room_entry_read_mark(-side, side * 0.18, side, side * 0.18, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.55, -reach * 0.70, 0.0, reach * 0.55, 0.72, 0.0),
				_room_entry_read_mark(side * 0.55, -reach * 0.70, 0.0, reach * 0.55, 0.58, 0.0),
			]
		"cinder":
			return [
				_room_entry_read_mark(-side, -side * 0.55, side, -side * 0.55, 1.0, 0.0),
				_room_entry_read_mark(-side, side * 0.55, side, side * 0.55, 0.74, 0.0),
				_room_entry_read_mark(-side * 0.74, -reach * 0.70, side * 0.74, reach * 0.70, 0.54, 0.0),
				_room_entry_read_mark(side * 0.74, -reach * 0.70, -side * 0.74, reach * 0.70, 0.42, 0.0),
			]
		"ash":
			return [
				_room_entry_read_mark(-side, -7.0, side, 7.0, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.55, 11.0, side * 0.55, -11.0, 0.72, 0.0),
				_room_entry_read_mark(-side, side * 0.55, side, side * 0.55, 0.46, 0.0),
			]
		"volatile":
			return [
				_room_entry_read_mark(-side, 0.0, side, 0.0, 1.0, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.82, 0.0),
				_room_entry_read_mark(-side * 0.70, -side * 0.70, side * 0.70, side * 0.70, 0.62, 0.0),
				_room_entry_read_mark(side * 0.70, -side * 0.70, -side * 0.70, side * 0.70, 0.50, 0.0),
			]
		"shadow":
			return [
				_room_entry_read_mark(-side * 0.78, -reach * 0.58, side * 0.72, reach * 0.58, 1.0, 0.0),
				_room_entry_read_mark(side * 0.58, -reach * 0.52, -side * 0.42, reach * 0.46, 0.62, 0.0),
				_room_entry_read_mark(-side, side * 0.46, side * 0.62, side * 0.46, 0.42, 0.0),
			]
		"vault":
			return [
				_room_entry_read_mark(-side, 0.0, 0.0, -reach * 0.70, 1.0, 0.0),
				_room_entry_read_mark(0.0, -reach * 0.70, side, 0.0, 0.72, 0.0),
				_room_entry_read_mark(side, 0.0, 0.0, reach * 0.62, 0.54, 0.0),
			]
		"mist":
			return [
				_room_entry_read_mark(-side, -side * 0.48, side, -side * 0.10, 1.0, 0.0),
				_room_entry_read_mark(side, side * 0.20, -side, side * 0.62, 0.68, 0.0),
				_room_entry_read_mark(-side * 0.35, -reach * 0.62, side * 0.35, reach * 0.62, 0.42, 0.0),
			]
		"blade":
			return [
				_room_entry_read_mark(-side * 0.85, -reach * 0.55, side * 0.85, reach * 0.62, 1.0, 0.0),
				_room_entry_read_mark(side * 0.85, -reach * 0.55, -side * 0.85, reach * 0.62, 0.70, 0.0),
				_room_entry_read_mark(-side, 0.0, side, 0.0, 0.44, 0.0),
			]
		"echo":
			return [
				_room_entry_read_mark(-side * 0.75, -reach * 0.50, side * 0.75, reach * 0.54, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.48, -reach * 0.40, side * 0.48, reach * 0.44, 0.58, 0.0),
				_room_entry_read_mark(-side * 0.20, -reach * 0.30, side * 0.20, reach * 0.34, 0.36, 0.0),
			]
		"combo":
			return [
				_room_entry_read_mark(-side, -side * 0.60, side, side * 0.60, 1.0, 0.0),
				_room_entry_read_mark(side, -side * 0.60, -side, side * 0.60, 0.78, 0.0),
				_room_entry_read_mark(-side, 0.0, side, 0.0, 0.54, 0.0),
				_room_entry_read_mark(0.0, -side, 0.0, side, 0.42, 0.0),
			]
		"rail":
			return [
				_room_entry_read_mark(0.0, -reach, 0.0, reach + 10.0, 1.0, 0.0),
				_room_entry_read_mark(-8.0, -reach * 0.70, -8.0, reach * 0.82, 0.56, 0.0),
				_room_entry_read_mark(8.0, -reach * 0.70, 8.0, reach * 0.82, 0.56, 0.0),
			]
		"gate_lance":
			return [
				_room_entry_read_mark(-side, -side * 0.55, side, -side * 0.55, 1.0, 0.0),
				_room_entry_read_mark(-side, side * 0.55, side, side * 0.55, 0.72, 0.0),
				_room_entry_read_mark(0.0, -reach, 0.0, reach + 8.0, 0.62, 0.0),
			]
		"prism_lance":
			return [
				_room_entry_read_mark(-side, 0.0, 0.0, -reach * 0.70, 1.0, 0.0),
				_room_entry_read_mark(0.0, -reach * 0.70, side, 0.0, 0.76, 0.0),
				_room_entry_read_mark(0.0, -reach, 0.0, reach + 8.0, 0.48, 0.0),
			]
		"pike", "watcher", "deadeye":
			return [
				_room_entry_read_mark(0.0, -reach, 0.0, reach + 8.0, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.50, -reach * 0.55, side * 0.50, -reach * 0.55, 0.54, 0.0),
				_room_entry_read_mark(-side * 0.50, reach * 0.55, side * 0.50, reach * 0.55, 0.44, 0.0),
			]
		"shield", "bastion":
			return [
				_room_entry_read_mark(-side, -7.0, side, 7.0, 1.0, 0.0),
				_room_entry_read_mark(-side * 0.5, 11.0, side * 0.5, -11.0, 0.68, 0.0),
			]
		"ritual", "shrine":
			return [
				_room_entry_read_mark(-side, -side * 0.6, side, side * 0.6, 1.0, 0.0),
				_room_entry_read_mark(side, -side * 0.6, -side, side * 0.6, 0.70, 0.0),
				_room_entry_read_mark(0.0, -reach, 0.0, reach, 0.48, 0.0),
			]
		"burst", "ambush":
			return [
				_room_entry_read_mark(-side * 0.7, -reach * 0.55, side * 0.8, reach * 0.65, 1.0, 0.0),
				_room_entry_read_mark(side * 0.7, -reach * 0.55, -side * 0.8, reach * 0.65, 0.66, 0.0),
			]
	return [
		_room_entry_read_mark(-side, -7.0, side, 8.0, 1.0, 0.0),
	]


static func _room_entry_read_mark(from_side: float, from_forward: float, to_side: float, to_forward: float, alpha_scale: float, rotation: float) -> Dictionary:
	return {
		"from_side": from_side,
		"from_forward": from_forward,
		"to_side": to_side,
		"to_forward": to_forward,
		"alpha_scale": alpha_scale,
		"rotation": rotation,
	}


static func enemy_role_color(role: String) -> Color:
	match role:
		"caster":
			return Color(1.0, 0.58, 0.18, 1.0)
		"charger":
			return Color(1.0, 0.22, 0.14, 1.0)
		"dodger":
			return Color(0.42, 0.94, 1.0, 1.0)
		"mirror":
			return Color(0.82, 0.70, 1.0, 1.0)
		"stalker":
			return Color(0.70, 0.56, 1.0, 1.0)
		"leaper":
			return Color(0.82, 0.56, 1.0, 1.0)
		"duelist":
			return Color(0.70, 0.96, 1.0, 1.0)
		"breaker":
			return Color(1.0, 0.58, 0.18, 1.0)
		"lancer":
			return Color(1.0, 0.78, 0.24, 1.0)
		"spore", "splitter":
			return Color(0.58, 1.0, 0.42, 1.0)
		"igniter":
			return Color(1.0, 0.48, 0.14, 1.0)
		"sapper":
			return Color(1.0, 0.54, 0.18, 1.0)
		"trapper":
			return Color(0.54, 0.88, 1.0, 1.0)
		"binder":
			return Color(0.72, 0.92, 1.0, 1.0)
		"armored":
			return Color(0.92, 0.44, 0.28, 1.0)
		"sentinel":
			return Color(1.0, 0.82, 0.30, 1.0)
		"mender", "support":
			return Color(0.58, 1.0, 0.66, 1.0)
		"warder":
			return Color(1.0, 0.84, 0.30, 1.0)
		"runesmith":
			return Color(1.0, 0.30, 0.18, 1.0)
		"herald":
			return Color(1.0, 0.54, 0.92, 1.0)
		"summoner":
			return Color(0.74, 0.94, 1.0, 1.0)
		"siphoner":
			return Color(0.88, 1.0, 0.46, 1.0)
		"hexbinder":
			return Color(1.0, 0.54, 0.92, 1.0)
		"oracle":
			return Color(0.92, 0.78, 1.0, 1.0)
		"summoned":
			return Color(0.70, 0.92, 1.0, 0.86)
		"bombardier":
			return Color(1.0, 0.42, 0.16, 1.0)
		"conductor":
			return Color(0.46, 0.96, 1.0, 1.0)
		"timekeeper":
			return Color(0.92, 0.76, 1.0, 1.0)
		"sweeper":
			return Color(1.0, 0.74, 0.24, 1.0)
		"boss":
			return Color(1.0, 0.72, 0.22, 1.0)
		_:
			return Color(0, 0, 0, 0)


static func enemy_minimap_profile(role: String, enemy_type: String, is_elite: bool = false, elite_trait_name: String = "", has_active_intent: bool = false, hp_ratio: float = 1.0) -> Dictionary:
	var type_profile := enemy_type_badge_profile(enemy_type)
	var role_color := enemy_role_color(role)
	var color: Color = type_profile.get("color", role_color if role_color.a > 0.0 else Color(0.92, 0.24, 0.20, 1.0))
	var scale := 0.92
	var halo_active := false
	var halo_color := Color(color.r, color.g, color.b, 0.28)
	var halo_scale := 1.15
	var accent_active := false
	var accent_color := Color(1.0, 0.86, 0.34, 0.76)
	var accent_scale := 0.50
	if role == "boss":
		scale = 1.24
		halo_active = true
		halo_scale = 1.46
		halo_color = Color(1.0, 0.48, 0.18, 0.34)
		accent_active = true
		accent_color = Color(1.0, 0.86, 0.34, 0.82)
		accent_scale = 0.72
	elif is_elite:
		var elite_color := elite_trait_color(elite_trait_name)
		color = elite_color.lerp(color, 0.32)
		scale = 1.08
		halo_active = true
		halo_scale = 1.30
		halo_color = Color(elite_color.r, elite_color.g, elite_color.b, 0.32)
		accent_active = true
		accent_color = Color(1.0, 0.92, 0.44, 0.70)
	elif role == "summoned":
		scale = 0.76
		color = Color(color.r, color.g, color.b, 0.82)
	elif _is_priority_minimap_enemy(role, enemy_type):
		scale = 1.0
		halo_active = true
		halo_scale = 1.20
	if has_active_intent:
		scale = maxf(scale, 1.04)
		halo_active = true
		halo_scale = maxf(halo_scale, 1.28)
		halo_color = Color(1.0, 0.84, 0.30, 0.34).lerp(halo_color, 0.35)
		accent_active = true
		accent_color = Color(1.0, 0.86, 0.34, 0.82)
		accent_scale = maxf(accent_scale, 0.62)
	if hp_ratio > 0.0 and hp_ratio <= 0.34 and role != "summoned":
		accent_active = true
		accent_color = Color(1.0, 0.38, 0.22, 0.78)
		accent_scale = maxf(accent_scale, 0.58)
	return {
		"color": color,
		"scale": scale,
		"halo_active": halo_active,
		"halo_color": halo_color,
		"halo_scale": halo_scale,
		"accent_active": accent_active,
		"accent_color": accent_color,
		"accent_scale": accent_scale,
	}


static func enemy_node_tint(enemy: Dictionary) -> Color:
	var enemy_type := str(enemy.get("type", ""))
	match enemy_type:
		"gate_mason":
			return Color(1.0, 0.74, 0.30, 1.0)
		"deadeye":
			return Color(0.56, 0.94, 1.0, 1.0)
		"line_watcher":
			return Color(1.0, 0.84, 0.34, 1.0)
		"prism_lancer":
			return Color(0.72, 1.0, 0.96, 1.0)
		"war_drummer":
			return Color(1.0, 0.62, 0.22, 1.0)
		"rift_harvester":
			return Color(1.0, 0.48, 0.16, 1.0)

	var tint := Color.WHITE
	match str(enemy.get("role", "")):
		"fast":
			tint = Color(0.86, 0.90, 1.0, 0.96)
		"caster":
			tint = Color(1.0, 0.74, 0.42, 1.0)
		"dodger":
			tint = Color(0.56, 0.95, 1.0, 0.88)
		"mirror":
			tint = Color(0.82, 0.70, 1.0, 0.94)
		"stalker":
			tint = Color(0.72, 0.58, 1.0, 0.94)
		"leaper":
			tint = Color(0.82, 0.66, 1.0, 1.0)
		"duelist":
			tint = Color(0.68, 0.90, 1.0, 1.0)
		"breaker":
			tint = Color(1.0, 0.62, 0.26, 1.0)
		"lancer":
			tint = Color(1.0, 0.78, 0.34, 1.0)
		"spore":
			tint = Color(0.62, 1.0, 0.50, 1.0)
		"sapper":
			tint = Color(1.0, 0.62, 0.28, 1.0)
		"trapper":
			tint = Color(0.62, 0.86, 1.0, 1.0)
		"binder":
			tint = Color(0.72, 0.90, 1.0, 1.0)
		"charger":
			tint = Color(1.0, 0.58, 0.38, 1.0)
		"splitter":
			tint = Color(0.66, 1.0, 0.58, 1.0)
		"armored":
			tint = Color(1.0, 0.64, 0.46, 1.0)
		"sentinel":
			tint = Color(1.0, 0.80, 0.34, 1.0)
		"mender", "support":
			tint = Color(0.72, 1.0, 0.68, 1.0)
		"warder":
			tint = Color(1.0, 0.86, 0.42, 1.0)
		"runesmith":
			tint = Color(1.0, 0.46, 0.30, 1.0)
		"herald":
			tint = Color(1.0, 0.66, 0.96, 1.0)
		"summoner":
			tint = Color(0.78, 0.96, 1.0, 1.0)
		"siphoner":
			tint = Color(0.88, 1.0, 0.50, 1.0)
		"hexbinder":
			tint = Color(1.0, 0.66, 0.96, 1.0)
		"oracle":
			tint = Color(0.94, 0.82, 1.0, 1.0)
		"summoned":
			tint = Color(0.72, 0.90, 1.0, 0.86)
		"bombardier":
			tint = Color(1.0, 0.52, 0.24, 1.0)
		"igniter":
			tint = Color(1.0, 0.58, 0.22, 1.0)
		"conductor":
			tint = Color(0.58, 0.96, 1.0, 1.0)
		"marksman":
			tint = Color(0.58, 0.88, 1.0, 1.0)
		"timekeeper":
			tint = Color(0.92, 0.78, 1.0, 1.0)
		"sweeper":
			tint = Color(1.0, 0.78, 0.34, 1.0)
		"heavy":
			tint = Color(1.0, 0.50, 0.42, 1.0)
		"boss":
			tint = Color(1.0, 0.76, 0.50, 1.0)

	match enemy_type:
		"standard_bearer":
			tint = tint.lerp(Color(1.0, 0.88, 0.42, 1.0), 0.34)
		"thorn_sentinel":
			tint = tint.lerp(Color(1.0, 0.42, 0.20, 1.0), 0.42)
		"shield_captain":
			tint = tint.lerp(Color(0.72, 1.0, 0.90, 1.0), 0.26).lerp(Color(1.0, 0.84, 0.30, 1.0), 0.18)
		"ash_bulwark":
			tint = tint.lerp(Color(1.0, 0.46, 0.18, 1.0), 0.34).lerp(Color(0.92, 0.82, 0.62, 1.0), 0.18)
		"ember_archon":
			tint = tint.lerp(Color(1.0, 0.70, 0.24, 1.0), 0.42).lerp(Color(1.0, 0.34, 0.12, 1.0), 0.18)
		"cinder_bastion":
			tint = tint.lerp(Color(1.0, 0.52, 0.16, 1.0), 0.38).lerp(Color(1.0, 0.88, 0.34, 1.0), 0.14)
		"storm_channeler":
			tint = tint.lerp(Color(0.58, 1.0, 1.0, 1.0), 0.42).lerp(Color(1.0, 0.92, 0.42, 1.0), 0.14)
		"clockwarden":
			tint = tint.lerp(Color(1.0, 0.88, 0.42, 1.0), 0.28).lerp(Color(0.92, 0.76, 1.0, 1.0), 0.18)
		"crystal_warden":
			tint = tint.lerp(Color(0.78, 1.0, 1.0, 1.0), 0.42).lerp(Color(1.0, 0.92, 0.48, 1.0), 0.12)
		"glass_mender":
			tint = tint.lerp(Color(0.74, 1.0, 0.96, 1.0), 0.42).lerp(Color(0.92, 0.78, 1.0, 1.0), 0.16)
		"oath_archon":
			tint = tint.lerp(Color(1.0, 0.86, 0.46, 1.0), 0.36).lerp(Color(0.62, 1.0, 0.86, 1.0), 0.12)
		"combo_wraith":
			tint = tint.lerp(Color(1.0, 0.82, 0.28, 1.0), 0.34).lerp(Color(0.62, 1.0, 0.86, 1.0), 0.16)
		"blade_dancer":
			tint = tint.lerp(Color(0.62, 1.0, 0.92, 1.0), 0.32).lerp(Color(1.0, 0.86, 0.30, 1.0), 0.12)
		"echo_duelist":
			tint = tint.lerp(Color(0.64, 1.0, 0.88, 1.0), 0.34).lerp(Color(1.0, 0.90, 0.42, 1.0), 0.14)
		"rail_duelist":
			tint = tint.lerp(Color(0.58, 0.96, 1.0, 1.0), 0.42).lerp(Color(1.0, 0.86, 0.30, 1.0), 0.12)
		"shadow_fencer":
			tint = tint.lerp(Color(0.78, 0.58, 1.0, 1.0), 0.40).lerp(Color(1.0, 0.86, 0.34, 1.0), 0.10)
		"vault_skulker":
			tint = tint.lerp(Color(0.58, 1.0, 0.92, 1.0), 0.38).lerp(Color(0.82, 0.70, 1.0, 1.0), 0.16)
		"mist_dancer":
			tint = tint.lerp(Color(0.78, 0.72, 1.0, 1.0), 0.38).lerp(Color(0.62, 1.0, 0.92, 1.0), 0.18)
		"gale_harrier":
			tint = tint.lerp(Color(0.58, 1.0, 0.96, 1.0), 0.42).lerp(Color(1.0, 0.92, 0.48, 1.0), 0.10)
		"gate_lancer":
			tint = tint.lerp(Color(1.0, 0.84, 0.30, 1.0), 0.40).lerp(Color(1.0, 0.52, 0.18, 1.0), 0.12)
		"pike_captain":
			tint = tint.lerp(Color(1.0, 0.86, 0.34, 1.0), 0.34).lerp(Color(0.70, 1.0, 0.92, 1.0), 0.10)
		"frostbinder":
			tint = tint.lerp(Color(0.62, 0.96, 1.0, 1.0), 0.44).lerp(Color(1.0, 0.88, 0.46, 1.0), 0.10)
		"plague_bloom":
			tint = tint.lerp(Color(0.84, 1.0, 0.40, 1.0), 0.36).lerp(Color(1.0, 0.90, 0.44, 1.0), 0.12)
	if bool(enemy.get("elite", false)):
		tint = tint.lerp(elite_trait_color(str(enemy.get("elite_trait", ""))), 0.38)
	return tint


static func enemy_death_color(enemy: Dictionary) -> Color:
	match str(enemy.get("role", "")):
		"caster":
			return Color(1.0, 0.48, 0.18, 0.58)
		"dodger":
			return Color(0.46, 0.92, 1.0, 0.54)
		"mirror":
			return Color(0.82, 0.70, 1.0, 0.56)
		"stalker":
			return Color(0.70, 0.56, 1.0, 0.56)
		"leaper":
			return Color(0.82, 0.56, 1.0, 0.54)
		"duelist":
			return Color(0.66, 0.92, 1.0, 0.54)
		"breaker":
			return Color(1.0, 0.58, 0.18, 0.58)
		"lancer":
			return Color(1.0, 0.78, 0.28, 0.56)
		"spore":
			return Color(0.58, 1.0, 0.42, 0.56)
		"sapper":
			return Color(1.0, 0.54, 0.18, 0.58)
		"trapper":
			return Color(0.54, 0.88, 1.0, 0.54)
		"binder":
			return Color(0.72, 0.92, 1.0, 0.56)
		"charger":
			return Color(1.0, 0.32, 0.18, 0.56)
		"splitter":
			return Color(0.56, 1.0, 0.40, 0.54)
		"sentinel", "armored", "heavy":
			return Color(1.0, 0.54, 0.32, 0.54)
		"mender", "support":
			return Color(0.52, 1.0, 0.72, 0.52)
		"warder":
			return Color(1.0, 0.84, 0.30, 0.56)
		"herald":
			return Color(1.0, 0.52, 0.92, 0.56)
		"summoner":
			return Color(0.74, 0.94, 1.0, 0.56)
		"siphoner":
			return Color(0.88, 1.0, 0.46, 0.56)
		"hexbinder":
			return Color(1.0, 0.54, 0.92, 0.56)
		"oracle":
			return Color(0.92, 0.78, 1.0, 0.58)
		"summoned":
			return Color(0.70, 0.92, 1.0, 0.42)
		"bombardier":
			return Color(1.0, 0.42, 0.12, 0.58)
		"igniter":
			return Color(1.0, 0.50, 0.12, 0.58)
		"conductor":
			return Color(0.46, 0.96, 1.0, 0.58)
		"marksman":
			return Color(0.54, 0.88, 1.0, 0.58)
		"timekeeper":
			return Color(0.92, 0.76, 1.0, 0.58)
		"sweeper":
			return Color(1.0, 0.70, 0.22, 0.58)
		"boss":
			return Color(1.0, 0.72, 0.24, 0.68)

	match str(enemy.get("type", "")):
		"oath_archon":
			return Color(1.0, 0.86, 0.46, 0.62)
		"crystal_warden":
			return Color(0.78, 1.0, 1.0, 0.60)
		"ghost":
			return Color(0.72, 0.48, 1.0, 0.50)
		"bat":
			return Color(0.72, 0.82, 1.0, 0.40)
	return Color(0.92, 0.78, 0.56, 0.44)


static func enemy_wound_state_profile(enemy: Dictionary, hp_ratio: float, room_combo_profile: Dictionary = {}) -> Dictionary:
	if hp_ratio <= 0.0 or hp_ratio > 0.66:
		return {}
	var stage := 1
	if hp_ratio <= 0.32:
		stage = 2
	if hp_ratio <= 0.16:
		stage = 3
	var role := str(enemy.get("role", ""))
	var enemy_type := str(enemy.get("type", ""))
	var base_color := enemy_death_color(enemy)
	var accent := Color(1.0, 0.90, 0.42, 0.82)
	var label := "Wounded"
	var motif := "slash"
	match role:
		"sentinel", "armored", "heavy", "warder":
			label = "Cracked"
			accent = Color(1.0, 0.78, 0.28, 0.88)
			motif = "break"
		"mender", "support", "herald":
			label = "Exposed"
			accent = Color(0.62, 1.0, 0.74, 0.86)
			motif = "support"
		"stalker", "mirror", "dodger", "leaper", "duelist":
			label = "Pinned"
			accent = Color(0.62, 1.0, 0.92, 0.86)
			motif = "swift"
		"summoner", "siphoner", "hexbinder", "oracle", "runesmith":
			label = "Unbound"
			accent = Color(1.0, 0.56, 0.92, 0.86)
			motif = "rune"
		"spore", "trapper", "binder", "conductor", "igniter":
			label = "Unstable"
			accent = Color(0.62, 1.0, 0.86, 0.86)
			motif = "hazard"
	if enemy_type == "boss":
		label = "Boss exposed"
		accent = Color(1.0, 0.82, 0.28, 0.94)
		motif = "break"
	if bool(enemy.get("elite", false)):
		label = "Elite " + label
		accent = accent.lerp(elite_trait_color(str(enemy.get("elite_trait", ""))), 0.36)
	var combo_tag := str(room_combo_profile.get("dominant_tag", ""))
	var severity := int(room_combo_profile.get("severity", 0))
	if combo_tag != "" and severity > 1:
		var combo_color := _room_combo_pressure_color(combo_tag)
		base_color = base_color.lerp(combo_color, 0.34)
		accent = accent.lerp(_room_combo_answer_accent_color(combo_tag, accent.a), 0.28)
	return {
		"stage": stage,
		"label": label,
		"motif": motif,
		"color": Color(base_color.r, base_color.g, base_color.b, 0.28 + float(stage) * 0.08),
		"accent": Color(accent.r, accent.g, accent.b, 0.52 + float(stage) * 0.10),
		"cross_alpha": 0.12 + float(stage) * 0.045,
		"line_width": 2.4 + float(stage) * 0.55,
		"duration": 0.13 + float(stage) * 0.025,
		"afterimage_alpha": 0.14 + float(stage) * 0.05,
		"label_offset": Vector2(-28, -50 - float(stage) * 4.0),
		"marks": _enemy_wound_marks(motif, stage, accent),
	}


static func _enemy_wound_marks(motif: String, stage: int, accent: Color) -> Array[Dictionary]:
	var alpha := clampf(accent.a, 0.32, 0.82)
	var primary := Color(accent.r, accent.g, accent.b, alpha)
	var secondary := Color(accent.r, accent.g, accent.b, alpha * 0.62)
	var marks: Array[Dictionary] = []
	match motif:
		"break":
			marks.append(_enemy_wound_mark(Vector2(-15, -10), Vector2(15, 9), primary, 3.2 + float(stage) * 0.45))
			marks.append(_enemy_wound_mark(Vector2(-7, 11), Vector2(9, -12), secondary, 2.2 + float(stage) * 0.32))
			if stage >= 2:
				marks.append(_enemy_wound_mark(Vector2(0, -17), Vector2(0, 16), secondary, 2.0 + float(stage) * 0.24))
		"support":
			marks.append(_enemy_wound_mark(Vector2(-15, -7), Vector2(15, 7), primary, 2.6 + float(stage) * 0.35))
			marks.append(_enemy_wound_mark(Vector2(-12, 8), Vector2(12, -8), secondary, 2.0 + float(stage) * 0.24))
		"swift":
			marks.append(_enemy_wound_mark(Vector2(-5, -18), Vector2(5, 18), primary, 2.4 + float(stage) * 0.30))
			marks.append(_enemy_wound_mark(Vector2(12, -14), Vector2(-12, 14), secondary, 1.8 + float(stage) * 0.24))
			if stage >= 2:
				marks.append(_enemy_wound_mark(Vector2(-14, -12), Vector2(10, 13), secondary, 1.7 + float(stage) * 0.18))
		"rune":
			marks.append(_enemy_wound_mark(Vector2(-16, -11), Vector2(16, 12), primary, 2.8 + float(stage) * 0.34))
			marks.append(_enemy_wound_mark(Vector2(16, -11), Vector2(-16, 12), secondary, 2.0 + float(stage) * 0.24))
			if stage >= 2:
				marks.append(_enemy_wound_mark(Vector2(-2, -18), Vector2(2, 18), secondary, 1.9 + float(stage) * 0.20))
		"hazard":
			marks.append(_enemy_wound_mark(Vector2(-16, -5), Vector2(16, 8), primary, 2.6 + float(stage) * 0.32))
			marks.append(_enemy_wound_mark(Vector2(-10, 13), Vector2(4, -5), secondary, 1.9 + float(stage) * 0.22))
			if stage >= 2:
				marks.append(_enemy_wound_mark(Vector2(10, 12), Vector2(-3, -13), secondary, 1.8 + float(stage) * 0.20))
		_:
			marks.append(_enemy_wound_mark(Vector2(-16, -8), Vector2(16, 9), primary, 2.6 + float(stage) * 0.32))
			if stage >= 2:
				marks.append(_enemy_wound_mark(Vector2(12, -12), Vector2(-12, 13), secondary, 1.9 + float(stage) * 0.22))
	return marks


static func _enemy_wound_mark(from_offset: Vector2, to_offset: Vector2, color: Color, width: float) -> Dictionary:
	return {
		"from": from_offset,
		"to": to_offset,
		"color": color,
		"width": width,
	}


static func enemy_badge_color(enemy: Dictionary) -> Color:
	var type_profile := enemy_type_badge_profile(str(enemy.get("type", "")))
	if type_profile.has("color"):
		return type_profile.get("color", Color(0, 0, 0, 0))
	return enemy_role_color(str(enemy.get("role", "")))


static func enemy_badge_abbrev(enemy: Dictionary) -> String:
	var type_profile := enemy_type_badge_profile(str(enemy.get("type", "")))
	if type_profile.has("abbrev"):
		return str(type_profile.get("abbrev", ""))
	return enemy_role_abbrev(str(enemy.get("role", "")))


static func enemy_silhouette_marks(enemy: Dictionary) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var role := str(enemy.get("role", ""))
	var enemy_type := str(enemy.get("type", ""))
	var role_color := enemy_badge_color(enemy)
	if role_color.a <= 0.0:
		role_color = Color(0.92, 0.78, 0.56, 1.0)
	var glow := Color(role_color.r, role_color.g, role_color.b, 0.56)
	var bright := Color(1.0, 0.90, 0.38, 0.58)
	match role:
		"boss":
			_append_enemy_node_mark(marks, Vector2(-17, -19), Vector2(34, 5), Color(1.0, 0.68, 0.18, 0.62))
			_append_enemy_node_mark(marks, Vector2(-10, -24), Vector2(5, 8), bright)
			_append_enemy_node_mark(marks, Vector2(5, -24), Vector2(5, 8), bright)
		"sentinel", "armored", "heavy", "warder":
			_append_enemy_node_mark(marks, Vector2(-17, -8), Vector2(7, 19), glow)
			_append_enemy_node_mark(marks, Vector2(10, -8), Vector2(7, 19), glow)
			if role == "warder" or role == "sentinel":
				_append_enemy_node_mark(marks, Vector2(-10, 10), Vector2(20, 4), bright)
			if enemy_type == "ash_bulwark":
				_append_enemy_node_mark(marks, Vector2(-18, -18), Vector2(36, 4), Color(1.0, 0.42, 0.14, 0.50), -0.20)
				_append_enemy_node_mark(marks, Vector2(-15, 5), Vector2(30, 4), Color(1.0, 0.86, 0.32, 0.34), 0.22)
				_append_enemy_node_mark(marks, Vector2(-3, -20), Vector2(6, 34), Color(0.90, 0.78, 0.62, 0.28))
		"lancer":
			_append_enemy_node_mark(marks, Vector2(12, -18), Vector2(4, 34), glow)
			_append_enemy_node_mark(marks, Vector2(9, -20), Vector2(10, 4), bright)
			if enemy_type == "prism_lancer":
				_append_enemy_node_mark(marks, Vector2(-16, -16), Vector2(32, 4), Color(0.72, 1.0, 0.96, 0.50), -0.36)
				_append_enemy_node_mark(marks, Vector2(-12, 9), Vector2(24, 3), Color(1.0, 0.88, 0.36, 0.36), 0.36)
		"breaker":
			_append_enemy_node_mark(marks, Vector2(-15, -16), Vector2(30, 5), glow, 0.42)
			_append_enemy_node_mark(marks, Vector2(-10, 10), Vector2(20, 4), Color(1.0, 0.34, 0.16, 0.46))
		"sapper":
			_append_enemy_node_mark(marks, Vector2(-16, -14), Vector2(32, 4), glow, 0.55)
			_append_enemy_node_mark(marks, Vector2(-16, 10), Vector2(32, 4), Color(1.0, 0.34, 0.12, 0.40), -0.45)
			_append_enemy_node_mark(marks, Vector2(-3, -19), Vector2(6, 31), Color(1.0, 0.76, 0.28, 0.34), 0.18)
			if enemy_type == "rift_harvester":
				_append_enemy_node_mark(marks, Vector2(-18, -20), Vector2(36, 4), Color(1.0, 0.46, 0.14, 0.52), -0.28)
				_append_enemy_node_mark(marks, Vector2(8, -18), Vector2(5, 32), Color(0.92, 0.70, 1.0, 0.34), 0.34)
				_append_enemy_node_mark(marks, Vector2(-13, 15), Vector2(26, 3), Color(1.0, 0.84, 0.30, 0.34), 0.18)
		"sweeper":
			_append_enemy_node_mark(marks, Vector2(-18, 10), Vector2(36, 4), glow, -0.28)
			_append_enemy_node_mark(marks, Vector2(-18, -12), Vector2(36, 4), Color(1.0, 0.82, 0.32, 0.30), 0.28)
		"duelist":
			_append_enemy_node_mark(marks, Vector2(-15, -15), Vector2(26, 3), glow, -0.58)
			_append_enemy_node_mark(marks, Vector2(-11, 13), Vector2(22, 3), bright)
			if enemy_type == "dojo_adept":
				_append_enemy_node_mark(marks, Vector2(-15, -20), Vector2(30, 4), Color(0.70, 1.0, 0.86, 0.50))
				_append_enemy_node_mark(marks, Vector2(10, -14), Vector2(4, 27), Color(1.0, 0.86, 0.30, 0.42), 0.22)
				_append_enemy_node_mark(marks, Vector2(-13, 8), Vector2(26, 3), Color(0.70, 1.0, 0.86, 0.32), -0.34)
			elif enemy_type == "blade_dancer":
				_append_enemy_node_mark(marks, Vector2(-18, -20), Vector2(34, 4), Color(0.62, 1.0, 0.92, 0.52), -0.68)
				_append_enemy_node_mark(marks, Vector2(-16, -7), Vector2(32, 4), Color(1.0, 0.86, 0.30, 0.40), 0.58)
				_append_enemy_node_mark(marks, Vector2(-14, 9), Vector2(28, 3), Color(0.62, 1.0, 0.92, 0.36), 0.34)
			elif enemy_type == "combo_wraith":
				_append_enemy_node_mark(marks, Vector2(-18, -18), Vector2(36, 4), Color(1.0, 0.82, 0.28, 0.54), -0.44)
				_append_enemy_node_mark(marks, Vector2(-16, -5), Vector2(32, 4), Color(0.62, 1.0, 0.86, 0.38), 0.42)
				_append_enemy_node_mark(marks, Vector2(-3, -21), Vector2(6, 34), Color(1.0, 0.92, 0.46, 0.28), 0.10)
		"marksman":
			_append_enemy_node_mark(marks, Vector2(-16, -17), Vector2(32, 3), glow)
			_append_enemy_node_mark(marks, Vector2(-2, -21), Vector2(4, 11), Color(0.56, 0.90, 1.0, 0.42))
		"caster", "bombardier", "igniter", "conductor", "spore", "mirror", "stalker", "timekeeper", "summoner", "siphoner", "hexbinder", "oracle", "runesmith":
			_append_enemy_node_mark(marks, Vector2(-12, -18), Vector2(24, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-4, -23), Vector2(8, 5), Color(1.0, 0.88, 0.40, 0.44))
			if role == "igniter":
				_append_enemy_node_mark(marks, Vector2(-14, 9), Vector2(28, 4), Color(1.0, 0.42, 0.12, 0.38))
				_append_enemy_node_mark(marks, Vector2(-2, 6), Vector2(4, 14), Color(1.0, 0.78, 0.26, 0.30))
			elif role == "bombardier":
				_append_enemy_node_mark(marks, Vector2(-15, 10), Vector2(30, 4), Color(1.0, 0.32, 0.12, 0.38), -0.18)
				_append_enemy_node_mark(marks, Vector2(7, -5), Vector2(7, 7), Color(1.0, 0.82, 0.28, 0.34))
			elif role == "conductor":
				_append_enemy_node_mark(marks, Vector2(-2, -16), Vector2(4, 32), Color(0.50, 1.0, 1.0, 0.26), 0.18)
			elif role == "spore":
				_append_enemy_node_mark(marks, Vector2(-13, 9), Vector2(26, 4), Color(0.58, 1.0, 0.42, 0.32))
				_append_enemy_node_mark(marks, Vector2(-8, -7), Vector2(5, 5), Color(0.78, 1.0, 0.50, 0.34))
				_append_enemy_node_mark(marks, Vector2(5, -3), Vector2(5, 5), Color(0.78, 1.0, 0.50, 0.30))
				if enemy_type == "plague_bloom":
					_append_enemy_node_mark(marks, Vector2(-16, -18), Vector2(32, 4), Color(0.82, 1.0, 0.34, 0.48))
					_append_enemy_node_mark(marks, Vector2(-3, -20), Vector2(6, 34), Color(1.0, 0.90, 0.40, 0.28), 0.16)
			elif role == "mirror":
				_append_enemy_node_mark(marks, Vector2(-15, 9), Vector2(30, 4), Color(0.82, 0.70, 1.0, 0.34), 0.30)
				_append_enemy_node_mark(marks, Vector2(-15, 9), Vector2(30, 4), Color(0.52, 1.0, 0.86, 0.24), -0.30)
			elif role == "stalker":
				_append_enemy_node_mark(marks, Vector2(-13, 11), Vector2(26, 4), Color(0.70, 0.56, 1.0, 0.32), -0.52)
				_append_enemy_node_mark(marks, Vector2(5, -18), Vector2(5, 15), Color(1.0, 0.82, 0.34, 0.24), 0.28)
				if enemy_type == "mist_dancer":
					_append_enemy_node_mark(marks, Vector2(-17, -9), Vector2(34, 4), Color(0.78, 0.72, 1.0, 0.42), 0.44)
					_append_enemy_node_mark(marks, Vector2(-14, 14), Vector2(28, 3), Color(0.62, 1.0, 0.90, 0.30), -0.36)
			elif role == "timekeeper":
				_append_enemy_node_mark(marks, Vector2(-8, 12), Vector2(16, 3), Color(0.92, 0.76, 1.0, 0.38))
				if enemy_type == "clockwarden":
					_append_enemy_node_mark(marks, Vector2(-15, -20), Vector2(30, 4), Color(1.0, 0.88, 0.36, 0.48))
					_append_enemy_node_mark(marks, Vector2(-3, -18), Vector2(6, 32), Color(0.92, 0.76, 1.0, 0.34))
					_append_enemy_node_mark(marks, Vector2(-15, 8), Vector2(30, 4), Color(0.58, 1.0, 0.86, 0.30), -0.24)
					_append_enemy_node_mark(marks, Vector2(-15, 8), Vector2(30, 4), Color(1.0, 0.88, 0.36, 0.28), 0.24)
			elif role == "summoner":
				_append_enemy_node_mark(marks, Vector2(-15, 12), Vector2(30, 3), Color(0.74, 0.94, 1.0, 0.34))
			elif role == "siphoner" or role == "hexbinder" or role == "oracle":
				var ritual_profile := ritual_enemy_silhouette_profile(enemy_type)
				if ritual_profile.is_empty():
					ritual_profile = ritual_enemy_silhouette_profile(role)
				if not ritual_profile.is_empty():
					var base_position: Vector2 = ritual_profile.get("base_position", Vector2(-14, 9))
					var base_size: Vector2 = ritual_profile.get("base_size", Vector2(28, 4))
					var primary_color: Color = ritual_profile.get("primary_color", glow)
					var accent_position: Vector2 = ritual_profile.get("accent_position", Vector2(-12, 12))
					var accent_size: Vector2 = ritual_profile.get("accent_size", Vector2(24, 3))
					var accent_color: Color = ritual_profile.get("accent_color", Color(1.0, 0.88, 0.36, 0.24))
					var glint_position: Vector2 = ritual_profile.get("glint_position", Vector2(-3, -18))
					var glint_size: Vector2 = ritual_profile.get("glint_size", Vector2(6, 28))
					var glint_color: Color = ritual_profile.get("glint_color", Color(0.62, 1.0, 0.86, 0.24))
					_append_enemy_node_mark(marks, base_position, base_size, primary_color, float(ritual_profile.get("base_rotation", 0.0)))
					_append_enemy_node_mark(marks, accent_position, accent_size, accent_color, float(ritual_profile.get("accent_rotation", 0.0)))
					_append_enemy_node_mark(marks, glint_position, glint_size, glint_color, float(ritual_profile.get("glint_rotation", 0.0)))
			elif role == "runesmith":
				_append_enemy_node_mark(marks, Vector2(-16, 10), Vector2(32, 4), Color(1.0, 0.26, 0.14, 0.38))
				_append_enemy_node_mark(marks, Vector2(-3, -17), Vector2(6, 31), Color(1.0, 0.26, 0.14, 0.28))
		"binder":
			_append_enemy_node_mark(marks, Vector2(-16, -15), Vector2(32, 4), glow, 0.56)
			_append_enemy_node_mark(marks, Vector2(-16, 12), Vector2(32, 4), Color(0.72, 0.92, 1.0, 0.36), -0.56)
			if enemy_type == "prism_jailer":
				_append_enemy_node_mark(marks, Vector2(-15, -20), Vector2(30, 4), Color(0.72, 1.0, 0.96, 0.52), -0.42)
				_append_enemy_node_mark(marks, Vector2(-3, -20), Vector2(6, 34), Color(0.92, 0.78, 1.0, 0.30), 0.18)
				_append_enemy_node_mark(marks, Vector2(-13, 7), Vector2(26, 3), Color(1.0, 0.92, 0.48, 0.28), 0.32)
		"trapper":
			_append_enemy_node_mark(marks, Vector2(-14, 13), Vector2(7, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-3, 13), Vector2(7, 4), glow)
			_append_enemy_node_mark(marks, Vector2(8, 13), Vector2(7, 4), glow)
			if enemy_type == "frostbinder":
				_append_enemy_node_mark(marks, Vector2(-16, -18), Vector2(32, 4), Color(0.58, 0.96, 1.0, 0.50))
				_append_enemy_node_mark(marks, Vector2(-3, -20), Vector2(6, 34), Color(0.70, 1.0, 1.0, 0.30), 0.20)
				_append_enemy_node_mark(marks, Vector2(-15, 7), Vector2(30, 3), Color(1.0, 0.88, 0.46, 0.26), -0.24)
		"leaper", "dodger", "charger":
			_append_enemy_node_mark(marks, Vector2(-17, 12), Vector2(14, 4), glow, -0.28)
			_append_enemy_node_mark(marks, Vector2(3, 12), Vector2(14, 4), glow, 0.28)
			if role == "charger":
				_append_enemy_node_mark(marks, Vector2(-4, -20), Vector2(8, 8), Color(1.0, 0.24, 0.14, 0.46))
		"mender", "support", "herald":
			_append_enemy_node_mark(marks, Vector2(-3, -19), Vector2(6, 28), glow)
			_append_enemy_node_mark(marks, Vector2(-12, -8), Vector2(24, 4), Color(1.0, 0.88, 0.38, 0.34))
			if role == "mender":
				_append_enemy_node_mark(marks, Vector2(-15, 10), Vector2(30, 4), Color(0.58, 1.0, 0.66, 0.38))
			if role == "herald":
				_append_enemy_node_mark(marks, Vector2(8, -18), Vector2(5, 30), Color(1.0, 0.54, 0.92, 0.34))
			if enemy_type == "standard_bearer":
				_append_enemy_node_mark(marks, Vector2(-16, -22), Vector2(32, 4), Color(1.0, 0.86, 0.34, 0.50))
				_append_enemy_node_mark(marks, Vector2(-15, 12), Vector2(30, 4), Color(1.0, 0.86, 0.34, 0.38))
				_append_enemy_node_mark(marks, Vector2(11, -21), Vector2(4, 35), Color(1.0, 0.86, 0.34, 0.34))
			if enemy_type == "war_drummer":
				_append_enemy_node_mark(marks, Vector2(-15, 9), Vector2(30, 5), Color(1.0, 0.58, 0.18, 0.46))
				_append_enemy_node_mark(marks, Vector2(-13, 2), Vector2(26, 4), Color(1.0, 0.88, 0.36, 0.32))
				_append_enemy_node_mark(marks, Vector2(-14, -19), Vector2(4, 24), Color(1.0, 0.82, 0.30, 0.34), -0.28)
				_append_enemy_node_mark(marks, Vector2(10, -19), Vector2(4, 24), Color(1.0, 0.82, 0.30, 0.34), 0.28)
		"summoned", "splitter":
			_append_enemy_node_mark(marks, Vector2(-10, 12), Vector2(20, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-4, -17), Vector2(8, 4), Color(0.72, 1.0, 0.92, 0.32))
	return marks


static func _append_enemy_node_mark(marks: Array[Dictionary], position_value: Vector2, size_value: Vector2, color_value: Color, rotation_value: float = 0.0) -> void:
	marks.append({
		"position": position_value,
		"size": size_value,
		"color": color_value,
		"rotation": rotation_value,
	})


static func _is_priority_minimap_enemy(role: String, enemy_type: String) -> bool:
	match enemy_type:
		"gate_lancer", "prism_lancer", "line_watcher", "deadeye", "pike_captain", "rail_duelist", "blade_dancer", "echo_duelist", "combo_wraith", "shadow_fencer", "vault_skulker", "mist_dancer", "gale_harrier", "glass_mender", "prism_jailer", "rift_harvester", "cinder_bastion", "ash_bulwark", "storm_channeler", "oath_archon", "crystal_warden", "shield_captain", "war_drummer":
			return true
	match role:
		"herald", "mender", "support", "warder", "runesmith", "hexbinder", "oracle", "timekeeper", "summoner", "siphoner", "lancer", "breaker", "sentinel", "conductor", "bombardier":
			return true
	return false


static func enemy_priority_marker_profile(enemy: Dictionary, room_combo_profile: Dictionary = {}, intent_profile: Dictionary = {}) -> Dictionary:
	var role := str(enemy.get("role", ""))
	var enemy_type := str(enemy.get("type", ""))
	var is_elite := bool(enemy.get("elite", false))
	var type_profile := enemy_type_badge_profile(enemy_type)
	var color: Color = type_profile.get("color", enemy_badge_color(enemy))
	if color.a <= 0.0:
		color = enemy_role_color(role)
	if color.a <= 0.0:
		color = Color(0.92, 0.78, 0.56, 1.0)

	var priority := 0
	var label := ""
	var reason := ""
	if role == "boss":
		priority = 12
		label = "BOSS"
		reason = "boss"
		color = Color(1.0, 0.62, 0.18, 1.0)
	elif is_elite:
		priority = 8
		label = "ELT"
		reason = "elite"
		color = elite_trait_color(str(enemy.get("elite_trait", ""))).lerp(color, 0.28)

	var intent_active := bool(intent_profile.get("active", false))
	var intent_priority := int(intent_profile.get("priority", 0))
	if intent_active and intent_priority >= 6:
		var intent_score := intent_priority + (2 if intent_priority >= 8 else 1)
		if intent_score >= priority:
			var intent_key := str(intent_profile.get("key", ""))
			priority = intent_score
			label = _enemy_priority_intent_abbrev(intent_key, str(intent_profile.get("label", "")))
			reason = "intent"
			color = _intent_key_color(intent_key, intent_priority)

	if _is_priority_minimap_enemy(role, enemy_type) and priority < 7:
		priority = 7
		label = _enemy_priority_type_abbrev(role, enemy_type)
		reason = "type"
		if type_profile.has("color"):
			color = type_profile.get("color", color)

	var role_score := _enemy_priority_role_score(role)
	if role_score > priority:
		priority = role_score
		label = _enemy_priority_role_abbrev(role)
		reason = "role"
		var role_color := enemy_role_color(role)
		if role_color.a > 0.0:
			color = role_color

	var combo_severity := int(room_combo_profile.get("severity", 0))
	if combo_severity >= 3 and priority < 6:
		priority = 6
		label = "ZONE"
		reason = "room"
		color = _room_combo_pressure_color(str(room_combo_profile.get("dominant_tag", "")))

	var max_hp := maxf(float(enemy.get("max_hp", 0.0)), 0.0)
	var hp_ratio := 1.0
	if max_hp > 0.0:
		hp_ratio = clampf(float(enemy.get("hp", max_hp)) / max_hp, 0.0, 1.0)
	if hp_ratio > 0.0 and hp_ratio <= 0.28 and role != "boss" and priority <= 6:
		priority = maxi(priority, 5)
		label = "FIN"
		reason = "exposed"
		color = Color(1.0, 0.42, 0.24, 1.0)

	if priority < 5 or label == "":
		return {"active": false}

	var intensity := clampf(0.72 + float(priority) * 0.055 + float(combo_severity) * 0.035 + (0.10 if hp_ratio <= 0.28 else 0.0), 0.78, 1.52)
	var accent := _enemy_priority_marker_accent(reason, color)
	var width := clampf(18.0 + float(label.length()) * 4.8, 30.0, 46.0)
	return {
		"active": true,
		"label": label,
		"reason": reason,
		"priority": priority,
		"color": Color(color.r, color.g, color.b, 1.0),
		"accent": accent,
		"background_color": Color(0.018, 0.018, 0.016, 0.72 + clampf(float(priority - 5) * 0.018, 0.0, 0.16)),
		"rail_color": Color(color.r, color.g, color.b, 0.42 + clampf((intensity - 0.8) * 0.18, 0.0, 0.16)),
		"position": Vector2(18.0, -20.0),
		"size": Vector2(width, 11.0),
		"label_position": Vector2(18.0, -23.0),
		"label_size": Vector2(width, 15.0),
		"font_size": 6 if label.length() >= 4 else 7,
		"tick_height": clampf(float(priority), 4.0, 11.0),
		"marks": _enemy_priority_marker_marks(reason, color, accent, intensity),
	}


static func _enemy_priority_intent_abbrev(intent_key: String, fallback_label: String) -> String:
	match intent_key:
		"aim_windup":
			return "AIM"
		"lance_windup", "sweep_windup":
			return "LIN"
		"charge_windup", "break_windup", "brace_windup", "boss_slam_windup":
			return "BRK"
		"rune_windup", "sapper_windup", "hex_windup", "oracle_windup", "siphon_windup", "summon_windup":
			return "RIT"
		"bind_windup", "time_windup", "shadow_windup", "mirror_windup":
			return "CTL"
		"mender_windup", "ward_windup", "rally_windup":
			return "SUP"
		"ignite_windup", "bombard_windup", "conduit_windup", "spore_windup":
			return "ZONE"
		"leap_windup", "duel_windup":
			return "DUEL"
	var cleaned := fallback_label.substr(0, mini(fallback_label.length(), 4)).to_upper()
	return "AIM" if cleaned == "" else cleaned


static func _enemy_priority_type_abbrev(role: String, enemy_type: String) -> String:
	match enemy_type:
		"deadeye":
			return "AIM"
		"line_watcher", "gate_lancer", "prism_lancer", "pike_captain", "rail_duelist":
			return "LIN"
		"blade_dancer", "echo_duelist", "combo_wraith", "shadow_fencer", "vault_skulker", "mist_dancer", "gale_harrier":
			return "DUEL"
		"glass_mender", "shield_captain", "war_drummer":
			return "SUP"
		"prism_jailer", "crystal_warden":
			return "CTL"
		"rift_harvester", "oath_archon":
			return "RIT"
		"cinder_bastion", "ash_bulwark", "storm_channeler":
			return "ZONE"
	return _enemy_priority_role_abbrev(role)


static func _enemy_priority_role_abbrev(role: String) -> String:
	match role:
		"herald":
			return "CMD"
		"mender", "support", "warder":
			return "SUP"
		"hexbinder", "oracle", "siphoner", "runesmith", "summoner":
			return "RIT"
		"binder", "timekeeper", "trapper", "stalker", "mirror":
			return "CTL"
		"lancer", "marksman", "sweeper":
			return "LIN"
		"breaker", "sentinel", "armored":
			return "BRK"
		"bombardier", "conductor", "igniter", "spore", "sapper":
			return "ZONE"
		"duelist", "leaper", "dodger", "charger":
			return "DUEL"
	return "THR"


static func _enemy_priority_role_score(role: String) -> int:
	match role:
		"herald", "mender", "support", "warder", "hexbinder", "oracle", "siphoner", "runesmith", "summoner":
			return 7
		"binder", "timekeeper", "trapper", "stalker", "mirror", "lancer", "marksman", "breaker", "sentinel", "bombardier", "conductor":
			return 6
		"igniter", "spore", "sapper", "sweeper", "duelist", "leaper", "charger":
			return 5
	return 0


static func _enemy_priority_marker_accent(reason: String, color: Color) -> Color:
	match reason:
		"boss", "intent", "type":
			return Color(1.0, 0.90, 0.36, 0.72)
		"elite":
			return Color(1.0, 0.94, 0.48, 0.68)
		"support", "role":
			return Color(0.62, 1.0, 0.82, 0.58)
		"exposed":
			return Color(1.0, 0.38, 0.22, 0.68)
	return Color(color.r, color.g, color.b, 0.54)


static func _enemy_priority_marker_marks(reason: String, color: Color, accent: Color, intensity: float) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var alpha := clampf(0.20 + intensity * 0.09, 0.22, 0.36)
	var glow := Color(color.r, color.g, color.b, alpha)
	match reason:
		"boss":
			_append_enemy_node_mark(marks, Vector2(-21, -21), Vector2(42, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-21, 15), Vector2(42, 4), Color(accent.r, accent.g, accent.b, 0.30))
		"intent":
			_append_enemy_node_mark(marks, Vector2(-19, -18), Vector2(38, 4), glow, -0.18)
			_append_enemy_node_mark(marks, Vector2(-19, 14), Vector2(38, 4), Color(accent.r, accent.g, accent.b, 0.26), 0.18)
		"elite":
			_append_enemy_node_mark(marks, Vector2(-18, -20), Vector2(36, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-15, 15), Vector2(30, 3), Color(accent.r, accent.g, accent.b, 0.28))
		"exposed":
			_append_enemy_node_mark(marks, Vector2(-18, 12), Vector2(36, 4), glow)
			_append_enemy_node_mark(marks, Vector2(-3, -20), Vector2(6, 34), Color(accent.r, accent.g, accent.b, 0.22), 0.15)
		_:
			_append_enemy_node_mark(marks, Vector2(-19, -17), Vector2(38, 3), glow)
			_append_enemy_node_mark(marks, Vector2(-17, 13), Vector2(34, 3), Color(accent.r, accent.g, accent.b, 0.22))
	return marks


static func enemy_type_badge_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"frostbinder":
			return {
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"abbrev": "Fb",
				"threat_label": "Frost threat",
			}
		"plague_bloom":
			return {
				"color": Color(0.82, 1.0, 0.42, 1.0),
				"abbrev": "Pb",
				"threat_label": "Plague threat",
			}
		"thorn_sentinel":
			return {
				"color": Color(1.0, 0.56, 0.24, 1.0),
				"abbrev": "Ts",
				"threat_label": "Thorn brace",
			}
		"shield_captain":
			return {
				"color": Color(0.72, 1.0, 0.90, 1.0),
				"abbrev": "Sc",
				"threat_label": "Shield wall",
			}
		"ash_bulwark":
			return {
				"color": Color(1.0, 0.56, 0.20, 1.0),
				"abbrev": "Ab",
				"threat_label": "Ash brace",
			}
		"ember_archon":
			return {
				"color": Color(1.0, 0.70, 0.24, 1.0),
				"abbrev": "Ea",
				"threat_label": "Crowned fire",
			}
		"cinder_bastion":
			return {
				"color": Color(1.0, 0.58, 0.18, 1.0),
				"abbrev": "Cb",
				"threat_label": "Cinder lock",
			}
		"storm_channeler":
			return {
				"color": Color(0.64, 1.0, 1.0, 1.0),
				"abbrev": "Sv",
				"threat_label": "Storm conduit",
			}
		"gate_mason":
			return {
				"color": Color(1.0, 0.72, 0.28, 1.0),
				"abbrev": "Gm",
				"threat_label": "Masonry ward",
			}
		"deadeye":
			return {
				"color": Color(0.54, 0.94, 1.0, 1.0),
				"abbrev": "De",
				"threat_label": "Deadeye lane",
			}
		"line_watcher":
			return {
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"abbrev": "Lw",
				"threat_label": "Line watch",
			}
		"gale_harrier":
			return {
				"color": Color(0.58, 1.0, 0.96, 1.0),
				"abbrev": "Gh",
				"threat_label": "Gale leap",
			}
		"pike_captain":
			return {
				"color": Color(1.0, 0.78, 0.24, 1.0),
				"abbrev": "Pc",
				"threat_label": "Pike line",
			}
		"gate_lancer":
			return {
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"abbrev": "Gl",
				"threat_label": "Gate lane",
			}
		"prism_lancer":
			return {
				"color": Color(0.72, 1.0, 0.96, 1.0),
				"abbrev": "Pl",
				"threat_label": "Prism lane",
			}
		"echo_duelist":
			return {
				"color": Color(0.56, 1.0, 0.86, 1.0),
				"abbrev": "Ed",
				"threat_label": "Echo duel",
			}
		"combo_wraith":
			return {
				"color": Color(1.0, 0.82, 0.30, 1.0),
				"abbrev": "Cw",
				"threat_label": "Combo cut",
			}
		"rail_duelist":
			return {
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"abbrev": "Rd",
				"threat_label": "Rail duel",
			}
		"shadow_fencer":
			return {
				"color": Color(0.74, 0.62, 1.0, 1.0),
				"abbrev": "Sf",
				"threat_label": "Shadow feint",
			}
		"vault_skulker":
			return {
				"color": Color(0.58, 1.0, 0.92, 1.0),
				"abbrev": "Vs",
				"threat_label": "Vault shadow",
			}
		"mist_dancer":
			return {
				"color": Color(0.78, 0.72, 1.0, 1.0),
				"abbrev": "Md",
				"threat_label": "Mist dance",
			}
		"glass_mender":
			return {
				"color": Color(0.74, 1.0, 0.96, 1.0),
				"abbrev": "Gm",
				"threat_label": "Glass mend",
			}
		"crystal_warden":
			return {
				"color": Color(0.78, 1.0, 1.0, 1.0),
				"abbrev": "Cw",
				"threat_label": "Prism lock",
			}
		"prism_jailer":
			return {
				"color": Color(0.72, 1.0, 0.96, 1.0),
				"abbrev": "Pj",
				"threat_label": "Prism bind",
			}
		"rift_harvester":
			return {
				"color": Color(1.0, 0.50, 0.18, 1.0),
				"abbrev": "Rh",
				"threat_label": "Rift harvest",
			}
		"siphoner":
			return {
				"color": Color(0.88, 1.0, 0.46, 1.0),
				"abbrev": "Sy",
				"threat_label": "Siphon rite",
			}
		"hexbinder":
			return {
				"color": Color(1.0, 0.54, 0.92, 1.0),
				"abbrev": "Hx",
				"threat_label": "Hex rite",
			}
		"oracle":
			return {
				"color": Color(0.92, 0.78, 1.0, 1.0),
				"abbrev": "Or",
				"threat_label": "Oath rite",
			}
		"oath_archon":
			return {
				"color": Color(1.0, 0.86, 0.46, 1.0),
				"abbrev": "Oa",
				"threat_label": "Archon oath",
			}
		"war_drummer":
			return {
				"color": Color(1.0, 0.62, 0.22, 1.0),
				"abbrev": "Wd",
				"threat_label": "War tempo",
			}
	return {}


static func enemy_role_abbrev(role: String) -> String:
	match role:
		"boss":
			return "Bs"
		"caster":
			return "Ca"
		"charger":
			return "Ch"
		"dodger":
			return "Ev"
		"mirror":
			return "Mi"
		"stalker":
			return "St"
		"leaper":
			return "Lp"
		"duelist":
			return "Du"
		"breaker":
			return "Br"
		"lancer":
			return "La"
		"spore":
			return "Sp"
		"splitter":
			return "Sl"
		"igniter":
			return "Ig"
		"sapper":
			return "Ri"
		"trapper":
			return "Tr"
		"binder":
			return "Bi"
		"armored":
			return "Ar"
		"sentinel":
			return "Se"
		"heavy":
			return "Hv"
		"mender":
			return "Me"
		"support":
			return "Su"
		"warder":
			return "Wa"
		"runesmith":
			return "Ru"
		"herald":
			return "He"
		"summoner":
			return "Sm"
		"siphoner":
			return "Sy"
		"hexbinder":
			return "Hx"
		"oracle":
			return "Or"
		"summoned":
			return "Ad"
		"bombardier":
			return "Bm"
		"conductor":
			return "Vo"
		"timekeeper":
			return "Ti"
		"sweeper":
			return "Sw"
	return ""


static func enemy_role_threat_label(role: String) -> String:
	match role:
		"breaker":
			return "Break threat"
		"sentinel":
			return "Brace threat"
		"binder":
			return "Chain threat"
		"lancer":
			return "Lane threat"
		"marksman":
			return "Aim threat"
		"timekeeper":
			return "Time threat"
		"stalker":
			return "Shadow threat"
		"summoner":
			return "Summon threat"
		"mender", "support":
			return "Mend threat"
		"siphoner":
			return "Siphon threat"
		"hexbinder":
			return "Hex threat"
		"oracle":
			return "Oath threat"
		"conductor":
			return "Shock threat"
		"spore":
			return "Miasma threat"
		"igniter":
			return "Fire threat"
		"sapper":
			return "Rift threat"
		"warder":
			return "Ward threat"
		"runesmith":
			return "Rune threat"
		"herald":
			return "Command threat"
		"mirror":
			return "Mirror threat"
		"trapper":
			return "Snare threat"
		"sweeper":
			return "Sweep threat"
		"duelist":
			return "Duel threat"
		"boss":
			return "Boss threat"
	return "Threat"


static func intent_pressure_color(priority: int) -> Color:
	if priority >= 8:
		return Color(1.0, 0.56, 0.28, 1.0)
	if priority >= 6:
		return Color(1.0, 0.84, 0.34, 1.0)
	if priority > 0:
		return Color(0.72, 1.0, 0.90, 1.0)
	return Color(0.88, 0.78, 0.64, 1.0)


static func _translate_intent_word(raw: String) -> String:
	match raw:
		"Cast", "Bolt", "Beam":
			return "施法!"
		"Charge", "Dash", "Lunge":
			return "冲锋!"
		"Quake", "Slam":
			return "震地!"
		"Summon", "Call":
			return "召唤!"
		"Aim", "Snipe", "Volley", "Sight":
			return "狙击!"
		"Hex", "Curse":
			return "诅咒!"
		"Siphon", "Drain":
			return "汲取!"
		"Conduit", "Shock", "Storm":
			return "雷导!"
		"Shadow", "Ambush", "Mist":
			return "影袭!"
		"Leap", "Vault":
			return "跃扑!"
		"Prism", "Lance":
			return "棱射!"
		"Ward", "Shield", "Brace":
			return "架盾!"
		"Rally", "Order":
			return "号令!"
		"Spore", "Bloom":
			return "毒孢!"
		"Rift", "Crack":
			return "裂隙!"
		"Frost", "Bind":
			return "冰缚!"
		"F Guard":
			return "F格挡"
		"Q Thrust":
			return "Q突刺"
		"E Whirl":
			return "E旋风"
		"Shift":
			return "闪避"
		"":
			return ""
	return "蓄力!"


static func enemy_intent_read_badge_profile(intent_profile: Dictionary, role_color: Color) -> Dictionary:
	if intent_profile.is_empty() or not bool(intent_profile.get("active", false)):
		return {"active": false}
	var key := str(intent_profile.get("key", ""))
	var raw_label := str(intent_profile.get("label", "Intent"))
	var label := _translate_intent_word(raw_label)
	var raw_counter := str(intent_profile.get("counter_label", ""))
	var counter_label := _translate_intent_word(raw_counter)
	if counter_label == "" and raw_counter != "":
		counter_label = "可打断"
	var priority := int(intent_profile.get("priority", 0))
	var active_count := int(intent_profile.get("active_count", 1))
	var high_pressure := bool(intent_profile.get("high_pressure", false))
	var color: Color = intent_profile.get("color", _intent_key_color(key, priority))
	if color.a <= 0.0:
		color = role_color if role_color.a > 0.0 else intent_pressure_color(priority)
	var width := clampf(28.0 + float(label.length()) * 7.5 + (8.0 if active_count > 1 else 0.0), 46.0, 86.0)
	var y_offset := -36.0 if high_pressure else -32.0
	return {
		"active": true,
		"text": label + ("+" if active_count > 1 else ""),
		"color": Color(color.r, color.g, color.b, 1.0),
		"background_color": Color(0.025, 0.025, 0.028, 0.88 if high_pressure else 0.78),
		"rail_color": Color(color.r, color.g, color.b, 0.72 if high_pressure else 0.50),
		"accent_color": Color(1.0, 0.90, 0.42, 0.75 if priority >= 7 else 0.45),
		"position": Vector2(-width * 0.5, y_offset),
		"size": Vector2(width, 13.0),
		"label_position": Vector2(-width * 0.5, y_offset - 2.0),
		"label_size": Vector2(width, 16.0),
		"font_size": 8,
		"counter_text": counter_label,
		"counter_position": Vector2(-width * 0.5, y_offset + 13.0),
		"counter_size": Vector2(width, 11.0),
		"counter_font_size": 7,
		"counter_color": _intent_counter_color(str(intent_profile.get("counter_action", "")), color),
		"counter_background_color": Color(0.02, 0.02, 0.024, 0.68 if high_pressure else 0.52),
		"rail_height": 2.0,
		"priority_tick_height": clampf(float(priority), 4.0, 11.0),
		"echo": high_pressure,
	}


static func intent_counter_reward_feedback_profile(reward_profile: Dictionary) -> Dictionary:
	if reward_profile.is_empty() or not bool(reward_profile.get("active", false)):
		return {"active": false}
	var color: Color = reward_profile.get("color", Color(0.72, 1.0, 0.90, 1.0))
	var high_pressure := bool(reward_profile.get("high_pressure", false))
	var matched_count := int(reward_profile.get("matched_count", 1))
	return {
		"active": true,
		"text": str(reward_profile.get("label", "Answer")),
		"text_offset": Vector2(-36.0, -102.0 if high_pressure else -94.0),
		"color": color,
		"burst_color": Color(color.r, color.g, color.b, 0.42 if high_pressure else 0.32),
		"cross_color": Color(color.r, color.g, color.b, 0.30 if high_pressure else 0.22),
		"cross_count": 2 if high_pressure or matched_count >= 2 else 1,
	}


static func enemy_special_hit_feedback_profile(enemy_type: String, intent_key: String, aftermath_profile: Dictionary) -> Dictionary:
	if aftermath_profile.is_empty() or not bool(aftermath_profile.get("active", false)):
		return {"active": false}
	var badge_profile := enemy_type_badge_profile(enemy_type)
	var base: Color = badge_profile.get("color", _intent_key_color(intent_key, 2))
	var accent := _intent_key_color(intent_key, 2)
	var intensity := clampf(float(aftermath_profile.get("intensity", 1.0)), 0.65, 1.45)
	var text := str(aftermath_profile.get("label", "Pressure"))
	var y_offset := -58.0 - minf(float(text.length()), 16.0) * 0.65
	var burst_alpha := clampf(0.24 + intensity * 0.08, 0.24, 0.42)
	var cross_alpha := clampf(0.18 + intensity * 0.06, 0.18, 0.34)
	var line_alpha := clampf(0.18 + intensity * 0.08, 0.18, 0.36)
	match enemy_type:
		"deadeye":
			accent = Color(1.0, 0.86, 0.34, 1.0)
		"line_watcher", "rail_duelist", "prism_lancer":
			accent = Color(0.60, 1.0, 0.96, 1.0)
		"blade_dancer", "pike_captain":
			accent = Color(1.0, 0.84, 0.30, 1.0)
		"echo_duelist", "shadow_fencer", "mist_dancer", "vault_skulker":
			accent = Color(0.86, 0.72, 1.0, 1.0)
	return {
		"active": true,
		"text": text,
		"text_color": Color(accent.r, accent.g, accent.b, 1.0),
		"text_offset": Vector2(-42.0, y_offset),
		"burst_color": Color(base.r, base.g, base.b, burst_alpha),
		"cross_color": Color(accent.r, accent.g, accent.b, cross_alpha),
		"cross_radius": 1 + (1 if intensity >= 1.18 else 0),
		"line_color": Color(accent.r, accent.g, accent.b, line_alpha),
		"line_width": 4.0 + intensity * 1.2,
		"slash_color": Color(accent.r, accent.g, accent.b, 0.40 + intensity * 0.10),
		"shake_time": 0.030 + intensity * 0.012,
		"shake_strength": 0.60 + intensity * 0.28,
	}


static func _intent_key_color(intent_key: String, priority: int) -> Color:
	match intent_key:
		"boss_slam_windup", "charge_windup":
			return Color(1.0, 0.22, 0.12, 1.0)
		"break_windup", "brace_windup":
			return Color(1.0, 0.74, 0.24, 1.0)
		"rune_windup":
			return Color(1.0, 0.30, 0.18, 1.0)
		"hex_windup":
			return Color(1.0, 0.54, 0.92, 1.0)
		"oracle_windup":
			return Color(0.92, 0.78, 1.0, 1.0)
		"siphon_windup":
			return Color(0.86, 1.0, 0.58, 1.0)
		"summon_windup":
			return Color(0.74, 0.94, 1.0, 1.0)
		"mender_windup", "rally_windup", "ward_windup":
			return Color(0.70, 1.0, 0.64, 1.0)
		"aim_windup", "lance_windup":
			return Color(0.54, 0.90, 1.0, 1.0)
		"time_windup", "bind_windup", "snare_windup":
			return Color(0.74, 0.92, 1.0, 1.0)
		"ignite_windup", "bombard_windup", "sapper_windup":
			return Color(1.0, 0.48, 0.14, 1.0)
		"conduit_windup":
			return Color(0.50, 1.0, 1.0, 1.0)
		"shadow_windup", "mirror_windup":
			return Color(0.78, 0.66, 1.0, 1.0)
		"leap_windup", "duel_windup":
			return Color(0.72, 0.96, 1.0, 1.0)
		"sweep_windup":
			return Color(1.0, 0.84, 0.30, 1.0)
	return intent_pressure_color(priority)


static func _intent_counter_color(counter_action: String, fallback: Color) -> Color:
	match counter_action:
		"guard":
			return Color(0.54, 0.94, 1.0, 1.0)
		"sunder":
			return Color(1.0, 0.78, 0.28, 1.0)
		"rune_cleave":
			return Color(1.0, 0.42, 0.24, 1.0)
		"normal_interrupt":
			return Color(0.72, 1.0, 0.90, 1.0)
		"thrust":
			return Color(0.58, 0.94, 1.0, 1.0)
		"backstep":
			return Color(0.62, 1.0, 0.84, 1.0)
		"feint":
			return Color(0.82, 0.68, 1.0, 1.0)
		"riposte":
			return Color(0.62, 1.0, 0.94, 1.0)
		"vault":
			return Color(0.76, 0.96, 1.0, 1.0)
	return fallback


static func enemy_status_badge_colors(enemy: Dictionary, rune_seal_active: bool = false, support_role: bool = false, elite_profile: Dictionary = {}) -> Array[Color]:
	var badges: Array[Color] = []
	if int(enemy.get("support_armor_bonus", 0)) > 0:
		badges.append(Color(1.0, 0.84, 0.28, 0.95))
	if float(enemy.get("rally_boost_timer", 0.0)) > 0.0:
		badges.append(Color(1.0, 0.54, 0.92, 0.95))

	_append_enemy_intent_badges(enemy, badges)

	var role := str(enemy.get("role", ""))
	var enemy_type := str(enemy.get("type", ""))
	if role != "boss" and rune_seal_active:
		badges.append(Color(1.0, 0.20, 0.12, 0.95))
	if support_role:
		badges.append(Color(0.56, 1.0, 0.68, 0.90))

	match role:
		"warder":
			badges.append(Color(1.0, 0.86, 0.32, 0.90))
		"runesmith":
			badges.append(Color(1.0, 0.30, 0.18, 0.90))
		"binder":
			badges.append(Color(0.72, 0.92, 1.0, 0.90))
		"timekeeper":
			badges.append(Color(0.92, 0.76, 1.0, 0.90))
		"stalker":
			badges.append(Color(0.70, 0.56, 1.0, 0.90))
		"summoner":
			badges.append(Color(0.74, 0.94, 1.0, 0.90))
		"siphoner":
			badges.append(Color(0.88, 1.0, 0.46, 0.90))
		"hexbinder":
			badges.append(Color(1.0, 0.54, 0.92, 0.90))
		"oracle":
			badges.append(Color(0.92, 0.78, 1.0, 0.90))
		"summoned":
			badges.append(Color(0.70, 0.92, 1.0, 0.76))
		"breaker":
			badges.append(Color(1.0, 0.58, 0.18, 0.90))
		"sentinel":
			badges.append(Color(1.0, 0.82, 0.30, 0.90))
		"sapper":
			badges.append(Color(1.0, 0.54, 0.18, 0.90))
		"igniter":
			badges.append(Color(1.0, 0.48, 0.14, 0.90))
		"conductor":
			badges.append(Color(0.46, 0.96, 1.0, 0.90))
		"bombardier":
			badges.append(Color(1.0, 0.42, 0.16, 0.90))

	if enemy_type == "war_drummer":
		badges.append(Color(1.0, 0.62, 0.22, 0.92))
	elif role == "herald":
		badges.append(Color(1.0, 0.54, 0.92, 0.90))

	match enemy_type:
		"shadow_fencer":
			badges.append(Color(0.78, 0.58, 1.0, 0.90))
		"vault_skulker":
			badges.append(Color(0.58, 1.0, 0.92, 0.90))
		"mist_dancer":
			badges.append(Color(0.78, 0.72, 1.0, 0.90))
		"echo_duelist":
			badges.append(Color(0.64, 1.0, 0.88, 0.90))
		"combo_wraith":
			badges.append(Color(1.0, 0.78, 0.24, 0.90))
		"rail_duelist":
			badges.append(Color(0.58, 0.96, 1.0, 0.90))
		"gate_lancer":
			badges.append(Color(1.0, 0.84, 0.30, 0.90))
		"prism_lancer":
			badges.append(Color(0.72, 1.0, 0.96, 0.90))
		"line_watcher":
			badges.append(Color(1.0, 0.84, 0.30, 0.90))
		"deadeye":
			badges.append(Color(0.56, 0.94, 1.0, 0.90))

	if bool(enemy.get("elite", false)):
		var elite_color: Color = elite_profile.get("base_color", elite_trait_color(str(enemy.get("elite_trait", ""))))
		badges.append(Color(elite_color.r, elite_color.g, elite_color.b, 0.95))
		for status_badge in elite_profile.get("status_badges", []):
			var badge_color: Color = status_badge
			badges.append(badge_color)

	return badges


static func _append_enemy_intent_badges(enemy: Dictionary, badges: Array[Color]) -> void:
	var intent_order := [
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
	]
	var intent_colors := {
		"cast_windup": Color(1.0, 0.56, 0.18, 0.95),
		"bombard_windup": Color(1.0, 0.38, 0.12, 0.95),
		"ignite_windup": Color(1.0, 0.48, 0.14, 0.95),
		"conduit_windup": Color(0.50, 1.0, 1.0, 0.95),
		"spore_windup": Color(0.58, 1.0, 0.42, 0.95),
		"sapper_windup": Color(1.0, 0.54, 0.18, 0.95),
		"mirror_windup": Color(0.82, 0.70, 1.0, 0.95),
		"shadow_windup": Color(0.70, 0.56, 1.0, 0.95),
		"aim_windup": Color(0.56, 0.90, 1.0, 0.95),
		"time_windup": Color(0.92, 0.76, 1.0, 0.95),
		"snare_windup": Color(0.62, 0.94, 1.0, 0.95),
		"bind_windup": Color(0.72, 0.92, 1.0, 0.95),
		"ward_windup": Color(1.0, 0.86, 0.32, 0.95),
		"rune_windup": Color(1.0, 0.30, 0.18, 0.95),
		"rally_windup": Color(1.0, 0.54, 0.92, 0.95),
		"mender_windup": Color(0.58, 1.0, 0.66, 0.95),
		"summon_windup": Color(0.74, 0.94, 1.0, 0.95),
		"siphon_windup": Color(0.88, 1.0, 0.46, 0.95),
		"hex_windup": Color(1.0, 0.54, 0.92, 0.95),
		"oracle_windup": Color(0.92, 0.78, 1.0, 0.95),
		"leap_windup": Color(0.86, 0.58, 1.0, 0.95),
		"sweep_windup": Color(1.0, 0.74, 0.24, 0.95),
		"duel_windup": Color(0.72, 0.96, 1.0, 0.95),
		"break_windup": Color(1.0, 0.62, 0.18, 0.95),
		"lance_windup": Color(1.0, 0.78, 0.24, 0.95),
		"brace_windup": Color(1.0, 0.84, 0.30, 0.95),
	}
	for intent_key in intent_order:
		if bool(enemy.get(intent_key, false)):
			var color: Color = intent_colors.get(intent_key, Color(1.0, 0.84, 0.30, 0.95))
			badges.append(color)
	if bool(enemy.get("charge_windup", false)) or bool(enemy.get("boss_slam_windup", false)):
		badges.append(Color(1.0, 0.22, 0.12, 0.95))


static func room_role_color(role: String) -> Color:
	match role:
		"treasure":
			return Color(1.0, 0.78, 0.24, 1.0)
		"fountain":
			return Color(0.42, 0.96, 0.82, 1.0)
		"hazard":
			return Color(1.0, 0.26, 0.16, 1.0)
		"ambush":
			return Color(0.92, 0.34, 0.72, 1.0)
		"overlook":
			return Color(0.54, 0.90, 1.0, 1.0)
		"gallery":
			return Color(1.0, 0.74, 0.26, 1.0)
		"command":
			return Color(1.0, 0.54, 0.30, 1.0)
		"bastion":
			return Color(1.0, 0.58, 0.24, 1.0)
		"armory":
			return Color(1.0, 0.84, 0.30, 1.0)
		"dojo":
			return Color(1.0, 0.72, 0.24, 1.0)
		"scout":
			return Color(0.56, 1.0, 0.84, 1.0)
		"waystone":
			return Color(0.72, 0.90, 1.0, 1.0)
		"shrine":
			return Color(0.92, 0.78, 1.0, 1.0)
		"forge":
			return Color(1.0, 0.62, 0.22, 1.0)
		_:
			return Color(0.72, 0.78, 0.68, 1.0)


static func room_role_center_glyph_profile(role: String, pressure_anchor: bool = false) -> Dictionary:
	var color := room_role_color(role)
	var accent := room_role_glyph_accent_color(role)
	var alpha := 0.070
	var marks: Array[Dictionary] = []
	match role:
		"treasure":
			alpha = 0.090
			marks.append(_glyph_mark(Vector2(-18, -2), Vector2(36, 4), color, alpha, PI * 0.25))
			marks.append(_glyph_mark(Vector2(-18, -2), Vector2(36, 4), color, alpha, -PI * 0.25))
			marks.append(_glyph_mark(Vector2(-2, -18), Vector2(4, 36), accent, alpha * 0.72))
		"fountain":
			alpha = 0.080
			marks.append(_glyph_mark(Vector2(-24, -3), Vector2(48, 6), color, alpha))
			marks.append(_glyph_mark(Vector2(-16, 8), Vector2(32, 4), accent, alpha * 0.70))
			marks.append(_glyph_mark(Vector2(-10, -14), Vector2(20, 4), accent, alpha * 0.52))
		"hazard":
			alpha = 0.086
			marks.append(_glyph_mark(Vector2(-30, -11), Vector2(60, 4), color, alpha, -0.24))
			marks.append(_glyph_mark(Vector2(-30, 7), Vector2(60, 4), color, alpha * 0.82, 0.24))
			marks.append(_glyph_mark(Vector2(-3, -22), Vector2(6, 44), accent, alpha * 0.56))
		"ambush":
			alpha = 0.082
			marks.append(_glyph_mark(Vector2(-26, -4), Vector2(52, 4), color, alpha, -0.52))
			marks.append(_glyph_mark(Vector2(-26, -4), Vector2(52, 4), accent, alpha * 0.62, 0.52))
			marks.append(_glyph_mark(Vector2(-9, 12), Vector2(18, 3), color, alpha * 0.70))
		"overlook":
			alpha = 0.084
			marks.append(_glyph_mark(Vector2(-31, -2), Vector2(62, 4), color, alpha))
			marks.append(_glyph_mark(Vector2(-3, -23), Vector2(6, 46), accent, alpha * 0.50))
			marks.append(_glyph_mark(Vector2(10, -14), Vector2(18, 3), color, alpha * 0.60, -0.44))
		"gallery":
			alpha = 0.088
			marks.append(_glyph_mark(Vector2(-34, -7), Vector2(68, 4), color, alpha, -0.18))
			marks.append(_glyph_mark(Vector2(-34, 7), Vector2(68, 4), accent, alpha * 0.66, 0.18))
			marks.append(_glyph_mark(Vector2(-3, -20), Vector2(6, 40), color, alpha * 0.48))
		"command":
			alpha = 0.088
			marks.append(_glyph_mark(Vector2(-28, -10), Vector2(56, 4), color, alpha))
			marks.append(_glyph_mark(Vector2(-3, -20), Vector2(6, 40), accent, alpha * 0.70))
			marks.append(_glyph_mark(Vector2(4, 9), Vector2(24, 4), color, alpha * 0.68))
		"bastion":
			alpha = 0.084
			marks.append(_glyph_mark(Vector2(-24, -18), Vector2(48, 4), color, alpha))
			marks.append(_glyph_mark(Vector2(-24, 14), Vector2(48, 4), color, alpha * 0.80))
			marks.append(_glyph_mark(Vector2(-18, -2), Vector2(36, 4), accent, alpha * 0.62))
		"armory":
			alpha = 0.078
			marks.append(_glyph_mark(Vector2(-26, -2), Vector2(52, 4), color, alpha, -0.38))
			marks.append(_glyph_mark(Vector2(-22, 7), Vector2(44, 3), accent, alpha * 0.68, 0.38))
			marks.append(_glyph_mark(Vector2(8, -16), Vector2(18, 3), color, alpha * 0.58, -0.58))
		"dojo":
			alpha = 0.084
			marks.append(_glyph_mark(Vector2(-28, -12), Vector2(56, 4), color, alpha, -0.34))
			marks.append(_glyph_mark(Vector2(-28, 10), Vector2(56, 4), accent, alpha * 0.70, 0.34))
			marks.append(_glyph_mark(Vector2(-3, -22), Vector2(6, 44), color, alpha * 0.48))
		"forge":
			alpha = 0.084
			marks.append(_glyph_mark(Vector2(-22, 7), Vector2(44, 4), color, alpha))
			marks.append(_glyph_mark(Vector2(-3, -18), Vector2(6, 36), accent, alpha * 0.72))
			marks.append(_glyph_mark(Vector2(-16, -11), Vector2(32, 3), color, alpha * 0.58, -0.38))
		"scout":
			alpha = 0.078
			marks.append(_glyph_mark(Vector2(-28, -2), Vector2(56, 3), color, alpha))
			marks.append(_glyph_mark(Vector2(-3, -18), Vector2(6, 36), accent, alpha * 0.54))
			marks.append(_glyph_mark(Vector2(8, -12), Vector2(18, 3), color, alpha * 0.58, -0.46))
		"waystone":
			alpha = 0.080
			marks.append(_glyph_mark(Vector2(-22, -2), Vector2(44, 4), color, alpha))
			marks.append(_glyph_mark(Vector2(-3, -24), Vector2(6, 48), accent, alpha * 0.56))
			marks.append(_glyph_mark(Vector2(-12, 11), Vector2(24, 3), color, alpha * 0.62))
		"shrine":
			alpha = 0.082
			marks.append(_glyph_mark(Vector2(-25, -2), Vector2(50, 4), color, alpha, PI * 0.25))
			marks.append(_glyph_mark(Vector2(-25, -2), Vector2(50, 4), accent, alpha * 0.68, -PI * 0.25))
			marks.append(_glyph_mark(Vector2(-3, -20), Vector2(6, 40), color, alpha * 0.52))
	if pressure_anchor:
		marks.append(_glyph_mark(Vector2(-34, -30), Vector2(68, 4), Color(0.90, 1.0, 0.54, 1.0), 0.16))
		marks.append(_glyph_mark(Vector2(-3, 10), Vector2(6, 46), Color(1.0, 0.88, 0.32, 1.0), 0.09))
	return {
		"active": not marks.is_empty(),
		"marks": marks,
	}


static func room_role_floor_detail_profiles(role: String, color: Color) -> Array[Dictionary]:
	var accent := room_role_glyph_accent_color(role)
	var profiles: Array[Dictionary] = []
	match role:
		"treasure":
			profiles.append(_floor_detail_profile(5, 3, 11, [
				_floor_detail_mark(Vector2(-6, 8), Vector2(12, 3), color, 0.18),
			]))
		"fountain":
			profiles.append(_floor_detail_profile(7, 2, 13, [
				_floor_detail_mark(Vector2(-9, 6), Vector2(18, 3), color, 0.16),
				_floor_detail_mark(Vector2(-4, 11), Vector2(8, 2), color, 0.12),
			]))
		"hazard":
			profiles.append(_floor_detail_profile(3, 5, 10, [
				_floor_detail_mark(Vector2(-10, -8), Vector2(20, 3), color, 0.18),
			]))
		"bastion":
			profiles.append(_floor_detail_profile(7, 11, 12, [
				_floor_detail_mark(Vector2(-12, 3), Vector2(24, 3), color, 0.16),
				_floor_detail_mark(Vector2(-7, -8), Vector2(14, 3), Color(1.0, 0.92, 0.48, 1.0), 0.10),
			]))
		"overlook":
			profiles.append(_floor_detail_profile(7, 13, 14, [
				_floor_detail_mark(Vector2(-13, -2), Vector2(26, 3), color, 0.13),
			]))
		"gallery":
			profiles.append(_floor_detail_profile(7, 9, 12, [
				_floor_detail_mark(Vector2(-12, -2), Vector2(24, 3), color, 0.15),
				_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), accent, 0.07),
			]))
		"command":
			profiles.append(_floor_detail_profile(7, 11, 12, [
				_floor_detail_mark(Vector2(-13, -1), Vector2(26, 3), color, 0.16),
				_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), Color(1.0, 0.86, 0.34, 1.0), 0.08),
			]))
		"armory":
			profiles.append(_floor_detail_profile(7, 11, 12, [
				_floor_detail_mark(Vector2(-12, -1), Vector2(24, 3), color, 0.16),
				_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), accent, 0.08),
			]))
			profiles.append(_floor_detail_profile(13, 5, 18, [
				_floor_detail_mark(Vector2(-10, 8), Vector2(20, 3), Color(1.0, 0.92, 0.48, 1.0), 0.12),
			]))
		"dojo":
			profiles.append(_floor_detail_profile(9, 7, 13, [
				_floor_detail_mark(Vector2(-12, -4), Vector2(24, 3), color, 0.15, -0.38),
				_floor_detail_mark(Vector2(-9, 7), Vector2(18, 3), accent, 0.10),
			]))
			profiles.append(_floor_detail_profile(5, 17, 17, [
				_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), Color(1.0, 0.86, 0.34, 1.0), 0.08),
			]))
		"scout":
			profiles.append(_floor_detail_profile(5, 9, 12, [
				_floor_detail_mark(Vector2(-9, 6), Vector2(18, 3), color, 0.16),
			]))
			profiles.append(_floor_detail_profile(11, 3, 17, [
				_floor_detail_mark(Vector2(-3, -8), Vector2(6, 16), Color(0.82, 0.70, 1.0, 1.0), 0.08),
			]))
		"waystone":
			profiles.append(_floor_detail_profile(7, 5, 13, [
				_floor_detail_mark(Vector2(-10, 5), Vector2(20, 3), color, 0.14),
			]))
			profiles.append(_floor_detail_profile(3, 11, 17, [
				_floor_detail_mark(Vector2(-3, -9), Vector2(6, 18), Color(1.0, 0.88, 0.34, 1.0), 0.08),
			]))
		"shrine":
			profiles.append(_floor_detail_profile(5, 7, 13, [
				_floor_detail_mark(Vector2(-11, -2), Vector2(22, 3), color, 0.13, -0.28),
				_floor_detail_mark(Vector2(-11, 6), Vector2(22, 3), Color(0.82, 0.70, 1.0, 1.0), 0.08, 0.28),
			]))
		"forge":
			profiles.append(_floor_detail_profile(7, 9, 12, [
				_floor_detail_mark(Vector2(-8, 7), Vector2(16, 3), color, 0.18),
				_floor_detail_mark(Vector2(-3, 2), Vector2(6, 8), Color(0.68, 0.94, 1.0, 1.0), 0.10),
			]))
	return profiles


static func room_theme_floor_detail_profile(role: String, theme_key: String, source_profile: Dictionary) -> Dictionary:
	match theme_key:
		"command_signal":
			return _command_signal_floor_detail_profile(role, source_profile)
		"standard_bearer":
			return _standard_bearer_floor_detail_profile(role, source_profile)
		"support":
			return _support_floor_detail_profile(role, source_profile)
		"tactics_banner":
			return _tactics_banner_floor_detail_profile(role)
		"deadeye_sight":
			return _deadeye_sight_floor_detail_profile(role, source_profile)
		"line_watcher_sight":
			return _line_watcher_floor_detail_profile(role, source_profile)
		"gallery_lance":
			return _gallery_lance_floor_detail_profile()
		"gallery_captain":
			return _gallery_captain_floor_detail_profile()
		"gallery_gate_lancer":
			return _gallery_gate_lancer_floor_detail_profile(role, source_profile)
		"gallery_prism_lancer":
			return _gallery_prism_lancer_floor_detail_profile(role, source_profile)
		"gallery_breaker":
			return _gallery_breaker_floor_detail_profile()
		"gallery_rail_duelist":
			return _gallery_rail_duelist_floor_detail_profile(role, source_profile)
		"blade_dancer":
			return _blade_dancer_floor_detail_profile(role, source_profile)
		"echo_duelist":
			return _echo_duelist_floor_detail_profile(role, source_profile)
		"combo_wraith":
			return _combo_wraith_floor_detail_profile(role, source_profile)
		"gale_harrier":
			return _gale_harrier_floor_detail_profile(role, source_profile)
		"shadow_fencer":
			return _shadow_fencer_floor_detail_profile(role, source_profile)
		"vault_skulker":
			return _vault_skulker_floor_detail_profile(role, source_profile)
		"mist_dancer":
			return _mist_dancer_floor_detail_profile(role, source_profile)
		"rail_duelist":
			return _rail_duelist_close_floor_detail_profile(role, source_profile)
		"hazard_storm":
			return _hazard_storm_floor_detail_profile(role, source_profile)
		"hazard_brace":
			return _hazard_brace_floor_detail_profile(role)
		"hazard_thorn":
			return _hazard_thorn_floor_detail_profile(role, source_profile)
		"hazard_shield_captain":
			return _hazard_shield_captain_floor_detail_profile(role, source_profile)
		"hazard_fire":
			return _hazard_fire_floor_detail_profile(role)
		"hazard_archon_fire":
			return _hazard_archon_fire_floor_detail_profile(role, source_profile)
		"hazard_cinder":
			return _hazard_cinder_floor_detail_profile(role, source_profile)
		"hazard_ash":
			return _hazard_ash_floor_detail_profile(role, source_profile)
		"hazard_rune":
			return _hazard_rune_floor_detail_profile(role, source_profile)
		"hazard_snare":
			return _hazard_snare_floor_detail_profile(role)
		"hazard_shock":
			return _hazard_shock_floor_detail_profile(role)
		"hazard_lance":
			return _hazard_lance_floor_detail_profile(role)
		"hazard_time":
			return _hazard_time_floor_detail_profile(role)
		"hazard_clockwarden":
			return _hazard_clockwarden_floor_detail_profile(role)
		"hazard_oath":
			return _hazard_oath_floor_detail_profile(role, source_profile)
		"hazard_break":
			return _hazard_break_floor_detail_profile(role)
		"hazard_anchor":
			return _hazard_anchor_floor_detail_profile(role)
		"bastion_brace":
			return _bastion_brace_floor_detail_profile(role)
		"bastion_thorn":
			return _bastion_thorn_floor_detail_profile(role)
		"bastion_ash":
			return _bastion_ash_floor_detail_profile(role, source_profile)
		"bastion_captain":
			return _bastion_captain_floor_detail_profile(role, source_profile)
		"bastion_ward":
			return _bastion_ward_floor_detail_profile(role)
		"hazard_frost":
			return _hazard_frost_floor_detail_profile(role, source_profile)
		"hazard_prism":
			return _hazard_prism_floor_detail_profile(role, source_profile)
		"hazard_summon":
			return _hazard_summon_floor_detail_profile(role, source_profile)
		"hazard_siphon":
			return _hazard_siphon_floor_detail_profile(role, source_profile)
		"hazard_hex":
			return _hazard_hex_floor_detail_profile(role, source_profile)
		"hazard_bind":
			return _hazard_bind_floor_detail_profile(role)
		"hazard_miasma":
			return _hazard_miasma_floor_detail_profile(role)
		"hazard_plague":
			return _hazard_plague_floor_detail_profile(role, source_profile)
		"hazard_rift":
			return _hazard_rift_floor_detail_profile(role)
		"hazard_rift_harvester":
			return _hazard_rift_harvester_floor_detail_profile(role, source_profile)
		"hazard_ward":
			return _hazard_ward_floor_detail_profile(role)
		"shrine_summon":
			return _shrine_summon_floor_detail_profile(role, source_profile)
		"shrine_rune":
			return _shrine_rune_floor_detail_profile(role, source_profile)
		"shrine_siphon":
			return _shrine_siphon_floor_detail_profile(role, source_profile)
		"shrine_hex":
			return _shrine_hex_floor_detail_profile(role, source_profile)
		"shrine_oath":
			return _shrine_oath_floor_detail_profile(role, source_profile)
	return {}


static func room_role_glyph_accent_color(role: String) -> Color:
	match role:
		"fountain", "scout", "dojo":
			return Color(0.64, 1.0, 0.86, 1.0)
		"hazard", "forge", "bastion":
			return Color(1.0, 0.86, 0.34, 1.0)
		"ambush", "shrine":
			return Color(0.82, 0.70, 1.0, 1.0)
		"overlook", "waystone":
			return Color(1.0, 0.88, 0.42, 1.0)
		"gallery", "armory", "command":
			return Color(0.62, 1.0, 0.88, 1.0)
	return Color(1.0, 0.90, 0.46, 1.0)


static func _glyph_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func _floor_detail_profile(seed_x: int, seed_y: int, cadence: int, marks: Array) -> Dictionary:
	return {
		"seed_x": seed_x,
		"seed_y": seed_y,
		"cadence": cadence,
		"marks": marks,
	}


static func _floor_detail_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func _command_signal_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(1.0, 0.54, 0.92, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.78, 0.34, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.64, 1.0, 0.86, 1.0))
	var cadence := int(source_profile.get("cadence", 17))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.125))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var glint_alpha := float(source_profile.get("glint_alpha", 0.075))
	match role:
		"ambush":
			return _floor_detail_profile(7, 13, cadence, [
				_floor_detail_mark(Vector2(-11, -3), Vector2(22, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-4, 5), Vector2(8, 3), accent, accent_alpha),
				_floor_detail_mark(Vector2(5, -8), Vector2(10, 3), glint, glint_alpha, -0.36),
			])
		"armory":
			return _floor_detail_profile(5, 17, cadence, [
				_floor_detail_mark(Vector2(-10, -7), Vector2(20, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, 4), Vector2(6, 10), accent, accent_alpha),
			])
		"command":
			return _floor_detail_profile(7, 17, cadence, [
				_floor_detail_mark(Vector2(-12, -5), Vector2(24, 3), primary, primary_alpha, -0.22),
				_floor_detail_mark(Vector2(-12, 6), Vector2(24, 3), accent, accent_alpha, 0.22),
				_floor_detail_mark(Vector2(5, -9), Vector2(10, 3), glint, glint_alpha, -0.36),
			])
	return {}


static func _standard_bearer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(1.0, 0.54, 0.92, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.62, 1.0, 0.86, 1.0))
	var cadence := int(source_profile.get("cadence", 18))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.13))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.095))
	var glint_alpha := float(source_profile.get("glint_alpha", 0.08))
	match role:
		"bastion":
			return _floor_detail_profile(5, 17, cadence, [
				_floor_detail_mark(Vector2(-9, 7), Vector2(18, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, -8), Vector2(6, 16), accent, accent_alpha),
				_floor_detail_mark(Vector2(6, -6), Vector2(12, 3), glint, glint_alpha, 0.44),
			])
		"command":
			return _floor_detail_profile(11, 19, cadence, [
				_floor_detail_mark(Vector2(-10, 7), Vector2(20, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, -9), Vector2(6, 18), accent, accent_alpha),
			])
	return {}


static func _combo_wraith_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(1.0, 0.78, 0.24, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.86, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(1.0, 0.92, 0.46, 1.0))
	var cadence := int(source_profile.get("cadence", 18))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.14))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.075))
	match role:
		"ambush":
			return _floor_detail_profile(23, 19, cadence, [
				_floor_detail_mark(Vector2(-12, -6), Vector2(24, 3), primary, primary_alpha, -0.38),
				_floor_detail_mark(Vector2(-12, 7), Vector2(24, 3), accent, accent_alpha, 0.38),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha),
			])
		"dojo":
			return _floor_detail_profile(31, 17, cadence, [
				_floor_detail_mark(Vector2(-13, -8), Vector2(26, 3), primary, primary_alpha, -0.46),
				_floor_detail_mark(Vector2(-13, 8), Vector2(26, 3), accent, accent_alpha, 0.46),
				_floor_detail_mark(Vector2(5, -11), Vector2(10, 3), edge, edge_alpha, -0.70),
			])
	return {}


static func _blade_dancer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.62, 1.0, 0.92, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.30, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(1.0, 0.92, 0.48, 1.0))
	var cadence := int(source_profile.get("cadence", 19))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.13))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.09))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.07))
	match role:
		"ambush":
			return _floor_detail_profile(23, 7, cadence, [
				_floor_detail_mark(Vector2(-11, -5), Vector2(22, 3), primary, primary_alpha, -0.52),
				_floor_detail_mark(Vector2(-10, 6), Vector2(20, 3), accent, accent_alpha, 0.52),
				_floor_detail_mark(Vector2(5, -10), Vector2(10, 3), edge, edge_alpha, 0.76),
			])
		"dojo":
			return _floor_detail_profile(13, 23, cadence, [
				_floor_detail_mark(Vector2(-12, -8), Vector2(24, 3), primary, primary_alpha, -0.48),
				_floor_detail_mark(Vector2(-12, 8), Vector2(24, 3), accent, accent_alpha, 0.48),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha, 0.14),
			])
	return {}


static func _echo_duelist_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.50, 1.0, 0.84, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.82, 0.70, 1.0, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(1.0, 0.86, 0.34, 1.0))
	var cadence := int(source_profile.get("cadence", 20))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.14))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.07))
	match role:
		"ambush":
			return _floor_detail_profile(17, 23, cadence, [
				_floor_detail_mark(Vector2(-12, -2), Vector2(24, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), accent, accent_alpha),
				_floor_detail_mark(Vector2(6, 8), Vector2(10, 3), edge, edge_alpha, -0.52),
			])
		"dojo":
			return _floor_detail_profile(19, 13, cadence, [
				_floor_detail_mark(Vector2(-12, -1), Vector2(24, 3), primary, primary_alpha, -0.18),
				_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), accent, accent_alpha),
				_floor_detail_mark(Vector2(6, 8), Vector2(10, 3), edge, edge_alpha, 0.54),
			])
	return {}


static func _rail_duelist_close_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.58, 0.96, 1.0, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(0.62, 1.0, 0.88, 1.0))
	var cadence := int(source_profile.get("cadence", 17))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.13))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.07))
	match role:
		"ambush":
			return _floor_detail_profile(19, 29, cadence, [
				_floor_detail_mark(Vector2(-14, -7), Vector2(28, 3), primary, primary_alpha, -0.42),
				_floor_detail_mark(Vector2(-12, 7), Vector2(24, 3), accent, accent_alpha, 0.42),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha),
			])
		"dojo":
			return _floor_detail_profile(29, 17, cadence, [
				_floor_detail_mark(Vector2(-14, -8), Vector2(28, 3), primary, primary_alpha, -0.36),
				_floor_detail_mark(Vector2(-14, 8), Vector2(28, 3), accent, accent_alpha, 0.36),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha),
			])
	return {}


static func _gale_harrier_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.58, 1.0, 0.96, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.92, 0.48, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(0.82, 0.70, 1.0, 1.0))
	var cadence := int(source_profile.get("cadence", 16))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.13))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.075))
	match role:
		"ambush":
			return _floor_detail_profile(17, 29, cadence, [
				_floor_detail_mark(Vector2(-13, -5), Vector2(26, 3), primary, primary_alpha, -0.54),
				_floor_detail_mark(Vector2(-11, 7), Vector2(22, 3), accent, accent_alpha, 0.34),
				_floor_detail_mark(Vector2(6, -10), Vector2(10, 3), edge, edge_alpha, 0.72),
			])
		"dojo":
			return _floor_detail_profile(31, 11, cadence, [
				_floor_detail_mark(Vector2(-12, -7), Vector2(24, 3), primary, primary_alpha, -0.42),
				_floor_detail_mark(Vector2(-9, 8), Vector2(18, 3), accent, accent_alpha, 0.42),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha, -0.12),
			])
	return {}


static func _shadow_fencer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.74, 0.54, 1.0, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.36, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(0.54, 1.0, 0.86, 1.0))
	var cadence := int(source_profile.get("cadence", 18))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.14))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.09))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.07))
	match role:
		"ambush":
			return _floor_detail_profile(29, 7, cadence, [
				_floor_detail_mark(Vector2(-12, -6), Vector2(24, 3), primary, primary_alpha, -0.46),
				_floor_detail_mark(Vector2(-12, 7), Vector2(24, 3), accent, accent_alpha, 0.46),
				_floor_detail_mark(Vector2(-3, -9), Vector2(6, 18), edge, edge_alpha),
			])
		"dojo":
			return _floor_detail_profile(23, 17, cadence, [
				_floor_detail_mark(Vector2(-12, -7), Vector2(24, 3), primary, primary_alpha, -0.50),
				_floor_detail_mark(Vector2(-12, 7), Vector2(24, 3), accent, accent_alpha, 0.50),
				_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), edge, edge_alpha),
			])
	return {}


static func _vault_skulker_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.58, 1.0, 0.92, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.82, 0.70, 1.0, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(1.0, 0.88, 0.38, 1.0))
	var cadence := int(source_profile.get("cadence", 16))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.135))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.09))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.075))
	match role:
		"ambush":
			return _floor_detail_profile(17, 31, cadence, [
				_floor_detail_mark(Vector2(-10, -8), Vector2(20, 3), primary, primary_alpha, -0.58),
				_floor_detail_mark(Vector2(-13, 6), Vector2(26, 3), accent, accent_alpha, 0.38),
				_floor_detail_mark(Vector2(6, -11), Vector2(10, 3), edge, edge_alpha, 0.72),
			])
		"dojo":
			return _floor_detail_profile(19, 29, cadence, [
				_floor_detail_mark(Vector2(-11, -8), Vector2(22, 3), primary, primary_alpha, -0.46),
				_floor_detail_mark(Vector2(-11, 8), Vector2(22, 3), accent, accent_alpha, 0.46),
				_floor_detail_mark(Vector2(5, -10), Vector2(10, 3), edge, edge_alpha, -0.72),
			])
	return {}


static func _mist_dancer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.78, 0.72, 1.0, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.90, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(1.0, 0.88, 0.38, 1.0))
	var cadence := int(source_profile.get("cadence", 15))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.14))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.09))
	var edge_alpha := float(source_profile.get("edge_alpha", 0.075))
	match role:
		"ambush":
			return _floor_detail_profile(31, 19, cadence, [
				_floor_detail_mark(Vector2(-13, -7), Vector2(26, 3), primary, primary_alpha, -0.54),
				_floor_detail_mark(Vector2(-13, 7), Vector2(26, 3), accent, accent_alpha, 0.54),
				_floor_detail_mark(Vector2(5, -11), Vector2(11, 3), edge, edge_alpha, -0.68),
			])
		"dojo":
			return _floor_detail_profile(37, 13, cadence, [
				_floor_detail_mark(Vector2(-12, -8), Vector2(24, 3), primary, primary_alpha, -0.48),
				_floor_detail_mark(Vector2(-12, 8), Vector2(24, 3), accent, accent_alpha, 0.48),
				_floor_detail_mark(Vector2(5, -10), Vector2(10, 3), edge, edge_alpha, 0.72),
			])
	return {}


static func _support_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.58, 1.0, 0.66, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.38, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.72, 1.0, 0.76, 1.0))
	var cadence := int(source_profile.get("cadence", 16))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.13))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var glint_alpha := float(source_profile.get("glint_alpha", 0.075))
	match role:
		"fountain":
			return _floor_detail_profile(11, 17, cadence, [
				_floor_detail_mark(Vector2(-12, -4), Vector2(24, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), accent, accent_alpha),
				_floor_detail_mark(Vector2(5, 7), Vector2(10, 3), glint, glint_alpha, 0.34),
			])
		"armory":
			return _floor_detail_profile(19, 7, cadence, [
				_floor_detail_mark(Vector2(-11, 6), Vector2(22, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(4, -9), Vector2(10, 3), glint, glint_alpha, 0.36),
			])
		"bastion", "command":
			return _floor_detail_profile(13, 23, cadence, [
				_floor_detail_mark(Vector2(-11, 5), Vector2(22, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-8, -7), Vector2(16, 3), accent, accent_alpha, -0.24),
			])
	return {}


static func _tactics_banner_floor_detail_profile(role: String) -> Dictionary:
	match role:
		"ambush":
			return _floor_detail_profile(17, 7, 19, [
				_floor_detail_mark(Vector2(-9, 7), Vector2(18, 3), Color(0.64, 1.0, 0.86, 1.0), 0.13),
				_floor_detail_mark(Vector2(4, -8), Vector2(10, 3), Color(1.0, 0.84, 0.30, 1.0), 0.08),
			])
		"armory":
			return _floor_detail_profile(11, 19, 21, [
				_floor_detail_mark(Vector2(-8, -3), Vector2(16, 3), Color(0.64, 1.0, 0.86, 1.0), 0.12),
				_floor_detail_mark(Vector2(-3, 5), Vector2(6, 3), Color(1.0, 0.84, 0.30, 1.0), 0.08),
			])
		"command":
			return _floor_detail_profile(17, 7, 19, [
				_floor_detail_mark(Vector2(-10, -7), Vector2(20, 3), Color(0.64, 1.0, 0.86, 1.0), 0.12),
				_floor_detail_mark(Vector2(4, 6), Vector2(10, 3), Color(1.0, 0.84, 0.30, 1.0), 0.08),
			])
	return {}


static func _deadeye_sight_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.54, 0.94, 1.0, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.34, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.72, 1.0, 1.0, 1.0))
	var cadence := int(source_profile.get("cadence", 15))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.145))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.095))
	var glint_alpha := float(source_profile.get("glint_alpha", 0.085))
	match role:
		"overlook":
			return _floor_detail_profile(19, 11, cadence, [
				_floor_detail_mark(Vector2(-14, -3), Vector2(28, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-3, -13), Vector2(6, 26), accent, accent_alpha),
				_floor_detail_mark(Vector2(5, -9), Vector2(12, 3), glint, glint_alpha, -0.38),
			])
		"gallery":
			return _floor_detail_profile(17, 19, cadence, [
				_floor_detail_mark(Vector2(-14, -6), Vector2(28, 3), primary, primary_alpha, -0.28),
				_floor_detail_mark(Vector2(-11, 7), Vector2(22, 3), accent, accent_alpha, 0.28),
				_floor_detail_mark(Vector2(5, -10), Vector2(10, 3), glint, glint_alpha, -0.50),
			])
	return {}


static func _line_watcher_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(1.0, 0.84, 0.30, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.88, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.70, 0.96, 1.0, 1.0))
	var cadence := int(source_profile.get("cadence", 17))
	var primary_alpha := float(source_profile.get("primary_alpha", 0.135))
	var accent_alpha := float(source_profile.get("accent_alpha", 0.085))
	var glint_alpha := float(source_profile.get("glint_alpha", 0.075))
	match role:
		"overlook":
			return _floor_detail_profile(23, 17, cadence, [
				_floor_detail_mark(Vector2(-13, 6), Vector2(26, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-10, -8), Vector2(20, 3), accent, accent_alpha, 0.36),
				_floor_detail_mark(Vector2(-2, -12), Vector2(4, 24), glint, glint_alpha),
			])
		"gallery":
			return _floor_detail_profile(29, 13, cadence, [
				_floor_detail_mark(Vector2(-14, 0), Vector2(28, 3), primary, primary_alpha),
				_floor_detail_mark(Vector2(-12, -9), Vector2(24, 3), accent, accent_alpha, -0.24),
				_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), glint, glint_alpha),
			])
	return {}


static func _gallery_lance_floor_detail_profile() -> Dictionary:
	return _floor_detail_profile(11, 13, 17, [
		_floor_detail_mark(Vector2(-13, 5), Vector2(26, 3), Color(1.0, 0.78, 0.24, 1.0), 0.14),
		_floor_detail_mark(Vector2(-10, -6), Vector2(20, 3), Color(0.68, 1.0, 0.90, 1.0), 0.08, -0.36),
	])


static func _gallery_captain_floor_detail_profile() -> Dictionary:
	return _floor_detail_profile(17, 11, 19, [
		_floor_detail_mark(Vector2(-13, -7), Vector2(26, 3), Color(1.0, 0.86, 0.34, 1.0), 0.13, -0.32),
		_floor_detail_mark(Vector2(-13, 7), Vector2(26, 3), Color(0.68, 1.0, 0.90, 1.0), 0.09, 0.32),
	])


static func _gallery_gate_lancer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "gallery" or source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(1.0, 0.84, 0.30, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.88, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(1.0, 0.58, 0.18, 1.0))
	return _floor_detail_profile(23, 11, int(source_profile.get("cadence", 16)), [
		_floor_detail_mark(Vector2(-15, -7), Vector2(30, 4), primary, float(source_profile.get("primary_alpha", 0.15)), -0.24),
		_floor_detail_mark(Vector2(-15, 7), Vector2(30, 4), accent, float(source_profile.get("accent_alpha", 0.10)), 0.24),
		_floor_detail_mark(Vector2(-3, -14), Vector2(6, 28), glint, float(source_profile.get("glint_alpha", 0.085))),
	])


static func _gallery_prism_lancer_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "gallery" or source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.72, 1.0, 0.96, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.36, 1.0))
	var glint := _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0))
	return _floor_detail_profile(19, 7, int(source_profile.get("cadence", 14)), [
		_floor_detail_mark(Vector2(-16, -8), Vector2(32, 3), primary, float(source_profile.get("primary_alpha", 0.145)), -0.36),
		_floor_detail_mark(Vector2(-16, 8), Vector2(32, 3), accent, float(source_profile.get("accent_alpha", 0.09)), 0.36),
		_floor_detail_mark(Vector2(-3, -15), Vector2(6, 30), glint, float(source_profile.get("glint_alpha", 0.085))),
	])


static func _gallery_breaker_floor_detail_profile() -> Dictionary:
	return _floor_detail_profile(13, 5, 18, [
		_floor_detail_mark(Vector2(-11, -4), Vector2(22, 3), Color(1.0, 0.58, 0.18, 1.0), 0.13),
		_floor_detail_mark(Vector2(-4, 5), Vector2(8, 10), Color(1.0, 0.84, 0.30, 1.0), 0.08),
	])


static func _gallery_rail_duelist_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "gallery" or source_profile.is_empty():
		return {}
	var primary := _profile_color(source_profile, "primary_color", Color(0.58, 0.96, 1.0, 1.0))
	var accent := _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0))
	var edge := _profile_color(source_profile, "edge_color", Color(0.62, 1.0, 0.88, 1.0))
	return _floor_detail_profile(19, 23, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-15, -5), Vector2(30, 3), primary, float(source_profile.get("primary_alpha", 0.13)), -0.24),
		_floor_detail_mark(Vector2(-15, 6), Vector2(30, 3), accent, float(source_profile.get("accent_alpha", 0.085)), 0.24),
		_floor_detail_mark(Vector2(6, -10), Vector2(10, 3), edge, float(source_profile.get("edge_alpha", 0.07)), -0.52),
	])


static func _hazard_storm_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		17,
		11,
		int(source_profile.get("cadence", 13)),
		[
			_floor_detail_mark(Vector2(-13, -5), Vector2(26, 3), _profile_color(source_profile, "primary_color", Color(0.50, 1.0, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.145)), -0.42),
			_floor_detail_mark(Vector2(-13, 5), Vector2(26, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.92, 0.42, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.42),
			_floor_detail_mark(Vector2(-2, -12), Vector2(4, 24), _profile_color(source_profile, "glint_color", Color(0.76, 1.0, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.09))),
		]
	)


static func _hazard_brace_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(17, 9, 18, [
		_floor_detail_mark(Vector2(-12, 5), Vector2(24, 3), Color(1.0, 0.82, 0.30, 1.0), 0.15),
		_floor_detail_mark(Vector2(-8, -6), Vector2(16, 3), Color(1.0, 0.92, 0.48, 1.0), 0.10),
	])


static func _hazard_thorn_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		19,
		13,
		int(source_profile.get("cadence", 15)),
		[
			_floor_detail_mark(Vector2(-12, -5), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(1.0, 0.50, 0.18, 1.0)), float(source_profile.get("primary_alpha", 0.13)), -0.42),
			_floor_detail_mark(Vector2(-12, 6), Vector2(24, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.36, 1.0)), float(source_profile.get("accent_alpha", 0.075)), 0.42),
			_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), _profile_color(source_profile, "glint_color", Color(1.0, 0.58, 0.24, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
		]
	)


static func _hazard_shield_captain_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		23,
		17,
		int(source_profile.get("cadence", 16)),
		[
			_floor_detail_mark(Vector2(-13, -6), Vector2(26, 4), _profile_color(source_profile, "primary_color", Color(0.72, 1.0, 0.90, 1.0)), float(source_profile.get("primary_alpha", 0.13)), -0.28),
			_floor_detail_mark(Vector2(-13, 6), Vector2(26, 4), _profile_color(source_profile, "accent_color", Color(1.0, 0.84, 0.30, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.28),
			_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), _profile_color(source_profile, "glint_color", Color(1.0, 0.96, 0.54, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
		]
	)


static func _hazard_fire_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(17, 5, 18, [
		_floor_detail_mark(Vector2(-12, 2), Vector2(24, 3), Color(1.0, 0.42, 0.12, 1.0), 0.14),
		_floor_detail_mark(Vector2(-3, -9), Vector2(6, 18), Color(1.0, 0.78, 0.26, 1.0), 0.08),
	])


static func _hazard_archon_fire_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		29,
		7,
		int(source_profile.get("cadence", 14)),
		[
			_floor_detail_mark(Vector2(-13, -5), Vector2(26, 4), _profile_color(source_profile, "primary_color", Color(1.0, 0.42, 0.10, 1.0)), float(source_profile.get("primary_alpha", 0.145)), -0.34),
			_floor_detail_mark(Vector2(-13, 7), Vector2(26, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.82, 0.28, 1.0)), float(source_profile.get("accent_alpha", 0.095)), 0.34),
			_floor_detail_mark(Vector2(5, -10), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(1.0, 0.96, 0.50, 1.0)), float(source_profile.get("glint_alpha", 0.085)), 0.58),
		]
	)


static func _hazard_cinder_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		31,
		9,
		int(source_profile.get("cadence", 13)),
		[
			_floor_detail_mark(Vector2(-14, -7), Vector2(28, 4), _profile_color(source_profile, "primary_color", Color(1.0, 0.34, 0.10, 1.0)), float(source_profile.get("primary_alpha", 0.15)), -0.30),
			_floor_detail_mark(Vector2(-14, 7), Vector2(28, 4), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.30, 1.0)), float(source_profile.get("accent_alpha", 0.10)), 0.30),
			_floor_detail_mark(Vector2(-3, -13), Vector2(6, 26), _profile_color(source_profile, "glint_color", Color(0.92, 0.72, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.085))),
		]
	)


static func _hazard_ash_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		29,
		13,
		int(source_profile.get("cadence", 14)),
		[
			_floor_detail_mark(Vector2(-13, -6), Vector2(26, 4), _profile_color(source_profile, "primary_color", Color(1.0, 0.42, 0.14, 1.0)), float(source_profile.get("primary_alpha", 0.145)), -0.24),
			_floor_detail_mark(Vector2(-13, 6), Vector2(26, 4), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.32, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.24),
			_floor_detail_mark(Vector2(5, -9), Vector2(12, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 0.62, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
		]
	)


static func _hazard_rune_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(7, 19, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-12, -2), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(1.0, 0.26, 0.14, 1.0)), float(source_profile.get("primary_alpha", 0.14))),
		_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), _profile_color(source_profile, "accent_color", Color(1.0, 0.82, 0.30, 1.0)), float(source_profile.get("accent_alpha", 0.08))),
		_floor_detail_mark(Vector2(6, 7), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.07)), -0.34),
	])


static func _hazard_snare_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(7, 5, 14, [
		_floor_detail_mark(Vector2(-11, 7), Vector2(22, 3), Color(0.56, 0.88, 1.0, 1.0), 0.14),
		_floor_detail_mark(Vector2(-3, 1), Vector2(6, 14), Color(0.82, 1.0, 1.0, 1.0), 0.08),
	])


static func _hazard_shock_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(5, 13, 15, [
		_floor_detail_mark(Vector2(-10, -2), Vector2(20, 3), Color(0.50, 1.0, 1.0, 1.0), 0.14),
		_floor_detail_mark(Vector2(-2, -10), Vector2(4, 20), Color(0.72, 1.0, 1.0, 1.0), 0.08),
	])


static func _hazard_lance_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(9, 7, 16, [
		_floor_detail_mark(Vector2(-12, 5), Vector2(24, 3), Color(1.0, 0.78, 0.24, 1.0), 0.14),
	])


static func _hazard_time_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(19, 7, 21, [
		_floor_detail_mark(Vector2(-10, -2), Vector2(20, 3), Color(0.92, 0.76, 1.0, 1.0), 0.13),
		_floor_detail_mark(Vector2(-3, -9), Vector2(6, 18), Color(1.0, 0.88, 0.48, 1.0), 0.07),
	])


static func _hazard_clockwarden_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(29, 11, 23, [
		_floor_detail_mark(Vector2(-12, -6), Vector2(24, 4), Color(1.0, 0.78, 0.28, 1.0), 0.14),
		_floor_detail_mark(Vector2(-12, 6), Vector2(24, 4), Color(0.68, 0.52, 1.0, 1.0), 0.10),
	])


static func _hazard_oath_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	var marks := [
		_floor_detail_mark(Vector2(-12, 1), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.86, 1.0)), float(source_profile.get("accent_alpha", 0.08))),
		_floor_detail_mark(Vector2(6, 7), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(1.0, 0.88, 0.42, 1.0)), float(source_profile.get("glint_alpha", 0.075)), -0.34),
	]
	if bool(source_profile.get("include_archon_glint", false)):
		marks.append(_floor_detail_mark(Vector2(-9, -7), Vector2(18, 3), _profile_color(source_profile, "glint_color", Color(1.0, 0.88, 0.42, 1.0)), float(source_profile.get("glint_alpha", 0.075)), 0.34))
	return _floor_detail_profile(29, 17, int(source_profile.get("cadence", 16)), marks)


static func _hazard_break_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(13, 7, 16, [
		_floor_detail_mark(Vector2(-11, -2), Vector2(22, 3), Color(1.0, 0.58, 0.18, 1.0), 0.14),
		_floor_detail_mark(Vector2(-4, 5), Vector2(8, 10), Color(1.0, 0.78, 0.28, 1.0), 0.08),
	])


static func _hazard_anchor_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(17, 11, 19, [
		_floor_detail_mark(Vector2(-11, 8), Vector2(22, 3), Color(0.62, 1.0, 0.90, 1.0), 0.13),
		_floor_detail_mark(Vector2(-3, -8), Vector2(6, 16), Color(0.72, 0.92, 1.0, 1.0), 0.08),
	])


static func _bastion_brace_floor_detail_profile(role: String) -> Dictionary:
	if role != "bastion":
		return {}
	return _floor_detail_profile(13, 7, 17, [
		_floor_detail_mark(Vector2(-11, -3), Vector2(22, 3), Color(1.0, 0.82, 0.30, 1.0), 0.15),
		_floor_detail_mark(Vector2(-3, 5), Vector2(6, 12), Color(0.62, 1.0, 0.86, 1.0), 0.08),
	])


static func _bastion_thorn_floor_detail_profile(role: String) -> Dictionary:
	if role != "bastion":
		return {}
	return _floor_detail_profile(19, 11, 19, [
		_floor_detail_mark(Vector2(-12, -5), Vector2(24, 3), Color(1.0, 0.48, 0.18, 1.0), 0.13, -0.40),
		_floor_detail_mark(Vector2(-12, 6), Vector2(24, 3), Color(1.0, 0.86, 0.36, 1.0), 0.09, 0.40),
	])


static func _bastion_ash_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "bastion" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		29,
		13,
		int(source_profile.get("cadence", 14)),
		[
			_floor_detail_mark(Vector2(-14, -7), Vector2(28, 4), _profile_color(source_profile, "primary_color", Color(1.0, 0.42, 0.14, 1.0)), float(source_profile.get("primary_alpha", 0.145)), -0.28),
			_floor_detail_mark(Vector2(-14, 7), Vector2(28, 4), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.32, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.28),
			_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 0.62, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
		]
	)


static func _bastion_captain_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "bastion" or source_profile.is_empty():
		return {}
	return _triple_profile_floor_detail(
		source_profile,
		23,
		13,
		int(source_profile.get("cadence", 16)),
		[
			_floor_detail_mark(Vector2(-13, -6), Vector2(26, 4), _profile_color(source_profile, "primary_color", Color(0.72, 1.0, 0.90, 1.0)), float(source_profile.get("primary_alpha", 0.13)), -0.24),
			_floor_detail_mark(Vector2(-13, 6), Vector2(26, 4), _profile_color(source_profile, "accent_color", Color(1.0, 0.84, 0.30, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.24),
			_floor_detail_mark(Vector2(5, -9), Vector2(12, 3), _profile_color(source_profile, "glint_color", Color(1.0, 0.96, 0.54, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
		]
	)


static func _bastion_ward_floor_detail_profile(role: String) -> Dictionary:
	if role != "bastion":
		return {}
	return _floor_detail_profile(11, 17, 18, [
		_floor_detail_mark(Vector2(-10, 0), Vector2(20, 3), Color(1.0, 0.92, 0.48, 1.0), 0.13),
		_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), Color(1.0, 0.82, 0.28, 1.0), 0.07),
	])


static func _hazard_frost_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(13, 7, int(source_profile.get("cadence", 19)), [
		_floor_detail_mark(Vector2(-12, 4), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(0.58, 0.96, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.14))),
		_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.46, 1.0)), float(source_profile.get("accent_alpha", 0.08))),
		_floor_detail_mark(Vector2(6, -5), Vector2(8, 3), _profile_color(source_profile, "glint_color", Color(0.72, 1.0, 0.94, 1.0)), float(source_profile.get("glint_alpha", 0.07)), 0.50),
	])


static func _hazard_prism_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(31, 13, int(source_profile.get("cadence", 16)), [
		_floor_detail_mark(Vector2(-13, -2), Vector2(26, 3), _profile_color(source_profile, "primary_color", Color(0.78, 1.0, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.135)), -0.22),
		_floor_detail_mark(Vector2(-2, -13), Vector2(4, 26), _profile_color(source_profile, "accent_color", Color(1.0, 0.92, 0.50, 1.0)), float(source_profile.get("accent_alpha", 0.085)), 0.22),
		_floor_detail_mark(Vector2(5, -8), Vector2(12, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.08)), 0.58),
	])


static func _hazard_summon_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(23, 5, int(source_profile.get("cadence", 18)), [
		_floor_detail_mark(Vector2(-11, 2), Vector2(22, 3), _profile_color(source_profile, "primary_color", Color(0.74, 0.94, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-4, -9), Vector2(8, 18), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0)), float(source_profile.get("accent_alpha", 0.085))),
		_floor_detail_mark(Vector2(5, 7), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.075)), -0.40),
	])


static func _hazard_siphon_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(17, 13, int(source_profile.get("cadence", 18)), [
		_floor_detail_mark(Vector2(-10, 3), Vector2(20, 3), _profile_color(source_profile, "primary_color", Color(0.88, 1.0, 0.46, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.36, 1.0)), float(source_profile.get("accent_alpha", 0.07))),
		_floor_detail_mark(Vector2(5, 7), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.62, 1.0, 0.86, 1.0)), float(source_profile.get("glint_alpha", 0.075)), -0.34),
	])


static func _hazard_hex_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(23, 11, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-11, 0), Vector2(22, 3), _profile_color(source_profile, "primary_color", Color(1.0, 0.54, 0.92, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0)), float(source_profile.get("accent_alpha", 0.07))),
		_floor_detail_mark(Vector2(6, -5), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.08)), 0.42),
	])


static func _hazard_bind_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(11, 9, 17, [
		_floor_detail_mark(Vector2(-12, -3), Vector2(24, 3), Color(0.72, 0.92, 1.0, 1.0), 0.13),
		_floor_detail_mark(Vector2(-3, 5), Vector2(6, 12), Color(0.48, 0.78, 1.0, 1.0), 0.08),
	])


static func _hazard_miasma_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(13, 3, 15, [
		_floor_detail_mark(Vector2(-10, 4), Vector2(20, 3), Color(0.58, 1.0, 0.42, 1.0), 0.13),
		_floor_detail_mark(Vector2(-5, -7), Vector2(10, 3), Color(0.72, 1.0, 0.48, 1.0), 0.08),
	])


static func _hazard_plague_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(11, 17, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-12, -4), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(0.82, 1.0, 0.34, 1.0)), float(source_profile.get("primary_alpha", 0.14))),
		_floor_detail_mark(Vector2(-4, 4), Vector2(8, 14), _profile_color(source_profile, "accent_color", Color(1.0, 0.90, 0.40, 1.0)), float(source_profile.get("accent_alpha", 0.075)), 0.22),
		_floor_detail_mark(Vector2(5, 8), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.60, 1.0, 0.36, 1.0)), float(source_profile.get("glint_alpha", 0.085)), -0.46),
	])


static func _hazard_rift_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(19, 5, 20, [
		_floor_detail_mark(Vector2(-12, -3), Vector2(24, 3), Color(1.0, 0.54, 0.18, 1.0), 0.13),
		_floor_detail_mark(Vector2(-9, 6), Vector2(18, 3), Color(1.0, 0.78, 0.28, 1.0), 0.08),
	])


static func _hazard_rift_harvester_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "hazard" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(23, 11, int(source_profile.get("cadence", 13)), [
		_floor_detail_mark(Vector2(-13, -6), Vector2(26, 4), _profile_color(source_profile, "primary_color", Color(1.0, 0.42, 0.12, 1.0)), float(source_profile.get("primary_alpha", 0.15)), -0.38),
		_floor_detail_mark(Vector2(-13, 6), Vector2(26, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.82, 0.28, 1.0)), float(source_profile.get("accent_alpha", 0.10)), 0.38),
		_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), _profile_color(source_profile, "glint_color", Color(0.92, 0.72, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
	])


static func _hazard_ward_floor_detail_profile(role: String) -> Dictionary:
	if role != "hazard":
		return {}
	return _floor_detail_profile(11, 17, 18, [
		_floor_detail_mark(Vector2(-11, -1), Vector2(22, 3), Color(1.0, 0.84, 0.30, 1.0), 0.14),
		_floor_detail_mark(Vector2(-3, -10), Vector2(6, 20), Color(1.0, 0.92, 0.48, 1.0), 0.08),
	])


static func _shrine_summon_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "shrine" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(17, 7, int(source_profile.get("cadence", 18)), [
		_floor_detail_mark(Vector2(-12, 3), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(0.74, 0.94, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-4, -10), Vector2(8, 20), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0)), float(source_profile.get("accent_alpha", 0.085))),
		_floor_detail_mark(Vector2(6, 8), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.075)), -0.40),
	])


static func _shrine_rune_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "shrine" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(7, 19, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-13, -6), Vector2(26, 3), _profile_color(source_profile, "primary_color", Color(1.0, 0.30, 0.18, 1.0)), float(source_profile.get("primary_alpha", 0.145)), -0.36),
		_floor_detail_mark(Vector2(-13, 7), Vector2(26, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.84, 0.30, 1.0)), float(source_profile.get("accent_alpha", 0.09)), 0.36),
		_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
	])


static func _shrine_siphon_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "shrine" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(13, 17, int(source_profile.get("cadence", 18)), [
		_floor_detail_mark(Vector2(-12, 4), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(0.88, 1.0, 0.46, 1.0)), float(source_profile.get("primary_alpha", 0.13))),
		_floor_detail_mark(Vector2(-3, -11), Vector2(6, 22), _profile_color(source_profile, "accent_color", Color(1.0, 0.88, 0.36, 1.0)), float(source_profile.get("accent_alpha", 0.085))),
		_floor_detail_mark(Vector2(6, -7), Vector2(10, 3), _profile_color(source_profile, "glint_color", Color(0.62, 1.0, 0.86, 1.0)), float(source_profile.get("glint_alpha", 0.075)), 0.38),
	])


static func _shrine_hex_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "shrine" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(19, 11, int(source_profile.get("cadence", 17)), [
		_floor_detail_mark(Vector2(-12, -4), Vector2(24, 3), _profile_color(source_profile, "primary_color", Color(1.0, 0.54, 0.92, 1.0)), float(source_profile.get("primary_alpha", 0.135)), -0.26),
		_floor_detail_mark(Vector2(-12, 7), Vector2(24, 3), _profile_color(source_profile, "accent_color", Color(1.0, 0.86, 0.34, 1.0)), float(source_profile.get("accent_alpha", 0.085)), 0.26),
		_floor_detail_mark(Vector2(-3, -12), Vector2(6, 24), _profile_color(source_profile, "glint_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("glint_alpha", 0.08))),
	])


static func _shrine_oath_floor_detail_profile(role: String, source_profile: Dictionary) -> Dictionary:
	if role != "shrine" or source_profile.is_empty():
		return {}
	return _floor_detail_profile(23, 13, int(source_profile.get("cadence", 16)), [
		_floor_detail_mark(Vector2(-13, 0), Vector2(26, 3), _profile_color(source_profile, "primary_color", Color(0.92, 0.78, 1.0, 1.0)), float(source_profile.get("primary_alpha", 0.14))),
		_floor_detail_mark(Vector2(-3, -13), Vector2(6, 26), _profile_color(source_profile, "accent_color", Color(0.62, 1.0, 0.86, 1.0)), float(source_profile.get("accent_alpha", 0.09))),
		_floor_detail_mark(Vector2(-9, -9), Vector2(18, 3), _profile_color(source_profile, "glint_color", Color(1.0, 0.88, 0.42, 1.0)), float(source_profile.get("glint_alpha", 0.075)), 0.34),
	])


static func _triple_profile_floor_detail(_source_profile: Dictionary, seed_x: int, seed_y: int, cadence: int, marks: Array) -> Dictionary:
	return _floor_detail_profile(seed_x, seed_y, cadence, marks)


static func _profile_color(profile: Dictionary, key: String, fallback: Color) -> Color:
	return profile.get(key, fallback)


static func _read_flourish_mark(from_side: float, from_forward: float, to_side: float, to_forward: float, color: Color, width: float, duration: float) -> Dictionary:
	return {
		"from_side": from_side,
		"from_forward": from_forward,
		"to_side": to_side,
		"to_forward": to_forward,
		"color": color,
		"width": width,
		"duration": duration,
	}


static func _normal_attack_refund_feedback(refund_key: String, amount: float, index: int) -> Dictionary:
	var label := "Skill"
	var color := Color(0.72, 1.0, 0.90, 1.0)
	match refund_key:
		"guard_refund":
			label = "Guard"
			color = Color(0.54, 0.94, 1.0, 1.0)
		"focus_refund":
			label = "Thrust"
			color = Color(0.70, 1.0, 0.96, 1.0)
		"backstep_refund":
			label = "Backstep"
			color = Color(0.82, 0.70, 1.0, 1.0)
		"crescent_refund":
			label = "Crescent"
			color = Color(0.72, 1.0, 0.48, 1.0)
		"sunder_refund":
			label = "Sunder"
			color = Color(1.0, 0.78, 0.28, 1.0)
		"riposte_refund":
			label = "Riposte"
			color = Color(0.62, 1.0, 0.94, 1.0)
		"rune_cleave_refund":
			label = "Rune"
			color = Color(1.0, 0.60, 0.28, 1.0)
	return {
		"label": label + " -" + str(snappedf(amount, 0.01)) + "s",
		"offset": Vector2(-34, -88 - index * 14),
		"color": color,
		"burst_color": Color(color.r, color.g, color.b, 0.18),
	}


static func room_pressure_profile(ratio: float, dominant_role: String, room_role: String) -> Dictionary:
	var clamped_ratio := clampf(ratio, 0.0, 1.35)
	var profile := {
		"bar_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.16,
		"side_alpha": 0.0,
		"critical_alpha": 0.0,
		"stripe_count": 0,
		"stripe_alpha": 0.0,
		"bar_height": 3.0,
		"badge_height": 16.0,
	}
	if clamped_ratio >= 0.70:
		profile["side_alpha"] = 0.08 + minf(clamped_ratio, 1.0) * 0.08
		profile["stripe_count"] = 2
		profile["stripe_alpha"] = 0.08
	if clamped_ratio >= 1.0:
		profile["critical_alpha"] = 0.16
		profile["stripe_count"] = 4
		profile["stripe_alpha"] = 0.13
		profile["bar_height"] = 4.0
	if dominant_role == "boss" or room_role == "exit":
		profile["stripe_count"] = maxi(int(profile["stripe_count"]), 5)
		profile["critical_alpha"] = maxf(float(profile["critical_alpha"]), 0.20)
	if dominant_role == "sentinel" or dominant_role == "warder" or room_role == "bastion":
		profile["badge_height"] = 20.0
	if dominant_role == "marksman" or room_role == "overlook":
		profile["stripe_count"] = maxi(int(profile["stripe_count"]), 3)
		profile["stripe_alpha"] = maxf(float(profile["stripe_alpha"]), 0.10)
		profile["side_alpha"] = maxf(float(profile["side_alpha"]), 0.10)
	if dominant_role == "lancer" or dominant_role == "breaker" or room_role == "gallery":
		profile["stripe_count"] = maxi(int(profile["stripe_count"]), 3)
		profile["stripe_alpha"] = maxf(float(profile["stripe_alpha"]), 0.11)
		profile["side_alpha"] = maxf(float(profile["side_alpha"]), 0.11)
	if dominant_role == "herald" or room_role == "command":
		profile["stripe_count"] = maxi(int(profile["stripe_count"]), 4)
		profile["stripe_alpha"] = maxf(float(profile["stripe_alpha"]), 0.12)
		profile["side_alpha"] = maxf(float(profile["side_alpha"]), 0.12)
		profile["badge_height"] = 20.0
	if room_role == "bastion":
		profile["stripe_count"] = maxi(int(profile["stripe_count"]), 3)
		profile["stripe_alpha"] = maxf(float(profile["stripe_alpha"]), 0.11)
		profile["side_alpha"] = maxf(float(profile["side_alpha"]), 0.12)
	return profile


static func enemy_room_tactical_profile(dominant_role: String, ratio: float, room_role: String) -> Dictionary:
	if dominant_role == "":
		return {}
	var clamped_ratio := clampf(ratio, 0.0, 1.35)
	var intensity := 0.08 + minf(clamped_ratio, 1.0) * 0.08
	var color := _enemy_tactical_color(dominant_role)
	var accent := _enemy_tactical_accent_color(dominant_role, room_role)
	var marks: Array[Dictionary] = []
	match dominant_role:
		"boss":
			marks.append(_enemy_tactical_mark(Vector2(-46, -24), Vector2(92, 5), color, intensity + 0.05))
			marks.append(_enemy_tactical_mark(Vector2(-46, 19), Vector2(92, 5), accent, intensity * 0.86))
			marks.append(_enemy_tactical_mark(Vector2(-4, -36), Vector2(8, 72), color, intensity * 0.72))
		"breaker", "heavy":
			marks.append(_enemy_tactical_mark(Vector2(-36, -18), Vector2(72, 5), color, intensity + 0.03, -0.18))
			marks.append(_enemy_tactical_mark(Vector2(-26, 12), Vector2(52, 4), accent, intensity * 0.82, 0.22))
			marks.append(_enemy_tactical_mark(Vector2(-4, -28), Vector2(8, 56), color, intensity * 0.56))
		"lancer", "charger":
			marks.append(_enemy_tactical_mark(Vector2(-42, -4), Vector2(84, 4), color, intensity + 0.02))
			marks.append(_enemy_tactical_mark(Vector2(10, -22), Vector2(32, 3), accent, intensity * 0.80, -0.42))
			marks.append(_enemy_tactical_mark(Vector2(10, 19), Vector2(32, 3), accent, intensity * 0.64, 0.42))
		"marksman", "bombardier", "caster":
			marks.append(_enemy_tactical_mark(Vector2(-44, -20), Vector2(88, 3), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-44, 20), Vector2(88, 3), accent, intensity * 0.76))
			marks.append(_enemy_tactical_mark(Vector2(-3, -32), Vector2(6, 64), color, intensity * 0.46))
		"timekeeper", "binder", "hexbinder", "oracle":
			marks.append(_enemy_tactical_mark(Vector2(-34, -18), Vector2(68, 4), color, intensity, -0.20))
			marks.append(_enemy_tactical_mark(Vector2(-34, 14), Vector2(68, 4), accent, intensity * 0.78, 0.20))
			marks.append(_enemy_tactical_mark(Vector2(-4, -30), Vector2(8, 60), color, intensity * 0.50))
		"summoner", "siphoner", "runesmith":
			marks.append(_enemy_tactical_mark(Vector2(-32, -4), Vector2(64, 4), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-4, -32), Vector2(8, 64), accent, intensity * 0.72))
			marks.append(_enemy_tactical_mark(Vector2(-22, -22), Vector2(44, 3), color, intensity * 0.56, -0.42))
		"herald", "mender", "support", "warder":
			marks.append(_enemy_tactical_mark(Vector2(-42, -18), Vector2(84, 4), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-28, 0), Vector2(56, 4), accent, intensity * 0.80))
			marks.append(_enemy_tactical_mark(Vector2(-42, 16), Vector2(84, 3), color, intensity * 0.62))
		"stalker", "mirror", "leaper", "dodger":
			marks.append(_enemy_tactical_mark(Vector2(-34, -21), Vector2(68, 3), color, intensity, -0.34))
			marks.append(_enemy_tactical_mark(Vector2(-24, 5), Vector2(56, 3), accent, intensity * 0.74, 0.28))
			marks.append(_enemy_tactical_mark(Vector2(-10, 21), Vector2(42, 3), color, intensity * 0.55, -0.18))
		"sweeper", "duelist":
			marks.append(_enemy_tactical_mark(Vector2(-34, -15), Vector2(68, 4), color, intensity + 0.01, -0.28))
			marks.append(_enemy_tactical_mark(Vector2(-34, 14), Vector2(68, 4), accent, intensity * 0.82, 0.28))
			marks.append(_enemy_tactical_mark(Vector2(-3, -26), Vector2(6, 52), color, intensity * 0.44))
		"sentinel", "armored":
			marks.append(_enemy_tactical_mark(Vector2(-32, -22), Vector2(64, 5), color, intensity + 0.02))
			marks.append(_enemy_tactical_mark(Vector2(-32, 18), Vector2(64, 4), accent, intensity * 0.76))
			marks.append(_enemy_tactical_mark(Vector2(-5, -24), Vector2(10, 48), color, intensity * 0.52))
		"conductor":
			marks.append(_enemy_tactical_mark(Vector2(-38, -18), Vector2(76, 3), color, intensity + 0.01, -0.24))
			marks.append(_enemy_tactical_mark(Vector2(-38, 16), Vector2(76, 3), accent, intensity * 0.78, 0.24))
			marks.append(_enemy_tactical_mark(Vector2(-3, -30), Vector2(6, 60), color, intensity * 0.48))
		"spore", "sapper", "trapper", "igniter":
			marks.append(_enemy_tactical_mark(Vector2(-34, -18), Vector2(68, 4), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-20, 12), Vector2(40, 4), accent, intensity * 0.82))
			marks.append(_enemy_tactical_mark(Vector2(-3, -30), Vector2(6, 60), color, intensity * 0.42))
		_:
			return {}
	if room_role == "scout" or room_role == "waystone":
		marks.append(_enemy_tactical_mark(Vector2(-24, 28), Vector2(48, 3), accent, intensity * 0.68))
	return {
		"active": not marks.is_empty(),
		"marks": marks,
	}


static func room_combo_pressure_visual_profile(combo_profile: Dictionary, ratio: float, room_role: String) -> Dictionary:
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return {}
	var dominant_tag := str(combo_profile.get("dominant_tag", ""))
	if dominant_tag == "":
		return {}
	var secondary_tag := str(combo_profile.get("secondary_tag", ""))
	var severity := int(combo_profile.get("severity", 0))
	var clamped_ratio := clampf(ratio, 0.0, 1.35)
	var intensity := 0.055 + minf(clamped_ratio, 1.0) * 0.045 + float(severity) * 0.012
	var color := _room_combo_pressure_color(dominant_tag)
	var accent := _room_combo_pressure_color(secondary_tag) if secondary_tag != "" else room_role_glyph_accent_color(room_role)
	var marks: Array[Dictionary] = []
	match dominant_tag:
		"control":
			marks.append(_enemy_tactical_mark(Vector2(-30, -30), Vector2(60, 3), color, intensity, -0.38))
			marks.append(_enemy_tactical_mark(Vector2(-30, 27), Vector2(60, 3), color, intensity * 0.85, 0.38))
			marks.append(_enemy_tactical_mark(Vector2(-3, -26), Vector2(6, 52), accent, intensity * 0.62))
		"lane":
			marks.append(_enemy_tactical_mark(Vector2(-50, -8), Vector2(100, 3), color, intensity + 0.018))
			marks.append(_enemy_tactical_mark(Vector2(-50, 8), Vector2(100, 3), accent, intensity * 0.72))
			if severity >= 3:
				marks.append(_enemy_tactical_mark(Vector2(-38, -22), Vector2(76, 3), color, intensity * 0.58))
		"zone":
			marks.append(_enemy_tactical_mark(Vector2(-34, -24), Vector2(68, 4), color, intensity))
			marks.append(_enemy_tactical_mark(Vector2(-34, 20), Vector2(68, 4), accent, intensity * 0.76))
			marks.append(_enemy_tactical_mark(Vector2(-24, -34), Vector2(4, 68), color, intensity * 0.54))
			marks.append(_enemy_tactical_mark(Vector2(20, -34), Vector2(4, 68), accent, intensity * 0.48))
		"burst":
			marks.append(_enemy_tactical_mark(Vector2(-38, -22), Vector2(74, 3), color, intensity, -0.42))
			marks.append(_enemy_tactical_mark(Vector2(-30, 0), Vector2(64, 3), accent, intensity * 0.84, 0.34))
			marks.append(_enemy_tactical_mark(Vector2(-10, 21), Vector2(40, 3), color, intensity * 0.62, -0.22))
		"shield":
			marks.append(_enemy_tactical_mark(Vector2(-32, -26), Vector2(64, 5), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-32, 21), Vector2(64, 4), accent, intensity * 0.72))
			marks.append(_enemy_tactical_mark(Vector2(-6, -24), Vector2(12, 48), color, intensity * 0.46))
		"support":
			marks.append(_enemy_tactical_mark(Vector2(-42, -24), Vector2(84, 4), color, intensity))
			marks.append(_enemy_tactical_mark(Vector2(-24, -3), Vector2(48, 5), accent, intensity * 0.78))
			marks.append(_enemy_tactical_mark(Vector2(-42, 22), Vector2(84, 3), color, intensity * 0.58))
		"ritual":
			marks.append(_enemy_tactical_mark(Vector2(-34, -4), Vector2(68, 4), color, intensity + 0.01))
			marks.append(_enemy_tactical_mark(Vector2(-4, -34), Vector2(8, 68), accent, intensity * 0.70))
			marks.append(_enemy_tactical_mark(Vector2(-24, -24), Vector2(48, 3), color, intensity * 0.54, -0.42))
	if severity >= 4:
		marks.append(_enemy_tactical_mark(Vector2(-44, 32), Vector2(88, 3), accent, intensity * 0.72))
	return {
		"active": not marks.is_empty(),
		"marks": marks,
	}


static func _enemy_tactical_color(dominant_role: String) -> Color:
	match dominant_role:
		"boss", "breaker", "heavy", "igniter", "sapper":
			return Color(1.0, 0.44, 0.18, 1.0)
		"lancer", "charger", "sentinel", "armored":
			return Color(1.0, 0.78, 0.28, 1.0)
		"marksman", "bombardier", "caster", "conductor":
			return Color(0.58, 0.94, 1.0, 1.0)
		"timekeeper", "binder", "hexbinder", "oracle", "runesmith":
			return Color(0.86, 0.72, 1.0, 1.0)
		"summoner", "siphoner", "spore":
			return Color(0.72, 1.0, 0.66, 1.0)
		"herald", "mender", "support", "warder":
			return Color(1.0, 0.82, 0.32, 1.0)
		"stalker", "mirror", "leaper", "dodger", "sweeper", "duelist":
			return Color(0.72, 1.0, 0.92, 1.0)
	return Color(0.92, 0.82, 0.62, 1.0)


static func _enemy_tactical_accent_color(dominant_role: String, room_role: String) -> Color:
	var room_accent := room_role_glyph_accent_color(room_role)
	match dominant_role:
		"boss", "breaker", "heavy", "igniter", "sapper":
			return Color(1.0, 0.86, 0.34, 1.0)
		"marksman", "bombardier", "caster", "conductor":
			return Color(1.0, 0.90, 0.42, 1.0)
		"timekeeper", "binder", "hexbinder", "oracle", "runesmith":
			return Color(0.62, 1.0, 0.86, 1.0)
		"stalker", "mirror", "leaper", "dodger":
			return Color(0.82, 0.70, 1.0, 1.0)
		"herald", "mender", "support", "warder":
			return room_accent.lerp(Color(1.0, 0.90, 0.42, 1.0), 0.50)
	return room_accent


static func _room_combo_pressure_color(tag: String) -> Color:
	match tag:
		"control":
			return Color(0.88, 0.70, 1.0, 1.0)
		"lane":
			return Color(0.58, 0.94, 1.0, 1.0)
		"zone":
			return Color(1.0, 0.48, 0.18, 1.0)
		"burst":
			return Color(0.62, 1.0, 0.90, 1.0)
		"shield":
			return Color(1.0, 0.82, 0.30, 1.0)
		"support":
			return Color(0.74, 1.0, 0.68, 1.0)
		"ritual":
			return Color(1.0, 0.56, 0.92, 1.0)
	return Color(0.92, 0.82, 0.62, 1.0)


static func _enemy_tactical_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func elite_room_pressure_profile(elite_trait_name: String, ratio: float, room_role: String) -> Dictionary:
	var clamped_ratio := clampf(ratio, 0.0, 1.35)
	match elite_trait_name:
		"bulwark":
			var profile := {
				"color": Color(1.0, 0.86, 0.32, 1.0),
				"accent_color": Color(1.0, 0.58, 0.26, 1.0),
				"rail_alpha": 0.13 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.06,
				"relay_alpha": 0.07 + minf(clamped_ratio, 1.0) * 0.05,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "bastion":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.20)
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.17)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.14)
			profile["center_marks"] = [
				_elite_pressure_mark(Vector2(-34, -6), Vector2(68, 5), profile["color"], 0.08 + minf(clamped_ratio, 1.0) * 0.08),
				_elite_pressure_mark(Vector2(-26, 8), Vector2(52, 4), profile["accent_color"], 0.06 + minf(clamped_ratio, 1.0) * 0.06),
				_elite_pressure_mark(Vector2(-4, -22), Vector2(8, 44), profile["color"], 0.04 + minf(clamped_ratio, 1.0) * 0.05),
			]
			return profile
		"swift":
			var profile := {
				"color": Color(0.58, 1.0, 0.90, 1.0),
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"rail_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.07 + minf(clamped_ratio, 1.0) * 0.05,
				"relay_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "ambush" or room_role == "dojo":
				profile["standard_count"] = 3
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.18)
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.17)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.16)
			profile["center_marks"] = [
				_elite_pressure_mark(Vector2(-34, -16), Vector2(58, 3), profile["color"], 0.08 + minf(clamped_ratio, 1.0) * 0.07, -0.34),
				_elite_pressure_mark(Vector2(-24, -2), Vector2(58, 3), profile["accent_color"], 0.05 + minf(clamped_ratio, 1.0) * 0.06, 0.28),
				_elite_pressure_mark(Vector2(-10, 12), Vector2(40, 3), profile["color"], 0.05 + minf(clamped_ratio, 1.0) * 0.05, -0.22),
			]
			return profile
		"volatile":
			var profile := {
				"color": Color(1.0, 0.48, 0.18, 1.0),
				"accent_color": Color(0.72, 1.0, 1.0, 1.0),
				"rail_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.14 + minf(clamped_ratio, 1.0) * 0.08,
				"relay_alpha": 0.08 + minf(clamped_ratio, 1.0) * 0.06,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "hazard":
				profile["standard_count"] = 3
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.22)
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.18)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.15)
			profile["center_marks"] = [
				_elite_pressure_mark(Vector2(-30, -5), Vector2(60, 5), profile["color"], 0.10 + minf(clamped_ratio, 1.0) * 0.10, 0.18),
				_elite_pressure_mark(Vector2(-5, -28), Vector2(10, 56), profile["color"], 0.07 + minf(clamped_ratio, 1.0) * 0.07),
				_elite_pressure_mark(Vector2(-18, 10), Vector2(36, 4), profile["accent_color"], 0.05 + minf(clamped_ratio, 1.0) * 0.06, -0.42),
			]
			return profile
		"runebound":
			var profile := {
				"color": Color(1.0, 0.34, 0.18, 1.0),
				"accent_color": Color(1.0, 0.78, 0.34, 1.0),
				"rail_alpha": 0.11 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.13 + minf(clamped_ratio, 1.0) * 0.08,
				"relay_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.07,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "hazard" or room_role == "shrine":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.18)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.16)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.22)
			profile["center_marks"] = [
				_elite_pressure_mark(Vector2(-32, -4), Vector2(64, 4), profile["color"], 0.08 + minf(clamped_ratio, 1.0) * 0.08),
				_elite_pressure_mark(Vector2(-4, -30), Vector2(8, 60), profile["accent_color"], 0.06 + minf(clamped_ratio, 1.0) * 0.07),
				_elite_pressure_mark(Vector2(-18, -18), Vector2(36, 3), Color(0.62, 1.0, 0.88, 1.0), 0.05 + minf(clamped_ratio, 1.0) * 0.05),
			]
			return profile
		"commander":
			var profile := {
				"color": Color(1.0, 0.70, 0.28, 1.0),
				"accent_color": Color(0.62, 1.0, 0.86, 1.0),
				"rail_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"relay_alpha": 0.08 + minf(clamped_ratio, 1.0) * 0.06,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.85 or room_role == "command":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.18)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.13)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.22)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.16)
			profile["center_marks"] = [
				_elite_pressure_mark(Vector2(-38, -18), Vector2(76, 4), profile["color"], 0.08 + minf(clamped_ratio, 1.0) * 0.08),
				_elite_pressure_mark(Vector2(-38, 14), Vector2(76, 4), profile["accent_color"], 0.05 + minf(clamped_ratio, 1.0) * 0.06),
				_elite_pressure_mark(Vector2(-5, -26), Vector2(10, 52), profile["color"], 0.05 + minf(clamped_ratio, 1.0) * 0.05),
			]
			return profile
		"stormcharged":
			var profile := {
				"color": Color(0.62, 1.0, 1.0, 1.0),
				"accent_color": Color(1.0, 0.90, 0.42, 1.0),
				"rail_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.07,
				"relay_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.80 or room_role == "overlook" or room_role == "gallery":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.19)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.16)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.20)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.18)
			return profile
		"frostbound":
			var profile := {
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"rail_alpha": 0.09 + minf(clamped_ratio, 1.0) * 0.07,
				"standard_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"relay_alpha": 0.07 + minf(clamped_ratio, 1.0) * 0.05,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "hazard":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.17)
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.20)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.15)
			return profile
		"mirage":
			var profile := {
				"color": Color(0.82, 0.68, 1.0, 1.0),
				"accent_color": Color(0.62, 1.0, 0.90, 1.0),
				"rail_alpha": 0.10 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.08 + minf(clamped_ratio, 1.0) * 0.06,
				"relay_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "ambush" or room_role == "dojo":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.18)
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.18)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.18)
			return profile
		"blightbound":
			var profile := {
				"color": Color(0.72, 1.0, 0.36, 1.0),
				"accent_color": Color(1.0, 0.92, 0.44, 1.0),
				"rail_alpha": 0.11 + minf(clamped_ratio, 1.0) * 0.08,
				"standard_alpha": 0.12 + minf(clamped_ratio, 1.0) * 0.08,
				"relay_alpha": 0.08 + minf(clamped_ratio, 1.0) * 0.06,
				"standard_count": 2,
			}
			if clamped_ratio >= 0.75 or room_role == "hazard":
				profile["standard_count"] = 3
				profile["rail_alpha"] = maxf(float(profile["rail_alpha"]), 0.18)
				profile["standard_alpha"] = maxf(float(profile["standard_alpha"]), 0.20)
			if clamped_ratio >= 1.0:
				profile["standard_count"] = 4
				profile["relay_alpha"] = maxf(float(profile["relay_alpha"]), 0.16)
			return profile
	return {}


static func _elite_pressure_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func room_clear_stamp_profile(role: String, base_color: Color) -> Dictionary:
	var stamp_color := base_color.lerp(Color(0.62, 1.0, 0.86, 1.0), 0.48)
	var marks := [
		_clear_stamp_mark(Vector2(-24, -3), Vector2(48, 6), stamp_color, 0.30),
		_clear_stamp_mark(Vector2(-3, 24), Vector2(6, 48), stamp_color, 0.24),
		_clear_stamp_mark(Vector2(-18, -14), Vector2(36, 4), stamp_color, 0.20),
	]
	match role:
		"hazard":
			marks.append(_clear_stamp_mark(Vector2(-30, 18), Vector2(60, 4), stamp_color, 0.22))
		"ambush":
			marks.append(_clear_stamp_mark(Vector2(-28, -18), Vector2(56, 4), stamp_color, 0.22))
		"overlook":
			marks.append(_clear_stamp_mark(Vector2(-34, -18), Vector2(68, 4), Color(0.58, 0.94, 1.0, 1.0), 0.20))
			marks.append(_clear_stamp_mark(Vector2(-34, 18), Vector2(68, 4), stamp_color, 0.16))
			marks.append(_clear_stamp_mark(Vector2(-3, -24), Vector2(6, 48), Color(1.0, 0.88, 0.34, 1.0), 0.10))
		"gallery":
			marks.append(_clear_stamp_mark(Vector2(-42, -12), Vector2(84, 4), Color(1.0, 0.78, 0.24, 1.0), 0.20))
			marks.append(_clear_stamp_mark(Vector2(-42, 12), Vector2(84, 4), stamp_color, 0.16))
			marks.append(_clear_stamp_mark(Vector2(-3, -28), Vector2(6, 56), Color(0.62, 1.0, 0.86, 1.0), 0.11))
		"command":
			marks.append(_clear_stamp_mark(Vector2(-44, -18), Vector2(88, 4), Color(1.0, 0.70, 0.30, 1.0), 0.22, -0.18))
			marks.append(_clear_stamp_mark(Vector2(-44, 18), Vector2(88, 4), stamp_color, 0.17, 0.18))
			marks.append(_clear_stamp_mark(Vector2(-4, -28), Vector2(8, 56), Color(0.62, 1.0, 0.86, 1.0), 0.12))
			marks.append(_clear_stamp_mark(Vector2(-18, -4), Vector2(36, 8), Color(1.0, 0.52, 0.84, 1.0), 0.10))
		"bastion":
			marks.append(_clear_stamp_mark(Vector2(-32, -20), Vector2(64, 5), Color(1.0, 0.72, 0.24, 1.0), 0.24))
			marks.append(_clear_stamp_mark(Vector2(-32, 16), Vector2(64, 5), stamp_color, 0.20))
			marks.append(_clear_stamp_mark(Vector2(-4, -28), Vector2(8, 56), Color(0.62, 1.0, 0.86, 1.0), 0.12))
		"armory":
			marks.append(_clear_stamp_mark(Vector2(-28, -18), Vector2(56, 4), Color(1.0, 0.84, 0.30, 1.0), 0.22))
			marks.append(_clear_stamp_mark(Vector2(-3, -26), Vector2(6, 52), Color(0.70, 1.0, 0.88, 1.0), 0.14))
		"treasure":
			marks.append(_clear_stamp_mark(Vector2(-16, 16), Vector2(32, 4), stamp_color, 0.18))
		"fountain":
			marks.append(_clear_stamp_mark(Vector2(-20, 16), Vector2(40, 5), stamp_color, 0.18))
		"scout":
			marks.append(_clear_stamp_mark(Vector2(-24, 16), Vector2(48, 4), stamp_color, 0.20))
			marks.append(_clear_stamp_mark(Vector2(-3, 18), Vector2(6, 28), Color(0.56, 1.0, 0.84, 1.0), 0.14))
		"forge":
			marks.append(_clear_stamp_mark(Vector2(-22, 16), Vector2(44, 4), stamp_color, 0.20))
			marks.append(_clear_stamp_mark(Vector2(-10, 22), Vector2(20, 3), Color(1.0, 0.82, 0.30, 1.0), 0.16))
		"shrine":
			marks.append(_clear_stamp_mark(Vector2(-26, -18), Vector2(52, 4), Color(0.92, 0.78, 1.0, 1.0), 0.20))
			marks.append(_clear_stamp_mark(Vector2(-3, -24), Vector2(6, 48), Color(0.62, 1.0, 0.86, 1.0), 0.14))
			marks.append(_clear_stamp_mark(Vector2(-16, 18), Vector2(32, 4), stamp_color, 0.18))
	return {
		"stamp_color": stamp_color,
		"border_color": stamp_color,
		"border_alpha": 0.18,
		"marks": marks,
	}


static func _clear_stamp_mark(position_value: Vector2, size_value: Vector2, color_value: Color, alpha_value: float, rotation_value: float = 0.0) -> Dictionary:
	return {
		"position": position_value,
		"size": size_value,
		"color": color_value,
		"alpha": alpha_value,
		"rotation": rotation_value,
	}


static func room_clear_cadence_visual_profile(cadence_profile: Dictionary, base_color: Color) -> Dictionary:
	if cadence_profile.is_empty() or not bool(cadence_profile.get("active", false)):
		return {}
	var kind := str(cadence_profile.get("kind", "advance"))
	var intensity := clampf(float(cadence_profile.get("intensity", 1.0)), 0.65, 1.45)
	var color := base_color.lerp(_room_clear_cadence_color(kind), 0.48)
	var accent := _room_clear_cadence_accent(kind)
	var alpha := clampf(0.11 + intensity * 0.045, 0.12, 0.19)
	var marks: Array[Dictionary] = []
	match kind:
		"press":
			marks.append(_clear_cadence_mark(Vector2(-38, -26), Vector2(76, 5), color, alpha, -0.20))
			marks.append(_clear_cadence_mark(Vector2(-30, -16), Vector2(60, 4), accent, alpha * 0.72, -0.20))
		"recover":
			marks.append(_clear_cadence_mark(Vector2(-28, -24), Vector2(56, 4), color, alpha * 0.86, 0.0))
			marks.append(_clear_cadence_mark(Vector2(-20, -15), Vector2(40, 4), accent, alpha * 0.60, 0.0))
		"prepare":
			marks.append(_clear_cadence_mark(Vector2(-34, -24), Vector2(68, 4), color, alpha, 0.26))
			marks.append(_clear_cadence_mark(Vector2(-34, -12), Vector2(68, 4), accent, alpha * 0.68, -0.26))
		"read":
			marks.append(_clear_cadence_mark(Vector2(-42, -22), Vector2(84, 4), color, alpha, 0.0))
			marks.append(_clear_cadence_mark(Vector2(-3, -42), Vector2(6, 44), accent, alpha * 0.56, 0.0))
		"breakthrough":
			marks.append(_clear_cadence_mark(Vector2(-42, -25), Vector2(84, 5), color, alpha, 0.0))
			marks.append(_clear_cadence_mark(Vector2(-42, -10), Vector2(84, 4), accent, alpha * 0.64, 0.0))
			marks.append(_clear_cadence_mark(Vector2(-4, -38), Vector2(8, 44), color, alpha * 0.50, 0.0))
		"rite":
			marks.append(_clear_cadence_mark(Vector2(-32, -24), Vector2(64, 4), color, alpha, 0.38))
			marks.append(_clear_cadence_mark(Vector2(-32, -24), Vector2(64, 4), accent, alpha * 0.70, -0.38))
		"boss_ready":
			marks.append(_clear_cadence_mark(Vector2(-50, -28), Vector2(100, 6), color, alpha + 0.025, -0.16))
			marks.append(_clear_cadence_mark(Vector2(-50, -10), Vector2(100, 5), accent, alpha * 0.74, 0.16))
			marks.append(_clear_cadence_mark(Vector2(-5, -46), Vector2(10, 52), color, alpha * 0.55, 0.0))
		_:
			marks.append(_clear_cadence_mark(Vector2(-28, -22), Vector2(56, 4), color, alpha * 0.82, 0.0))
			marks.append(_clear_cadence_mark(Vector2(-18, -14), Vector2(36, 3), accent, alpha * 0.58, 0.0))
	var label := str(cadence_profile.get("label", "Advance"))
	return {
		"active": true,
		"marks": marks,
		"label": label,
		"label_color": Color(accent.r, accent.g, accent.b, 0.96),
		"label_back_color": Color(0.018, 0.020, 0.018, 0.62),
		"label_rail_color": Color(color.r, color.g, color.b, 0.46),
		"label_offset": Vector2(-28, -54),
		"label_size": Vector2(56 if label.length() > 6 else 44, 12),
		"label_font_size": 6,
		"burst_color": Color(color.r, color.g, color.b, alpha * 0.90),
	}


static func _room_clear_cadence_color(kind: String) -> Color:
	match kind:
		"press":
			return Color(1.0, 0.72, 0.24, 1.0)
		"recover":
			return Color(0.62, 1.0, 0.86, 1.0)
		"prepare":
			return Color(1.0, 0.86, 0.34, 1.0)
		"read":
			return Color(0.58, 0.96, 1.0, 1.0)
		"breakthrough":
			return Color(1.0, 0.78, 0.28, 1.0)
		"rite":
			return Color(0.92, 0.78, 1.0, 1.0)
		"boss_ready":
			return Color(1.0, 0.56, 0.20, 1.0)
	return Color(0.72, 1.0, 0.88, 1.0)


static func _room_clear_cadence_accent(kind: String) -> Color:
	match kind:
		"press", "prepare", "breakthrough", "boss_ready":
			return Color(1.0, 0.92, 0.44, 1.0)
		"read":
			return Color(0.62, 1.0, 0.90, 1.0)
		"rite":
			return Color(0.62, 1.0, 0.86, 1.0)
	return Color(0.90, 1.0, 0.54, 1.0)


static func _clear_cadence_mark(position_value: Vector2, size_value: Vector2, color_value: Color, alpha_value: float, rotation_value: float = 0.0) -> Dictionary:
	return {
		"position": position_value,
		"size": size_value,
		"color": color_value,
		"alpha": alpha_value,
		"rotation": rotation_value,
	}


static func room_entry_tempo_mark_profile(role: String, pressure_ratio: float, threat_profile: Dictionary = {}) -> Dictionary:
	var intensity := clampf(pressure_ratio, 0.0, 1.35)
	var storm_pressure := int(threat_profile.get("storm", 0))
	var shock_pressure := int(threat_profile.get("shock", 0))
	var lane_duel_pressure := int(threat_profile.get("lane_duel", 0))
	var rail_duel_pressure := int(threat_profile.get("rail_duel", 0))
	var gate_lance_pressure := int(threat_profile.get("gate_lance", 0))
	var pressure_pair := int(threat_profile.get("pressure_pair", 0))
	var aerial_pressure := int(threat_profile.get("aerial", 0))
	var gale_pressure := int(threat_profile.get("gale", 0))
	var mirage_pressure := int(threat_profile.get("mirage", 0))
	var frost_pressure := int(threat_profile.get("frost", 0))
	var frostbound_pressure := int(threat_profile.get("frostbound", 0))
	var miasma_pressure := int(threat_profile.get("miasma", 0))
	var plague_pressure := int(threat_profile.get("plague", 0))
	var blightbound_pressure := int(threat_profile.get("blightbound", 0))
	var boss_pressure := int(threat_profile.get("boss", 0))
	var profile := {
		"spoke_count": 2,
		"ring_alpha": 0.18 + minf(intensity, 1.0) * 0.08,
		"spoke_alpha": 0.14 + minf(intensity, 1.0) * 0.08,
		"spoke_length": 18.0 + minf(intensity, 1.0) * 8.0,
		"spoke_width": 4.0,
		"radius": 20.0,
		"motif": "route",
		"motif_alpha": 0.12 + minf(intensity, 1.0) * 0.06,
	}
	match role:
		"ambush":
			profile["spoke_count"] = 4
			profile["spoke_length"] = 26.0 + intensity * 8.0
			profile["spoke_width"] = 5.0
			profile["motif"] = "cross"
			if mirage_pressure > 0:
				profile["spoke_count"] = 5
				profile["spoke_width"] = 3.0
				profile["spoke_length"] = 32.0 + intensity * 8.0
				profile["motif"] = "duel_lane"
				profile["motif_alpha"] = 0.18 + minf(intensity, 1.0) * 0.07
			elif gale_pressure > 0 or aerial_pressure >= 2:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.6
				profile["spoke_length"] = 30.0 + intensity * 8.0
				profile["motif"] = "wind_lane"
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.07
			elif lane_duel_pressure > 0 or pressure_pair > 0:
				profile["spoke_count"] = 5
				profile["spoke_width"] = 3.2
				profile["motif"] = "duel_lane"
				profile["motif_alpha"] = 0.15 + minf(intensity, 1.0) * 0.06
		"hazard":
			profile["spoke_count"] = 3
			profile["ring_alpha"] = 0.24 + minf(intensity, 1.0) * 0.10
			profile["radius"] = 24.0
			profile["motif"] = "hazard"
			if plague_pressure > 0 or miasma_pressure >= 2 or blightbound_pressure > 0:
				profile["spoke_count"] = 6 if blightbound_pressure > 0 else 5
				profile["spoke_width"] = 2.8 if blightbound_pressure > 0 else 3.2
				profile["motif"] = "plague"
				profile["motif_alpha"] = 0.19 + minf(intensity, 1.0) * 0.07 if blightbound_pressure > 0 else 0.16 + minf(intensity, 1.0) * 0.06
			elif frost_pressure > 0 or frostbound_pressure > 0:
				profile["spoke_count"] = 5 if frostbound_pressure > 0 else 4
				profile["spoke_width"] = 2.8 if frostbound_pressure > 0 else 3.0
				profile["spoke_length"] = 29.0 + intensity * 8.0 if frostbound_pressure > 0 else profile["spoke_length"]
				profile["motif"] = "frost"
				profile["motif_alpha"] = 0.18 + minf(intensity, 1.0) * 0.07 if frostbound_pressure > 0 else 0.15 + minf(intensity, 1.0) * 0.06
			elif storm_pressure > 0 or shock_pressure >= 2:
				profile["spoke_count"] = 5
				profile["spoke_width"] = 3.0
				profile["motif"] = "storm"
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
		"overlook":
			profile["spoke_count"] = 5
			profile["ring_alpha"] = 0.22 + minf(intensity, 1.0) * 0.10
			profile["spoke_alpha"] = 0.20 + minf(intensity, 1.0) * 0.08
			profile["spoke_length"] = 30.0 + intensity * 8.0
			profile["spoke_width"] = 2.5
			profile["radius"] = 24.0
			profile["motif"] = "sight"
			if gate_lance_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.4
				profile["spoke_length"] = 34.0 + intensity * 8.0
				profile["motif"] = "rail_lane"
				profile["motif_alpha"] = 0.18 + minf(intensity, 1.0) * 0.06
			elif rail_duel_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.2
				profile["motif"] = "rail_lane"
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
			elif lane_duel_pressure > 0:
				profile["spoke_count"] = 6
				profile["motif"] = "duel_lane"
				profile["motif_alpha"] = 0.15 + minf(intensity, 1.0) * 0.06
			if storm_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.8
				profile["motif"] = "storm"
				profile["motif_alpha"] = 0.17 + minf(intensity, 1.0) * 0.05
		"gallery":
			profile["spoke_count"] = 4
			profile["ring_alpha"] = 0.23 + minf(intensity, 1.0) * 0.08
			profile["spoke_alpha"] = 0.18 + minf(intensity, 1.0) * 0.07
			profile["spoke_length"] = 32.0 + intensity * 7.0
			profile["spoke_width"] = 3.0
			profile["radius"] = 23.0
			profile["motif"] = "lane"
			if gale_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.4
				profile["motif"] = "wind_lane"
				profile["motif_alpha"] = 0.17 + minf(intensity, 1.0) * 0.06
			elif rail_duel_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.2
				profile["motif"] = "rail_lane"
				profile["motif_alpha"] = 0.17 + minf(intensity, 1.0) * 0.06
			elif lane_duel_pressure > 0 or pressure_pair > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.8
				profile["motif"] = "duel_lane"
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
		"command":
			profile["spoke_count"] = 6
			profile["ring_alpha"] = 0.25 + minf(intensity, 1.0) * 0.10
			profile["spoke_alpha"] = 0.20 + minf(intensity, 1.0) * 0.08
			profile["spoke_length"] = 28.0 + intensity * 9.0
			profile["spoke_width"] = 3.5
			profile["radius"] = 24.0
			profile["motif"] = "command"
		"bastion":
			profile["spoke_count"] = 4
			profile["ring_alpha"] = 0.26 + minf(intensity, 1.0) * 0.08
			profile["spoke_alpha"] = 0.18 + minf(intensity, 1.0) * 0.05
			profile["spoke_width"] = 5.0
			profile["radius"] = 23.0
			profile["motif"] = "guard"
		"armory", "forge", "dojo":
			profile["spoke_count"] = 5
			profile["spoke_width"] = 3.0
			profile["radius"] = 18.0
			profile["motif"] = "drill"
			if role == "dojo":
				profile["spoke_count"] = 6
				profile["spoke_length"] = 24.0 + intensity * 6.0
				if gale_pressure > 0 or aerial_pressure >= 2:
					profile["motif"] = "wind_lane"
					profile["spoke_width"] = 2.4
					profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
				elif rail_duel_pressure > 0:
					profile["motif"] = "rail_lane"
					profile["spoke_width"] = 2.2
					profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
				elif lane_duel_pressure > 0 or pressure_pair > 0:
					profile["motif"] = "duel_lane"
					profile["spoke_width"] = 2.8
					profile["motif_alpha"] = 0.15 + minf(intensity, 1.0) * 0.06
		"scout":
			profile["spoke_count"] = 6
			profile["spoke_width"] = 2.5
			profile["spoke_alpha"] = 0.18
			profile["motif"] = "sight"
			if boss_pressure > 0:
				profile["spoke_width"] = 2.7
				profile["spoke_length"] = 28.0 + intensity * 7.0
				profile["motif"] = "boss_lane"
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.06
			elif gale_pressure > 0 or aerial_pressure >= 2:
				profile["motif"] = "wind_lane"
				profile["spoke_width"] = 2.2
				profile["motif_alpha"] = 0.16 + minf(intensity, 1.0) * 0.05
		"waystone", "fountain":
			profile["spoke_count"] = 4
			profile["ring_alpha"] = 0.26
			profile["radius"] = 22.0
			profile["motif"] = "route"
			if role == "waystone" and boss_pressure > 0:
				profile["spoke_count"] = 6
				profile["spoke_width"] = 2.8
				profile["spoke_length"] = 28.0 + intensity * 6.0
				profile["motif"] = "boss_lane"
				profile["motif_alpha"] = 0.15 + minf(intensity, 1.0) * 0.06
			elif role == "waystone" and (gale_pressure > 0 or aerial_pressure >= 2):
				profile["spoke_count"] = 5
				profile["spoke_width"] = 2.8
				profile["motif"] = "wind_lane"
				profile["motif_alpha"] = 0.14 + minf(intensity, 1.0) * 0.05
		"shrine":
			profile["spoke_count"] = 6
			profile["ring_alpha"] = 0.24 + minf(intensity, 1.0) * 0.08
			profile["spoke_alpha"] = 0.18 + minf(intensity, 1.0) * 0.06
			profile["spoke_width"] = 3.0
			profile["radius"] = 21.0
			profile["motif"] = "rite"
		"treasure":
			profile["spoke_count"] = 4
			profile["spoke_length"] = 20.0
			profile["motif"] = "cache"
		"exit":
			profile["spoke_count"] = 6 if boss_pressure > 0 else 4
			profile["ring_alpha"] = 0.28 + minf(intensity, 1.0) * 0.10
			profile["spoke_alpha"] = 0.20 + minf(intensity, 1.0) * 0.08
			profile["spoke_length"] = 34.0 + intensity * 8.0
			profile["spoke_width"] = 3.5
			profile["radius"] = 25.0
			profile["motif"] = "boss_lane" if boss_pressure > 0 else "route"
			profile["motif_alpha"] = 0.18 + minf(intensity, 1.0) * 0.06
	return profile


static func hazard_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"frostbinder":
			return {
				"cadence": 19,
				"primary_color": Color(0.58, 0.96, 1.0, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.88, 0.46, 1.0),
				"accent_alpha": 0.08,
				"glint_color": Color(0.72, 1.0, 0.94, 1.0),
				"glint_alpha": 0.07,
			}
		"plague_bloom":
			return {
				"cadence": 17,
				"primary_color": Color(0.82, 1.0, 0.34, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.90, 0.40, 1.0),
				"accent_alpha": 0.075,
				"glint_color": Color(0.60, 1.0, 0.36, 1.0),
				"glint_alpha": 0.085,
			}
		"thorn_sentinel":
			return {
				"cadence": 15,
				"primary_color": Color(1.0, 0.50, 0.18, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.86, 0.36, 1.0),
				"accent_alpha": 0.075,
				"glint_color": Color(1.0, 0.58, 0.24, 1.0),
				"glint_alpha": 0.08,
			}
		"shield_captain":
			return {
				"cadence": 16,
				"primary_color": Color(0.72, 1.0, 0.90, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.84, 0.30, 1.0),
				"accent_alpha": 0.09,
				"glint_color": Color(1.0, 0.96, 0.54, 1.0),
				"glint_alpha": 0.08,
			}
		"ember_archon":
			return {
				"cadence": 14,
				"primary_color": Color(1.0, 0.42, 0.10, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.82, 0.28, 1.0),
				"accent_alpha": 0.095,
				"glint_color": Color(1.0, 0.96, 0.50, 1.0),
				"glint_alpha": 0.085,
			}
		"cinder_bastion":
			return {
				"cadence": 13,
				"primary_color": Color(1.0, 0.34, 0.10, 1.0),
				"primary_alpha": 0.150,
				"accent_color": Color(1.0, 0.86, 0.30, 1.0),
				"accent_alpha": 0.100,
				"glint_color": Color(0.92, 0.72, 1.0, 1.0),
				"glint_alpha": 0.085,
			}
		"ash_bulwark":
			return {
				"cadence": 14,
				"primary_color": Color(1.0, 0.42, 0.14, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.86, 0.32, 1.0),
				"accent_alpha": 0.090,
				"glint_color": Color(0.92, 0.78, 0.62, 1.0),
				"glint_alpha": 0.080,
			}
		"storm_channeler":
			return {
				"cadence": 13,
				"primary_color": Color(0.50, 1.0, 1.0, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.92, 0.42, 1.0),
				"accent_alpha": 0.090,
				"glint_color": Color(0.76, 1.0, 1.0, 1.0),
				"glint_alpha": 0.090,
			}
		"crystal_warden":
			return {
				"cadence": 16,
				"primary_color": Color(0.78, 1.0, 1.0, 1.0),
				"primary_alpha": 0.135,
				"accent_color": Color(1.0, 0.92, 0.50, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.08,
			}
		"prism_jailer":
			return {
				"cadence": 15,
				"primary_color": Color(0.72, 1.0, 0.96, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(0.92, 0.78, 1.0, 1.0),
				"accent_alpha": 0.09,
				"glint_color": Color(1.0, 0.92, 0.48, 1.0),
				"glint_alpha": 0.085,
			}
		"rift_harvester":
			return {
				"cadence": 13,
				"primary_color": Color(1.0, 0.42, 0.12, 1.0),
				"primary_alpha": 0.150,
				"accent_color": Color(1.0, 0.82, 0.28, 1.0),
				"accent_alpha": 0.100,
				"glint_color": Color(0.92, 0.72, 1.0, 1.0),
				"glint_alpha": 0.080,
			}
	return {}


static func close_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"scarab", "charger":
			return {
				"cadence": 15,
				"primary_color": Color(1.0, 0.46, 0.18, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.82, 0.30, 1.0),
				"accent_alpha": 0.085,
				"edge_color": Color(0.64, 1.0, 0.86, 1.0),
				"edge_alpha": 0.065,
			}
		"blade_dancer":
			return {
				"cadence": 19,
				"primary_color": Color(0.62, 1.0, 0.92, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.86, 0.30, 1.0),
				"accent_alpha": 0.09,
				"edge_color": Color(1.0, 0.92, 0.48, 1.0),
				"edge_alpha": 0.07,
			}
		"echo_duelist":
			return {
				"cadence": 20,
				"primary_color": Color(0.50, 1.0, 0.84, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(0.82, 0.70, 1.0, 1.0),
				"accent_alpha": 0.085,
				"edge_color": Color(1.0, 0.86, 0.34, 1.0),
				"edge_alpha": 0.070,
			}
		"combo_wraith":
			return {
				"cadence": 18,
				"primary_color": Color(1.0, 0.78, 0.24, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(0.62, 1.0, 0.86, 1.0),
				"accent_alpha": 0.085,
				"edge_color": Color(1.0, 0.92, 0.46, 1.0),
				"edge_alpha": 0.075,
			}
		"shadow_fencer":
			return {
				"cadence": 18,
				"primary_color": Color(0.74, 0.54, 1.0, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.86, 0.36, 1.0),
				"accent_alpha": 0.09,
				"edge_color": Color(0.54, 1.0, 0.86, 1.0),
				"edge_alpha": 0.07,
			}
		"gale_harrier":
			return {
				"cadence": 16,
				"primary_color": Color(0.58, 1.0, 0.96, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"accent_alpha": 0.085,
				"edge_color": Color(0.82, 0.70, 1.0, 1.0),
				"edge_alpha": 0.075,
			}
		"vault_skulker":
			return {
				"cadence": 16,
				"primary_color": Color(0.58, 1.0, 0.92, 1.0),
				"primary_alpha": 0.135,
				"accent_color": Color(0.82, 0.70, 1.0, 1.0),
				"accent_alpha": 0.09,
				"edge_color": Color(1.0, 0.88, 0.38, 1.0),
				"edge_alpha": 0.075,
			}
		"mist_dancer":
			return {
				"cadence": 15,
				"primary_color": Color(0.78, 0.72, 1.0, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(0.62, 1.0, 0.90, 1.0),
				"accent_alpha": 0.09,
				"edge_color": Color(1.0, 0.88, 0.38, 1.0),
				"edge_alpha": 0.075,
			}
		"rail_duelist":
			return {
				"cadence": 17,
				"primary_color": Color(0.58, 0.96, 1.0, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.84, 0.30, 1.0),
				"accent_alpha": 0.085,
				"edge_color": Color(0.62, 1.0, 0.88, 1.0),
				"edge_alpha": 0.07,
			}
	return {}


static func sightline_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"deadeye":
			return {
				"cadence": 15,
				"primary_color": Color(0.54, 0.94, 1.0, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.88, 0.34, 1.0),
				"accent_alpha": 0.095,
				"glint_color": Color(0.72, 1.0, 1.0, 1.0),
				"glint_alpha": 0.085,
			}
		"line_watcher":
			return {
				"cadence": 17,
				"primary_color": Color(1.0, 0.84, 0.30, 1.0),
				"primary_alpha": 0.135,
				"accent_color": Color(0.62, 1.0, 0.88, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.70, 0.96, 1.0, 1.0),
				"glint_alpha": 0.075,
			}
		"gate_lancer":
			return {
				"cadence": 16,
				"primary_color": Color(1.0, 0.84, 0.30, 1.0),
				"primary_alpha": 0.15,
				"accent_color": Color(0.62, 1.0, 0.88, 1.0),
				"accent_alpha": 0.10,
				"glint_color": Color(1.0, 0.58, 0.18, 1.0),
				"glint_alpha": 0.085,
			}
		"prism_lancer":
			return {
				"cadence": 14,
				"primary_color": Color(0.72, 1.0, 0.96, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.88, 0.36, 1.0),
				"accent_alpha": 0.09,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.085,
			}
	return {}


static func command_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"standard_bearer":
			return {
				"cadence": 18,
				"primary_color": Color(1.0, 0.54, 0.92, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.86, 0.34, 1.0),
				"accent_alpha": 0.095,
				"glint_color": Color(0.62, 1.0, 0.86, 1.0),
				"glint_alpha": 0.08,
			}
		"war_drummer":
			return {
				"cadence": 16,
				"primary_color": Color(1.0, 0.58, 0.18, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.88, 0.36, 1.0),
				"accent_alpha": 0.10,
				"glint_color": Color(0.68, 1.0, 0.86, 1.0),
				"glint_alpha": 0.085,
			}
		"herald":
			return {
				"cadence": 17,
				"primary_color": Color(1.0, 0.54, 0.92, 1.0),
				"primary_alpha": 0.125,
				"accent_color": Color(1.0, 0.78, 0.34, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.64, 1.0, 0.86, 1.0),
				"glint_alpha": 0.075,
			}
	return {}


static func support_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"glass_mender":
			return {
				"cadence": 15,
				"primary_color": Color(0.72, 1.0, 0.96, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"accent_alpha": 0.095,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.085,
			}
		"mender":
			return {
				"cadence": 16,
				"primary_color": Color(0.58, 1.0, 0.66, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.88, 0.38, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.72, 1.0, 0.76, 1.0),
				"glint_alpha": 0.075,
			}
		"support":
			return {
				"cadence": 18,
				"primary_color": Color(0.62, 1.0, 0.72, 1.0),
				"primary_alpha": 0.12,
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"accent_alpha": 0.080,
				"glint_color": Color(0.70, 1.0, 0.88, 1.0),
				"glint_alpha": 0.070,
			}
	return {}


static func summon_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"bonecaller", "summoner":
			return {
				"cadence": 18,
				"primary_color": Color(0.74, 0.94, 1.0, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.86, 0.34, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.075,
			}
		"summoned":
			return {
				"cadence": 16,
				"primary_color": Color(0.70, 0.92, 1.0, 1.0),
				"primary_alpha": 0.11,
				"accent_color": Color(0.62, 1.0, 0.86, 1.0),
				"accent_alpha": 0.075,
				"glint_color": Color(1.0, 0.88, 0.38, 1.0),
				"glint_alpha": 0.065,
			}
	return {}


static func rune_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"runesmith":
			return {
				"cadence": 17,
				"primary_color": Color(1.0, 0.30, 0.18, 1.0),
				"primary_alpha": 0.145,
				"accent_color": Color(1.0, 0.84, 0.30, 1.0),
				"accent_alpha": 0.090,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.080,
			}
		"seal":
			return {
				"cadence": 15,
				"primary_color": Color(1.0, 0.24, 0.14, 1.0),
				"primary_alpha": 0.135,
				"accent_color": Color(1.0, 0.92, 0.48, 1.0),
				"accent_alpha": 0.080,
				"glint_color": Color(0.62, 1.0, 0.86, 1.0),
				"glint_alpha": 0.070,
			}
	return {}


static func ritual_enemy_floor_mark_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"siphoner":
			return {
				"cadence": 18,
				"primary_color": Color(0.88, 1.0, 0.46, 1.0),
				"primary_alpha": 0.13,
				"accent_color": Color(1.0, 0.88, 0.36, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.62, 1.0, 0.86, 1.0),
				"glint_alpha": 0.075,
			}
		"hexbinder":
			return {
				"cadence": 17,
				"primary_color": Color(1.0, 0.54, 0.92, 1.0),
				"primary_alpha": 0.135,
				"accent_color": Color(1.0, 0.86, 0.34, 1.0),
				"accent_alpha": 0.085,
				"glint_color": Color(0.92, 0.78, 1.0, 1.0),
				"glint_alpha": 0.080,
			}
		"oracle":
			return {
				"cadence": 16,
				"primary_color": Color(0.92, 0.78, 1.0, 1.0),
				"primary_alpha": 0.14,
				"accent_color": Color(0.62, 1.0, 0.86, 1.0),
				"accent_alpha": 0.090,
				"glint_color": Color(1.0, 0.88, 0.42, 1.0),
				"glint_alpha": 0.075,
			}
		"oath_archon":
			return {
				"cadence": 14,
				"primary_color": Color(1.0, 0.86, 0.46, 1.0),
				"primary_alpha": 0.15,
				"accent_color": Color(0.92, 0.78, 1.0, 1.0),
				"accent_alpha": 0.095,
				"glint_color": Color(0.62, 1.0, 0.86, 1.0),
				"glint_alpha": 0.085,
			}
	return {}


static func ritual_enemy_silhouette_profile(enemy_type: String) -> Dictionary:
	match enemy_type:
		"siphoner":
			return {
				"primary_color": Color(0.88, 1.0, 0.46, 0.34),
				"accent_color": Color(1.0, 0.88, 0.36, 0.26),
				"glint_color": Color(0.62, 1.0, 0.86, 0.24),
				"base_position": Vector2(-3, 7),
				"base_size": Vector2(6, 12),
				"base_rotation": 0.0,
				"accent_position": Vector2(-13, 12),
				"accent_size": Vector2(26, 3),
				"glint_position": Vector2(6, -18),
				"glint_size": Vector2(5, 15),
				"accent_rotation": 0.0,
				"glint_rotation": 0.24,
			}
		"hexbinder":
			return {
				"primary_color": Color(1.0, 0.54, 0.92, 0.34),
				"accent_color": Color(1.0, 0.88, 0.36, 0.22),
				"glint_color": Color(0.92, 0.78, 1.0, 0.24),
				"base_position": Vector2(-15, 9),
				"base_size": Vector2(30, 4),
				"base_rotation": -0.28,
				"accent_position": Vector2(-15, 9),
				"accent_size": Vector2(30, 4),
				"glint_position": Vector2(-2, -17),
				"glint_size": Vector2(4, 31),
				"accent_rotation": 0.28,
				"glint_rotation": 0.14,
			}
		"oracle":
			return {
				"primary_color": Color(0.92, 0.78, 1.0, 0.36),
				"accent_color": Color(0.62, 1.0, 0.86, 0.28),
				"glint_color": Color(1.0, 0.88, 0.42, 0.26),
				"base_position": Vector2(-16, 11),
				"base_size": Vector2(32, 4),
				"base_rotation": 0.0,
				"accent_position": Vector2(-3, -18),
				"accent_size": Vector2(6, 32),
				"glint_position": Vector2(-12, -22),
				"glint_size": Vector2(24, 4),
				"accent_rotation": 0.0,
				"glint_rotation": 0.0,
			}
		"oath_archon":
			return {
				"primary_color": Color(1.0, 0.86, 0.46, 0.40),
				"accent_color": Color(0.92, 0.78, 1.0, 0.32),
				"glint_color": Color(0.62, 1.0, 0.86, 0.28),
				"base_position": Vector2(-17, 10),
				"base_size": Vector2(34, 5),
				"base_rotation": 0.0,
				"accent_position": Vector2(-3, -20),
				"accent_size": Vector2(6, 36),
				"glint_position": Vector2(-13, -24),
				"glint_size": Vector2(26, 4),
				"accent_rotation": 0.0,
				"glint_rotation": 0.0,
			}
	return {}


static func level_atmosphere_profile(level_index: int, theme_color: Color, mood: String = "") -> Dictionary:
	var profile := {
		"wash_color": theme_color.darkened(0.28),
		"wash_alpha": 0.09,
		"wash_alpha_step": 0.018,
		"corner_color": theme_color.lightened(0.34),
		"corner_alpha": 0.20,
		"corner_stride": 3,
		"motif": "scars",
		"motif_color": theme_color.lightened(0.46),
		"motif_accent": Color(0.62, 1.0, 0.86, 1.0),
		"motif_alpha": 0.08,
		"motif_room_stride": 2,
		"motif_angle": 0.0,
		"route_tint": theme_color.lightened(0.42),
		"route_tint_weight": 0.18,
		"route_alpha_scale": 1.0,
		"route_accent_scale": 1.0,
		"route_width_bonus": 0.0,
		"route_glint_color": Color(1.0, 0.88, 0.34, 1.0),
		"route_glint_alpha": 0.055,
		"route_glint_stride": 5,
	}
	match level_index:
		0:
			profile["motif"] = "moss"
			profile["wash_alpha"] = 0.082
			profile["corner_alpha"] = 0.18
			profile["motif_color"] = Color(0.58, 0.92, 0.54, 1.0)
			profile["motif_accent"] = Color(0.96, 0.86, 0.38, 1.0)
			profile["route_glint_color"] = Color(0.92, 1.0, 0.54, 1.0)
			profile["route_tint_weight"] = 0.12
		1:
			profile["motif"] = "ripple"
			profile["wash_alpha"] = 0.10
			profile["motif_color"] = Color(0.54, 0.94, 1.0, 1.0)
			profile["motif_accent"] = Color(1.0, 0.88, 0.40, 1.0)
			profile["motif_angle"] = 0.18
			profile["route_tint"] = Color(0.56, 0.96, 1.0, 1.0)
			profile["route_tint_weight"] = 0.22
			profile["route_glint_color"] = Color(0.70, 1.0, 0.90, 1.0)
		2:
			profile["motif"] = "splinter"
			profile["wash_alpha"] = 0.092
			profile["motif_color"] = Color(1.0, 0.76, 0.34, 1.0)
			profile["motif_accent"] = Color(0.66, 0.96, 1.0, 1.0)
			profile["motif_angle"] = -0.32
			profile["route_tint"] = Color(1.0, 0.78, 0.42, 1.0)
			profile["route_tint_weight"] = 0.18
			profile["route_glint_alpha"] = 0.062
		3:
			profile["motif"] = "ember"
			profile["wash_alpha"] = 0.108
			profile["corner_color"] = Color(1.0, 0.56, 0.24, 1.0)
			profile["motif_color"] = Color(1.0, 0.40, 0.16, 1.0)
			profile["motif_accent"] = Color(1.0, 0.86, 0.34, 1.0)
			profile["motif_angle"] = 0.36
			profile["route_tint"] = Color(1.0, 0.52, 0.26, 1.0)
			profile["route_tint_weight"] = 0.24
			profile["route_width_bonus"] = 1.0
			profile["route_glint_color"] = Color(1.0, 0.78, 0.24, 1.0)
		4:
			profile["motif"] = "seal"
			profile["wash_alpha"] = 0.116
			profile["corner_color"] = Color(0.92, 0.78, 1.0, 1.0)
			profile["corner_alpha"] = 0.23
			profile["motif_color"] = Color(0.82, 0.70, 1.0, 1.0)
			profile["motif_accent"] = Color(1.0, 0.84, 0.30, 1.0)
			profile["motif_alpha"] = 0.10
			profile["motif_room_stride"] = 1
			profile["route_tint"] = Color(0.86, 0.70, 1.0, 1.0)
			profile["route_tint_weight"] = 0.28
			profile["route_alpha_scale"] = 1.08
			profile["route_glint_alpha"] = 0.072
	if mood.find("窄路") >= 0:
		profile["route_width_bonus"] = float(profile["route_width_bonus"]) + 1.0
	if mood.find("远程") >= 0 or mood.find("视线") >= 0:
		profile["route_glint_stride"] = 4
	return profile


static func route_segment_mark_profile(route_kind: String) -> Dictionary:
	match route_kind:
		"exit":
			return {
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"accent": Color(1.0, 0.96, 0.58, 1.0),
				"alpha": 0.14,
				"accent_alpha": 0.11,
				"minimap_alpha": 0.82,
				"width": 24.0,
			}
		"danger":
			return {
				"color": Color(1.0, 0.42, 0.24, 1.0),
				"accent": Color(1.0, 0.82, 0.30, 1.0),
				"alpha": 0.12,
				"accent_alpha": 0.10,
				"minimap_alpha": 0.72,
				"width": 23.0,
			}
		"relief":
			return {
				"color": Color(0.62, 1.0, 0.86, 1.0),
				"accent": Color(0.90, 1.0, 0.54, 1.0),
				"alpha": 0.10,
				"accent_alpha": 0.08,
				"minimap_alpha": 0.66,
				"width": 20.0,
			}
		"prepare":
			return {
				"color": Color(1.0, 0.78, 0.28, 1.0),
				"accent": Color(0.66, 1.0, 0.88, 1.0),
				"alpha": 0.105,
				"accent_alpha": 0.085,
				"minimap_alpha": 0.68,
				"width": 21.0,
			}
		"rite":
			return {
				"color": Color(0.92, 0.78, 1.0, 1.0),
				"accent": Color(0.62, 1.0, 0.86, 1.0),
				"alpha": 0.105,
				"accent_alpha": 0.085,
				"minimap_alpha": 0.68,
				"width": 21.0,
			}
		"recovery":
			return {
				"color": Color(0.70, 0.96, 1.0, 1.0),
				"accent": Color(0.62, 1.0, 0.86, 1.0),
				"alpha": 0.09,
				"accent_alpha": 0.07,
				"minimap_alpha": 0.60,
				"width": 19.0,
			}
		"opening":
			return {
				"color": Color(0.72, 1.0, 0.88, 1.0),
				"accent": Color(1.0, 0.90, 0.42, 1.0),
				"alpha": 0.095,
				"accent_alpha": 0.075,
				"minimap_alpha": 0.62,
				"width": 20.0,
			}
		"shadow_route":
			return {
				"color": Color(0.42, 0.78, 0.86, 1.0),
				"accent": Color(0.12, 0.16, 0.18, 1.0),
				"alpha": 0.125,
				"accent_alpha": 0.12,
				"minimap_alpha": 0.76,
				"width": 23.0,
			}
		"mirage_route":
			return {
				"color": Color(0.82, 0.68, 1.0, 1.0),
				"accent": Color(0.62, 1.0, 0.90, 1.0),
				"glint": Color(1.0, 0.90, 0.46, 1.0),
				"alpha": 0.136,
				"accent_alpha": 0.116,
				"glint_alpha": 0.088,
				"glint_stride": 3,
				"minimap_alpha": 0.80,
				"width": 24.0,
			}
		"combo_route":
			return {
				"color": Color(1.0, 0.78, 0.24, 1.0),
				"accent": Color(0.58, 1.0, 0.88, 1.0),
				"glint": Color(1.0, 0.94, 0.48, 1.0),
				"alpha": 0.146,
				"accent_alpha": 0.120,
				"glint_alpha": 0.094,
				"glint_stride": 2,
				"minimap_alpha": 0.84,
				"width": 25.0,
			}
		"duel_lane_route":
			return {
				"color": Color(0.64, 1.0, 0.90, 1.0),
				"accent": Color(1.0, 0.84, 0.30, 1.0),
				"alpha": 0.128,
				"accent_alpha": 0.108,
				"minimap_alpha": 0.78,
				"width": 24.0,
			}
		"rail_duel_route":
			return {
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"accent": Color(1.0, 0.84, 0.30, 1.0),
				"alpha": 0.136,
				"accent_alpha": 0.112,
				"minimap_alpha": 0.80,
				"width": 25.0,
			}
		"gate_lance_route":
			return {
				"color": Color(1.0, 0.84, 0.30, 1.0),
				"accent": Color(0.62, 1.0, 0.88, 1.0),
				"glint": Color(1.0, 0.54, 0.18, 1.0),
				"alpha": 0.144,
				"accent_alpha": 0.116,
				"glint_alpha": 0.080,
				"glint_stride": 3,
				"minimap_alpha": 0.82,
				"width": 26.0,
			}
		"prism_lance_route":
			return {
				"color": Color(0.74, 1.0, 1.0, 1.0),
				"accent": Color(0.96, 0.68, 1.0, 1.0),
				"glint": Color(1.0, 0.96, 0.58, 1.0),
				"alpha": 0.150,
				"accent_alpha": 0.122,
				"glint_alpha": 0.092,
				"glint_stride": 2,
				"minimap_alpha": 0.86,
				"width": 26.0,
			}
		"boss_route":
			return {
				"color": Color(1.0, 0.62, 0.24, 1.0),
				"accent": Color(0.72, 1.0, 0.90, 1.0),
				"glint": Color(1.0, 0.90, 0.42, 1.0),
				"alpha": 0.152,
				"accent_alpha": 0.122,
				"glint_alpha": 0.096,
				"glint_stride": 2,
				"minimap_alpha": 0.86,
				"width": 27.0,
			}
		"wind_route":
			return {
				"color": Color(0.56, 1.0, 0.92, 1.0),
				"accent": Color(1.0, 0.92, 0.48, 1.0),
				"alpha": 0.120,
				"accent_alpha": 0.098,
				"minimap_alpha": 0.74,
				"width": 22.0,
			}
		"sight_route":
			return {
				"color": Color(0.58, 0.94, 1.0, 1.0),
				"accent": Color(1.0, 0.88, 0.34, 1.0),
				"alpha": 0.122,
				"accent_alpha": 0.102,
				"minimap_alpha": 0.76,
				"width": 23.0,
			}
		"command_route":
			return {
				"color": Color(1.0, 0.54, 0.92, 1.0),
				"accent": Color(1.0, 0.86, 0.34, 1.0),
				"alpha": 0.122,
				"accent_alpha": 0.108,
				"minimap_alpha": 0.76,
				"width": 23.0,
			}
		"support_route":
			return {
				"color": Color(0.58, 1.0, 0.66, 1.0),
				"accent": Color(1.0, 0.88, 0.38, 1.0),
				"alpha": 0.116,
				"accent_alpha": 0.096,
				"minimap_alpha": 0.72,
				"width": 22.0,
			}
		"glass_support_route":
			return {
				"color": Color(0.72, 1.0, 0.96, 1.0),
				"accent": Color(0.92, 0.78, 1.0, 1.0),
				"glint": Color(1.0, 0.92, 0.48, 1.0),
				"alpha": 0.134,
				"accent_alpha": 0.112,
				"glint_alpha": 0.086,
				"glint_stride": 3,
				"minimap_alpha": 0.80,
				"width": 24.0,
			}
		"jailer_route":
			return {
				"color": Color(0.64, 1.0, 1.0, 1.0),
				"accent": Color(0.92, 0.72, 1.0, 1.0),
				"glint": Color(1.0, 0.90, 0.38, 1.0),
				"alpha": 0.142,
				"accent_alpha": 0.120,
				"glint_alpha": 0.094,
				"glint_stride": 2,
				"minimap_alpha": 0.84,
				"width": 25.0,
			}
		"harvest_route":
			return {
				"color": Color(1.0, 0.54, 0.18, 1.0),
				"accent": Color(0.92, 0.72, 1.0, 1.0),
				"glint": Color(1.0, 0.86, 0.32, 1.0),
				"alpha": 0.140,
				"accent_alpha": 0.116,
				"glint_alpha": 0.088,
				"glint_stride": 3,
				"minimap_alpha": 0.82,
				"width": 25.0,
			}
		"plague_route":
			return {
				"color": Color(0.72, 1.0, 0.34, 1.0),
				"accent": Color(1.0, 0.92, 0.42, 1.0),
				"glint": Color(0.52, 1.0, 0.30, 1.0),
				"alpha": 0.138,
				"accent_alpha": 0.112,
				"glint_alpha": 0.090,
				"glint_stride": 2,
				"minimap_alpha": 0.82,
				"width": 24.0,
			}
		"blight_route":
			return {
				"color": Color(0.72, 1.0, 0.36, 1.0),
				"accent": Color(1.0, 0.92, 0.44, 1.0),
				"glint": Color(0.88, 1.0, 0.50, 1.0),
				"alpha": 0.148,
				"accent_alpha": 0.124,
				"glint_alpha": 0.100,
				"glint_stride": 2,
				"minimap_alpha": 0.86,
				"width": 26.0,
			}
		"frost_route":
			return {
				"color": Color(0.58, 0.96, 1.0, 1.0),
				"accent": Color(0.72, 1.0, 0.94, 1.0),
				"glint": Color(1.0, 0.92, 0.50, 1.0),
				"alpha": 0.132,
				"accent_alpha": 0.110,
				"glint_alpha": 0.086,
				"glint_stride": 3,
				"minimap_alpha": 0.80,
				"width": 24.0,
			}
		"frostbound_route":
			return {
				"color": Color(0.64, 1.0, 1.0, 1.0),
				"accent": Color(1.0, 0.92, 0.52, 1.0),
				"glint": Color(0.92, 0.76, 1.0, 1.0),
				"alpha": 0.146,
				"accent_alpha": 0.122,
				"glint_alpha": 0.098,
				"glint_stride": 2,
				"minimap_alpha": 0.84,
				"width": 26.0,
			}
		"storm_route":
			return {
				"color": Color(0.62, 1.0, 1.0, 1.0),
				"accent": Color(1.0, 0.90, 0.42, 1.0),
				"glint": Color(0.78, 1.0, 1.0, 1.0),
				"alpha": 0.136,
				"accent_alpha": 0.114,
				"glint_alpha": 0.092,
				"glint_stride": 2,
				"minimap_alpha": 0.82,
				"width": 25.0,
			}
		"summon_route":
			return {
				"color": Color(0.74, 0.94, 1.0, 1.0),
				"accent": Color(1.0, 0.86, 0.34, 1.0),
				"alpha": 0.120,
				"accent_alpha": 0.102,
				"minimap_alpha": 0.74,
				"width": 22.0,
			}
		"siphon_route":
			return {
				"color": Color(0.88, 1.0, 0.46, 1.0),
				"accent": Color(1.0, 0.88, 0.36, 1.0),
				"alpha": 0.116,
				"accent_alpha": 0.096,
				"minimap_alpha": 0.72,
				"width": 22.0,
			}
		"hex_route":
			return {
				"color": Color(1.0, 0.54, 0.92, 1.0),
				"accent": Color(0.92, 0.78, 1.0, 1.0),
				"alpha": 0.122,
				"accent_alpha": 0.104,
				"minimap_alpha": 0.76,
				"width": 23.0,
			}
		"oath_route":
			return {
				"color": Color(0.92, 0.78, 1.0, 1.0),
				"accent": Color(0.62, 1.0, 0.86, 1.0),
				"alpha": 0.120,
				"accent_alpha": 0.100,
				"minimap_alpha": 0.74,
				"width": 22.0,
			}
		"control_route":
			return {
				"color": Color(0.62, 0.90, 1.0, 1.0),
				"accent": Color(1.0, 0.92, 0.58, 1.0),
				"alpha": 0.118,
				"accent_alpha": 0.105,
				"minimap_alpha": 0.74,
				"width": 22.0,
			}
		"prism_route":
			return {
				"color": Color(0.78, 1.0, 1.0, 1.0),
				"accent": Color(1.0, 0.92, 0.50, 1.0),
				"alpha": 0.128,
				"accent_alpha": 0.108,
				"minimap_alpha": 0.78,
				"width": 23.0,
			}
		"bastion_route":
			return {
				"color": Color(0.86, 0.80, 0.62, 1.0),
				"accent": Color(1.0, 0.70, 0.30, 1.0),
				"alpha": 0.125,
				"accent_alpha": 0.11,
				"minimap_alpha": 0.78,
				"width": 24.0,
			}
		"rune_route":
			return {
				"color": Color(0.58, 1.0, 0.72, 1.0),
				"accent": Color(1.0, 0.42, 0.22, 1.0),
				"alpha": 0.122,
				"accent_alpha": 0.11,
				"minimap_alpha": 0.76,
				"width": 22.0,
			}
	return {
		"color": Color(0.70, 0.96, 1.0, 1.0),
		"accent": Color(0.56, 1.0, 0.82, 1.0),
		"alpha": 0.085,
		"accent_alpha": 0.065,
		"minimap_alpha": 0.56,
		"width": 20.0,
	}


static func route_entry_prompt_visual_profile(prompt_profile: Dictionary) -> Dictionary:
	if prompt_profile.is_empty() or not bool(prompt_profile.get("active", false)):
		return {}
	var route_kind := str(prompt_profile.get("route_kind", "main"))
	var prompt_kind := str(prompt_profile.get("kind", ""))
	var segment_profile := route_segment_mark_profile(route_kind)
	var color: Color = segment_profile.get("color", Color(0.70, 0.96, 1.0, 1.0))
	var accent: Color = segment_profile.get("accent", Color(1.0, 0.90, 0.42, 1.0))
	var intensity := clampf(float(prompt_profile.get("intensity", 0.7)), 0.5, 1.25)
	var emphasis := clampi(int(prompt_profile.get("emphasis", 1)), 1, 4)
	var base_alpha := (0.070 + intensity * 0.050) * (1.12 if bool(prompt_profile.get("threat_overlay", false)) else 1.0)
	var accent_alpha := base_alpha * 0.82
	var marks: Array[Dictionary] = []
	match prompt_kind:
		"boss_counter":
			marks.append(_route_prompt_mark(0.0, -10.0, 42.0, 5.0, color, base_alpha + 0.050, PI * 0.5))
			marks.append(_route_prompt_mark(0.0, 6.0, 36.0, 4.0, accent, accent_alpha, PI * 0.5))
			marks.append(_route_prompt_mark(-13.0, -2.0, 27.0, 3.0, accent, accent_alpha * 0.72, 0.34))
			marks.append(_route_prompt_mark(13.0, -2.0, 27.0, 3.0, color, base_alpha * 0.62, -0.34))
		"lane_break":
			marks.append(_route_prompt_mark(0.0, -9.0, 38.0, 4.0, color, base_alpha + 0.022, 0.0))
			marks.append(_route_prompt_mark(0.0, 9.0, 38.0, 4.0, accent, accent_alpha, 0.0))
			marks.append(_route_prompt_mark(-16.0, 0.0, 24.0, 3.0, color, base_alpha * 0.60, PI * 0.5))
			marks.append(_route_prompt_mark(16.0, 0.0, 24.0, 3.0, accent, accent_alpha * 0.58, PI * 0.5))
		"footwork":
			marks.append(_route_prompt_mark(-8.0, -5.0, 34.0, 4.0, color, base_alpha, -0.58))
			marks.append(_route_prompt_mark(8.0, 6.0, 34.0, 4.0, accent, accent_alpha, 0.58))
			marks.append(_route_prompt_mark(0.0, 18.0, 22.0, 3.0, color, base_alpha * 0.56, 0.0))
		"support_break":
			marks.append(_route_prompt_mark(0.0, -12.0, 36.0, 4.0, color, base_alpha, 0.0))
			marks.append(_route_prompt_mark(0.0, 0.0, 44.0, 4.0, accent, accent_alpha, 0.0))
			marks.append(_route_prompt_mark(-18.0, 10.0, 20.0, 3.0, color, base_alpha * 0.58, PI * 0.5))
			marks.append(_route_prompt_mark(18.0, 10.0, 20.0, 3.0, accent, accent_alpha * 0.56, PI * 0.5))
		"control_answer":
			marks.append(_route_prompt_mark(0.0, -11.0, 36.0, 4.0, color, base_alpha, 0.0))
			marks.append(_route_prompt_mark(0.0, 11.0, 36.0, 4.0, color, base_alpha * 0.72, 0.0))
			marks.append(_route_prompt_mark(-17.0, 0.0, 22.0, 3.0, accent, accent_alpha, PI * 0.5))
			marks.append(_route_prompt_mark(17.0, 0.0, 22.0, 3.0, accent, accent_alpha * 0.78, PI * 0.5))
		"ritual_answer":
			marks.append(_route_prompt_mark(0.0, -2.0, 36.0, 4.0, color, base_alpha, 0.54))
			marks.append(_route_prompt_mark(0.0, -2.0, 36.0, 4.0, accent, accent_alpha, -0.54))
			marks.append(_route_prompt_mark(0.0, 18.0, 28.0, 3.0, color, base_alpha * 0.58, 0.0))
		"brace_break":
			marks.append(_route_prompt_mark(0.0, -13.0, 42.0, 5.0, color, base_alpha + 0.018, 0.0))
			marks.append(_route_prompt_mark(0.0, 10.0, 42.0, 5.0, accent, accent_alpha, 0.0))
			marks.append(_route_prompt_mark(0.0, -1.0, 26.0, 4.0, color, base_alpha * 0.62, PI * 0.5))
		"danger_read":
			marks.append(_route_prompt_mark(0.0, -8.0, 38.0, 4.0, color, base_alpha, 0.0))
			marks.append(_route_prompt_mark(0.0, 8.0, 28.0, 3.0, accent, accent_alpha, 0.0))
		"exit_commit":
			marks.append(_route_prompt_mark(0.0, -10.0, 40.0, 5.0, color, base_alpha + 0.030, PI * 0.5))
			marks.append(_route_prompt_mark(0.0, 6.0, 34.0, 4.0, accent, accent_alpha, PI * 0.5))
			marks.append(_route_prompt_mark(0.0, 20.0, 26.0, 3.0, color, base_alpha * 0.58, 0.0))
		"prepare":
			marks.append(_route_prompt_mark(0.0, -4.0, 34.0, 4.0, color, base_alpha * 0.86, -0.35))
			marks.append(_route_prompt_mark(0.0, 8.0, 28.0, 3.0, accent, accent_alpha * 0.80, 0.35))
		"relief", "recovery":
			marks.append(_route_prompt_mark(0.0, -3.0, 30.0, 3.5, color, base_alpha * 0.78, 0.0))
			marks.append(_route_prompt_mark(0.0, 10.0, 22.0, 3.0, accent, accent_alpha * 0.68, 0.0))
	if emphasis >= 2:
		marks.append(_route_prompt_mark(-18.0, 18.0, 18.0 + float(emphasis) * 2.0, 2.6, accent, accent_alpha * 0.56, 0.0))
	if emphasis >= 3:
		marks.append(_route_prompt_mark(18.0, 18.0, 18.0 + float(emphasis) * 2.0, 2.6, color, base_alpha * 0.48, 0.0))
	var label_text := str(prompt_profile.get("label", ""))
	return {
		"active": not marks.is_empty(),
		"marks": marks,
		"cell_burst": Color(color.r, color.g, color.b, base_alpha * 0.72),
		"accent_burst": Color(accent.r, accent.g, accent.b, accent_alpha * 0.60),
		"label": label_text,
		"label_active": label_text != "",
		"label_color": Color(accent.r, accent.g, accent.b, 0.94),
		"label_back_color": Color(0.018, 0.020, 0.018, 0.58 + float(emphasis) * 0.035),
		"label_rail_color": Color(color.r, color.g, color.b, 0.34 + float(emphasis) * 0.05),
		"label_size": Vector2(32.0 + float(mini(label_text.length(), 5)) * 3.0, 10.0),
		"label_forward_offset": 28.0,
		"label_side_offset": 0.0,
		"label_font_size": 5 if label_text.length() > 4 else 6,
	}


static func _route_prompt_mark(side_offset: float, forward_offset: float, length: float, thickness: float, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"side_offset": side_offset,
		"forward_offset": forward_offset,
		"length": length,
		"thickness": thickness,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func route_threshold_marker_profile(route_kind: String, base_kind: String = "", threat_overlay: bool = false) -> Dictionary:
	var segment_profile := route_segment_mark_profile(route_kind)
	var color: Color = segment_profile.get("color", Color(0.70, 0.96, 1.0, 1.0))
	var accent: Color = segment_profile.get("accent", Color(0.56, 1.0, 0.82, 1.0))
	var alpha := maxf(float(segment_profile.get("alpha", 0.09)) + 0.025, 0.105)
	var accent_alpha := maxf(float(segment_profile.get("accent_alpha", 0.07)) + 0.018, 0.082)
	var profile := {
		"active": true,
		"color": color,
		"accent": accent,
		"alpha": alpha,
		"accent_alpha": accent_alpha,
		"bar_length": 25.0,
		"bar_width": 4.0,
		"tick_length": 18.0,
		"tick_width": 3.0,
		"tick_offset": 5.0,
		"second_bar": false,
		"diagonal": false,
		"glint": false,
		"minimap_scale": 0.92,
		"minimap_accent_scale": 0.62,
		"minimap_alpha": minf(float(segment_profile.get("minimap_alpha", 0.62)) + 0.12, 0.92),
	}
	match route_kind:
		"exit":
			profile["bar_length"] = 34.0
			profile["bar_width"] = 5.0
			profile["tick_length"] = 24.0
			profile["second_bar"] = true
			profile["glint"] = true
			profile["minimap_scale"] = 1.18
			profile["minimap_accent_scale"] = 0.82
		"danger":
			profile["bar_length"] = 31.0
			profile["bar_width"] = 5.0
			profile["tick_length"] = 22.0
			profile["second_bar"] = true
			profile["minimap_scale"] = 1.10
		"relief":
			profile["bar_length"] = 24.0
			profile["bar_width"] = 3.5
			profile["tick_length"] = 20.0
			profile["tick_offset"] = 4.0
			profile["minimap_scale"] = 0.96
		"prepare":
			profile["bar_length"] = 27.0
			profile["tick_length"] = 23.0
			profile["diagonal"] = true
			profile["minimap_scale"] = 1.02
		"rite":
			profile["bar_length"] = 28.0
			profile["tick_length"] = 24.0
			profile["second_bar"] = true
			profile["diagonal"] = true
			profile["minimap_scale"] = 1.08
		"recovery":
			profile["bar_length"] = 24.0
			profile["tick_length"] = 18.0
		"opening":
			profile["bar_length"] = 23.0
			profile["tick_length"] = 17.0
		"boss_route", "gate_lance_route", "prism_lance_route", "rail_duel_route", "duel_lane_route", "sight_route", "storm_route":
			profile["bar_length"] = 34.0
			profile["bar_width"] = 5.0
			profile["tick_length"] = 26.0
			profile["second_bar"] = true
			profile["glint"] = true
			profile["minimap_scale"] = 1.18
			profile["minimap_accent_scale"] = 0.86
		"jailer_route", "harvest_route", "plague_route", "blight_route", "frost_route", "frostbound_route", "glass_support_route", "prism_route", "control_route":
			profile["bar_length"] = 32.0
			profile["tick_length"] = 24.0
			profile["second_bar"] = true
			profile["diagonal"] = true
			profile["glint"] = true
			profile["minimap_scale"] = 1.16
			profile["minimap_accent_scale"] = 0.84
		"command_route", "bastion_route":
			profile["bar_length"] = 31.0
			profile["bar_width"] = 5.0
			profile["tick_length"] = 22.0
			profile["second_bar"] = true
			profile["minimap_scale"] = 1.12
		"shadow_route", "mirage_route", "combo_route", "wind_route":
			profile["bar_length"] = 30.0
			profile["tick_length"] = 24.0
			profile["diagonal"] = true
			profile["minimap_scale"] = 1.08
		"rune_route", "summon_route", "hex_route", "oath_route", "siphon_route":
			profile["bar_length"] = 30.0
			profile["tick_length"] = 22.0
			profile["second_bar"] = true
			profile["diagonal"] = true
			profile["minimap_scale"] = 1.10
	if threat_overlay:
		profile["alpha"] = minf(float(profile["alpha"]) + 0.024, 0.18)
		profile["accent_alpha"] = minf(float(profile["accent_alpha"]) + 0.020, 0.15)
		profile["second_bar"] = true
		profile["glint"] = true
		profile["minimap_scale"] = maxf(float(profile["minimap_scale"]), 1.16)
		profile["minimap_accent_scale"] = maxf(float(profile["minimap_accent_scale"]), 0.82)
	if base_kind == "relief" and threat_overlay:
		profile["tick_offset"] = 7.0
	return profile


static func item_texture_key(item_type: String) -> String:
	match item_type:
		"battle_charm", "war_standard", "hourglass", "clock_key", "seal_charm", "iron_thorn", "bastion_chisel":
			return "relic"
		"lantern", "guard_lantern", "flare":
			return "torch"
		"route_chalk", "rift_clamp", "mirror_shard", "sight_lens", "silence_chime", "hex_ward", "oath_lens", "rite_blade", "mender_bell", "parry_bell", "tempo_sigil", "combo_orb", "line_sigil", "rail_spike", "sweep_seal", "arc_prism", "storm_glass", "glass_prism", "prism_needle", "lockbreaker_key", "mirage_fan", "wind_pin", "shadow_sash":
			return "focus"
		"stone_salve", "frost_vial", "thaw_charm", "antidote_herb", "purity_salt", "blade_oil":
			return "potion"
		"rain_charm", "grounding_rod", "anchor_charm", "echo_mark", "grave_salt", "aegis_shard", "shatter_orb":
			return "ward"
		"vault_emblem":
			return "boots"
		"lance_charm", "keen_whetstone", "sunder_glyph":
			return "sword"
		"smoke_bomb":
			return "ember"
	return item_type


static func item_display_name(item_type: String) -> String:
	match item_type:
		"potion":
			return "生命药水"
		"coin":
			return "旧金币"
		"ember":
			return "余烬碎片"
		"sword":
			return "短剑"
		"shield":
			return "圆盾"
		"boots":
			return "轻靴"
		"focus":
			return "专注印记"
		"relic":
			return "古旧遗物"
		"ward":
			return "井辉护符"
		"ward_seal":
			return "护佑圣印"
		"smoke_bomb":
			return "烟雾弹"
		"frost_vial":
			return "冰霜瓶"
		"purity_salt":
			return "净化盐"
		"silence_chime":
			return "破咒铃"
		"blade_oil":
			return "余烬磨刀油"
		"battle_charm":
			return "战纹护符"
	return "战术补给"


static func item_abbrev(item_type: String) -> String:
	match item_type:
		"potion":
			return "Hp"
		"coin":
			return "$"
		"ember":
			return "Em"
		"boots":
			return "Bt"
		"focus":
			return "Fo"
		"relic":
			return "Rl"
		"ward":
			return "Wd"
		"battle_charm":
			return "Bc"
		"route_chalk":
			return "Rt"
		"stone_salve":
			return "Sa"
		"rift_clamp":
			return "Rc"
		"rain_charm":
			return "Rn"
		"grounding_rod":
			return "Gr"
		"vault_emblem":
			return "Va"
		"anchor_charm":
			return "An"
		"keen_whetstone":
			return "Kw"
		"blade_oil":
			return "Oil"
		"tempo_sigil":
			return "Tp"
		"combo_orb":
			return "Co"
		"line_sigil":
			return "Ln"
		"rail_spike":
			return "Rs"
		"sweep_seal":
			return "Sw"
		"war_standard":
			return "Ws"
		"arc_prism":
			return "Arc"
		"storm_glass":
			return "St"
		"glass_prism":
			return "Gp"
		"prism_needle":
			return "Pn"
		"lockbreaker_key":
			return "Lk"
		"mirage_fan":
			return "Mg"
		"wind_pin":
			return "Wp"
		"shadow_sash":
			return "Ss"
		"lantern":
			return "La"
		"guard_lantern":
			return "Gl"
		"echo_mark":
			return "Ec"
		"mirror_shard":
			return "Mi"
		"sight_lens":
			return "Sl"
		"flare":
			return "Fl"
		"grave_salt":
			return "Gs"
		"aegis_shard":
			return "Ae"
		"silence_chime":
			return "Si"
		"hex_ward":
			return "Hx"
		"oath_lens":
			return "Ol"
		"rite_blade":
			return "Rb"
		"mender_bell":
			return "Mb"
		"parry_bell":
			return "Pa"
		"hourglass":
			return "Hr"
		"clock_key":
			return "Ck"
		"shatter_orb":
			return "Sh"
		"iron_thorn":
			return "Ir"
		"bastion_chisel":
			return "Bc"
		"lance_charm":
			return "Lc"
		"seal_charm":
			return "Se"
		"sunder_glyph":
			return "Sg"
		"frost_vial":
			return "Fr"
		"thaw_charm":
			return "Th"
		"antidote_herb":
			return "Ad"
		"purity_salt":
			return "Ps"
		"smoke_bomb":
			return "Sm"
	return ""


static func item_identity_label_profile(item_type: String) -> Dictionary:
	var abbrev := item_abbrev(item_type)
	if abbrev == "":
		return {}
	var priority := _is_priority_minimap_item(item_type)
	var label_color := item_color(item_type, 1.0)
	return {
		"text": abbrev,
		"text_color": label_color,
		"back_position": Vector2(-14, -33) if priority else Vector2(-12, -32),
		"back_size": Vector2(28, 10) if priority else Vector2(24, 9),
		"back_color": Color(0.025, 0.025, 0.02, 0.76 if priority else 0.72),
		"label_position": Vector2(-14, -35) if priority else Vector2(-12, -34),
		"label_size": Vector2(28, 13) if priority else Vector2(24, 12),
		"font_size": 8 if priority else 7,
	}


static func item_node_visual_profile(item_type: String) -> Dictionary:
	var priority := _is_priority_minimap_item(item_type)
	var profile := {
		"modulate": item_color(item_type, 1.0),
		"rest_scale": 2.0,
		"pulse_scale": 2.24 if priority else 2.18,
		"pulse_time": 0.38 if priority else 0.42,
		"rest_time": 0.48 if priority else 0.46,
	}
	match item_type:
		"potion", "coin", "ember":
			profile["pulse_scale"] = 2.13
			profile["pulse_time"] = 0.48
			profile["rest_time"] = 0.52
		"boots":
			profile["modulate"] = Color(0.68, 0.92, 1.0, 1.0)
			profile["pulse_scale"] = 2.20
		"focus":
			profile["modulate"] = Color(0.95, 0.78, 1.0, 1.0)
			profile["pulse_scale"] = 2.22
		"relic":
			profile["modulate"] = Color(1.0, 0.84, 0.38, 1.0)
			profile["pulse_scale"] = 2.26
		"ward":
			profile["modulate"] = Color(1.0, 0.92, 0.48, 1.0)
			profile["pulse_scale"] = 2.24
		"battle_charm":
			profile["modulate"] = Color(1.0, 0.72, 0.26, 1.0)
			profile["pulse_scale"] = 2.22
		"route_chalk":
			profile["modulate"] = Color(0.92, 1.0, 0.58, 1.0)
			profile["pulse_scale"] = 2.28
			profile["pulse_time"] = 0.34
		"stone_salve":
			profile["modulate"] = Color(1.0, 0.72, 0.34, 1.0)
		"rift_clamp":
			profile["modulate"] = Color(1.0, 0.62, 0.24, 1.0)
			profile["pulse_scale"] = 2.27
		"rain_charm":
			profile["modulate"] = Color(0.54, 0.94, 1.0, 1.0)
		"grounding_rod":
			profile["modulate"] = Color(0.62, 1.0, 1.0, 1.0)
		"vault_emblem":
			profile["modulate"] = Color(0.64, 1.0, 0.86, 1.0)
			profile["pulse_scale"] = 2.27
		"anchor_charm":
			profile["modulate"] = Color(0.62, 1.0, 0.92, 1.0)
		"purity_salt":
			profile["modulate"] = Color(0.86, 1.0, 0.48, 1.0)
		"blade_oil":
			profile["modulate"] = Color(1.0, 0.70, 0.24, 1.0)
		"keen_whetstone":
			profile["modulate"] = Color(1.0, 0.86, 0.34, 1.0)
		"tempo_sigil":
			profile["modulate"] = Color(1.0, 0.82, 0.34, 1.0)
			profile["pulse_scale"] = 2.23
			profile["pulse_time"] = 0.36
		"combo_orb":
			profile["modulate"] = Color(1.0, 0.76, 0.30, 1.0)
			profile["pulse_scale"] = 2.31
			profile["pulse_time"] = 0.32
			profile["rest_time"] = 0.42
		"sweep_seal":
			profile["modulate"] = Color(1.0, 0.90, 0.36, 1.0)
			profile["pulse_scale"] = 2.26
		"mirage_fan":
			profile["modulate"] = Color(0.66, 1.0, 0.92, 1.0)
		"wind_pin":
			profile["modulate"] = Color(0.58, 1.0, 0.96, 1.0)
		"shadow_sash":
			profile["modulate"] = Color(0.84, 0.66, 1.0, 1.0)
		"war_standard":
			profile["modulate"] = Color(1.0, 0.86, 0.34, 1.0)
			profile["pulse_scale"] = 2.30
			profile["pulse_time"] = 0.36
		"arc_prism":
			profile["modulate"] = Color(1.0, 0.94, 0.58, 1.0)
			profile["pulse_scale"] = 2.28
		"prism_needle":
			profile["modulate"] = Color(0.78, 1.0, 1.0, 1.0)
		"lantern":
			profile["modulate"] = Color(0.62, 1.0, 0.82, 1.0)
		"guard_lantern":
			profile["modulate"] = Color(0.62, 1.0, 0.90, 1.0)
		"echo_mark":
			profile["modulate"] = Color(0.56, 1.0, 0.86, 1.0)
			profile["pulse_scale"] = 2.30
			profile["pulse_time"] = 0.34
			profile["rest_time"] = 0.43
		"sight_lens":
			profile["modulate"] = Color(0.62, 0.96, 1.0, 1.0)
		"mirror_shard":
			profile["modulate"] = Color(0.84, 0.72, 1.0, 1.0)
		"flare":
			profile["modulate"] = Color(1.0, 0.82, 0.34, 1.0)
		"grave_salt":
			profile["modulate"] = Color(0.78, 1.0, 0.94, 1.0)
		"aegis_shard":
			profile["modulate"] = Color(0.92, 1.0, 0.62, 1.0)
		"silence_chime":
			profile["modulate"] = Color(1.0, 0.66, 0.96, 1.0)
			profile["pulse_scale"] = 2.26
		"hex_ward":
			profile["modulate"] = Color(1.0, 0.50, 0.86, 1.0)
			profile["pulse_scale"] = 2.27
		"oath_lens":
			profile["modulate"] = Color(0.92, 0.78, 1.0, 1.0)
			profile["pulse_scale"] = 2.27
		"rite_blade":
			profile["modulate"] = Color(0.94, 0.84, 1.0, 1.0)
			profile["pulse_scale"] = 2.28
		"mender_bell":
			profile["modulate"] = Color(0.68, 1.0, 0.70, 1.0)
		"parry_bell":
			profile["modulate"] = Color(0.72, 0.96, 1.0, 1.0)
		"hourglass":
			profile["modulate"] = Color(0.94, 0.78, 1.0, 1.0)
			profile["pulse_time"] = 0.50
			profile["rest_time"] = 0.54
		"shatter_orb":
			profile["modulate"] = Color(1.0, 0.84, 0.34, 1.0)
			profile["pulse_scale"] = 2.29
			profile["pulse_time"] = 0.34
		"iron_thorn":
			profile["modulate"] = Color(1.0, 0.58, 0.24, 1.0)
		"sunder_glyph":
			profile["modulate"] = Color(1.0, 0.46, 0.28, 1.0)
			profile["pulse_scale"] = 2.30
			profile["pulse_time"] = 0.34
		"lance_charm":
			profile["modulate"] = Color(0.70, 1.0, 0.88, 1.0)
			profile["pulse_scale"] = 2.25
			profile["pulse_time"] = 0.36
		"line_sigil":
			profile["modulate"] = Color(0.66, 1.0, 0.92, 1.0)
			profile["pulse_scale"] = 2.29
			profile["pulse_time"] = 0.33
			profile["rest_time"] = 0.42
		"rail_spike":
			profile["modulate"] = Color(0.58, 0.96, 1.0, 1.0)
			profile["pulse_scale"] = 2.33
			profile["pulse_time"] = 0.30
			profile["rest_time"] = 0.40
		"seal_charm":
			profile["modulate"] = Color(0.72, 1.0, 0.78, 1.0)
		"frost_vial":
			profile["modulate"] = Color(0.58, 0.94, 1.0, 1.0)
		"thaw_charm":
			profile["modulate"] = Color(1.0, 0.88, 0.46, 1.0)
		"antidote_herb":
			profile["modulate"] = Color(0.62, 1.0, 0.42, 1.0)
		"smoke_bomb":
			profile["modulate"] = Color(0.70, 0.78, 0.82, 1.0)
		"ember":
			profile["modulate"] = Color(1.0, 0.62, 0.28, 1.0)
	return profile


static func item_node_decoration_marks(item_type: String) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	match item_type:
		"route_chalk":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(0.90, 1.0, 0.54, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -14), Vector2(20, 4), Color(1.0, 0.88, 0.30, 0.66)))
		"stone_salve":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(1.0, 0.68, 0.28, 0.78)))
		"sight_lens":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 4), Color(0.58, 0.94, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -16), Vector2(6, 24), Color(1.0, 0.90, 0.38, 0.50), 0.72))
			marks.append(_item_node_mark(Vector2(-10, -14), Vector2(20, 4), Color(0.92, 0.82, 0.56, 0.66)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 8), Color(1.0, 0.92, 0.54, 0.58)))
		"mirage_fan":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.66, 1.0, 0.92, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 28), Color(0.72, 1.0, 0.94, 0.42)))
			marks.append(_item_node_mark(Vector2(-15, -6), Vector2(30, 4), Color(1.0, 0.92, 0.48, 0.46), 0.34))
		"wind_pin":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.58, 1.0, 0.96, 0.78)))
			marks.append(_item_node_mark(Vector2(-2, -18), Vector2(4, 30), Color(0.86, 1.0, 1.0, 0.54)))
			marks.append(_item_node_mark(Vector2(-13, -6), Vector2(26, 4), Color(1.0, 0.92, 0.48, 0.40), -0.22))
		"shadow_sash":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.84, 0.66, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-12, -8), Vector2(24, 4), Color(1.0, 0.86, 0.34, 0.48), -0.34))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 28), Color(0.62, 1.0, 0.90, 0.34)))
		"rain_charm":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.46, 0.92, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 28), Color(0.62, 0.96, 1.0, 0.44)))
			marks.append(_item_node_mark(Vector2(-10, -8), Vector2(20, 4), Color(0.82, 1.0, 1.0, 0.58)))
		"keen_whetstone":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.88, 0.30, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -17), Vector2(6, 30), Color(1.0, 0.96, 0.58, 0.48), 0.42))
		"echo_mark":
			marks.append(_item_node_mark(Vector2(-12, 12), Vector2(24, 4), Color(0.42, 1.0, 0.84, 0.70)))
			marks.append(_item_node_mark(Vector2(-14, -10), Vector2(28, 4), Color(0.72, 1.0, 0.90, 0.46), -0.28))
			marks.append(_item_node_mark(Vector2(-10, -17), Vector2(20, 3), Color(1.0, 0.90, 0.42, 0.42), 0.28))
		"mirror_shard":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(0.82, 0.70, 1.0, 0.76)))
			marks.append(_item_node_mark(Vector2(-4, -15), Vector2(8, 4), Color(0.52, 1.0, 0.86, 0.68)))
		"flare":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.78, 0.28, 0.80)))
			marks.append(_item_node_mark(Vector2(-4, -17), Vector2(8, 30), Color(1.0, 0.92, 0.48, 0.46)))
		"grave_salt":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.72, 1.0, 0.92, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -15), Vector2(20, 4), Color(1.0, 0.88, 0.42, 0.64)))
		"aegis_shard":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.86, 1.0, 0.58, 0.78)))
			marks.append(_item_node_mark(Vector2(-4, -16), Vector2(8, 30), Color(1.0, 0.88, 0.42, 0.50)))
		"silence_chime":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.54, 0.92, 0.78)))
			marks.append(_item_node_mark(Vector2(-8, -15), Vector2(16, 4), Color(1.0, 0.82, 0.36, 0.70)))
		"hex_ward":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.38, 0.86, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -15), Vector2(20, 4), Color(1.0, 0.86, 0.34, 0.70)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 30), Color(0.98, 0.58, 1.0, 0.44)))
		"oath_lens":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.92, 0.70, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -15), Vector2(20, 4), Color(1.0, 0.86, 0.42, 0.70)))
			marks.append(_item_node_mark(Vector2(-4, -18), Vector2(8, 30), Color(0.86, 0.96, 1.0, 0.42)))
		"mender_bell":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.58, 1.0, 0.66, 0.78)))
			marks.append(_item_node_mark(Vector2(-8, -15), Vector2(16, 4), Color(1.0, 0.88, 0.38, 0.70)))
			marks.append(_item_node_mark(Vector2(-3, -19), Vector2(6, 27), Color(0.72, 1.0, 0.76, 0.42)))
		"parry_bell":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.72, 0.96, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -15), Vector2(20, 4), Color(1.0, 0.88, 0.34, 0.68)))
		"hourglass":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(0.94, 0.78, 1.0, 0.76)))
			marks.append(_item_node_mark(Vector2(-4, -15), Vector2(8, 28), Color(1.0, 0.88, 0.48, 0.42)))
		"sunder_glyph":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.34, 0.18, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 32), Color(1.0, 0.70, 0.30, 0.52), 0.42))
			marks.append(_item_node_mark(Vector2(-12, -3), Vector2(24, 4), Color(1.0, 0.24, 0.14, 0.44)))
		"shatter_orb":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.82, 0.28, 0.80)))
			marks.append(_item_node_mark(Vector2(-5, -15), Vector2(10, 4), Color(1.0, 0.96, 0.58, 0.74)))
		"prism_needle":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.78, 1.0, 1.0, 0.76)))
			marks.append(_item_node_mark(Vector2(-2, -17), Vector2(4, 27), Color(1.0, 0.92, 0.50, 0.62), 0.58))
		"lockbreaker_key":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.66, 1.0, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-11, -12), Vector2(22, 5), Color(1.0, 0.90, 0.38, 0.70)))
			marks.append(_item_node_mark(Vector2(6, -7), Vector2(5, 15), Color(0.92, 0.72, 1.0, 0.52)))
		"rift_clamp":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.58, 0.20, 0.78)))
			marks.append(_item_node_mark(Vector2(-13, -9), Vector2(26, 5), Color(1.0, 0.82, 0.28, 0.72)))
			marks.append(_item_node_mark(Vector2(-10, -16), Vector2(4, 22), Color(0.92, 0.72, 1.0, 0.54), -0.34))
			marks.append(_item_node_mark(Vector2(6, -16), Vector2(4, 22), Color(0.92, 0.72, 1.0, 0.54), 0.34))
		"iron_thorn":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.58, 0.24, 0.78)))
			marks.append(_item_node_mark(Vector2(-7, -16), Vector2(4, 24), Color(1.0, 0.82, 0.34, 0.56), 0.46))
			marks.append(_item_node_mark(Vector2(3, -16), Vector2(4, 24), Color(1.0, 0.82, 0.34, 0.56), -0.46))
		"lance_charm":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.68, 1.0, 0.90, 0.76)))
			marks.append(_item_node_mark(Vector2(-3, -16), Vector2(6, 5), Color(1.0, 0.82, 0.30, 0.72)))
			marks.append(_item_node_mark(Vector2(-2, -20), Vector2(4, 32), Color(0.70, 1.0, 0.88, 0.42)))
			marks.append(_item_node_mark(Vector2(-12, -8), Vector2(24, 3), Color(1.0, 0.90, 0.38, 0.40)))
		"seal_charm":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(0.58, 1.0, 0.74, 0.72)))
		"grounding_rod":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(0.58, 1.0, 1.0, 0.76)))
		"vault_emblem":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.64, 1.0, 0.86, 0.78)))
			marks.append(_item_node_mark(Vector2(-8, -15), Vector2(16, 4), Color(1.0, 0.84, 0.30, 0.70)))
		"anchor_charm":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(0.62, 1.0, 0.90, 0.78)))
			marks.append(_item_node_mark(Vector2(-10, -14), Vector2(20, 4), Color(0.72, 0.92, 1.0, 0.70)))
		"tempo_sigil":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(1.0, 0.76, 0.24, 0.76)))
		"combo_orb":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.78, 0.24, 0.78)))
			marks.append(_item_node_mark(Vector2(-12, -14), Vector2(24, 4), Color(0.72, 1.0, 0.86, 0.54), -0.42))
			marks.append(_item_node_mark(Vector2(-12, -2), Vector2(24, 4), Color(1.0, 0.92, 0.46, 0.48), 0.42))
		"line_sigil":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.84, 0.30, 0.78)))
			marks.append(_item_node_mark(Vector2(-12, -14), Vector2(24, 4), Color(0.68, 1.0, 0.90, 0.68)))
			marks.append(_item_node_mark(Vector2(-15, -6), Vector2(30, 3), Color(0.66, 1.0, 0.92, 0.46)))
			marks.append(_item_node_mark(Vector2(-2, -18), Vector2(4, 26), Color(1.0, 0.90, 0.36, 0.30)))
		"rail_spike":
			marks.append(_item_node_mark(Vector2(-15, 11), Vector2(30, 5), Color(0.58, 0.96, 1.0, 0.78)))
			marks.append(_item_node_mark(Vector2(-13, -16), Vector2(26, 3), Color(0.58, 0.96, 1.0, 0.70)))
			marks.append(_item_node_mark(Vector2(-11, -7), Vector2(22, 3), Color(1.0, 0.84, 0.30, 0.64)))
			marks.append(_item_node_mark(Vector2(-15, -1), Vector2(30, 2), Color(0.58, 0.96, 1.0, 0.44)))
			marks.append(_item_node_mark(Vector2(-2, -20), Vector2(4, 30), Color(1.0, 0.90, 0.38, 0.30)))
		"sweep_seal":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.90, 0.34, 0.78)))
			marks.append(_item_node_mark(Vector2(-12, -16), Vector2(28, 4), Color(1.0, 0.84, 0.28, 0.62), -0.56))
			marks.append(_item_node_mark(Vector2(-15, 4), Vector2(26, 3), Color(0.70, 1.0, 0.86, 0.46), 0.48))
			marks.append(_item_node_mark(Vector2(-4, -20), Vector2(8, 30), Color(1.0, 0.92, 0.44, 0.28), 0.22))
		"war_standard":
			marks.append(_item_node_mark(Vector2(-14, 11), Vector2(28, 5), Color(1.0, 0.78, 0.24, 0.78)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(6, 32), Color(0.64, 1.0, 0.86, 0.42)))
			marks.append(_item_node_mark(Vector2(-3, -18), Vector2(18, 6), Color(1.0, 0.86, 0.34, 0.70)))
		"blade_oil":
			marks.append(_item_node_mark(Vector2(-12, 11), Vector2(24, 5), Color(1.0, 0.70, 0.20, 0.74)))
			marks.append(_item_node_mark(Vector2(-12, -13), Vector2(24, 4), Color(1.0, 0.88, 0.34, 0.54), -0.42))
			marks.append(_item_node_mark(Vector2(-5, -18), Vector2(10, 28), Color(1.0, 0.54, 0.18, 0.30), 0.34))
		"arc_prism":
			marks.append(_item_node_mark(Vector2(-14, 10), Vector2(28, 5), Color(1.0, 0.92, 0.48, 0.80)))
			marks.append(_item_node_mark(Vector2(-4, -15), Vector2(8, 4), Color(1.0, 0.98, 0.74, 0.72)))
		"frost_vial":
			marks.append(_item_node_mark(Vector2(-12, 11), Vector2(24, 5), Color(0.50, 0.92, 1.0, 0.72)))
		"thaw_charm":
			marks.append(_item_node_mark(Vector2(-12, 11), Vector2(24, 5), Color(1.0, 0.88, 0.46, 0.76)))
			marks.append(_item_node_mark(Vector2(-3, -16), Vector2(6, 28), Color(1.0, 0.94, 0.58, 0.42)))
			marks.append(_item_node_mark(Vector2(-12, -5), Vector2(24, 4), Color(0.62, 1.0, 0.92, 0.34)))
		"antidote_herb":
			marks.append(_item_node_mark(Vector2(-12, 11), Vector2(24, 5), Color(0.58, 1.0, 0.36, 0.74)))
		"purity_salt":
			marks.append(_item_node_mark(Vector2(-13, 11), Vector2(26, 5), Color(0.84, 1.0, 0.42, 0.78)))
			marks.append(_item_node_mark(Vector2(-5, -14), Vector2(10, 10), Color(1.0, 0.94, 0.50, 0.52), PI * 0.25))
		"smoke_bomb":
			marks.append(_item_node_mark(Vector2(-12, 11), Vector2(24, 5), Color(0.66, 0.76, 0.80, 0.72)))
	return marks


static func _item_node_mark(position: Vector2, size: Vector2, color: Color, rotation: float = 0.0) -> Dictionary:
	return {
		"position": position,
		"size": size,
		"color": color,
		"rotation": rotation,
	}


static func item_color(item_type: String, alpha: float = 1.0) -> Color:
	match item_type:
		"potion":
			return Color(0.54, 0.94, 0.72, alpha)
		"coin":
			return Color(1.0, 0.78, 0.24, alpha)
		"ember":
			return Color(1.0, 0.48, 0.18, alpha)
		"boots":
			return Color(0.52, 0.88, 1.0, alpha)
		"focus":
			return Color(0.90, 0.62, 1.0, alpha)
		"ward", "relic", "battle_charm", "war_standard":
			return Color(1.0, 0.84, 0.32, alpha)
		"blade_oil":
			return Color(1.0, 0.70, 0.20, alpha)
		"keen_whetstone":
			return Color(1.0, 0.88, 0.30, alpha)
		"tempo_sigil":
			return Color(1.0, 0.76, 0.24, alpha)
		"combo_orb":
			return Color(1.0, 0.80, 0.26, alpha)
		"line_sigil":
			return Color(1.0, 0.84, 0.30, alpha)
		"rail_spike":
			return Color(0.58, 0.96, 1.0, alpha)
		"sweep_seal":
			return Color(1.0, 0.90, 0.36, alpha)
		"arc_prism":
			return Color(1.0, 0.92, 0.48, alpha)
		"storm_glass":
			return Color(0.64, 1.0, 1.0, alpha)
		"glass_prism":
			return Color(0.72, 1.0, 0.96, alpha)
		"prism_needle":
			return Color(0.78, 1.0, 1.0, alpha)
		"lockbreaker_key":
			return Color(0.66, 1.0, 1.0, alpha)
		"mirage_fan":
			return Color(0.66, 1.0, 0.92, alpha)
		"wind_pin":
			return Color(0.58, 1.0, 0.96, alpha)
		"shadow_sash":
			return Color(0.84, 0.66, 1.0, alpha)
		"route_chalk":
			return Color(0.90, 1.0, 0.54, alpha)
		"stone_salve":
			return Color(1.0, 0.68, 0.28, alpha)
		"rift_clamp":
			return Color(1.0, 0.58, 0.20, alpha)
		"rain_charm":
			return Color(0.46, 0.92, 1.0, alpha)
		"lantern":
			return Color(0.54, 1.0, 0.82, alpha)
		"echo_mark":
			return Color(0.42, 1.0, 0.84, alpha)
		"mirror_shard":
			return Color(0.82, 0.70, 1.0, alpha)
		"sight_lens":
			return Color(0.58, 0.94, 1.0, alpha)
		"flare":
			return Color(1.0, 0.78, 0.28, alpha)
		"grave_salt":
			return Color(0.72, 1.0, 0.92, alpha)
		"aegis_shard":
			return Color(0.86, 1.0, 0.58, alpha)
		"silence_chime":
			return Color(1.0, 0.54, 0.92, alpha)
		"hex_ward":
			return Color(1.0, 0.58, 0.94, alpha)
		"oath_lens":
			return Color(0.92, 0.78, 1.0, alpha)
		"rite_blade":
			return Color(0.94, 0.84, 1.0, alpha)
		"mender_bell":
			return Color(0.58, 1.0, 0.66, alpha)
		"parry_bell":
			return Color(0.72, 0.96, 1.0, alpha)
		"guard_lantern":
			return Color(0.62, 1.0, 0.90, alpha)
		"hourglass":
			return Color(0.92, 0.76, 1.0, alpha)
		"clock_key":
			return Color(1.0, 0.82, 0.30, alpha)
		"shatter_orb":
			return Color(1.0, 0.82, 0.28, alpha)
		"iron_thorn":
			return Color(1.0, 0.58, 0.24, alpha)
		"bastion_chisel":
			return Color(1.0, 0.70, 0.24, alpha)
		"lance_charm":
			return Color(0.68, 1.0, 0.90, alpha)
		"seal_charm":
			return Color(0.58, 1.0, 0.74, alpha)
		"sunder_glyph":
			return Color(1.0, 0.40, 0.22, alpha)
		"grounding_rod":
			return Color(0.58, 1.0, 1.0, alpha)
		"anchor_charm":
			return Color(0.62, 1.0, 0.90, alpha)
		"frost_vial":
			return Color(0.50, 0.92, 1.0, alpha)
		"thaw_charm":
			return Color(1.0, 0.88, 0.46, alpha)
		"antidote_herb":
			return Color(0.58, 1.0, 0.36, alpha)
		"purity_salt":
			return Color(0.84, 1.0, 0.46, alpha)
		"smoke_bomb":
			return Color(0.64, 0.74, 0.78, alpha)
	return Color(0.92, 0.82, 0.54, alpha)


static func item_minimap_profile(item_type: String, start_cache: bool = false, counter_cache: bool = false, relief_cache: bool = false, start_index: int = 0, start_total: int = 1, room_combo_cache: bool = false, room_combo_tag: String = "", room_combo_severity: int = 0, forecast_cache: bool = false) -> Dictionary:
	var color := item_color(item_type, 1.0)
	var scale := 0.82
	var halo_active := false
	var halo_color := Color(color.r, color.g, color.b, 0.30)
	var halo_scale := 1.18
	var accent_active := false
	var accent_color := Color(1.0, 0.92, 0.44, 0.78)
	var accent_scale := 0.46
	if _is_priority_minimap_item(item_type):
		scale = 0.92
		halo_active = true
		halo_scale = 1.16
	if start_cache:
		var kit_ratio := clampf(float(start_index + 1) / float(maxi(start_total, 1)), 0.0, 1.0)
		color = color.lerp(Color(1.0, 0.92, 0.44, 1.0), 0.42)
		scale = maxf(scale, 1.08)
		halo_active = true
		halo_color = Color(1.0, 0.92, 0.44, 0.34)
		halo_scale = 1.28 + minf(float(start_total), 3.0) * 0.04
		accent_active = start_total > 1
		accent_color = Color(0.62, 1.0, 0.90, 0.68).lerp(Color(1.0, 0.92, 0.44, 0.78), kit_ratio)
		accent_scale = 0.42 + kit_ratio * 0.16
	if counter_cache:
		color = color.lerp(Color(1.0, 0.92, 0.36, 1.0), 0.38)
		scale = maxf(scale, 1.05)
		halo_active = true
		halo_color = Color(1.0, 0.92, 0.36, 0.30)
		halo_scale = maxf(halo_scale, 1.26)
		accent_active = true
		accent_color = Color(0.72, 0.96, 1.0, 0.72)
	if forecast_cache:
		color = color.lerp(Color(0.62, 1.0, 0.92, 1.0), 0.46)
		scale = maxf(scale, 1.12)
		halo_active = true
		halo_color = Color(0.62, 1.0, 0.92, 0.34)
		halo_scale = maxf(halo_scale, 1.36)
		accent_active = true
		accent_color = Color(1.0, 0.92, 0.42, 0.84)
		accent_scale = maxf(accent_scale, 0.62)
	if relief_cache:
		color = color.lerp(Color(0.62, 1.0, 0.86, 1.0), 0.48)
		scale = maxf(scale, 1.02)
		halo_active = true
		halo_color = Color(0.62, 1.0, 0.86, 0.28)
		halo_scale = maxf(halo_scale, 1.22)
	if room_combo_cache and room_combo_tag != "":
		var combo_color := _room_combo_pressure_color(room_combo_tag)
		var severity_scale := clampf(float(room_combo_severity) / 5.0, 0.0, 1.0)
		color = color.lerp(combo_color, 0.48)
		scale = maxf(scale, 1.10 + severity_scale * 0.06)
		halo_active = true
		halo_color = Color(combo_color.r, combo_color.g, combo_color.b, 0.30 + severity_scale * 0.08)
		halo_scale = maxf(halo_scale, 1.30 + severity_scale * 0.10)
		accent_active = true
		accent_color = _room_combo_answer_accent_color(room_combo_tag, 0.76)
		accent_scale = maxf(accent_scale, 0.56 + severity_scale * 0.08)
	return {
		"color": color,
		"scale": scale,
		"halo_active": halo_active,
		"halo_color": halo_color,
		"halo_scale": halo_scale,
		"accent_active": accent_active,
		"accent_color": accent_color,
		"accent_scale": accent_scale,
	}


static func forecast_cache_floor_profile(hint: Dictionary = {}) -> Dictionary:
	var color: Color = hint.get("color", Color(0.62, 1.0, 0.92, 1.0))
	var accent: Color = hint.get("accent", Color(1.0, 0.92, 0.42, 1.0))
	return {
		"marks": [
			{"offset": Vector2(-26.0, -34.0), "size": Vector2(52.0, 4.0), "color": Color(color.r, color.g, color.b, 0.24), "rotation": 0.0},
			{"offset": Vector2(-18.0, -26.0), "size": Vector2(36.0, 3.0), "color": Color(accent.r, accent.g, accent.b, 0.17), "rotation": 0.0},
			{"offset": Vector2(5.0, -39.0), "size": Vector2(18.0, 3.0), "color": Color(color.r, color.g, color.b, 0.20), "rotation": 0.42},
			{"offset": Vector2(5.0, -31.0), "size": Vector2(18.0, 3.0), "color": Color(color.r, color.g, color.b, 0.20), "rotation": -0.42},
		],
		"pulse_color": Color(accent.r, accent.g, accent.b, 0.22),
	}


static func room_combo_answer_entry_profile(combo_profile: Dictionary, answer_count: int = 1) -> Dictionary:
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return {}
	var tag := str(combo_profile.get("dominant_tag", ""))
	var severity := int(combo_profile.get("severity", 0))
	if tag == "" or severity <= 1:
		return {}
	var color := _room_combo_pressure_color(tag)
	return {
		"label": _room_combo_pressure_abbrev(tag) + " answer" + (" x" + str(answer_count) if answer_count > 1 else ""),
		"color": color,
		"accent": _room_combo_answer_accent_color(tag, 1.0),
		"line_color": Color(color.r, color.g, color.b, 0.28 + float(mini(severity, 5)) * 0.018),
		"line_width": 4.2 + float(mini(severity, 5)) * 0.24,
		"burst_color": Color(color.r, color.g, color.b, 0.30 + float(mini(severity, 5)) * 0.018),
		"cross_color": Color(color.r, color.g, color.b, 0.20 + float(mini(severity, 5)) * 0.012),
	}


static func _room_combo_answer_accent_color(combo_tag: String, alpha: float = 1.0) -> Color:
	match combo_tag:
		"control", "ritual":
			return Color(0.62, 1.0, 0.90, alpha)
		"lane", "burst":
			return Color(1.0, 0.94, 0.50, alpha)
		"zone", "shield":
			return Color(0.72, 1.0, 0.92, alpha)
		"support":
			return Color(0.92, 1.0, 0.54, alpha)
	return Color(1.0, 0.92, 0.44, alpha)


static func _is_priority_minimap_item(item_type: String) -> bool:
	match item_type:
		"route_chalk", "arc_prism", "storm_glass", "glass_prism", "lockbreaker_key", "line_sigil", "rail_spike", "sweep_seal", "war_standard", "combo_orb", "rite_blade", "sunder_glyph", "bastion_chisel", "rift_clamp", "mirror_shard", "sight_lens", "oath_lens", "hex_ward", "silence_chime":
			return true
	return false


static func item_family_marker_profile(family: String) -> Dictionary:
	match family:
		"tempo":
			return {
				"color": Color(1.0, 0.76, 0.24, 0.82),
				"accent": Color(1.0, 0.94, 0.48, 0.66),
				"floor_alpha": 0.16,
				"bar_width": 30.0,
				"side_height": 12.0,
				"ticks": 3,
				"body_marks": [
					{"position": Vector2(-15, 10), "size": Vector2(30, 3), "accent": true, "rotation": -0.18},
					{"position": Vector2(-10, 14), "size": Vector2(20, 2), "accent": false, "rotation": 0.18},
				],
				"floor_marks": [
					{"offset": Vector2(-21, 21), "size": Vector2(42, 3), "accent": true, "alpha_scale": 0.78, "rotation": 0.22},
					{"offset": Vector2(-11, 27), "size": Vector2(22, 3), "accent": false, "alpha_scale": 0.58, "rotation": -0.22},
				],
			}
		"counter":
			return {
				"color": Color(0.72, 0.96, 1.0, 0.82),
				"accent": Color(1.0, 0.54, 0.92, 0.58),
				"floor_alpha": 0.15,
				"bar_width": 28.0,
				"side_height": 15.0,
				"ticks": 4,
				"body_marks": [
					{"position": Vector2(-16, -4), "size": Vector2(32, 3), "accent": false, "rotation": 0.0},
					{"position": Vector2(-2, -13), "size": Vector2(4, 26), "accent": true, "rotation": 0.0},
				],
				"floor_marks": [
					{"offset": Vector2(-24, 20), "size": Vector2(48, 3), "accent": false, "alpha_scale": 0.74, "rotation": 0.0},
					{"offset": Vector2(-3, 10), "size": Vector2(6, 34), "accent": true, "alpha_scale": 0.62, "rotation": 0.0},
				],
			}
		"relief":
			return {
				"color": Color(0.62, 1.0, 0.86, 0.82),
				"accent": Color(0.92, 1.0, 0.54, 0.58),
				"floor_alpha": 0.14,
				"bar_width": 26.0,
				"side_height": 10.0,
				"ticks": 2,
				"body_marks": [
					{"position": Vector2(-13, 11), "size": Vector2(26, 3), "accent": false, "rotation": 0.0},
					{"position": Vector2(-5, 6), "size": Vector2(10, 2), "accent": true, "rotation": 0.0},
				],
				"floor_marks": [
					{"offset": Vector2(-18, 19), "size": Vector2(36, 4), "accent": false, "alpha_scale": 0.68, "rotation": -0.18},
					{"offset": Vector2(-16, 27), "size": Vector2(32, 3), "accent": true, "alpha_scale": 0.52, "rotation": 0.18},
				],
			}
		"sustain":
			return {
				"color": Color(1.0, 0.84, 0.32, 0.82),
				"accent": Color(0.58, 1.0, 0.66, 0.56),
				"floor_alpha": 0.13,
				"bar_width": 24.0,
				"side_height": 13.0,
				"ticks": 3,
				"body_marks": [
					{"position": Vector2(-14, 9), "size": Vector2(28, 4), "accent": false, "rotation": 0.0},
					{"position": Vector2(-3, 4), "size": Vector2(6, 14), "accent": true, "rotation": 0.0},
				],
				"floor_marks": [
					{"offset": Vector2(-19, 20), "size": Vector2(38, 4), "accent": false, "alpha_scale": 0.62, "rotation": 0.0},
					{"offset": Vector2(-3, 12), "size": Vector2(6, 32), "accent": true, "alpha_scale": 0.56, "rotation": 0.0},
				],
			}
	return {}


static func item_family_tag_profile(family: String, text: String) -> Dictionary:
	if family == "" or text == "":
		return {}
	var profile := item_family_marker_profile(family)
	if profile.is_empty():
		return {}
	var color: Color = profile.get("color", Color(1.0, 0.84, 0.30, 0.82))
	var accent: Color = profile.get("accent", Color(1.0, 0.92, 0.44, 0.62))
	return {
		"text": text,
		"position": Vector2(11, -8),
		"size": Vector2(26, 10),
		"back_color": Color(0.02, 0.024, 0.02, 0.62),
		"text_color": Color(accent.r, accent.g, accent.b, 0.96),
		"rail_color": Color(color.r, color.g, color.b, 0.48),
		"font_size": 6 if text.length() <= 3 else 5,
	}


static func room_combo_drop_marker_profile(combo_tag: String, severity: int) -> Dictionary:
	if combo_tag == "":
		return {}
	var color := _room_combo_pressure_color(combo_tag)
	var accent := Color(1.0, 0.90, 0.42, 1.0)
	match combo_tag:
		"control", "ritual", "support":
			accent = Color(0.62, 1.0, 0.88, 1.0)
		"lane", "burst":
			accent = Color(1.0, 0.92, 0.48, 1.0)
		"zone", "shield":
			accent = Color(0.72, 1.0, 0.92, 1.0)
	return {
		"color": Color(color.r, color.g, color.b, 0.86),
		"accent": Color(accent.r, accent.g, accent.b, 0.62),
		"floor_alpha": 0.13 + float(mini(maxi(severity, 0), 5)) * 0.018,
		"bar_width": 30.0 + float(mini(maxi(severity, 0), 5)) * 2.0,
		"tick_count": maxi(2, mini(severity, 5)),
	}


static func enemy_counter_drop_feedback_profile(item_type: String, feedback_key: String, intensity: int = 1) -> Dictionary:
	if item_type == "":
		return {}
	var level := mini(maxi(intensity, 1), 3)
	var base_color := item_color(item_type, 1.0)
	var accent := Color(1.0, 0.92, 0.44, 1.0)
	match feedback_key:
		"sight":
			accent = Color(0.92, 1.0, 0.60, 1.0)
		"line", "rail":
			accent = Color(0.58, 1.0, 0.92, 1.0)
		"blade":
			accent = Color(1.0, 0.82, 0.38, 1.0)
		"echo":
			accent = Color(0.94, 0.78, 1.0, 1.0)
		"shadow":
			accent = Color(0.86, 0.70, 1.0, 1.0)
		"wind":
			accent = Color(0.70, 1.0, 0.88, 1.0)
	return {
		"color": Color(base_color.r, base_color.g, base_color.b, 0.72 + float(level) * 0.06),
		"accent": Color(accent.r, accent.g, accent.b, 0.50 + float(level) * 0.10),
		"cross_count": level,
		"burst_alpha": 0.24 + float(level) * 0.04,
		"floor_alpha": 0.10 + float(level) * 0.018,
		"bar_width": 22.0 + float(level) * 4.0,
		"tick_count": level + 1,
		"text_offset": Vector2(-40, -58 - float(level - 1) * 4.0),
	}


static func item_room_combo_answer_marker_profile(answer_profile: Dictionary) -> Dictionary:
	if answer_profile.is_empty() or not bool(answer_profile.get("active", false)):
		return {}
	var combo_tag := str(answer_profile.get("combo_tag", ""))
	if combo_tag == "":
		return {}
	var severity := int(answer_profile.get("severity", 0))
	var strength := int(answer_profile.get("strength", severity))
	var direct := bool(answer_profile.get("direct", false))
	var color := _room_combo_pressure_color(combo_tag)
	var accent := Color(1.0, 0.92, 0.44, 1.0)
	match combo_tag:
		"control", "ritual":
			accent = Color(0.62, 1.0, 0.90, 1.0)
		"lane", "burst":
			accent = Color(1.0, 0.94, 0.50, 1.0)
		"zone", "shield":
			accent = Color(0.72, 1.0, 0.92, 1.0)
		"support":
			accent = Color(0.92, 1.0, 0.54, 1.0)
	var mark_alpha := 0.58 if direct else 0.42
	return {
		"color": Color(color.r, color.g, color.b, 0.70 + float(mini(strength, 6)) * 0.025),
		"accent": Color(accent.r, accent.g, accent.b, mark_alpha),
		"floor_alpha": 0.08 + float(mini(strength, 6)) * 0.018,
		"bar_width": 22.0 + float(mini(strength, 6)) * 2.0,
		"tick_count": maxi(1, mini(strength, 5)),
		"direct": direct,
		"motif": str(answer_profile.get("motif", "answer")),
	}


static func room_combo_entry_badge_profile(combo_profile: Dictionary) -> Dictionary:
	if combo_profile.is_empty() or not bool(combo_profile.get("active", false)):
		return {}
	var tag := str(combo_profile.get("dominant_tag", ""))
	var severity := int(combo_profile.get("severity", 0))
	if tag == "" or severity <= 1:
		return {}
	var color := _room_combo_pressure_color(tag)
	return {
		"abbrev": _room_combo_pressure_abbrev(tag),
		"color": color,
		"accent": Color(1.0, 0.90, 0.42, 1.0),
		"severity": severity,
	}


static func _room_combo_pressure_abbrev(tag: String) -> String:
	match tag:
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
	return ""


static func item_pickup_resonance_visual_profile(item_type: String, family: String, resonance_profile: Dictionary) -> Dictionary:
	var base_color := item_color(item_type, 1.0)
	var radius := maxi(int(resonance_profile.get("pulse_radius", 2)), 1)
	var spokes := maxi(int(resonance_profile.get("spokes", 4)), 0)
	var profile := {
		"cross_color": Color(base_color.r, base_color.g, base_color.b, 0.24),
		"cross_radius": radius,
		"spokes": spokes,
		"spoke_color": Color(base_color.r, base_color.g, base_color.b, 1.0),
		"spoke_alpha": 0.16,
		"spoke_length": 22.0 + float(radius) * 4.0,
		"spoke_width": 4.0,
		"spoke_distance": 16.0 + float(radius) * 3.0,
		"accent_color": Color(1.0, 0.90, 0.42, 1.0),
		"accent_alpha": 0.10,
		"accent_width": 3.0,
		"center_burst_color": Color(base_color.r, base_color.g, base_color.b, 0.26),
		"motif": "pulse",
	}
	match family:
		"tempo":
			profile["cross_color"] = Color(base_color.r, base_color.g, base_color.b, 0.30)
			profile["spokes"] = maxi(spokes, 5)
			profile["spoke_alpha"] = 0.20
			profile["spoke_length"] = 26.0 + float(radius) * 5.0
			profile["spoke_width"] = 4.5
			profile["accent_alpha"] = 0.16
			profile["accent_color"] = Color(1.0, 0.94, 0.48, 1.0)
			profile["center_burst_color"] = Color(base_color.r, base_color.g, base_color.b, 0.34)
			profile["motif"] = "tempo"
		"counter":
			profile["cross_color"] = Color(0.72, 0.96, 1.0, 0.28)
			profile["spokes"] = maxi(spokes, 6)
			profile["spoke_color"] = Color(0.72, 0.96, 1.0, 1.0)
			profile["spoke_alpha"] = 0.18
			profile["spoke_length"] = 24.0 + float(radius) * 4.5
			profile["spoke_width"] = 5.0
			profile["accent_color"] = Color(1.0, 0.54, 0.92, 1.0)
			profile["accent_alpha"] = 0.15
			profile["accent_width"] = 4.0
			profile["center_burst_color"] = Color(0.72, 0.96, 1.0, 0.30)
			profile["motif"] = "counter"
		"relief":
			profile["cross_color"] = Color(0.62, 1.0, 0.86, 0.28)
			profile["spokes"] = maxi(spokes, 4)
			profile["spoke_color"] = Color(0.62, 1.0, 0.86, 1.0)
			profile["spoke_alpha"] = 0.15
			profile["spoke_length"] = 24.0 + float(radius) * 3.5
			profile["spoke_distance"] = 18.0 + float(radius) * 4.0
			profile["accent_color"] = Color(0.90, 1.0, 0.54, 1.0)
			profile["accent_alpha"] = 0.13
			profile["center_burst_color"] = Color(0.62, 1.0, 0.86, 0.28)
			profile["motif"] = "relief"
		"sustain":
			profile["cross_color"] = Color(1.0, 0.84, 0.32, 0.28)
			profile["spokes"] = maxi(spokes, 4)
			profile["spoke_color"] = Color(1.0, 0.84, 0.32, 1.0)
			profile["spoke_alpha"] = 0.17
			profile["spoke_length"] = 22.0 + float(radius) * 4.0
			profile["accent_color"] = Color(0.58, 1.0, 0.66, 1.0)
			profile["accent_alpha"] = 0.14
			profile["center_burst_color"] = Color(1.0, 0.84, 0.32, 0.30)
			profile["motif"] = "sustain"
	var combo_tag := str(resonance_profile.get("combo_pressure_tag", ""))
	if combo_tag != "":
		var combo_color := _room_combo_pressure_color(combo_tag)
		var severity := int(resonance_profile.get("combo_pressure_severity", 0))
		profile["spokes"] = maxi(int(profile.get("spokes", 4)), 5 + mini(severity, 3))
		profile["spoke_color"] = combo_color.lerp(profile.get("spoke_color", combo_color), 0.32)
		profile["spoke_alpha"] = maxf(float(profile.get("spoke_alpha", 0.16)), 0.19 + float(mini(severity, 3)) * 0.012)
		profile["cross_color"] = Color(combo_color.r, combo_color.g, combo_color.b, 0.26 + float(mini(severity, 3)) * 0.025)
		profile["accent_color"] = combo_color
		profile["accent_alpha"] = maxf(float(profile.get("accent_alpha", 0.10)), 0.16)
		profile["center_burst_color"] = Color(combo_color.r, combo_color.g, combo_color.b, 0.32)
		profile["motif"] = combo_tag
	var elite_pressure := int(resonance_profile.get("elite_pressure", 0))
	var elite_trait_name := str(resonance_profile.get("elite_trait", ""))
	if elite_pressure > 0 and elite_trait_name != "":
		var elite_color := elite_trait_color(elite_trait_name)
		profile["spokes"] = maxi(int(profile.get("spokes", 4)), 6 + mini(elite_pressure, 2))
		profile["spoke_color"] = elite_color.lerp(profile.get("spoke_color", elite_color), 0.35)
		profile["spoke_alpha"] = maxf(float(profile.get("spoke_alpha", 0.16)), 0.22)
		profile["cross_color"] = Color(elite_color.r, elite_color.g, elite_color.b, 0.30)
		profile["accent_color"] = elite_color
		profile["accent_alpha"] = maxf(float(profile.get("accent_alpha", 0.10)), 0.18)
		profile["center_burst_color"] = Color(elite_color.r, elite_color.g, elite_color.b, 0.36)
	var tactical_tag := str(resonance_profile.get("tactical_tag", ""))
	if tactical_tag != "":
		var tactical_color := _item_tactical_pressure_color(tactical_tag)
		var tactical_accent := _item_tactical_pressure_accent(tactical_tag)
		var tactical_pressure := int(resonance_profile.get("tactical_pressure", 1))
		profile["spokes"] = maxi(int(profile.get("spokes", 4)), 5 + mini(tactical_pressure, 3))
		profile["spoke_color"] = tactical_color.lerp(profile.get("spoke_color", tactical_color), 0.30)
		profile["spoke_alpha"] = maxf(float(profile.get("spoke_alpha", 0.16)), 0.20 + float(mini(tactical_pressure, 3)) * 0.015)
		profile["cross_color"] = Color(tactical_color.r, tactical_color.g, tactical_color.b, 0.30 + float(mini(tactical_pressure, 3)) * 0.02)
		profile["accent_color"] = tactical_accent
		profile["accent_alpha"] = maxf(float(profile.get("accent_alpha", 0.10)), 0.17 + float(mini(tactical_pressure, 3)) * 0.015)
		profile["accent_width"] = maxf(float(profile.get("accent_width", 3.0)), 3.6)
		profile["center_burst_color"] = Color(tactical_color.r, tactical_color.g, tactical_color.b, 0.34)
		profile["motif"] = tactical_tag
	return profile


static func item_pickup_resonance_marker_profile(item_type: String, family: String, resonance_profile: Dictionary) -> Dictionary:
	if item_type == "" or family == "" or resonance_profile.is_empty():
		return {}
	var resonance_visual := item_pickup_resonance_visual_profile(item_type, family, resonance_profile)
	var color: Color = resonance_visual.get("spoke_color", item_color(item_type, 1.0))
	var accent: Color = resonance_visual.get("accent_color", Color(1.0, 0.90, 0.42, 1.0))
	var spokes := maxi(int(resonance_visual.get("spokes", 4)), 1)
	var pressure := mini(spokes, 8)
	var label := _item_pickup_resonance_marker_text(family, resonance_profile)
	return {
		"active": true,
		"text": label,
		"color": Color(color.r, color.g, color.b, 0.68),
		"accent": Color(accent.r, accent.g, accent.b, 0.54),
		"back_color": Color(0.018, 0.020, 0.018, 0.58),
		"text_color": Color(accent.r, accent.g, accent.b, 0.96),
		"position": Vector2(-39, 4),
		"size": Vector2(28, 10),
		"font_size": 5 if label.length() > 3 else 6,
		"bar_width": 22.0 + float(mini(pressure, 6)) * 2.0,
		"tick_count": maxi(1, mini(pressure - 2, 5)),
		"floor_alpha": 0.055 + float(mini(pressure, 6)) * 0.010,
		"body_marks": _item_pickup_resonance_body_marks(color, accent, family, pressure),
		"floor_marks": _item_pickup_resonance_floor_marks(color, accent, family, pressure),
	}


static func _item_pickup_resonance_marker_text(family: String, resonance_profile: Dictionary) -> String:
	var tactical_tag := str(resonance_profile.get("tactical_tag", ""))
	match tactical_tag:
		"combo":
			return "CMB"
		"line":
			return "LIN"
		"shadow":
			return "SHD"
	if int(resonance_profile.get("elite_pressure", 0)) > 0:
		return "ELT"
	var combo_tag := str(resonance_profile.get("combo_pressure_tag", ""))
	var combo_abbrev := _room_combo_pressure_abbrev(combo_tag)
	if combo_abbrev != "":
		return combo_abbrev
	if int(resonance_profile.get("arc", 0)) > 0:
		return "ARC"
	if int(resonance_profile.get("edge", 0)) > 0:
		return "EDG"
	if int(resonance_profile.get("barrier", 0)) > 0:
		return "BR"
	match family:
		"tempo":
			return "GO"
		"counter":
			return "ANS"
		"relief":
			return "SAFE"
		"sustain":
			return "HP"
	return "USE"


static func _item_pickup_resonance_body_marks(color: Color, accent: Color, family: String, pressure: int) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var width := 18.0 + float(mini(pressure, 5)) * 2.0
	match family:
		"tempo":
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.5, -16), Vector2(width, 3), color, 0.48, -0.24))
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.36, -11), Vector2(width * 0.72, 2), accent, 0.36, 0.24))
		"counter":
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.5, -15), Vector2(width, 3), color, 0.44))
			marks.append(_item_pickup_resonance_mark(Vector2(-2, -23), Vector2(4, 20), accent, 0.34))
		"relief":
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.5, -14), Vector2(width, 3), color, 0.40, 0.16))
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.42, -8), Vector2(width * 0.84, 2), accent, 0.30, -0.16))
		"sustain":
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.5, -15), Vector2(width, 4), color, 0.42))
			marks.append(_item_pickup_resonance_mark(Vector2(-3, -21), Vector2(6, 18), accent, 0.30))
		_:
			marks.append(_item_pickup_resonance_mark(Vector2(-width * 0.5, -14), Vector2(width, 3), color, 0.38))
	return marks


static func _item_pickup_resonance_floor_marks(color: Color, accent: Color, family: String, pressure: int) -> Array[Dictionary]:
	var reach := 22.0 + float(mini(pressure, 6)) * 3.0
	var marks: Array[Dictionary] = [
		_item_pickup_resonance_mark(Vector2(-reach * 0.5, -30), Vector2(reach, 3), color, 0.72, 0.0),
	]
	match family:
		"counter":
			marks.append(_item_pickup_resonance_mark(Vector2(-2, -38), Vector2(4, 20), accent, 0.54))
		"tempo":
			marks.append(_item_pickup_resonance_mark(Vector2(-reach * 0.38, -37), Vector2(reach * 0.76, 3), accent, 0.48, -0.30))
		"relief":
			marks.append(_item_pickup_resonance_mark(Vector2(-reach * 0.42, -23), Vector2(reach * 0.84, 3), accent, 0.42, 0.22))
		"sustain":
			marks.append(_item_pickup_resonance_mark(Vector2(-3, -39), Vector2(6, 22), accent, 0.42))
	return marks


static func _item_pickup_resonance_mark(position: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"position": position,
		"offset": position,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func _item_tactical_pressure_color(tactical_tag: String) -> Color:
	match tactical_tag:
		"combo":
			return Color(1.0, 0.82, 0.28, 1.0)
		"line":
			return Color(0.58, 0.96, 1.0, 1.0)
		"shadow":
			return Color(0.82, 0.68, 1.0, 1.0)
	return Color(0.72, 1.0, 0.86, 1.0)


static func _item_tactical_pressure_accent(tactical_tag: String) -> Color:
	match tactical_tag:
		"combo":
			return Color(0.62, 1.0, 0.88, 1.0)
		"line":
			return Color(1.0, 0.88, 0.34, 1.0)
		"shadow":
			return Color(0.62, 1.0, 0.90, 1.0)
	return Color(1.0, 0.90, 0.42, 1.0)


static func start_cache_marker_profile(item_type: String, index: int, total: int) -> Dictionary:
	var base_color := item_color(item_type, 1.0)
	var kit_alpha := 0.18 if total <= 1 else 0.22
	return {
		"color": base_color,
		"accent": Color(1.0, 0.92, 0.44, 1.0) if total <= 1 else Color(0.62, 1.0, 0.90, 1.0),
		"floor_alpha": kit_alpha,
		"rail_alpha": 0.15 + float(mini(total, 3)) * 0.025,
		"core_alpha": 0.72,
		"bar_width": 34.0 if total <= 1 else 38.0,
		"tick_count": maxi(total, 1),
		"tick_index": maxi(index, 0),
	}


static func route_chalk_mark_profile() -> Dictionary:
	return {
		"origin_color": Color(0.90, 1.0, 0.54, 0.58),
		"cross_color": Color(0.92, 1.0, 0.58, 0.34),
		"route_line": Color(0.90, 1.0, 0.54, 0.18),
		"exit_line": Color(1.0, 0.88, 0.30, 0.25),
		"gate_line": Color(1.0, 0.82, 0.28, 0.20),
		"boss_line": Color(1.0, 0.70, 0.24, 0.24),
		"combo_line": Color(1.0, 0.78, 0.24, 0.24),
		"wind_line": Color(0.62, 1.0, 0.88, 0.22),
		"prism_line": Color(0.78, 1.0, 1.0, 0.26),
		"line_width": 3.0,
		"gate_line_width": 4.2,
		"boss_line_width": 4.8,
		"combo_line_width": 4.4,
		"wind_line_width": 4.0,
		"prism_line_width": 4.6,
		"edge_burst_alpha": 0.18,
		"exit_burst_alpha": 0.25,
	}


static func cracked_floor_visual_profile() -> Dictionary:
	return {
		"base_position": Vector2(-13.0, -13.0),
		"base_size": Vector2(26.0, 26.0),
		"base_color": Color(1.0, 0.18, 0.10, 0.18),
		"slash_marks": [
			{
				"position": Vector2(-11.0, -2.0),
				"size": Vector2(22.0, 4.0),
				"rotation": 0.58,
				"color": Color(1.0, 0.30, 0.14, 0.64),
			},
			{
				"position": Vector2(-8.0, 4.0),
				"size": Vector2(16.0, 3.0),
				"rotation": -0.42,
				"color": Color(1.0, 0.56, 0.20, 0.44),
			},
			{
				"position": Vector2(-2.0, -12.0),
				"size": Vector2(4.0, 24.0),
				"rotation": 0.22,
				"color": Color(1.0, 0.82, 0.30, 0.18),
			},
		],
		"alpha_min": 0.35,
		"alpha_range": 0.55,
		"scale_base": 0.92,
		"scale_range": 0.12,
		"flash_scale": 1.08,
		"flash_modulate": Color(1.0, 1.0, 1.0, 0.98),
	}


static func burning_floor_visual_profile() -> Dictionary:
	return {
		"base_position": Vector2(-12.0, -12.0),
		"base_size": Vector2(24.0, 24.0),
		"base_color": Color(1.0, 0.18, 0.06, 0.26),
		"flame_marks": [
			{
				"position": Vector2(-9.0, -4.0),
				"size": Vector2(18.0, 7.0),
				"rotation": 0.28,
				"color": Color(1.0, 0.42, 0.10, 0.72),
			},
			{
				"position": Vector2(-5.0, 4.0),
				"size": Vector2(12.0, 4.0),
				"rotation": -0.42,
				"color": Color(1.0, 0.78, 0.20, 0.46),
			},
			{
				"position": Vector2(-2.0, -10.0),
				"size": Vector2(5.0, 22.0),
				"rotation": 0.08,
				"color": Color(1.0, 0.92, 0.34, 0.18),
			},
		],
		"alpha_min": 0.32,
		"alpha_range": 0.58,
		"scale_base": 0.88,
		"scale_range": 0.16,
		"pulse_amount": 0.04,
		"pulse_speed": 0.018,
		"flash_scale": 1.12,
		"flash_modulate": Color(1.0, 1.0, 1.0, 1.0),
	}


static func miasma_cell_visual_profile() -> Dictionary:
	return {
		"base_position": Vector2(-13.0, -13.0),
		"base_size": Vector2(26.0, 26.0),
		"base_color": Color(0.42, 1.0, 0.36, 0.16),
		"haze_marks": [
			{
				"position": Vector2(-13.0, -4.0),
				"size": Vector2(26.0, 5.0),
				"rotation": 0.16,
				"color": Color(0.68, 1.0, 0.48, 0.58),
			},
			{
				"position": Vector2(-10.0, 5.0),
				"size": Vector2(20.0, 4.0),
				"rotation": -0.20,
				"color": Color(0.36, 0.82, 0.30, 0.44),
			},
			{
				"position": Vector2(-3.0, -14.0),
				"size": Vector2(6.0, 28.0),
				"rotation": 0.0,
				"color": Color(0.92, 1.0, 0.48, 0.20),
			},
		],
		"alpha_min": 0.24,
		"alpha_range": 0.52,
		"scale_base": 0.90,
		"scale_range": 0.13,
		"pulse_amount": 0.045,
		"pulse_speed": 0.017,
		"flash_scale": 1.18,
		"flash_modulate": Color(1.0, 1.0, 1.0, 1.0),
	}


static func snare_cell_visual_profile() -> Dictionary:
	return {
		"base_position": Vector2(-12.0, -12.0),
		"base_size": Vector2(24.0, 24.0),
		"base_color": Color(0.46, 0.80, 1.0, 0.18),
		"wire_marks": [
			{
				"position": Vector2(-12.0, -2.0),
				"size": Vector2(24.0, 4.0),
				"rotation": 0.44,
				"color": Color(0.68, 0.94, 1.0, 0.64),
			},
			{
				"position": Vector2(-12.0, -2.0),
				"size": Vector2(24.0, 4.0),
				"rotation": -0.44,
				"color": Color(0.90, 0.98, 1.0, 0.42),
			},
			{
				"position": Vector2(-2.0, -12.0),
				"size": Vector2(4.0, 24.0),
				"rotation": 0.0,
				"color": Color(0.58, 0.90, 1.0, 0.18),
			},
		],
		"alpha_min": 0.30,
		"alpha_range": 0.55,
		"scale_base": 0.90,
		"scale_range": 0.12,
		"pulse_amount": 0.035,
		"pulse_speed": 0.020,
		"flash_scale": 1.12,
		"flash_modulate": Color(1.0, 1.0, 1.0, 1.0),
	}


static func shock_cell_visual_profile() -> Dictionary:
	return {
		"base_position": Vector2(-12.0, -12.0),
		"base_size": Vector2(24.0, 24.0),
		"base_color": Color(0.42, 0.92, 1.0, 0.18),
		"arc_marks": [
			{
				"position": Vector2(-13.0, -2.0),
				"size": Vector2(26.0, 4.0),
				"rotation": 0.18,
				"color": Color(0.72, 1.0, 1.0, 0.62),
			},
			{
				"position": Vector2(-2.0, -13.0),
				"size": Vector2(4.0, 26.0),
				"rotation": -0.22,
				"color": Color(0.48, 0.90, 1.0, 0.48),
			},
			{
				"position": Vector2(-10.0, 6.0),
				"size": Vector2(20.0, 3.0),
				"rotation": -0.36,
				"color": Color(0.92, 1.0, 0.48, 0.24),
			},
		],
		"alpha_min": 0.28,
		"alpha_range": 0.58,
		"scale_base": 0.88,
		"scale_range": 0.14,
		"pulse_amount": 0.06,
		"pulse_speed": 0.030,
		"flash_scale": 1.16,
		"flash_modulate": Color(1.0, 1.0, 1.0, 1.0),
	}


static func item_activation_wave_profile(item_type: String, radius: int) -> Dictionary:
	var base_radius := maxi(radius, 1)
	var profile := {
		"radius": base_radius,
		"cross_radius": base_radius,
		"center_color": item_color(item_type, 0.58),
		"cross_color": item_color(item_type, 0.34),
		"cell_color": item_color(item_type, 0.20),
		"outer_cell_color": item_color(item_type, 0.14),
		"line_color": item_color(item_type, 0.18),
		"line_width": 4.0,
		"stop_on_wall": true,
		"diagonal_color": Color(0.62, 1.0, 0.86, 0.14),
		"diagonal_marks": false,
		"diagonal_slashes": false,
		"diagonal_slash_color": item_color(item_type, 0.34),
		"cardinal_slashes": false,
		"slash_color": item_color(item_type, 0.42),
		"slash_reach": 1,
		"slash_alpha_step": 0.0,
		"afterimage_color": Color(0, 0, 0, 0),
		"mark_color": item_color(item_type, 1.0),
		"mark_alpha_scale": 0.0,
		"mark_size": Vector2(20, 4),
		"mark_offset": Vector2(-10, -2),
	}
	match item_type:
		"tempo_sigil":
			profile["radius"] = 1
			profile["cross_radius"] = 1
			profile["center_color"] = Color(1.0, 0.76, 0.24, 0.58)
			profile["cross_color"] = Color(1.0, 0.78, 0.24, 0.34)
			profile["cell_color"] = Color(1.0, 0.76, 0.24, 0.22)
			profile["line_color"] = Color(1.0, 0.62, 0.20, 0.26)
			profile["line_width"] = 4.0
			profile["diagonal_color"] = Color(1.0, 0.92, 0.48, 0.10)
		"combo_orb":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(1.0, 0.78, 0.24, 0.64)
			profile["cross_color"] = Color(1.0, 0.88, 0.34, 0.40)
			profile["cell_color"] = Color(1.0, 0.78, 0.24, 0.20)
			profile["outer_cell_color"] = Color(0.70, 1.0, 0.86, 0.16)
			profile["line_color"] = Color(1.0, 0.78, 0.24, 0.22)
			profile["line_width"] = 4.6
			profile["diagonal_color"] = Color(0.70, 1.0, 0.86, 0.13)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.88, 0.34, 0.30)
			profile["cardinal_slashes"] = true
			profile["slash_reach"] = 2
			profile["slash_color"] = Color(1.0, 0.82, 0.28, 0.48)
			profile["slash_alpha_step"] = 0.10
		"echo_mark":
			profile["radius"] = base_radius
			profile["cross_radius"] = 2
			profile["center_color"] = Color(0.42, 1.0, 0.84, 0.60)
			profile["cross_color"] = Color(0.42, 1.0, 0.84, 0.36)
			profile["cell_color"] = Color(0.42, 1.0, 0.84, 0.20)
			profile["outer_cell_color"] = Color(0.82, 0.70, 1.0, 0.13)
			profile["line_color"] = Color(0.42, 1.0, 0.84, 0.18)
			profile["line_width"] = 3.8
			profile["diagonal_color"] = Color(0.82, 0.70, 1.0, 0.12)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(0.42, 1.0, 0.84, 0.34)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.42, 1.0, 0.84, 0.42)
			profile["slash_reach"] = 2
			profile["slash_alpha_step"] = 0.06
			profile["afterimage_color"] = Color(0.42, 1.0, 0.84, 0.22)
		"war_standard":
			profile["radius"] = base_radius
			profile["cross_radius"] = 2
			profile["center_color"] = Color(1.0, 0.78, 0.24, 0.62)
			profile["cross_color"] = Color(1.0, 0.86, 0.36, 0.38)
			profile["cell_color"] = Color(1.0, 0.76, 0.24, 0.17)
			profile["outer_cell_color"] = Color(1.0, 0.76, 0.24, 0.24)
			profile["line_color"] = Color(1.0, 0.74, 0.24, 0.20)
			profile["line_width"] = 4.0
			profile["stop_on_wall"] = false
			profile["diagonal_color"] = Color(0.64, 1.0, 0.86, 0.14)
		"bastion_chisel":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(1.0, 0.70, 0.24, 0.66)
			profile["cross_color"] = Color(1.0, 0.82, 0.34, 0.38)
			profile["cell_color"] = Color(1.0, 0.70, 0.24, 0.24)
			profile["outer_cell_color"] = Color(1.0, 0.70, 0.24, 0.15)
			profile["line_color"] = Color(1.0, 0.70, 0.24, 0.18)
			profile["line_width"] = 5.0
			profile["mark_color"] = Color(1.0, 0.82, 0.34, 1.0)
			profile["mark_alpha_scale"] = 0.62
			profile["diagonal_marks"] = true
			profile["diagonal_color"] = Color(0.62, 1.0, 0.86, 0.15)
			profile["diagonal_mark_color"] = Color(0.62, 1.0, 0.86, 1.0)
			profile["diagonal_mark_alpha"] = 0.08
		"sunder_glyph":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(1.0, 0.34, 0.18, 0.62)
			profile["cross_color"] = Color(1.0, 0.34, 0.18, 0.38)
			profile["cell_color"] = Color(1.0, 0.34, 0.18, 0.20)
			profile["outer_cell_color"] = Color(1.0, 0.34, 0.18, 0.20)
			profile["line_color"] = Color(1.0, 0.34, 0.18, 0.16)
			profile["line_width"] = 4.0
			profile["diagonal_color"] = Color(1.0, 0.72, 0.30, 0.14)
		"guard_lantern":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(0.62, 1.0, 0.90, 0.62)
			profile["cross_color"] = Color(0.62, 1.0, 0.90, 0.36)
			profile["cell_color"] = Color(0.62, 1.0, 0.90, 0.20)
			profile["outer_cell_color"] = Color(1.0, 0.88, 0.34, 0.12)
			profile["line_color"] = Color(0.62, 1.0, 0.90, 0.22)
			profile["line_width"] = 5.0
			profile["diagonal_color"] = Color(1.0, 0.88, 0.34, 0.12)
			profile["mark_color"] = Color(1.0, 0.88, 0.34, 1.0)
			profile["mark_alpha_scale"] = 0.50
			profile["mark_size"] = Vector2(18, 4)
			profile["mark_offset"] = Vector2(-9, 8)
		"mender_bell":
			profile["radius"] = base_radius
			profile["cross_radius"] = 2
			profile["center_color"] = Color(0.58, 1.0, 0.66, 0.62)
			profile["cross_color"] = Color(0.72, 1.0, 0.76, 0.38)
			profile["cell_color"] = Color(0.58, 1.0, 0.66, 0.15)
			profile["outer_cell_color"] = Color(0.58, 1.0, 0.66, 0.22)
			profile["line_color"] = Color(0.58, 1.0, 0.66, 0.14)
			profile["line_width"] = 4.0
			profile["diagonal_range"] = 2
			profile["diagonal_color"] = Color(0.82, 1.0, 0.72, 0.12)
			profile["diagonal_marks"] = true
			profile["diagonal_mark_color"] = Color(0.72, 1.0, 0.76, 1.0)
			profile["diagonal_mark_alpha"] = 0.055
			profile["mark_color"] = Color(0.72, 1.0, 0.76, 1.0)
			profile["mark_alpha_scale"] = 0.36
			profile["mark_size"] = Vector2(18, 3)
			profile["mark_offset"] = Vector2(-9, 9)
		"anchor_charm":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(0.62, 1.0, 0.90, 0.62)
			profile["cross_color"] = Color(0.62, 1.0, 0.90, 0.38)
			profile["cell_color"] = Color(0.62, 1.0, 0.90, 0.18)
			profile["outer_cell_color"] = Color(1.0, 0.78, 0.30, 0.16)
			profile["line_color"] = Color(0.62, 1.0, 0.90, 0.28)
			profile["line_width"] = 5.4
			profile["diagonal_color"] = Color(1.0, 0.78, 0.30, 0.13)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.82, 0.34, 0.36)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.62, 1.0, 0.90, 0.48)
			profile["slash_reach"] = 2
			profile["slash_alpha_step"] = 0.05
			profile["mark_color"] = Color(1.0, 0.84, 0.34, 1.0)
			profile["mark_alpha_scale"] = 0.42
			profile["mark_size"] = Vector2(20, 4)
			profile["mark_offset"] = Vector2(-10, -2)
			profile["afterimage_color"] = Color(0.62, 1.0, 0.90, 0.24)
		"lance_charm":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.68, 1.0, 0.90, 0.56)
			profile["cross_color"] = Color(1.0, 0.82, 0.30, 0.34)
			profile["cell_color"] = Color(0.68, 1.0, 0.90, 0.16)
			profile["outer_cell_color"] = Color(0.68, 1.0, 0.90, 0.24)
			profile["line_color"] = Color(1.0, 0.82, 0.30, 0.16)
			profile["line_width"] = 3.8
			profile["diagonal_color"] = Color(0.68, 1.0, 0.90, 0.10)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.68, 1.0, 0.90, 0.46)
			profile["slash_reach"] = 2
			profile["slash_alpha_step"] = 0.05
			profile["mark_color"] = Color(1.0, 0.82, 0.30, 1.0)
			profile["mark_alpha_scale"] = 0.36
			profile["mark_size"] = Vector2(18, 3)
			profile["mark_offset"] = Vector2(-9, -1)
			profile["afterimage_color"] = Color(0.68, 1.0, 0.90, 0.24)
		"line_sigil":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(1.0, 0.86, 0.30, 0.58)
			profile["cross_color"] = Color(0.68, 1.0, 0.90, 0.34)
			profile["cell_color"] = Color(1.0, 0.82, 0.28, 0.17)
			profile["outer_cell_color"] = Color(1.0, 0.82, 0.28, 0.26)
			profile["line_color"] = Color(1.0, 0.84, 0.30, 0.26)
			profile["line_width"] = 4.8
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.68, 1.0, 0.90, 0.48)
			profile["slash_reach"] = 2
			profile["slash_alpha_step"] = 0.05
			profile["afterimage_color"] = Color(1.0, 0.86, 0.30, 0.22)
		"rail_spike":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.58, 0.96, 1.0, 0.58)
			profile["cross_color"] = Color(1.0, 0.84, 0.30, 0.34)
			profile["cell_color"] = Color(0.58, 0.96, 1.0, 0.18)
			profile["outer_cell_color"] = Color(0.58, 0.96, 1.0, 0.28)
			profile["line_color"] = Color(0.58, 0.96, 1.0, 0.30)
			profile["line_width"] = 5.2
			profile["mark_color"] = Color(1.0, 0.84, 0.30, 1.0)
			profile["mark_alpha_scale"] = 0.34
			profile["mark_size"] = Vector2(18, 3)
			profile["mark_offset"] = Vector2(-9, -2)
			profile["afterimage_color"] = Color(0.58, 0.96, 1.0, 0.22)
		"vault_emblem":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.64, 1.0, 0.86, 0.60)
			profile["cross_color"] = Color(0.64, 1.0, 0.86, 0.36)
			profile["cell_color"] = Color(0.64, 1.0, 0.86, 0.18)
			profile["outer_cell_color"] = Color(0.64, 1.0, 0.86, 0.24)
			profile["line_color"] = Color(0.64, 1.0, 0.86, 0.24)
			profile["line_width"] = 4.2
			profile["diagonal_color"] = Color(1.0, 0.84, 0.30, 0.12)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(0.64, 1.0, 0.86, 0.32)
			profile["afterimage_color"] = Color(0.64, 1.0, 0.86, 0.24)
		"sweep_seal":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(1.0, 0.90, 0.34, 0.60)
			profile["cross_color"] = Color(1.0, 0.86, 0.30, 0.36)
			profile["cell_color"] = Color(1.0, 0.90, 0.34, 0.18)
			profile["outer_cell_color"] = Color(0.70, 1.0, 0.86, 0.14)
			profile["line_color"] = Color(1.0, 0.86, 0.30, 0.18)
			profile["line_width"] = 4.0
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.90, 0.34, 0.38)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.70, 1.0, 0.86, 0.46)
			profile["slash_reach"] = 1
			profile["slash_alpha_step"] = 0.04
			profile["afterimage_color"] = Color(1.0, 0.90, 0.34, 0.24)
		"mirage_fan":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.66, 1.0, 0.92, 0.56)
			profile["cross_color"] = Color(0.66, 1.0, 0.92, 0.34)
			profile["cell_color"] = Color(0.66, 1.0, 0.92, 0.12)
			profile["outer_cell_color"] = Color(0.66, 1.0, 0.92, 0.12)
			profile["line_color"] = Color(0.66, 1.0, 0.92, 0.16)
			profile["line_width"] = 3.0
			profile["diagonal_color"] = Color(0.66, 1.0, 0.92, 0.10)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.66, 1.0, 0.92, 0.48)
			profile["slash_reach"] = 1
			profile["slash_alpha_step"] = 0.055
			profile["afterimage_color"] = Color(0.66, 1.0, 0.92, 0.24)
		"shadow_sash":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.84, 0.66, 1.0, 0.58)
			profile["cross_color"] = Color(1.0, 0.86, 0.34, 0.34)
			profile["cell_color"] = Color(0.84, 0.66, 1.0, 0.14)
			profile["outer_cell_color"] = Color(0.84, 0.66, 1.0, 0.14)
			profile["line_color"] = Color(0.84, 0.66, 1.0, 0.18)
			profile["line_width"] = 3.5
			profile["diagonal_color"] = Color(1.0, 0.86, 0.34, 0.10)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(1.0, 0.86, 0.34, 0.36)
			profile["slash_reach"] = 2
			profile["slash_alpha_step"] = 0.04
			profile["afterimage_color"] = Color(0.84, 0.66, 1.0, 0.24)
		"wind_pin":
			profile["radius"] = base_radius
			profile["cross_radius"] = 1
			profile["center_color"] = Color(0.58, 1.0, 0.96, 0.56)
			profile["cross_color"] = Color(0.58, 1.0, 0.96, 0.36)
			profile["cell_color"] = Color(0.58, 1.0, 0.96, 0.20)
			profile["outer_cell_color"] = Color(0.58, 1.0, 0.96, 0.12)
			profile["line_color"] = Color(0.58, 1.0, 0.96, 0.30)
			profile["line_width"] = 4.6
			profile["diagonal_color"] = Color(0.58, 1.0, 0.96, 0.10)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(0.58, 1.0, 0.96, 0.42)
			profile["afterimage_color"] = Color(0.58, 1.0, 0.96, 0.24)
		"storm_glass":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(0.64, 1.0, 1.0, 0.64)
			profile["cross_color"] = Color(0.64, 1.0, 1.0, 0.40)
			profile["cell_color"] = Color(0.54, 0.96, 1.0, 0.22)
			profile["outer_cell_color"] = Color(1.0, 0.88, 0.34, 0.13)
			profile["line_color"] = Color(0.64, 1.0, 1.0, 0.26)
			profile["line_width"] = 5.0
			profile["diagonal_color"] = Color(1.0, 0.88, 0.34, 0.12)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.92, 0.42, 0.38)
			profile["mark_color"] = Color(1.0, 0.92, 0.42, 1.0)
			profile["mark_alpha_scale"] = 0.42
			profile["mark_size"] = Vector2(22, 3)
			profile["mark_offset"] = Vector2(-11, -1)
			profile["afterimage_color"] = Color(0.64, 1.0, 1.0, 0.22)
		"glass_prism":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(0.72, 1.0, 0.96, 0.66)
			profile["cross_color"] = Color(0.92, 0.78, 1.0, 0.38)
			profile["cell_color"] = Color(0.72, 1.0, 0.96, 0.24)
			profile["outer_cell_color"] = Color(1.0, 0.92, 0.48, 0.13)
			profile["line_color"] = Color(0.72, 1.0, 0.96, 0.26)
			profile["line_width"] = 4.8
			profile["diagonal_color"] = Color(0.92, 0.78, 1.0, 0.14)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.92, 0.48, 0.36)
			profile["mark_color"] = Color(1.0, 0.92, 0.48, 1.0)
			profile["mark_alpha_scale"] = 0.46
			profile["mark_size"] = Vector2(18, 3)
			profile["mark_offset"] = Vector2(-9, -6)
			profile["afterimage_color"] = Color(0.72, 1.0, 0.96, 0.22)
		"lockbreaker_key":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(0.66, 1.0, 1.0, 0.66)
			profile["cross_color"] = Color(0.92, 0.72, 1.0, 0.40)
			profile["cell_color"] = Color(0.66, 1.0, 1.0, 0.22)
			profile["outer_cell_color"] = Color(1.0, 0.90, 0.38, 0.14)
			profile["line_color"] = Color(0.66, 1.0, 1.0, 0.28)
			profile["line_width"] = 4.8
			profile["diagonal_color"] = Color(0.92, 0.72, 1.0, 0.13)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.90, 0.38, 0.34)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(0.66, 1.0, 1.0, 0.40)
			profile["slash_reach"] = 1
			profile["slash_alpha_step"] = 0.045
			profile["mark_color"] = Color(1.0, 0.90, 0.38, 1.0)
			profile["mark_alpha_scale"] = 0.50
			profile["mark_size"] = Vector2(16, 3)
			profile["mark_offset"] = Vector2(-8, 6)
			profile["afterimage_color"] = Color(0.66, 1.0, 1.0, 0.22)
		"rift_clamp":
			profile["radius"] = base_radius
			profile["cross_radius"] = base_radius
			profile["center_color"] = Color(1.0, 0.58, 0.20, 0.66)
			profile["cross_color"] = Color(0.92, 0.72, 1.0, 0.38)
			profile["cell_color"] = Color(1.0, 0.54, 0.18, 0.22)
			profile["outer_cell_color"] = Color(0.92, 0.72, 1.0, 0.12)
			profile["line_color"] = Color(1.0, 0.58, 0.20, 0.26)
			profile["line_width"] = 5.4
			profile["diagonal_color"] = Color(0.92, 0.72, 1.0, 0.13)
			profile["diagonal_slashes"] = true
			profile["diagonal_slash_color"] = Color(1.0, 0.82, 0.28, 0.36)
			profile["cardinal_slashes"] = true
			profile["slash_color"] = Color(1.0, 0.58, 0.20, 0.40)
			profile["slash_reach"] = 1
			profile["slash_alpha_step"] = 0.035
			profile["mark_color"] = Color(1.0, 0.82, 0.28, 1.0)
			profile["mark_alpha_scale"] = 0.48
			profile["mark_size"] = Vector2(22, 4)
			profile["mark_offset"] = Vector2(-11, 7)
			profile["afterimage_color"] = Color(1.0, 0.58, 0.20, 0.22)
	return profile
