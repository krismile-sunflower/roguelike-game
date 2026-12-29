extends CharacterBody2D

signal enemy_died(enemy: Node2D, reward_coins: int, is_boss: bool, pos: Vector2)
signal boss_hp_changed(boss_name: String, hp: int, max_hp: int)
signal fire_enemy_projectile(spec: Dictionary)
signal boss_gaze_pulse(origin: Vector2, dir: Vector2, boss_node: Node2D)

const GRAVITY := 980.0

var hp: int = 30
var max_hp: int = 30
var is_boss: bool = false
var is_hidden_boss: bool = false
var enemy_type: String = "slime"
var boss_display_name: String = ""

var _textures: Dictionary = {}
var _sprite: Sprite2D = null
var _hp_back: ColorRect = null
var _hp_fill: ColorRect = null
var _telegraph_label: Label = null
var _base_sprite_scale: Vector2 = Vector2.ONE
var _hit_tween: Tween = null
var _windup_timer: float = 0.0
var _pending_attack: String = ""
var _pending_dir: Vector2 = Vector2.LEFT
var _dead: bool = false
var _contact_damage: int = 12
var _reward_coins: int = 5
var _kb_resist: float = 1.0
var _anim_time: float = 0.0
var _ai_timer: float = 0.6
var _shot_timer: float = 1.6
var _phase_2: bool = false
var _night_active: bool = false
var _night_empowered: bool = false
var _slow_timer: float = 0.0
var _hydra_regenerated: bool = false
var _dash_timer: float = 0.0
var _dash_vel_x: float = 0.0
var _combo_hops: int = 0
var _blink_timer: float = 4.2
var _raw_base_modulate: Color = Color.WHITE
var _base_modulate: Color = Color.WHITE
var _patrol_dir: float = -1.0
var _spawn_y: float = 0.0
var _stage_idx: int = 0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1


