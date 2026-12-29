extends CanvasLayer

const INK := Color("#0d0b16")
const COL_GOLD := Color("#f4b41b")
const COL_GOLD_BRIGHT := Color("#ffe787")
const COL_CREAM := Color("#fff6c9")
const COL_MUTED := Color("#b8b5d1")
const COL_CYAN := Color("#2ce8f5")
const COL_RUBY := Color("#e43b44")
const COL_GREEN := Color("#38b764")
const COL_PANEL_BG := Color(0.110, 0.149, 0.290, 0.90)
const COL_SLOT_BG := Color(0.173, 0.263, 0.510, 0.80)
const COL_BLUE_RIM := Color("#5c85d6")

const SHADE_MODAL := Color(0.051, 0.043, 0.086, 0.56)

const EQUIP_SLOT_ORDER: Array[String] = ["melee", "staff", "bow", "flight", "armor", "accessory"]
const EQUIP_SLOT_CN: Dictionary = {
	"melee": "近战",
	"staff": "法杖",
	"bow": "弓箭",
	"flight": "飞行",
	"armor": "护甲",
	"accessory": "饰品",
}
const RARITY_COLORS: Dictionary = {
	"common": Color("#fff6c9"),
	"rare": Color("#7ec8ff"),
	"epic": Color("#e0a8ff"),
	"mythic": Color("#f4b41b"),
}

var _textures: Dictionary = {}
var _callbacks: Dictionary = {}

var _style_panel: StyleBox
var _style_slot: StyleBox
var _style_slot_selected: StyleBox
var _style_btn: StyleBox
var _style_btn_hover: StyleBox
var _style_btn_primary: StyleBox

var _shade: ColorRect
var _menu_root: Control
var _menu_night_btn: Button
var _controls_panel: Panel
var _relic_draft_panel: Panel
var _relic_draft_sub: Label
var _relic_draft_cards: Array[Dictionary] = []
var _relic_bag_panel: Panel
var _equip_slot_boxes: Array[Dictionary] = []
var _owned_gear_grid: GridContainer
var _relic_bag_grid: GridContainer
var _forge_panel: Panel
var _forge_sub_label: Label
var _forge_grid: GridContainer
var _pause_panel: Panel
var _result_panel: Panel
var _result_title: Label
var _result_stats: Label


func _ready() -> void:
	layer = 20


func setup(textures: Dictionary, callbacks: Dictionary) -> void:
	_textures = textures
	_callbacks = callbacks
	for child in get_children():
		child.queue_free()
	_relic_draft_cards.clear()

	_style_panel = _tex_box("t_panel", 8.0, COL_PANEL_BG, COL_BLUE_RIM)
	_style_slot = _tex_box("t_slot", 6.0, COL_SLOT_BG, COL_BLUE_RIM)
	_style_slot_selected = _tex_box("t_slot_selected", 6.0, Color(0.28, 0.24, 0.08, 0.92), COL_GOLD)
	_style_btn = _tex_box("t_btn", 6.0, COL_SLOT_BG, COL_BLUE_RIM)
	_style_btn_hover = _tex_box("t_btn_hover", 6.0, Color(0.26, 0.38, 0.68, 0.92), COL_GOLD_BRIGHT)
	_style_btn_primary = _tex_box("t_btn_primary", 6.0, Color(0.71, 0.47, 0.25, 0.95), COL_GOLD)

	_shade = ColorRect.new()
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.color = SHADE_MODAL
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade)

	_build_menu()
	_build_controls()
	_build_relic_draft()
	_build_relic_bag()
	_build_forge_shop()
	_build_pause()
	_build_result()
	hide_all()


func hide_all() -> void:
	if _shade != null:
		_shade.visible = false
	if _menu_root != null:
		_menu_root.visible = false
	if _controls_panel != null:
		_controls_panel.visible = false
	if _relic_draft_panel != null:
		_relic_draft_panel.visible = false
	if _relic_bag_panel != null:
		_relic_bag_panel.visible = false
	if _forge_panel != null:
		_forge_panel.visible = false
	if _pause_panel != null:
		_pause_panel.visible = false
	if _result_panel != null:
		_result_panel.visible = false


