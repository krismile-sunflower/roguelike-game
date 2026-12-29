extends SceneTree

var _failures: Array[String] = []
var _started := false


func _init() -> void:
	call_deferred("_run_all")


func _fail(msg: String) -> void:
	_failures.append(msg)
	printerr("VERIFY_ADVENTURE_FAIL: " + msg)


func _get_script_const(script_or_obj: Variant, const_name: String, default_val: Variant = null) -> Variant:
	var scr: Script = null
	if script_or_obj is Script:
		scr = script_or_obj as Script
	elif script_or_obj is Object:
		scr = (script_or_obj as Object).get_script() as Script
	if scr != null:
		var cmap: Dictionary = scr.get_script_constant_map()
		if cmap.has(const_name):
			return cmap[const_name]
	if script_or_obj is Object:
		var val: Variant = (script_or_obj as Object).get(const_name)
		if val != null:
			return val
	return default_val


func _run_all() -> void:
	if _started:
		return
	_started = true

	var main_scene := load("res://scenes/adventure_main.tscn") as PackedScene
	if main_scene == null:
		_fail("Failed to load res://scenes/adventure_main.tscn")
		_finish()
		return

	var main := main_scene.instantiate()
	if main == null:
		_fail("Failed to instantiate adventure_main.tscn")
		_finish()
		return

	root.add_child(main)
	await process_frame
	await process_frame

	_test_textures(main)
	_test_display_settings()
	await _test_start_adventure(main)
	await _test_movement(main)
	await _test_shake_decay(main)
	await _test_day_night_mode(main)
	await _test_auto_day_night_cycle(main)
	await _test_equipment_and_flight(main)
	await _test_forge_shop(main)
	await _test_greek_bosses(main)
	await _test_night_boss_erinys(main)
	await _test_combat(main)
	await _test_boss_and_advance(main)

	_finish()


func _test_display_settings() -> void:
	var mode: Variant = ProjectSettings.get_setting("display/window/stretch/mode")
	if str(mode) != "canvas_items":
		_fail("Expected display/window/stretch/mode == 'canvas_items', got '%s'" % str(mode))
	else:
		print("PASS: display/window/stretch/mode is 'canvas_items'")


func _test_textures(main: Node) -> void:
	var data_script: Variant = load("res://scripts/adventure/adventure_data.gd")
	if data_script == null:
		_fail("Failed to load res://scripts/adventure/adventure_data.gd")
		return

	var texture_paths: Variant = _get_script_const(data_script, "TEXTURE_PATHS")
	var textures: Variant = main.get("textures")
	if not (texture_paths is Dictionary):
		_fail("AdventureData.TEXTURE_PATHS is missing or not a Dictionary")
		return
	if not (textures is Dictionary):
		_fail("main.textures is missing or not a Dictionary")
		return

	var missing_keys: Array[String] = []
	var null_keys: Array[String] = []
	var bad_type_keys: Array[String] = []
	var total := 0
	for raw_key in (texture_paths as Dictionary).keys():
		total += 1
		var key := str(raw_key)
		if not (textures as Dictionary).has(key):
			missing_keys.append(key)
		else:
			var val: Variant = (textures as Dictionary)[key]
			if val == null:
				null_keys.append(key)
			elif not (val is Texture2D):
				bad_type_keys.append(key)

	if not missing_keys.is_empty():
		_fail("Missing texture keys in main.textures: " + ", ".join(missing_keys))
	if not null_keys.is_empty():
		_fail("Null texture entries in main.textures: " + ", ".join(null_keys))
	if not bad_type_keys.is_empty():
		_fail("Non-Texture2D entries in main.textures: " + ", ".join(bad_type_keys))
	if missing_keys.is_empty() and null_keys.is_empty() and bad_type_keys.is_empty():
		print("PASS: All %d AdventureData.TEXTURE_PATHS loaded as non-null Texture2D" % total)


