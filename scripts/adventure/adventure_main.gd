extends Node2D

const AdventureData := preload("res://scripts/adventure/adventure_data.gd")
const StageBuilder := preload("res://scripts/adventure/stage_builder.gd")
const HeroController := preload("res://scripts/adventure/hero_controller.gd")
const EnemyActor := preload("res://scripts/adventure/enemy_actor.gd")
const ProjectileFx := preload("res://scripts/adventure/projectile_fx.gd")
const PixelVfx := preload("res://scripts/pixel_vfx.gd")
const TerrariaHud := preload("res://scripts/adventure/terraria_hud.gd")
const TerrariaOverlays := preload("res://scripts/adventure/terraria_overlays.gd")

const BOSS_TRIGGER_MARGIN := 260.0
const CHEST_OPEN_DIST := 46.0
const CHEST_INTERACT_DIST := 76.0
const FORGE_INTERACT_DIST := 88.0
const ALTAR_INTERACT_DIST := 96.0
const LOOT_AUTO_DIST := 28.0
const LOOT_INTERACT_DIST := 115.0
const CAMPFIRE_HEAL_DIST := 78.0
const CAMPFIRE_HEAL_INTERVAL := 0.8
const PORTAL_ENTER_DIST := 46.0
const PICKUP_MAGNET_DIST := 92.0
const PICKUP_COLLECT_DIST := 22.0
const HERO_HIT_RADIUS := 16.0
const PARRY_WINDOW_DURATION := 0.45

const DAY_CYCLE_SECONDS := 240.0
const NIGHT_SPAWN_INTERVAL := 16.0
const MAX_EXTRA_NIGHT_MOBS := 3
const FORGE_POTION_PACK_PRICE := 18
const FORGE_SUNDIAL_PRICE := 15

var textures: Dictionary = {}
var stage_root: Node2D = null
var hero: CharacterBody2D = null
var enemies: Array[Node2D] = []
var boss_actor: Node2D = null
var portal_unlocked: bool = false
var portal_pos: Vector2 = Vector2.ZERO
var stage_index: int = 0
var is_playing: bool = false
var is_paused: bool = false
var is_night_mode: bool = false

var _world_modulate: CanvasModulate = null
var _sky_sprite: Sprite2D = null
var _far_sprite: Sprite2D = null
var _night_lights: Array[Dictionary] = []
var _portal_light: PointLight2D = null
var _forge_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _forge_node: Sprite2D = null
var _night_altar_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _night_altar_node: Sprite2D = null
var _night_altar_light: PointLight2D = null
var _night_tween: Tween = null

var _day_time: float = 24.0
var _was_night: bool = false
var _last_forest_sky_night: int = -1
var _night_spawn_timer: float = NIGHT_SPAWN_INTERVAL
var _night_boss_spawned: bool = false
var _night_boss_defeated: bool = false
var _night_boss_actor: Node2D = null
var _extra_night_mobs: Array[Node2D] = []

var _world_root: Node2D = null
var _fx_root: Node2D = null
var _menu_camera: Camera2D = null
var _hud: CanvasLayer = null
var _overlays: CanvasLayer = null

var _projectiles: Array[Area2D] = []
var _pickups: Array[Dictionary] = []
var _loot_drops: Array[Dictionary] = []
var _chests: Array[Dictionary] = []
var _campfires: Array[Dictionary] = []
var _hazards: Array[Rect2] = []
var _animated_props: Array[Dictionary] = []
var _portal_node: Sprite2D = null
var _stage_width: float = AdventureData.STAGE_WIDTH
var _boss_arena_x: float = 2752.0
var _boss_spawn_pos: Vector2 = Vector2(3040.0, 416.0)
var _boss_spawned: bool = false
var _boss_defeated: bool = false
var _draft_choices: Array[Dictionary] = []
var _run_coins: int = 0
var _run_kills: int = 0
var _run_score: int = 0
var _run_relics: Array[String] = []
var _anim_time: float = 0.0
var _campfire_timer: float = 0.0
var _menu_scroll_x: float = 280.0
var _menu_scroll_dir: float = 1.0
var _shake_timer: float = 0.0
var _shake_duration: float = 0.001
var _shake_strength: float = 0.0
var _shake_dir: Vector2 = Vector2.ZERO
var _parry_window_timer: float = 0.0
var _parry_radius: float = 68.0
var _hud_sync_timer: float = 0.0
var _thorns_cd: float = 0.0
var _combo_count: int = 0
var _combo_timer: float = 0.0
var _campfire_spark_accum: float = 0.0
var _interact_layer: CanvasLayer = null
var _interact_prompt: Control = null
var _interact_bg: ColorRect = null
var _interact_inner: ColorRect = null
var _interact_rim: ColorRect = null
var _interact_label: Label = null
var _aim_reticle: Node2D = null


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#0d0b16"))
	textures = AdventureData.load_all_textures()

	_world_modulate = CanvasModulate.new()
	_world_modulate.name = "WorldModulate"
	_world_modulate.color = Color.WHITE
	add_child(_world_modulate)

	_world_root = Node2D.new()
	_world_root.name = "WorldRoot"
	add_child(_world_root)

	_fx_root = Node2D.new()
	_fx_root.name = "FxRoot"
	_fx_root.z_index = 10
	add_child(_fx_root)

	_menu_camera = Camera2D.new()
	_menu_camera.name = "MenuCamera"
	_menu_camera.zoom = Vector2(1.5, 1.5)
	_menu_camera.position = Vector2(_menu_scroll_x, 300.0)
	_menu_camera.limit_left = 32
	_menu_camera.limit_top = 0
	_menu_camera.limit_right = int(AdventureData.STAGE_WIDTH) - 32
	_menu_camera.limit_bottom = 544
	add_child(_menu_camera)

	_build_interact_prompt()
	_build_aim_reticle()

	_hud = TerrariaHud.new()
	_hud.name = "TerrariaHud"
	add_child(_hud)
	_hud.setup(textures, {
		"on_hotbar_clicked": _on_hud_hotbar_clicked,
		"on_skill_clicked": _on_hud_skill_clicked,
		"on_toggle_relics": _on_toggle_relics,
		"on_pause": _on_toggle_pause,
		"on_toggle_night": advance_time_phase,
	})
	_hud.visible = false

	_overlays = TerrariaOverlays.new()
	_overlays.name = "TerrariaOverlays"
	add_child(_overlays)
	_overlays.setup(textures, {
		"on_start": start_new_adventure,
		"on_controls": _on_show_controls,
		"on_quit": _on_quit_game,
		"on_resume": _on_resume_game,
		"on_restart": start_new_adventure,
		"on_home": _on_return_home,
		"on_relic_picked": select_relic_and_advance,
		"on_close_controls": _on_close_controls,
		"on_close_relics": _on_close_relics,
		"on_toggle_night": advance_time_phase,
		"on_equip_gear": _on_equip_gear,
		"on_forge_buy": _on_forge_buy,
		"on_close_forge": _on_close_forge,
	})

	_load_stage(0)
	_set_menu_mode()


func start_new_adventure() -> void:
	stage_index = 0
	_run_coins = 0
	_run_kills = 0
	_run_score = 0
	_run_relics.clear()
	_draft_choices.clear()
	_parry_window_timer = 0.0
	_campfire_timer = 0.0
	_shake_timer = 0.0
	_shake_strength = 0.0
	_shake_dir = Vector2.ZERO
	_combo_count = 0
	_combo_timer = 0.0
	_thorns_cd = 0.0
	_night_spawn_timer = NIGHT_SPAWN_INTERVAL
	is_paused = false
	get_tree().paused = false

	if is_instance_valid(hero):
		hero.queue_free()
		hero = null

	_create_hero()
	_load_stage(0)
	is_playing = true
	if is_instance_valid(_menu_camera):
		_menu_camera.enabled = false
	_activate_hero_camera()
	if is_instance_valid(_overlays):
		_overlays.hide_all()
	if is_instance_valid(_hud):
		_hud.visible = true
		_hud.set_boss_bar(false)
		_sync_hud()


func select_relic_and_advance(relic_id: String) -> void:
	if relic_id != "" and not _run_relics.has(relic_id):
		_run_relics.append(relic_id)
		if is_instance_valid(hero):
			hero.apply_relic(relic_id)
		_run_score += 120

	_draft_choices.clear()
	is_paused = false
	get_tree().paused = false
	if is_instance_valid(_overlays):
		_overlays.hide_all()

	if stage_index + 1 >= AdventureData.STAGES.size():
		_show_result_screen(true)
		return

	stage_index += 1
	_load_stage(stage_index)
	is_playing = true
	_activate_hero_camera()
	if is_instance_valid(_hud):
		_hud.visible = true
		_hud.set_boss_bar(false)
		_sync_hud()
		_hud.show_banner(_current_stage_name(), Color("#ffe787"))


func _on_boss_defeated() -> void:
	if portal_unlocked:
		return
	portal_unlocked = true
	_boss_defeated = true
	var drop_origin := portal_pos + Vector2(-96.0, -16.0)
	if is_instance_valid(boss_actor):
		drop_origin = boss_actor.global_position
	boss_actor = null
	if is_instance_valid(_hud):
		_hud.set_boss_bar(false)
		_hud.show_banner("传送门已开启！", Color("#2ce8f5"))

	if is_instance_valid(_portal_node):
		var open_tex := _get_texture("portal_open_sheet")
		if open_tex != null:
			var hf := 4 if open_tex.get_width() >= open_tex.get_height() * 3 else 2
			_portal_node.texture = open_tex
			_portal_node.hframes = hf
			_portal_node.vframes = 1
			_portal_node.frame = 0
			_portal_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var ps := 96.0 / maxf(float(open_tex.get_height()), 1.0)
			_portal_node.scale = Vector2(ps, ps)
			_animated_props.append({
				"sprite": _portal_node,
				"hframes": hf,
				"fps": 6.0,
				"phase": 0.0,
			})

	if is_instance_valid(_portal_light):
		_portal_light.energy = 1.45 if is_night_mode else 0.0

	var stage: Dictionary = AdventureData.STAGES[clampi(stage_index, 0, AdventureData.STAGES.size() - 1)]
	var boss_drop_id := str(stage.get("boss_drop", ""))
	if boss_drop_id != "":
		spawn_loot_drop(boss_drop_id, drop_origin)
	if is_night_mode:
		var sky_drops_var: Variant = stage.get("sky_drops", [])
		if sky_drops_var is Array and not (sky_drops_var as Array).is_empty():
			var sky_arr := sky_drops_var as Array
			var bonus_id := str(sky_arr[randi() % sky_arr.size()])
			spawn_loot_drop(bonus_id, drop_origin + Vector2(28.0, -6.0))
		for _i in range(4):
			_spawn_pickup("coin", drop_origin + Vector2(randf_range(-20.0, 20.0), -10.0), 6)

	if is_instance_valid(_fx_root):
		PixelVfx.play_whirl_ring(_fx_root, textures, portal_pos, Color("#2ce8f5"), 1.35)
		PixelVfx.play_sunder_slam(_fx_root, textures, portal_pos, Color("#ffe787"), 1.2)
		ParticleManager.play_crit_burst(portal_pos)
		ProjectileFx.spawn_floating_text(_fx_root, portal_pos + Vector2(0.0, -48.0), "传送门开启!", Color("#a8f7ff"), true)

	_trigger_shake(0.26, 3.0)


