extends RefCounted

const TILE_PX := 32.0
const STAGE_TILES_W := 110
const STAGE_TILES_H := 20
const STAGE_WIDTH := 3520.0
const STAGE_HEIGHT := 640.0

const STAGES: Array[Dictionary] = [
	{
		"id": "forest",
		"name": "第 1 关 · 枯井林畔",
		"sky": "sky_twilight",
		"far_bg": "far_mountains",
		"mid_bg": "mid_ruins",
		"night_sky": "sky_night",
		"night_far": "far_night_stars",
		"top_tile": "grass_top",
		"body_tile": "dirt",
		"platform_tile": "platform_wood",
		"enemies": ["slime", "bat", "skeleton"],
		"boss_id": "boss_minotaur",
		"boss_name": "米诺陶洛斯",
		"boss_hp": 220,
		"boss_drop": "axe_minos",
		"sky_drops": ["armor_bronze", "wings_icarus"],
		"forge_stock": ["boots_hermes", "armor_bronze", "bow_apollo", "acc_sundial"],
		"hazard": "spikes",
	},
	{
		"id": "mine",
		"name": "第 2 关 · 幽暗井道",
		"sky": "sky_underground",
		"far_bg": "far_caverns",
		"mid_bg": "mid_pillars",
		"top_tile": "mine_top",
		"body_tile": "mine_body",
		"platform_tile": "platform_wood",
		"enemies": ["slime", "skeleton", "brute"],
		"boss_id": "boss_medusa",
		"boss_name": "美杜莎",
		"boss_hp": 300,
		"boss_drop": "staff_medusa",
		"sky_drops": ["wings_icarus", "armor_gorgon"],
		"forge_stock": ["wings_icarus", "armor_gorgon", "staff_zeus", "acc_aegis"],
		"hazard": "spikes",
	},
	{
		"id": "crystal",
		"name": "第 3 关 · 晶辉深窟",
		"sky": "sky_underground",
		"far_bg": "far_caverns",
		"mid_bg": "mid_ruins",
		"top_tile": "crystal_top",
		"body_tile": "crystal_body",
		"platform_tile": "platform_stone",
		"enemies": ["bat", "cultist", "slime"],
		"boss_id": "boss_hydra",
		"boss_name": "九头蛇海德拉",
		"boss_hp": 390,
		"boss_drop": "bow_hydra",
		"sky_drops": ["staff_zeus", "acc_aegis"],
		"forge_stock": ["wings_icarus", "staff_zeus", "armor_gorgon", "acc_sundial"],
		"hazard": "spikes",
	},
	{
		"id": "ruins",
		"name": "第 4 关 · 余烬遗迹",
		"sky": "sky_molten",
		"far_bg": "far_caverns",
		"mid_bg": "mid_pillars",
		"top_tile": "brick_top",
		"body_tile": "brick_body",
		"platform_tile": "platform_stone",
		"enemies": ["skeleton", "cultist", "brute"],
		"boss_id": "boss_cerberus",
		"boss_name": "刻耳柏洛斯",
		"boss_hp": 480,
		"boss_drop": "armor_cerberus",
		"sky_drops": ["bow_apollo", "acc_aegis"],
		"forge_stock": ["wings_icarus", "bow_apollo", "armor_cerberus", "acc_aegis"],
		"hazard": "lava",
	},
	{
		"id": "molten",
		"name": "第 5 关 · 井底炉心",
		"sky": "sky_molten",
		"far_bg": "far_mountains",
		"mid_bg": "mid_pillars",
		"top_tile": "molten_top",
		"body_tile": "molten_body",
		"platform_tile": "platform_stone",
		"enemies": ["bat", "cultist", "brute"],
		"boss_id": "boss_hades",
		"boss_name": "冥王哈迪斯",
		"boss_hp": 620,
		"boss_drop": "bident_hades",
		"sky_drops": ["staff_zeus", "acc_sundial"],
		"forge_stock": ["wings_icarus", "staff_zeus", "armor_cerberus", "acc_aegis"],
		"hazard": "lava",
	},
]

