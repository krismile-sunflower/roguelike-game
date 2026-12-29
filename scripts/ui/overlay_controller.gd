extends CanvasLayer

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const LoadoutRules := preload("res://scripts/loadout_rules.gd")
const ConsumableRules := preload("res://scripts/consumable_rules.gd")

const SHADE_DEFAULT := Color(0.051, 0.043, 0.086, 0.78)
const SHADE_MENU := Color(0.051, 0.043, 0.086, 0.44)

var _callbacks: Dictionary = {}
var _textures: Dictionary = {}
var _menu_bg: TextureRect
var _shade: ColorRect

var menu_panel: Panel
var menu_highscore_label: Label
var continue_btn: Button

var archetype_panel: Panel
var archetype_cards: Array[Dictionary] = []

var reward_panel: Panel
var reward_title_label: Label
var reward_sub_label: Label
var reward_cards: Array[Dictionary] = []

var build_panel: Panel
var build_left_body: Label
var build_mid_body: Label
var build_right_body: Label

var instructions_panel: Panel
var pause_panel: Panel

var result_panel: Panel
var result_title_label: Label
var result_body_label: Label
var result_stats_label: Label
var result_primary_btn: Button
var result_secondary_btn: Button


func _ready() -> void:
	layer = 20


func setup(callbacks: Dictionary, textures: Dictionary = {}) -> void:
	_callbacks = callbacks
	_textures = textures
	UiTheme.init_textures(_textures)
	for child in get_children():
		child.queue_free()
	archetype_cards.clear()
	reward_cards.clear()

	_menu_bg = TextureRect.new()
	_menu_bg.size = Vector2(1280, 720)
	_menu_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_menu_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_menu_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var bg_tex: Texture2D = _textures.get("px_menu_bg", null)
	if bg_tex == null:
		bg_tex = _textures.get("menu_bg", null)
	_menu_bg.texture = bg_tex
	_menu_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_menu_bg)

	_shade = ColorRect.new()
	_shade.size = Vector2(1280, 720)
	_shade.color = SHADE_DEFAULT
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade)

	_build_menu()
	_build_archetype_panel()
	_build_reward_panel()
	_build_build_panel()
	_build_instructions()
	_build_pause()
	_build_result()
	hide_all()


func hide_all() -> void:
	_menu_bg.visible = false
	_shade.visible = false
	_shade.color = SHADE_DEFAULT
	menu_panel.visible = false
	archetype_panel.visible = false
	reward_panel.visible = false
	build_panel.visible = false
	instructions_panel.visible = false
	pause_panel.visible = false
	result_panel.visible = false


func is_archetype_open() -> bool:
	return archetype_panel != null and archetype_panel.visible


func is_reward_open() -> bool:
	return reward_panel != null and reward_panel.visible


func is_build_open() -> bool:
	return build_panel != null and build_panel.visible


func _make_centered_panel(sz: Vector2, border: Color = UiTheme.BORDER_GOLD) -> Panel:
	var p := Panel.new()
	p.size = sz
	p.position = Vector2(floorf((1280.0 - sz.x) * 0.5), floorf((720.0 - sz.y) * 0.5))
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p.add_theme_stylebox_override("panel", UiTheme.panel_style(UiTheme.PANEL_ELEVATED, border, 0, 2))
	add_child(p)
	return p