func is_relic_draft_open() -> bool:
	return _relic_draft_panel != null and _relic_draft_panel.visible


func is_relic_bag_open() -> bool:
	return _relic_bag_panel != null and _relic_bag_panel.visible


func is_controls_open() -> bool:
	return _controls_panel != null and _controls_panel.visible


func is_forge_shop_open() -> bool:
	return _forge_panel != null and _forge_panel.visible


func show_menu() -> void:
	hide_all()
	_menu_root.visible = true


func show_controls() -> void:
	hide_all()
	_shade.visible = true
	_controls_panel.visible = true


func show_pause() -> void:
	hide_all()
	_shade.visible = true
	_pause_panel.visible = true


func show_relic_draft(stage_cleared_name: String, choices: Array[Dictionary]) -> void:
	hide_all()
	_shade.visible = true
	_relic_draft_panel.visible = true
	_relic_draft_sub.text = stage_cleared_name + " 已通关 · 选择 1 件遗物前往下一关（点击或按 1 / 2 / 3）"

	for i in range(_relic_draft_cards.size()):
		var card: Dictionary = _relic_draft_cards[i]
		var btn: Button = card["button"]
		if i < choices.size():
			var choice: Dictionary = choices[i]
			var rid := str(choice.get("id", ""))
			btn.visible = true
			btn.disabled = false
			btn.set_meta("relic_id", rid)
			(card["icon"] as TextureRect).texture = _get_tex(str(choice.get("icon_key", "ic_sword")))
			(card["title"] as Label).text = str(choice.get("name", rid))
			(card["desc"] as Label).text = str(choice.get("desc", ""))
			(card["key"] as Label).text = "[" + str(i + 1) + "] 选择"
		else:
			btn.visible = false
			btn.disabled = true
			btn.set_meta("relic_id", "")


func show_relic_bag(relic_defs: Array[Dictionary]) -> void:
	show_equipment_and_relics({}, [], {}, relic_defs)