func summon_night_boss() -> Node2D:
	if not is_night_mode or _night_boss_spawned or _night_boss_defeated:
		return null
	if _night_altar_pos.x < -500.0:
		return null
	_night_boss_spawned = true
	var spawn_pos := _night_altar_pos + Vector2(0.0, -140.0)
	var boss := _spawn_enemy("boss_erinys", spawn_pos, true)
	if is_instance_valid(boss):
		boss.set("is_hidden_boss", true)
		_night_boss_actor = boss
		var b_name := str(boss.get("boss_display_name"))
		if b_name == "":
			b_name = "暗夜复仇女神·厄里倪厄斯"
		var cur_hp := int(boss.get("hp"))
		var max_hp_val := int(boss.get("max_hp"))
		if is_instance_valid(_hud):
			_hud.set_boss_bar(true, b_name, cur_hp, max_hp_val)
			_hud.show_banner("⚠ 暗夜复仇女神 · 厄里倪厄斯 降临！", Color("#ff7a7a"))
		if is_instance_valid(_fx_root):
			PixelVfx.play_sunder_slam(_fx_root, textures, _night_altar_pos, Color("#c86bff"), 1.45)
			PixelVfx.play_whirl_ring(_fx_root, textures, spawn_pos, Color("#ff7a7a"), 1.25)
			ParticleManager.play_crit_burst(spawn_pos)
	_trigger_shake(0.32, 3.6)
	return boss


func spawn_loot_drop(gear_id: String, pos: Vector2) -> void:
	if not is_instance_valid(_world_root):
		return
	var def := AdventureData.get_gear_def(gear_id)
	if def.is_empty():
		return

	var rarity := str(def.get("rarity", "common"))
	var rarity_col := AdventureData.get_rarity_color(rarity)

	var holder := Node2D.new()
	holder.position = pos
	holder.z_index = 12
	_world_root.add_child(holder)

	var beam_outer := ColorRect.new()
	beam_outer.position = Vector2(-7.0, -86.0)
	beam_outer.size = Vector2(14.0, 96.0)
	beam_outer.color = Color(rarity_col.r, rarity_col.g, rarity_col.b, 0.30)
	beam_outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(beam_outer)

	var beam_core := ColorRect.new()
	beam_core.position = Vector2(-2.0, -86.0)
	beam_core.size = Vector2(4.0, 96.0)
	beam_core.color = Color(rarity_col.r, rarity_col.g, rarity_col.b, 0.62)
	beam_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(beam_core)

	var sp := Sprite2D.new()
	var icon_key := str(def.get("icon", "ic_sword"))
	var icon_tex := _get_texture(icon_key)
	if icon_tex != null:
		sp.texture = icon_tex
		var s := 26.0 / maxf(float(maxi(icon_tex.get_width(), icon_tex.get_height())), 1.0)
		sp.scale = Vector2(s, s)
	sp.centered = true
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sp)

	_loot_drops.append({
		"node": holder,
		"sprite": sp,
		"gear_id": gear_id,
		"name": str(def.get("name", gear_id)),
		"rarity": rarity,
		"rarity_color": rarity_col,
		"vel": Vector2(randf_range(-58.0, 58.0), -190.0),
		"age": 0.0,
		"grounded": false,
		"base_y": pos.y,
	})


func get_clock_text() -> String:
	var total_minutes := int(fmod(360.0 + (_day_time / DAY_CYCLE_SECONDS) * 1440.0, 1440.0))
	var hh := int(total_minutes / 60)
	var mm := total_minutes % 60
	var phase := get_day_phase()
	var icon_str := "☀"
	if phase == "night":
		icon_str = "🌙"
	elif phase == "dawn" or phase == "dusk":
		icon_str = "🌅"
	return "%s %02d:%02d" % [icon_str, hh, mm]


func get_day_phase() -> String:
	if _day_time >= 228.0 or _day_time < 16.0:
		return "dawn"
	if _day_time < 104.0:
		return "day"
	if _day_time < 120.0:
		return "dusk"
	return "night"


func advance_time_phase() -> void:
	if _day_time < 120.0:
		_day_time = 122.0
	else:
		_day_time = 20.0
	_apply_cycle_lighting(true)


func toggle_night_mode() -> void:
	set_night_mode(not is_night_mode, true)


func set_night_mode(enabled: bool, show_toast: bool = true) -> void:
	if is_instance_valid(_night_tween):
		_night_tween.kill()
		_night_tween = null

	is_night_mode = enabled
	_day_time = 150.0 if enabled else 30.0
	_was_night = not enabled
	_apply_cycle_lighting(show_toast, true)


func _apply_cycle_lighting(show_toast: bool = false, force_sync: bool = false) -> void:
	var stage: Dictionary = AdventureData.STAGES[clampi(stage_index, 0, AdventureData.STAGES.size() - 1)]
	var stage_id := str(stage.get("id", "forest"))
	var is_forest := stage_id == "forest"

	var night_world := Color(0.48, 0.52, 0.74, 1.0) if is_forest else Color(0.56, 0.54, 0.78, 1.0)
	var dawn_world := Color(0.92, 0.78, 0.76, 1.0)
	var dusk_world := Color(0.84, 0.64, 0.62, 1.0)
	var night_sky_tint := Color(0.64, 0.66, 0.88, 1.0)

	var world_target := Color.WHITE
	var sky_mod_target := Color.WHITE
	var light_ratio := 0.0

	if _day_time >= 228.0:
		var t := (_day_time - 228.0) / 12.0
		world_target = night_world.lerp(dawn_world, t)
		sky_mod_target = night_sky_tint.lerp(Color.WHITE, t * 0.5) if not is_forest else Color.WHITE
		light_ratio = lerpf(1.0, 0.45, t)
	elif _day_time < 16.0:
		var t := _day_time / 16.0
		world_target = dawn_world.lerp(Color.WHITE, t)
		sky_mod_target = Color.WHITE
		light_ratio = lerpf(0.45, 0.0, t)
	elif _day_time < 104.0:
		world_target = Color.WHITE
		sky_mod_target = Color.WHITE
		light_ratio = 0.0
	elif _day_time < 112.0:
		var t := (_day_time - 104.0) / 8.0
		world_target = Color.WHITE.lerp(dusk_world, t)
		sky_mod_target = Color.WHITE.lerp(Color(0.95, 0.78, 0.72, 1.0), t) if not is_forest else Color.WHITE
		light_ratio = lerpf(0.0, 0.45, t)
	elif _day_time < 120.0:
		var t := (_day_time - 112.0) / 8.0
		world_target = dusk_world.lerp(night_world, t)
		sky_mod_target = Color(0.95, 0.78, 0.72, 1.0).lerp(night_sky_tint, t) if not is_forest else Color.WHITE
		light_ratio = lerpf(0.45, 1.0, t)
	else:
		world_target = night_world
		sky_mod_target = night_sky_tint if not is_forest else Color.WHITE
		light_ratio = 1.0

	var now_night := _day_time >= 120.0
	var night_int := 1 if now_night else 0

	if is_forest and is_instance_valid(_sky_sprite) and _last_forest_sky_night != night_int:
		_last_forest_sky_night = night_int
		var sky_key := str(stage.get("night_sky", "sky_night")) if now_night else str(stage.get("sky", "sky_twilight"))
		var sky_tex := _get_texture(sky_key)
		if sky_tex != null:
			_sky_sprite.texture = sky_tex
			_sky_sprite.scale = Vector2(
				1280.0 / maxf(float(sky_tex.get_width()), 1.0),
				720.0 / maxf(float(sky_tex.get_height()), 1.0)
			)
		elif now_night:
			var day_sky_tex := _get_texture(str(stage.get("sky", "sky_twilight")))
			if day_sky_tex != null:
				_sky_sprite.texture = day_sky_tex
				_sky_sprite.scale = Vector2(
					1280.0 / maxf(float(day_sky_tex.get_width()), 1.0),
					720.0 / maxf(float(day_sky_tex.get_height()), 1.0)
				)
			sky_mod_target = Color(0.32, 0.36, 0.62, 1.0)
		if is_instance_valid(_far_sprite):
			var far_key := str(stage.get("night_far", "far_night_stars")) if now_night else str(stage.get("far_bg", "far_mountains"))
			var far_tex := _get_texture(far_key)
			if far_tex != null:
				_far_sprite.texture = far_tex
				_far_sprite.scale = Vector2(
					1280.0 / maxf(float(far_tex.get_width()), 1.0),
					720.0 / maxf(float(far_tex.get_height()), 1.0)
				)

	if is_instance_valid(_world_modulate):
		_world_modulate.color = world_target
	if is_instance_valid(_sky_sprite):
		if is_forest and now_night and _get_texture(str(stage.get("night_sky", "sky_night"))) == null:
			_sky_sprite.modulate = Color(0.32, 0.36, 0.62, 1.0)
		else:
			_sky_sprite.modulate = sky_mod_target

	for entry: Dictionary in _night_lights:
		var l_var: Variant = entry.get("light")
		if is_instance_valid(l_var) and l_var is PointLight2D:
			var pl := l_var as PointLight2D
			pl.energy = float(entry.get("target_energy", 1.2)) * light_ratio

	if is_instance_valid(_portal_light):
		_portal_light.energy = (1.45 * light_ratio) if portal_unlocked else 0.0

	if is_instance_valid(_night_altar_node):
		var altar_active := now_night and not _night_boss_defeated
		if _night_altar_node.hframes >= 2:
			_night_altar_node.frame = 1 if altar_active else 0
	if is_instance_valid(_night_altar_light):
		_night_altar_light.energy = (1.6 * light_ratio) if (not _night_boss_defeated) else 0.0

	is_night_mode = now_night
	var transitioned := (now_night != _was_night) or force_sync
	if transitioned:
		_was_night = now_night
		if is_instance_valid(hero):
			hero.set("is_night_context", now_night)
			if hero.has_method("set_night_light"):
				hero.call("set_night_light", now_night)
		for enemy: Node2D in enemies:
			if is_instance_valid(enemy):
				if enemy.has_method("set_night_mode"):
					enemy.call("set_night_mode", now_night)
				if enemy.has_method("set_night_empowered"):
					enemy.call("set_night_empowered", now_night)
		if is_instance_valid(_overlays) and _overlays.has_method("set_night_mode"):
			_overlays.call("set_night_mode", now_night)
		_sync_hud()
		if show_toast and is_playing and is_instance_valid(_hud):
			if now_night:
				_hud.show_banner("🌙 黑夜降临 · 暗夜祭坛已苏醒 (+25% 金币)", Color("#a8f7ff"))
			else:
				_hud.show_banner("☀ 黎明到来 · 晨光初现", Color("#ffe787"))