func _build_menu() -> void:
	menu_panel = _make_centered_panel(Vector2(560, 460))
	var top_bar := ColorRect.new()
	top_bar.position = Vector2(24, 20)
	top_bar.size = Vector2(512, 4)
	top_bar.color = UiTheme.BORDER_GOLD
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(top_bar)

	UiTheme.make_label(menu_panel, Vector2(30, 34), Vector2(500, 52), "井下余烬", 40, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	UiTheme.make_label(menu_panel, Vector2(50, 92), Vector2(460, 48), "实时格子地牢 · 招架弹反 · 流派构筑\n洞察敌人蓄力意图，择路而行，踏破五层深井王座。", 15, UiTheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER)

	var score_badge := Panel.new()
	score_badge.position = Vector2(150, 152)
	score_badge.size = Vector2(260, 32)
	score_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	score_badge.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_GOLD_SOFT, 0, 2))
	score_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(score_badge)
	menu_highscore_label = UiTheme.make_label(score_badge, Vector2(8, 3), Vector2(244, 26), "历史最高分：0", 13, UiTheme.ACCENT_BARRIER, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

	var start_btn := UiTheme.make_button(menu_panel, Vector2(150, 204), Vector2(260, 46), "开始新探险", 18, true)
	start_btn.pressed.connect(func() -> void: _invoke("on_start_pressed"))
	continue_btn = UiTheme.make_button(menu_panel, Vector2(150, 260), Vector2(260, 44), "继续探险", 16, false)
	continue_btn.pressed.connect(func() -> void: _invoke("on_continue"))
	var guide_btn := UiTheme.make_button(menu_panel, Vector2(150, 314), Vector2(260, 44), "探索指南", 16, false)
	guide_btn.pressed.connect(func() -> void: _invoke("on_instructions"))
	var quit_btn := UiTheme.make_button(menu_panel, Vector2(150, 368), Vector2(260, 44), "退出游戏", 16, false)
	quit_btn.pressed.connect(func() -> void: _invoke("on_quit"))


func _build_archetype_panel() -> void:
	archetype_panel = _make_centered_panel(Vector2(900, 500))
	UiTheme.make_label(archetype_panel, Vector2(30, 22), Vector2(840, 38), "选择探险流派", 30, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	UiTheme.make_label(archetype_panel, Vector2(40, 64), Vector2(820, 24), "不同流派决定初始属性、专属被动、C/V 战技配置与随身补给（可按 1 / 2 / 3 快速出发）", 14, UiTheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER)

	var archetypes := LoadoutRules.get_archetypes()
	for i in range(archetypes.size()):
		var arch: Dictionary = archetypes[i]
		var arch_id := str(arch.get("id", ""))
		var col: Color = arch.get("color", UiTheme.BORDER_GOLD)
		var card_x := 28.0 + float(i) * 288.0
		var card := Panel.new()
		card.position = Vector2(card_x, 102)
		card.size = Vector2(268, 324)
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.CARD_BG, UiTheme.BORDER_STONE, 0, 2))
		archetype_panel.add_child(card)

		var stripe := ColorRect.new()
		stripe.position = Vector2(10, 10)
		stripe.size = Vector2(248, 4)
		stripe.color = col
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(stripe)

		UiTheme.make_label(card, Vector2(14, 22), Vector2(240, 28), str(arch.get("name", "")), 22, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
		UiTheme.make_label(card, Vector2(14, 52), Vector2(240, 20), str(arch.get("subtitle", "")), 13, col, HORIZONTAL_ALIGNMENT_CENTER)
		UiTheme.make_separator(card, Vector2(16, 78), 236)

		var crit_pct := int(round(float(arch.get("crit_chance", 0.0)) * 100.0))
		var stats_line := "生命 " + str(int(arch.get("max_hp", 8))) + "   攻击 " + str(int(arch.get("attack", 2)))
		if int(arch.get("barrier", 0)) > 0:
			stats_line += "   护盾 " + str(int(arch.get("barrier", 0)))
		if crit_pct > 0:
			stats_line += "   暴击 " + str(crit_pct) + "%"
		UiTheme.make_label(card, Vector2(14, 86), Vector2(240, 22), stats_line, 13, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_CENTER)

		var passive_box := Panel.new()
		passive_box.position = Vector2(14, 114)
		passive_box.size = Vector2(240, 76)
		passive_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		passive_box.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
		passive_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(passive_box)
		UiTheme.make_label(passive_box, Vector2(8, 6), Vector2(224, 20), "被动 · " + str(arch.get("passive_name", "")), 13, col)
		UiTheme.make_label(passive_box, Vector2(8, 28), Vector2(224, 42), str(arch.get("passive_desc", "")), 12, UiTheme.TEXT_PRIMARY)

		var slot_c_name := str(LoadoutRules.get_skill_meta(str(arch.get("slot_c", ""))).get("name", ""))
		var slot_v_name := str(LoadoutRules.get_skill_meta(str(arch.get("slot_v", ""))).get("name", ""))
		UiTheme.make_label(card, Vector2(14, 198), Vector2(240, 22), "战技：[C] " + slot_c_name + " · [V] " + slot_v_name, 12, UiTheme.ACCENT_CYAN, HORIZONTAL_ALIGNMENT_CENTER)

		var item_names: Array[String] = []
		for raw_item in arch.get("starting_consumables", []):
			item_names.append(str(ConsumableRules.get_def(str(raw_item)).get("name", "")))
		UiTheme.make_label(card, Vector2(14, 224), Vector2(240, 24), "补给：" + " + ".join(item_names), 12, UiTheme.ACCENT_GREEN, HORIZONTAL_ALIGNMENT_CENTER)

		var pick_btn := UiTheme.make_button(card, Vector2(24, 266), Vector2(220, 42), "[" + str(i + 1) + "] 选择此流派", 15, true)
		pick_btn.pressed.connect(func() -> void: _invoke("on_archetype_selected", [arch_id]))
		pick_btn.mouse_entered.connect(func() -> void:
			card.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.CARD_HOVER, col, 0, 2))
		)
		pick_btn.mouse_exited.connect(func() -> void:
			card.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.CARD_BG, UiTheme.BORDER_STONE, 0, 2))
		)

	var back_btn := UiTheme.make_button(archetype_panel, Vector2(360, 440), Vector2(180, 40), "返回主菜单", 15, false)
	back_btn.pressed.connect(func() -> void: _invoke("on_home"))


