extends CharacterBody2D

const PixelVfx := preload("res://scripts/pixel_vfx.gd")
const AdventureData := preload("res://scripts/adventure/adventure_data.gd")

signal attack_melee(origin: Vector2, dir: Vector2, range_px: float, arc_deg: float, damage: int, knockback: float, is_whirl: bool)
signal fire_projectile(spec: Dictionary)
signal parry_triggered(pos: Vector2, radius_px: float)
signal hud_changed(state: Dictionary)
signal hero_died()
signal request_shake(duration: float, strength: float)
signal heal_fx(pos: Vector2, amount: int)

const GRAVITY := 1080.0
const MAX_FALL_SPEED := 640.0
const BASE_SPEED := 240.0
const JUMP_VEL := -450.0
const COYOTE_MAX := 0.10
const JUMP_BUFFER_MAX := 0.12
const DASH_SPEED := 560.0
const DASH_DURATION := 0.20
const SWORD_COOLDOWN := 0.26
const STAFF_COOLDOWN := 0.30
const BOW_COOLDOWN := 0.34
const DASH_CD_BASE := 1.30
const BEAM_CD_BASE := 2.00
const WHIRL_CD_BASE := 2.80
const PARRY_CD_BASE := 1.60
const PARRY_WINDOW := 0.45
const CAMERA_BASE_OFFSET := Vector2(0.0, -48.0)

var hp: int = 100
var max_hp: int = 100
var _base_max_hp: int = 100
var mana: int = 5
var max_mana: int = 5
var _base_max_mana: int = 5
var coins: int = 0
var selected_slot: int = 0
var hotbar_counts: Array[int] = [-1, -1, -1, 3, 1]
var relics: Array[String] = []
var equipped_gear: Dictionary = {
	"melee": "sword_ember",
	"staff": "staff_star",
	"bow": "bow_ember",
	"flight": "",
	"armor": "",
	"accessory": "",
}
var owned_gear: Array[String] = ["sword_ember", "staff_star", "bow_ember"]
var is_night_context: bool = false

var _flight_fuel: float = 0.0
var _flight_fuel_max: float = 0.0
var _flight_lift_vel: float = -275.0
var _can_glide: bool = false
var _is_flying: bool = false
var _flight_spark_accum: float = 0.0
var _gear_move_mult: float = 1.0
var _gear_cd_mult: float = 1.0
var _gear_dmg_reduce: float = 0.0
var _gear_crit_bonus: float = 0.0
var _gear_night_dmg_mult: float = 1.0
var _gear_thorns: bool = false

var _textures: Dictionary = {}
var _stage_width: float = 3520.0
var _facing: float = 1.0
var _mana_regen_accum: float = 0.0
var _attack_cd: float = 0.0
var _dash_cd: float = 0.0
var _beam_cd: float = 0.0
var _whirl_cd: float = 0.0
var _parry_cd: float = 0.0
var _dash_timer: float = 0.0
var _parry_timer: float = 0.0
var _ward_timer: float = 0.0
var _invuln_timer: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _air_jumps_left: int = 0
var _anim_time: float = 0.0
var _afterimage_accum: float = 0.0
var _dead: bool = false
var _hud_emit_accum: float = 0.0
var _swing_active: bool = false
var _swing_tween: Tween = null
var _drop_exceptions: Array[Dictionary] = []

var _sprite: Sprite2D = null
var _wings_sprite: Sprite2D = null
var _flight_bar_bg: ColorRect = null
var _flight_bar_fill: ColorRect = null
var _weapon_pivot: Node2D = null
var _weapon_sprite: Sprite2D = null
var _guard_shield_node: Sprite2D = null
var _ward_aura_node: Sprite2D = null
var _ember_light: PointLight2D = null
var _light_tween: Tween = null
var _camera: Camera2D = null
var _drop_timer: float = 0.0
var _base_sprite_scale: Vector2 = Vector2.ONE
var _squash_scale: Vector2 = Vector2.ONE
var _was_on_floor: bool = true

static var _pixel_light_tex: Texture2D = null


func _ready() -> void:
	add_to_group("adventure_hero")
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 6.0