func setup(p_enemy_type: String, spawn_pos: Vector2, textures: Dictionary, is_boss_flag: bool = false, stage_index: int = 0) -> void:
	enemy_type = p_enemy_type
	is_boss = is_boss_flag
	_textures = textures
	_stage_idx = stage_index
	global_position = spawn_pos
	_spawn_y = spawn_pos.y
	_dead = false
	_phase_2 = false

	var tex_key := "slime_sheet"
	var hframes := 3
	var target_h := 34.0
	var col_size := Vector2(26.0, 24.0)
	var scale_hp := 1.0 + float(stage_index) * 0.25

	match enemy_type:
		"slime":
			tex_key = "slime_sheet"
			hframes = 3
			target_h = 36.0
			max_hp = int(round(36.0 * scale_hp))
			_contact_damage = 10 + stage_index * 2
			_reward_coins = 4
			col_size = Vector2(28.0, 22.0)
		"bat":
			tex_key = "bat_sheet"
			hframes = 3
			target_h = 38.0
			max_hp = int(round(28.0 * scale_hp))
			_contact_damage = 12 + stage_index * 2
			_reward_coins = 5
			col_size = Vector2(24.0, 20.0)
		"skeleton":
			tex_key = "skeleton_sheet"
			hframes = 4
			target_h = 54.0
			max_hp = int(round(48.0 * scale_hp))
			_contact_damage = 14 + stage_index * 2
			_reward_coins = 7
			col_size = Vector2(24.0, 40.0)
		"cultist":
			tex_key = "cultist_sheet"
			hframes = 3
			target_h = 56.0
			max_hp = int(round(44.0 * scale_hp))
			_contact_damage = 14 + stage_index * 2
			_reward_coins = 8
			col_size = Vector2(24.0, 40.0)
		"brute":
			tex_key = "brute_sheet"
			hframes = 3
			target_h = 66.0
			max_hp = int(round(82.0 * scale_hp))
			_contact_damage = 18 + stage_index * 3
			_reward_coins = 11
			_kb_resist = 0.40
			col_size = Vector2(36.0, 42.0)
		"night_wisp":
			tex_key = "night_wisp_sheet"
			hframes = 3
			target_h = 34.0
			max_hp = int(round(38.0 * scale_hp))
			_contact_damage = 14 + stage_index * 2
			_reward_coins = 9
			col_size = Vector2(24.0, 24.0)
		"boss_minotaur":
			tex_key = "boss_minotaur_sheet"
			hframes = 3
			target_h = 76.0
			max_hp = 220
			boss_display_name = "米诺陶洛斯"
			_contact_damage = 20
			_reward_coins = 40
			_kb_resist = 0.12
			col_size = Vector2(56.0, 68.0)
		"boss_medusa":
			tex_key = "boss_medusa_sheet"
			hframes = 3
			target_h = 72.0
			max_hp = 300
			boss_display_name = "美杜莎"
			_contact_damage = 22
			_reward_coins = 50
			_kb_resist = 0.10
			col_size = Vector2(46.0, 66.0)
		"boss_hydra":
			tex_key = "boss_hydra_sheet"
			hframes = 3
			target_h = 84.0
			max_hp = 390
			boss_display_name = "九头蛇海德拉"
			_contact_damage = 25
			_reward_coins = 62
			_kb_resist = 0.08
			col_size = Vector2(68.0, 74.0)
		"boss_cerberus":
			tex_key = "boss_cerberus_sheet"
			hframes = 3
			target_h = 72.0
			max_hp = 480
			boss_display_name = "刻耳柏洛斯"
			_contact_damage = 28
			_reward_coins = 75
			_kb_resist = 0.10
			col_size = Vector2(64.0, 62.0)
		"boss_hades":
			tex_key = "boss_hades_sheet"
			hframes = 4
			target_h = 90.0
			max_hp = 620
			boss_display_name = "冥王哈迪斯"
			_contact_damage = 32
			_reward_coins = 100
			_kb_resist = 0.06
			col_size = Vector2(58.0, 84.0)
		"boss_erinys":
			tex_key = "boss_erinys_sheet"
			hframes = 4
			target_h = 80.0
			max_hp = 440
			boss_display_name = "暗夜复仇女神·厄里倪厄斯"
			is_hidden_boss = true
			_contact_damage = 28
			_reward_coins = 90
			_kb_resist = 0.10
			col_size = Vector2(54.0, 68.0)
		"boss_slime":
			tex_key = "boss_slime_sheet"
			hframes = 3
			target_h = 92.0
			max_hp = 180
			boss_display_name = "史莱姆王"
			_contact_damage = 18
			_reward_coins = 35
			_kb_resist = 0.15
			col_size = Vector2(68.0, 60.0)
		"boss_brute":
			tex_key = "brute_sheet"
			hframes = 3
			target_h = 94.0
			_base_modulate = Color(1.0, 0.80, 0.62, 1.0)
			max_hp = 260
			boss_display_name = "铁甲巨魔"
			_contact_damage = 22
			_reward_coins = 45
			_kb_resist = 0.10
			col_size = Vector2(58.0, 60.0)
		"boss_wraith":
			tex_key = "cultist_sheet"
			hframes = 3
			target_h = 94.0
			_base_modulate = Color(0.68, 0.96, 1.0, 1.0)
			max_hp = 340
			boss_display_name = "幽冥统领"
			_contact_damage = 24
			_reward_coins = 55
			_kb_resist = 0.10
			col_size = Vector2(46.0, 60.0)
		"boss_cultist":
			tex_key = "cultist_sheet"
			hframes = 3
			target_h = 94.0
			_base_modulate = Color(1.0, 0.56, 0.56, 1.0)
			max_hp = 420
			boss_display_name = "猩红大祭司"
			_contact_damage = 26
			_reward_coins = 65
			_kb_resist = 0.10
			col_size = Vector2(46.0, 60.0)
		"boss_demon":
			tex_key = "boss_demon_sheet"
			hframes = 4
			target_h = 120.0
			max_hp = 540
			boss_display_name = "熔火领主"
			_contact_damage = 30
			_reward_coins = 90
			_kb_resist = 0.08
			col_size = Vector2(64.0, 96.0)

	hp = max_hp
	_raw_base_modulate = _base_modulate

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	add_child(col)

	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex_v: Variant = _textures.get(tex_key)
	if tex_v is Texture2D:
		var et := tex_v as Texture2D
		_sprite.texture = et
		var s := target_h / maxf(float(et.get_height()), 1.0)
		_base_sprite_scale = Vector2(s, s)
	_sprite.hframes = hframes
	_sprite.vframes = 1
	_sprite.scale = _base_sprite_scale
	set_night_mode(_night_active)
	add_child(_sprite)

	_telegraph_label = Label.new()
	_telegraph_label.text = "!"
	_telegraph_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_telegraph_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_telegraph_label.size = Vector2(28.0, 26.0)
	_telegraph_label.position = Vector2(-14.0, -col_size.y * 0.5 - 28.0)
	_telegraph_label.add_theme_font_size_override("font_size", 20 if is_boss else 16)
	_telegraph_label.add_theme_color_override("font_color", Color("#ff5b5b"))
	_telegraph_label.add_theme_color_override("font_outline_color", Color("#0d0b16"))
	_telegraph_label.add_theme_constant_override("outline_size", 3)
	_telegraph_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_telegraph_label.visible = false
	add_child(_telegraph_label)

	# Crisp Terraria-style 2px pixel HP bar UNDER regular enemies
	if not is_boss:
		_hp_back = ColorRect.new()
		_hp_back.size = Vector2(30.0, 4.0)
		_hp_back.position = Vector2(-15.0, col_size.y * 0.5 + 4.0)
		_hp_back.color = Color(0.05, 0.04, 0.09, 0.92)
		_hp_back.visible = false
		_hp_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_hp_back)

		_hp_fill = ColorRect.new()
		_hp_fill.size = Vector2(28.0, 2.0)
		_hp_fill.position = Vector2(1.0, 1.0)
		_hp_fill.color = Color(0.90, 0.24, 0.26, 1.0)
		_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hp_back.add_child(_hp_fill)
	else:
		boss_hp_changed.emit(boss_display_name, hp, max_hp)