func _create_hero() -> void:
	hero = HeroController.new()
	hero.name = "Hero"
	add_child(hero)
	hero.setup(textures)
	hero.attack_melee.connect(_on_hero_attack_melee)
	hero.fire_projectile.connect(_on_hero_fire_projectile)
	hero.parry_triggered.connect(_on_hero_parry_triggered)
	hero.hud_changed.connect(_on_hero_hud_changed)
	hero.hero_died.connect(_on_hero_died)
	hero.request_shake.connect(_trigger_shake)
	hero.heal_fx.connect(_on_hero_heal_fx)


func _activate_hero_camera() -> void:
	if not is_instance_valid(hero):
		return
	var cam := _find_hero_camera()
	if cam != null:
		cam.enabled = true
		cam.make_current()


func _find_hero_camera() -> Camera2D:
	if not is_instance_valid(hero):
		return null
	for child: Node in hero.get_children():
		if child is Camera2D:
			return child as Camera2D
	return null


func _set_menu_mode() -> void:
	is_playing = false
	is_paused = false
	get_tree().paused = false
	if is_instance_valid(hero):
		hero.visible = false
		var cam := _find_hero_camera()
		if cam != null:
			cam.enabled = false
	if is_instance_valid(_menu_camera):
		_menu_camera.enabled = true
		_menu_camera.make_current()
	if is_instance_valid(_hud):
		_hud.visible = false
		_hud.set_boss_bar(false)
	if is_instance_valid(_overlays):
		_overlays.hide_all()
		_overlays.show_menu()
		if _overlays.has_method("set_night_mode"):
			_overlays.call("set_night_mode", is_night_mode)


func _load_stage(idx: int) -> void:
	_clear_world()
	portal_unlocked = false
	_boss_spawned = false
	_boss_defeated = false
	boss_actor = null
	_night_boss_spawned = false
	_night_boss_defeated = false
	_night_boss_actor = null
	_night_spawn_timer = NIGHT_SPAWN_INTERVAL
	_campfire_timer = 0.0
	_parry_window_timer = 0.0
	_last_forest_sky_night = -1

	var clamped_idx := clampi(idx, 0, AdventureData.STAGES.size() - 1)
	stage_index = clamped_idx
	var info: Dictionary = StageBuilder.build_stage(_world_root, clamped_idx, textures)

	var sr_var: Variant = info.get("stage_root")
	stage_root = sr_var as Node2D if sr_var is Node2D else null

	var spawn_pos: Vector2 = info.get("spawn_pos", Vector2(128.0, 384.0))
	_boss_arena_x = float(info.get("boss_arena_x", 2752.0))
	_boss_spawn_pos = info.get("boss_spawn_pos", Vector2(_boss_arena_x + 320.0, 400.0))
	portal_pos = info.get("portal_pos", Vector2(3328.0, 400.0))
	var pn_var: Variant = info.get("portal_node")
	_portal_node = pn_var as Sprite2D if pn_var is Sprite2D else null
	_stage_width = float(info.get("stage_width", AdventureData.STAGE_WIDTH))

	var fp_var: Variant = info.get("forge_pos", Vector2(-9999.0, -9999.0))
	_forge_pos = fp_var as Vector2 if fp_var is Vector2 else Vector2(-9999.0, -9999.0)
	var fn_var: Variant = info.get("forge_node")
	_forge_node = fn_var as Sprite2D if fn_var is Sprite2D else null

	var nap_var: Variant = info.get("night_altar_pos", Vector2(-9999.0, -9999.0))
	_night_altar_pos = nap_var as Vector2 if nap_var is Vector2 else Vector2(-9999.0, -9999.0)
	var nan_var: Variant = info.get("night_altar_node")
	_night_altar_node = nan_var as Sprite2D if nan_var is Sprite2D else null
	var nal_var: Variant = info.get("night_altar_light")
	_night_altar_light = nal_var as PointLight2D if nal_var is PointLight2D else null

	_chests.clear()
	var chests_var: Variant = info.get("chests", [])
	if chests_var is Array:
		for c_item: Variant in chests_var:
			if c_item is Dictionary:
				_chests.append(c_item as Dictionary)

	_campfires.clear()
	var cf_var: Variant = info.get("campfires", [])
	if cf_var is Array:
		for cf_item: Variant in cf_var:
			if cf_item is Dictionary:
				_campfires.append(cf_item as Dictionary)

	_hazards.clear()
	var haz_var: Variant = info.get("hazards", [])
	if haz_var is Array:
		for h_item: Variant in haz_var:
			if h_item is Rect2:
				_hazards.append(h_item as Rect2)

	_animated_props.clear()
	var ap_var: Variant = info.get("animated_props", [])
	if ap_var is Array:
		for ap_item: Variant in ap_var:
			if ap_item is Dictionary:
				_animated_props.append(ap_item as Dictionary)

	var sky_var: Variant = info.get("sky_sprite")
	_sky_sprite = sky_var as Sprite2D if sky_var is Sprite2D else null
	var far_var: Variant = info.get("far_sprite")
	_far_sprite = far_var as Sprite2D if far_var is Sprite2D else null
	var pl_var: Variant = info.get("portal_light")
	_portal_light = pl_var as PointLight2D if pl_var is PointLight2D else null

	_night_lights.clear()
	var nl_var: Variant = info.get("night_lights", [])
	if nl_var is Array:
		for nl_item: Variant in nl_var:
			if nl_item is Dictionary:
				_night_lights.append(nl_item as Dictionary)

	if is_instance_valid(_menu_camera):
		_menu_camera.limit_right = int(_stage_width)

	if is_instance_valid(hero):
		hero.visible = true
		hero.reset_for_stage(spawn_pos, _stage_width)

	var spawns_var: Variant = info.get("enemy_spawns", [])
	if spawns_var is Array:
		for sp_item: Variant in spawns_var:
			if sp_item is Dictionary:
				var sp_dict: Dictionary = sp_item as Dictionary
				var e_type := str(sp_dict.get("type", "slime"))
				var e_pos: Vector2 = sp_dict.get("pos", Vector2(400.0, 384.0))
				_spawn_enemy(e_type, e_pos, false)

	_apply_cycle_lighting(false, true)
	_sync_hud()


func _clear_world() -> void:
	for proj: Area2D in _projectiles:
		if is_instance_valid(proj):
			proj.queue_free()
	_projectiles.clear()
	_pickups.clear()
	_loot_drops.clear()
	enemies.clear()
	_extra_night_mobs.clear()
	boss_actor = null
	_night_boss_actor = null
	_chests.clear()
	_campfires.clear()
	_hazards.clear()
	_animated_props.clear()
	_night_lights.clear()
	_sky_sprite = null
	_far_sprite = null
	_portal_light = null
	_portal_node = null
	_forge_node = null
	_forge_pos = Vector2(-9999.0, -9999.0)
	_night_altar_node = null
	_night_altar_light = null
	_night_altar_pos = Vector2(-9999.0, -9999.0)
	stage_root = null

	if is_instance_valid(_world_root):
		for child: Node in _world_root.get_children():
			child.queue_free()
	if is_instance_valid(_fx_root):
		for child: Node in _fx_root.get_children():
			child.queue_free()


func _spawn_enemy(enemy_type: String, pos: Vector2, is_boss_flag: bool) -> Node2D:
	if not is_instance_valid(_world_root):
		return null
	var enemy := EnemyActor.new()
	_world_root.add_child(enemy)
	enemy.setup(enemy_type, pos, textures, is_boss_flag, stage_index)
	if enemy.has_method("set_night_mode"):
		enemy.call("set_night_mode", is_night_mode)
	if enemy.has_method("set_night_empowered"):
		enemy.call("set_night_empowered", is_night_mode)
	enemy.enemy_died.connect(_on_enemy_died)
	enemy.boss_hp_changed.connect(_on_boss_hp_changed)
	enemy.fire_enemy_projectile.connect(_on_enemy_fire_projectile)
	if enemy.has_signal("boss_gaze_pulse"):
		enemy.connect("boss_gaze_pulse", _on_boss_gaze_pulse)
	enemies.append(enemy)
	return enemy


func _spawn_stage_boss() -> void:
	if _boss_spawned or _boss_defeated:
		return
	_boss_spawned = true
	var stage: Dictionary = AdventureData.STAGES[stage_index]
	var boss_id := str(stage.get("boss_id", "boss_minotaur"))
	var boss_name := str(stage.get("boss_name", "首领"))
	var boss := _spawn_enemy(boss_id, _boss_spawn_pos, true)
	boss_actor = boss
	if is_instance_valid(boss):
		var cur_hp := int(boss.get("hp"))
		var max_hp_val := int(boss.get("max_hp"))
		if is_instance_valid(_hud):
			_hud.set_boss_bar(true, boss_name, cur_hp, max_hp_val)
			_hud.show_banner("⚠ " + boss_name + " 现身！", Color("#ff7a7a"))
		if is_instance_valid(_fx_root):
			PixelVfx.play_sunder_slam(_fx_root, textures, _boss_spawn_pos, Color("#ff7a7a"), 1.35)
			ParticleManager.play_crit_burst(_boss_spawn_pos)
	_trigger_shake(0.28, 3.6)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	_update_animated_props()

	if _combo_timer > 0.0:
		_combo_timer = maxf(_combo_timer - delta, 0.0)
		if _combo_timer <= 0.0:
			_combo_count = 0

	if _shake_timer > 0.0:
		_shake_timer = maxf(_shake_timer - delta, 0.0)
		_apply_camera_shake()
		if _shake_timer <= 0.0:
			_shake_strength = 0.0
			_shake_dir = Vector2.ZERO
	elif is_instance_valid(hero):
		_shake_strength = 0.0
		_shake_dir = Vector2.ZERO
		var cam := _find_hero_camera()
		if cam != null:
			var base_off := _get_hero_cam_base_offset()
			cam.offset = cam.offset.lerp(base_off, minf(delta * 18.0, 1.0))

	if not is_playing:
		_day_time = fmod(_day_time + delta * 0.5, DAY_CYCLE_SECONDS)
		_apply_cycle_lighting(false)
		if is_instance_valid(_interact_prompt):
			_interact_prompt.visible = false
		if is_instance_valid(_aim_reticle):
			_aim_reticle.visible = false
		_update_menu_pan(delta)
		return

	if is_paused or _is_modal_open():
		if is_instance_valid(_aim_reticle):
			_aim_reticle.visible = false
		return

	_day_time = fmod(_day_time + delta, DAY_CYCLE_SECONDS)
	_apply_cycle_lighting(true)
	_update_night_spawns(delta)

	if _parry_window_timer > 0.0:
		_parry_window_timer = maxf(_parry_window_timer - delta, 0.0)
	if _thorns_cd > 0.0:
		_thorns_cd = maxf(_thorns_cd - delta, 0.0)

	_prune_enemies()
	_update_projectiles(delta)
	_update_pickups(delta)
	_update_loot_drops(delta)
	_check_enemy_contact()
	_check_chests()
	_check_campfires(delta)
	_check_hazards()
	_check_boss_trigger()
	_check_portal()
	_update_interact_prompt()
	_update_aim_reticle()

	_hud_sync_timer += delta
	if _hud_sync_timer >= 0.08:
		_hud_sync_timer = 0.0
		_sync_hud()


