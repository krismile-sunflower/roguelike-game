extends RefCounted

# Locked 32-color dark-fantasy pixel palette
const INK := Color("#0d0b16")
const BG_DEEP := Color("#0d0b16")
const PANEL_BG := Color("#171426")
const PANEL_ELEVATED := Color("#171426")
const CARD_BG := Color("#252238")
const CARD_HOVER := Color("#3a3654")
const SLOT_BG := Color("#171426")
const KEYCAP_BG := Color("#0d0b16")
const BORDER_STONE := Color("#3a3654")
const BORDER_LIGHT := Color("#6a668c")
const BORDER_GOLD := Color("#f4b41b")
const BORDER_GOLD_SOFT := Color("#e0a85a")

const TEXT_TITLE := Color("#ffe787")
const TEXT_PRIMARY := Color("#fff6c9")
const TEXT_MUTED := Color("#b8b5d1")
const TEXT_DIM := Color("#6a668c")

const ACCENT_HP := Color("#e43b44")
const ACCENT_HP_LOW := Color("#ff7a7a")
const ACCENT_BARRIER := Color("#f4b41b")
const ACCENT_EMBER := Color("#f47e1b")
const ACCENT_CYAN := Color("#2ce8f5")
const ACCENT_GREEN := Color("#38b764")
const ACCENT_DANGER := Color("#e43b44")
const ACCENT_PURPLE := Color("#a864fd")

static var _ui_textures: Dictionary = {}


static func init_textures(textures: Dictionary) -> void:
	_ui_textures = textures


static func texture_box(tex_key: String, margin_h: float, margin_v: float, modulate_col: Color = Color.WHITE) -> StyleBoxTexture:
	var tex_var: Variant = _ui_textures.get(tex_key, null)
	if not (tex_var is Texture2D):
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = tex_var as Texture2D
	sb.texture_margin_left = margin_h
	sb.texture_margin_right = margin_h
	sb.texture_margin_top = margin_v
	sb.texture_margin_bottom = margin_v
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = modulate_col
	return sb

const ROOM_ROLE_CN: Dictionary = {
	"start": "入口门厅",
	"exit": "深井出口",
	"treasure": "藏宝密室",
	"fountain": "回春泉室",
	"shrine": "余烬祭坛",
	"dojo": "演武练室",
	"forge": "锻造工坊",
	"armory": "兵械库房",
	"command": "督战指挥室",
	"anchor": "锚链室",
	"scout": "侦察哨站",
	"waystone": "行路碑厅",
	"hazard": "机关险地",
	"ambush": "暗影伏击房",
	"overlook": "瞭望走廊",
	"gallery": "长廊靶场",
	"bastion": "重甲堡垒",
	"normal": "地牢通道",
}

const INTENT_CN: Dictionary = {
	"Cast": "施法",
	"Charge": "冲锋",
	"Quake": "震地",
	"Summon": "召唤",
	"Aim": "狙击",
	"Volley": "齐射",
	"Hex": "诅咒",
	"Siphon": "汲取",
	"Conduit": "雷导",
	"Shadow": "影袭",
	"Leap": "跃扑",
	"Prism": "棱射",
	"Ward": "护盾",
	"Rally": "号令",
	"Mist": "迷步",
	"Trap": "布陷",
	"Spore": "毒孢",
	"Frost": "冰缚",
	"Rift": "裂隙",
	"Brace": "架盾",
	"Intent": "蓄力",
}

const COUNTER_HINT_CN: Dictionary = {
	"guard": "[F] 举盾弹反",
	"thrust": "[Q] 突刺打断",
	"whirl": "[E] 旋风清场",
	"dash": "[Shift] 侧步闪避",
	"crescent": "[C/V] 重斩压制",
	"sunder": "[C/V] 破甲打断",
	"riposte": "[C/V] 反手迎击",
	"rune_cleave": "[C/V] 符文反制",
	"vault": "[C/V] 跃击切后",
	"backstep": "[C/V] 后撤拉扯",
	"feint": "[C/V] 虚晃绕击",
}


static func panel_style(bg: Color = PANEL_BG, border: Color = BORDER_STONE, _radius: int = 0, border_w: int = 2) -> StyleBox:
	var mod := Color(1.0, 1.0, 1.0, clampf(bg.a, 0.90, 1.0))
	if border.r > 0.80 and border.g < 0.40 and border.b < 0.40:
		mod = Color(1.0, 0.66, 0.66, mod.a)
	elif border.r > 0.80 and border.g > 0.60 and border.b < 0.45:
		mod = Color(1.0, 0.96, 0.84, mod.a)
	var tex_sb := texture_box("px_panel", 6.0, 6.0, mod)
	if tex_sb != null:
		return tex_sb
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_width_left = border_w
	style.border_width_right = border_w
	style.border_width_top = border_w
	style.border_width_bottom = border_w
	style.border_color = border
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.shadow_size = 0
	return style