func take_damage(amount: int, knockback_vec: Vector2 = Vector2.ZERO) -> bool:
	if _dead or amount <= 0:
		return false
	hp = maxi(hp - amount, 0)
	if knockback_vec != Vector2.ZERO:
		velocity.x = clampf(velocity.x * 0.35 + knockback_vec.x * _kb_resist, -220.0, 220.0)
		velocity.y = clampf(minf(velocity.y, 0.0) + knockback_vec.y * _kb_resist * 0.6, -240.0, 120.0)
	_play_hit_recoil(knockback_vec)
	_refresh_hp_bar()
	if is_boss:
		boss_hp_changed.emit(boss_display_name, hp, max_hp)
		if (not _phase_2) and hp <= max_hp / 2:
			_phase_2 = true
			if enemy_type == "boss_hydra" and not _hydra_regenerated:
				_hydra_regenerated = true
				hp = mini(hp + 35, max_hp)
				boss_hp_changed.emit(boss_display_name, hp, max_hp)
			_raw_base_modulate = _raw_base_modulate.lerp(Color(1.0, 0.45, 0.35, 1.0), 0.45)
			set_night_mode(_night_active)
	if hp <= 0:
		_die()
	return true


func apply_slow(duration: float) -> void:
	_slow_timer = maxf(_slow_timer, duration)
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = Color(0.55, 1.0, 0.65, 1.0)


func set_night_empowered(enabled: bool) -> void:
	_night_empowered = enabled


func set_night_mode(enabled: bool) -> void:
	_night_active = enabled
	if enabled:
		var boosted := _raw_base_modulate * Color(1.16, 1.12, 1.20, 1.0)
		_base_modulate = Color(
			clampf(boosted.r, 0.0, 1.35),
			clampf(boosted.g, 0.0, 1.35),
			clampf(boosted.b, 0.0, 1.35),
			1.0
		)
	else:
		_base_modulate = _raw_base_modulate
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = _base_modulate


func get_contact_damage() -> int:
	return _contact_damage


