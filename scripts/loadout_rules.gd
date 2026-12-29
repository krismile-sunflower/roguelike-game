extends RefCounted

const CORE_SKILLS: Array[Dictionary] = [
	{
		"id": "dash",
		"key": "Shift",
		"name": "短冲刺",
		"short_name": "冲刺",
		"icon": "skill_dash",
		"cooldown": 1.40,
		"color": Color(0.45, 0.90, 0.85, 1.0),
		"summary": "向朝向突进最多 2 格；撞敌触发高伤冲刺斩。",
	},
	{
		"id": "guard",
		"key": "F",
		"name": "举盾格挡",
		"short_name": "格挡",
		"icon": "skill_guard",
		"cooldown": 2.35,
		"color": Color(0.95, 0.80, 0.34, 1.0),
		"summary": "举盾 0.72 秒招架攻击，弹反伤害并打断敌方蓄力。",
	},
	{
		"id": "thrust",
		"key": "Q",
		"name": "专注突刺",
		"short_name": "突刺",
		"icon": "skill_thrust",
		"cooldown": 2.15,
		"color": Color(0.58, 0.92, 1.0, 1.0),
		"summary": "直线穿透最多 3 格，克制远程施法与直线威胁。",
	},
	{
		"id": "whirl",
		"key": "E",
		"name": "旋风斩",
		"short_name": "旋风",
		"icon": "skill_whirl",
		"cooldown": 2.80,
		"color": Color(0.98, 0.64, 0.34, 1.0),
		"summary": "横扫周身 8 格敌群，解围清杂并叠加连击。",
	},
]

const TECHNIQUE_SKILLS: Dictionary = {
	"crescent": {
		"id": "crescent",
		"name": "新月斩",
		"short_name": "新月",
		"icon": "skill_crescent",
		"cooldown": 3.05,
		"color": Color(1.0, 0.56, 0.30, 1.0),
		"summary": "前方扇面弧形重斩，命中多个敌人并放大连击威力。",
		"mastery_id": "crescent_mastery",
	},
	"sunder": {
		"id": "sunder",
		"name": "破甲击",
		"short_name": "破甲",
		"icon": "skill_sunder",
		"cooldown": 2.75,
		"color": Color(0.98, 0.76, 0.28, 1.0),
		"summary": "前方 2 格破势重击，震碎护甲并打断重装蓄力。",
		"mastery_id": "sunder_mastery",
	},
	"riposte": {
		"id": "riposte",
		"name": "反手斩",
		"short_name": "反手",
		"icon": "skill_riposte",
		"cooldown": 2.10,
		"color": Color(0.54, 0.94, 0.96, 1.0),
		"summary": "2 格高速迎击，强力反制近身突袭并缩短格挡冷却。",
		"mastery_id": "riposte_mastery",
	},
	"rune_cleave": {
		"id": "rune_cleave",
		"name": "符文斩",
		"short_name": "符文",
		"icon": "skill_rune_cleave",
		"cooldown": 2.55,
		"color": Color(0.82, 0.64, 1.0, 1.0),
		"summary": "斩碎周围符印与火电毒区，震慑并反制施法者。",
		"mastery_id": "rune_cleave_mastery",
	},
	"vault": {
		"id": "vault",
		"name": "跃击",
		"short_name": "跃击",
		"icon": "skill_vault",
		"cooldown": 2.65,
		"color": Color(0.46, 0.90, 0.76, 1.0),
		"summary": "向前跃越落地重劈，直切后排远程敌人并打断瞄准。",
		"mastery_id": "vault_mastery",
	},
	"backstep": {
		"id": "backstep",
		"name": "后撤斩",
		"short_name": "后撤",
		"icon": "skill_backstep",
		"cooldown": 2.45,
		"color": Color(0.56, 0.88, 0.94, 1.0),
		"summary": "挥斩前方同时后撤步，安全拉开身位风筝敌群。",
		"mastery_id": "backstep_mastery",
	},
	"feint": {
		"id": "feint",
		"name": "空步虚晃",
		"short_name": "虚晃",
		"icon": "skill_feint",
		"cooldown": 1.85,
		"color": Color(0.76, 0.96, 0.64, 1.0),
		"summary": "短冷却机动变向斩，快速叠起连击层数与战意。",
		"mastery_id": "feint_mastery",
	},
}