static func slot_style(bg: Color = SLOT_BG, border: Color = BORDER_STONE, _radius: int = 0, border_w: int = 2) -> StyleBox:
	var tex_key := "px_slot"
	if border.b > 0.78 and border.g > 0.75 and border.r < 0.45:
		tex_key = "px_slot_guard"
	elif border.r > 0.78 and border.g > 0.58 and border.b < 0.45:
		tex_key = "px_slot_active"
	elif border.r < 0.25 and border.g < 0.25 and border.b < 0.30:
		tex_key = "px_slot_cool"
	var mod := Color(1.0, 1.0, 1.0, clampf(bg.a, 0.90, 1.0))
	if border.r > 0.80 and border.g < 0.40 and border.b < 0.40:
		mod = Color(1.0, 0.64, 0.64, mod.a)
	var tex_sb := texture_box(tex_key, 5.0, 5.0, mod)
	if tex_sb != null:
		return tex_sb
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_width_left = border_w
	style.border_width_right = border_w
	style.border_width_top = border_w
	style.border_width_bottom = border_w
	style.border_color = border
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.shadow_size = 0
	return style


static func bar_fill_style(color: Color, _radius: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	return style


static func button_style(bg: Color, border: Color = BORDER_GOLD_SOFT, _radius: int = 0, tex_key_override: String = "") -> StyleBox:
	var tex_key := tex_key_override
	if tex_key == "":
		var is_primary := bg.r > 0.50 and bg.g > 0.35 and bg.b < 0.35
		tex_key = "px_btn_primary" if is_primary else "px_btn_secondary"
	var mod := Color.WHITE
	if bg.a < 0.92:
		mod = Color(0.55, 0.55, 0.64, 0.78)
	var tex_sb := texture_box(tex_key, 5.0, 5.0, mod)
	if tex_sb != null:
		return tex_sb
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = border
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.shadow_size = 0
	return style


static func make_label(
	parent: Node,
	pos: Vector2,
	sz: Vector2,
	text_value: String,
	font_size: int = 14,
	color_value: Color = TEXT_PRIMARY,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	valign: VerticalAlignment = VERTICAL_ALIGNMENT_TOP,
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
	label.add_theme_color_override("font_shadow_color", INK)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


static func make_button(parent: Node, pos: Vector2, sz: Vector2, text_value: String, font_size: int = 16, primary: bool = false) -> Button:
	var btn := Button.new()
	btn.position = pos
	btn.size = sz
	btn.text = text_value
	btn.focus_mode = Control.FOCUS_NONE
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var norm_bg := Color("#b57941") if primary else CARD_BG
	var hover_bg := Color("#e0a85a") if primary else CARD_HOVER
	var press_bg := Color("#7d4f32") if primary else BG_DEEP
	var norm_border := BORDER_GOLD if primary else BORDER_LIGHT
	btn.add_theme_stylebox_override("normal", button_style(norm_bg, norm_border, 0, "px_btn_primary" if primary else "px_btn_secondary"))
	btn.add_theme_stylebox_override("hover", button_style(hover_bg, TEXT_TITLE, 0, "px_btn_hover"))
	btn.add_theme_stylebox_override("pressed", button_style(press_bg, BORDER_GOLD, 0, "px_btn_pressed"))
	btn.add_theme_stylebox_override("disabled", button_style(Color(0.09, 0.08, 0.15, 0.85), BORDER_STONE, 0, "px_btn_secondary"))
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", TEXT_TITLE)
	btn.add_theme_color_override("font_pressed_color", TEXT_TITLE)
	btn.add_theme_color_override("font_disabled_color", TEXT_DIM)
	btn.add_theme_color_override("font_outline_color", INK)
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_color_override("font_shadow_color", INK)
	btn.add_theme_constant_override("shadow_offset_x", 1)
	btn.add_theme_constant_override("shadow_offset_y", 1)
	btn.add_theme_font_size_override("font_size", font_size)
	parent.add_child(btn)
	return btn


static func make_pixel_icon(parent: Node, pos: Vector2, sz: Vector2, tex: Texture2D) -> TextureRect:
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


static func make_separator(parent: Node, pos: Vector2, width: float) -> ColorRect:
	var line := ColorRect.new()
	line.position = pos
	line.size = Vector2(width, 2.0)
	line.color = BORDER_STONE
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)
	return line


static func room_role_cn(role: String) -> String:
	return str(ROOM_ROLE_CN.get(role, "地牢区域"))


static func intent_label_cn(raw_label: String) -> String:
	if raw_label == "":
		return "蓄力"
	if INTENT_CN.has(raw_label):
		return str(INTENT_CN[raw_label])
	for k in INTENT_CN.keys():
		if raw_label.findn(str(k)) >= 0:
			return str(INTENT_CN[k])
	return "蓄力"


static func counter_hint_cn(counter_action: String) -> String:
	return str(COUNTER_HINT_CN.get(counter_action, "[F] 格挡或 [Q] 打断"))