func _update_night_spawns(delta: float) -> void:
	for i in range(_extra_night_mobs.size() - 1, -1, -1):
		if not is_instance_valid(_extra_night_mobs[i]):
			_extra_night_mobs.remove_at(i)
	if not is_night_mode or not is_instance_valid(hero):
		return
	if _extra_night_mobs.size() >= MAX_EXTRA_NIGHT_MOBS:
		return
	_night_spawn_timer -= delta
	if _night_spawn_timer > 0.0:
		return
	_night_spawn_timer = NIGHT_SPAWN_INTERVAL
	var side := 1.0 if randf() < 0.5 else -1.0
	var spawn_x := clampf(hero.global_position.x + side * randf_range(420.0, 560.0), 120.0, maxf(_boss_arena_x - 120.0, 200.0))
	var spawn_y := clampf(hero.global_position.y - randf_range(70.0, 140.0), 160.0, 340.0)
	var mob_type := "night_wisp" if randf() < 0.65 else "bat"
	var mob := _spawn_enemy(mob_type, Vector2(spawn_x, spawn_y), false)
	if is_instance_valid(mob):
		_extra_night_mobs.append(mob)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.echo:
		return

	if is_instance_valid(_overlays) and _overlays.is_relic_draft_open():
		if ke.keycode == KEY_1 and _draft_choices.size() >= 1:
			select_relic_and_advance(str(_draft_choices[0].get("id", "")))
		elif ke.keycode == KEY_2 and _draft_choices.size() >= 2:
			select_relic_and_advance(str(_draft_choices[1].get("id", "")))
		elif ke.keycode == KEY_3 and _draft_choices.size() >= 3:
			select_relic_and_advance(str(_draft_choices[2].get("id", "")))
		return

	if ke.keycode == KEY_ESCAPE:
		if is_instance_valid(_overlays) and _overlays.has_method("is_forge_shop_open") and bool(_overlays.call("is_forge_shop_open")):
			_on_close_forge()
			return
		if is_instance_valid(_overlays) and _overlays.is_controls_open():
			_on_close_controls()
			return
		if is_instance_valid(_overlays) and _overlays.is_relic_bag_open():
			_on_close_relics()
			return
		if is_playing:
			_on_toggle_pause()
		return

	if ke.keycode == KEY_N:
		if is_instance_valid(_overlays) and (_overlays.is_controls_open() or _overlays.is_relic_draft_open()):
			return
		advance_time_phase()
		return

	if ke.keycode == KEY_TAB and is_playing and not is_paused:
		_on_toggle_relics()
		return

	if ke.keycode == KEY_F and is_playing and not is_paused and not _is_modal_open():
		_try_contextual_interact()
		return

	if ke.keycode == KEY_H and is_playing and not is_paused and is_instance_valid(hero):
		var old_slot := int(hero.get_hud_state().get("selected_slot", 0))
		hero.select_hotbar_slot(3)
		hero.trigger_primary_attack(hero.global_position)
		hero.select_hotbar_slot(old_slot)


func _try_contextual_interact() -> bool:
	if not is_instance_valid(hero):
		return false
	var hpos := hero.global_position

	for i in range(_loot_drops.size() - 1, -1, -1):
		var drop: Dictionary = _loot_drops[i]
		var node_var: Variant = drop.get("node")
		if is_instance_valid(node_var) and hpos.distance_to((node_var as Node2D).global_position) <= LOOT_INTERACT_DIST:
			_pickup_loot_drop(i)
			return true

	if _forge_pos.x > -500.0 and hpos.distance_to(_forge_pos) <= FORGE_INTERACT_DIST:
		_open_forge_shop()
		return true

	if _night_altar_pos.x > -500.0 and hpos.distance_to(_night_altar_pos) <= ALTAR_INTERACT_DIST:
		if is_night_mode and not _night_boss_spawned and not _night_boss_defeated:
			summon_night_boss()
			return true
		elif not is_night_mode and is_instance_valid(_hud):
			_hud.show_banner("暗夜祭坛只在黑夜苏醒（按 N 快进）", Color("#c86bff"))
			return true

	for chest: Dictionary in _chests:
		if bool(chest.get("opened", false)):
			continue
		var cpos: Vector2 = chest.get("pos", Vector2.ZERO)
		if hpos.distance_to(cpos) <= CHEST_INTERACT_DIST:
			_open_chest(chest)
			return true

	if portal_unlocked and hpos.distance_to(portal_pos) <= 135.0:
		_open_relic_draft_or_victory()
		return true
	return false


func _update_menu_pan(delta: float) -> void:
	if not is_instance_valid(_menu_camera):
		return
	_menu_scroll_x += _menu_scroll_dir * 42.0 * delta
	var min_x := 426.0
	var max_x := maxf(_stage_width - 480.0, min_x + 120.0)
	if _menu_scroll_x >= max_x:
		_menu_scroll_x = max_x
		_menu_scroll_dir = -1.0
	elif _menu_scroll_x <= min_x:
		_menu_scroll_x = min_x
		_menu_scroll_dir = 1.0
	_menu_camera.position = Vector2(_menu_scroll_x, 300.0)


func _update_animated_props() -> void:
	for i in range(_animated_props.size() - 1, -1, -1):
		var entry: Dictionary = _animated_props[i]
		var sp_var: Variant = entry.get("sprite")
		if not is_instance_valid(sp_var):
			_animated_props.remove_at(i)
			continue
		var sprite := sp_var as Sprite2D
		var frames := maxi(int(entry.get("hframes", 1)), 1)
		var fps := maxf(float(entry.get("fps", 5.0)), 1.0)
		var phase := float(entry.get("phase", 0.0))
		sprite.frame = int(floor((_anim_time + phase) * fps)) % frames


func _update_projectiles(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	for i in range(_projectiles.size() - 1, -1, -1):
		var proj := _projectiles[i]
		if not is_instance_valid(proj):
			_projectiles.remove_at(i)
			continue

		var age := float(proj.get_meta("age", 0.0)) + delta
		var lifetime := float(proj.get_meta("lifetime", 2.0))
		if age >= lifetime:
			proj.queue_free()
			_projectiles.remove_at(i)
			continue
		proj.set_meta("age", age)

		var vel: Vector2 = proj.get_meta("vel", Vector2.ZERO)
		var gravity := float(proj.get_meta("gravity", 0.0))
		vel.y += gravity * delta
		proj.set_meta("vel", vel)

		var old_pos := proj.global_position
		var new_pos := old_pos + vel * delta
		if bool(proj.get_meta("rotate_to_vel", true)) and vel.length_squared() > 1.0:
			proj.rotation = vel.angle()
		proj.global_position = new_pos

		if _projectile_hits_solid_wall(space, old_pos, new_pos):
			var spec_wall: Dictionary = proj.get_meta("spec", {})
			var wall_splash := float(spec_wall.get("splash_radius", 0.0))
			if wall_splash > 0.0:
				_trigger_splash_damage(new_pos, wall_splash, int(round(float(proj.get_meta("damage", 16)) * 0.7)), null)
			if is_instance_valid(_fx_root):
				PixelVfx.play_hit_spark(_fx_root, textures, new_pos, Color("#ffe787"), 0.75)
			proj.queue_free()
			_projectiles.remove_at(i)
			continue

		var from_player := bool(proj.get_meta("from_player", true))
		var proj_radius := float(proj.get_meta("radius", 10.0))
		var damage := int(proj.get_meta("damage", 14))
		var knockback := float(proj.get_meta("knockback", 120.0))

		if from_player:
			var spec: Dictionary = proj.get_meta("spec", {})
			var slow_dur := float(spec.get("slow_duration", 0.0))
			var splash_r := float(spec.get("splash_radius", 0.0))
			var chain_n := int(spec.get("chain_count", 0))
			var hit_ids: Array = proj.get_meta("hit_ids", [])
			var pierce := int(proj.get_meta("pierce", 1))
			var removed := false
			for enemy: Node2D in enemies.duplicate():
				if not is_instance_valid(enemy):
					continue
				var eid := enemy.get_instance_id()
				if hit_ids.has(eid):
					continue
				var e_radius := _get_enemy_hit_radius(enemy)
				if new_pos.distance_to(enemy.global_position) <= proj_radius + e_radius:
					var kb_vec := vel.normalized() * knockback if vel.length_squared() > 0.1 else Vector2(knockback, -60.0)
					_damage_enemy(enemy, damage, kb_vec, new_pos, false)
					if slow_dur > 0.0 and is_instance_valid(enemy) and enemy.has_method("apply_slow"):
						enemy.call("apply_slow", slow_dur)
					if splash_r > 0.0:
						_trigger_splash_damage(new_pos, splash_r, int(round(float(damage) * 0.65)), enemy)
					if chain_n > 0:
						_trigger_chain_lightning(enemy, chain_n, int(round(float(damage) * 0.78)))
					hit_ids.append(eid)
					pierce -= 1
					if pierce <= 0:
						proj.queue_free()
						_projectiles.remove_at(i)
						removed = true
						break
			if not removed:
				proj.set_meta("pierce", pierce)
				proj.set_meta("hit_ids", hit_ids)
		else:
			if not is_instance_valid(hero):
				continue
			var dist_hero := new_pos.distance_to(hero.global_position)
			if _parry_window_timer > 0.0 and dist_hero <= _parry_radius + proj_radius and not bool(proj.get_meta("reflected", false)):
				var reflect_mult := _get_parry_reflect_mult()
				proj.set_meta("reflected", true)
				proj.set_meta("from_player", true)
				proj.set_meta("vel", -vel * 1.9)
				proj.set_meta("damage", maxi(int(round(float(damage) * reflect_mult)), 26))
				proj.set_meta("age", 0.0)
				proj.collision_layer = ProjectileFx.LAYER_PLAYER_PROJ
				proj.collision_mask = ProjectileFx.LAYER_WALL | ProjectileFx.LAYER_ENEMY
				var sp_var: Variant = proj.get_meta("sprite")
				if sp_var is Sprite2D:
					(sp_var as Sprite2D).modulate = Color("#a8f7ff")
				var p_heal := _get_parry_heal()
				if p_heal > 0:
					hero.heal(p_heal)
				if is_instance_valid(_fx_root):
					ParticleManager.play_shield_parry(new_pos)
					PixelVfx.play_hit_spark(_fx_root, textures, new_pos, Color("#2ce8f5"), 1.15)
					ProjectileFx.spawn_floating_text(_fx_root, new_pos + Vector2(0.0, -18.0), "完美弹反! +1魔力", Color("#a8f7ff"), true)
				hero.set("mana", mini(int(hero.get("mana")) + 1, int(hero.get("max_mana"))))
				_trigger_shake(0.09, 2.0, vel)
				continue

			if dist_hero <= proj_radius + HERO_HIT_RADIUS:
				var knock_dir := vel.normalized() if vel.length_squared() > 0.1 else Vector2.LEFT
				var damaged := bool(hero.take_damage(damage, knock_dir))
				if damaged:
					_trigger_shake(0.12, 2.4, knock_dir)
					if is_instance_valid(_fx_root):
						ParticleManager.play_hurt_effect(hero.global_position)
						ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -24.0), "-%d" % damage, Color("#ff7a7a"), false)
				proj.queue_free()
				_projectiles.remove_at(i)


