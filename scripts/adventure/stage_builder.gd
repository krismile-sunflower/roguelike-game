extends RefCounted

const TILE_PX := 32.0
const STAGE_TILES_W := 110
const STAGE_TILES_H := 20
const STAGE_WIDTH := 3520.0
const STAGE_HEIGHT := 640.0
const BASELINE_Y := 14
const BOSS_ARENA_START_X := 86
const BOSS_ARENA_END_X := 106
const PORTAL_TILE_X := 104

const FALLBACK_STAGES: Array[Dictionary] = [
	{
		"id": "forest",
		"name": "第 1 关 · 暮色林地",
		"sky": "sky_twilight",
		"far_bg": "far_mountains",
		"mid_bg": "mid_ruins",
		"top_tile": "grass_top",
		"body_tile": "dirt",
		"platform_tile": "platform_wood",
		"enemies": ["slime", "bat", "skeleton"],
		"boss_id": "boss_slime",
		"boss_name": "史莱姆王",
		"boss_hp": 180,
		"hazard": "spikes",
	},
]


static var _glow_tex: ImageTexture = null
static var _glow_mat: CanvasItemMaterial = null
static var _pixel_light_tex: Texture2D = null


static func build_stage(parent_world: Node2D, stage_index: int, textures: Dictionary) -> Dictionary:
	var stage_def := _get_stage_def(stage_index)
	var stage_id := str(stage_def.get("id", "forest"))
	var top_key := str(stage_def.get("top_tile", "grass_top"))
	var body_key := str(stage_def.get("body_tile", "dirt"))
	var platform_key := str(stage_def.get("platform_tile", "platform_wood"))
	var hazard_type := str(stage_def.get("hazard", "spikes"))
	var enemy_pool_raw: Array = stage_def.get("enemies", ["slime"])

	var rng := RandomNumberGenerator.new()
	rng.seed = 1007 + stage_index * 313

	var stage_root := Node2D.new()
	stage_root.name = "Stage_%d_%s" % [stage_index, stage_id]
	parent_world.add_child(stage_root)

	var animated_props: Array[Dictionary] = []
	var night_lights: Array[Dictionary] = []
	var chests: Array[Dictionary] = []
	var campfires: Array[Dictionary] = []
	var hazards: Array[Rect2] = []
	var enemy_spawns: Array[Dictionary] = []
	var light_tex := _get_light_tex(textures)

	var parallax_refs := _build_parallax(stage_root, stage_def, textures)

	var terrain_visuals := Node2D.new()
	terrain_visuals.name = "TerrainVisuals"
	terrain_visuals.z_index = 0
	stage_root.add_child(terrain_visuals)

	var decor_root := Node2D.new()
	decor_root.name = "Decor"
	decor_root.z_index = -1
	stage_root.add_child(decor_root)

	var fg_props := Node2D.new()
	fg_props.name = "Props"
	fg_props.z_index = 1
	stage_root.add_child(fg_props)

	var colliders_root := Node2D.new()
	colliders_root.name = "Colliders"
	stage_root.add_child(colliders_root)

	# 1. Build heightmap and carve pits
	var ground_y: Array[int] = []
	ground_y.resize(STAGE_TILES_W)
	for x in range(STAGE_TILES_W):
		ground_y[x] = BASELINE_Y

	var cur_y := BASELINE_Y
	var x_cursor := 13
	while x_cursor < 84:
		var seg_len := rng.randi_range(4, 7)
		var delta_y := rng.randi_range(-1, 1)
		cur_y = clampi(cur_y + delta_y, 12, 15)
		var seg_end := mini(x_cursor + seg_len, 84)
		for x in range(x_cursor, seg_end):
			ground_y[x] = cur_y
		x_cursor = seg_end

	# Keep boss arena & approach flat at baseline
	for x in range(82, STAGE_TILES_W):
		ground_y[x] = BASELINE_Y
	for x in range(0, 13):
		ground_y[x] = BASELINE_Y

	# Carve 3 dramatic pits with hazards + bridges
	var pit_defs: Array[Dictionary] = [
		{"start": 25, "width": 3},
		{"start": 47, "width": 4},
		{"start": 67, "width": 3},
	]
	var pit_ranges: Array[Vector2i] = []
	for pit in pit_defs:
		var px := int(pit["start"])
		var pw := int(pit["width"])
		pit_ranges.append(Vector2i(px, px + pw - 1))
		for x in range(px, px + pw):
			ground_y[x] = -1

	# Fill solid grid (true = solid ground block; side boundaries are invisible colliders)
	var solid_grid: Array = []
	for y in range(STAGE_TILES_H):
		var row: Array = []
		row.resize(STAGE_TILES_W)
		for x in range(STAGE_TILES_W):
			var gy := ground_y[x]
			var is_ground: bool = gy >= 0 and y >= gy
			row[x] = is_ground
		solid_grid.append(row)

	# Render solid tiles with adaptive scaling and subtle subsurface depth shading
	var top_tex := _get_tex(textures, top_key)
	var body_tex := _get_tex(textures, body_key)
	for y in range(STAGE_TILES_H):
		var row: Array = solid_grid[y]
		for x in range(STAGE_TILES_W):
			if not bool(row[x]):
				continue
			var above_air: bool = (y == 0) or (not bool((solid_grid[y - 1] as Array)[x]))
			var tex := top_tex if above_air else body_tex
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			s.centered = false
			s.position = Vector2(float(x) * TILE_PX, float(y) * TILE_PX)
			_scale_to_size(s, TILE_PX, TILE_PX)
			var gy := ground_y[x]
			if gy >= 0 and y >= gy + 2:
				var depth_t := clampf(float(y - gy - 1) * 0.10, 0.0, 0.34)
				s.modulate = Color(1.0 - depth_t * 0.7, 1.0 - depth_t * 0.72, 1.0 - depth_t * 0.55, 1.0)
			terrain_visuals.add_child(s)

	# Invisible left/right stage boundary walls so scenery stays completely open
	_add_solid_rect_collider(colliders_root, Vector2(0.0, 0.0), Vector2(TILE_PX, STAGE_HEIGHT))
	_add_solid_rect_collider(colliders_root, Vector2(float(STAGE_TILES_W - 1) * TILE_PX, 0.0), Vector2(TILE_PX, STAGE_HEIGHT))

	# Merge contiguous horizontal solid blocks into wide StaticBody2D colliders (zero seam snag)
	for y in range(STAGE_TILES_H):
		var row: Array = solid_grid[y]
		var run_start := -1
		for x in range(STAGE_TILES_W + 1):
			var filled: bool = (x < STAGE_TILES_W) and bool(row[x])
			if filled and run_start < 0:
				run_start = x
			elif (not filled) and run_start >= 0:
				var run_w := x - run_start
				_add_solid_rect_collider(
					colliders_root,
					Vector2(float(run_start) * TILE_PX, float(y) * TILE_PX),
					Vector2(float(run_w) * TILE_PX, TILE_PX)
				)
				run_start = -1

	# 2. Build hazard pits (spikes or animated lava)
	var hazard_tex := _get_tex(textures, "lava_sheet" if hazard_type == "lava" else "spikes")
	var pit_floor_y := 18
	for pr in pit_ranges:
		var sx := pr.x
		var ex := pr.y
		# Floor blocks underneath the pit so players can't fall infinitely
		for x in range(sx, ex + 1):
			if body_tex != null:
				var floor_sp := Sprite2D.new()
				floor_sp.texture = body_tex
				floor_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				floor_sp.centered = false
				floor_sp.position = Vector2(float(x) * TILE_PX, float(pit_floor_y + 1) * TILE_PX)
				_scale_to_size(floor_sp, TILE_PX, TILE_PX)
				floor_sp.modulate = Color(0.68, 0.66, 0.74, 1.0)
				terrain_visuals.add_child(floor_sp)
		_add_solid_rect_collider(
			colliders_root,
			Vector2(float(sx) * TILE_PX, float(pit_floor_y + 1) * TILE_PX),
			Vector2(float(ex - sx + 1) * TILE_PX, TILE_PX)
		)
		for x in range(sx, ex + 1):
			if hazard_tex == null:
				continue
			var hs := Sprite2D.new()
			hs.texture = hazard_tex
			hs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			hs.centered = false
			var hf := 2 if hazard_type == "lava" else 1
			if hazard_type == "lava":
				hs.hframes = 2
				hs.vframes = 1
				animated_props.append({"sprite": hs, "hframes": 2, "fps": 4.0, "phase": rng.randf() * 6.0})
			_scale_to_size(hs, TILE_PX, TILE_PX, hf)
			hs.position = Vector2(float(x) * TILE_PX, float(pit_floor_y) * TILE_PX)
			fg_props.add_child(hs)
		hazards.append(Rect2(
			float(sx) * TILE_PX + 2.0,
			float(pit_floor_y) * TILE_PX + 6.0,
			float(ex - sx + 1) * TILE_PX - 4.0,
			TILE_PX - 6.0
		))

	# 3. One-way jump-through platforms (bridges over pits + elevated adventure platforms + boss arena ledges + high Sky Islands)
	var platform_specs: Array[Dictionary] = [
		{"x": 24, "y": 14, "w": 5},
		{"x": 46, "y": 14, "w": 6},
		{"x": 66, "y": 14, "w": 5},
		{"x": 16, "y": 11, "w": 5},
		{"x": 32, "y": 10, "w": 6},
		{"x": 40, "y": 8, "w": 4},
		{"x": 54, "y": 10, "w": 6},
		{"x": 61, "y": 8, "w": 4},
		{"x": 74, "y": 10, "w": 6},
		# High-altitude Sky Islands (require Hermes Boots / Icarus Wings)
		{"x": 28, "y": 5, "w": 6, "stone": true},
		{"x": 68, "y": 4, "w": 6, "stone": true},
		# Boss arena tactical ledges
		{"x": 89, "y": 11, "w": 4},
		{"x": 98, "y": 11, "w": 4},
	]
	var plat_tex := _get_tex(textures, platform_key)
	var stone_plat_tex := _get_tex(textures, "platform_stone")
	if stone_plat_tex == null:
		stone_plat_tex = plat_tex
	for ps in platform_specs:
		var use_tex := stone_plat_tex if bool(ps.get("stone", false)) else plat_tex
		_build_one_way_platform(terrain_visuals, colliders_root, use_tex, int(ps["x"]), int(ps["y"]), int(ps["w"]))

	# 4. Decor (trees, crystals, pillars, grass tufts, torches)
	_build_decor(decor_root, fg_props, textures, stage_id, ground_y, animated_props, night_lights, light_tex, rng)

	# 5. Campfires (cozy healing checkpoints)
	var campfire_tex := _get_tex(textures, "campfire_sheet")
	for cx in [42, 82]:
		var gy := _safe_ground_y(ground_y, cx)
		var pos := Vector2(float(cx) * TILE_PX + TILE_PX * 0.5, float(gy) * TILE_PX - 20.0)
		if campfire_tex != null:
			var cf := Sprite2D.new()
			cf.texture = campfire_tex
			cf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			cf.hframes = 3
			cf.vframes = 1
			_scale_to_height(cf, 40.0, 3)
			cf.position = pos
			fg_props.add_child(cf)
			animated_props.append({"sprite": cf, "hframes": 3, "fps": 6.0, "phase": rng.randf() * 6.0})
		var cf_light := _add_pixel_light(fg_props, pos + Vector2(0.0, -6.0), light_tex, Color("#ff9442"), 3.4)
		night_lights.append({"light": cf_light, "target_energy": 1.50})
		campfires.append({"pos": pos})

	# 5b. Hephaestus Forge at x = 45 (grounded beside campfire 42)
	var forge_gy := _safe_ground_y(ground_y, 45)
	var forge_pos := Vector2(45.0 * TILE_PX + TILE_PX * 0.5, float(forge_gy) * TILE_PX - 27.0)
	var forge_node: Sprite2D = null
	var forge_tex := _get_tex(textures, "prop_forge_sheet")
	if forge_tex == null:
		forge_tex = campfire_tex
	if forge_tex != null:
		forge_node = Sprite2D.new()
		forge_node.texture = forge_tex
		forge_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		forge_node.hframes = 3
		forge_node.vframes = 1
		_scale_to_height(forge_node, 54.0, 3)
		forge_node.position = forge_pos
		fg_props.add_child(forge_node)
		animated_props.append({"sprite": forge_node, "hframes": 3, "fps": 5.5, "phase": rng.randf() * 6.0})
	var forge_light := _add_pixel_light(fg_props, forge_pos + Vector2(0.0, -8.0), light_tex, Color("#ff7b29"), 3.2)
	night_lights.append({"light": forge_light, "target_energy": 1.45})

	# 5c. Night Vengeance Altar at x = 58 (frame 0 dormant day, frame 1 blazing night)
	var altar_gy := _safe_ground_y(ground_y, 58)
	var night_altar_pos := Vector2(58.0 * TILE_PX + TILE_PX * 0.5, float(altar_gy) * TILE_PX - 32.0)
	var night_altar_node: Sprite2D = null
	var altar_tex := _get_tex(textures, "prop_night_altar_sheet")
	if altar_tex != null:
		night_altar_node = Sprite2D.new()
		night_altar_node.texture = altar_tex
		night_altar_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		night_altar_node.hframes = 2
		night_altar_node.vframes = 1
		night_altar_node.frame = 0
		_scale_to_height(night_altar_node, 64.0, 2)
		night_altar_node.position = night_altar_pos
		fg_props.add_child(night_altar_node)
	else:
		var fallback_altar_tex := _get_tex(textures, "pillar_prop")
		if fallback_altar_tex != null:
			night_altar_node = Sprite2D.new()
			night_altar_node.texture = fallback_altar_tex
			night_altar_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scale_to_height(night_altar_node, 64.0, 1)
			night_altar_node.position = night_altar_pos
			fg_props.add_child(night_altar_node)
	var night_altar_light := _add_pixel_light(fg_props, night_altar_pos + Vector2(0.0, -14.0), light_tex, Color("#c852ff"), 3.6)

	# 6. Treasure chests on rewarding elevated platforms & Sky Islands
	var chest_tex := _get_tex(textures, "chest_closed")
	var sky_chest_tex := _get_tex(textures, "chest_sky_closed")
	if sky_chest_tex == null:
		sky_chest_tex = chest_tex
	var chest_defs: Array[Dictionary] = [
		{"spot": Vector2i(18, 11), "is_sky": false, "guaranteed": "boots_hermes" if stage_index == 0 else ""},
		{"spot": Vector2i(42, 8), "is_sky": false, "guaranteed": ""},
		{"spot": Vector2i(63, 8), "is_sky": false, "guaranteed": ""},
		{"spot": Vector2i(78, 10), "is_sky": false, "guaranteed": ""},
		{"spot": Vector2i(31, 5), "is_sky": true, "guaranteed": ""},
		{"spot": Vector2i(71, 4), "is_sky": true, "guaranteed": ""},
	]
	for cdef in chest_defs:
		var spot: Vector2i = cdef["spot"]
		var is_sky := bool(cdef.get("is_sky", false))
		var guaranteed := str(cdef.get("guaranteed", ""))
		var cpos := Vector2(float(spot.x) * TILE_PX + TILE_PX * 0.5, float(spot.y) * TILE_PX - 17.0)
		var cn := Sprite2D.new()
		var use_ctex := sky_chest_tex if is_sky else chest_tex
		cn.texture = use_ctex
		cn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if use_ctex != null:
			_scale_to_height(cn, 34.0)
		cn.position = cpos
		fg_props.add_child(cn)
		var entry: Dictionary = {"node": cn, "pos": cpos, "opened": false}
		if is_sky:
			entry["is_sky_chest"] = true
			var sky_light := _add_pixel_light(fg_props, cpos + Vector2(0.0, -6.0), light_tex, Color("#ffe066"), 2.8)
			night_lights.append({"light": sky_light, "target_energy": 1.20})
		if guaranteed != "":
			entry["guaranteed_gear"] = guaranteed
		chests.append(entry)

	# 7. Exit portal (locked until boss dies)
	var portal_pos := Vector2(float(PORTAL_TILE_X) * TILE_PX + TILE_PX * 0.5, float(BASELINE_Y) * TILE_PX - 47.0)
	var portal_node := Sprite2D.new()
	var portal_tex := _get_tex(textures, "portal_locked")
	portal_node.texture = portal_tex
	portal_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if portal_tex != null:
		_scale_to_height(portal_node, 96.0)
	portal_node.position = portal_pos
	portal_node.z_index = 1
	fg_props.add_child(portal_node)
	var portal_light := _add_pixel_light(fg_props, portal_pos, light_tex, Color("#4ce8ff"), 3.2)

	# 8. Enemy spawns between x = 16 and x = 80 (keep Forge 45, Altar 58, campfires, and pits clear)
	var candidate_xs: Array[int] = [16, 20, 23, 31, 35, 39, 52, 55, 62, 65, 71, 74, 77, 80]
	var spawn_count := clampi(12 + stage_index, 12, candidate_xs.size())
	for i in range(spawn_count):
		var ex := candidate_xs[i]
		var gy := _safe_ground_y(ground_y, ex)
		var etype := str(enemy_pool_raw[i % maxi(enemy_pool_raw.size(), 1)])
		var epos := Vector2(float(ex) * TILE_PX + TILE_PX * 0.5, float(gy) * TILE_PX - 26.0)
		if etype == "bat":
			epos.y -= TILE_PX * rng.randf_range(2.2, 3.6)
		elif etype == "cultist":
			epos.y -= TILE_PX * 0.9
		enemy_spawns.append({"type": etype, "pos": epos})

	var spawn_pos := Vector2(5.0 * TILE_PX, float(BASELINE_Y) * TILE_PX - 32.0)
	var boss_arena_x := float(BOSS_ARENA_START_X) * TILE_PX
	var boss_spawn_pos := Vector2(99.0 * TILE_PX, float(BASELINE_Y) * TILE_PX - 54.0)

	return {
		"stage_root": stage_root,
		"spawn_pos": spawn_pos,
		"boss_arena_x": boss_arena_x,
		"boss_spawn_pos": boss_spawn_pos,
		"portal_pos": portal_pos,
		"portal_node": portal_node,
		"enemy_spawns": enemy_spawns,
		"chests": chests,
		"campfires": campfires,
		"hazards": hazards,
		"stage_width": STAGE_WIDTH,
		"animated_props": animated_props,
		"sky_sprite": parallax_refs.get("sky_sprite"),
		"far_sprite": parallax_refs.get("far_sprite"),
		"night_lights": night_lights,
		"portal_light": portal_light,
		"forge_pos": forge_pos,
		"forge_node": forge_node,
		"night_altar_pos": night_altar_pos,
		"night_altar_node": night_altar_node,
		"night_altar_light": night_altar_light,
	}


