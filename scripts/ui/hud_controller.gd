extends Control

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const MinimapView := preload("res://scripts/ui/minimap_view.gd")
const LoadoutRules := preload("res://scripts/loadout_rules.gd")
const ConsumableRules := preload("res://scripts/consumable_rules.gd")

const SKILL_KEYS: Array[String] = ["Shift", "F", "Q", "E", "C", "V"]
const MAX_HEART_PIPS := 10

var _textures: Dictionary = {}
var _callbacks: Dictionary = {}

var hero_avatar_frame: Panel
var hero_portrait_rect: TextureRect
var heart_icons: Array[TextureRect] = []
var hp_overflow_icon: TextureRect
var hp_label: Label
var shield_icon: TextureRect
var barrier_label: Label
var sword_icon: TextureRect
var atk_label: Label

var floor_plaque: Panel
var floor_title_label: Label
var depth_pips: Array[ColorRect] = []
var enemies_label: Label
var ember_label: Label
var score_label: Label

var action_dock: Panel
var skill_slots: Array[Dictionary] = []
var combo_pips: Array[ColorRect] = []
var combo_status_label: Label
var momentum_fill: ColorRect
var momentum_label: Label
var charge_chips_label: Label
var consumable_slots: Array[Dictionary] = []

var minimap_frame: Panel
var minimap_view: Control
var exit_badge: Panel
var exit_badge_label: Label
var alert_card: Panel
var alert_title_label: Label
var alert_sub_label: Label
var log_labels: Array[Label] = []

var tooltip_panel: Panel
var tooltip_title_label: Label
var tooltip_body_label: Label

var _last_skill_ids: Array[String] = ["dash", "guard", "thrust", "whirl", "crescent", "sunder"]
var _last_consumables: Array[Dictionary] = []

var _style_panel: StyleBox
var _style_slot_normal: StyleBox
var _style_slot_tech_ready: StyleBox
var _style_slot_cooling: StyleBox
var _style_slot_guard: StyleBox


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = Vector2(1280, 720)


func setup(textures: Dictionary, callbacks: Dictionary) -> void:
	_textures = textures
	_callbacks = callbacks
	UiTheme.init_textures(_textures)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_style_panel = UiTheme.texture_box("px_panel", 6.0, 6.0, Color.WHITE)
	if _style_panel == null:
		_style_panel = UiTheme.panel_style(UiTheme.PANEL_BG, UiTheme.BORDER_LIGHT, 0, 2)
	_style_slot_normal = UiTheme.texture_box("px_slot", 5.0, 5.0, Color.WHITE)
	if _style_slot_normal == null:
		_style_slot_normal = UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_STONE, 0, 2)
	_style_slot_tech_ready = UiTheme.texture_box("px_slot_active", 5.0, 5.0, Color.WHITE)
	if _style_slot_tech_ready == null:
		_style_slot_tech_ready = UiTheme.slot_style(UiTheme.SLOT_BG, UiTheme.BORDER_GOLD, 0, 2)
	_style_slot_cooling = UiTheme.texture_box("px_slot_cool", 5.0, 5.0, Color.WHITE)
	if _style_slot_cooling == null:
		_style_slot_cooling = UiTheme.slot_style(UiTheme.BG_DEEP, Color("#252238"), 0, 2)
	_style_slot_guard = UiTheme.texture_box("px_slot_guard", 5.0, 5.0, Color.WHITE)
	if _style_slot_guard == null:
		_style_slot_guard = UiTheme.slot_style(Color("#124f73"), UiTheme.ACCENT_CYAN, 0, 2)

	for child in get_children():
		child.queue_free()
	heart_icons.clear()
	skill_slots.clear()
	combo_pips.clear()
	consumable_slots.clear()
	depth_pips.clear()
	log_labels.clear()

	_build_hero_cluster()
	_build_floor_plaque()
	_build_minimap_cluster()
	_build_action_dock()
	_build_combat_toast()
	_build_tooltip()