func _trigger_splash_damage(center: Vector2, radius_px: float, splash_dmg: int, skip_enemy: Node2D) -> void:
	if is_instance_valid(_fx_root):
		PixelVfx.play_sunder_slam(_fx_root, textures, center, Color("#ffb84d"), 0.85)
		ParticleManager.play_crit_burst(center)
	for enemy: Node2D in enemies.duplicate():
		if not is_instance_valid(enemy) or enemy == skip_enemy:
			continue
		if enemy.global_position.distance_to(center) <= radius_px + _get_enemy_hit_radius(enemy):
			var push := (enemy.global_position - center).normalized() * 140.0
			_damage_enemy(enemy, maxi(splash_dmg, 8), push, enemy.global_position, false)


func _trigger_chain_lightning(origin_enemy: Node2D, max_jumps: int, jump_dmg: int) -> void:
	if not is_instance_valid(origin_enemy) or not is_instance_valid(_fx_root):
		return
	var visited: Array[int] = [origin_enemy.get_instance_id()]
	var current_pos := origin_enemy.global_position
	for _jump in range(max_jumps):
		var best: Node2D = null
		var best_dist := 150.0
		for cand: Node2D in enemies:
			if not is_instance_valid(cand):
				continue
			if visited.has(cand.get_instance_id()):
				continue
			var d := current_pos.distance_to(cand.global_position)
			if d <= best_dist:
				best_dist = d
				best = cand
		if best == null:
			break
		visited.append(best.get_instance_id())
		_spawn_lightning_arc(current_pos, best.global_position)
		current_pos = best.global_position
		_damage_enemy(best, maxi(jump_dmg, 10), Vector2(0.0, -60.0), best.global_position, false)


func _spawn_lightning_arc(from_pos: Vector2, to_pos: Vector2) -> void:
	if not is_instance_valid(_fx_root):
		return
	var line := Line2D.new()
	line.width = 3.0
	line.default_color = Color("#ffe787")
	line.z_index = 18
	line.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mid1 := from_pos.lerp(to_pos, 0.33) + Vector2(randf_range(-14.0, 14.0), randf_range(-14.0, 14.0))
	var mid2 := from_pos.lerp(to_pos, 0.67) + Vector2(randf_range(-14.0, 14.0), randf_range(-14.0, 14.0))
	line.add_point(from_pos)
	line.add_point(mid1)
	line.add_point(mid2)
	line.add_point(to_pos)
	_fx_root.add_child(line)
	var tw := line.create_tween()
	tw.tween_property(line, "default_color", Color(0.28, 0.92, 1.0, 0.0), 0.14)
	tw.tween_callback(line.queue_free)


func _on_boss_gaze_pulse(origin: Vector2, dir: Vector2, boss_node: Node2D) -> void:
	if is_instance_valid(_fx_root):
		var pulse_pos := origin + dir.normalized() * 64.0
		PixelVfx.play_whirl_ring(_fx_root, textures, pulse_pos, Color("#3fd2ff"), 0.85)
	if not is_instance_valid(hero) or not is_instance_valid(boss_node):
		return
	var dist := hero.global_position.distance_to(boss_node.global_position)
	if dist > 290.0:
		return
	if _parry_window_timer > 0.0:
		_damage_enemy(boss_node, 35, (boss_node.global_position - hero.global_position).normalized() * 200.0, boss_node.global_position, true)
		if is_instance_valid(_fx_root):
			ParticleManager.play_shield_parry(hero.global_position)
			ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -30.0), "圣盾弹反凝视!", Color("#a8f7ff"), true)
		return
	var facing_var: Variant = hero.get("_facing")
	var hero_facing := float(facing_var) if facing_var != null else (signf(hero.velocity.x) if absf(hero.velocity.x) > 4.0 else 1.0)
	var to_boss_x := boss_node.global_position.x - hero.global_position.x
	var facing_boss := (signf(to_boss_x) == signf(hero_facing)) or absf(to_boss_x) < 16.0
	if not facing_boss:
		if is_instance_valid(_fx_root):
			ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -28.0), "背身规避石化!", Color("#a8f7ff"), false)
		return
	var push := (hero.global_position - origin).normalized()
	if push.length_squared() < 0.01:
		push = Vector2.LEFT
	var damaged := bool(hero.take_damage(16, push))
	if damaged:
		_trigger_shake(0.16, 2.8, push)
		if is_instance_valid(_fx_root):
			ParticleManager.play_hurt_effect(hero.global_position)
			ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -28.0), "石化凝视! -16", Color("#a7f070"), false)


func _projectile_hits_solid_wall(space: PhysicsDirectSpaceState2D, from_pos: Vector2, to_pos: Vector2) -> bool:
	if space == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(from_pos, to_pos, ProjectileFx.LAYER_WALL)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider_var: Variant = hit.get("collider")
	if collider_var is Node:
		var col_node := collider_var as Node
		for child: Node in col_node.get_children():
			if child is CollisionShape2D and (child as CollisionShape2D).one_way_collision:
				return false
	return true


func _check_enemy_contact() -> void:
	if not is_instance_valid(hero):
		return
	for enemy: Node2D in enemies:
		if not is_instance_valid(enemy):
			continue
		var e_radius := _get_enemy_hit_radius(enemy)
		if hero.global_position.distance_to(enemy.global_position) <= HERO_HIT_RADIUS + e_radius - 4.0:
			var dmg := 12
			if enemy.has_method("get_contact_damage"):
				dmg = int(enemy.call("get_contact_damage"))
			var push_dir := (hero.global_position - enemy.global_position).normalized()
			if push_dir.length_squared() < 0.01:
				push_dir = Vector2.LEFT
			var hurt := bool(hero.take_damage(dmg, push_dir))
			if hurt:
				_trigger_shake(0.12, 2.4, push_dir)
				if is_instance_valid(_fx_root):
					ParticleManager.play_hurt_effect(hero.global_position)
					ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -24.0), "-%d" % dmg, Color("#ff7a7a"), false)
				var thorns_dmg := _get_thorns_damage()
				if thorns_dmg > 0 and _thorns_cd <= 0.0:
					_thorns_cd = 0.45
					_damage_enemy(enemy, thorns_dmg, -push_dir * 180.0, enemy.global_position, false)
			break


func _get_thorns_damage() -> int:
	var dmg := 16 if _run_relics.has("thorns") else 0
	if is_instance_valid(hero):
		var eq_var: Variant = hero.get("equipped_gear")
		if eq_var is Dictionary:
			var armor_id := str((eq_var as Dictionary).get("armor", ""))
			var def := AdventureData.get_gear_def(armor_id)
			var stats: Dictionary = def.get("stats", {})
			dmg = maxi(dmg, int(stats.get("thorns_dmg", 0)))
	return dmg


func _get_parry_heal() -> int:
	if is_instance_valid(hero):
		var eq_var: Variant = hero.get("equipped_gear")
		if eq_var is Dictionary:
			var acc_id := str((eq_var as Dictionary).get("accessory", ""))
			var def := AdventureData.get_gear_def(acc_id)
			var stats: Dictionary = def.get("stats", {})
			return int(stats.get("parry_heal", 0))
	return 0


func _get_parry_reflect_mult() -> float:
	if is_instance_valid(hero):
		var eq_var: Variant = hero.get("equipped_gear")
		if eq_var is Dictionary:
			var acc_id := str((eq_var as Dictionary).get("accessory", ""))
			var def := AdventureData.get_gear_def(acc_id)
			var stats: Dictionary = def.get("stats", {})
			var m := float(stats.get("parry_reflect_mult", 0.0))
			if m > 0.0:
				return m
	return 2.0


func _check_chests() -> void:
	if not is_instance_valid(hero):
		return
	for chest: Dictionary in _chests:
		if bool(chest.get("opened", false)):
			continue
		var pos: Vector2 = chest.get("pos", Vector2.ZERO)
		if hero.global_position.distance_to(pos) <= CHEST_OPEN_DIST:
			_open_chest(chest)