func _physics_process(delta: float) -> void:
	if _dead:
		return
	var eff_delta := delta
	if _slow_timer > 0.0:
		_slow_timer = maxf(_slow_timer - delta, 0.0)
		eff_delta = delta * 0.55
		if _slow_timer <= 0.0 and _sprite != null:
			_sprite.modulate = _base_modulate
	_anim_time += eff_delta
	var hero := _find_hero()
	var to_hero := (hero.global_position - global_position) if hero != null else Vector2(_patrol_dir * 120.0, 0.0)
	var dist := to_hero.length()
	var dir_x := signf(to_hero.x) if absf(to_hero.x) > 4.0 else _patrol_dir

	if _windup_timer > 0.0:
		_windup_timer = maxf(_windup_timer - eff_delta, 0.0)
		if _telegraph_label != null:
			_telegraph_label.visible = true
			_telegraph_label.add_theme_color_override("font_color", Color("#2ce8f5") if _pending_attack == "medusa_gaze" else Color("#ff5b5b"))
			_telegraph_label.scale = Vector2.ONE * (1.0 + sin(_anim_time * 36.0) * 0.14)
		if _windup_timer <= 0.0:
			_execute_pending_attack(to_hero, dir_x)
			if _telegraph_label != null:
				_telegraph_label.visible = false
	elif _telegraph_label != null and _telegraph_label.visible:
		_telegraph_label.visible = false

	if is_boss:
		_tick_boss_ai(eff_delta, to_hero, dist, dir_x)
	else:
		_tick_regular_ai(eff_delta, to_hero, dist, dir_x)

	if _sprite != null:
		_sprite.flip_h = velocity.x < -8.0 if absf(velocity.x) > 8.0 else dir_x < 0.0
		_sprite.frame = int(floor(_anim_time * (7.0 if _phase_2 else 5.0))) % maxi(_sprite.hframes, 1)


func _tick_regular_ai(delta: float, to_hero: Vector2, dist: float, dir_x: float) -> void:
	match enemy_type:
		"night_wisp":
			var hover_y := _spawn_y + sin(_anim_time * 3.4) * 26.0
			velocity.y = (hover_y - global_position.y) * 3.2
			var desired_x := dir_x * (92.0 if dist > 180.0 else -48.0) if dist < 480.0 else _patrol_dir * 42.0
			velocity.x = move_toward(velocity.x, desired_x, 280.0 * delta)
			_shot_timer -= delta
			if _shot_timer <= 0.0 and dist < 460.0 and _windup_timer <= 0.0:
				_shot_timer = 1.9
				_start_windup("wisp_orb", 0.28, to_hero.normalized())
			move_and_slide()
		"bat":
			var target_vel := to_hero.normalized() * 110.0 if dist < 420.0 else Vector2(_patrol_dir * 60.0, sin(_anim_time * 4.0) * 32.0)
			target_vel.y += sin(_anim_time * 5.0) * 38.0
			velocity = velocity.move_toward(target_vel, 320.0 * delta)
			move_and_slide()
		"cultist":
			var hover_y := _spawn_y + sin(_anim_time * 2.6) * 20.0
			velocity.y = (hover_y - global_position.y) * 3.0
			if dist < 440.0:
				var desired_x := 0.0
				if dist > 260.0:
					desired_x = dir_x * 68.0
				elif dist < 130.0:
					desired_x = -dir_x * 58.0
				velocity.x = move_toward(velocity.x, desired_x, 260.0 * delta)
				_shot_timer -= delta
				if _shot_timer <= 0.0 and _windup_timer <= 0.0:
					_shot_timer = 2.1
					_start_windup("cultist_orb", 0.32, to_hero.normalized())
			else:
				velocity.x = move_toward(velocity.x, 0.0, 200.0 * delta)
			move_and_slide()
		"slime":
			_apply_gravity(delta)
			_ai_timer -= delta
			if is_on_floor():
				velocity.x = move_toward(velocity.x, 0.0, 480.0 * delta)
				if _ai_timer <= 0.0 and dist < 460.0:
					_ai_timer = randf_range(0.85, 1.35)
					velocity.y = -320.0
					velocity.x = dir_x * 135.0
			move_and_slide()
		"skeleton":
			_apply_gravity(delta)
			if dist < 420.0:
				velocity.x = move_toward(velocity.x, dir_x * 92.0, 360.0 * delta)
				_ai_timer -= delta
				if is_on_floor() and _ai_timer <= 0.0 and absf(to_hero.x) > 40.0 and to_hero.y < -28.0:
					_ai_timer = 1.6
					velocity.y = -360.0
				_shot_timer -= delta
				if _shot_timer <= 0.0 and dist > 90.0 and _windup_timer <= 0.0:
					_shot_timer = 2.4
					_start_windup("skeleton_orb", 0.32, Vector2(dir_x, 0.0))
			else:
				velocity.x = move_toward(velocity.x, _patrol_dir * 45.0, 260.0 * delta)
				if is_on_wall():
					_patrol_dir = -_patrol_dir
			move_and_slide()
		"brute":
			_apply_gravity(delta)
			var spd := 125.0 if dist < 360.0 else 48.0
			velocity.x = move_toward(velocity.x, (dir_x if dist < 360.0 else _patrol_dir) * spd, 280.0 * delta)
			if is_on_wall() and dist >= 360.0:
				_patrol_dir = -_patrol_dir
			move_and_slide()