func _build_hero_cluster() -> void:
	# 48x48 pixel avatar socket at (14, 12)
	hero_avatar_frame = Panel.new()
	hero_avatar_frame.position = Vector2(14, 12)
	hero_avatar_frame.size = Vector2(48, 48)
	hero_avatar_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_avatar_frame.add_theme_stylebox_override("panel", _style_slot_normal)
	hero_avatar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hero_avatar_frame)

	var avatar_tex: Texture2D = _textures.get("px_hero_avatar", null)
	if avatar_tex == null:
		avatar_tex = _textures.get("hero_portrait", null)
	hero_portrait_rect = UiTheme.make_pixel_icon(hero_avatar_frame, Vector2(5, 5), Vector2(38, 38), avatar_tex)

	# Pooled pixel heart HP row at (70, 14) for max_hp <= 10
	for i in range(MAX_HEART_PIPS):
		var heart := UiTheme.make_pixel_icon(self, Vector2(70.0 + float(i) * 22.0, 14), Vector2(20, 20), _textures.get("px_heart_full", null))
		heart_icons.append(heart)

	# Overflow heart + crisp numeric label for max_hp > 10
	hp_overflow_icon = UiTheme.make_pixel_icon(self, Vector2(70, 14), Vector2(20, 20), _textures.get("px_heart_full", null))
	hp_overflow_icon.visible = false
	hp_label = UiTheme.make_label(self, Vector2(94, 14), Vector2(120, 20), "8/8", 13, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	hp_label.visible = false

	# Pixel Shield Pip + number at (70, 38)
	shield_icon = UiTheme.make_pixel_icon(self, Vector2(70, 38), Vector2(18, 18), _textures.get("px_shield_pip", null))
	barrier_label = UiTheme.make_label(self, Vector2(90, 37), Vector2(28, 20), "0", 12, UiTheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)

	# Inline Sword icon + Attack & Archetype stats strip
	sword_icon = UiTheme.make_pixel_icon(self, Vector2(122, 40), Vector2(14, 14), _textures.get("px_sword_icon", null))
	atk_label = UiTheme.make_label(self, Vector2(139, 37), Vector2(280, 20), "攻 3-4 · 余烬狂刃", 12, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)


func _build_floor_plaque() -> void:
	floor_plaque = Panel.new()
	floor_plaque.position = Vector2(496, 10)
	floor_plaque.size = Vector2(288, 44)
	floor_plaque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_plaque.add_theme_stylebox_override("panel", _style_panel)
	floor_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor_plaque)

	floor_title_label = UiTheme.make_label(floor_plaque, Vector2(10, 4), Vector2(268, 24), "第一层：旧井门厅", 14, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)

	# 5 crisp 8x6 square depth pips centered below title inside plaque
	for i in range(5):
		var pip := ColorRect.new()
		pip.position = Vector2(112.0 + float(i) * 14.0, 31)
		pip.size = Vector2(8, 6)
		pip.color = UiTheme.BORDER_STONE
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		floor_plaque.add_child(pip)
		depth_pips.append(pip)

	# Compact icon counter strip at y = 56
	UiTheme.make_pixel_icon(self, Vector2(514, 59), Vector2(12, 12), _textures.get("px_skull_icon", null))
	enemies_label = UiTheme.make_label(self, Vector2(529, 55), Vector2(84, 20), "敌 0", 12, UiTheme.ACCENT_HP_LOW, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)

	UiTheme.make_pixel_icon(self, Vector2(616, 59), Vector2(12, 12), _textures.get("px_ember_pip", null))
	ember_label = UiTheme.make_label(self, Vector2(631, 55), Vector2(54, 20), "0/3", 12, UiTheme.ACCENT_EMBER, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)

	UiTheme.make_pixel_icon(self, Vector2(692, 59), Vector2(12, 12), _textures.get("px_coin_icon", null))
	score_label = UiTheme.make_label(self, Vector2(707, 55), Vector2(74, 20), "0", 12, UiTheme.ACCENT_BARRIER, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)