const HOTBAR_ITEMS: Array[Dictionary] = [
	{
		"id": "sword",
		"name": "余烬阔剑",
		"icon": "ic_sword",
		"hint": "左键挥砍",
	},
	{
		"id": "staff",
		"name": "星辉法杖",
		"icon": "ic_staff",
		"hint": "左键施法 · 1魔力",
	},
	{
		"id": "bow",
		"name": "焰羽长弓",
		"icon": "ic_bow",
		"hint": "左键射击",
	},
	{
		"id": "potion",
		"name": "生命药水",
		"icon": "ic_potion",
		"hint": "左键 / H 饮用 +40",
	},
	{
		"id": "ward",
		"name": "护佑圣印",
		"icon": "ic_ward",
		"hint": "左键激活护盾",
	},
]

const GEAR_ITEMS: Dictionary = {
	# Starters
	"sword_ember": {
		"id": "sword_ember",
		"name": "余烬阔剑",
		"slot": "melee",
		"rarity": "common",
		"tier": 1,
		"icon": "ic_sword",
		"weapon_tex": "weapon_sword",
		"price": 0,
		"desc": "可靠的起始阔剑",
		"stats": {},
	},
	"staff_star": {
		"id": "staff_star",
		"name": "星辉法杖",
		"slot": "staff",
		"rarity": "common",
		"tier": 1,
		"icon": "ic_staff",
		"weapon_tex": "weapon_staff",
		"price": 0,
		"desc": "消耗魔力发射星辉弹",
		"stats": {},
	},
	"bow_ember": {
		"id": "bow_ember",
		"name": "焰羽长弓",
		"slot": "bow",
		"rarity": "common",
		"tier": 1,
		"icon": "ic_bow",
		"weapon_tex": "weapon_bow",
		"price": 0,
		"desc": "发射炽热羽箭",
		"stats": {},
	},
	# Mythic Melee
	"axe_minos": {
		"id": "axe_minos",
		"name": "米诺斯双刃巨斧",
		"slot": "melee",
		"rarity": "mythic",
		"tier": 3,
		"icon": "ic_axe_minos",
		"weapon_tex": "weapon_axe_minos",
		"price": 75,
		"desc": "180° 阔斩 + 贴地冲击波",
		"stats": {"damage": 34, "range": 94.0, "arc": 180.0},
	},
	"bident_hades": {
		"id": "bident_hades",
		"name": "冥王双叉戟",
		"slot": "melee",
		"rarity": "mythic",
		"tier": 4,
		"icon": "ic_bident_hades",
		"weapon_tex": "weapon_bident_hades",
		"price": 110,
		"desc": "长距突刺 + 双道穿透冥魂枪",
		"stats": {"damage": 40, "range": 98.0, "arc": 115.0},
	},
	# Mythic Staff
	"staff_medusa": {
		"id": "staff_medusa",
		"name": "美杜莎蛇瞳权杖",
		"slot": "staff",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_staff_medusa",
		"weapon_tex": "weapon_staff_medusa",
		"price": 70,
		"desc": "穿透毒弹 · 石化减速",
		"stats": {"pierce": 3, "slow_duration": 1.6},
	},
	"staff_zeus": {
		"id": "staff_zeus",
		"name": "宙斯雷霆权杖",
		"slot": "staff",
		"rarity": "mythic",
		"tier": 4,
		"icon": "ic_staff_zeus",
		"weapon_tex": "weapon_staff_zeus",
		"price": 95,
		"desc": "连锁闪电弹射周围 2 敌",
		"stats": {"chain_count": 2, "speed": 580.0},
	},
	# Mythic Bow
	"bow_apollo": {
		"id": "bow_apollo",
		"name": "阿波罗烈日长弓",
		"slot": "bow",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_bow_apollo",
		"weapon_tex": "weapon_bow_apollo",
		"price": 68,
		"desc": "烈日爆炎箭 · 范围溅射",
		"stats": {"damage": 26, "splash_radius": 68.0},
	},
	"bow_hydra": {
		"id": "bow_hydra",
		"name": "海德拉毒牙连弓",
		"slot": "bow",
		"rarity": "mythic",
		"tier": 4,
		"icon": "ic_bow_hydra",
		"weapon_tex": "weapon_bow_hydra",
		"price": 92,
		"desc": "三连扇形穿透毒箭",
		"stats": {"damage": 18, "pierce": 2, "count": 3},
	},
	# Flight Gear
	"boots_hermes": {
		"id": "boots_hermes",
		"name": "赫尔墨斯飞靴",
		"slot": "flight",
		"rarity": "rare",
		"tier": 2,
		"icon": "ic_boots_hermes",
		"weapon_tex": "",
		"price": 28,
		"desc": "按住空格浮空 1.2s · 移速 +12%",
		"stats": {
			"flight_time": 1.2,
			"lift_vel": -275.0,
			"move_mult": 1.12,
			"can_glide": false,
		},
	},
	"wings_icarus": {
		"id": "wings_icarus",
		"name": "伊卡洛斯之翼",
		"slot": "flight",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_wings_icarus",
		"weapon_tex": "wings_icarus_sheet",
		"price": 56,
		"desc": "飞行 2.2s · 羽翼缓降滑翔",
		"stats": {
			"flight_time": 2.2,
			"lift_vel": -315.0,
			"move_mult": 1.16,
			"can_glide": true,
		},
	},
	"wings_erinys": {
		"id": "wings_erinys",
		"name": "暗夜复仇之翼",
		"slot": "flight",
		"rarity": "mythic",
		"tier": 4,
		"icon": "ic_wings_erinys",
		"weapon_tex": "wings_erinys_sheet",
		"price": 120,
		"desc": "极速飞行 2.8s · 滑翔 · 冲刺CD -25%",
		"stats": {
			"flight_time": 2.8,
			"lift_vel": -350.0,
			"move_mult": 1.22,
			"cd_mult": 0.75,
			"can_glide": true,
		},
	},
	# Armor
	"armor_bronze": {
		"id": "armor_bronze",
		"name": "青铜圣甲",
		"slot": "armor",
		"rarity": "rare",
		"tier": 2,
		"icon": "ic_armor_bronze",
		"weapon_tex": "",
		"price": 36,
		"desc": "最大生命 +25 · 减伤 10%",
		"stats": {
			"hp_bonus": 25,
			"dmg_reduce": 0.10,
		},
	},
	"armor_gorgon": {
		"id": "armor_gorgon",
		"name": "蛇鳞轻甲",
		"slot": "armor",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_armor_gorgon",
		"weapon_tex": "",
		"price": 62,
		"desc": "生命 +35 · 减伤 15% · 暴击 +12%",
		"stats": {
			"hp_bonus": 35,
			"dmg_reduce": 0.15,
			"crit_bonus": 0.12,
		},
	},
	"armor_cerberus": {
		"id": "armor_cerberus",
		"name": "冥铁炎甲",
		"slot": "armor",
		"rarity": "mythic",
		"tier": 4,
		"icon": "ic_armor_cerberus",
		"weapon_tex": "",
		"price": 88,
		"desc": "生命 +50 · 减伤 25% · 灼烧反伤",
		"stats": {
			"hp_bonus": 50,
			"dmg_reduce": 0.25,
			"thorns_dmg": 24,
		},
	},
	# Accessories
	"acc_aegis": {
		"id": "acc_aegis",
		"name": "雅典娜圣盾徽",
		"slot": "accessory",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_acc_aegis",
		"weapon_tex": "",
		"price": 54,
		"desc": "弹反窗口 +0.2s · 弹反回血 +6",
		"stats": {
			"parry_bonus": 0.20,
			"parry_heal": 6,
			"parry_reflect_mult": 2.5,
		},
	},
	"acc_sundial": {
		"id": "acc_sundial",
		"name": "阿波罗日晷",
		"slot": "accessory",
		"rarity": "epic",
		"tier": 3,
		"icon": "ic_acc_sundial",
		"weapon_tex": "",
		"price": 48,
		"desc": "白天伤 +15% · 黑夜暴击 +15%",
		"stats": {
			"day_dmg_mult": 1.15,
			"night_crit_bonus": 0.15,
		},
	},
}