func _tick_boss_ai(delta: float, to_hero: Vector2, _dist: float, dir_x: float) -> void:
	var rate := (1.35 if _phase_2 else 1.0) * (1.15 if _night_empowered else 1.0)
	match enemy_type:
		"boss_minotaur":
			_apply_gravity(delta)
			if _dash_timer > 0.0:
				_dash_timer = maxf(_dash_timer - delta, 0.0)
				velocity.x = _dash_vel_x
				move_and_slide()
				return
			velocity.x = move_toward(velocity.x, dir_x * (75.0 * rate), 240.0 * delta)
			_ai_timer -= delta
			_shot_timer -= delta
			if is_on_floor() and _ai_timer <= 0.0 and _windup_timer <= 0.0:
				_ai_timer = (1.8 if _phase_2 else 2.5) / rate
				_start_windup("minotaur_charge", 0.42, Vector2(dir_x, 0.0))
			elif is_on_floor() and _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (2.6 if _phase_2 else 3.4) / rate
				_start_windup("minotaur_slam", 0.45, Vector2(dir_x, 0.0))
			move_and_slide()
		"boss_medusa":
			var hover_y := _spawn_y + sin(_anim_time * 2.0 * rate) * 28.0
			velocity.y = move_toward(velocity.y, (hover_y - global_position.y) * 2.8, 340.0 * delta)
			velocity.x = move_toward(velocity.x, dir_x * (82.0 * rate), 220.0 * delta)
			_ai_timer -= delta
			_shot_timer -= delta
			if _ai_timer <= 0.0 and _windup_timer <= 0.0:
				_ai_timer = 4.2 / rate
				_start_windup("medusa_gaze", 0.65, to_hero.normalized())
			elif _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (1.6 if _phase_2 else 2.2) / rate
				_start_windup("medusa_fan", 0.34, to_hero.normalized())
			move_and_slide()
		"boss_hydra":
			_apply_gravity(delta)
			velocity.x = move_toward(velocity.x, dir_x * (58.0 * rate), 180.0 * delta)
			_shot_timer -= delta
			if _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (1.5 if _phase_2 else 2.2) / rate
				_start_windup("hydra_acid", 0.38, to_hero.normalized())
			move_and_slide()
		"boss_cerberus":
			_apply_gravity(delta)
			if is_on_floor():
				velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
				_ai_timer -= delta
				_shot_timer -= delta
				if _combo_hops > 0 and _ai_timer <= 0.0:
					_combo_hops -= 1
					_ai_timer = 0.24
					velocity.y = -360.0
					velocity.x = dir_x * (270.0 * rate)
				elif _ai_timer <= 0.0 and _windup_timer <= 0.0:
					_ai_timer = (2.1 if _phase_2 else 2.8) / rate
					_start_windup("cerberus_combo", 0.36, Vector2(dir_x, 0.0))
				elif _shot_timer <= 0.0 and _windup_timer <= 0.0:
					_shot_timer = (2.4 if _phase_2 else 3.2) / rate
					_start_windup("cerberus_breath", 0.38, to_hero.normalized())
			move_and_slide()
		"boss_hades":
			var hover_y := _spawn_y + sin(_anim_time * 2.2 * rate) * 32.0
			velocity.y = move_toward(velocity.y, (hover_y - global_position.y) * 2.8, 360.0 * delta)
			velocity.x = move_toward(velocity.x, dir_x * (105.0 * rate), 240.0 * delta)
			_blink_timer -= delta
			if _blink_timer <= 0.0:
				_blink_timer = (3.4 if _phase_2 else 4.6) / rate
				global_position.x = randf_range(2840.0, 3320.0)
				global_position.y = _spawn_y - 24.0
			_shot_timer -= delta
			_ai_timer -= delta
			if _ai_timer <= 0.0 and _windup_timer <= 0.0:
				_ai_timer = (2.8 if _phase_2 else 3.6) / rate
				_start_windup("hades_lances", 0.42, to_hero.normalized())
			elif _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (2.2 if _phase_2 else 2.9) / rate
				_start_windup("hades_ring", 0.36, to_hero.normalized())
			move_and_slide()
		"boss_erinys":
			if _dash_timer > 0.0:
				_dash_timer = maxf(_dash_timer - delta, 0.0)
				move_and_slide()
				return
			var hover_y := _spawn_y - 110.0 + sin(_anim_time * 2.6 * rate) * 28.0
			velocity.y = move_toward(velocity.y, (hover_y - global_position.y) * 3.0, 380.0 * delta)
			velocity.x = move_toward(velocity.x, dir_x * (145.0 * rate), 280.0 * delta)
			_ai_timer -= delta
			_shot_timer -= delta
			if _ai_timer <= 0.0 and _windup_timer <= 0.0:
				_ai_timer = (2.4 if _phase_2 else 3.2) / rate
				_start_windup("erinys_swoop", 0.40, to_hero.normalized())
			elif _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (1.6 if _phase_2 else 2.3) / rate
				_start_windup("erinys_feathers", 0.34, to_hero.normalized())
			move_and_slide()
		"boss_wraith", "boss_cultist", "boss_demon":
			var hover_y := _spawn_y + sin(_anim_time * 2.2 * rate) * 34.0
			velocity.y = move_toward(velocity.y, (hover_y - global_position.y) * 2.8, 360.0 * delta)
			velocity.x = move_toward(velocity.x, dir_x * (115.0 * rate), 240.0 * delta)
			_shot_timer -= delta
			if _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (1.15 if _phase_2 else 1.65) / rate
				_start_windup("boss_volley", 0.32, to_hero.normalized())
			move_and_slide()
		_:
			# boss_slime / boss_brute ground slam hopper
			_apply_gravity(delta)
			_ai_timer -= delta
			if is_on_floor():
				velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
				if _ai_timer <= 0.0 and _windup_timer <= 0.0:
					_ai_timer = (0.85 if _phase_2 else 1.25) / rate
					_start_windup("boss_leap", 0.28, Vector2(dir_x, -1.0))
			_shot_timer -= delta
			if _shot_timer <= 0.0 and _windup_timer <= 0.0:
				_shot_timer = (1.45 if _phase_2 else 2.2) / rate
				_start_windup("boss_ring", 0.32, Vector2(dir_x, 0.0))
			move_and_slide()