static func _build_parallax(stage_root: Node2D, stage_def: Dictionary, textures: Dictionary) -> Dictionary:
	var pbg := ParallaxBackground.new()
	pbg.name = "ParallaxBackground"
	pbg.scroll_ignore_camera_zoom = true
	stage_root.add_child(pbg)

	var sky_sprite: Sprite2D = null
	var far_sprite: Sprite2D = null
	var layers: Array[Dictionary] = [
		{"key": str(stage_def.get("sky", "sky_twilight")), "scale": Vector2(0.10, 0.0), "slot": "sky"},
		{"key": str(stage_def.get("far_bg", "far_mountains")), "scale": Vector2(0.20, 0.0), "slot": "far"},
		{"key": str(stage_def.get("mid_bg", "mid_ruins")), "scale": Vector2(0.36, 0.0), "slot": "mid"},
	]
	for info in layers:
		var layer := ParallaxLayer.new()
		layer.motion_scale = info["scale"]
		layer.motion_mirroring = Vector2(1280.0, 0.0)
		pbg.add_child(layer)

		var tex := _get_tex(textures, str(info["key"]))
		if tex == null:
			continue
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.centered = false
		_scale_to_size(sp, 1280.0, 720.0)
		layer.add_child(sp)
		var slot := str(info.get("slot", ""))
		if slot == "sky":
			sky_sprite = sp
		elif slot == "far":
			far_sprite = sp
	return {"sky_sprite": sky_sprite, "far_sprite": far_sprite}