func _test_start_adventure(main: Node) -> void:
	if not main.has_method("start_new_adventure"):
		_fail("main missing method start_new_adventure()")
		return

	main.call("start_new_adventure")
	await process_frame
	await process_frame

	var stage_root: Variant = main.get("stage_root")
	if stage_root == null:
		_fail("main.stage_root is null after start_new_adventure()")
	else:
		print("PASS: main.stage_root created")

	var hero: Variant = main.get("hero")
	if not (hero is CharacterBody2D):
		_fail("main.hero is not a CharacterBody2D (got %s)" % str(hero))
	else:
		print("PASS: main.hero is CharacterBody2D")

	var enemies: Variant = main.get("enemies")
	if not (enemies is Array) or (enemies as Array).is_empty():
		_fail("main.enemies is empty or missing after start_new_adventure()")
	else:
		print("PASS: main.enemies spawned (%d)" % (enemies as Array).size())

	var portal_pos: Variant = main.get("portal_pos")
	if not (portal_pos is Vector2) or (portal_pos as Vector2) == Vector2.ZERO:
		_fail("main.portal_pos is Vector2.ZERO or missing")
	else:
		print("PASS: main.portal_pos valid: %s" % str(portal_pos))


func _test_movement(main: Node) -> void:
	var hero_var: Variant = main.get("hero")
	if not (hero_var is CharacterBody2D):
		_fail("Skipping movement test: hero missing")
		return
	var hero := hero_var as CharacterBody2D

	# Let hero settle onto ground for clean jump check.
	for _i in range(12):
		await physics_frame

	hero.call("trigger_jump")
	var jump_vy: float = hero.velocity.y
	if jump_vy >= 0.0:
		_fail("trigger_jump() expected velocity.y < 0, got %f" % jump_vy)
	else:
		print("PASS: trigger_jump() set velocity.y = %.1f" % jump_vy)

	var start_x: float = hero.global_position.x
	hero.call("trigger_skill", "dash")
	var dash_vx_immediate: float = hero.velocity.x
	await physics_frame
	await physics_frame
	var dash_vx_after: float = hero.velocity.x
	var moved_x: float = absf(hero.global_position.x - start_x)

	if is_zero_approx(dash_vx_immediate) and is_zero_approx(dash_vx_after) and moved_x < 1.0:
		_fail("trigger_skill('dash') produced no horizontal velocity or displacement (vx0=%.1f, vx1=%.1f, dx=%.1f)" % [dash_vx_immediate, dash_vx_after, moved_x])
	else:
		print("PASS: dash moved hero cleanly (vx0=%.1f, vx1=%.1f, dx=%.1f)" % [dash_vx_immediate, dash_vx_after, moved_x])


func _test_shake_decay(main: Node) -> void:
	if not main.has_method("_trigger_shake"):
		_fail("main missing method _trigger_shake()")
		return
	main.call("_trigger_shake", 0.08, 3.0, Vector2.RIGHT)
	for _i in range(18):
		await physics_frame
	var strength_after: float = float(main.get("_shake_strength"))
	if not is_zero_approx(strength_after):
		_fail("Expected _shake_strength to decay to 0.0 after shake ends, got %f" % strength_after)
	else:
		print("PASS: _shake_strength reset cleanly to 0.0 after shake duration")


func _test_day_night_mode(main: Node) -> void:
	if not main.has_method("set_night_mode"):
		_fail("main missing method set_night_mode()")
		return

	main.call("set_night_mode", true, false)
	await create_timer(0.55).timeout
	await process_frame

	var night_flag: bool = bool(main.get("is_night_mode"))
	var wm_var: Variant = main.get("_world_modulate")
	if not night_flag:
		_fail("Expected main.is_night_mode == true after set_night_mode(true, false)")
	if not (wm_var is CanvasModulate):
		_fail("Expected main._world_modulate to be CanvasModulate")
	else:
		var night_col: Color = (wm_var as CanvasModulate).color
		if night_col.r >= 0.7:
			_fail("Expected _world_modulate.color.r < 0.7 in night mode, got %.3f (%s)" % [night_col.r, str(night_col)])
		else:
			print("PASS: Night mode active (is_night_mode=true, _world_modulate=%s)" % str(night_col))

	main.call("set_night_mode", false, false)
	await create_timer(0.55).timeout
	await process_frame

	var day_flag: bool = bool(main.get("is_night_mode"))
	if day_flag:
		_fail("Expected main.is_night_mode == false after set_night_mode(false, false)")
	else:
		var day_col_str := str((wm_var as CanvasModulate).color) if (wm_var is CanvasModulate) else "n/a"
		print("PASS: Day mode restored (is_night_mode=false, _world_modulate=%s)" % day_col_str)