const RELICS: Array[Dictionary] = [
	{
		"id": "double_jump",
		"name": "羽翼靴",
		"icon_key": "ic_dash",
		"desc": "解锁空中二段跳",
	},
	{
		"id": "sword_beam",
		"name": "泰拉之刃",
		"icon_key": "ic_beam",
		"desc": "阔剑挥砍额外释放剑气",
	},
	{
		"id": "vamp_blade",
		"name": "嗜血刻印",
		"icon_key": "ic_sword",
		"desc": "击败敌人回复 8 点生命",
	},
	{
		"id": "titan_heart",
		"name": "生命水晶",
		"icon_key": "t_heart_full",
		"desc": "最大生命 +40 并回复等量生命",
	},
	{
		"id": "star_crystal",
		"name": "魔力之星",
		"icon_key": "t_mana_full",
		"desc": "最大魔力 +2 并回满魔力",
	},
	{
		"id": "ember_ring",
		"name": "余烬指环",
		"icon_key": "ic_whirl",
		"desc": "所有攻击伤害提升 25%",
	},
	{
		"id": "quick_boot",
		"name": "疾风护腿",
		"icon_key": "ic_dash",
		"desc": "移动速度提升 20%",
	},
	{
		"id": "crit_lens",
		"name": "锐利棱镜",
		"icon_key": "ic_beam",
		"desc": "暴击率提升 20%",
	},
	{
		"id": "iron_skin",
		"name": "铁皮药剂",
		"icon_key": "ic_ward",
		"desc": "受到的所有伤害降低 25%",
	},
	{
		"id": "thorns",
		"name": "荆棘护甲",
		"icon_key": "ic_parry",
		"desc": "受击时反伤附近敌人",
	},
	{
		"id": "arrow_pierce",
		"name": "穿透箭簇",
		"icon_key": "ic_bow",
		"desc": "焰羽长弓箭矢可穿透 2 名敌人",
	},
	{
		"id": "quick_cd",
		"name": "时间沙漏",
		"icon_key": "ic_staff",
		"desc": "技能冷却时间缩短 25%",
	},
]

