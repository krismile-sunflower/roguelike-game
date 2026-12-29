extends RefCounted

const WORLD_TILE_SIZE := 32.0
const DEFAULT_SCALE := Vector2(2.0, 2.0)

const KEY_SLASH_ARC := "vfx_slash_arc"
const KEY_THRUST_LANCE := "vfx_thrust_lance"
const KEY_WHIRL_RING := "vfx_whirl_ring"
const KEY_GUARD_SHIELD := "vfx_guard_shield"
const KEY_SUNDER_SLAM := "vfx_sunder_slam"
const KEY_RUNE_BURST := "vfx_rune_burst"
const KEY_HIT_SPARK := "vfx_hit_spark"

const THRUST_BASE_WIDTH := 48.0


static func spawn_sheet_fx(
	parent: Node,
	tex: Texture2D,
	world_pos: Vector2,
	hframes: int,
	fps: float,
	scale_vec: Vector2 = Vector2(2.0, 2.0),
	rot: float = 0.0,
	tint: Color = Color.WHITE,
	z: int = 12
) -> Sprite2D:
	if parent == null or tex == null:
		return null

	var frame_count := maxi(hframes, 1)
	var step_time := 1.0 / maxf(fps, 1.0)

	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.hframes = frame_count
	sprite.vframes = 1
	sprite.frame = 0
	sprite.position = world_pos.round()
	sprite.rotation = rot
	sprite.scale = scale_vec
	sprite.z_index = z
	sprite.modulate = tint
	parent.add_child(sprite)

	if not sprite.is_inside_tree():
		return sprite

	var tween := sprite.create_tween()
	for i in range(1, frame_count):
		tween.tween_interval(step_time)
		tween.tween_callback(_set_sprite_frame.bind(sprite, i))
	tween.tween_property(sprite, "modulate:a", tint.a * 0.5, step_time)
	tween.tween_callback(sprite.queue_free)
	return sprite


static func play_slash_arc(
	parent: Node,
	textures: Dictionary,
	world_pos: Vector2,
	dir: Vector2i,
	tint: Color = Color.WHITE,
	scale_mult: float = 1.0
) -> void:
	var rot := 0.0
	if dir != Vector2i.ZERO:
		rot = Vector2(float(dir.x), float(dir.y)).angle()
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_SLASH_ARC),
		world_pos,
		4,
		20.0,
		DEFAULT_SCALE * scale_mult,
		rot,
		tint,
		12
	)


static func play_thrust_lance(
	parent: Node,
	textures: Dictionary,
	origin_pos: Vector2,
	dir: Vector2i,
	tint: Color = Color.WHITE,
	range_tiles: int = 3
) -> void:
	var safe_range := maxi(range_tiles, 1)
	var forward := Vector2(float(dir.x), float(dir.y))
	if forward == Vector2.ZERO:
		forward = Vector2.RIGHT
	else:
		forward = forward.normalized()

	var center_pos := origin_pos + forward * (float(safe_range) * (WORLD_TILE_SIZE * 0.5))
	var scale_x := (float(safe_range) * WORLD_TILE_SIZE) / THRUST_BASE_WIDTH
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_THRUST_LANCE),
		center_pos,
		4,
		20.0,
		Vector2(scale_x, 2.0),
		forward.angle(),
		tint,
		12
	)


static func play_whirl_ring(
	parent: Node,
	textures: Dictionary,
	center_pos: Vector2,
	tint: Color = Color.WHITE,
	scale_mult: float = 1.0
) -> void:
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_WHIRL_RING),
		center_pos,
		4,
		18.0,
		DEFAULT_SCALE * scale_mult,
		0.0,
		tint,
		12
	)


static func play_sunder_slam(
	parent: Node,
	textures: Dictionary,
	world_pos: Vector2,
	tint: Color = Color.WHITE,
	scale_mult: float = 1.0
) -> void:
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_SUNDER_SLAM),
		world_pos,
		4,
		16.0,
		DEFAULT_SCALE * scale_mult,
		0.0,
		tint,
		12
	)


static func play_rune_burst(
	parent: Node,
	textures: Dictionary,
	world_pos: Vector2,
	tint: Color = Color.WHITE,
	scale_mult: float = 1.0
) -> void:
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_RUNE_BURST),
		world_pos,
		4,
		16.0,
		DEFAULT_SCALE * scale_mult,
		0.0,
		tint,
		12
	)


static func play_hit_spark(
	parent: Node,
	textures: Dictionary,
	world_pos: Vector2,
	tint: Color = Color.WHITE,
	scale_mult: float = 1.0
) -> void:
	spawn_sheet_fx(
		parent,
		_get_texture(textures, KEY_HIT_SPARK),
		world_pos,
		3,
		22.0,
		DEFAULT_SCALE * scale_mult,
		0.0,
		tint,
		13
	)


static func attach_guard_shield(
	parent: Node,
	textures: Dictionary,
	tint: Color = Color.WHITE
) -> Sprite2D:
	if parent == null:
		return null
	var tex := _get_texture(textures, KEY_GUARD_SHIELD)
	if tex == null:
		return null

	var sprite := make_animated_sprite(tex, 2, 2.0)
	sprite.name = "GuardShieldVfx"
	sprite.z_index = 5
	sprite.modulate = tint
	parent.add_child(sprite)

	if sprite.is_inside_tree():
		var frame_interval := 0.22
		var tween := sprite.create_tween()
		tween.set_loops()
		tween.tween_interval(frame_interval)
		tween.tween_callback(_set_sprite_frame.bind(sprite, 1))
		tween.tween_interval(frame_interval)
		tween.tween_callback(_set_sprite_frame.bind(sprite, 0))
	return sprite


static func make_animated_sprite(tex: Texture2D, hframes: int, scale_val: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.hframes = maxi(hframes, 1)
	sprite.vframes = 1
	sprite.frame = 0
	sprite.scale = Vector2.ONE * scale_val
	return sprite


static func _get_texture(textures: Dictionary, key: String) -> Texture2D:
	var value: Variant = textures.get(key)
	if value is Texture2D:
		return value as Texture2D
	return null


static func _set_sprite_frame(sprite: Sprite2D, frame_index: int) -> void:
	if not is_instance_valid(sprite):
		return
	var max_frame := maxi(sprite.hframes - 1, 0)
	sprite.frame = clampi(frame_index, 0, max_frame)