func _build_minimap_cluster() -> void:
	var build_btn := UiTheme.make_button(self, Vector2(1092, 12), Vector2(82, 28), "构筑 Tab", 11, false)
	build_btn.pressed.connect(func() -> void:
		if _callbacks.has("on_toggle_build"):
			_callbacks["on_toggle_build"].call()
	)

	var pause_btn := UiTheme.make_button(self, Vector2(1180, 12), Vector2(82, 28), "暂停 Esc", 11, false)
	pause_btn.pressed.connect(func() -> void:
		if _callbacks.has("on_pause"):
			_callbacks["on_pause"].call()
	)

	minimap_frame = Panel.new()
	minimap_frame.position = Vector2(1092, 46)
	minimap_frame.size = Vector2(170, 108)
	minimap_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimap_frame.add_theme_stylebox_override("panel", _style_panel)
	minimap_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap_frame)

	minimap_view = MinimapView.new()
	minimap_view.position = Vector2(9, 9)
	minimap_view.size = Vector2(152, 90)
	minimap_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimap_frame.add_child(minimap_view)

	exit_badge = Panel.new()
	exit_badge.position = Vector2(1092, 158)
	exit_badge.size = Vector2(170, 26)
	exit_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	exit_badge.add_theme_stylebox_override("panel", _style_slot_normal)
	exit_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(exit_badge)
	exit_badge_label = UiTheme.make_label(exit_badge, Vector2(4, 2), Vector2(162, 22), "清敌开启出口", 11, UiTheme.ACCENT_EMBER, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)

	alert_card = Panel.new()
	alert_card.position = Vector2(1092, 188)
	alert_card.size = Vector2(170, 42)
	alert_card.visible = false
	alert_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	alert_card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color("#171426"), UiTheme.ACCENT_DANGER, 0, 2))
	alert_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(alert_card)
	alert_title_label = UiTheme.make_label(alert_card, Vector2(8, 3), Vector2(154, 17), "", 11, UiTheme.ACCENT_HP_LOW, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
	alert_sub_label = UiTheme.make_label(alert_card, Vector2(8, 21), Vector2(154, 17), "", 10, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)


func _build_action_dock() -> void:
	action_dock = Panel.new()
	action_dock.position = Vector2(310, 646)
	action_dock.size = Vector2(660, 62)
	action_dock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	action_dock.add_theme_stylebox_override("panel", _style_panel)
	add_child(action_dock)

	# Left: 6 50x50 pixel skill sockets (x = 10..330)
	for i in range(6):
		var slot_x := 10.0 + float(i) * 54.0
		var slot_btn := Button.new()
		slot_btn.position = Vector2(slot_x, 6)
		slot_btn.size = Vector2(50, 50)
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_btn.add_theme_stylebox_override("normal", _style_slot_normal)
		slot_btn.add_theme_stylebox_override("hover", _style_slot_tech_ready)
		slot_btn.add_theme_stylebox_override("pressed", _style_slot_tech_ready)
		action_dock.add_child(slot_btn)

		var icon := UiTheme.make_pixel_icon(slot_btn, Vector2(9, 3), Vector2(32, 32), null)

		var key_w := 26.0 if i == 0 else 14.0
		var key_bg := ColorRect.new()
		key_bg.position = Vector2(2, 2)
		key_bg.size = Vector2(key_w, 12)
		key_bg.color = Color(0.051, 0.043, 0.086, 0.92)
		key_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(key_bg)

		var key_lbl := UiTheme.make_label(slot_btn, Vector2(2, 0), Vector2(key_w, 14), SKILL_KEYS[i], 9, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		var name_lbl := UiTheme.make_label(slot_btn, Vector2(2, 34), Vector2(46, 14), "", 9, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

		var cd_mask := ColorRect.new()
		cd_mask.position = Vector2(3, 3)
		cd_mask.size = Vector2(44, 0)
		cd_mask.color = Color(0.051, 0.043, 0.086, 0.80)
		cd_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(cd_mask)

		var cd_lbl := UiTheme.make_label(slot_btn, Vector2(2, 12), Vector2(46, 22), "", 13, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		cd_lbl.visible = false

		var idx := i
		slot_btn.pressed.connect(func() -> void:
			if idx < _last_skill_ids.size() and _callbacks.has("on_skill_clicked"):
				_callbacks["on_skill_clicked"].call(_last_skill_ids[idx])
		)
		slot_btn.mouse_entered.connect(func() -> void:
			if idx < _last_skill_ids.size() and _callbacks.has("on_skill_hover_enter"):
				_callbacks["on_skill_hover_enter"].call(_last_skill_ids[idx])
			_show_skill_tooltip(idx, slot_btn)
		)
		slot_btn.mouse_exited.connect(func() -> void:
			if _callbacks.has("on_skill_hover_exit"):
				_callbacks["on_skill_hover_exit"].call()
			hide_tooltip()
		)

		skill_slots.append({
			"button": slot_btn,
			"icon": icon,
			"key_lbl": key_lbl,
			"name_lbl": name_lbl,
			"cd_mask": cd_mask,
			"cd_lbl": cd_lbl,
		})

	# Center: Combo pips + status + sharp pixel momentum bar + charge chips (x = 340..482)
	var gauge_box := Control.new()
	gauge_box.position = Vector2(340, 2)
	gauge_box.size = Vector2(142, 58)
	gauge_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_dock.add_child(gauge_box)

	for c in range(3):
		var c_pip := ColorRect.new()
		c_pip.position = Vector2(6.0 + float(c) * 14.0, 8)
		c_pip.size = Vector2(10, 9)
		c_pip.color = UiTheme.BORDER_STONE
		c_pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gauge_box.add_child(c_pip)
		combo_pips.append(c_pip)

	combo_status_label = UiTheme.make_label(gauge_box, Vector2(48, 3), Vector2(88, 17), "蓄势", 10, UiTheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_CENTER)

	var mom_border := ColorRect.new()
	mom_border.position = Vector2(5, 22)
	mom_border.size = Vector2(132, 16)
	mom_border.color = UiTheme.BORDER_STONE
	mom_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge_box.add_child(mom_border)

	var mom_bg := ColorRect.new()
	mom_bg.position = Vector2(1, 1)
	mom_bg.size = Vector2(130, 14)
	mom_bg.color = UiTheme.BG_DEEP
	mom_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mom_border.add_child(mom_bg)

	momentum_fill = ColorRect.new()
	momentum_fill.position = Vector2(0, 0)
	momentum_fill.size = Vector2(0, 14)
	momentum_fill.color = UiTheme.ACCENT_EMBER
	momentum_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mom_bg.add_child(momentum_fill)

	momentum_label = UiTheme.make_label(mom_bg, Vector2(0, -1), Vector2(130, 16), "战意 0/3", 10, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	charge_chips_label = UiTheme.make_label(gauge_box, Vector2(5, 40), Vector2(132, 16), "", 10, UiTheme.ACCENT_CYAN, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER, true)

	# Right: 3 50x50 pixel consumable sockets (x = 490..648)
	for j in range(3):
		var cx := 490.0 + float(j) * 54.0
		var c_btn := Button.new()
		c_btn.position = Vector2(cx, 6)
		c_btn.size = Vector2(50, 50)
		c_btn.focus_mode = Control.FOCUS_NONE
		c_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c_btn.add_theme_stylebox_override("normal", _style_slot_normal)
		c_btn.add_theme_stylebox_override("hover", _style_slot_tech_ready)
		c_btn.add_theme_stylebox_override("pressed", _style_slot_tech_ready)
		action_dock.add_child(c_btn)

		var c_icon := UiTheme.make_pixel_icon(c_btn, Vector2(9, 3), Vector2(32, 32), null)

		var c_key_bg := ColorRect.new()
		c_key_bg.position = Vector2(2, 2)
		c_key_bg.size = Vector2(14, 12)
		c_key_bg.color = Color(0.051, 0.043, 0.086, 0.92)
		c_key_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_btn.add_child(c_key_bg)

		UiTheme.make_label(c_btn, Vector2(2, 0), Vector2(14, 14), str(j + 1), 9, UiTheme.TEXT_TITLE, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)

		var c_name := UiTheme.make_label(c_btn, Vector2(2, 34), Vector2(30, 14), "空", 9, UiTheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
		var c_count := UiTheme.make_label(c_btn, Vector2(24, 33), Vector2(24, 15), "", 10, UiTheme.ACCENT_BARRIER, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_CENTER)

		var c_idx := j
		c_btn.pressed.connect(func() -> void:
			if _callbacks.has("on_consumable_clicked"):
				_callbacks["on_consumable_clicked"].call(c_idx)
		)
		c_btn.mouse_entered.connect(func() -> void:
			_show_consumable_tooltip(c_idx, c_btn)
		)
		c_btn.mouse_exited.connect(hide_tooltip)

		consumable_slots.append({
			"button": c_btn,
			"icon": c_icon,
			"name_lbl": c_name,
			"count_lbl": c_count,
		})


func _build_combat_toast() -> void:
	for k in range(3):
		var log_lbl := UiTheme.make_label(self, Vector2(14, 646.0 + float(k) * 20.0), Vector2(284, 20), "", 11, UiTheme.TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER, true)
		log_labels.append(log_lbl)


func _build_tooltip() -> void:
	tooltip_panel = Panel.new()
	tooltip_panel.size = Vector2(264, 92)
	tooltip_panel.z_index = 100
	tooltip_panel.visible = false
	tooltip_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_panel.add_theme_stylebox_override("panel", _style_panel)
	add_child(tooltip_panel)

	tooltip_title_label = UiTheme.make_label(tooltip_panel, Vector2(12, 10), Vector2(240, 22), "", 13, UiTheme.TEXT_TITLE)
	tooltip_body_label = UiTheme.make_label(tooltip_panel, Vector2(12, 34), Vector2(240, 48), "", 11, UiTheme.TEXT_PRIMARY)


func update_fast(cooldown_state: Dictionary) -> void:
	var cds: Array = cooldown_state.get("cooldowns", [])
	var max_cds: Array = cooldown_state.get("max_cooldowns", [])
	var guard_active := bool(cooldown_state.get("guard_active", false))

	for i in range(mini(skill_slots.size(), cds.size())):
		var slot: Dictionary = skill_slots[i]
		var cd := float(cds[i])
		var cd_max := maxf(float(max_cds[i]) if i < max_cds.size() else 1.0, 0.1)
		var cd_mask: ColorRect = slot["cd_mask"]
		var cd_lbl: Label = slot["cd_lbl"]
		var btn: Button = slot["button"]

		if i == 1 and guard_active:
			cd_mask.size = Vector2(44, 0)
			cd_lbl.visible = true
			cd_lbl.text = "格挡"
			cd_lbl.add_theme_font_size_override("font_size", 11)
			cd_lbl.add_theme_color_override("font_color", UiTheme.ACCENT_CYAN)
			btn.add_theme_stylebox_override("normal", _style_slot_guard)
		elif cd > 0.01:
			var ratio := clampf(cd / cd_max, 0.0, 1.0)
			cd_mask.position = Vector2(3, floorf(3.0 + 44.0 * (1.0 - ratio)))
			cd_mask.size = Vector2(44, ceilf(44.0 * ratio))
			cd_lbl.visible = true
			cd_lbl.text = str(snappedf(cd, 0.1))
			cd_lbl.add_theme_font_size_override("font_size", 13)
			cd_lbl.add_theme_color_override("font_color", UiTheme.TEXT_TITLE)
			btn.add_theme_stylebox_override("normal", _style_slot_cooling)
		else:
			cd_mask.size = Vector2(44, 0)
			cd_lbl.visible = false
			btn.add_theme_stylebox_override("normal", _style_slot_tech_ready if i >= 4 else _style_slot_normal)


func update_full(state: Dictionary) -> void:
	# HP Hearts (or overflow counter if max_hp > 10)
	var hp := int(state.get("hp", 8))
	var max_hp := maxi(int(state.get("max_hp", 8)), 1)
	var low_hp := hp <= maxi(2, int(ceil(float(max_hp) * 0.35)))
	var tex_heart_full: Texture2D = _textures.get("px_heart_full", null)
	var tex_heart_empty: Texture2D = _textures.get("px_heart_empty", null)

	if max_hp <= MAX_HEART_PIPS:
		hp_overflow_icon.visible = false
		hp_label.visible = false
		for h_i in range(heart_icons.size()):
			var h_rect: TextureRect = heart_icons[h_i]
			if h_i < max_hp:
				h_rect.visible = true
				h_rect.texture = tex_heart_full if h_i < hp else tex_heart_empty
				h_rect.modulate = Color(1.0, 0.78, 0.78, 1.0) if (h_i < hp and low_hp) else Color.WHITE
			else:
				h_rect.visible = false
	else:
		for h_rect in heart_icons:
			h_rect.visible = false
		hp_overflow_icon.visible = true
		hp_overflow_icon.texture = tex_heart_full if hp > 0 else tex_heart_empty
		hp_label.visible = true
		hp_label.text = str(hp) + "/" + str(max_hp)
		hp_label.add_theme_color_override("font_color", UiTheme.ACCENT_HP_LOW if low_hp else UiTheme.TEXT_PRIMARY)

	# Shield pip
	var barrier := int(state.get("barrier", 0))
	barrier_label.text = str(barrier)
	barrier_label.add_theme_color_override("font_color", UiTheme.ACCENT_CYAN if barrier > 0 else UiTheme.TEXT_DIM)
	shield_icon.modulate = Color.WHITE if barrier > 0 else Color(0.65, 0.65, 0.75, 0.60)

	# Attack & Archetype single-line stats strip
	var atk := int(state.get("attack", 2))
	var crit_pct := int(round(float(state.get("crit_chance", 0.0)) * 100.0))
	var arch_name := str(state.get("archetype_name", "余烬狂刃"))
	atk_label.text = "攻 " + str(atk) + "-" + str(atk + 1) + (" · 暴" + str(crit_pct) + "%" if crit_pct > 0 else "") + " · " + arch_name

	# Floor plaque & depth pips
	floor_title_label.text = str(state.get("floor_title", ""))
	var level_idx := int(state.get("level_index", 0))
	for i in range(depth_pips.size()):
		if i < level_idx:
			depth_pips[i].color = UiTheme.ACCENT_GREEN
		elif i == level_idx:
			depth_pips[i].color = UiTheme.BORDER_GOLD
		else:
			depth_pips[i].color = UiTheme.BORDER_STONE

	# Counter strip (enemies / ember / score)
	var enemy_cnt := int(state.get("enemy_count", 0))
	var elite_cnt := int(state.get("elite_count", 0))
	enemies_label.text = "敌 " + str(enemy_cnt) + ("(精" + str(elite_cnt) + ")" if elite_cnt > 0 else "")
	var ember_cnt := int(state.get("ember_shards", 0))
	ember_label.text = str(ember_cnt % 3) + "/3"
	score_label.text = str(state.get("score", 0))

	# Skills metadata
	var skill_ids: Array = state.get("skill_ids", _last_skill_ids)
	_last_skill_ids.clear()
	for raw_id in skill_ids:
		_last_skill_ids.append(str(raw_id))
	for i in range(mini(skill_slots.size(), _last_skill_ids.size())):
		var meta := LoadoutRules.get_skill_meta(_last_skill_ids[i])
		var slot: Dictionary = skill_slots[i]
		var name_lbl: Label = slot["name_lbl"]
		var icon: TextureRect = slot["icon"]
		name_lbl.text = str(meta.get("short_name", ""))
		var icon_key := str(meta.get("icon", "sword"))
		icon.texture = _textures.get(icon_key, null)

	# Combo & Momentum & Charges
	var combo := int(state.get("combo", 0))
	for c in range(combo_pips.size()):
		if c < combo:
			combo_pips[c].color = UiTheme.ACCENT_BARRIER if combo >= 2 else UiTheme.ACCENT_CYAN
		else:
			combo_pips[c].color = UiTheme.BORDER_STONE
	if combo >= 2:
		combo_status_label.text = "终结就绪"
		combo_status_label.add_theme_color_override("font_color", UiTheme.ACCENT_BARRIER)
	elif combo > 0:
		combo_status_label.text = "连击中"
		combo_status_label.add_theme_color_override("font_color", UiTheme.ACCENT_CYAN)
	else:
		combo_status_label.text = "蓄势"
		combo_status_label.add_theme_color_override("font_color", UiTheme.TEXT_DIM)

	var mom := int(state.get("momentum", 0))
	var max_mom := maxi(int(state.get("max_momentum", 3)), 1)
	momentum_fill.size = Vector2(floorf(130.0 * clampf(float(mom) / float(max_mom), 0.0, 1.0)), 14.0)
	momentum_fill.color = UiTheme.ACCENT_BARRIER if mom >= max_mom else UiTheme.ACCENT_EMBER
	momentum_label.text = "战意 " + str(mom) + "/" + str(max_mom)

	var chips: Array[String] = []
	if bool(state.get("shadow_crit_ready", false)):
		chips.append("必暴")
	if int(state.get("edge_charges", 0)) > 0:
		chips.append("刃" + str(int(state.get("edge_charges", 0))))
	if int(state.get("arc_charge", 0)) > 0:
		chips.append("弧" + str(int(state.get("arc_charge", 0))) + "/3")
	charge_chips_label.text = " ".join(chips)

	# Consumables
	_last_consumables = state.get("consumables", [])
	for j in range(consumable_slots.size()):
		var c_slot: Dictionary = consumable_slots[j]
		var c_icon: TextureRect = c_slot["icon"]
		var c_name: Label = c_slot["name_lbl"]
		var c_count: Label = c_slot["count_lbl"]
		var c_btn: Button = c_slot["button"]
		if j < _last_consumables.size() and str(_last_consumables[j].get("id", "")) != "" and int(_last_consumables[j].get("count", 0)) > 0:
			var item_id := str(_last_consumables[j]["id"])
			var count := int(_last_consumables[j]["count"])
			var def := ConsumableRules.get_def(item_id)
			c_icon.texture = _textures.get(str(def.get("icon", "item_potion")), null)
			c_icon.visible = true
			c_name.text = str(def.get("short_name", ""))
			c_name.add_theme_color_override("font_color", def.get("color", UiTheme.TEXT_PRIMARY))
			c_count.text = "×" + str(count)
			c_btn.add_theme_stylebox_override("normal", _style_slot_tech_ready)
		else:
			c_icon.texture = null
			c_icon.visible = false
			c_name.text = "空"
			c_name.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			c_count.text = ""
			c_btn.add_theme_stylebox_override("normal", _style_slot_normal)

	# Exit badge
	var exit_open := bool(state.get("exit_open", false))
	if exit_open:
		exit_badge.add_theme_stylebox_override("panel", _style_slot_tech_ready)
		exit_badge_label.text = "出口已开 · 踩门进下层"
		exit_badge_label.add_theme_color_override("font_color", UiTheme.TEXT_TITLE)
	else:
		exit_badge.add_theme_stylebox_override("panel", _style_slot_normal)
		exit_badge_label.text = "清敌以开启下层出口"
		exit_badge_label.add_theme_color_override("font_color", UiTheme.ACCENT_EMBER)

	# Dynamic tactical alert (visible ONLY when intent_count > 0 or player_status_text != "")
	var intent_count := int(state.get("intent_count", 0))
	var status_str := str(state.get("player_status_text", ""))
	if intent_count > 0:
		var intent_cn := UiTheme.intent_label_cn(str(state.get("intent_label", "")))
		var counter_hint := UiTheme.counter_hint_cn(str(state.get("counter_action", "")))
		alert_card.visible = true
		alert_card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color("#171426"), UiTheme.ACCENT_DANGER, 0, 2))
		alert_title_label.text = "⚠ " + intent_cn + " ×" + str(intent_count)
		alert_title_label.add_theme_color_override("font_color", UiTheme.ACCENT_HP_LOW)
		alert_sub_label.text = counter_hint
		alert_sub_label.add_theme_color_override("font_color", UiTheme.TEXT_TITLE)
	elif status_str != "":
		alert_card.visible = true
		alert_card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color("#171426"), UiTheme.BORDER_GOLD, 0, 2))
		alert_title_label.text = UiTheme.room_role_cn(str(state.get("room_role", "normal")))
		alert_title_label.add_theme_color_override("font_color", UiTheme.ACCENT_CYAN)
		alert_sub_label.text = status_str
		alert_sub_label.add_theme_color_override("font_color", UiTheme.ACCENT_EMBER)
	else:
		alert_card.visible = false

	# Frameless floating combat toast (3 lines fading 1.0 / 0.75 / 0.48)
	var logs: Array = state.get("logs", [])
	var alphas := [1.0, 0.75, 0.48]
	for k in range(log_labels.size()):
		if k < logs.size():
			var entry: Dictionary = logs[k]
			var base_col: Color = entry.get("color", UiTheme.TEXT_PRIMARY)
			log_labels[k].text = "• " + str(entry.get("text", ""))
			log_labels[k].add_theme_color_override("font_color", Color(base_col.r, base_col.g, base_col.b, alphas[k]))
		else:
			log_labels[k].text = ""

	# Minimap
	if minimap_view != null and state.has("minimap"):
		minimap_view.update_snapshot(state["minimap"])

	# Fast cooldown sync too
	if state.has("cooldown_state"):
		update_fast(state["cooldown_state"])


func _show_skill_tooltip(slot_index: int, anchor: Control) -> void:
	if slot_index < 0 or slot_index >= _last_skill_ids.size():
		return
	var meta := LoadoutRules.get_skill_meta(_last_skill_ids[slot_index])
	var key_name := SKILL_KEYS[slot_index]
	var title := "[" + key_name + "] " + str(meta.get("name", ""))
	var body := str(meta.get("summary", ""))
	_show_tooltip_near(anchor, title, body)


func _show_consumable_tooltip(slot_index: int, anchor: Control) -> void:
	if slot_index < 0 or slot_index >= _last_consumables.size():
		_show_tooltip_near(anchor, "[" + str(slot_index + 1) + "] 空消耗品槽", "拾取药水或战术道具后会自动放入此槽。")
		return
	var entry: Dictionary = _last_consumables[slot_index]
	var item_id := str(entry.get("id", ""))
	var count := int(entry.get("count", 0))
	if item_id == "" or count <= 0:
		_show_tooltip_near(anchor, "[" + str(slot_index + 1) + "] 空消耗品槽", "拾取药水或战术道具后会自动放入此槽。")
		return
	var def := ConsumableRules.get_def(item_id)
	var title := "[" + str(slot_index + 1) + "] " + str(def.get("name", "")) + " ×" + str(count)
	var body := str(def.get("description", ""))
	_show_tooltip_near(anchor, title, body)


func _show_tooltip_near(anchor: Control, title: String, body: String) -> void:
	tooltip_title_label.text = title
	tooltip_body_label.text = body
	tooltip_panel.visible = true
	var gpos := anchor.global_position
	var x := floorf(clampf(gpos.x, 14.0, 1280.0 - tooltip_panel.size.x - 14.0))
	var y := floorf(clampf(gpos.y - tooltip_panel.size.y - 8.0, 14.0, 720.0 - tooltip_panel.size.y - 14.0))
	tooltip_panel.position = Vector2(x, y)


func hide_tooltip() -> void:
	if tooltip_panel != null:
		tooltip_panel.visible = false