const ARCHETYPES: Array[Dictionary] = [
	{
		"id": "ember_blade",
		"name": "余烬狂刃",
		"subtitle": "连击爆发流",
		"color": Color(0.96, 0.44, 0.28, 1.0),
		"max_hp": 7,
		"attack": 3,
		"step_interval": 0.14,
		"crit_chance": 0.05,
		"barrier": 0,
		"passive_name": "余烬连斩",
		"passive_desc": "第 3 段终结技额外 +1 伤害，并立刻回复 1 层战意。",
		"slot_c": "crescent",
		"slot_v": "sunder",
		"starting_consumables": ["potion", "blade_oil"],
	},
	{
		"id": "iron_warden",
		"name": "铁井铁卫",
		"subtitle": "格挡反制流",
		"color": Color(0.92, 0.76, 0.34, 1.0),
		"max_hp": 10,
		"attack": 2,
		"step_interval": 0.145,
		"crit_chance": 0.0,
		"barrier": 1,
		"passive_name": "铁壁回响",
		"passive_desc": "格挡弹反成功时反击伤害 +1，且所有主动技冷却 -0.4 秒。",
		"slot_c": "riposte",
		"slot_v": "rune_cleave",
		"starting_consumables": ["potion", "ward_seal"],
	},
	{
		"id": "shadow_strider",
		"name": "影步游侠",
		"subtitle": "机动暴击流",
		"color": Color(0.36, 0.88, 0.82, 1.0),
		"max_hp": 8,
		"attack": 2,
		"step_interval": 0.125,
		"crit_chance": 0.15,
		"barrier": 0,
		"passive_name": "影袭弱点",
		"passive_desc": "冲刺或位移战技命中后，下一次近战攻击必定暴击。",
		"slot_c": "vault",
		"slot_v": "backstep",
		"starting_consumables": ["smoke_bomb", "frost_vial"],
	},
]

const MASTERY_TO_SKILL: Dictionary = {
	"crescent_mastery": "crescent",
	"sunder_mastery": "sunder",
	"riposte_mastery": "riposte",
	"rune_cleave_mastery": "rune_cleave",
	"vault_mastery": "vault",
	"backstep_mastery": "backstep",
	"feint_mastery": "feint",
}


static func get_archetypes() -> Array[Dictionary]:
	return ARCHETYPES


static func get_archetype(archetype_id: String) -> Dictionary:
	for entry in ARCHETYPES:
		if str(entry.get("id", "")) == archetype_id:
			return entry
	return ARCHETYPES[0]


static func get_core_skills() -> Array[Dictionary]:
	return CORE_SKILLS


static func get_all_techniques() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for key in TECHNIQUE_SKILLS.keys():
		var entry: Dictionary = TECHNIQUE_SKILLS[key]
		list.append(entry)
	return list


static func get_skill_meta(skill_id: String) -> Dictionary:
	for core in CORE_SKILLS:
		if str(core.get("id", "")) == skill_id:
			return core
	if TECHNIQUE_SKILLS.has(skill_id):
		var tech: Dictionary = TECHNIQUE_SKILLS[skill_id]
		return tech
	return {
		"id": skill_id,
		"name": skill_id,
		"short_name": skill_id,
		"icon": "sword",
		"cooldown": 2.0,
		"color": Color(0.86, 0.86, 0.86, 1.0),
		"summary": "",
	}


static func is_mobility_skill(skill_id: String) -> bool:
	return skill_id == "dash" or skill_id == "vault" or skill_id == "backstep" or skill_id == "feint"


static func is_mastery_relevant(reward_id: String, slot_c: String, slot_v: String) -> bool:
	if not MASTERY_TO_SKILL.has(reward_id):
		return true
	var required_skill := str(MASTERY_TO_SKILL[reward_id])
	return slot_c == required_skill or slot_v == required_skill


static func build_slot_swap_rewards(slot_c: String, slot_v: String) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var slot_c_name := str(get_skill_meta(slot_c).get("name", slot_c))
	var slot_v_name := str(get_skill_meta(slot_v).get("name", slot_v))
	for skill_key in TECHNIQUE_SKILLS.keys():
		var skill_id := str(skill_key)
		if skill_id == slot_c or skill_id == slot_v:
			continue
		var meta: Dictionary = TECHNIQUE_SKILLS[skill_id]
		var skill_name := str(meta.get("name", skill_id))
		var skill_summary := str(meta.get("summary", ""))
		results.append({
			"id": "swap_c_" + skill_id,
			"title": "战技换装 · " + skill_name,
			"description": "将 [C] 槽（" + slot_c_name + "）替换为「" + skill_name + "」，且该战技冷却 -0.25 秒。\n" + skill_summary,
			"type": "swap_skill",
			"target_slot": "c",
			"skill_id": skill_id,
			"cooldown_bonus": 0.25,
		})
		results.append({
			"id": "swap_v_" + skill_id,
			"title": "战技换装 · " + skill_name,
			"description": "将 [V] 槽（" + slot_v_name + "）替换为「" + skill_name + "」，且该战技冷却 -0.25 秒。\n" + skill_summary,
			"type": "swap_skill",
			"target_slot": "v",
			"skill_id": skill_id,
			"cooldown_bonus": 0.25,
		})
	return results
