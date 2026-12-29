extends Node

const PARTICLE_Z_INDEX := 14


func play_collect_effect(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#fff6c9"),
		Color("#ffe787"),
		Color("#f4b41b"),
		Color("#a7f070"),
	], 8, 95.0, 220.0, 0.28)


func play_hurt_effect(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#ff7a7a"),
		Color("#e43b44"),
		Color("#9e2835"),
		Color("#f47e1b"),
	], 9, 105.0, 260.0, 0.26)


func play_enemy_die_effect(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#dfb8ff"),
		Color("#a864fd"),
		Color("#f4b41b"),
		Color("#e43b44"),
		Color("#8b86ab"),
	], 12, 130.0, 290.0, 0.34)


func play_powerup_appear_effect(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#a8f7ff"),
		Color("#2ce8f5"),
		Color("#ffe787"),
		Color("#fff6c9"),
	], 10, 110.0, 120.0, 0.32)


func play_slash_sparks(position: Vector2, direction: Vector2i, color: Color) -> void:
	var forward := Vector2(float(direction.x), float(direction.y))
	if forward == Vector2.ZERO:
		forward = Vector2.RIGHT
	else:
		forward = forward.normalized()
	var base_angle := forward.angle()
	var bright := color.lightened(0.35)
	var hot := Color("#fff6c9")
	_spawn_directional_burst(
		position,
		[hot, bright, color],
		9,
		base_angle,
		1.05,
		110.0,
		195.0,
		240.0,
		0.22
	)


func play_crit_burst(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#fff6c9"),
		Color("#ffe787"),
		Color("#f4b41b"),
		Color("#f47e1b"),
		Color("#e43b44"),
	], 14, 165.0, 220.0, 0.30, true)


func play_shield_parry(position: Vector2) -> void:
	_spawn_burst(position, [
		Color("#a8f7ff"),
		Color("#2ce8f5"),
		Color("#0095e9"),
		Color("#fff6c9"),
	], 10, 130.0, 150.0, 0.25)


func _spawn_burst(
	position: Vector2,
	colors: Array[Color],
	count: int,
	speed: float,
	gravity: float,
	duration: float,
	prefer_large: bool = false
) -> void:
	var scene := get_tree().current_scene
	if scene == null or colors.is_empty():
		return

	var safe_count := maxi(count, 1)
	for i in range(safe_count):
		var angle := TAU * float(i) / float(safe_count) + randf_range(-0.22, 0.22)
		var launch_speed := speed * randf_range(0.55, 1.15)
		var velocity := Vector2(cos(angle), sin(angle)) * launch_speed
		velocity.y -= speed * randf_range(0.18, 0.42)
		var pixel_size := 4.0 if (prefer_large and i % 3 != 0) or i % 2 == 0 else 2.0
		_spawn_particle(
			scene,
			position,
			colors[i % colors.size()],
			pixel_size,
			velocity,
			gravity,
			duration * randf_range(0.82, 1.15)
		)


func _spawn_directional_burst(
	position: Vector2,
	colors: Array[Color],
	count: int,
	base_angle: float,
	spread_rad: float,
	min_speed: float,
	max_speed: float,
	gravity: float,
	duration: float
) -> void:
	var scene := get_tree().current_scene
	if scene == null or colors.is_empty():
		return

	var safe_count := maxi(count, 1)
	for i in range(safe_count):
		var ratio := 0.0 if safe_count == 1 else (float(i) / float(safe_count - 1)) - 0.5
		var angle := base_angle + ratio * spread_rad + randf_range(-0.18, 0.18)
		var launch_speed := randf_range(min_speed, max_speed)
		var velocity := Vector2(cos(angle), sin(angle)) * launch_speed
		var pixel_size := 4.0 if i % 3 == 0 else 2.0
		_spawn_particle(
			scene,
			position,
			colors[i % colors.size()],
			pixel_size,
			velocity,
			gravity,
			duration * randf_range(0.75, 1.15)
		)


func _spawn_particle(
	parent: Node,
	origin: Vector2,
	color: Color,
	pixel_size: float,
	velocity: Vector2,
	gravity: float,
	duration: float
) -> void:
	var particle := ColorRect.new()
	var size_vec := Vector2(pixel_size, pixel_size)
	var half_size := size_vec * 0.5
	particle.size = size_vec
	particle.position = (origin - half_size).round()
	particle.color = color
	particle.z_as_relative = false
	particle.z_index = PARTICLE_Z_INDEX
	particle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	particle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(particle)

	if not particle.is_inside_tree():
		return

	var life := maxf(duration, 0.08)
	var tween := particle.create_tween()
	tween.tween_method(
		_update_particle.bind(particle, origin, velocity, gravity, half_size, life),
		0.0,
		life,
		life
	)
	tween.tween_callback(particle.queue_free)


func _update_particle(
	elapsed: float,
	particle: ColorRect,
	origin: Vector2,
	velocity: Vector2,
	gravity: float,
	half_size: Vector2,
	duration: float
) -> void:
	if not is_instance_valid(particle):
		return
	var pos := origin + velocity * elapsed + Vector2(0.0, 0.5 * gravity * elapsed * elapsed)
	particle.position = (pos - half_size).round()
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	if progress < 0.5:
		particle.modulate.a = 1.0
	else:
		var fade := 1.0 - (progress - 0.5) / 0.5
		particle.modulate.a = maxf(fade, 0.0)