func setup(textures: Dictionary) -> void:
	_textures = textures
	if _sprite == null:
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(20.0, 40.0)
		col.shape = rect
		col.position = Vector2(0.0, 4.0)
		add_child(col)

		_wings_sprite = Sprite2D.new()
		_wings_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_wings_sprite.hframes = 2
		_wings_sprite.vframes = 1
		_wings_sprite.position = Vector2(-4.0, -4.0)
		_wings_sprite.z_index = -1
		_wings_sprite.visible = false
		add_child(_wings_sprite)

		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.hframes = 8
		_sprite.vframes = 1
		_sprite.position = Vector2(0.0, -5.0)
		add_child(_sprite)

		_flight_bar_bg = ColorRect.new()
		_flight_bar_bg.size = Vector2(32.0, 5.0)
		_flight_bar_bg.position = Vector2(-16.0, 28.0)
		_flight_bar_bg.color = Color(0.05, 0.04, 0.09, 0.92)
		_flight_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flight_bar_bg.visible = false
		_flight_bar_bg.z_index = 4
		add_child(_flight_bar_bg)

		_flight_bar_fill = ColorRect.new()
		_flight_bar_fill.size = Vector2(30.0, 3.0)
		_flight_bar_fill.position = Vector2(1.0, 1.0)
		_flight_bar_fill.color = Color("#2ce8f5")
		_flight_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flight_bar_bg.add_child(_flight_bar_fill)

		_ember_light = PointLight2D.new()
		_ember_light.texture = _get_light_tex()
		_ember_light.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_ember_light.color = Color("#ffb052")
		_ember_light.energy = 0.0
		_ember_light.texture_scale = 3.2
		_ember_light.blend_mode = Light2D.BLEND_MODE_ADD
		_ember_light.position = Vector2(0.0, -2.0)
		add_child(_ember_light)

		_weapon_pivot = Node2D.new()
		_weapon_pivot.position = Vector2(2.0, -2.0)
		_weapon_pivot.z_index = 2
		add_child(_weapon_pivot)

		_weapon_sprite = Sprite2D.new()
		_weapon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_weapon_sprite.position = Vector2(18.0, -10.0)
		_weapon_sprite.visible = false
		_weapon_pivot.add_child(_weapon_sprite)

		_camera = Camera2D.new()
		_camera.zoom = Vector2(1.5, 1.5)
		_camera.offset = CAMERA_BASE_OFFSET
		_camera.position_smoothing_enabled = true
		_camera.position_smoothing_speed = 7.5
		_camera.limit_left = 32
		_camera.limit_top = 0
		_camera.limit_bottom = 544
		_camera.limit_right = int(_stage_width) - 32
		_camera.enabled = true
		add_child(_camera)

	var hero_tex: Variant = _textures.get("hero_sheet")
	if hero_tex is Texture2D:
		var ht := hero_tex as Texture2D
		_sprite.texture = ht
		var s := 58.0 / maxf(float(ht.get_height()), 1.0)
		_base_sprite_scale = Vector2(s, s)
		_sprite.scale = _base_sprite_scale
	if _ember_light != null:
		_ember_light.texture = _get_light_tex()
	_recompute_gear_stats(false)
	_refresh_weapon_visual()

	_emit_hud()


func set_night_light(enabled: bool) -> void:
	if _ember_light == null or not is_instance_valid(_ember_light):
		return
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	var target_e := 1.25 if enabled else 0.0
	_light_tween = create_tween()
	_light_tween.tween_property(_ember_light, "energy", target_e, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _get_light_tex() -> Texture2D:
	var v: Variant = _textures.get("pixel_light_mask")
	if v is Texture2D:
		return v as Texture2D
	if _pixel_light_tex != null:
		return _pixel_light_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := float(sz - 1) * 0.5
	for y in range(sz):
		for x in range(sz):
			var dx := (float(x) - c) / c
			var dy := (float(y) - c) / c
			var d := sqrt(dx * dx + dy * dy)
			var alpha_byte := 0
			if d <= 0.25:
				alpha_byte = 255
			elif d <= 0.50:
				alpha_byte = 170
			elif d <= 0.75:
				alpha_byte = 95
			elif d <= 0.98:
				alpha_byte = 35
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, float(alpha_byte) / 255.0))
	_pixel_light_tex = ImageTexture.create_from_image(img)
	return _pixel_light_tex


func get_camera_base_offset() -> Vector2:
	return CAMERA_BASE_OFFSET


func reset_for_stage(spawn_pos: Vector2, stage_width: float) -> void:
	_stage_width = stage_width
	global_position = spawn_pos
	velocity = Vector2.ZERO
	_dead = false
	_invuln_timer = 0.0
	_dash_timer = 0.0
	_parry_timer = 0.0
	_clear_guard_shield()
	if _camera != null:
		_camera.limit_left = 32
		_camera.limit_bottom = 544
		_camera.limit_right = int(stage_width) - 32
		_camera.offset = CAMERA_BASE_OFFSET
		_camera.global_position = spawn_pos
		_camera.reset_smoothing()
	_emit_hud()


func apply_relic(relic_id: String) -> void:
	if not relics.has(relic_id):
		relics.append(relic_id)
	match relic_id:
		"titan_heart":
			_base_max_hp += 40
			hp += 40
		"star_crystal":
			_base_max_mana += 3
			mana += 3
	_recompute_gear_stats(false)
	_emit_hud()


func grant_gear(gear_id: String, auto_equip_upgrade: bool = true) -> bool:
	var gdef := _get_gear_def(gear_id)
	if gdef.is_empty():
		return false
	var newly_owned := false
	if not owned_gear.has(gear_id):
		owned_gear.append(gear_id)
		newly_owned = true
	if auto_equip_upgrade:
		var slot_name := str(gdef.get("slot", ""))
		if slot_name != "":
			var cur_id := str(equipped_gear.get(slot_name, ""))
			var cur_def := _get_gear_def(cur_id)
			var cur_tier := int(cur_def.get("tier", 0))
			var new_tier := int(gdef.get("tier", 1))
			if cur_id == "" or new_tier >= cur_tier:
				equip_gear(gear_id)
	_emit_hud()
	return newly_owned


func equip_gear(gear_id: String) -> bool:
	var gdef := _get_gear_def(gear_id)
	if gdef.is_empty():
		return false
	var slot_name := str(gdef.get("slot", ""))
	if slot_name == "" or not equipped_gear.has(slot_name):
		return false
	if not owned_gear.has(gear_id):
		owned_gear.append(gear_id)
	equipped_gear[slot_name] = gear_id
	_recompute_gear_stats(true)
	_refresh_weapon_visual()
	_emit_hud()
	return true


func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	_emit_hud()
	return true