func show_equipment_and_relics(
	equipped_gear: Dictionary,
	owned_gear: Array[String],
	gear_defs: Dictionary,
	relic_defs: Array[Dictionary]
) -> void:
	hide_all()
	_shade.visible = true
	_relic_bag_panel.visible = true

	# Top: 6 equipped slot boxes
	for box_entry in _equip_slot_boxes:
		var slot_key := str(box_entry["slot"])
		var icon: TextureRect = box_entry["icon"]
		var name_lbl: Label = box_entry["name_lbl"]
		var slot_panel: Panel = box_entry["panel"]
		var gid := str(equipped_gear.get(slot_key, ""))
		var gdef_var: Variant = gear_defs.get(gid, {}) if gid != "" else {}
		var gdef: Dictionary = gdef_var as Dictionary if gdef_var is Dictionary else {}
		if gid != "":
			var icon_key := str(gdef.get("icon", "ic_" + gid))
			var rarity := str(gdef.get("rarity", "common"))
			icon.texture = _get_tex(icon_key)
			icon.visible = true
			name_lbl.text = str(gdef.get("name", gid))
			name_lbl.add_theme_color_override("font_color", _rarity_color(rarity))
			slot_panel.add_theme_stylebox_override("panel", _style_slot_selected if rarity == "mythic" else _style_slot)
		else:
			icon.texture = null
			icon.visible = false
			name_lbl.text = "未装备"
			name_lbl.add_theme_color_override("font_color", Color("#6a668c"))
			slot_panel.add_theme_stylebox_override("panel", _style_slot)

	# Middle: owned gear swap grid
	for child in _owned_gear_grid.get_children():
		child.queue_free()
	if owned_gear.is_empty():
		var none_lbl := _make_label(_owned_gear_grid, Vector2.ZERO, Vector2(720, 38), "尚未解锁额外装备（打开宝箱 / 锻造炉 / 击败首领获取）", 12, COL_MUTED, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		none_lbl.custom_minimum_size = Vector2(720, 38)
	else:
		for raw_gid in owned_gear:
			var gid := str(raw_gid)
			var gdef_var: Variant = gear_defs.get(gid, {})
			var gdef: Dictionary = gdef_var as Dictionary if gdef_var is Dictionary else {}
			var slot_key := str(gdef.get("slot", ""))
			var is_eq := str(equipped_gear.get(slot_key, "")) == gid
			var rarity := str(gdef.get("rarity", "common"))
			var g_btn := Button.new()
			g_btn.custom_minimum_size = Vector2(180, 52)
			g_btn.focus_mode = Control.FOCUS_NONE
			g_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g_btn.add_theme_stylebox_override("normal", _style_slot_selected if is_eq else _style_slot)
			g_btn.add_theme_stylebox_override("hover", _style_slot_selected)
			g_btn.add_theme_stylebox_override("pressed", _style_slot_selected)
			_owned_gear_grid.add_child(g_btn)

			_make_icon(g_btn, Vector2(8, 10), Vector2(32, 32), _get_tex(str(gdef.get("icon", "ic_" + gid))))
			_make_label(g_btn, Vector2(46, 6), Vector2(128, 20), str(gdef.get("name", gid)), 12, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
			_make_label(g_btn, Vector2(46, 28), Vector2(128, 18), "已装备" if is_eq else "点击装备", 10, COL_GOLD_BRIGHT if is_eq else COL_CYAN, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)

			var pick_id := gid
			g_btn.pressed.connect(func() -> void:
				_invoke("on_equip_gear", [pick_id])
			)

	# Bottom: relics grid
	for child in _relic_bag_grid.get_children():
		child.queue_free()

	if relic_defs.is_empty():
		var empty_lbl := _make_label(_relic_bag_grid, Vector2.ZERO, Vector2(720, 48), "尚未获得遗物，开启宝箱或击败关卡首领可收集。", 14, COL_MUTED, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		empty_lbl.custom_minimum_size = Vector2(720, 48)
		return

	for raw_def in relic_defs:
		var r: Dictionary = raw_def
		var item := Panel.new()
		item.custom_minimum_size = Vector2(242, 64)
		item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		item.add_theme_stylebox_override("panel", _style_slot)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_relic_bag_grid.add_child(item)
		_make_icon(item, Vector2(10, 16), Vector2(32, 32), _get_tex(str(r.get("icon_key", "ic_sword"))))
		_make_label(item, Vector2(48, 6), Vector2(184, 20), str(r.get("name", "")), 13, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
		_make_label(item, Vector2(48, 26), Vector2(184, 34), str(r.get("desc", "")), 11, COL_CREAM, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)


func show_forge_shop(coins: int, entries: Array[Dictionary], is_night: bool) -> void:
	hide_all()
	_shade.visible = true
	_forge_panel.visible = true
	_forge_sub_label.text = "当前金币：%d%s" % [coins, "   ·   黑夜秘宝刷新中" if is_night else ""]

	for child in _forge_grid.get_children():
		child.queue_free()

	var max_cards := mini(entries.size(), 6)
	for i in range(max_cards):
		var entry: Dictionary = entries[i]
		var entry_id := str(entry.get("id", ""))
		var price := int(entry.get("price", 0))
		var owned := bool(entry.get("owned", false))
		var rarity := str(entry.get("rarity", "common"))
		var can_buy := (not owned) and coins >= price and bool(entry.get("can_buy", true))

		var card := Panel.new()
		card.custom_minimum_size = Vector2(244, 144)
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", _style_slot)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_forge_grid.add_child(card)

		var icon_frame := Panel.new()
		icon_frame.position = Vector2(12, 12)
		icon_frame.size = Vector2(44, 44)
		icon_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_frame.add_theme_stylebox_override("panel", _style_panel)
		icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon_frame)
		_make_icon(icon_frame, Vector2(6, 6), Vector2(32, 32), _get_tex(str(entry.get("icon", "ic_" + entry_id))))

		_make_label(card, Vector2(64, 12), Vector2(168, 22), str(entry.get("name", entry_id)), 14, _rarity_color(rarity), HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
		var slot_tag := str(EQUIP_SLOT_CN.get(str(entry.get("slot", "")), str(entry.get("tag", "补给"))))
		_make_label(card, Vector2(64, 34), Vector2(168, 18), slot_tag, 10, COL_MUTED, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
		_make_label(card, Vector2(12, 62), Vector2(220, 38), str(entry.get("desc", "")), 11, COL_CREAM, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)

		var buy_text := "已拥有" if owned else ("购买 %d币" % price if coins >= price else "金币不足 %d币" % price)
		var buy_btn := _make_btn(card, Vector2(14, 104), Vector2(216, 30), buy_text, 12, can_buy)
		buy_btn.disabled = not can_buy
		if not can_buy:
			buy_btn.add_theme_color_override("font_disabled_color", Color("#c4c0dc"))
		var buy_id := entry_id
		buy_btn.pressed.connect(func() -> void:
			_invoke("on_forge_buy", [buy_id])
		)


func show_result(is_victory: bool, stage_reached: int, coins: int, kills: int, score: int) -> void:
	hide_all()
	_shade.visible = true
	_result_panel.visible = true
	_result_title.text = "探险胜利 · 征服深渊" if is_victory else "冒险中断 · 力竭倒下"
	_result_title.add_theme_color_override("font_color", COL_GOLD_BRIGHT if is_victory else COL_RUBY)
	_result_stats.text = (
		"抵达关卡：第 " + str(stage_reached) + " 关\n"
		+ "收集金币：" + str(coins) + "\n"
		+ "击败敌人：" + str(kills) + "\n"
		+ "本局得分：" + str(score)
	)


func _build_menu() -> void:
	# Clean Terraria-style pixel title plaque over the live scrolling pixel world
	_menu_root = Control.new()
	_menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_menu_root)

	var plaque := Panel.new()
	plaque.set_anchors_preset(Control.PRESET_CENTER_TOP)
	plaque.offset_left = -250.0
	plaque.offset_right = 250.0
	plaque.offset_top = 112.0
	plaque.offset_bottom = 246.0
	plaque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	plaque.add_theme_stylebox_override("panel", _style_panel)
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(plaque)

	var title := _make_label(plaque, Vector2(16, 12), Vector2(468, 74), "井下余烬", 52, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	title.add_theme_constant_override("outline_size", 4)
	var sub := _make_label(plaque, Vector2(16, 86), Vector2(468, 32), "井下余烬 · 泰拉像素横版探险", 17, COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	sub.add_theme_constant_override("outline_size", 3)

	var btn_stack := Control.new()
	btn_stack.set_anchors_preset(Control.PRESET_CENTER_TOP)
	btn_stack.offset_left = -124.0
	btn_stack.offset_right = 124.0
	btn_stack.offset_top = 282.0
	btn_stack.offset_bottom = 500.0
	btn_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(btn_stack)

	var start_btn := _make_btn(btn_stack, Vector2(0, 0), Vector2(248, 50), "开始探险", 19, true)
	start_btn.pressed.connect(func() -> void: _invoke("on_start"))
	var ctrl_btn := _make_btn(btn_stack, Vector2(0, 64), Vector2(248, 44), "操作说明", 16, false)
	ctrl_btn.pressed.connect(func() -> void: _invoke("on_controls"))
	var quit_btn := _make_btn(btn_stack, Vector2(0, 122), Vector2(248, 44), "退出游戏", 16, false)
	quit_btn.pressed.connect(func() -> void: _invoke("on_quit"))
	_menu_night_btn = _make_btn(btn_stack, Vector2(0, 178), Vector2(248, 36), "☀/🌙 预览昼夜 [N]", 12, false)
	_menu_night_btn.pressed.connect(func() -> void: _invoke("on_toggle_night"))


func set_night_mode(enabled: bool) -> void:
	if _menu_night_btn != null:
		_menu_night_btn.text = "🌙 预览昼夜 · 黑夜 [N]" if enabled else "☀ 预览昼夜 · 白天 [N]"


func _build_controls() -> void:
	_controls_panel = _make_panel(Vector2(660, 474))
	_make_label(_controls_panel, Vector2(24, 16), Vector2(612, 34), "操作说明", 26, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

	var lines: Array[String] = [
		"A / D 或 ← / →      左右移动",
		"空格 / W / ↑         跳跃（羽翼靴可二段跳）",
		"空中长按空格         飞行 / 羽翼缓降滑翔",
		"S + 空格             下穿单向平台",
		"左键 / J             挥砍 / 施法 / 射击 / 使用道具",
		"1 - 5 / 鼠标滚轮     切换快捷栏道具",
		"Shift                冲刺（含短暂无敌）",
		"Q                    释放穿透剑气波",
		"E                    360° 旋风斩",
		"F / 右键             交互宝箱·锻造炉·暗夜祭坛 / 弹反",
		"H                    快捷饮用生命药水",
		"N / 点击时钟         阿波罗日晷快进昼夜",
		"Tab                  打开装备与遗物背包",
		"Esc                  暂停 / 恢复游戏",
	]
	_make_label(_controls_panel, Vector2(46, 62), Vector2(568, 336), "\n".join(lines), 13, COL_CREAM, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)

	var close_btn := _make_btn(_controls_panel, Vector2(240, 412), Vector2(180, 42), "返回", 16, true)
	close_btn.pressed.connect(func() -> void: _invoke("on_close_controls"))


func _build_relic_draft() -> void:
	_relic_draft_panel = _make_panel(Vector2(820, 390))
	_make_label(_relic_draft_panel, Vector2(24, 18), Vector2(772, 36), "选择遗物奖励", 26, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_relic_draft_sub = _make_label(_relic_draft_panel, Vector2(24, 56), Vector2(772, 24), "", 13, COL_MUTED, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

	for i in range(3):
		var cx := 34.0 + float(i) * 258.0
		var btn := Button.new()
		btn.position = Vector2(cx, 96)
		btn.size = Vector2(236, 250)
		btn.focus_mode = Control.FOCUS_NONE
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_theme_stylebox_override("normal", _style_slot)
		btn.add_theme_stylebox_override("hover", _style_slot_selected)
		btn.add_theme_stylebox_override("pressed", _style_slot_selected)
		_relic_draft_panel.add_child(btn)

		var icon_frame := Panel.new()
		icon_frame.position = Vector2(86, 24)
		icon_frame.size = Vector2(64, 64)
		icon_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_frame.add_theme_stylebox_override("panel", _style_panel)
		icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(icon_frame)

		var icon := _make_icon(icon_frame, Vector2(12, 12), Vector2(40, 40), null)
		var title := _make_label(btn, Vector2(12, 102), Vector2(212, 28), "", 17, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)
		var desc := _make_label(btn, Vector2(16, 136), Vector2(204, 70), "", 13, COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)
		var key_lbl := _make_label(btn, Vector2(16, 212), Vector2(204, 24), "[" + str(i + 1) + "] 选择", 12, COL_CYAN, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

		btn.pressed.connect(func() -> void:
			var rid := str(btn.get_meta("relic_id", ""))
			if rid != "":
				_invoke("on_relic_picked", [rid])
		)

		_relic_draft_cards.append({
			"button": btn,
			"icon": icon,
			"title": title,
			"desc": desc,
			"key": key_lbl,
		})


func _build_relic_bag() -> void:
	_relic_bag_panel = _make_panel(Vector2(820, 500))
	_make_label(_relic_bag_panel, Vector2(28, 14), Vector2(520, 34), "装备与遗物", 24, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	var close_btn := _make_btn(_relic_bag_panel, Vector2(672, 16), Vector2(120, 32), "关闭 Tab", 13, false)
	close_btn.pressed.connect(func() -> void: _invoke("on_close_relics"))

	# Top: 6 equipped slot boxes
	_equip_slot_boxes.clear()
	for i in range(EQUIP_SLOT_ORDER.size()):
		var skey := EQUIP_SLOT_ORDER[i]
		var sx := 30.0 + float(i) * 128.0
		var box := Panel.new()
		box.position = Vector2(sx, 58)
		box.size = Vector2(120, 74)
		box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box.add_theme_stylebox_override("panel", _style_slot)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_relic_bag_panel.add_child(box)

		_make_label(box, Vector2(4, 2), Vector2(112, 16), str(EQUIP_SLOT_CN.get(skey, skey)), 10, COL_MUTED, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		var icon := _make_icon(box, Vector2(44, 18), Vector2(32, 32), null)
		var name_lbl := _make_label(box, Vector2(4, 52), Vector2(112, 18), "未装备", 10, COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)
		_equip_slot_boxes.append({
			"slot": skey,
			"panel": box,
			"icon": icon,
			"name_lbl": name_lbl,
		})

	# Middle: owned gear switch grid
	_make_label(_relic_bag_panel, Vector2(30, 140), Vector2(320, 20), "已拥有装备（点击切换）", 13, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	var gear_scroll := ScrollContainer.new()
	gear_scroll.position = Vector2(30, 164)
	gear_scroll.size = Vector2(760, 126)
	_relic_bag_panel.add_child(gear_scroll)

	_owned_gear_grid = GridContainer.new()
	_owned_gear_grid.columns = 4
	_owned_gear_grid.add_theme_constant_override("h_separation", 8)
	_owned_gear_grid.add_theme_constant_override("v_separation", 8)
	gear_scroll.add_child(_owned_gear_grid)

	# Bottom: relics grid
	_make_label(_relic_bag_panel, Vector2(30, 298), Vector2(320, 20), "已收集遗物", 13, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(30, 322)
	scroll.size = Vector2(760, 158)
	_relic_bag_panel.add_child(scroll)

	_relic_bag_grid = GridContainer.new()
	_relic_bag_grid.columns = 3
	_relic_bag_grid.add_theme_constant_override("h_separation", 10)
	_relic_bag_grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(_relic_bag_grid)


func _build_forge_shop() -> void:
	_forge_panel = _make_panel(Vector2(820, 430))
	_make_label(_forge_panel, Vector2(30, 16), Vector2(500, 34), "赫菲斯托斯锻造炉", 24, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_forge_sub_label = _make_label(_forge_panel, Vector2(30, 52), Vector2(600, 22), "当前金币：0", 13, COL_CYAN, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	var close_btn := _make_btn(_forge_panel, Vector2(672, 18), Vector2(120, 32), "关闭 Esc", 13, false)
	close_btn.pressed.connect(func() -> void: _invoke("on_close_forge"))

	_forge_grid = GridContainer.new()
	_forge_grid.position = Vector2(30, 86)
	_forge_grid.size = Vector2(760, 314)
	_forge_grid.columns = 3
	_forge_grid.add_theme_constant_override("h_separation", 14)
	_forge_grid.add_theme_constant_override("v_separation", 14)
	_forge_panel.add_child(_forge_grid)


func _build_pause() -> void:
	_pause_panel = _make_panel(Vector2(360, 290))
	_make_label(_pause_panel, Vector2(20, 22), Vector2(320, 38), "游戏暂停", 28, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	var resume_btn := _make_btn(_pause_panel, Vector2(70, 82), Vector2(220, 44), "继续探险", 16, true)
	resume_btn.pressed.connect(func() -> void: _invoke("on_resume"))
	var restart_btn := _make_btn(_pause_panel, Vector2(70, 140), Vector2(220, 44), "重开本关", 16, false)
	restart_btn.pressed.connect(func() -> void: _invoke("on_restart"))
	var home_btn := _make_btn(_pause_panel, Vector2(70, 198), Vector2(220, 44), "返回主菜单", 16, false)
	home_btn.pressed.connect(func() -> void: _invoke("on_home"))


func _build_result() -> void:
	_result_panel = _make_panel(Vector2(480, 320))
	_result_title = _make_label(_result_panel, Vector2(24, 24), Vector2(432, 42), "", 28, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_result_stats = _make_label(_result_panel, Vector2(48, 86), Vector2(384, 130), "", 16, COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

	var retry_btn := _make_btn(_result_panel, Vector2(54, 240), Vector2(174, 44), "再来一局", 16, true)
	retry_btn.pressed.connect(func() -> void: _invoke("on_start"))
	var home_btn := _make_btn(_result_panel, Vector2(252, 240), Vector2(174, 44), "返回主菜单", 16, false)
	home_btn.pressed.connect(func() -> void: _invoke("on_home"))


func _make_panel(sz: Vector2) -> Panel:
	var p := Panel.new()
	p.size = sz
	p.position = Vector2(floorf((1280.0 - sz.x) * 0.5), floorf((720.0 - sz.y) * 0.5))
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p.add_theme_stylebox_override("panel", _style_panel)
	add_child(p)
	return p


func _get_tex(key: String) -> Texture2D:
	var val: Variant = _textures.get(key, null)
	return val as Texture2D if val is Texture2D else null


func _tex_box(key: String, margin: float, fallback_bg: Color, fallback_border: Color) -> StyleBox:
	var tex := _get_tex(key)
	if tex != null:
		var sb := StyleBoxTexture.new()
		sb.texture = tex
		sb.texture_margin_left = margin
		sb.texture_margin_right = margin
		sb.texture_margin_top = margin
		sb.texture_margin_bottom = margin
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		return sb
	var flat := StyleBoxFlat.new()
	flat.bg_color = fallback_bg
	flat.border_width_left = 2
	flat.border_width_right = 2
	flat.border_width_top = 2
	flat.border_width_bottom = 2
	flat.border_color = fallback_border
	flat.corner_radius_top_left = 0
	flat.corner_radius_top_right = 0
	flat.corner_radius_bottom_left = 0
	flat.corner_radius_bottom_right = 0
	return flat


func _make_icon(parent: Node, pos: Vector2, sz: Vector2, tex: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.position = pos
	rect.size = sz
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture = tex
	parent.add_child(rect)
	return rect


func _make_label(
	parent: Node,
	pos: Vector2,
	sz: Vector2,
	text_value: String,
	font_size: int,
	color_value: Color,
	align: HorizontalAlignment,
	valign: VerticalAlignment,
	clip: bool = false
) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = sz
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = clip
	label.horizontal_alignment = align
	label.vertical_alignment = valign
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_value)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _make_btn(parent: Node, pos: Vector2, sz: Vector2, text_value: String, font_size: int, primary: bool) -> Button:
	var btn := Button.new()
	btn.position = pos
	btn.size = sz
	btn.text = text_value
	btn.focus_mode = Control.FOCUS_NONE
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_stylebox_override("normal", _style_btn_primary if primary else _style_btn)
	btn.add_theme_stylebox_override("hover", _style_btn_hover)
	btn.add_theme_stylebox_override("pressed", _style_btn_primary)
	btn.add_theme_color_override("font_color", COL_CREAM)
	btn.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_outline_color", INK)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_font_size_override("font_size", font_size)
	parent.add_child(btn)
	return btn


func _rarity_color(rarity: String) -> Color:
	var col_var: Variant = RARITY_COLORS.get(rarity, COL_CREAM)
	return col_var as Color if col_var is Color else COL_CREAM


func _invoke(key: String, args: Array = []) -> void:
	if not _callbacks.has(key):
		return
	var cb: Callable = _callbacks[key]
	if args.is_empty():
		cb.call()
	else:
		cb.callv(args)
