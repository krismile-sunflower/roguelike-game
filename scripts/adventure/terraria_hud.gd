extends CanvasLayer

const INK := Color("#0d0b16")
const COL_GOLD := Color("#f4b41b")
const COL_GOLD_BRIGHT := Color("#ffe787")
const COL_CREAM := Color("#fff6c9")
const COL_MUTED := Color("#b8b5d1")
const COL_CYAN := Color("#2ce8f5")
const COL_RUBY := Color("#e43b44")
const COL_RUBY_DARK := Color("#9e2835")
const COL_ORANGE := Color("#f47e1b")
const COL_BLUE_BG := Color(0.173, 0.263, 0.510, 0.78)
const COL_BLUE_RIM := Color("#5c85d6")
const COL_PANEL_BG := Color(0.110, 0.149, 0.290, 0.88)

const HOTBAR_ITEMS: Array[Dictionary] = [
	{"id": "sword", "name": "余烬阔剑", "icon": "ic_sword", "hint": "左键挥砍"},
	{"id": "staff", "name": "星辉法杖", "icon": "ic_staff", "hint": "左键施法 · 1魔力"},
	{"id": "bow", "name": "焰羽长弓", "icon": "ic_bow", "hint": "左键射击"},
	{"id": "potion", "name": "生命药水", "icon": "ic_potion", "hint": "左键 / H 饮用 +40"},
	{"id": "ward", "name": "护佑圣印", "icon": "ic_ward", "hint": "左键激活护盾"},
]

const SKILL_DEFS: Array[Dictionary] = [
	{"id": "dash", "key": "Shift", "icon": "ic_dash"},
	{"id": "beam", "key": "Q", "icon": "ic_beam"},
	{"id": "whirl", "key": "E", "icon": "ic_whirl"},
	{"id": "parry", "key": "F", "icon": "ic_parry"},
]

const HP_PER_HEART := 20
const MAX_HEARTS_PER_ROW := 10
const MAX_STARS_PER_ROW := 10

var _textures: Dictionary = {}
var _callbacks: Dictionary = {}

var _style_slot: StyleBox
var _style_slot_selected: StyleBox
var _style_slot_skill: StyleBox
var _style_panel: StyleBox
var _style_btn: StyleBox
var _style_btn_hover: StyleBox
var _style_btn_primary: StyleBox

var _root: Control
var _top_left_root: Control
var _top_center_root: Control
var _top_right_root: Control

var _selected_title_label: Label
var _hotbar_slots: Array[Dictionary] = []
var _skill_tiles: Array[Dictionary] = []

var _stage_title_label: Label
var _clock_btn: Button
var _progress_fill: ColorRect
var _hero_marker: TextureRect
var _progress_rail_x := 42.0
var _progress_rail_w := 320.0
var _combo_label: Label
var _mini_equip_slots: Array[Dictionary] = []

var _hp_text_label: Label
var _heart_root: Control
var _heart_icons: Array[TextureRect] = []
var _mana_label: Label
var _mana_root: Control
var _mana_icons: Array[TextureRect] = []
var _coin_row: Control
var _coin_label: Label
var _btn_row: Control
var _night_bonus_lbl: Label

var _boss_root: Control
var _boss_fill_main: ColorRect
var _boss_fill_top: ColorRect
var _boss_label: Label

var _banner_label: Label
var _banner_timer := 0.0
var _banner_duration := 1.6


func _ready() -> void:
	layer = 10


func _process(delta: float) -> void:
	if _banner_timer > 0.0 and _banner_label != null:
		_banner_timer = maxf(_banner_timer - delta, 0.0)
		var alpha := 1.0
		if _banner_timer < 0.45:
			alpha = _banner_timer / 0.45
		_banner_label.modulate.a = clampf(alpha, 0.0, 1.0)
		if _banner_timer <= 0.0:
			_banner_label.visible = false