func _recompute_gear_stats(heal_delta: bool) -> void:
	var prev_max_hp := max_hp
	var hp_bonus := 0
	var mana_bonus := 0
	_gear_move_mult = 1.0
	_gear_cd_mult = 1.0
	_gear_dmg_reduce = 0.0
	_gear_crit_bonus = 0.0
	_gear_night_dmg_mult = 1.0
	_gear_thorns = false
	_flight_fuel_max = 0.0
	_flight_lift_vel = -275.0
	_can_glide = false

	for slot_name in ["flight", "armor", "accessory"]:
		var gid := str(equipped_gear.get(slot_name, ""))
		if gid == "":
			continue
		var gdef := _get_gear_def(gid)
		var stats_v: Variant = gdef.get("stats", {})
		if not (stats_v is Dictionary):
			continue
		var st: Dictionary = stats_v
		hp_bonus += int(st.get("hp_bonus", 0))
		mana_bonus += int(st.get("mana_bonus", 0))
		_gear_move_mult *= float(st.get("move_mult", 1.0))
		_gear_cd_mult *= float(st.get("cd_mult", 1.0))
		_gear_dmg_reduce = minf(_gear_dmg_reduce + float(st.get("dmg_reduce", 0.0)), 0.55)
		_gear_crit_bonus += float(st.get("crit_bonus", 0.0))
		_gear_night_dmg_mult *= float(st.get("night_dmg_mult", 1.0))
		if bool(st.get("thorns", false)):
			_gear_thorns = true
		if slot_name == "flight":
			_flight_fuel_max = float(st.get("flight_time", 0.0))
			_flight_lift_vel = float(st.get("lift_vel", -275.0))
			_can_glide = bool(st.get("can_glide", false))

	max_hp = _base_max_hp + hp_bonus
	if heal_delta and max_hp > prev_max_hp:
		hp += (max_hp - prev_max_hp)
	hp = clampi(hp, 0, max_hp)
	max_mana = _base_max_mana + mana_bonus
	mana = clampi(mana, 0, max_mana)
	_flight_fuel = minf(_flight_fuel, _flight_fuel_max)
	if is_on_floor():
		_flight_fuel = _flight_fuel_max
	_refresh_wings_visual()


func _refresh_wings_visual() -> void:
	if _wings_sprite == null:
		return
	var fid := str(equipped_gear.get("flight", ""))
	var fdef := _get_gear_def(fid)
	var tex_key := str(fdef.get("weapon_tex", ""))
	if tex_key == "":
		_wings_sprite.visible = false
		return
	var wtex: Variant = _textures.get(tex_key)
	if wtex is Texture2D:
		var wt := wtex as Texture2D
		_wings_sprite.texture = wt
		_wings_sprite.hframes = 2
		_wings_sprite.vframes = 1
		var s := 44.0 / maxf(float(wt.get_height()), 1.0)
		_wings_sprite.scale = Vector2(s, s)
		_wings_sprite.visible = true
	else:
		_wings_sprite.visible = false


func get_facing() -> float:
	return _facing


func _get_gear_def(gear_id: String) -> Dictionary:
	if gear_id == "":
		return {}
	var scr: Script = AdventureData as Script
	if scr != null:
		var cmap: Dictionary = scr.get_script_constant_map()
		var items_v: Variant = cmap.get("GEAR_ITEMS")
		if items_v is Dictionary:
			var dict: Dictionary = items_v
			var entry: Variant = dict.get(gear_id)
			if entry is Dictionary:
				return entry as Dictionary
	return {}


func take_damage(amount: int, knock_dir: Vector2 = Vector2.ZERO) -> bool:
	if _dead or amount <= 0:
		return false
	if _invuln_timer > 0.0 or _dash_timer > 0.0:
		return false
	if _parry_timer > 0.0:
		parry_triggered.emit(global_position, 96.0)
		_parry_timer = 0.0
		_clear_guard_shield()
		_invuln_timer = 0.35
		mana = mini(mana + 1, max_mana)
		request_shake.emit(0.08, 1.8)
		_emit_hud()
		return false

	var final_dmg := amount
	if _ward_timer > 0.0:
		final_dmg = maxi(1, int(ceil(float(final_dmg) * 0.4)))
	if relics.has("iron_skin"):
		final_dmg = maxi(1, int(ceil(float(final_dmg) * 0.75)))
	if _gear_dmg_reduce > 0.0:
		final_dmg = maxi(1, int(ceil(float(final_dmg) * (1.0 - _gear_dmg_reduce))))

	hp = maxi(hp - final_dmg, 0)
	_invuln_timer = 0.55
	if knock_dir != Vector2.ZERO:
		velocity = knock_dir.normalized() * Vector2(185.0, 120.0)
		velocity.y = minf(velocity.y, -165.0)
	_flash_white()
	_squash_scale = Vector2(1.18, 0.84)
	_emit_hud()
	if hp <= 0:
		_dead = true
		hero_died.emit()
	return true


func heal(amount: int) -> void:
	if _dead or amount <= 0:
		return
	var before := hp
	hp = mini(hp + amount, max_hp)
	if hp > before:
		heal_fx.emit(global_position, hp - before)
	_emit_hud()


func add_coins(amount: int) -> void:
	coins += maxi(amount, 0)
	_emit_hud()


func add_consumable(slot_id: String, count: int = 1) -> void:
	if slot_id == "potion":
		hotbar_counts[3] = maxi(hotbar_counts[3], 0) + count
	elif slot_id == "ward":
		hotbar_counts[4] = maxi(hotbar_counts[4], 0) + count
	_emit_hud()


func select_hotbar_slot(index: int) -> void:
	selected_slot = clampi(index, 0, 4)
	_refresh_weapon_visual()
	_emit_hud()