func _start_windup(kind: String, duration: float, dir: Vector2) -> void:
	_pending_attack = kind
	_windup_timer = duration
	_pending_dir = dir.normalized() if dir.length_squared() > 0.001 else Vector2.LEFT
	if _sprite != null:
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", _base_modulate.lerp(Color(1.0, 0.85, 0.45, 1.0), 0.55), duration * 0.5)
		tw.tween_property(_sprite, "modulate", _base_modulate, duration * 0.5)


func _execute_pending_attack(to_hero: Vector2, dir_x: float) -> void:
	var rate := (1.35 if _phase_2 else 1.0) * (1.15 if _night_empowered else 1.0)
	match _pending_attack:
		"wisp_orb":
			var d := to_hero.normalized() if to_hero.length_squared() > 0.001 else _pending_dir
			_emit_orb_styled(d, 250.0, _contact_damage, Color("#c852ff"), 0.0, "proj_enemy_orb")
		"cultist_orb":
			var d := to_hero.normalized() if to_hero.length_squared() > 0.001 else _pending_dir
			_emit_orb(d, 240.0, _contact_damage)
		"skeleton_orb":
			_emit_orb(Vector2(dir_x, 0.0), 290.0, maxi(8, _contact_damage - 2))
		"minotaur_charge":
			_dash_timer = 0.44
			_dash_vel_x = dir_x * (360.0 if _phase_2 else 290.0)
			if _phase_2:
				_ai_timer = 0.9
		"minotaur_slam":
			for sx in [-1.0, 1.0]:
				_emit_orb_styled(Vector2(sx, 0.0), 290.0 * rate, maxi(12, _contact_damage - 2), Color(1.0, 0.56, 0.22, 1.0), 0.0, "proj_sword_beam")
		"medusa_gaze":
			var gdir := to_hero.normalized() if to_hero.length_squared() > 0.001 else _pending_dir
			boss_gaze_pulse.emit(global_position, gdir, self)
		"medusa_fan":
			var base_angle := to_hero.angle() if to_hero.length_squared() > 0.001 else _pending_dir.angle()
			for deg in [-16.0, 0.0, 16.0]:
				_emit_orb_styled(Vector2.from_angle(base_angle + deg_to_rad(deg)), 260.0 * rate, maxi(12, _contact_damage - 4), Color(0.45, 1.0, 0.56, 1.0), 0.0, "proj_fire_arrow")
		"hydra_acid":
			var count := 6 if _phase_2 else 3
			for i in range(count):
				var spread := (float(i) - float(count - 1) * 0.5) * 0.16
				var dir := Vector2(dir_x * 0.65 + spread, -0.78).normalized()
				_emit_orb_styled(dir, 280.0 + float(i) * 28.0, maxi(14, _contact_damage - 4), Color(0.55, 1.0, 0.35, 1.0), 340.0, "proj_enemy_orb")
		"cerberus_combo":
			_combo_hops = 3
			_ai_timer = 0.05
		"cerberus_breath":
			var base_angle := to_hero.angle() if to_hero.length_squared() > 0.001 else _pending_dir.angle()
			for i in range(5):
				var offset := (float(i) - 2.0) * 0.20
				_emit_orb_styled(Vector2.from_angle(base_angle + offset), 270.0 * rate, maxi(14, _contact_damage - 4), Color(1.0, 0.52, 0.18, 1.0), 0.0, "proj_enemy_orb")
		"hades_lances":
			var ldir := to_hero.normalized() if to_hero.length_squared() > 0.001 else _pending_dir
			var perp := Vector2(-ldir.y, ldir.x)
			for side_sign in [-1.0, 1.0]:
				_emit_orb_styled(ldir, 320.0 * rate, maxi(16, _contact_damage - 4), Color(0.58, 0.90, 1.0, 1.0), 0.0, "proj_sword_beam", perp * (14.0 * side_sign))
		"hades_ring":
			var count := 8
			for i in range(count):
				var ang := TAU * float(i) / float(count)
				_emit_orb_styled(Vector2.from_angle(ang), 230.0 * rate, maxi(14, _contact_damage - 6), Color(0.68, 0.56, 1.0, 1.0), 0.0, "proj_enemy_orb")
		"erinys_swoop":
			var sdir := to_hero.normalized() if to_hero.length_squared() > 0.001 else _pending_dir
			_dash_timer = 0.42
			velocity = sdir * (380.0 * rate)
		"erinys_feathers":
			var base_angle := to_hero.angle() if to_hero.length_squared() > 0.001 else _pending_dir.angle()
			var count := 5 if _phase_2 else 3
			for i in range(count):
				var offset := (float(i) - float(count - 1) * 0.5) * 0.22
				_emit_orb_styled(Vector2.from_angle(base_angle + offset), 310.0 * rate, maxi(14, _contact_damage - 4), Color(1.0, 0.30, 0.42, 1.0), 0.0, "proj_fire_arrow")
		"boss_volley":
			var volley := 5 if _phase_2 else 3
			var base_angle := to_hero.angle() if to_hero.length_squared() > 0.001 else _pending_dir.angle()
			for i in range(volley):
				var offset := (float(i) - float(volley - 1) * 0.5) * 0.28
				_emit_orb(Vector2.from_angle(base_angle + offset), 260.0 * rate, maxi(12, _contact_damage - 4))
		"boss_leap":
			if is_on_floor():
				velocity.y = -460.0 if enemy_type == "boss_slime" else -380.0
				velocity.x = dir_x * (195.0 * rate)
		"boss_ring":
			var count := 6 if _phase_2 else 4
			for i in range(count):
				var ang := TAU * float(i) / float(count)
				_emit_orb(Vector2.from_angle(ang), 210.0, maxi(10, _contact_damage - 4))
	_pending_attack = ""


