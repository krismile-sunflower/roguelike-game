extends SceneTree

const REJECTION_STRINGS := [
	"Aim first",
	"No target",
	"No line",
	"No mark",
	"No landing",
	"No glyph",
]

const ALL_SKILLS := [
	"dash",
	"guard",
	"thrust",
	"whirl",
	"crescent",
	"sunder",
	"riposte",
	"rune_cleave",
	"vault",
	"backstep",
	"feint",
]

const DIAGONAL_OFFSETS: Array[Vector2i] = [
	Vector2i(-1, -1),
	Vector2i(1, -1),
	Vector2i(-1, 1),
	Vector2i(1, 1),
]

const ORTHOGONAL_OFFSETS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

var _failures: Array[String] = []
var _started := false


func _init() -> void:
	call_deferred("_run_all")


func _fail(msg: String) -> void:
	_failures.append(msg)
	printerr("VERIFY_FAIL: " + msg)


func _run_all() -> void:
	if _started:
		return
	_started = true

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	if main_scene == null:
		_fail("Failed to load res://scenes/main.tscn")
		_finish()
		return

	var main := main_scene.instantiate()
	if main == null:
		_fail("Failed to instantiate main.tscn")
		_finish()
		return

	root.add_child(main)
	await process_frame
	await process_frame

	var game_state: Node = root.get_node_or_null("GameState")
	if game_state == null:
		_fail("Autoload GameState not found on root")
		_finish()
		return

	main.call("start_new_run_with_archetype", "ember_blade")
	await process_frame

	var current_state: int = int(game_state.get("current_state"))
	var playing_state: int = int(_get_const(game_state, "Playing", 2))
	if current_state != playing_state:
		_fail("Expected GameState.current_state == GameState.Playing (%d), got %d" % [playing_state, current_state])
		_finish()
		return

	print("INFO: Run started in Playing state")

	_test_textures(main)
	_test_direction_resolution(main)
	_test_whirl_8_directions(main)
	_test_thrust_piercing(main)
	await _test_all_skills_open_floor(main)

	_finish()


func _get_const(main: Node, const_name: String, default_val: Variant = null) -> Variant:
	var scr: Script = main.get_script() as Script
	if scr != null:
		var cmap: Dictionary = scr.get_script_constant_map()
		if cmap.has(const_name):
			return cmap[const_name]
	var prop_val: Variant = main.get(const_name)
	if prop_val != null:
		return prop_val
	return default_val


func _test_textures(main: Node) -> void:
	var texture_paths: Variant = _get_const(main, "TEXTURE_PATHS")
	var textures: Variant = main.get("textures")
	if not (texture_paths is Dictionary):
		_fail("main.TEXTURE_PATHS is missing or not a Dictionary")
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
		print("PASS: All %d TEXTURE_PATHS loaded as non-null Texture2D" % total)


func _ensure_open_arena(main: Node, center: Vector2i, radius: int = 4) -> void:
	var dungeon: Array = main.get("dungeon")
	var grid_w: int = int(_get_const(main, "GRID_WIDTH", 30))
	var grid_h: int = int(_get_const(main, "GRID_HEIGHT", 18))
	var floor_tile: int = 1
	for y in range(maxi(1, center.y - radius), mini(grid_h - 1, center.y + radius + 1)):
		var row: Array = dungeon[y]
		for x in range(maxi(1, center.x - radius), mini(grid_w - 1, center.x + radius + 1)):
			row[x] = floor_tile
	# Clear dynamic hazards that could interfere with clean skill tests.
	for dict_name in ["burning_cells", "shock_cells", "miasma_cells", "snare_cells", "traps", "rune_seals"]:
		var val: Variant = main.get(dict_name)
		if val is Dictionary:
			(val as Dictionary).clear()
		elif val is Array:
			(val as Array).clear()