func _refresh_weapon_visual() -> void:
	if _weapon_sprite == null:
		return
	var w_key := "weapon_sword"
	var gid := ""
	if selected_slot == 0:
		gid = str(equipped_gear.get("melee", "sword_ember"))
		w_key = "weapon_sword"
	elif selected_slot == 1:
		gid = str(equipped_gear.get("staff", "staff_star"))
		w_key = "weapon_staff"
	elif selected_slot == 2:
		gid = str(equipped_gear.get("bow", "bow_ember"))
		w_key = "weapon_bow"
	var gdef := _get_gear_def(gid)
	var override_key := str(gdef.get("weapon_tex", ""))
	if override_key != "" and _textures.has(override_key):
		w_key = override_key
	var w_tex: Variant = _textures.get(w_key)
	if w_tex is Texture2D:
		var wt := w_tex as Texture2D
		_weapon_sprite.texture = wt
		var max_d := maxf(float(wt.get_width()), float(wt.get_height()))
		var target_px := 48.0 if (gid == "axe_minos" or gid == "bident_hades") else 38.0
		var s := target_px / maxf(max_d, 1.0)
		_weapon_sprite.scale = Vector2(s, s)


func trigger_jump() -> void:
	if _dead:
		return
	_jump_buffer_timer = JUMP_BUFFER_MAX
	if is_on_floor() or _coyote_timer > 0.0:
		velocity.y = JUMP_VEL
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_air_jumps_left = 1 if relics.has("double_jump") else 0
		_squash_scale = Vector2(0.84, 1.18)
	elif _air_jumps_left > 0:
		velocity.y = JUMP_VEL * 0.92
		_air_jumps_left -= 1
		_jump_buffer_timer = 0.0
		_squash_scale = Vector2(0.84, 1.18)
		_spawn_afterimage(Color(0.65, 0.95, 1.0, 0.65))


func trigger_skill(skill_id: String) -> void:
	if _dead:
		return
	var aim_dir := _get_aim_dir(Vector2.ZERO)
	match skill_id:
		"dash":
			if _dash_cd > 0.0:
				return
			_dash_cd = DASH_CD_BASE * _cd_mult()
			_dash_timer = DASH_DURATION
			_invuln_timer = maxf(_invuln_timer, DASH_DURATION + 0.06)
			var dash_sign := _facing
			var inp := Input.get_axis("ui_left", "ui_right")
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				dash_sign = -1.0
			elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				dash_sign = 1.0
			elif absf(inp) > 0.1:
				dash_sign = signf(inp)
			_facing = dash_sign
			velocity.x = dash_sign * DASH_SPEED
			velocity.y = 0.0
			_squash_scale = Vector2(1.22, 0.82)
			_spawn_afterimage(Color(0.32, 0.92, 1.0, 0.85))
		"beam":
			if _beam_cd > 0.0 or mana < 1:
				return
			mana -= 1
			_beam_cd = BEAM_CD_BASE * _cd_mult()
			var dmg := int(round(float(28) * _dmg_mult()))
			if _roll_crit():
				dmg *= 2
			fire_projectile.emit({
				"tex_key": "proj_sword_beam",
				"pos": global_position + aim_dir * 24.0,
				"dir": aim_dir,
				"speed": 520.0,
				"damage": dmg,
				"knockback": 180.0,
				"from_player": true,
				"pierce": 4,
				"gravity": 0.0,
				"lifetime": 1.1,
				"tint": Color(1.0, 0.95, 0.65, 1.0),
				"scale": 2.2,
				"rotate_to_vel": true,
			})
			var dir_i := Vector2i(signi(int(round(aim_dir.x))), signi(int(round(aim_dir.y))))
			if get_parent() != null:
				PixelVfx.play_thrust_lance(get_parent(), _textures, global_position, dir_i, Color(0.75, 0.98, 1.0, 0.95), 3)
		"whirl":
			if _whirl_cd > 0.0 or mana < 1:
				return
			mana -= 1
			_whirl_cd = WHIRL_CD_BASE * _cd_mult()
			var dmg := int(round(float(26) * _dmg_mult()))
			if _roll_crit():
				dmg *= 2
			attack_melee.emit(global_position, Vector2(_facing, 0.0), 86.0, 360.0, dmg, 260.0, true)
			if get_parent() != null:
				PixelVfx.play_whirl_ring(get_parent(), _textures, global_position, Color(1.0, 0.88, 0.42, 0.95), 1.6)
			request_shake.emit(0.08, 1.8)
		"parry":
			if _parry_cd > 0.0:
				return
			_parry_cd = PARRY_CD_BASE * _cd_mult()
			_parry_timer = PARRY_WINDOW
			_clear_guard_shield()
			_guard_shield_node = PixelVfx.attach_guard_shield(self, _textures, Color(0.72, 0.96, 1.0, 0.95))
			parry_triggered.emit(global_position, 88.0)
	_emit_hud()


func trigger_flight_step(delta: float) -> void:
	if _dead or _flight_fuel_max <= 0.0:
		_is_flying = false
		return
	if _flight_fuel > 0.0:
		_is_flying = true
		_flight_fuel = maxf(_flight_fuel - delta, 0.0)
		velocity.y = move_toward(velocity.y, _flight_lift_vel, 1800.0 * delta)
		_flight_spark_accum += delta
		if _flight_spark_accum >= 0.075 and str(equipped_gear.get("flight", "")) == "boots_hermes":
			_flight_spark_accum = 0.0
			_spawn_flight_spark()
	elif _can_glide:
		_is_flying = true
		velocity.y = minf(velocity.y, 130.0)
	else:
		_is_flying = false