func setup(textures: Dictionary, callbacks: Dictionary) -> void:
	_textures = textures
	_callbacks = callbacks
	for child in get_children():
		child.queue_free()
	_hotbar_slots.clear()
	_skill_tiles.clear()
	_mini_equip_slots.clear()
	_heart_icons.clear()
	_mana_icons.clear()

	_style_slot = _tex_box("t_slot", 6.0, COL_BLUE_BG, COL_BLUE_RIM)
	_style_slot_selected = _tex_box("t_slot_selected", 6.0, Color(0.32, 0.26, 0.08, 0.90), COL_GOLD)
	_style_slot_skill = _tex_box("t_slot_skill", 6.0, Color(0.114, 0.133, 0.251, 0.84), Color("#3a4b7c"))
	_style_panel = _tex_box("t_panel", 8.0, COL_PANEL_BG, COL_BLUE_RIM)
	_style_btn = _tex_box("t_btn", 6.0, COL_BLUE_BG, COL_BLUE_RIM)
	_style_btn_hover = _tex_box("t_btn_hover", 6.0, Color(0.26, 0.38, 0.68, 0.92), COL_GOLD_BRIGHT)
	_style_btn_primary = _tex_box("t_btn_primary", 6.0, Color(0.71, 0.47, 0.25, 0.95), COL_GOLD)

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_top_left()
	_build_top_center()
	_build_top_right()
	_build_boss_bar()
	_build_banner()