func _build_reward_panel() -> void:
	reward_panel = _make_centered_panel(Vector2(880, 460))
	reward_title_label = UiTheme.make_label(reward_panel, Vector2(30, 22), Vector2(820, 38), "楼层已清空 · 选择祝福", 30, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	reward_sub_label = UiTheme.make_label(reward_panel, Vector2(40, 66), Vector2(800, 24), "", 14, UiTheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER)

	for i in range(3):
		var cx := 28.0 + float(i) * 280.0
		var btn := Button.new()
		btn.position = Vector2(cx, 108)
		btn.size = Vector2(264, 286)
		btn.focus_mode = Control.FOCUS_NONE
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_theme_stylebox_override("normal", UiTheme.slot_style(UiTheme.CARD_BG, UiTheme.BORDER_STONE, 0, 2))
		btn.add_theme_stylebox_override("hover", UiTheme.slot_style(UiTheme.CARD_HOVER, UiTheme.BORDER_GOLD, 0, 2))
		btn.add_theme_stylebox_override("pressed", UiTheme.slot_style(UiTheme.CARD_HOVER, UiTheme.BORDER_GOLD, 0, 2))
		reward_panel.add_child(btn)

		var stripe := ColorRect.new()
		stripe.position = Vector2(12, 12)
		stripe.size = Vector2(240, 4)
		stripe.color = UiTheme.BORDER_GOLD
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(stripe)

		var type_lbl := UiTheme.make_label(btn, Vector2(14, 24), Vector2(110, 20), "祝福", 12, UiTheme.TEXT_MUTED)
		var suggest_lbl := UiTheme.make_label(btn, Vector2(124, 24), Vector2(126, 20), "", 11, UiTheme.ACCENT_BARRIER, HORIZONTAL_ALIGNMENT_RIGHT)
		var title_lbl := UiTheme.make_label(btn, Vector2(14, 52), Vector2(236, 30), "", 19, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
		UiTheme.make_separator(btn, Vector2(18, 88), 228)
		var body_lbl := UiTheme.make_label(btn, Vector2(16, 100), Vector2(232, 106), "", 14, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_CENTER)
		var preview_lbl := UiTheme.make_label(btn, Vector2(14, 212), Vector2(236, 36), "", 12, UiTheme.ACCENT_GREEN, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		var key_lbl := UiTheme.make_label(btn, Vector2(14, 252), Vector2(236, 22), "按 [" + str(i + 1) + "] 选择", 12, UiTheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER)

		var idx := i
		btn.pressed.connect(func() -> void: _invoke("on_reward_selected", [idx]))
		reward_cards.append({
			"button": btn,
			"stripe": stripe,
			"type_lbl": type_lbl,
			"suggest_lbl": suggest_lbl,
			"title_lbl": title_lbl,
			"body_lbl": body_lbl,
			"preview_lbl": preview_lbl,
			"key_lbl": key_lbl,
		})

	UiTheme.make_label(reward_panel, Vector2(40, 414), Vector2(800, 24), "提示：使用数字键 1 / 2 / 3 或鼠标点击卡片即可生效，Enter 默认选择第一项", 13, UiTheme.TEXT_MUTED, HORIZONTAL_ALIGNMENT_CENTER)


func _build_build_panel() -> void:
	build_panel = _make_centered_panel(Vector2(920, 520))
	UiTheme.make_label(build_panel, Vector2(28, 18), Vector2(500, 36), "本局构筑总览", 26, UiTheme.TEXT_TITLE)
	var close_btn := UiTheme.make_button(build_panel, Vector2(770, 18), Vector2(124, 34), "关闭 (Tab)", 14, false)
	close_btn.pressed.connect(func() -> void: _invoke("on_toggle_build"))
	UiTheme.make_separator(build_panel, Vector2(24, 62), 872)

	var left_box := Panel.new()
	left_box.position = Vector2(24, 74)
	left_box.size = Vector2(260, 422)
	left_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_box.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	left_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_panel.add_child(left_box)
	UiTheme.make_label(left_box, Vector2(12, 10), Vector2(236, 22), "流派与属性面板", 15, UiTheme.TEXT_TITLE)
	build_left_body = UiTheme.make_label(left_box, Vector2(12, 38), Vector2(236, 372), "", 13, UiTheme.TEXT_PRIMARY)

	var mid_box := Panel.new()
	mid_box.position = Vector2(298, 74)
	mid_box.size = Vector2(304, 422)
	mid_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mid_box.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	mid_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_panel.add_child(mid_box)
	UiTheme.make_label(mid_box, Vector2(12, 10), Vector2(280, 22), "当前技能槽 (Shift / F / Q / E / C / V)", 15, UiTheme.TEXT_TITLE)
	build_mid_body = UiTheme.make_label(mid_box, Vector2(12, 38), Vector2(280, 372), "", 12, UiTheme.TEXT_PRIMARY)

	var right_box := Panel.new()
	right_box.position = Vector2(616, 74)
	right_box.size = Vector2(280, 422)
	right_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right_box.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_panel.add_child(right_box)
	UiTheme.make_label(right_box, Vector2(12, 10), Vector2(256, 22), "随身消耗品与已选祝福", 15, UiTheme.TEXT_TITLE)
	build_right_body = UiTheme.make_label(right_box, Vector2(12, 38), Vector2(256, 372), "", 12, UiTheme.TEXT_PRIMARY)


func _build_instructions() -> void:
	instructions_panel = _make_centered_panel(Vector2(820, 500))
	UiTheme.make_label(instructions_panel, Vector2(30, 22), Vector2(760, 38), "探索指南", 30, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	UiTheme.make_separator(instructions_panel, Vector2(30, 68), 760)

	var left_col := Panel.new()
	left_col.position = Vector2(30, 84)
	left_col.size = Vector2(368, 336)
	left_col.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_col.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instructions_panel.add_child(left_col)
	UiTheme.make_label(left_col, Vector2(14, 12), Vector2(340, 24), "基础操作与技能栏", 16, UiTheme.ACCENT_CYAN)
	var left_text := "· 移动/攻击：WASD / 方向键 / HJKL，撞向敌人直接发动近战攻击，连续命中可积攒 3 段终结技。\n\n· 4 个通用技能：\n  [Shift] 短冲刺 / 冲刺斩\n  [F] 举盾格挡（招架并打断蓄力）\n  [Q] 专注突刺（穿透直线 3 格）\n  [E] 旋风斩（清扫周围敌群）\n\n· 2 个流派战技：[C] / [V]，开局由流派决定，通关祝福可换装或强化。\n\n· 3 个消耗品槽：按 [1] / [2] / [3] 主动使用。\n· 按 [Tab] 可随时暂停并查看完整构筑。"
	UiTheme.make_label(left_col, Vector2(14, 42), Vector2(340, 282), left_text, 13, UiTheme.TEXT_PRIMARY)

	var right_col := Panel.new()
	right_col.position = Vector2(422, 84)
	right_col.size = Vector2(368, 336)
	right_col.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right_col.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instructions_panel.add_child(right_col)
	UiTheme.make_label(right_col, Vector2(14, 12), Vector2(340, 24), "地牢规则与战术读局", 16, UiTheme.ACCENT_EMBER)
	var right_text := "· 敌人并非回合制等待：站定不动时敌人也会按计时器靠近。\n\n· 蓄力预警：敌人头顶出现「施法 / 冲锋 / 震地 / 召唤」提示且地面泛红时，可用 [F] 格挡弹反、用 [Q/C/V] 打断或侧步躲开。\n\n· 余烬碎片：每收集 3 个触发共鸣，回复 1 点生命并缩短冲刺冷却。\n\n· 设施交互：宝箱可获补给与强力属性；泉水每层仅可用一次；清光本层敌人后出口门将点亮。"
	UiTheme.make_label(right_col, Vector2(14, 42), Vector2(340, 282), right_text, 13, UiTheme.TEXT_PRIMARY)

	var back_btn := UiTheme.make_button(instructions_panel, Vector2(310, 436), Vector2(200, 42), "返回主菜单", 16, true)
	back_btn.pressed.connect(func() -> void: _invoke("on_instructions_back"))


func _build_pause() -> void:
	pause_panel = _make_centered_panel(Vector2(420, 340))
	UiTheme.make_label(pause_panel, Vector2(30, 24), Vector2(360, 40), "游戏暂停", 30, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	var resume_btn := UiTheme.make_button(pause_panel, Vector2(95, 86), Vector2(230, 42), "继续探险", 16, true)
	resume_btn.pressed.connect(func() -> void: _invoke("on_resume"))
	var build_btn := UiTheme.make_button(pause_panel, Vector2(95, 140), Vector2(230, 42), "查看本局构筑 (Tab)", 15, false)
	build_btn.pressed.connect(func() -> void: _invoke("on_toggle_build"))
	var restart_btn := UiTheme.make_button(pause_panel, Vector2(95, 194), Vector2(230, 42), "重开本层", 15, false)
	restart_btn.pressed.connect(func() -> void: _invoke("on_restart"))
	var home_btn := UiTheme.make_button(pause_panel, Vector2(95, 248), Vector2(230, 42), "返回主菜单", 15, false)
	home_btn.pressed.connect(func() -> void: _invoke("on_home"))


func _build_result() -> void:
	result_panel = _make_centered_panel(Vector2(580, 380))
	result_title_label = UiTheme.make_label(result_panel, Vector2(30, 26), Vector2(520, 44), "", 32, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER)
	result_body_label = UiTheme.make_label(result_panel, Vector2(44, 84), Vector2(492, 92), "", 16, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_CENTER)

	var stats_box := Panel.new()
	stats_box.position = Vector2(44, 186)
	stats_box.size = Vector2(492, 86)
	stats_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stats_box.add_theme_stylebox_override("panel", UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2))
	stats_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_panel.add_child(stats_box)
	result_stats_label = UiTheme.make_label(stats_box, Vector2(14, 10), Vector2(464, 66), "", 14, UiTheme.ACCENT_CYAN, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

	result_primary_btn = UiTheme.make_button(result_panel, Vector2(86, 298), Vector2(190, 44), "再来一局", 16, true)
	result_primary_btn.pressed.connect(func() -> void: _invoke("on_result_primary"))
	result_secondary_btn = UiTheme.make_button(result_panel, Vector2(304, 298), Vector2(190, 44), "主菜单", 16, false)
	result_secondary_btn.pressed.connect(func() -> void: _invoke("on_home"))


func show_menu(has_save: bool, high_score: int) -> void:
	hide_all()
	_menu_bg.visible = _menu_bg.texture != null
	_shade.visible = true
	_shade.color = SHADE_MENU
	menu_panel.visible = true
	continue_btn.disabled = not has_save
	menu_highscore_label.text = "历史最高分：" + str(high_score)


func show_archetype_select() -> void:
	hide_all()
	_menu_bg.visible = _menu_bg.texture != null
	_shade.visible = true
	_shade.color = SHADE_MENU
	archetype_panel.visible = true


func show_instructions() -> void:
	hide_all()
	_shade.visible = true
	instructions_panel.visible = true


func show_pause() -> void:
	hide_all()
	_shade.visible = true
	pause_panel.visible = true


func show_result(title: String, body: String, stats_text: String, primary_text: String, secondary_text: String) -> void:
	hide_all()
	_shade.visible = true
	result_panel.visible = true
	result_title_label.text = title
	result_body_label.text = body
	result_stats_label.text = stats_text
	result_primary_btn.text = primary_text
	result_secondary_btn.text = secondary_text


func show_rewards(title: String, subtitle: String, cards: Array[Dictionary]) -> void:
	hide_all()
	_shade.visible = true
	reward_panel.visible = true
	reward_title_label.text = title
	reward_sub_label.text = subtitle

	for i in range(reward_cards.size()):
		var card_ui: Dictionary = reward_cards[i]
		var btn: Button = card_ui["button"]
		if i < cards.size():
			var card: Dictionary = cards[i]
			btn.visible = true
			btn.disabled = false
			var bar_col: Color = card.get("color", UiTheme.BORDER_GOLD)
			(card_ui["stripe"] as ColorRect).color = bar_col
			(card_ui["type_lbl"] as Label).text = str(card.get("type_label", "祝福"))
			(card_ui["type_lbl"] as Label).add_theme_color_override("font_color", bar_col)
			var suggest_txt := str(card.get("suggest_text", ""))
			(card_ui["suggest_lbl"] as Label).text = suggest_txt
			(card_ui["title_lbl"] as Label).text = str(card.get("title", ""))
			(card_ui["body_lbl"] as Label).text = str(card.get("description", ""))
			(card_ui["preview_lbl"] as Label).text = str(card.get("preview", ""))
		else:
			btn.visible = false
			btn.disabled = true


func show_build_overview(data: Dictionary) -> void:
	hide_all()
	_shade.visible = true
	build_panel.visible = true

	var arch_name := str(data.get("archetype_name", ""))
	var passive_name := str(data.get("passive_name", ""))
	var passive_desc := str(data.get("passive_desc", ""))
	var left_lines: Array[String] = [
		"流派：" + arch_name,
		"被动「" + passive_name + "」",
		passive_desc,
		"",
		"生命：" + str(int(data.get("hp", 0))) + " / " + str(int(data.get("max_hp", 0))),
		"攻击：" + str(int(data.get("attack", 2))) + "-" + str(int(data.get("attack", 2)) + 1),
		"暴击：" + str(int(round(float(data.get("crit_chance", 0.0)) * 100.0))) + "%",
		"护盾屏障：" + str(int(data.get("barrier", 0))) + " 层",
		"移动间隔：" + str(snappedf(float(data.get("step_interval", 0.14)), 0.001)) + " 秒",
		"药水恢复：+" + str(int(data.get("potion_heal", 3))) + " 生命",
		"击杀回血：" + str(int(round(float(data.get("kill_heal_chance", 0.0)) * 100.0))) + "%",
		"横扫溅射：" + str(int(data.get("cleave", 0))) + " 伤害",
		"余烬碎片：" + str(int(data.get("ember_shards", 0))) + " 枚",
	]
	build_left_body.text = "\n".join(left_lines)

	var skill_lines: Array[String] = []
	var skills: Array = data.get("skills", [])
	for raw_skill in skills:
		var sk: Dictionary = raw_skill
		skill_lines.append("[" + str(sk.get("key", "")) + "] " + str(sk.get("name", "")) + "（冷却 " + str(snappedf(float(sk.get("cd_max", 2.0)), 0.1)) + "s）")
		skill_lines.append("  " + str(sk.get("summary", "")))
		skill_lines.append("")
	build_mid_body.text = "\n".join(skill_lines)

	var right_lines: Array[String] = ["【随身消耗品 (1/2/3)】"]
	var cons: Array = data.get("consumables", [])
	var has_cons := false
	for idx in range(cons.size()):
		var c_entry: Dictionary = cons[idx]
		var cid := str(c_entry.get("id", ""))
		var ccount := int(c_entry.get("count", 0))
		if cid != "" and ccount > 0:
			has_cons = true
			var def := ConsumableRules.get_def(cid)
			right_lines.append("[" + str(idx + 1) + "] " + str(def.get("name", "")) + " ×" + str(ccount))
	if not has_cons:
		right_lines.append("暂无随身消耗品")

	right_lines.append("")
	right_lines.append("【已选祝福】")
	var rewards: Array = data.get("rewards", [])
	if rewards.is_empty():
		right_lines.append("本局尚未选择楼层祝福")
	else:
		var max_show := mini(rewards.size(), 10)
		for r_i in range(max_show):
			right_lines.append("• " + str(rewards[r_i]))
		if rewards.size() > max_show:
			right_lines.append("……以及其他 " + str(rewards.size() - max_show) + " 项祝福")
	build_right_body.text = "\n".join(right_lines)


func _invoke(key: String, args: Array = []) -> void:
	AudioManager.play_sound("button")
	if not _callbacks.has(key):
		return
	var cb: Callable = _callbacks[key]
	if args.is_empty():
		cb.call()
	else:
		cb.callv(args)