func _set_player_cell(main: Node, cell: Vector2i) -> void:
	main.set("player_cell", cell)
	var player_node: Variant = main.get("player_node")
	if player_node is Node2D and is_instance_valid(player_node):
		(player_node as Node2D).position = main.call("_cell_to_world", cell)


func _clear_all_enemies(main: Node) -> void:
	var enemies: Array = main.get("enemies")
	for raw_enemy in enemies:
		if raw_enemy is Dictionary:
			var node_val: Variant = (raw_enemy as Dictionary).get("node", null)
			if node_val is Node and is_instance_valid(node_val):
				(node_val as Node).queue_free()
	enemies.clear()


func _spawn_test_enemy(main: Node, cell: Vector2i, hp: int = 50) -> Dictionary:
	var dungeon: Array = main.get("dungeon")
	var row: Array = dungeon[cell.y]
	row[cell.x] = 1
	var enemy: Dictionary = main.call("_make_enemy", "slime", cell, false)
	enemy["hp"] = hp
	enemy["max_hp"] = hp
	enemy["evade_chance"] = 0.0
	enemy["armor"] = 0
	enemy["shield"] = 0
	enemy["is_elite"] = false
	var node: Node2D = main.call("_make_enemy_node", enemy)
	enemy["node"] = node
	var enemies: Array = main.get("enemies")
	enemies.append(enemy)
	return enemy


func _reset_all_cooldowns(main: Node) -> void:
	for prop in [
		"dash_cooldown",
		"whirl_cooldown",
		"focus_thrust_cooldown",
		"crescent_cooldown",
		"backstep_cooldown",
		"vault_cooldown",
		"riposte_cooldown",
		"sunder_cooldown",
		"feint_cooldown",
		"rune_cleave_cooldown",
		"player_guard_cooldown",
		"player_step_timer",
		"hitstop_timer",
	]:
		main.set(prop, 0.0)


func _test_direction_resolution(main: Node) -> void:
	if not main.has_method("_resolve_skill_direction"):
		_fail("main.gd missing method _resolve_skill_direction()")
		return

	var center := Vector2i(15, 9)
	_ensure_open_arena(main, center, 4)
	_clear_all_enemies(main)
	_set_player_cell(main, center)

	# 1. Must never return Vector2i.ZERO even with zero last/facing direction and no enemies.
	main.set("last_input_direction", Vector2i.ZERO)
	main.set("player_facing_direction", Vector2i.ZERO)
	var fallback_dir: Vector2i = main.call("_resolve_skill_direction")
	if fallback_dir == Vector2i.ZERO:
		_fail("_resolve_skill_direction() returned Vector2i.ZERO when no direction/enemies exist")
	else:
		print("PASS: _resolve_skill_direction() fallback non-zero: %s" % str(fallback_dir))

	# 2. Must auto-snap to enemy 2 tiles Vector2i.UP when no keys held and last_input_direction == ZERO.
	main.set("last_input_direction", Vector2i.ZERO)
	main.set("player_facing_direction", Vector2i.RIGHT)
	_spawn_test_enemy(main, center + Vector2i.UP * 2, 50)
	var snapped_dir: Vector2i = main.call("_resolve_skill_direction", 3, true)
	if snapped_dir != Vector2i.UP:
		_fail("_resolve_skill_direction(3, true) expected Vector2i.UP for enemy 2 tiles north, got %s" % str(snapped_dir))
	else:
		print("PASS: _resolve_skill_direction(3, true) auto-snapped to Vector2i.UP")