static func _build_decor(
	decor_root: Node2D,
	fg_props: Node2D,
	textures: Dictionary,
	stage_id: String,
	ground_y: Array[int],
	animated_props: Array[Dictionary],
	night_lights: Array[Dictionary],
	light_tex: Texture2D,
	rng: RandomNumberGenerator
) -> void:
	var tree_tex := _get_tex(textures, "tree_prop")
	var crystal_tex := _get_tex(textures, "crystal_prop")
	var pillar_tex := _get_tex(textures, "pillar_prop")
	var tuft0_tex := _get_tex(textures, "grass_decor_0")
	var tuft1_tex := _get_tex(textures, "grass_decor_1")
	var torch_tex := _get_tex(textures, "torch_wall_sheet")

	if stage_id == "forest":
		for tx in [4, 10, 17, 33, 55, 76, 84, 100]:
			var gy := ground_y[tx]
			if gy < 0 or tree_tex == null:
				continue
			var sp := Sprite2D.new()
			sp.texture = tree_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scale_to_height(sp, 128.0)
			sp.position = Vector2(float(tx) * TILE_PX + 16.0, float(gy) * TILE_PX - 62.0)
			decor_root.add_child(sp)
		for x in range(2, STAGE_TILES_W - 3):
			var gy := ground_y[x]
			if gy < 0 or rng.randf() > 0.42:
				continue
			var t_tex := tuft0_tex if rng.randf() < 0.6 else tuft1_tex
			if t_tex == null:
				continue
			var sp := Sprite2D.new()
			sp.texture = t_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scale_to_height(sp, 22.0)
			sp.position = Vector2(float(x) * TILE_PX + 16.0, float(gy) * TILE_PX - 10.0)
			decor_root.add_child(sp)
	elif stage_id == "crystal" or stage_id == "mine":
		for cx in [7, 14, 21, 34, 44, 57, 63, 73, 80, 90, 97, 102]:
			var gy := ground_y[cx]
			if gy < 0 or crystal_tex == null:
				continue
			var cpos := Vector2(float(cx) * TILE_PX + 16.0, float(gy) * TILE_PX - 26.0)
			var sp := Sprite2D.new()
			sp.texture = crystal_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scale_to_height(sp, 52.0)
			sp.position = cpos
			decor_root.add_child(sp)
			var cr_light := _add_pixel_light(fg_props, cpos, light_tex, Color("#4ce8ff"), 2.4)
			night_lights.append({"light": cr_light, "target_energy": 1.10})

	if stage_id == "ruins" or stage_id == "molten" or stage_id == "mine":
		for px in [9, 22, 37, 59, 75, 86, 94, 102]:
			var gy := ground_y[px]
			if gy < 0 or pillar_tex == null:
				continue
			var sp := Sprite2D.new()
			sp.texture = pillar_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scale_to_height(sp, 112.0)
			sp.position = Vector2(float(px) * TILE_PX + 16.0, float(gy) * TILE_PX - 54.0)
			decor_root.add_child(sp)

	# Grounded standing pixel torch posts framing key landmarks & boss arena (never floating!)
	if torch_tex != null:
		for tx in [7, 23, 30, 46, 53, 65, 72, 86, 95, 102]:
			var gy := _safe_ground_y(ground_y, tx)
			var lpos := Vector2(float(tx) * TILE_PX + 16.0, float(gy) * TILE_PX - 26.0)
			var sp := Sprite2D.new()
			sp.texture = torch_tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.hframes = 3
			sp.vframes = 1
			_scale_to_height(sp, 54.0, 3)
			sp.position = lpos
			fg_props.add_child(sp)
			animated_props.append({"sprite": sp, "hframes": 3, "fps": 7.0, "phase": rng.randf() * 6.0})
			var t_light := _add_pixel_light(fg_props, lpos + Vector2(0.0, -14.0), light_tex, Color("#ffb85c"), 2.6)
			night_lights.append({"light": t_light, "target_energy": 1.35})