func _emit_orb_styled(dir: Vector2, speed: float, dmg: int, tint: Color, grav: float, tex_key: String, pos_offset: Vector2 = Vector2.ZERO) -> void:
	var n := dir.normalized() if dir.length_squared() > 0.001 else Vector2.LEFT
	fire_enemy_projectile.emit({
		"tex_key": tex_key,
		"pos": global_position + n * 20.0 + pos_offset,
		"dir": n,
		"speed": speed,
		"damage": dmg,
		"knockback": 120.0,
		"from_player": false,
		"pierce": 1,
		"gravity": grav,
		"lifetime": 2.8,
		"tint": tint,
		"scale": 2.0,
		"rotate_to_vel": tex_key != "proj_enemy_orb",
	})


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 600.0)


func _emit_orb(dir: Vector2, speed: float, dmg: int) -> void:
	var n := dir.normalized() if dir.length_squared() > 0.001 else Vector2.LEFT
	fire_enemy_projectile.emit({
		"tex_key": "proj_enemy_orb",
		"pos": global_position + n * 20.0,
		"dir": n,
		"speed": speed,
		"damage": dmg,
		"knockback": 120.0,
		"from_player": false,
		"pierce": 1,
		"gravity": 0.0,
		"lifetime": 2.6,
		"tint": Color.WHITE,
		"scale": 2.0,
		"rotate_to_vel": false,
	})


