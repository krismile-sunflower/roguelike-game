extends RefCounted

const MAX_SLOTS := 3
const MAX_STACK := 3

const CONSUMABLE_DEFS: Dictionary = {
	"potion": {
		"id": "potion",
		"name": "生命药水",
		"short_name": "药水",
		"icon": "item_potion",
		"color": Color(0.95, 0.36, 0.34, 1.0),
		"description": "立刻恢复生命（受药剂祝福加成）。",
	},
	"smoke_bomb": {
		"id": "smoke_bomb",
		"name": "烟雾弹",
		"short_name": "烟雾",
		"icon": "item_smoke_bomb",
		"color": Color(0.68, 0.80, 0.88, 1.0),
		"description": "打破周围敌方瞄准锁定并致盲拖延附近敌人。",
	},
	"frost_vial": {
		"id": "frost_vial",
		"name": "冰霜瓶",
		"short_name": "冰霜",
		"icon": "item_frost_vial",
		"color": Color(0.46, 0.86, 0.98, 1.0),
		"description": "冰缓周围敌人、扑灭灼烧火区并打断部分蓄力。",
	},
	"purity_salt": {
		"id": "purity_salt",
		"name": "净化盐",
		"short_name": "净盐",
		"icon": "item_purity_salt",
		"color": Color(0.58, 0.94, 0.72, 1.0),
		"description": "清除自身燃烧与减速，净化周围毒雾、裂隙与感电地面。",
	},
	"silence_chime": {
		"id": "silence_chime",
		"name": "破咒铃",
		"short_name": "破咒",
		"icon": "item_silence_chime",
		"color": Color(0.98, 0.84, 0.42, 1.0),
		"description": "强力打断周围 3 格内敌方蓄力/召唤/符印意图并造成震荡伤害。",
	},
	"ward_seal": {
		"id": "ward_seal",
		"name": "护佑圣印",
		"short_name": "圣印",
		"icon": "item_ward_seal",
		"color": Color(0.96, 0.80, 0.32, 1.0),
		"description": "立刻获得 1 层伤害屏障，并瞬间刷新格挡冷却。",
	},
	"blade_oil": {
		"id": "blade_oil",
		"name": "余烬磨刀油",
		"short_name": "刃油",
		"icon": "item_blade_oil",
		"color": Color(1.0, 0.60, 0.28, 1.0),
		"description": "获得 2 层刃锋、1 层战意，并立刻拉起连击蓄势。",
	},
}

const PICKUP_NORMALIZE_MAP: Dictionary = {
	"potion": "potion",
	"smoke_bomb": "smoke_bomb",
	"flare": "smoke_bomb",
	"sight_lens": "smoke_bomb",
	"mirror_shard": "smoke_bomb",
	"shadow_sash": "smoke_bomb",
	"mirage_fan": "smoke_bomb",
	"wind_pin": "smoke_bomb",
	"frost_vial": "frost_vial",
	"thaw_charm": "frost_vial",
	"rain_charm": "frost_vial",
	"purity_salt": "purity_salt",
	"antidote_herb": "purity_salt",
	"grounding_rod": "purity_salt",
	"storm_glass": "purity_salt",
	"stone_salve": "purity_salt",
	"rift_clamp": "purity_salt",
	"lantern": "purity_salt",
	"route_chalk": "purity_salt",
	"silence_chime": "silence_chime",
	"parry_bell": "silence_chime",
	"mender_bell": "silence_chime",
	"hex_ward": "silence_chime",
	"oath_lens": "silence_chime",
	"grave_salt": "silence_chime",
	"seal_charm": "silence_chime",
	"hourglass": "silence_chime",
	"clock_key": "silence_chime",
	"lockbreaker_key": "silence_chime",
	"prism_needle": "silence_chime",
	"glass_prism": "silence_chime",
	"aegis_shard": "silence_chime",
	"chain_anchor": "silence_chime",
	"guard_lantern": "silence_chime",
	"shatter_orb": "silence_chime",
	"iron_thorn": "silence_chime",
	"bastion_chisel": "silence_chime",
	"sunder_glyph": "silence_chime",
	"ward_seal": "ward_seal",
	"blade_oil": "blade_oil",
	"keen_whetstone": "blade_oil",
	"sweep_seal": "blade_oil",
	"arc_prism": "blade_oil",
	"tempo_sigil": "blade_oil",
	"combo_orb": "blade_oil",
	"war_standard": "blade_oil",
	"rite_blade": "blade_oil",
	"lance_charm": "blade_oil",
	"line_sigil": "blade_oil",
	"rail_spike": "blade_oil",
	"vault_emblem": "blade_oil",
}


static func create_empty_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for _i in range(MAX_SLOTS):
		slots.append({"id": "", "count": 0})
	return slots


static func normalize_pickup_to_consumable(item_type: String) -> String:
	return str(PICKUP_NORMALIZE_MAP.get(item_type, ""))


static func get_def(item_id: String) -> Dictionary:
	if CONSUMABLE_DEFS.has(item_id):
		var def: Dictionary = CONSUMABLE_DEFS[item_id]
		return def
	return {
		"id": item_id,
		"name": item_id,
		"short_name": item_id,
		"icon": "potion",
		"color": Color(0.85, 0.85, 0.85, 1.0),
		"description": "",
	}


static func can_add(slots: Array[Dictionary], item_id: String) -> bool:
	if not CONSUMABLE_DEFS.has(item_id):
		return false
	for slot in slots:
		var sid := str(slot.get("id", ""))
		var count := int(slot.get("count", 0))
		if sid == item_id and count < MAX_STACK:
			return true
	for slot in slots:
		if str(slot.get("id", "")) == "" or int(slot.get("count", 0)) <= 0:
			return true
	return false


static func add_item(slots: Array[Dictionary], item_id: String, amount: int = 1) -> int:
	if not CONSUMABLE_DEFS.has(item_id) or amount <= 0:
		return 0
	var added := 0
	var remaining := amount
	for slot in slots:
		if remaining <= 0:
			break
		if str(slot.get("id", "")) == item_id:
			var count := int(slot.get("count", 0))
			var space := MAX_STACK - count
			if space > 0:
				var take := mini(space, remaining)
				slot["count"] = count + take
				added += take
				remaining -= take
	for slot in slots:
		if remaining <= 0:
			break
		if str(slot.get("id", "")) == "" or int(slot.get("count", 0)) <= 0:
			var take := mini(MAX_STACK, remaining)
			slot["id"] = item_id
			slot["count"] = take
			added += take
			remaining -= take
	return added


static func consume_slot(slots: Array[Dictionary], slot_index: int) -> String:
	if slot_index < 0 or slot_index >= slots.size():
		return ""
	var slot: Dictionary = slots[slot_index]
	var item_id := str(slot.get("id", ""))
	var count := int(slot.get("count", 0))
	if item_id == "" or count <= 0:
		return ""
	count -= 1
	if count <= 0:
		slot["id"] = ""
		slot["count"] = 0
	else:
		slot["count"] = count
	return item_id