func _open_chest(chest: Dictionary) -> void:
	chest["opened"] = true
	var pos: Vector2 = chest.get("pos", Vector2.ZERO)
	var is_sky := bool(chest.get("is_sky_chest", false))
	var node_var: Variant = chest.get("node")
	if is_instance_valid(node_var) and node_var is Sprite2D:
		var sp := node_var as Sprite2D
		var open_key := "chest_sky_open" if is_sky else "chest_open"
		var open_tex := _get_texture(open_key)
		if open_tex == null:
			open_tex = _get_texture("chest_open")
		if open_tex != null:
			sp.texture = open_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var cs := 34.0 / maxf(float(open_tex.get_height()), 1.0)
			var base_scale := Vector2(cs, cs)
			sp.scale = base_scale * Vector2(1.22, 0.78)
			var tw := create_tween()
			tw.tween_property(sp, "scale", base_scale * Vector2(0.94, 1.14), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(sp, "scale", base_scale, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_run_score += 90 if is_sky else 50
	var coin_count := randi_range(5, 8) if is_sky else randi_range(4, 6)
	for _i in range(coin_count):
		_spawn_pickup("coin", pos + Vector2(0.0, -10.0), randi_range(4, 7))

	var guaranteed := str(chest.get("guaranteed_gear", ""))
	if guaranteed != "":
		spawn_loot_drop(guaranteed, pos + Vector2(0.0, -12.0))
	elif is_sky:
		var stage: Dictionary = AdventureData.STAGES[clampi(stage_index, 0, AdventureData.STAGES.size() - 1)]
		var sky_drops_var: Variant = stage.get("sky_drops", [])
		if sky_drops_var is Array and not (sky_drops_var as Array).is_empty():
			var arr := sky_drops_var as Array
			var pick_id := str(arr[randi() % arr.size()])
			spawn_loot_drop(pick_id, pos + Vector2(0.0, -12.0))

	if randf() < 0.65:
		hero.add_consumable("potion", 1)
		if is_instance_valid(_fx_root):
			ProjectileFx.spawn_floating_text(_fx_root, pos + Vector2(0.0, -34.0), "+1 生命药水", Color("#a7f070"), false)
	else:
		hero.add_consumable("ward", 1)
		if is_instance_valid(_fx_root):
			ProjectileFx.spawn_floating_text(_fx_root, pos + Vector2(0.0, -34.0), "+1 护佑圣印", Color("#a8f7ff"), false)
	if is_instance_valid(_fx_root):
		ParticleManager.play_collect_effect(pos + Vector2(0.0, -10.0))
	_sync_hud()


func _update_loot_drops(delta: float) -> void:
	if not is_instance_valid(hero):
		return
	var space := get_world_2d().direct_space_state
	for i in range(_loot_drops.size() - 1, -1, -1):
		var drop: Dictionary = _loot_drops[i]
		var node_var: Variant = drop.get("node")
		if not is_instance_valid(node_var):
			_loot_drops.remove_at(i)
			continue
		var holder := node_var as Node2D
		var age := float(drop.get("age", 0.0)) + delta
		drop["age"] = age

		if age >= 0.5 and hero.global_position.distance_to(holder.global_position) <= LOOT_AUTO_DIST:
			_pickup_loot_drop(i)
			continue

		if not bool(drop.get("grounded", false)):
			var vel: Vector2 = drop.get("vel", Vector2.ZERO)
			vel.y = minf(vel.y + 580.0 * delta, 360.0)
			vel.x = lerpf(vel.x, 0.0, minf(delta * 4.0, 1.0))
			var next_pos := holder.global_position + vel * delta
			if vel.y > 0.0 and space != null:
				var ray := PhysicsRayQueryParameters2D.create(holder.global_position, next_pos + Vector2(0.0, 12.0), ProjectileFx.LAYER_WALL)
				var hit := space.intersect_ray(ray)
				if not hit.is_empty():
					next_pos.y = (hit.get("position", next_pos) as Vector2).y - 12.0
					drop["grounded"] = true
					drop["base_y"] = next_pos.y
					vel = Vector2.ZERO
			holder.global_position = next_pos
			drop["vel"] = vel
		else:
			var sp_var: Variant = drop.get("sprite")
			if is_instance_valid(sp_var):
				(sp_var as Sprite2D).position.y = sin(_anim_time * 4.2 + float(i)) * 4.0


func _pickup_loot_drop(index: int) -> void:
	if index < 0 or index >= _loot_drops.size():
		return
	var drop: Dictionary = _loot_drops[index]
	var gear_id := str(drop.get("gear_id", ""))
	var gear_name := str(drop.get("name", gear_id))
	var rarity := str(drop.get("rarity", "common"))
	var r_col: Color = drop.get("rarity_color", Color("#ffe787"))
	var node_var: Variant = drop.get("node")
	var fx_pos := hero.global_position if is_instance_valid(hero) else Vector2.ZERO
	if is_instance_valid(node_var):
		fx_pos = (node_var as Node2D).global_position
		(node_var as Node2D).queue_free()
	_loot_drops.remove_at(index)

	if is_instance_valid(hero) and hero.has_method("grant_gear"):
		hero.call("grant_gear", gear_id, true)
	if is_instance_valid(_fx_root):
		ParticleManager.play_collect_effect(fx_pos)
		ProjectileFx.spawn_floating_text(_fx_root, fx_pos + Vector2(0.0, -28.0), "获得 " + gear_name, r_col, rarity == "mythic" or rarity == "epic")
	if is_instance_valid(_hud) and (rarity == "mythic" or rarity == "epic" or rarity == "rare"):
		_hud.show_banner("✨ 获得装备：" + gear_name, r_col)
	_sync_hud()


func _open_forge_shop() -> void:
	if not is_instance_valid(_overlays) or not is_instance_valid(hero):
		return
	if not _overlays.has_method("show_forge_shop"):
		return
	var coins := int(hero.get_hud_state().get("coins", 0))
	is_paused = true
	_overlays.call("show_forge_shop", coins, _build_forge_entries(), is_night_mode)


func _build_forge_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var coins := int(hero.get_hud_state().get("coins", 0)) if is_instance_valid(hero) else 0
	var owned: Array = hero.get("owned_gear") if (is_instance_valid(hero) and hero.get("owned_gear") is Array) else []
	var stage: Dictionary = AdventureData.STAGES[clampi(stage_index, 0, AdventureData.STAGES.size() - 1)]
	var stock_var: Variant = stage.get("forge_stock", [])
	if stock_var is Array:
		for g_var: Variant in stock_var:
			var gid := str(g_var)
			var def := AdventureData.get_gear_def(gid)
			if def.is_empty():
				continue
			var price := int(def.get("price", 40))
			var is_owned := owned.has(gid)
			entries.append({
				"id": gid,
				"slot": str(def.get("slot", "")),
				"name": str(def.get("name", gid)),
				"desc": str(def.get("desc", "")),
				"price": price,
				"icon": str(def.get("icon", "ic_sword")),
				"rarity": str(def.get("rarity", "rare")),
				"owned": is_owned,
				"affordable": (not is_owned) and coins >= price,
			})
	entries.append({
		"id": "potion_pack",
		"tag": "消耗补给",
		"name": "生命药水 ×2",
		"desc": "立即补给 2 瓶生命药水",
		"price": FORGE_POTION_PACK_PRICE,
		"icon": "ic_potion",
		"rarity": "common",
		"owned": false,
		"affordable": coins >= FORGE_POTION_PACK_PRICE,
	})
	entries.append({
		"id": "sundial_shift",
		"tag": "日晷道具",
		"name": "阿波罗日晷 · 昼夜逆转",
		"desc": "立刻切换当前昼夜相位",
		"price": FORGE_SUNDIAL_PRICE,
		"icon": "ic_acc_sundial",
		"rarity": "rare",
		"owned": false,
		"affordable": coins >= FORGE_SUNDIAL_PRICE,
	})
	return entries


func _on_forge_buy(entry_id: String) -> void:
	if not is_instance_valid(hero):
		return
	if entry_id == "potion_pack":
		if hero.has_method("spend_coins") and bool(hero.call("spend_coins", FORGE_POTION_PACK_PRICE)):
			hero.add_consumable("potion", 2)
			if is_instance_valid(_fx_root):
				ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -30.0), "+2 生命药水", Color("#a7f070"), false)
	elif entry_id == "sundial_shift":
		if hero.has_method("spend_coins") and bool(hero.call("spend_coins", FORGE_SUNDIAL_PRICE)):
			advance_time_phase()
	else:
		var def := AdventureData.get_gear_def(entry_id)
		if def.is_empty():
			return
		var price := int(def.get("price", 40))
		if hero.has_method("spend_coins") and bool(hero.call("spend_coins", price)):
			if hero.has_method("grant_gear"):
				hero.call("grant_gear", entry_id, true)
			if is_instance_valid(_fx_root):
				ParticleManager.play_collect_effect(hero.global_position)
				ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -30.0), "购得 " + str(def.get("name", entry_id)), AdventureData.get_rarity_color(str(def.get("rarity", "rare"))), true)
	_sync_hud()
	if is_instance_valid(_overlays) and _overlays.has_method("show_forge_shop"):
		var coins := int(hero.get_hud_state().get("coins", 0))
		_overlays.call("show_forge_shop", coins, _build_forge_entries(), is_night_mode)


func _on_close_forge() -> void:
	if is_instance_valid(_overlays):
		_overlays.hide_all()
	is_paused = false


func _on_equip_gear(gear_id: String) -> void:
	if not is_instance_valid(hero):
		return
	if hero.has_method("equip_gear"):
		hero.call("equip_gear", gear_id)
	_sync_hud()
	if is_instance_valid(_overlays) and _overlays.is_relic_bag_open():
		_refresh_equipment_modal()


func _check_campfires(delta: float) -> void:
	if not is_instance_valid(hero):
		return
	var near_fire := false
	for cf: Dictionary in _campfires:
		var pos: Vector2 = cf.get("pos", Vector2.ZERO)
		if hero.global_position.distance_to(pos) <= CAMPFIRE_HEAL_DIST:
			near_fire = true
			break
	if near_fire:
		_campfire_timer += delta
		_campfire_spark_accum += delta
		if _campfire_spark_accum >= 0.45 and is_instance_valid(_fx_root):
			_campfire_spark_accum = 0.0
			for cf: Dictionary in _campfires:
				var cpos: Vector2 = cf.get("pos", Vector2.ZERO)
				if hero.global_position.distance_to(cpos) <= CAMPFIRE_HEAL_DIST:
					ParticleManager.play_collect_effect(cpos + Vector2(randf_range(-10.0, 10.0), -18.0))
					break
		if _campfire_timer >= CAMPFIRE_HEAL_INTERVAL:
			_campfire_timer = 0.0
			var h_state: Dictionary = hero.get_hud_state()
			if int(h_state.get("hp", 0)) < int(h_state.get("max_hp", 100)):
				hero.heal(2)
	else:
		_campfire_timer = 0.0
		_campfire_spark_accum = 0.0


func _check_hazards() -> void:
	if not is_instance_valid(hero) or _hazards.is_empty():
		return
	var hero_rect := Rect2(hero.global_position - Vector2(10.0, 14.0), Vector2(20.0, 32.0))
	var stage: Dictionary = AdventureData.STAGES[stage_index]
	var haz_type := str(stage.get("hazard", "spikes"))
	var dmg := 18 if haz_type == "lava" else 12
	for rect: Rect2 in _hazards:
		if hero_rect.intersects(rect):
			var damaged := bool(hero.take_damage(dmg, Vector2(0.0, -1.0)))
			if damaged:
				hero.velocity.y = -320.0
				_trigger_shake(0.12, 2.4, Vector2(0.0, -1.0))
				if is_instance_valid(_fx_root):
					ParticleManager.play_hurt_effect(hero.global_position)
					ProjectileFx.spawn_floating_text(_fx_root, hero.global_position + Vector2(0.0, -24.0), "-%d" % dmg, Color("#ff7a7a"), false)
			break


func _check_boss_trigger() -> void:
	if _boss_spawned or _boss_defeated or not is_instance_valid(hero):
		return
	if hero.global_position.x >= _boss_arena_x - BOSS_TRIGGER_MARGIN:
		_spawn_stage_boss()


func _check_portal() -> void:
	if not portal_unlocked or not is_instance_valid(hero):
		return
	if is_instance_valid(_overlays) and _overlays.is_relic_draft_open():
		return
	var p_dist := hero.global_position.distance_to(portal_pos)
	if p_dist <= PORTAL_ENTER_DIST:
		_open_relic_draft_or_victory()


func _open_relic_draft_or_victory() -> void:
	if stage_index + 1 >= AdventureData.STAGES.size():
		_show_result_screen(true)
		return

	var pool: Array[Dictionary] = []
	for entry: Dictionary in AdventureData.RELICS:
		if not _run_relics.has(str(entry.get("id", ""))):
			pool.append(entry)
	pool.shuffle()
	_draft_choices.clear()
	var pick_count := mini(3, pool.size())
	for i in range(pick_count):
		_draft_choices.append(pool[i])

	if _draft_choices.is_empty():
		select_relic_and_advance("")
		return

	is_paused = true
	if is_instance_valid(_overlays):
		_overlays.show_relic_draft(_current_stage_name(), _draft_choices)


func _show_result_screen(is_victory: bool) -> void:
	is_playing = false
	is_paused = false
	get_tree().paused = false
	if is_instance_valid(_hud):
		_hud.set_boss_bar(false)
	if is_instance_valid(_overlays):
		_overlays.hide_all()
		_overlays.show_result(is_victory, stage_index + 1, _run_coins, _run_kills, _run_score)