const TEXTURE_PATHS: Dictionary = {
	# Tiles (25)
	"grass_top": "res://assets/art/side/tiles/grass_top.png",
	"dirt": "res://assets/art/side/tiles/dirt.png",
	"grass_decor_0": "res://assets/art/side/tiles/grass_decor_0.png",
	"grass_decor_1": "res://assets/art/side/tiles/grass_decor_1.png",
	"mine_top": "res://assets/art/side/tiles/mine_top.png",
	"mine_body": "res://assets/art/side/tiles/mine_body.png",
	"crystal_top": "res://assets/art/side/tiles/crystal_top.png",
	"crystal_body": "res://assets/art/side/tiles/crystal_body.png",
	"crystal_prop": "res://assets/art/side/tiles/crystal_prop.png",
	"brick_top": "res://assets/art/side/tiles/brick_top.png",
	"brick_body": "res://assets/art/side/tiles/brick_body.png",
	"molten_top": "res://assets/art/side/tiles/molten_top.png",
	"molten_body": "res://assets/art/side/tiles/molten_body.png",
	"lava_sheet": "res://assets/art/side/tiles/lava_sheet.png",
	"platform_wood": "res://assets/art/side/tiles/platform_wood.png",
	"platform_stone": "res://assets/art/side/tiles/platform_stone.png",
	"spikes": "res://assets/art/side/tiles/spikes.png",
	"tree_prop": "res://assets/art/side/tiles/tree_prop.png",
	"pillar_prop": "res://assets/art/side/tiles/pillar_prop.png",
	"torch_wall_sheet": "res://assets/art/side/tiles/torch_wall_sheet.png",
	"campfire_sheet": "res://assets/art/side/tiles/campfire_sheet.png",
	"chest_closed": "res://assets/art/side/tiles/chest_closed.png",
	"chest_open": "res://assets/art/side/tiles/chest_open.png",
	"portal_locked": "res://assets/art/side/tiles/portal_locked.png",
	"portal_open_sheet": "res://assets/art/side/tiles/portal_open_sheet.png",
	# Greek Mythology Props & Sky Chests (4)
	"prop_forge_sheet": "res://assets/art/side/tiles/prop_forge_sheet.png",
	"prop_night_altar_sheet": "res://assets/art/side/tiles/prop_night_altar_sheet.png",
	"chest_sky_closed": "res://assets/art/side/tiles/chest_sky_closed.png",
	"chest_sky_open": "res://assets/art/side/tiles/chest_sky_open.png",
	# Parallax backgrounds (7 + 2 night = 9)
	"sky_twilight": "res://assets/art/side/bg/sky_twilight.png",
	"sky_underground": "res://assets/art/side/bg/sky_underground.png",
	"sky_molten": "res://assets/art/side/bg/sky_molten.png",
	"far_mountains": "res://assets/art/side/bg/far_mountains.png",
	"far_caverns": "res://assets/art/side/bg/far_caverns.png",
	"mid_ruins": "res://assets/art/side/bg/mid_ruins.png",
	"mid_pillars": "res://assets/art/side/bg/mid_pillars.png",
	"sky_night": "res://assets/art/side/bg/sky_night.png",
	"far_night_stars": "res://assets/art/side/bg/far_night_stars.png",
	# Actors (8 + 7 Greek bosses/wisp = 15)
	"hero_sheet": "res://assets/art/side/actors/hero_sheet.png",
	"slime_sheet": "res://assets/art/side/actors/slime_sheet.png",
	"bat_sheet": "res://assets/art/side/actors/bat_sheet.png",
	"skeleton_sheet": "res://assets/art/side/actors/skeleton_sheet.png",
	"cultist_sheet": "res://assets/art/side/actors/cultist_sheet.png",
	"brute_sheet": "res://assets/art/side/actors/brute_sheet.png",
	"boss_slime_sheet": "res://assets/art/side/actors/boss_slime_sheet.png",
	"boss_demon_sheet": "res://assets/art/side/actors/boss_demon_sheet.png",
	"boss_minotaur_sheet": "res://assets/art/side/actors/boss_minotaur_sheet.png",
	"boss_medusa_sheet": "res://assets/art/side/actors/boss_medusa_sheet.png",
	"boss_hydra_sheet": "res://assets/art/side/actors/boss_hydra_sheet.png",
	"boss_cerberus_sheet": "res://assets/art/side/actors/boss_cerberus_sheet.png",
	"boss_hades_sheet": "res://assets/art/side/actors/boss_hades_sheet.png",
	"boss_erinys_sheet": "res://assets/art/side/actors/boss_erinys_sheet.png",
	"night_wisp_sheet": "res://assets/art/side/actors/night_wisp_sheet.png",
	# Weapons, Wings & Projectiles (7 + 8 = 15)
	"weapon_sword": "res://assets/art/side/weapons/weapon_sword.png",
	"weapon_staff": "res://assets/art/side/weapons/weapon_staff.png",
	"weapon_bow": "res://assets/art/side/weapons/weapon_bow.png",
	"proj_sword_beam": "res://assets/art/side/weapons/proj_sword_beam.png",
	"proj_mana_bolt": "res://assets/art/side/weapons/proj_mana_bolt.png",
	"proj_fire_arrow": "res://assets/art/side/weapons/proj_fire_arrow.png",
	"proj_enemy_orb": "res://assets/art/side/weapons/proj_enemy_orb.png",
	"weapon_axe_minos": "res://assets/art/side/weapons/weapon_axe_minos.png",
	"weapon_bident_hades": "res://assets/art/side/weapons/weapon_bident_hades.png",
	"weapon_staff_medusa": "res://assets/art/side/weapons/weapon_staff_medusa.png",
	"weapon_staff_zeus": "res://assets/art/side/weapons/weapon_staff_zeus.png",
	"weapon_bow_apollo": "res://assets/art/side/weapons/weapon_bow_apollo.png",
	"weapon_bow_hydra": "res://assets/art/side/weapons/weapon_bow_hydra.png",
	"wings_icarus_sheet": "res://assets/art/side/weapons/wings_icarus_sheet.png",
	"wings_erinys_sheet": "res://assets/art/side/weapons/wings_erinys_sheet.png",
	# UI & Equipment Icons (25 + 14 = 39)
	"t_slot": "res://assets/art/side/ui/t_slot.png",
	"t_slot_selected": "res://assets/art/side/ui/t_slot_selected.png",
	"t_slot_skill": "res://assets/art/side/ui/t_slot_skill.png",
	"t_panel": "res://assets/art/side/ui/t_panel.png",
	"t_btn": "res://assets/art/side/ui/t_btn.png",
	"t_btn_hover": "res://assets/art/side/ui/t_btn_hover.png",
	"t_btn_primary": "res://assets/art/side/ui/t_btn_primary.png",
	"t_heart_full": "res://assets/art/side/ui/t_heart_full.png",
	"t_heart_half": "res://assets/art/side/ui/t_heart_half.png",
	"t_heart_empty": "res://assets/art/side/ui/t_heart_empty.png",
	"t_mana_full": "res://assets/art/side/ui/t_mana_full.png",
	"t_mana_empty": "res://assets/art/side/ui/t_mana_empty.png",
	"t_coin": "res://assets/art/side/ui/t_coin.png",
	"t_boss_skull": "res://assets/art/side/ui/t_boss_skull.png",
	"t_hero_marker": "res://assets/art/side/ui/t_hero_marker.png",
	"pixel_light_mask": "res://assets/art/side/ui/pixel_light_mask.png",
	"ic_sword": "res://assets/art/side/ui/ic_sword.png",
	"ic_staff": "res://assets/art/side/ui/ic_staff.png",
	"ic_bow": "res://assets/art/side/ui/ic_bow.png",
	"ic_potion": "res://assets/art/side/ui/ic_potion.png",
	"ic_ward": "res://assets/art/side/ui/ic_ward.png",
	"ic_dash": "res://assets/art/side/ui/ic_dash.png",
	"ic_beam": "res://assets/art/side/ui/ic_beam.png",
	"ic_whirl": "res://assets/art/side/ui/ic_whirl.png",
	"ic_parry": "res://assets/art/side/ui/ic_parry.png",
	"ic_axe_minos": "res://assets/art/side/ui/ic_axe_minos.png",
	"ic_bident_hades": "res://assets/art/side/ui/ic_bident_hades.png",
	"ic_staff_medusa": "res://assets/art/side/ui/ic_staff_medusa.png",
	"ic_staff_zeus": "res://assets/art/side/ui/ic_staff_zeus.png",
	"ic_bow_apollo": "res://assets/art/side/ui/ic_bow_apollo.png",
	"ic_bow_hydra": "res://assets/art/side/ui/ic_bow_hydra.png",
	"ic_boots_hermes": "res://assets/art/side/ui/ic_boots_hermes.png",
	"ic_wings_icarus": "res://assets/art/side/ui/ic_wings_icarus.png",
	"ic_wings_erinys": "res://assets/art/side/ui/ic_wings_erinys.png",
	"ic_armor_bronze": "res://assets/art/side/ui/ic_armor_bronze.png",
	"ic_armor_gorgon": "res://assets/art/side/ui/ic_armor_gorgon.png",
	"ic_armor_cerberus": "res://assets/art/side/ui/ic_armor_cerberus.png",
	"ic_acc_aegis": "res://assets/art/side/ui/ic_acc_aegis.png",
	"ic_acc_sundial": "res://assets/art/side/ui/ic_acc_sundial.png",
	# Shared pixel VFX sheets (6)
	"vfx_slash_arc": "res://assets/art/pixel/vfx/vfx_slash_arc.png",
	"vfx_thrust_lance": "res://assets/art/pixel/vfx/vfx_thrust_lance.png",
	"vfx_whirl_ring": "res://assets/art/pixel/vfx/vfx_whirl_ring.png",
	"vfx_guard_shield": "res://assets/art/pixel/vfx/vfx_guard_shield.png",
	"vfx_sunder_slam": "res://assets/art/pixel/vfx/vfx_sunder_slam.png",
	"vfx_hit_spark": "res://assets/art/pixel/vfx/vfx_hit_spark.png",
}


static func load_all_textures() -> Dictionary:
	var result: Dictionary = {}
	for key_var: Variant in TEXTURE_PATHS.keys():
		var key := str(key_var)
		var path := str(TEXTURE_PATHS[key])
		var tex: Texture2D = null
		if ResourceLoader.exists(path):
			var loaded: Resource = load(path)
			if loaded is Texture2D:
				tex = loaded as Texture2D
		if tex == null:
			var abs_path := ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img := Image.load_from_file(abs_path)
				if img != null and not img.is_empty():
					tex = ImageTexture.create_from_image(img)
		if tex != null:
			result[key] = tex
	return result


static func get_relic_def(relic_id: String) -> Dictionary:
	for entry: Dictionary in RELICS:
		if str(entry.get("id", "")) == relic_id:
			return entry
	return {}


static func get_gear_def(gear_id: String) -> Dictionary:
	var val: Variant = GEAR_ITEMS.get(gear_id)
	if val is Dictionary:
		return val as Dictionary
	return {}


static func get_rarity_color(rarity: String) -> Color:
	match rarity:
		"mythic":
			return Color("#ff9442")
		"epic":
			return Color("#c86bff")
		"rare":
			return Color("#3fd2ff")
		_:
			return Color("#d8d6eb")