static func _add_solid_rect_collider(parent: Node2D, top_left: Vector2, size_vec: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = top_left + size_vec * 0.5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_vec
	shape.shape = rect
	body.add_child(shape)
	parent.add_child(body)


static func _build_one_way_platform(
	visual_parent: Node2D,
	collider_parent: Node2D,
	tex: Texture2D,
	tile_x: int,
	tile_y: int,
	width_tiles: int
) -> void:
	if width_tiles <= 0:
		return
	var top_left := Vector2(float(tile_x) * TILE_PX, float(tile_y) * TILE_PX)
	if tex != null:
		for i in range(width_tiles):
			var sp := Sprite2D.new()
			sp.texture = tex
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.centered = false
			sp.position = top_left + Vector2(float(i) * TILE_PX, 0.0)
			_scale_to_size(sp, TILE_PX, 16.0)
			visual_parent.add_child(sp)

	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.set_meta("one_way", true)
	var size_vec := Vector2(float(width_tiles) * TILE_PX, 12.0)
	body.position = top_left + size_vec * 0.5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_vec
	shape.shape = rect
	shape.one_way_collision = true
	shape.one_way_collision_margin = 6.0
	body.add_child(shape)
	collider_parent.add_child(body)


static func _safe_ground_y(ground_y: Array[int], tile_x: int) -> int:
	var idx := clampi(tile_x, 0, ground_y.size() - 1)
	if ground_y[idx] >= 0:
		return ground_y[idx]
	return BASELINE_Y


static func _get_stage_def(stage_index: int) -> Dictionary:
	var list: Array = AdventureData.STAGES if not AdventureData.STAGES.is_empty() else FALLBACK_STAGES
	var idx := clampi(stage_index, 0, list.size() - 1)
	return list[idx] as Dictionary


static func _scale_to_size(sp: Sprite2D, target_w: float, target_h: float, _hframes: int = 1) -> void:
	if sp == null or sp.texture == null:
		return
	var fw := maxf(float(sp.texture.get_width()) / float(maxi(_hframes, 1)), 1.0)
	var fh := maxf(float(sp.texture.get_height()), 1.0)
	sp.scale = Vector2(target_w / fw, target_h / fh)


static func _scale_to_height(sp: Sprite2D, target_h: float, _hframes: int = 1) -> void:
	if sp == null or sp.texture == null:
		return
	var fh := maxf(float(sp.texture.get_height()), 1.0)
	var s := target_h / fh
	sp.scale = Vector2(s, s)


static func _add_warm_glow(parent: Node2D, pos: Vector2, radius: float, color: Color) -> void:
	if _glow_tex == null:
		var sz := 64
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var c := float(sz - 1) * 0.5
		for y in range(sz):
			for x in range(sz):
				var dx := (float(x) - c) / c
				var dy := (float(y) - c) / c
				var d := sqrt(dx * dx + dy * dy)
				var a := clampf(1.0 - d, 0.0, 1.0)
				a = a * a * a
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_glow_tex = ImageTexture.create_from_image(img)
	if _glow_mat == null:
		_glow_mat = CanvasItemMaterial.new()
		_glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var glow := Sprite2D.new()
	glow.texture = _glow_tex
	glow.material = _glow_mat
	glow.modulate = color
	glow.position = pos
	glow.scale = Vector2.ONE * ((radius * 2.0) / 64.0)
	glow.z_index = -1
	parent.add_child(glow)


static func _get_light_tex(textures: Dictionary) -> Texture2D:
	var v: Variant = textures.get("pixel_light_mask")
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


static func _add_pixel_light(parent: Node2D, pos: Vector2, light_tex: Texture2D, color: Color, tex_scale: float) -> PointLight2D:
	var pl := PointLight2D.new()
	pl.texture = light_tex
	pl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pl.color = color
	pl.energy = 0.0
	pl.texture_scale = tex_scale
	pl.blend_mode = Light2D.BLEND_MODE_ADD
	pl.position = pos
	parent.add_child(pl)
	return pl


static func _get_tex(textures: Dictionary, key: String) -> Texture2D:
	var v: Variant = textures.get(key)
	if v is Texture2D:
		return v as Texture2D
	return null


# Local lightweight reference so stage_builder parses cleanly even before adventure_data finishes
const AdventureData := preload("res://scripts/adventure/adventure_data.gd")
