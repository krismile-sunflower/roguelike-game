extends RefCounted

const LAYER_WALL := 1
const LAYER_HERO := 2
const LAYER_ENEMY := 4
const LAYER_PLAYER_PROJ := 8
const LAYER_ENEMY_PROJ := 16


static func spawn_projectile(parent: Node2D, textures: Dictionary, spec: Dictionary) -> Area2D:
	if parent == null:
		return null

	var tex_key := str(spec.get("tex_key", "proj_mana_bolt"))
	var pos: Vector2 = spec.get("pos", Vector2.ZERO)
	var dir_raw: Vector2 = spec.get("dir", Vector2.RIGHT)
	var dir := dir_raw.normalized() if dir_raw.length_squared() > 0.0001 else Vector2.RIGHT
	var speed := float(spec.get("speed", 420.0))
	var damage := int(spec.get("damage", 16))
	var knockback := float(spec.get("knockback", 140.0))
	var from_player := bool(spec.get("from_player", true))
	var pierce := maxi(int(spec.get("pierce", 1)), 1)
	var gravity := float(spec.get("gravity", 0.0))
	var lifetime := maxf(float(spec.get("lifetime", 2.0)), 0.1)
	var tint: Color = spec.get("tint", Color.WHITE)
	var scale_val := float(spec.get("scale", 2.0))
	var rotate_to_vel := bool(spec.get("rotate_to_vel", true))
	var radius := float(spec.get("radius", 10.0))

	var area := Area2D.new()
	area.collision_layer = LAYER_PLAYER_PROJ if from_player else LAYER_ENEMY_PROJ
	area.collision_mask = LAYER_WALL | (LAYER_ENEMY if from_player else LAYER_HERO)
	area.position = pos
	area.z_index = 11

	var sprite := Sprite2D.new()
	var tex_var: Variant = textures.get(tex_key)
	if tex_var is Texture2D:
		var tex := tex_var as Texture2D
		sprite.texture = tex
		var target_px := 16.0 * scale_val
		var max_dim := maxf(float(tex.get_width()), float(tex.get_height()))
		sprite.scale = Vector2.ONE * (target_px / maxf(max_dim, 1.0))
	else:
		sprite.scale = Vector2.ONE * scale_val
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.modulate = tint
	area.add_child(sprite)

	var shape_node := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape_node.shape = circle
	area.add_child(shape_node)

	var vel := dir * speed
	if rotate_to_vel and vel.length_squared() > 0.001:
		area.rotation = vel.angle()

	var hit_ids: Array[int] = []
	area.set_meta("spec", spec)
	area.set_meta("vel", vel)
	area.set_meta("from_player", from_player)
	area.set_meta("damage", damage)
	area.set_meta("knockback", knockback)
	area.set_meta("pierce", pierce)
	area.set_meta("gravity", gravity)
	area.set_meta("lifetime", lifetime)
	area.set_meta("age", 0.0)
	area.set_meta("rotate_to_vel", rotate_to_vel)
	area.set_meta("radius", radius)
	area.set_meta("hit_ids", hit_ids)
	area.set_meta("reflected", false)
	area.set_meta("sprite", sprite)

	parent.add_child(area)
	return area


static func spawn_floating_text(
	parent: Node2D,
	world_pos: Vector2,
	text: String,
	color: Color,
	big: bool = false
) -> void:
	if parent == null or not parent.is_inside_tree():
		return

	var holder := Node2D.new()
	holder.position = world_pos.round()
	holder.z_index = 30
	parent.add_child(holder)

	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 18 if big else 13)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("#0d0b16"))
	label.add_theme_constant_override("outline_size", 3 if big else 2)
	label.add_theme_color_override("font_shadow_color", Color("#0d0b16"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)

	var box_w := 140.0 if big else 108.0
	var box_h := 28.0 if big else 22.0
	label.size = Vector2(box_w, box_h)
	label.position = Vector2(-box_w * 0.5, -box_h * 0.5)
	holder.add_child(label)

	var duration := 0.72 if big else 0.58
	var origin := world_pos
	var vel := Vector2(randf_range(-34.0, 34.0), -138.0 if big else -108.0)
	var gravity := 360.0

	var tween := holder.create_tween()
	tween.tween_method(
		_update_floating_text.bind(holder, origin, vel, gravity, duration, big),
		0.0,
		duration,
		duration
	)
	tween.tween_callback(holder.queue_free)


static func _update_floating_text(
	elapsed: float,
	holder: Node2D,
	origin: Vector2,
	vel: Vector2,
	gravity: float,
	duration: float,
	big: bool
) -> void:
	if not is_instance_valid(holder):
		return
	var pos := origin + vel * elapsed + Vector2(0.0, 0.5 * gravity * elapsed * elapsed)
	holder.position = pos.round()
	var t := clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	if big and t < 0.2:
		var pop := lerpf(1.28, 1.0, t / 0.2)
		holder.scale = Vector2.ONE * pop
	else:
		holder.scale = Vector2.ONE
	if t < 0.58:
		holder.modulate.a = 1.0
	else:
		holder.modulate.a = clampf(1.0 - (t - 0.58) / 0.42, 0.0, 1.0)