func _test_auto_day_night_cycle(main: Node) -> void:
	var altar_var: Variant = main.get("_night_altar_node")
	if not (altar_var is Sprite2D):
		_fail("Expected main._night_altar_node to be a Sprite2D")
		return
	var altar := altar_var as Sprite2D

	# Advance _day_time past 120.0s into night.
	main.set("_day_time", 150.0)
	if main.has_method("_apply_cycle_lighting"):
		main.call("_apply_cycle_lighting", false, true)
	await process_frame

	var is_night: bool = bool(main.get("is_night_mode"))
	var wm := main.get("_world_modulate") as CanvasModulate
	if not is_night:
		_fail("Auto cycle: expected is_night_mode == true at _day_time=150.0")
	elif wm == null or wm.color.r >= 0.7:
		_fail("Auto cycle: expected _world_modulate.color.r < 0.7 at night, got %s" % str(wm.color if wm != null else Color.WHITE))
	elif altar.frame != 1:
		_fail("Auto cycle: expected night_altar_node.frame == 1 at night, got %d" % altar.frame)
	else:
		print("PASS: Auto cycle entered night (_day_time=150s, altar.frame=1, modulate=%s)" % str(wm.color))

	# Return _day_time into day.
	main.set("_day_time", 30.0)
	if main.has_method("_apply_cycle_lighting"):
		main.call("_apply_cycle_lighting", false, true)
	await process_frame

	var back_day: bool = not bool(main.get("is_night_mode"))
	if not back_day:
		_fail("Auto cycle: expected is_night_mode == false at _day_time=30.0")
	elif altar.frame != 0:
		_fail("Auto cycle: expected night_altar_node.frame == 0 at day, got %d" % altar.frame)
	else:
		print("PASS: Auto cycle returned to day (_day_time=30s, altar.frame=0)")


func _test_equipment_and_flight(main: Node) -> void:
	var hero := main.get("hero") as CharacterBody2D
	if hero == null:
		_fail("Skipping equipment/flight test: hero missing")
		return

	var granted: bool = bool(hero.call("grant_gear", "wings_icarus", true))
	var eq: Dictionary = hero.get("equipped_gear")
	if not granted or str(eq.get("flight", "")) != "wings_icarus":
		_fail("Expected wings_icarus granted and equipped in flight slot (granted=%s, flight=%s)" % [str(granted), str(eq.get("flight", ""))])
		return

	# Ensure grounded first so fuel refills cleanly.
	for _i in range(10):
		await physics_frame
	var fuel_full: float = float(hero.get("_flight_fuel"))
	if fuel_full <= 0.1:
		_fail("Expected positive _flight_fuel after equipping wings_icarus and landing, got %.3f" % fuel_full)
		return

	# Lift hero slightly airborne and trigger flight step.
	hero.global_position = hero.global_position + Vector2(0.0, -90.0)
	hero.velocity = Vector2(0.0, 50.0)
	hero.call("trigger_flight_step", 0.05)
	var fly_vy: float = hero.velocity.y
	var fuel_after: float = float(hero.get("_flight_fuel"))
	if fly_vy >= 0.0 or fuel_after >= fuel_full:
		_fail("trigger_flight_step(0.05) failed: vy=%.2f (expected <0), fuel %.3f -> %.3f" % [fly_vy, fuel_full, fuel_after])
	else:
		print("PASS: Flight gear works (wings_icarus equipped, vy=%.1f, fuel %.2f->%.2f)" % [fly_vy, fuel_full, fuel_after])

	# Let hero land and verify fuel refills.
	hero.velocity = Vector2(0.0, 420.0)
	for _i in range(30):
		await physics_frame
	var fuel_refilled: float = float(hero.get("_flight_fuel"))
	if fuel_refilled < fuel_full - 0.05:
		_fail("Expected flight fuel to refill on landing (%.2f vs full %.2f)" % [fuel_refilled, fuel_full])
	else:
		print("PASS: Flight fuel refilled cleanly on landing (%.2f)" % fuel_refilled)