func _test_whirl_8_directions(main: Node) -> void:
	var center := Vector2i(15, 9)
	_ensure_open_arena(main, center, 4)
	_clear_all_enemies(main)
	_set_player_cell(main, center)
	_reset_all_cooldowns(main)

	var placed: Array[Dictionary] = []
	var offsets: Array[Vector2i] = []
	offsets.append_array(ORTHOGONAL_OFFSETS)
	offsets.append_array(DIAGONAL_OFFSETS)

	for offset in offsets:
		var enemy := _spawn_test_enemy(main, center + offset, 50)
		placed.append({"offset": offset, "enemy": enemy, "start_hp": int(enemy["hp"])})

	main.set("whirl_cooldown", 0.0)
	main.call("_attempt_whirl_attack")

	var missed_offsets: Array[String] = []
	for entry in placed:
		var enemy: Dictionary = entry["enemy"]
		var start_hp: int = int(entry["start_hp"])
		var end_hp: int = int(enemy["hp"])
		var offset: Vector2i = entry["offset"]
		if end_hp >= start_hp:
			missed_offsets.append(str(offset))

	if not missed_offsets.is_empty():
		_fail("Whirl missed enemies at offsets: " + ", ".join(missed_offsets))
	else:
		print("PASS: Whirl hit and damaged all 8 surrounding tiles (4 orthogonal + 4 diagonal)")


func _test_thrust_piercing(main: Node) -> void:
	var center := Vector2i(15, 9)
	_ensure_open_arena(main, center, 4)
	_clear_all_enemies(main)
	_set_player_cell(main, center)
	_reset_all_cooldowns(main)

	main.set("last_input_direction", Vector2i.RIGHT)
	main.set("player_facing_direction", Vector2i.RIGHT)
	main.set("focus_thrust_cooldown", 0.0)

	var e1 := _spawn_test_enemy(main, center + Vector2i.RIGHT * 1, 50)
	var e2 := _spawn_test_enemy(main, center + Vector2i.RIGHT * 2, 50)
	var hp1_before: int = int(e1["hp"])
	var hp2_before: int = int(e2["hp"])

	main.call("_attempt_focus_thrust")

	var hp1_after: int = int(e1["hp"])
	var hp2_after: int = int(e2["hp"])

	if hp1_after >= hp1_before or hp2_after >= hp2_before:
		_fail("Thrust did not pierce both enemies: e1 %d->%d, e2 %d->%d" % [hp1_before, hp1_after, hp2_before, hp2_after])
	else:
		print("PASS: Thrust pierced 2 lined-up enemies (e1 %d->%d, e2 %d->%d)" % [hp1_before, hp1_after, hp2_before, hp2_after])


func _test_all_skills_open_floor(main: Node) -> void:
	var center := Vector2i(15, 9)
	var log_lines: Array = main.get("log_lines")
	log_lines.clear()
	_ensure_open_arena(main, center, 5)
	_clear_all_enemies(main)

	for skill_id in ALL_SKILLS:
		_clear_all_enemies(main)
		_set_player_cell(main, center)
		_reset_all_cooldowns(main)
		main.set("last_input_direction", Vector2i.RIGHT)
		main.set("player_facing_direction", Vector2i.RIGHT)
		main.call("_trigger_skill_by_id", skill_id)
		await process_frame

		var current_cell: Vector2i = main.get("player_cell")
		var grid_w: int = int(_get_const(main, "GRID_WIDTH", 30))
		var grid_h: int = int(_get_const(main, "GRID_HEIGHT", 18))
		if current_cell.x < 0 or current_cell.x >= grid_w or current_cell.y < 0 or current_cell.y >= grid_h:
			_fail("Skill '%s' moved player out of bounds: %s" % [skill_id, str(current_cell)])

	var bad_logs: Array[String] = []
	for raw_line in log_lines:
		var line := str(raw_line)
		var lower := line.to_lower()
		for token in REJECTION_STRINGS:
			if lower.contains(token.to_lower()):
				bad_logs.append("'%s' (matched '%s')" % [line, token])

	if not bad_logs.is_empty():
		_fail("Rejection string(s) found in main.log_lines: " + "; ".join(bad_logs))
	else:
		print("PASS: All 11 skills executed cleanly on open floor with 0 enemies and 0 rejection strings")


func _finish() -> void:
	if _failures.is_empty():
		print("VERIFY_PASS")
		quit(0)
	else:
		printerr("VERIFY_FAIL: %d failure(s) detected" % _failures.size())
		quit(1)