func _spawn_pickup(kind: String, pos: Vector2, value: int) -> void:
	if not is_instance_valid(_world_root):
		return
	var tex_key := "t_coin" if kind == "coin" else "t_heart_full"
	var sp := Sprite2D.new()
	var tex := _get_texture(tex_key)
	if tex != null:
		sp.texture = tex
		var s := 18.0 / maxf(float(tex.get_width()), 1.0)
		sp.scale = Vector2(s, s)
	else:
		sp.scale = Vector2(1.4, 1.4)
	sp.centered = true
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.z_index = 9
	_world_root.add_child(sp)
	_pickups.append({
		"node": sp,
		"kind": kind,
		"value": value,
		"vel": Vector2(randf_range(-105.0, 105.0), randf_range(-210.0, -120.0)),
		"age": 0.0,
	})


func _update_pickups(delta: float) -> void:
	if not is_instance_valid(hero):
		return
	var space := get_world_2d().direct_space_state
	for i in range(_pickups.size() - 1, -1, -1):
		var item: Dictionary = _pickups[i]
		var sp_var: Variant = item.get("node")
		if not is_instance_valid(sp_var):
			_pickups.remove_at(i)
			continue
		var sp := sp_var as Sprite2D
		var age := float(item.get("age", 0.0)) + delta
		item["age"] = age
		if age >= 18.0:
			sp.queue_free()
			_pickups.remove_at(i)
			continue

		var vel: Vector2 = item.get("vel", Vector2.ZERO)
		var to_hero := hero.global_position - sp.global_position
		var dist := to_hero.length()
		if dist <= PICKUP_COLLECT_DIST and age > 0.16:
			var kind := str(item.get("kind", "coin"))
			var val := int(item.get("value", 1))
			if kind == "coin":
				_run_coins += val
				_run_score += val * 4
				hero.add_coins(val)
			else:
				hero.heal(val)
			if is_instance_valid(_fx_root):
				ParticleManager.play_collect_effect(sp.global_position)
			sp.queue_free()
			_pickups.remove_at(i)
			continue

		if dist <= PICKUP_MAGNET_DIST and age > 0.22:
			vel = to_hero.normalized() * 340.0
		else:
			vel.y = minf(vel.y + 580.0 * delta, 360.0)
			vel.x = lerpf(vel.x, 0.0, minf(delta * 4.0, 1.0))

		var next_pos := sp.global_position + vel * delta
		if vel.y > 0.0 and space != null:
			var ray := PhysicsRayQueryParameters2D.create(sp.global_position, next_pos + Vector2(0.0, 6.0), ProjectileFx.LAYER_WALL)
			var hit := space.intersect_ray(ray)
			if not hit.is_empty():
				next_pos.y = (hit.get("position", next_pos) as Vector2).y - 6.0
				vel.y = -vel.y * 0.25 if absf(vel.y) > 90.0 else 0.0
		sp.global_position = next_pos
		item["vel"] = vel


func _damage_enemy(enemy: Node2D, amount: int, knockback_vec: Vector2, hit_pos: Vector2, is_heavy: bool) -> void:
	if not is_instance_valid(enemy):
		return
	var dealt := false
	if enemy.has_method("take_damage"):
		dealt = bool(enemy.call("take_damage", amount, knockback_vec))
	if not dealt:
		return
	_combo_count += 1
	_combo_timer = 2.8
	if is_instance_valid(_fx_root):
		PixelVfx.play_hit_spark(_fx_root, textures, hit_pos, Color("#fff6c9") if is_heavy else Color.WHITE, 1.15 if is_heavy else 0.9)
		ParticleManager.play_slash_sparks(hit_pos, Vector2i(signi(int(knockback_vec.x)) if absf(knockback_vec.x) > 1.0 else 1, 0), Color("#ffe787"))
		ProjectileFx.spawn_floating_text(_fx_root, hit_pos + Vector2(0.0, -18.0), str(amount), Color("#ffe787") if is_heavy else Color("#fff6c9"), is_heavy)
	if is_heavy:
		_trigger_shake(0.08, 1.6, knockback_vec)


func _get_enemy_hit_radius(enemy: Node2D) -> float:
	if not is_instance_valid(enemy):
		return 18.0
	var is_boss_val := bool(enemy.get("is_boss"))
	return 36.0 if is_boss_val else 20.0


func _prune_enemies() -> void:
	for i in range(enemies.size() - 1, -1, -1):
		if not is_instance_valid(enemies[i]):
			enemies.remove_at(i)


func _on_hero_attack_melee(
	origin: Vector2,
	dir: Vector2,
	range_px: float,
	arc_deg: float,
	damage: int,
	knockback: float,
	is_whirl: bool
) -> void:
	if not is_instance_valid(_fx_root):
		return
	var norm_dir := dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var hits := 0
	for enemy: Node2D in enemies.duplicate():
		if not is_instance_valid(enemy):
			continue
		var to_e := enemy.global_position - origin
		var dist := to_e.length()
		var e_radius := _get_enemy_hit_radius(enemy)
		if dist > range_px + e_radius:
			continue
		if not is_whirl and dist > 10.0:
			var ang := absf(rad_to_deg(norm_dir.angle_to(to_e.normalized())))
			if ang > arc_deg * 0.58:
				continue
		var push := to_e.normalized() * knockback if dist > 1.0 else norm_dir * knockback
		push.y = minf(push.y, -70.0)
		_damage_enemy(enemy, damage, push, enemy.global_position, is_whirl or damage >= 36)
		hits += 1
	if hits > 0 and is_whirl:
		_trigger_shake(0.08, 1.6)


func _on_hero_fire_projectile(spec: Dictionary) -> void:
	if not is_instance_valid(_fx_root):
		return
	var proj := ProjectileFx.spawn_projectile(_fx_root, textures, spec)
	if proj != null:
		_projectiles.append(proj)


func _on_hero_parry_triggered(pos: Vector2, radius_px: float) -> void:
	var extra_win := 0.0
	if is_instance_valid(hero):
		var eq_var: Variant = hero.get("equipped_gear")
		if eq_var is Dictionary:
			var acc_id := str((eq_var as Dictionary).get("accessory", ""))
			var def := AdventureData.get_gear_def(acc_id)
			var stats: Dictionary = def.get("stats", {})
			extra_win = float(stats.get("parry_bonus", 0.0))
	_parry_window_timer = PARRY_WINDOW_DURATION + extra_win
	_parry_radius = maxf(radius_px, 48.0)
	if is_instance_valid(_fx_root):
		ParticleManager.play_shield_parry(pos)


func _on_hero_heal_fx(pos: Vector2, amount: int) -> void:
	if is_instance_valid(_fx_root):
		ParticleManager.play_collect_effect(pos)
		ProjectileFx.spawn_floating_text(_fx_root, pos + Vector2(0.0, -24.0), "+%d" % amount, Color("#a7f070"), false)


func _on_hero_hud_changed(_state: Dictionary) -> void:
	_sync_hud()


func _on_hero_died() -> void:
	if is_instance_valid(_fx_root) and is_instance_valid(hero):
		ParticleManager.play_enemy_die_effect(hero.global_position)
	_show_result_screen(false)


func _on_enemy_died(enemy: Node2D, reward_coins: int, is_boss_flag: bool, pos: Vector2) -> void:
	enemies.erase(enemy)
	_extra_night_mobs.erase(enemy)
	var is_hidden := is_instance_valid(enemy) and (enemy == _night_boss_actor or bool(enemy.get("is_hidden_boss")))
	_run_kills += 1
	var final_coins := reward_coins
	var score_gain := 320 if is_hidden else (200 if is_boss_flag else 40)
	if is_night_mode:
		final_coins = maxi(int(round(float(reward_coins) * 1.25)), reward_coins + 1)
		score_gain = int(round(float(score_gain) * 1.25))
	_run_score += score_gain

	if is_instance_valid(_fx_root):
		ParticleManager.play_enemy_die_effect(pos)
		if is_boss_flag or is_hidden:
			ParticleManager.play_crit_burst(pos)
			PixelVfx.play_sunder_slam(_fx_root, textures, pos, Color("#f4b41b"), 1.5)

	var drop_count := 8 if (is_boss_flag or is_hidden) else clampi(maxi(final_coins / 4, 1), 1, 3)
	var per_coin := maxi(int(round(float(final_coins) / float(maxi(drop_count, 1)))), 1)
	for _i in range(drop_count):
		_spawn_pickup("coin", pos + Vector2(0.0, -8.0), per_coin)
	if not is_boss_flag and not is_hidden and randf() < 0.18:
		_spawn_pickup("heart", pos + Vector2(0.0, -8.0), 18)

	if _run_relics.has("vamp_blade") and is_instance_valid(hero):
		hero.heal(8)

	if is_hidden:
		_night_boss_defeated = true
		_night_boss_actor = null
		if is_instance_valid(_night_altar_node) and _night_altar_node.hframes >= 2:
			_night_altar_node.frame = 0
		if is_instance_valid(_night_altar_light):
			_night_altar_light.energy = 0.0
		if is_instance_valid(_hud):
			if not is_instance_valid(boss_actor):
				_hud.set_boss_bar(false)
			_hud.show_banner("暗夜复仇之翼 已坠落！", Color("#ff9442"))
		spawn_loot_drop("wings_erinys", pos)
		return

	if is_boss_flag:
		_on_boss_defeated()


func _on_boss_hp_changed(boss_name: String, hp_val: int, max_hp_val: int) -> void:
	if is_instance_valid(_hud):
		_hud.set_boss_bar(hp_val > 0, boss_name, hp_val, max_hp_val)


func _on_enemy_fire_projectile(spec: Dictionary) -> void:
	if not is_instance_valid(_fx_root):
		return
	var proj := ProjectileFx.spawn_projectile(_fx_root, textures, spec)
	if proj != null:
		_projectiles.append(proj)


func _sync_hud() -> void:
	if not is_instance_valid(_hud) or not is_instance_valid(hero):
		return
	var state: Dictionary = hero.get_hud_state()
	state["combo"] = _combo_count
	state["is_night_mode"] = is_night_mode
	state["clock_text"] = get_clock_text()
	state["day_phase"] = get_day_phase()
	var progress := clampf(hero.global_position.x / maxf(_boss_arena_x, 1.0), 0.0, 1.0)
	_hud.update_hud(state, _current_stage_name(), progress)


func _current_stage_name() -> String:
	var idx := clampi(stage_index, 0, AdventureData.STAGES.size() - 1)
	return str(AdventureData.STAGES[idx].get("name", "第 %d 关" % (idx + 1)))


func _get_hero_cam_base_offset() -> Vector2:
	if is_instance_valid(hero) and hero.has_method("get_camera_base_offset"):
		return hero.call("get_camera_base_offset") as Vector2
	return Vector2.ZERO


func _trigger_shake(duration: float, strength: float, dir: Vector2 = Vector2.ZERO) -> void:
	var capped := minf(strength, 3.8)
	var dur := maxf(duration, 0.04)
	if _shake_timer <= 0.0 or capped >= _shake_strength * 0.8:
		_shake_timer = dur
		_shake_duration = dur
		_shake_strength = capped
		_shake_dir = dir.normalized() if dir.length_squared() > 0.001 else Vector2.ZERO