func _test_forge_shop(main: Node) -> void:
	var hero := main.get("hero") as CharacterBody2D
	if hero == null:
		_fail("Skipping forge shop test: hero missing")
		return

	hero.call("add_coins", 200)
	var coins_before: int = int(hero.get("coins"))
	main.call("_on_forge_buy", "armor_bronze")
	var coins_after: int = int(hero.get("coins"))
	var owned: Array = hero.get("owned_gear")
	var eq: Dictionary = hero.get("equipped_gear")
	var has_armor: bool = owned.has("armor_bronze") or str(eq.get("armor", "")) == "armor_bronze"
	if coins_after >= coins_before or not has_armor:
		_fail("Forge buy failed: coins %d -> %d, has_armor=%s" % [coins_before, coins_after, str(has_armor)])
	else:
		print("PASS: Forge buy worked (armor_bronze purchased, coins %d -> %d)" % [coins_before, coins_after])
	if main.has_method("_on_close_forge"):
		main.call("_on_close_forge")


func _test_greek_bosses(main: Node) -> void:
	var actor_script: Script = load("res://scripts/adventure/enemy_actor.gd") as Script
	if actor_script == null:
		_fail("Failed to load enemy_actor.gd")
		return
	var textures: Dictionary = main.get("textures")
	var greek_ids := ["boss_minotaur", "boss_medusa", "boss_hydra", "boss_cerberus", "boss_hades"]
	var stage_root: Node = main.get("stage_root") as Node
	if stage_root == null:
		_fail("Skipping Greek boss test: stage_root missing")
		return

	var ok_count := 0
	for i in range(greek_ids.size()):
		var bid: String = greek_ids[i]
		var boss := actor_script.new() as Node2D
		stage_root.add_child(boss)
		boss.call("setup", bid, Vector2(2000.0 + float(i) * 40.0, 380.0), textures, true, i)
		var hp_before: int = int(boss.get("hp"))
		boss.call("take_damage", 25, Vector2.RIGHT)
		var hp_after: int = int(boss.get("hp"))
		if hp_before <= 0 or hp_after >= hp_before:
			_fail("Greek boss '%s' failed damage check (%d -> %d)" % [bid, hp_before, hp_after])
		else:
			ok_count += 1
		boss.queue_free()

	if ok_count == greek_ids.size():
		print("PASS: All 5 Greek stage bosses instantiated and took damage cleanly")


func _test_night_boss_erinys(main: Node) -> void:
	main.call("set_night_mode", true, false)
	await process_frame

	var boss_var: Variant = main.call("summon_night_boss")
	if not (boss_var is Node2D) or not is_instance_valid(boss_var):
		_fail("summon_night_boss() failed to spawn boss_erinys")
		return
	var erinys := boss_var as Node2D
	if not bool(erinys.get("is_hidden_boss")):
		_fail("Expected boss_erinys.is_hidden_boss == true")
		return

	var portal_before: bool = bool(main.get("portal_unlocked"))
	var drops_before: int = (main.get("_loot_drops") as Array).size()
	erinys.call("take_damage", 9999, Vector2.RIGHT)
	await process_frame
	await process_frame

	var portal_after: bool = bool(main.get("portal_unlocked"))
	var drops: Array = main.get("_loot_drops")
	var found_wings := false
	for raw_d in drops:
		if raw_d is Dictionary and str((raw_d as Dictionary).get("gear_id", "")) == "wings_erinys":
			found_wings = true
			break

	if not found_wings:
		_fail("Defeating boss_erinys did not spawn 'wings_erinys' loot drop (drops %d -> %d)" % [drops_before, drops.size()])
	elif portal_after != portal_before:
		_fail("Defeating hidden boss_erinys unexpectedly changed portal_unlocked (%s -> %s)" % [str(portal_before), str(portal_after)])
	else:
		print("PASS: Hidden night boss Erinys summoned, defeated, dropped wings_erinys, portal stayed locked")

	main.call("set_night_mode", false, false)
	await process_frame