func _refresh_hp_bar() -> void:
	if _hp_back == null or _hp_fill == null:
		return
	var ratio := clampf(float(hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
	_hp_back.visible = ratio < 1.0 and ratio > 0.0
	_hp_fill.size.x = 28.0 * ratio


func _play_hit_recoil(knockback_vec: Vector2) -> void:
	if _sprite == null:
		return
	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	var jolt_sign := 1.0 if knockback_vec.x >= 0.0 else -1.0
	if absf(knockback_vec.x) < 1.0:
		jolt_sign = -_patrol_dir
	_sprite.modulate = Color(2.6, 2.6, 2.6, 1.0)
	_sprite.scale = _base_sprite_scale * Vector2(1.22, 0.80)
	_sprite.position = Vector2(jolt_sign * 3.5, 0.0)
	_hit_tween = create_tween()
	_hit_tween.set_parallel(true)
	_hit_tween.tween_property(_sprite, "modulate", _base_modulate, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_hit_tween.tween_property(_sprite, "scale", _base_sprite_scale, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hit_tween.tween_property(_sprite, "position", Vector2.ZERO, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _die() -> void:
	if _dead:
		return
	_dead = true
	enemy_died.emit(self, _reward_coins, is_boss, global_position)
	queue_free()


func _find_hero() -> Node2D:
	if not is_inside_tree():
		return null
	var node := get_tree().get_first_node_in_group("adventure_hero")
	if node is Node2D:
		return node as Node2D
	return null