func _spawn_flight_spark() -> void:
	if get_parent() == null:
		return
	var spark := ColorRect.new()
	spark.size = Vector2(4.0, 4.0)
	spark.global_position = global_position + Vector2(randf_range(-8.0, 8.0), 22.0)
	spark.color = Color("#ffe787") if randf() < 0.6 else Color("#2ce8f5")
	spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spark.z_index = 1
	get_parent().add_child(spark)
	var tw := spark.create_tween()
	tw.set_parallel(true)
	tw.tween_property(spark, "position", spark.position + Vector2(randf_range(-10.0, 10.0), 14.0), 0.22)
	tw.tween_property(spark, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(spark.queue_free)


func _update_flight_bar() -> void:
	if _flight_bar_bg == null or _flight_bar_fill == null:
		return
	var show_bar := _flight_fuel_max > 0.0 and (_is_flying or _flight_fuel < _flight_fuel_max - 0.01)
	_flight_bar_bg.visible = show_bar
	if show_bar:
		var ratio := clampf(_flight_fuel / maxf(_flight_fuel_max, 0.01), 0.0, 1.0)
		_flight_bar_fill.size.x = 30.0 * ratio
		_flight_bar_fill.color = Color("#ffe787") if str(equipped_gear.get("flight", "")) == "wings_erinys" else Color("#2ce8f5")


func trigger_primary_attack(aim_world_pos: Vector2 = Vector2.ZERO) -> void:
	if _dead or _attack_cd > 0.0:
		return
	var aim_dir := _get_aim_dir(aim_world_pos)
	if absf(aim_dir.x) > 0.08:
		_facing = signf(aim_dir.x)

	match selected_slot:
		0: # Melee
			var melee_id := str(equipped_gear.get("melee", "sword_ember"))
			_attack_cd = SWORD_COOLDOWN
			var base_dmg := 20
			var melee_range := 72.0
			var melee_arc := 155.0
			var slash_tint := Color(1.0, 0.94, 0.62, 0.95)
			if melee_id == "axe_minos":
				base_dmg = 34
				melee_range = 94.0
				melee_arc = 180.0
				slash_tint = Color(1.0, 0.58, 0.24, 0.98)
				_attack_cd = 0.34
			elif melee_id == "bident_hades":
				base_dmg = 40
				melee_range = 98.0
				melee_arc = 115.0
				slash_tint = Color(0.62, 0.92, 1.0, 0.98)
				_attack_cd = 0.30
			var dmg := int(round(float(base_dmg) * _dmg_mult()))
			if _roll_crit():
				dmg *= 2
			attack_melee.emit(global_position, aim_dir, melee_range, melee_arc, dmg, 260.0 if melee_id == "axe_minos" else 220.0, false)
			_play_sword_swing(aim_dir)
			var dir_i := Vector2i(1 if aim_dir.x >= 0.0 else -1, 0)
			if absf(aim_dir.y) > absf(aim_dir.x):
				dir_i = Vector2i(0, 1 if aim_dir.y >= 0.0 else -1)
			if get_parent() != null:
				PixelVfx.play_slash_arc(get_parent(), _textures, global_position + aim_dir * 34.0, dir_i, slash_tint, 1.35 if melee_id != "sword_ember" else 1.15)
			if melee_id == "axe_minos":
				var flat_dir := Vector2(1.0 if aim_dir.x >= 0.0 else -1.0, 0.0)
				fire_projectile.emit({
					"tex_key": "proj_sword_beam",
					"pos": global_position + Vector2(flat_dir.x * 28.0, 12.0),
					"dir": flat_dir,
					"speed": 430.0,
					"damage": int(round(float(dmg) * 0.68)),
					"knockback": 220.0,
					"from_player": true,
					"pierce": 3,
					"gravity": 0.0,
					"lifetime": 0.85,
					"tint": Color(1.0, 0.56, 0.22, 1.0),
					"scale": 2.0,
					"rotate_to_vel": true,
				})
			elif melee_id == "bident_hades":
				var perp := Vector2(-aim_dir.y, aim_dir.x)
				for side_sign in [-1.0, 1.0]:
					fire_projectile.emit({
						"tex_key": "proj_sword_beam",
						"pos": global_position + aim_dir * 28.0 + perp * (10.0 * side_sign),
						"dir": aim_dir,
						"speed": 560.0,
						"damage": int(round(float(dmg) * 0.62)),
						"knockback": 150.0,
						"from_player": true,
						"pierce": 5,
						"gravity": 0.0,
						"lifetime": 1.0,
						"tint": Color(0.58, 0.90, 1.0, 1.0),
						"scale": 1.9,
						"rotate_to_vel": true,
					})
			if relics.has("sword_beam"):
				fire_projectile.emit({
					"tex_key": "proj_sword_beam",
					"pos": global_position + aim_dir * 26.0,
					"dir": aim_dir,
					"speed": 460.0,
					"damage": int(round(float(dmg) * 0.72)),
					"knockback": 120.0,
					"from_player": true,
					"pierce": 2,
					"gravity": 0.0,
					"lifetime": 0.9,
					"tint": Color(1.0, 0.95, 0.60, 1.0),
					"scale": 1.8,
					"rotate_to_vel": true,
				})
			if relics.has("vamp_blade") and hp < max_hp:
				heal(2)
		1: # Staff
			if mana < 1:
				return
			mana -= 1
			var staff_id := str(equipped_gear.get("staff", "staff_star"))
			_attack_cd = STAFF_COOLDOWN
			if staff_id == "staff_medusa":
				var dmg := int(round(float(28) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				fire_projectile.emit({
					"tex_key": "proj_mana_bolt",
					"pos": global_position + aim_dir * 22.0,
					"dir": aim_dir,
					"speed": 500.0,
					"damage": dmg,
					"knockback": 110.0,
					"from_player": true,
					"pierce": 3,
					"slow_duration": 1.6,
					"gravity": 0.0,
					"lifetime": 1.5,
					"tint": Color(0.45, 1.0, 0.56, 1.0),
					"scale": 2.2,
					"rotate_to_vel": true,
				})
			elif staff_id == "staff_zeus":
				var dmg := int(round(float(32) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				fire_projectile.emit({
					"tex_key": "proj_mana_bolt",
					"pos": global_position + aim_dir * 22.0,
					"dir": aim_dir,
					"speed": 580.0,
					"damage": dmg,
					"knockback": 130.0,
					"from_player": true,
					"pierce": 1,
					"chain_count": 2,
					"gravity": 0.0,
					"lifetime": 1.4,
					"tint": Color(1.0, 0.94, 0.45, 1.0),
					"scale": 2.3,
					"rotate_to_vel": true,
				})
			else:
				var dmg := int(round(float(22) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				fire_projectile.emit({
					"tex_key": "proj_mana_bolt",
					"pos": global_position + aim_dir * 22.0,
					"dir": aim_dir,
					"speed": 500.0,
					"damage": dmg,
					"knockback": 100.0,
					"from_player": true,
					"pierce": 1,
					"gravity": 0.0,
					"lifetime": 1.4,
					"tint": Color(0.55, 0.96, 1.0, 1.0),
					"scale": 2.0,
					"rotate_to_vel": true,
				})
			_play_ranged_recoil(aim_dir)
		2: # Bow
			var bow_id := str(equipped_gear.get("bow", "bow_ember"))
			_attack_cd = BOW_COOLDOWN
			if bow_id == "bow_apollo":
				var dmg := int(round(float(26) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				fire_projectile.emit({
					"tex_key": "proj_fire_arrow",
					"pos": global_position + aim_dir * 20.0,
					"dir": aim_dir,
					"speed": 600.0,
					"damage": dmg,
					"knockback": 140.0,
					"from_player": true,
					"pierce": 2 if relics.has("arrow_pierce") else 1,
					"splash_radius": 68.0,
					"gravity": 220.0,
					"lifetime": 1.6,
					"tint": Color(1.0, 0.78, 0.30, 1.0),
					"scale": 2.3,
					"rotate_to_vel": true,
				})
			elif bow_id == "bow_hydra":
				var base_ang := aim_dir.angle()
				var dmg := int(round(float(18) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				for offset_deg in [-10.0, 0.0, 10.0]:
					var fan_dir := Vector2.from_angle(base_ang + deg_to_rad(offset_deg))
					fire_projectile.emit({
						"tex_key": "proj_fire_arrow",
						"pos": global_position + fan_dir * 20.0,
						"dir": fan_dir,
						"speed": 560.0,
						"damage": dmg,
						"knockback": 100.0,
						"from_player": true,
						"pierce": 2,
						"gravity": 240.0,
						"lifetime": 1.5,
						"tint": Color(0.52, 1.0, 0.48, 1.0),
						"scale": 2.0,
						"rotate_to_vel": true,
					})
			else:
				var dmg := int(round(float(16) * _dmg_mult()))
				if _roll_crit():
					dmg *= 2
				fire_projectile.emit({
					"tex_key": "proj_fire_arrow",
					"pos": global_position + aim_dir * 20.0,
					"dir": aim_dir,
					"speed": 560.0,
					"damage": dmg,
					"knockback": 110.0,
					"from_player": true,
					"pierce": 2 if relics.has("arrow_pierce") else 1,
					"gravity": 260.0,
					"lifetime": 1.6,
					"tint": Color.WHITE,
					"scale": 2.0,
					"rotate_to_vel": true,
				})
			_play_ranged_recoil(aim_dir)
		3: # Potion
			_try_drink_potion()
		4: # Ward
			if hotbar_counts[4] > 0:
				hotbar_counts[4] -= 1
				_ward_timer = 5.0
				_attack_cd = 0.25
				_ensure_ward_aura()
				_emit_hud()
	_emit_hud()


func get_hud_state() -> Dictionary:
	return {
		"hp": hp,
		"max_hp": max_hp,
		"mana": mana,
		"max_mana": max_mana,
		"coins": coins,
		"selected_slot": selected_slot,
		"hotbar_counts": hotbar_counts.duplicate(),
		"skill_cds": {
			"dash": _dash_cd,
			"beam": _beam_cd,
			"whirl": _whirl_cd,
			"parry": _parry_cd,
		},
		"skill_max_cds": {
			"dash": DASH_CD_BASE * _cd_mult(),
			"beam": BEAM_CD_BASE * _cd_mult(),
			"whirl": WHIRL_CD_BASE * _cd_mult(),
			"parry": PARRY_CD_BASE * _cd_mult(),
		},
		"ward_active": _ward_timer > 0.0,
		"relics": relics.duplicate(),
		"equipped_gear": equipped_gear.duplicate(),
		"owned_gear": owned_gear.duplicate(),
		"has_flight": _flight_fuel_max > 0.0,
		"flight_ratio": clampf(_flight_fuel / maxf(_flight_fuel_max, 0.01), 0.0, 1.0) if _flight_fuel_max > 0.0 else 0.0,
		"melee_def": _get_gear_def(str(equipped_gear.get("melee", "sword_ember"))),
		"staff_def": _get_gear_def(str(equipped_gear.get("staff", "staff_star"))),
		"bow_def": _get_gear_def(str(equipped_gear.get("bow", "bow_ember"))),
		"progress_ratio": clampf(global_position.x / maxf(_stage_width - 180.0, 1.0), 0.0, 1.0),
	}


func _unhandled_input(event: InputEvent) -> void:
	if _dead:
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_hotbar_slot((selected_slot + 4) % 5)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_hotbar_slot((selected_slot + 1) % 5)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			trigger_skill("parry")
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			trigger_primary_attack(get_global_mouse_position())
	elif event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		match ke.keycode:
			KEY_1:
				select_hotbar_slot(0)
			KEY_2:
				select_hotbar_slot(1)
			KEY_3:
				select_hotbar_slot(2)
			KEY_4:
				select_hotbar_slot(3)
			KEY_5:
				select_hotbar_slot(4)
			KEY_H:
				_try_drink_potion()
			KEY_SHIFT:
				trigger_skill("dash")
			KEY_Q:
				trigger_skill("beam")
			KEY_E:
				trigger_skill("whirl")
			KEY_F:
				trigger_skill("parry")
			KEY_J:
				trigger_primary_attack(Vector2.ZERO)


func _physics_process(delta: float) -> void:
	if _dead:
		return

	_anim_time += delta
	_tick_drop_exceptions(delta)

	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_dash_cd = maxf(_dash_cd - delta, 0.0)
	_beam_cd = maxf(_beam_cd - delta, 0.0)
	_whirl_cd = maxf(_whirl_cd - delta, 0.0)
	_parry_cd = maxf(_parry_cd - delta, 0.0)
	_invuln_timer = maxf(_invuln_timer - delta, 0.0)
	_drop_timer = maxf(_drop_timer - delta, 0.0)

	if _parry_timer > 0.0:
		_parry_timer = maxf(_parry_timer - delta, 0.0)
		if _parry_timer <= 0.0:
			_clear_guard_shield()

	if _ward_timer > 0.0:
		_ward_timer = maxf(_ward_timer - delta, 0.0)
		if _ward_timer <= 0.0 and _ward_aura_node != null and is_instance_valid(_ward_aura_node):
			_ward_aura_node.queue_free()
			_ward_aura_node = null

	if mana < max_mana:
		_mana_regen_accum += delta
		if _mana_regen_accum >= 1.4:
			_mana_regen_accum = 0.0
			mana = mini(mana + 1, max_mana)
	else:
		_mana_regen_accum = 0.0

	# Hold LMB or J to auto-attack
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and selected_slot <= 2:
		trigger_primary_attack(get_global_mouse_position())
	elif Input.is_key_pressed(KEY_J) and selected_slot <= 2:
		trigger_primary_attack(Vector2.ZERO)

	if _dash_timer > 0.0:
		_dash_timer = maxf(_dash_timer - delta, 0.0)
		_afterimage_accum += delta
		if _afterimage_accum >= 0.045:
			_afterimage_accum = 0.0
			_spawn_afterimage(Color(0.32, 0.92, 1.0, 0.55))
		move_and_slide()
		_update_animation()
		_tick_hud_emit(delta)
		return

	# Horizontal movement
	var move_dir := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir += 1.0

	var target_speed := BASE_SPEED * _gear_move_mult * (1.22 if relics.has("quick_boot") else 1.0)
	if absf(move_dir) > 0.01:
		velocity.x = move_toward(velocity.x, move_dir * target_speed, 1900.0 * delta)
		_facing = signf(move_dir)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)

	# Gravity & Coyote time
	if is_on_floor():
		_coyote_timer = COYOTE_MAX
		_air_jumps_left = 1 if relics.has("double_jump") else 0
		_flight_fuel = _flight_fuel_max
		_is_flying = false
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)

	# One-way platform drop-through (S + Space)
	var jump_pressed := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var down_held := Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	if down_held and Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		_try_drop_through_platform()
	elif jump_pressed and _jump_buffer_timer <= 0.0 and is_on_floor() and not down_held:
		trigger_jump()
	elif not is_on_floor() and jump_pressed and _flight_fuel_max > 0.0 and (velocity.y > -120.0 or _is_flying):
		trigger_flight_step(delta)
	elif not jump_pressed:
		_is_flying = false

	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
		if is_on_floor() or _coyote_timer > 0.0:
			velocity.y = JUMP_VEL
			_coyote_timer = 0.0
			_jump_buffer_timer = 0.0

	# Variable jump height cut (don't cut upward velocity while actively flying)
	if not jump_pressed and not _is_flying and velocity.y < -180.0:
		velocity.y *= 0.62

	move_and_slide()
	var on_floor_now := is_on_floor()
	if on_floor_now and not _was_on_floor:
		_squash_scale = Vector2(1.18, 0.84)
	_was_on_floor = on_floor_now
	_squash_scale = _squash_scale.lerp(Vector2.ONE, minf(delta * 14.0, 1.0))
	if _sprite != null:
		_sprite.scale = _base_sprite_scale * _squash_scale
	_update_flight_bar()
	_update_animation()
	_tick_hud_emit(delta)


func _try_drop_through_platform() -> void:
	var count := get_slide_collision_count()
	for i in range(count):
		var col := get_slide_collision(i)
		var obj := col.get_collider()
		if obj is StaticBody2D and obj.has_meta("one_way"):
			var sb := obj as StaticBody2D
			add_collision_exception_with(sb)
			_drop_exceptions.append({"body": sb, "time": 0.24})
			position.y += 4.0
			velocity.y = 80.0
			_drop_timer = 0.24
			return


func _tick_drop_exceptions(delta: float) -> void:
	for i in range(_drop_exceptions.size() - 1, -1, -1):
		var entry: Dictionary = _drop_exceptions[i]
		entry["time"] = float(entry["time"]) - delta
		if float(entry["time"]) <= 0.0:
			var sb: Variant = entry.get("body")
			if sb is StaticBody2D and is_instance_valid(sb):
				remove_collision_exception_with(sb as StaticBody2D)
			_drop_exceptions.remove_at(i)


func _try_drink_potion() -> void:
	if hotbar_counts[3] <= 0 or hp >= max_hp:
		return
	hotbar_counts[3] -= 1
	heal(40)
	_attack_cd = 0.25
	_emit_hud()


func _update_animation() -> void:
	if _sprite == null:
		return
	_sprite.flip_h = _facing < 0.0
	if _wings_sprite != null and _wings_sprite.visible:
		_wings_sprite.flip_h = _facing < 0.0
		_wings_sprite.position.x = 6.0 if _facing < 0.0 else -6.0
		if _is_flying:
			_wings_sprite.frame = int(floor(_anim_time * 12.0)) % 2
		elif not is_on_floor():
			_wings_sprite.frame = 1
		else:
			_wings_sprite.frame = 0
	if _parry_timer > 0.0:
		_sprite.frame = 7
	elif not is_on_floor():
		_sprite.frame = 6
	elif absf(velocity.x) > 20.0:
		_sprite.frame = 2 + (int(floor(_anim_time * 12.0)) % 4)
	else:
		_sprite.frame = int(floor(_anim_time * 2.8)) % 2


func _play_sword_swing(aim_dir: Vector2) -> void:
	if _weapon_pivot == null or _weapon_sprite == null:
		return
	_refresh_weapon_visual()
	if _swing_tween != null and _swing_tween.is_valid():
		_swing_tween.kill()
	_swing_active = true
	_weapon_sprite.position = Vector2(18.0, -10.0)
	_weapon_sprite.visible = true
	var base_angle := aim_dir.angle()
	var dir_sign := 1.0 if aim_dir.x >= 0.0 else -1.0
	_weapon_pivot.rotation = base_angle - 1.35 * dir_sign
	_swing_tween = create_tween()
	_swing_tween.tween_property(_weapon_pivot, "rotation", base_angle + 1.25 * dir_sign, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_swing_tween.tween_callback(_hide_sword)


func _play_ranged_recoil(aim_dir: Vector2) -> void:
	if _weapon_pivot == null or _weapon_sprite == null:
		return
	_refresh_weapon_visual()
	if _swing_tween != null and _swing_tween.is_valid():
		_swing_tween.kill()
	_swing_active = true
	_weapon_sprite.visible = true
	_weapon_pivot.rotation = aim_dir.angle()
	_weapon_sprite.position = Vector2(13.0, -6.0)
	_swing_tween = create_tween()
	_swing_tween.tween_property(_weapon_sprite, "position", Vector2(20.0, -6.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_swing_tween.tween_interval(0.06)
	_swing_tween.tween_callback(_hide_sword)


func _hide_sword() -> void:
	_swing_active = false
	if _weapon_sprite != null:
		_weapon_sprite.visible = false


func _flash_white() -> void:
	if _sprite == null:
		return
	var tw := create_tween()
	tw.tween_property(_sprite, "modulate", Color(3.0, 3.0, 3.0, 1.0), 0.02)
	tw.tween_interval(0.05)
	tw.tween_property(_sprite, "modulate", Color.WHITE, 0.08)


func _spawn_afterimage(tint: Color) -> void:
	if get_parent() == null or _sprite == null or _sprite.texture == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = _sprite.texture
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.hframes = _sprite.hframes
	ghost.vframes = 1
	ghost.frame = _sprite.frame
	ghost.flip_h = _sprite.flip_h
	ghost.scale = _sprite.scale
	ghost.global_position = global_position
	ghost.modulate = tint
	ghost.z_index = 0
	get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.18)
	tw.tween_callback(ghost.queue_free)


func _clear_guard_shield() -> void:
	if _guard_shield_node != null and is_instance_valid(_guard_shield_node):
		_guard_shield_node.queue_free()
	_guard_shield_node = null


func _ensure_ward_aura() -> void:
	if _ward_aura_node != null and is_instance_valid(_ward_aura_node):
		return
	_ward_aura_node = PixelVfx.attach_guard_shield(self, _textures, Color(1.0, 0.86, 0.36, 0.65))


func _get_aim_dir(aim_world_pos: Vector2) -> Vector2:
	if aim_world_pos != Vector2.ZERO:
		var d := aim_world_pos - global_position
		if d.length_squared() > 4.0:
			return d.normalized()
	return Vector2(_facing, 0.0)


func _dmg_mult() -> float:
	var m := 1.30 if relics.has("ember_ring") else 1.0
	if is_night_context:
		m *= _gear_night_dmg_mult
	return m


func _cd_mult() -> float:
	var m := 0.75 if relics.has("quick_cd") else 1.0
	return m * _gear_cd_mult


func _roll_crit() -> bool:
	var chance := (0.18 if relics.has("crit_lens") else 0.0) + _gear_crit_bonus
	return chance > 0.0 and randf() < chance


func _tick_hud_emit(delta: float) -> void:
	_hud_emit_accum += delta
	if _hud_emit_accum >= 0.06:
		_hud_emit_accum = 0.0
		_emit_hud()


func _emit_hud() -> void:
	hud_changed.emit(get_hud_state())