func _test_combat(main: Node) -> void:
	var hero_var: Variant = main.get("hero")
	var enemies_var: Variant = main.get("enemies")
	if not (hero_var is CharacterBody2D) or not (enemies_var is Array) or (enemies_var as Array).is_empty():
		_fail("Skipping combat test: hero or enemies missing")
		return

	var hero := hero_var as CharacterBody2D
	var enemies := enemies_var as Array
	var target: Node2D = null
	for raw_e in enemies:
		if raw_e is Node2D and is_instance_valid(raw_e):
			target = raw_e as Node2D
			break

	if target == null:
		_fail("No valid enemy instance found for combat test")
		return

	# Place enemy right beside hero and make it sturdy enough to survive multiple hits.
	target.global_position = hero.global_position + Vector2(36.0, 0.0)
	if target is CharacterBody2D:
		(target as CharacterBody2D).velocity = Vector2.ZERO
	target.set("max_hp", 500)
	target.set("hp", 500)
	var hp_start: int = int(target.get("hp"))

	# Reset hero mana and cooldowns if exposed.
	var max_mana: Variant = hero.get("max_mana")
	if max_mana != null:
		hero.set("mana", maxi(10, int(max_mana)))

	var aim_pos: Vector2 = target.global_position

	# 1. Melee sword swing (slot 0).
	hero.call("select_hotbar_slot", 0)
	hero.call("trigger_primary_attack", aim_pos)
	for _i in range(4):
		await physics_frame

	if is_instance_valid(target):
		target.global_position = hero.global_position + Vector2(44.0, 0.0)
		aim_pos = target.global_position
		if max_mana != null:
			hero.set("mana", maxi(10, int(max_mana)))
		hero.call("trigger_skill", "beam")
		for _i in range(6):
			await physics_frame

	if is_instance_valid(target):
		target.global_position = hero.global_position + Vector2(32.0, 0.0)
		if max_mana != null:
			hero.set("mana", maxi(10, int(max_mana)))
		hero.call("trigger_skill", "whirl")
		for _i in range(6):
			await physics_frame

	if not is_instance_valid(target):
		print("PASS: Combat defeated test enemy outright (started at %d HP)" % hp_start)
		return

	var hp_end: int = int(target.get("hp"))
	if hp_end >= hp_start:
		_fail("Enemy took no damage after sword + beam + whirl (%d -> %d)" % [hp_start, hp_end])
	else:
		print("PASS: Enemy took damage from sword + beam + whirl (%d -> %d)" % [hp_start, hp_end])


func _test_boss_and_advance(main: Node) -> void:
	if not main.has_method("_on_boss_defeated"):
		_fail("main missing method _on_boss_defeated()")
		return
	if not main.has_method("select_relic_and_advance"):
		_fail("main missing method select_relic_and_advance()")
		return

	main.call("_on_boss_defeated")
	await process_frame

	var unlocked: bool = bool(main.get("portal_unlocked"))
	if not unlocked:
		_fail("Expected main.portal_unlocked == true after _on_boss_defeated()")
		return
	print("PASS: Portal unlocked after _on_boss_defeated()")

	main.call("select_relic_and_advance", "double_jump")
	await process_frame
	await process_frame

	var stage_idx: int = int(main.get("stage_index"))
	if stage_idx != 1:
		_fail("Expected main.stage_index == 1 after select_relic_and_advance('double_jump'), got %d" % stage_idx)
		return

	var stage_root: Variant = main.get("stage_root")
	if stage_root == null:
		_fail("main.stage_root is null after advancing to Stage 2")
		return

	print("PASS: Advanced cleanly to Stage 2 (stage_index=%d)" % stage_idx)


func _finish() -> void:
	if _failures.is_empty():
		print("VERIFY_ADVENTURE_PASS")
		quit(0)
	else:
		printerr("VERIFY_ADVENTURE_FAIL: %d failure(s) detected" % _failures.size())
		quit(1)