func _build_top_left() -> void:
	_top_left_root = Control.new()
	_top_left_root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_top_left_root.offset_left = 0.0
	_top_left_root.offset_top = 0.0
	_top_left_root.offset_right = 420.0
	_top_left_root.offset_bottom = 140.0
	_top_left_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_left_root)

	_selected_title_label = _make_label(
		_top_left_root,
		Vector2(14, 8),
		Vector2(400, 20),
		"余烬阔剑  [左键挥砍]",
		12,
		COL_GOLD_BRIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		VERTICAL_ALIGNMENT_CENTER,
		true
	)

	# 5 translucent Terraria pixel hotbar slots (48x48, selected 54x54)
	for i in range(HOTBAR_ITEMS.size()):
		var item_def: Dictionary = HOTBAR_ITEMS[i]
		var center := Vector2(38.0 + float(i) * 54.0, 56.0)
		var btn := Button.new()
		btn.position = center - Vector2(24, 24)
		btn.size = Vector2(48, 48)
		btn.focus_mode = Control.FOCUS_NONE
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.add_theme_stylebox_override("normal", _style_slot)
		btn.add_theme_stylebox_override("hover", _style_slot_selected)
		btn.add_theme_stylebox_override("pressed", _style_slot_selected)
		_top_left_root.add_child(btn)

		var icon := _make_icon(btn, Vector2(8, 8), Vector2(32, 32), _get_tex(str(item_def["icon"])))
		var key_lbl := _make_label(btn, Vector2(4, 2), Vector2(14, 14), str(i + 1), 9, COL_MUTED, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		var count_lbl := _make_label(btn, Vector2(16, 30), Vector2(28, 15), "", 11, COL_CREAM, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_BOTTOM)
		count_lbl.visible = false

		var slot_idx := i
		btn.pressed.connect(func() -> void:
			if _callbacks.has("on_hotbar_clicked"):
				_callbacks["on_hotbar_clicked"].call(slot_idx)
		)

		_hotbar_slots.append({
			"button": btn,
			"center": center,
			"icon": icon,
			"key_lbl": key_lbl,
			"count_lbl": count_lbl,
		})

	# 4 compact 38x38 skill tiles directly below hotbar
	for j in range(SKILL_DEFS.size()):
		var sk: Dictionary = SKILL_DEFS[j]
		var sk_id := str(sk["id"])
		var sk_key := str(sk["key"])
		var tx := 14.0 + float(j) * 44.0
		var s_btn := Button.new()
		s_btn.position = Vector2(tx, 90)
		s_btn.size = Vector2(38, 38)
		s_btn.focus_mode = Control.FOCUS_NONE
		btn_style_init_skill(s_btn)
		_top_left_root.add_child(s_btn)

		_make_icon(s_btn, Vector2(7, 9), Vector2(24, 24), _get_tex(str(sk["icon"])))
		_make_label(s_btn, Vector2(3, 1), Vector2(32, 11), sk_key, 8, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)

		var cd_mask := ColorRect.new()
		cd_mask.position = Vector2(2, 2)
		cd_mask.size = Vector2(34, 0)
		cd_mask.color = Color(0.051, 0.043, 0.086, 0.72)
		cd_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s_btn.add_child(cd_mask)

		var cd_lbl := _make_label(s_btn, Vector2(0, 11), Vector2(38, 18), "", 10, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		cd_lbl.visible = false

		s_btn.pressed.connect(func() -> void:
			if _callbacks.has("on_skill_clicked"):
				_callbacks["on_skill_clicked"].call(sk_id)
		)

		_skill_tiles.append({
			"id": sk_id,
			"button": s_btn,
			"cd_mask": cd_mask,
			"cd_lbl": cd_lbl,
		})

	# Compact 3-slot mini equipment strip (Flight / Armor / Accessory)
	var eq_keys: Array[String] = ["flight", "armor", "accessory"]
	var eq_tags: Array[String] = ["翼", "甲", "饰"]
	for e_i in range(eq_keys.size()):
		var ex := 200.0 + float(e_i) * 38.0
		var e_btn := Button.new()
		e_btn.position = Vector2(ex, 92)
		e_btn.size = Vector2(34, 34)
		e_btn.focus_mode = Control.FOCUS_NONE
		btn_style_init_skill(e_btn)
		_top_left_root.add_child(e_btn)

		var e_icon := _make_icon(e_btn, Vector2(5, 5), Vector2(24, 24), null)
		e_icon.visible = false
		var e_tag := _make_label(e_btn, Vector2(0, 0), Vector2(34, 34), eq_tags[e_i], 10, Color("#6a668c"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		e_btn.pressed.connect(func() -> void:
			if _callbacks.has("on_toggle_relics"):
				_callbacks["on_toggle_relics"].call()
		)
		_mini_equip_slots.append({
			"slot": eq_keys[e_i],
			"button": e_btn,
			"icon": e_icon,
			"tag": e_tag,
		})


func _build_top_center() -> void:
	_top_center_root = Control.new()
	_top_center_root.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_top_center_root.offset_left = -202.0
	_top_center_root.offset_top = 8.0
	_top_center_root.offset_right = 202.0
	_top_center_root.offset_bottom = 96.0
	_top_center_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_center_root)

	var banner_panel := Panel.new()
	banner_panel.position = Vector2(0, 0)
	banner_panel.size = Vector2(404, 54)
	banner_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	banner_panel.add_theme_stylebox_override("panel", _style_panel)
	banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_center_root.add_child(banner_panel)

	_stage_title_label = _make_label(
		banner_panel,
		Vector2(14, 4),
		Vector2(250, 22),
		"第 1 关 · 枯井林畔",
		13,
		COL_GOLD_BRIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		VERTICAL_ALIGNMENT_CENTER,
		true
	)

	_clock_btn = _make_btn(banner_panel, Vector2(270, 4), Vector2(122, 20), "☀ 08:24", 11, false)
	_clock_btn.pressed.connect(func() -> void:
		if _callbacks.has("on_toggle_night"):
			_callbacks["on_toggle_night"].call()
	)

	var rail_outline := ColorRect.new()
	rail_outline.position = Vector2(_progress_rail_x - 1.0, 34)
	rail_outline.size = Vector2(_progress_rail_w + 2.0, 8)
	rail_outline.color = INK
	rail_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_panel.add_child(rail_outline)

	var rail_bg := ColorRect.new()
	rail_bg.position = Vector2(1, 1)
	rail_bg.size = Vector2(_progress_rail_w, 6)
	rail_bg.color = Color("#1c264a")
	rail_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_outline.add_child(rail_bg)

	_progress_fill = ColorRect.new()
	_progress_fill.position = Vector2(0, 0)
	_progress_fill.size = Vector2(0, 6)
	_progress_fill.color = COL_GOLD
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_bg.add_child(_progress_fill)

	var fill_hi := ColorRect.new()
	fill_hi.set_anchors_preset(Control.PRESET_TOP_WIDE)
	fill_hi.offset_bottom = 2.0
	fill_hi.color = COL_GOLD_BRIGHT
	fill_hi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_fill.add_child(fill_hi)

	_make_icon(banner_panel, Vector2(_progress_rail_x + _progress_rail_w + 6.0, 30), Vector2(16, 16), _get_tex("t_boss_skull"))
	_hero_marker = _make_icon(banner_panel, Vector2(_progress_rail_x - 8.0, 30), Vector2(16, 16), _get_tex("t_hero_marker"))

	_combo_label = _make_label(
		_top_center_root,
		Vector2(102, 58),
		Vector2(200, 24),
		"",
		14,
		COL_GOLD_BRIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		VERTICAL_ALIGNMENT_CENTER
	)
	_combo_label.visible = false


func _build_top_right() -> void:
	_top_right_root = Control.new()
	_top_right_root.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_top_right_root.offset_left = -340.0
	_top_right_root.offset_top = 0.0
	_top_right_root.offset_right = -14.0
	_top_right_root.offset_bottom = 210.0
	_top_right_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_top_right_root)

	_hp_text_label = _make_label(
		_top_right_root,
		Vector2(0, 8),
		Vector2(326, 18),
		"生命 100 / 100",
		12,
		COL_CREAM,
		HORIZONTAL_ALIGNMENT_RIGHT,
		VERTICAL_ALIGNMENT_CENTER
	)

	_heart_root = Control.new()
	_heart_root.position = Vector2(10, 28)
	_heart_root.size = Vector2(316, 48)
	_heart_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_right_root.add_child(_heart_root)
	_ensure_heart_pool(20)

	_mana_label = _make_label(
		_top_right_root,
		Vector2(0, 56),
		Vector2(80, 20),
		"魔力",
		11,
		Color("#a8f7ff"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		VERTICAL_ALIGNMENT_CENTER
	)

	_mana_root = Control.new()
	_mana_root.position = Vector2(10, 56)
	_mana_root.size = Vector2(316, 20)
	_mana_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_right_root.add_child(_mana_root)
	_ensure_mana_pool(10)

	_coin_row = Control.new()
	_coin_row.position = Vector2(206, 80)
	_coin_row.size = Vector2(120, 20)
	_coin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_right_root.add_child(_coin_row)
	_make_icon(_coin_row, Vector2(60, 1), Vector2(18, 18), _get_tex("t_coin"))
	_coin_label = _make_label(_coin_row, Vector2(82, 0), Vector2(38, 20), "0", 12, COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_CENTER)

	_btn_row = Control.new()
	_btn_row.position = Vector2(160, 104)
	_btn_row.size = Vector2(166, 28)
	_btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_right_root.add_child(_btn_row)

	var relic_btn := _make_btn(_btn_row, Vector2(0, 0), Vector2(84, 26), "装备 Tab", 10, false)
	relic_btn.pressed.connect(func() -> void:
		if _callbacks.has("on_toggle_relics"):
			_callbacks["on_toggle_relics"].call()
	)
	var pause_btn := _make_btn(_btn_row, Vector2(90, 0), Vector2(76, 26), "暂停 Esc", 10, false)
	pause_btn.pressed.connect(func() -> void:
		if _callbacks.has("on_pause"):
			_callbacks["on_pause"].call()
	)

	_night_bonus_lbl = _make_label(
		_top_right_root,
		Vector2(146, 132),
		Vector2(180, 16),
		"暗夜余烬 · 掉率 +30%",
		10,
		Color("#a8f7ff"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		VERTICAL_ALIGNMENT_CENTER
	)
	_night_bonus_lbl.visible = false


func _build_boss_bar() -> void:
	_boss_root = Control.new()
	_boss_root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_boss_root.offset_left = -260.0
	_boss_root.offset_right = 260.0
	_boss_root.offset_top = -54.0
	_boss_root.offset_bottom = -24.0
	_boss_root.visible = false
	_boss_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_boss_root)

	var frame := Panel.new()
	frame.size = Vector2(520, 30)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_theme_stylebox_override("panel", _style_panel)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_root.add_child(frame)

	var trough := ColorRect.new()
	trough.position = Vector2(6, 6)
	trough.size = Vector2(508, 18)
	trough.color = Color("#171426")
	trough.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(trough)

	_boss_fill_main = ColorRect.new()
	_boss_fill_main.position = Vector2(0, 0)
	_boss_fill_main.size = Vector2(508, 18)
	_boss_fill_main.color = COL_RUBY
	_boss_fill_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trough.add_child(_boss_fill_main)

	var boss_bottom_shade := ColorRect.new()
	boss_bottom_shade.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	boss_bottom_shade.offset_top = -4.0
	boss_bottom_shade.color = COL_RUBY_DARK
	boss_bottom_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_fill_main.add_child(boss_bottom_shade)

	_boss_fill_top = ColorRect.new()
	_boss_fill_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_boss_fill_top.offset_bottom = 4.0
	_boss_fill_top.color = COL_ORANGE
	_boss_fill_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_fill_main.add_child(_boss_fill_top)

	_make_icon(_boss_root, Vector2(10, 4), Vector2(22, 22), _get_tex("t_boss_skull"))
	_boss_label = _make_label(_boss_root, Vector2(36, 3), Vector2(474, 24), "", 12, COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)


func _build_banner() -> void:
	_banner_label = Label.new()
	_banner_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner_label.offset_left = -300.0
	_banner_label.offset_right = 300.0
	_banner_label.offset_top = 78.0
	_banner_label.offset_bottom = 112.0
	_banner_label.text = ""
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_banner_label.add_theme_font_size_override("font_size", 18)
	_banner_label.add_theme_color_override("font_color", COL_GOLD_BRIGHT)
	_banner_label.add_theme_color_override("font_outline_color", INK)
	_banner_label.add_theme_constant_override("outline_size", 2)
	_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_label.visible = false
	_root.add_child(_banner_label)


func _ensure_heart_pool(needed: int) -> void:
	while _heart_icons.size() < needed:
		var h := _make_icon(_heart_root, Vector2.ZERO, Vector2(22, 22), _get_tex("t_heart_full"))
		h.visible = false
		_heart_icons.append(h)


func _ensure_mana_pool(needed: int) -> void:
	while _mana_icons.size() < needed:
		var s := _make_icon(_mana_root, Vector2.ZERO, Vector2(20, 20), _get_tex("t_mana_full"))
		s.visible = false
		_mana_icons.append(s)


func update_hud(state: Dictionary, stage_name: String, progress_ratio: float) -> void:
	var selected := clampi(int(state.get("selected_slot", 0)), 0, HOTBAR_ITEMS.size() - 1)
	var ward_active := bool(state.get("ward_active", false))

	# Resolve dynamic weapon defs for slots 0..2
	var melee_def_var: Variant = state.get("melee_def", {})
	var staff_def_var: Variant = state.get("staff_def", {})
	var bow_def_var: Variant = state.get("bow_def", {})
	var dyn_defs: Array[Dictionary] = [
		melee_def_var as Dictionary if melee_def_var is Dictionary else {},
		staff_def_var as Dictionary if staff_def_var is Dictionary else {},
		bow_def_var as Dictionary if bow_def_var is Dictionary else {},
	]
	var sel_name := str(HOTBAR_ITEMS[selected]["name"])
	var sel_hint := str(HOTBAR_ITEMS[selected]["hint"])
	if selected < dyn_defs.size() and not dyn_defs[selected].is_empty():
		var sd: Dictionary = dyn_defs[selected]
		sel_name = str(sd.get("name", sel_name))
		sel_hint = str(sd.get("desc", sel_hint))
	_selected_title_label.text = sel_name + "  [" + sel_hint + "]" + ("  · 护盾中" if ward_active else "")
	_selected_title_label.add_theme_color_override("font_color", COL_CYAN if ward_active else COL_GOLD_BRIGHT)

	# Hotbar slots
	var counts: Array = state.get("hotbar_counts", [-1, -1, -1, 0, 0])
	for i in range(_hotbar_slots.size()):
		var slot: Dictionary = _hotbar_slots[i]
		var btn: Button = slot["button"]
		var center: Vector2 = slot["center"]
		var icon: TextureRect = slot["icon"]
		var key_lbl: Label = slot["key_lbl"]
		var count_lbl: Label = slot["count_lbl"]
		var is_sel := i == selected
		var sz := Vector2(54, 54) if is_sel else Vector2(48, 48)
		btn.size = sz
		btn.position = center - sz * 0.5
		btn.z_index = 2 if is_sel else 0
		btn.add_theme_stylebox_override("normal", _style_slot_selected if is_sel else _style_slot)
		icon.position = (sz - Vector2(32, 32)) * 0.5
		if i < dyn_defs.size() and not dyn_defs[i].is_empty():
			var icon_key := str(dyn_defs[i].get("icon", HOTBAR_ITEMS[i]["icon"]))
			var icon_tex := _get_tex(icon_key)
			if icon_tex != null:
				icon.texture = icon_tex
		else:
			icon.texture = _get_tex(str(HOTBAR_ITEMS[i]["icon"]))
		key_lbl.add_theme_color_override("font_color", COL_GOLD_BRIGHT if is_sel else COL_MUTED)

		var c_val := int(counts[i]) if i < counts.size() else -1
		if c_val >= 0:
			count_lbl.visible = true
			count_lbl.text = str(c_val)
			count_lbl.position = Vector2(sz.x - 32.0, sz.y - 18.0)
			count_lbl.add_theme_color_override("font_color", COL_CREAM if c_val > 0 else Color("#6a668c"))
			icon.modulate = Color.WHITE if c_val > 0 else Color(0.55, 0.55, 0.65, 0.72)
		else:
			count_lbl.visible = false
			icon.modulate = Color.WHITE

		if i == 4 and ward_active:
			icon.modulate = Color(0.75, 1.0, 1.0, 1.0)

	# Skill tiles
	var cds: Dictionary = state.get("skill_cds", {})
	var max_cds: Dictionary = state.get("skill_max_cds", {})
	for tile in _skill_tiles:
		var sid := str(tile["id"])
		var cd := float(cds.get(sid, 0.0))
		var cd_max := maxf(float(max_cds.get(sid, 1.0)), 0.1)
		var cd_mask: ColorRect = tile["cd_mask"]
		var cd_lbl: Label = tile["cd_lbl"]
		if cd > 0.05:
			var ratio := clampf(cd / cd_max, 0.0, 1.0)
			cd_mask.position = Vector2(2, floorf(2.0 + 34.0 * (1.0 - ratio)))
			cd_mask.size = Vector2(34, ceilf(34.0 * ratio))
			cd_lbl.visible = true
			cd_lbl.text = str(snappedf(cd, 0.1))
		else:
			cd_mask.size = Vector2(34, 0)
			cd_lbl.visible = false

	# Mini Equipment Strip (flight / armor / accessory)
	var eq_var: Variant = state.get("equipped_gear", {})
	var eq_map: Dictionary = eq_var as Dictionary if eq_var is Dictionary else {}
	for e_slot in _mini_equip_slots:
		var slot_key := str(e_slot["slot"])
		var e_icon: TextureRect = e_slot["icon"]
		var e_tag: Label = e_slot["tag"]
		var e_btn: Button = e_slot["button"]
		var gid := str(eq_map.get(slot_key, ""))
		var e_tex: Texture2D = null
		if gid != "":
			e_tex = _get_tex("ic_" + gid)
		if e_tex != null:
			e_icon.texture = e_tex
			e_icon.visible = true
			e_tag.visible = false
			e_btn.add_theme_stylebox_override("normal", _style_slot)
		else:
			e_icon.texture = null
			e_icon.visible = false
			e_tag.visible = true
			e_btn.add_theme_stylebox_override("normal", _style_slot_skill)

	# Stage progress + clickable Sun/Moon clock
	_stage_title_label.text = stage_name
	if _clock_btn != null:
		_clock_btn.text = str(state.get("clock_text", "☀ 08:24"))
	var clamped_ratio := clampf(progress_ratio, 0.0, 1.0)
	_progress_fill.size = Vector2(floorf(_progress_rail_w * clamped_ratio), 6)
	_hero_marker.position = Vector2(floorf(_progress_rail_x + _progress_rail_w * clamped_ratio - 8.0), 30)

	# Combo badge
	if _combo_label != null:
		var combo := int(state.get("combo", 0))
		_combo_label.visible = combo >= 2
		if combo >= 2:
			_combo_label.text = "✦ %d 连击" % combo

	# Hearts (20 HP per heart; wraps cleanly past 200 HP)
	var hp := maxi(int(state.get("hp", 100)), 0)
	var max_hp := maxi(int(state.get("max_hp", 100)), HP_PER_HEART)
	_hp_text_label.text = "生命 " + str(hp) + " / " + str(max_hp)
	var total_hearts := mini(int(ceil(float(max_hp) / float(HP_PER_HEART))), 30)
	_ensure_heart_pool(total_hearts)
	var tex_hf := _get_tex("t_heart_full")
	var tex_hh := _get_tex("t_heart_half")
	var tex_he := _get_tex("t_heart_empty")
	var heart_rows := maxi(int(ceil(float(total_hearts) / float(MAX_HEARTS_PER_ROW))), 1)
	for h_i in range(_heart_icons.size()):
		var h_rect: TextureRect = _heart_icons[h_i]
		if h_i < total_hearts:
			var row := int(h_i / MAX_HEARTS_PER_ROW)
			var col := h_i % MAX_HEARTS_PER_ROW
			var row_count := mini(MAX_HEARTS_PER_ROW, total_hearts - row * MAX_HEARTS_PER_ROW)
			var row_width := float(row_count) * 24.0 - 2.0
			var rx := 316.0 - row_width + float(col) * 24.0
			var ry := float(row) * 24.0
			h_rect.position = Vector2(rx, ry)
			h_rect.visible = true
			var seg_hp := hp - h_i * HP_PER_HEART
			if seg_hp >= 15:
				h_rect.texture = tex_hf
			elif seg_hp >= 5:
				h_rect.texture = tex_hh
			else:
				h_rect.texture = tex_he
		else:
			h_rect.visible = false

	# Mana stars (positioned cleanly below heart rows)
	var mana_y := 30.0 + float(heart_rows) * 24.0
	_mana_root.position = Vector2(10, mana_y)
	var mana := maxi(int(state.get("mana", 5)), 0)
	var max_mana := maxi(int(state.get("max_mana", 5)), 1)
	var star_count := mini(max_mana, 20)
	_ensure_mana_pool(star_count)
	var tex_mf := _get_tex("t_mana_full")
	var tex_me := _get_tex("t_mana_empty")
	var star_rows := maxi(int(ceil(float(star_count) / float(MAX_STARS_PER_ROW))), 1)
	var first_row_stars := mini(MAX_STARS_PER_ROW, star_count)
	var first_row_w := float(first_row_stars) * 22.0 - 2.0
	if _mana_label != null:
		_mana_label.position = Vector2(maxf(0.0, 326.0 - first_row_w - 86.0), mana_y)
	for s_i in range(_mana_icons.size()):
		var s_rect: TextureRect = _mana_icons[s_i]
		if s_i < star_count:
			var s_row := int(s_i / MAX_STARS_PER_ROW)
			var s_col := s_i % MAX_STARS_PER_ROW
			var s_row_count := mini(MAX_STARS_PER_ROW, star_count - s_row * MAX_STARS_PER_ROW)
			var s_row_w := float(s_row_count) * 22.0 - 2.0
			s_rect.position = Vector2(316.0 - s_row_w + float(s_col) * 22.0, float(s_row) * 22.0)
			s_rect.texture = tex_mf if s_i < mana else tex_me
			s_rect.visible = true
		else:
			s_rect.visible = false

	# Coin badge + compact buttons nudged below mana
	var after_mana_y := mana_y + float(star_rows) * 22.0 + 4.0
	_coin_row.position = Vector2(206, after_mana_y)
	_coin_label.text = str(int(state.get("coins", 0)))
	_btn_row.position = Vector2(160, after_mana_y + 24.0)
	var is_night := bool(state.get("is_night_mode", false))
	if _night_bonus_lbl != null:
		_night_bonus_lbl.position = Vector2(146, after_mana_y + 54.0)
		_night_bonus_lbl.visible = is_night


func set_boss_bar(visible_flag: bool, boss_name: String = "", hp: int = 0, max_hp: int = 1) -> void:
	if _boss_root == null:
		return
	_boss_root.visible = visible_flag
	if not visible_flag:
		return
	var safe_max := maxi(max_hp, 1)
	var clamped_hp := clampi(hp, 0, safe_max)
	var ratio := float(clamped_hp) / float(safe_max)
	_boss_fill_main.size = Vector2(floorf(508.0 * ratio), 18)
	_boss_label.text = boss_name + "   " + str(clamped_hp) + " / " + str(safe_max)


func show_banner(text: String, color: Color = Color(1.0, 0.90, 0.45, 1.0)) -> void:
	if _banner_label == null:
		return
	_banner_label.text = text
	_banner_label.add_theme_color_override("font_color", color)
	_banner_label.modulate.a = 1.0
	_banner_label.visible = true
	_banner_timer = _banner_duration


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


func btn_style_init_skill(s_btn: Button) -> void:
	s_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s_btn.add_theme_stylebox_override("normal", _style_slot_skill)
	s_btn.add_theme_stylebox_override("hover", _style_slot_selected)
	s_btn.add_theme_stylebox_override("pressed", _style_slot_selected)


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