func _apply_camera_shake() -> void:
	var cam := _find_hero_camera()
	if cam == null:
		return
	var base_off := _get_hero_cam_base_offset()
	var t := clampf(_shake_timer / maxf(_shake_duration, 0.01), 0.0, 1.0)
	var mag := _shake_strength * t * t
	var wave := Vector2(sin(_anim_time * 48.0), cos(_anim_time * 42.0)) * (mag * 0.45)
	cam.offset = base_off + _shake_dir * (mag * 0.65) + wave


func _build_interact_prompt() -> void:
	_interact_layer = CanvasLayer.new()
	_interact_layer.name = "InteractPromptLayer"
	_interact_layer.layer = 5
	add_child(_interact_layer)

	_interact_prompt = Control.new()
	_interact_prompt.name = "InteractPrompt"
	_interact_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_prompt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_interact_prompt.visible = false
	_interact_layer.add_child(_interact_prompt)

	_interact_bg = ColorRect.new()
	_interact_bg.position = Vector2(-50.0, -11.0)
	_interact_bg.size = Vector2(100.0, 22.0)
	_interact_bg.color = Color("#0d0b16")
	_interact_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_prompt.add_child(_interact_bg)

	_interact_inner = ColorRect.new()
	_interact_inner.position = Vector2(2.0, 2.0)
	_interact_inner.size = Vector2(96.0, 18.0)
	_interact_inner.color = Color(0.17, 0.27, 0.52, 0.94)
	_interact_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_bg.add_child(_interact_inner)

	_interact_rim = ColorRect.new()
	_interact_rim.position = Vector2(0.0, 0.0)
	_interact_rim.size = Vector2(96.0, 2.0)
	_interact_rim.color = Color("#7ca5f5")
	_interact_rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_inner.add_child(_interact_rim)

	_interact_label = Label.new()
	_interact_label.position = Vector2(-48.0, -9.0)
	_interact_label.size = Vector2(96.0, 18.0)
	_interact_label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interact_label.add_theme_font_size_override("font_size", 11)
	_interact_label.add_theme_color_override("font_color", Color("#ffe787"))
	_interact_label.add_theme_color_override("font_outline_color", Color("#0d0b16"))
	_interact_label.add_theme_constant_override("outline_size", 2)
	_interact_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_prompt.add_child(_interact_label)


func _update_interact_prompt() -> void:
	if not is_instance_valid(_interact_prompt) or not is_instance_valid(hero):
		return
	var prompt_text := ""
	var prompt_pos := Vector2.ZERO
	var prompt_color := Color("#ffe787")
	var pill_w := 100.0
	var best_dist := 99999.0

	for drop: Dictionary in _loot_drops:
		var node_var: Variant = drop.get("node")
		if not is_instance_valid(node_var):
			continue
		var dpos := (node_var as Node2D).global_position
		var d := hero.global_position.distance_to(dpos)
		if d <= LOOT_INTERACT_DIST and d < best_dist:
			best_dist = d
			prompt_text = "[F] 拾取 " + str(drop.get("name", "装备"))
			prompt_pos = dpos + Vector2(0.0, -34.0)
			prompt_color = drop.get("rarity_color", Color("#ffe787"))
			pill_w = maxf(120.0, float(prompt_text.length()) * 11.5 + 16.0)

	if _forge_pos.x > -500.0:
		var fd := hero.global_position.distance_to(_forge_pos)
		if fd <= FORGE_INTERACT_DIST + 20.0 and fd < best_dist:
			best_dist = fd
			prompt_text = "[F] 赫菲斯托斯锻造炉"
			prompt_pos = _forge_pos + Vector2(0.0, -56.0)
			prompt_color = Color("#ff9442")
			pill_w = 148.0

	if _night_altar_pos.x > -500.0:
		var ad := hero.global_position.distance_to(_night_altar_pos)
		if ad <= ALTAR_INTERACT_DIST + 24.0 and ad < best_dist:
			best_dist = ad
			if _night_boss_defeated:
				prompt_text = "暗夜祭坛 · 已平息"
				prompt_color = Color("#b8b5d1")
				pill_w = 132.0
			elif _night_boss_spawned:
				prompt_text = "暗夜复仇女神 降临中"
				prompt_color = Color("#ff7a7a")
				pill_w = 148.0
			elif is_night_mode:
				prompt_text = "[F] 召唤厄里倪厄斯"
				prompt_color = Color("#c86bff")
				pill_w = 138.0
			else:
				prompt_text = "暗夜祭坛 · 仅夜晚可启"
				prompt_color = Color("#b8b5d1")
				pill_w = 148.0
			prompt_pos = _night_altar_pos + Vector2(0.0, -64.0)

	for chest: Dictionary in _chests:
		if bool(chest.get("opened", false)):
			continue
		var cpos: Vector2 = chest.get("pos", Vector2.ZERO)
		var d := hero.global_position.distance_to(cpos)
		if d <= 110.0 and d < best_dist:
			best_dist = d
			var is_sky := bool(chest.get("is_sky_chest", false))
			prompt_text = "[F] 开启天空宝箱" if is_sky else "[F] 开启宝箱"
			prompt_pos = cpos + Vector2(0.0, -54.0)
			prompt_color = Color("#ffe066") if is_sky else Color("#ffe787")
			pill_w = 122.0 if is_sky else 104.0

	for cf: Dictionary in _campfires:
		var fpos: Vector2 = cf.get("pos", Vector2.ZERO)
		var d := hero.global_position.distance_to(fpos)
		if d <= 110.0 and d < best_dist:
			best_dist = d
			var h_state: Dictionary = hero.get_hud_state()
			var full := int(h_state.get("hp", 0)) >= int(h_state.get("max_hp", 100))
			prompt_text = "营火庇护 · 生命已满" if full else "营火庇护 · 回复生命中"
			prompt_pos = fpos + Vector2(0.0, -54.0)
			prompt_color = Color("#ffb86c") if not full else Color("#a7f070")
			pill_w = 148.0

	var pd := hero.global_position.distance_to(portal_pos)
	if pd <= 135.0 and pd < best_dist:
		best_dist = pd
		prompt_text = "[F] 进入下一关传送门" if portal_unlocked else "击败首领解锁传送门"
		prompt_pos = portal_pos + Vector2(0.0, -72.0)
		prompt_color = Color("#a8f7ff") if portal_unlocked else Color("#b8b5d1")
		pill_w = 152.0

	if prompt_text != "":
		var bob_pos := prompt_pos + Vector2(0.0, sin(_anim_time * 4.5) * 3.0)
		var screen_pos := get_viewport().get_canvas_transform() * bob_pos
		var half_w := pill_w * 0.5
		_interact_bg.position = Vector2(-half_w, -11.0)
		_interact_bg.size = Vector2(pill_w, 22.0)
		_interact_inner.size = Vector2(pill_w - 4.0, 18.0)
		_interact_rim.size = Vector2(pill_w - 4.0, 2.0)
		_interact_label.position = Vector2(-half_w + 2.0, -9.0)
		_interact_label.size = Vector2(pill_w - 4.0, 18.0)
		_interact_prompt.visible = true
		_interact_prompt.position = screen_pos.round()
		_interact_label.text = prompt_text
		_interact_label.add_theme_color_override("font_color", prompt_color)
	else:
		_interact_prompt.visible = false


func _build_aim_reticle() -> void:
	_aim_reticle = Node2D.new()
	_aim_reticle.name = "AimReticle"
	_aim_reticle.z_index = 40
	_aim_reticle.visible = false
	var ticks: Array[Rect2] = [
		Rect2(-8.0, -1.0, 5.0, 2.0),
		Rect2(3.0, -1.0, 5.0, 2.0),
		Rect2(-1.0, -8.0, 2.0, 5.0),
		Rect2(-1.0, 3.0, 2.0, 5.0),
	]
	for r in ticks:
		var tick := ColorRect.new()
		tick.position = r.position
		tick.size = r.size
		tick.color = Color(1.0, 0.92, 0.52, 0.85)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_aim_reticle.add_child(tick)
	add_child(_aim_reticle)


func _update_aim_reticle() -> void:
	if not is_instance_valid(_aim_reticle):
		return
	_aim_reticle.visible = true
	_aim_reticle.global_position = get_global_mouse_position()


func _is_modal_open() -> bool:
	if not is_instance_valid(_overlays):
		return false
	var forge_open := _overlays.has_method("is_forge_shop_open") and bool(_overlays.call("is_forge_shop_open"))
	return _overlays.is_relic_draft_open() or _overlays.is_relic_bag_open() or _overlays.is_controls_open() or forge_open


func _on_hud_hotbar_clicked(slot_index: int) -> void:
	if is_instance_valid(hero) and is_playing and not is_paused:
		hero.select_hotbar_slot(slot_index)


func _on_hud_skill_clicked(skill_id: String) -> void:
	if is_instance_valid(hero) and is_playing and not is_paused:
		hero.trigger_skill(skill_id)


func _on_toggle_relics() -> void:
	if not is_instance_valid(_overlays):
		return
	if _overlays.is_relic_bag_open():
		_on_close_relics()
		return
	var forge_open := _overlays.has_method("is_forge_shop_open") and bool(_overlays.call("is_forge_shop_open"))
	if _overlays.is_relic_draft_open() or _overlays.is_controls_open() or forge_open:
		return
	is_paused = true
	_refresh_equipment_modal()


func _refresh_equipment_modal() -> void:
	if not is_instance_valid(_overlays):
		return
	var defs: Array[Dictionary] = []
	for rid: String in _run_relics:
		var d := AdventureData.get_relic_def(rid)
		if not d.is_empty():
			defs.append(d)
	if _overlays.has_method("show_equipment_and_relics") and is_instance_valid(hero):
		var eq: Dictionary = hero.get("equipped_gear") if hero.get("equipped_gear") is Dictionary else {}
		var owned_arr: Array[String] = []
		var raw_owned: Variant = hero.get("owned_gear")
		if raw_owned is Array:
			for oid: Variant in raw_owned:
				owned_arr.append(str(oid))
		_overlays.call("show_equipment_and_relics", eq, owned_arr, AdventureData.GEAR_ITEMS, defs)
	else:
		_overlays.show_relic_bag(defs)


func _on_close_relics() -> void:
	if is_instance_valid(_overlays):
		_overlays.hide_all()
	is_paused = false


func _on_toggle_pause() -> void:
	if not is_playing:
		return
	if is_paused:
		_on_resume_game()
	else:
		is_paused = true
		if is_instance_valid(_overlays):
			_overlays.show_pause()


func _on_resume_game() -> void:
	is_paused = false
	if is_instance_valid(_overlays):
		_overlays.hide_all()


func _on_show_controls() -> void:
	if is_instance_valid(_overlays):
		_overlays.show_controls()


func _on_close_controls() -> void:
	if not is_instance_valid(_overlays):
		return
	_overlays.hide_all()
	if not is_playing:
		_overlays.show_menu()
	elif is_paused:
		_overlays.show_pause()


func _on_return_home() -> void:
	_load_stage(0)
	_set_menu_mode()


func _on_quit_game() -> void:
	get_tree().quit()


func _get_texture(key: String) -> Texture2D:
	var val: Variant = textures.get(key)
	if val is Texture2D:
		return val as Texture2D
	return null
