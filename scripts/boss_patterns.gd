extends RefCounted

const INVALID_CELL := Vector2i(-999, -999)
const PHASE_DANGER_RADIUS := 2
const PHASE_RUNE_MIN_DISTANCE := 3
const SAFE_LANE_MIN_DISTANCE := 3
const SLAM_RADIUS := 2
const SLAM_WINDUP_DURATION := 0.46
const SLAM_DODGE_RECOVERY := 0.72


static func slam_recovery_profile(dodged: bool, level_index: int, phase_triggered: bool, in_counter_lane: bool = false, sweep_seal_charges: int = 0, lane_quality: String = "") -> Dictionary:
	if not dodged:
		return {}
	var deep_phase := phase_triggered and level_index >= 3
	var seal_ready := sweep_seal_charges > 0
	var deep_lane := in_counter_lane and lane_quality == "deep"
	var edge_lane := in_counter_lane and lane_quality == "edge"
	return {
		"move_recovery": SLAM_DODGE_RECOVERY + (0.30 if deep_lane else (0.22 if in_counter_lane else 0.0)),
		"attack_recovery": SLAM_DODGE_RECOVERY + (0.36 if deep_lane else (0.28 if in_counter_lane else 0.0)),
		"guard_refund": (0.55 if deep_lane else (0.48 if in_counter_lane else 0.35)) if phase_triggered else (0.40 if deep_lane else (0.34 if in_counter_lane else 0.25)),
		"focus_refund": 0.54 if deep_lane else (0.42 if in_counter_lane else 0.18),
		"crescent_refund": 0.54 if deep_lane else (0.46 if in_counter_lane else 0.20),
		"riposte_refund": 0.46 if deep_lane else (0.40 if in_counter_lane else 0.18),
		"sunder_refund": 0.42 if deep_lane else (0.34 if in_counter_lane else 0.0),
		"rune_cleave_refund": 0.42 if deep_phase and deep_lane else (0.32 if deep_phase and in_counter_lane else 0.0),
		"momentum": 3 if deep_lane else (2 if in_counter_lane else 1),
		"edge": 1 if in_counter_lane else 0,
		"arc": 1 if deep_phase and in_counter_lane else (1 if deep_lane else 0),
		"sweep_seal": 1 if deep_phase and (in_counter_lane or not seal_ready) else 0,
		"combo_floor": 3 if deep_lane else 2,
		"combo_time": 2.10 if deep_lane else (1.85 if in_counter_lane else 1.45),
		"label": "Deep lane counter" if deep_lane else ("Edge lane counter" if edge_lane else ("Lane counter" if in_counter_lane else "Counter window")),
		"log": "Deep safe-lane timing exposes the boss for a heavy chain." if deep_lane else ("Safe-lane timing exposes the boss. Spend the window on a heavy counter." if in_counter_lane else "The boss overextends after the slam. Counter with a finishing sweep."),
		"color": Color(1.0, 0.94, 0.50, 1.0) if deep_lane else (Color(1.0, 0.92, 0.42, 1.0) if in_counter_lane else Color(0.58, 1.0, 0.86, 1.0)),
		"lane_width": 8.0 if deep_lane else (7.0 if in_counter_lane else 5.5),
		"burst_alpha": 0.54 if deep_lane else (0.46 if in_counter_lane else 0.34),
		"lane_quality": lane_quality,
	}


static func slam_counter_action_profile(level_index: int, phase_triggered: bool, in_counter_lane: bool, sweep_seal_charges: int, arc_charge: int, max_arc_charge: int, rune_cleave_ready: bool, sunder_ready: bool, crescent_ready: bool, lane_quality: String = "") -> Dictionary:
	var deep_phase := phase_triggered and level_index >= 3
	var deep_lane := in_counter_lane and lane_quality == "deep"
	var arc_ready := max_arc_charge > 0 and arc_charge >= max_arc_charge
	var action := "crescent"
	var label := "Crescent counter"
	var hint := "Sweep the exposed line."
	var color := Color(1.0, 0.90, 0.36, 1.0)
	var line_color := Color(1.0, 0.86, 0.34, 0.36)
	var pose_empowered := in_counter_lane or sweep_seal_charges > 0
	var line_width := 6.0 if in_counter_lane else 4.8
	if deep_lane and rune_cleave_ready:
		action = "rune_cleave"
		label = "Deep rune counter"
		hint = "Use the full safe lane to cut through the recovery seals."
		color = Color(1.0, 0.72, 0.28, 1.0)
		line_color = Color(1.0, 0.42, 0.18, 0.46)
		pose_empowered = true
		line_width = 7.8
	elif arc_ready:
		action = "crescent"
		label = "Arc counter"
		hint = "Spend the charged arc while the boss is open."
		color = Color(1.0, 0.94, 0.52, 1.0)
		line_color = Color(1.0, 0.92, 0.48, 0.44)
		pose_empowered = true
		line_width = 7.2
	elif deep_phase and rune_cleave_ready:
		action = "rune_cleave"
		label = "Rune cleave"
		hint = "Cut through the phase seals and the recovery window."
		color = Color(1.0, 0.64, 0.26, 1.0)
		line_color = Color(1.0, 0.34, 0.18, 0.42)
		pose_empowered = true
		line_width = 7.0
	elif in_counter_lane and sunder_ready:
		action = "sunder"
		label = "Sunder counter"
		hint = "Split the boss stance from the safe lane."
		color = Color(1.0, 0.58, 0.22, 1.0)
		line_color = Color(1.0, 0.44, 0.18, 0.40)
		pose_empowered = true
		line_width = 7.0
	elif sweep_seal_charges > 0 or crescent_ready:
		action = "crescent"
		label = "Seal crescent" if sweep_seal_charges > 0 else "Crescent counter"
		hint = "Use the opened lane before the boss recovers."
		color = Color(1.0, 0.92, 0.46, 1.0) if sweep_seal_charges > 0 else color
		line_color = Color(1.0, 0.90, 0.42, 0.40)
		pose_empowered = true
	elif in_counter_lane:
		action = "riposte"
		label = "Riposte lane"
		hint = "Hold the line and answer with a quick riposte."
		color = Color(0.62, 1.0, 0.94, 1.0)
		line_color = Color(0.62, 1.0, 0.94, 0.36)
		pose_empowered = true
	return {
		"action": action,
		"label": label,
		"hint": hint,
		"color": color,
		"line_color": line_color,
		"pose_empowered": pose_empowered,
		"line_width": line_width,
		"show_lane_cross": in_counter_lane,
		"lane_quality": lane_quality,
	}


static func route_chalk_counter_profile(level_index: int, phase_triggered: bool, has_slam_windup: bool, distance: int, radius: int, in_counter_lane: bool, lane_quality: String = "") -> Dictionary:
	if not phase_triggered and not has_slam_windup:
		return {}
	if distance > radius + (1 if has_slam_windup else 0):
		return {}
	var deep_phase := phase_triggered and level_index >= 3
	var deep_lane := in_counter_lane and lane_quality == "deep"
	return {
		"interrupt": has_slam_windup,
		"move_cooldown": 1.08 if deep_lane and has_slam_windup else (0.98 if has_slam_windup else (0.82 if deep_lane else 0.72)),
		"attack_cooldown": 1.28 if deep_lane and has_slam_windup else (1.16 if has_slam_windup else (0.96 if deep_lane else 0.86)),
		"guard_refund": 0.50 if deep_lane and has_slam_windup else (0.42 if has_slam_windup else (0.34 if deep_lane else 0.26)),
		"focus_refund": 0.46 if deep_lane and has_slam_windup else (0.36 if has_slam_windup else (0.28 if deep_lane else 0.18)),
		"crescent_refund": 0.44 if deep_lane else (0.34 if has_slam_windup or in_counter_lane else 0.16),
		"sunder_refund": 0.32 if deep_lane else (0.24 if in_counter_lane else 0.0),
		"rune_cleave_refund": 0.42 if deep_phase and deep_lane and has_slam_windup else (0.30 if deep_phase and has_slam_windup else 0.0),
		"arc": 1 if deep_phase or in_counter_lane else 0,
		"edge": 1 if has_slam_windup or in_counter_lane else 0,
		"momentum": 2 if deep_lane else 1,
		"line_color": Color(1.0, 0.92, 0.46, 0.48) if deep_lane else (Color(1.0, 0.88, 0.34, 0.42) if has_slam_windup else Color(0.62, 1.0, 0.86, 0.32)),
		"burst_color": Color(1.0, 0.84, 0.30, 0.42) if deep_lane else (Color(1.0, 0.78, 0.28, 0.34) if has_slam_windup else Color(0.62, 1.0, 0.86, 0.24)),
		"text_color": Color(1.0, 0.94, 0.52, 1.0) if deep_lane else (Color(1.0, 0.90, 0.42, 1.0) if has_slam_windup else Color(0.68, 1.0, 0.90, 1.0)),
		"lane_width": 8.0 if deep_lane else (7.2 if has_slam_windup or in_counter_lane else 5.4),
		"label": "Deep lane chalked" if deep_lane and has_slam_windup else ("Deep counter lane" if deep_lane else ("Slam chalked" if has_slam_windup else ("Counter lane set" if in_counter_lane else "Boss route set"))),
		"log": "Route Chalk locks the deep counter lane and cracks the slam timing open." if deep_lane and has_slam_windup else ("Route Chalk breaks the slam line and leaves a counter lane open." if has_slam_windup else "Route Chalk marks the boss lanes before the next slam."),
		"lane_quality": lane_quality,
		"deep_lane": deep_lane,
	}


static func slam_visual_profile(level_index: int, phase_triggered: bool) -> Dictionary:
	var deep_phase := phase_triggered and level_index >= 3
	if deep_phase:
		return {
			"marker_color": Color(1.0, 0.30, 0.14, 0.42),
			"enemy_flash": Color(1.0, 0.48, 0.20, 1.0),
			"text_color": Color(1.0, 0.68, 0.28, 1.0),
			"label": "Deep slam",
			"impact_label": "Deep break",
			"windup_log": " raises a deep slam. Read the safe lanes before the floor breaks.",
			"impact_log": "breaks the arena with a deep slam.",
			"center_burst": Color(1.0, 0.30, 0.14, 0.44),
			"warning_cell": Color(1.0, 0.28, 0.12, 1.0),
			"warning_ring": Color(1.0, 0.18, 0.12, 0.34),
			"warning_direct": Color(1.0, 0.58, 0.20, 0.48),
			"warning_cross": Color(1.0, 0.34, 0.14, 0.44),
			"warning_width": 8.0,
			"warning_direct_width": 10.5,
			"safe_lane_color": Color(0.62, 1.0, 0.86, 1.0),
			"safe_lane_label": "Counter lane",
			"show_safe_lane_labels": true,
			"safe_lane_width": 5.5,
			"safe_lane_burst": Color(0.62, 1.0, 0.86, 0.18),
			"shock_line": Color(1.0, 0.34, 0.18, 0.36),
			"shock_burst": Color(1.0, 0.28, 0.16, 0.28),
			"shock_width": 11.0,
			"impact_burst": Color(1.0, 0.25, 0.14, 0.74),
			"crack_label": "Cracked",
			"crack_color": Color(1.0, 0.48, 0.22, 1.0),
			"pulse_color": Color(1.0, 0.30, 0.14, 1.0),
			"pulse_accent": Color(0.62, 1.0, 0.86, 1.0),
			"pulse_count": 4,
			"pulse_alpha": 0.18,
			"pulse_lane_echo": true,
			"warning_echo_marks": [
				_slam_echo_mark(Vector2(-46, -7), Vector2(92, 5), Color(1.0, 0.30, 0.14, 1.0), 0.18, -0.18),
				_slam_echo_mark(Vector2(-46, 2), Vector2(92, 5), Color(1.0, 0.58, 0.20, 1.0), 0.13, 0.18),
				_slam_echo_mark(Vector2(-4, -46), Vector2(8, 92), Color(0.62, 1.0, 0.86, 1.0), 0.08),
			],
			"impact_echo_marks": [
				_slam_echo_mark(Vector2(-54, -8), Vector2(108, 7), Color(1.0, 0.24, 0.12, 1.0), 0.24, -0.24),
				_slam_echo_mark(Vector2(-54, 5), Vector2(108, 6), Color(1.0, 0.72, 0.24, 1.0), 0.16, 0.24),
				_slam_echo_mark(Vector2(-5, -54), Vector2(10, 108), Color(1.0, 0.34, 0.18, 1.0), 0.12),
			],
		}
	return {
		"marker_color": Color(1.0, 0.24, 0.12, 0.34),
		"enemy_flash": Color(1.0, 0.34, 0.18, 1.0),
		"text_color": Color(1.0, 0.42, 0.20, 1.0),
		"label": "Slam",
		"impact_label": "Crack",
		"windup_log": " raises a slam. Step outside the crack radius or hold a safe lane.",
		"impact_log": "slams the floor and sends cracks outward.",
		"center_burst": Color(1.0, 0.24, 0.12, 0.36),
		"warning_cell": Color(1.0, 0.25, 0.12, 1.0),
		"warning_ring": Color(1.0, 0.18, 0.12, 0.26),
		"warning_direct": Color(1.0, 0.18, 0.12, 0.42),
		"warning_cross": Color(1.0, 0.28, 0.14, 0.38),
		"warning_width": 7.0,
		"warning_direct_width": 9.0,
		"safe_lane_color": Color(0.58, 1.0, 0.86, 1.0),
		"safe_lane_label": "Safe lane",
		"show_safe_lane_labels": true,
		"safe_lane_width": 4.0,
		"safe_lane_burst": Color(0.58, 1.0, 0.86, 0.14),
		"shock_line": Color(1.0, 0.34, 0.18, 0.30),
		"shock_burst": Color(1.0, 0.28, 0.16, 0.22),
		"shock_width": 10.0,
		"impact_burst": Color(1.0, 0.25, 0.14, 0.70),
		"crack_label": "Cracked",
		"crack_color": Color(1.0, 0.42, 0.20, 1.0),
		"pulse_color": Color(1.0, 0.34, 0.18, 1.0),
		"pulse_accent": Color(0.58, 1.0, 0.86, 1.0),
		"pulse_count": 3,
		"pulse_alpha": 0.14,
		"pulse_lane_echo": true,
		"warning_echo_marks": [
			_slam_echo_mark(Vector2(-40, -6), Vector2(80, 4), Color(1.0, 0.24, 0.12, 1.0), 0.14, -0.16),
			_slam_echo_mark(Vector2(-40, 4), Vector2(80, 4), Color(1.0, 0.58, 0.20, 1.0), 0.10, 0.16),
			_slam_echo_mark(Vector2(-3, -38), Vector2(6, 76), Color(0.58, 1.0, 0.86, 1.0), 0.06),
		],
		"impact_echo_marks": [
			_slam_echo_mark(Vector2(-46, -7), Vector2(92, 6), Color(1.0, 0.24, 0.12, 1.0), 0.20, -0.22),
			_slam_echo_mark(Vector2(-46, 5), Vector2(92, 5), Color(1.0, 0.70, 0.24, 1.0), 0.13, 0.22),
			_slam_echo_mark(Vector2(-4, -46), Vector2(8, 92), Color(1.0, 0.34, 0.18, 1.0), 0.09),
		],
	}


static func _slam_echo_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func phase_intro_profile(level_index: int, rune_count: int) -> Dictionary:
	var seal_pressure := rune_count > 0
	return {
		"label": "Read the lanes" if seal_pressure else "Phase shift",
		"rune_count": rune_count,
		"guard_time": 0.22 + float(mini(rune_count, 2)) * 0.06,
		"focus_refund": 0.22 if seal_pressure else 0.12,
		"rune_cleave_refund": 0.36 if seal_pressure else 0.0,
		"arc": 1 if level_index >= 4 and seal_pressure else 0,
		"log": "Boss phase seals light the arena. Watch safe lanes, then counter the slam." if seal_pressure else "The boss changes rhythm. Watch for the slam lane.",
		"color": Color(1.0, 0.62, 0.28, 1.0) if seal_pressure else Color(1.0, 0.48, 0.24, 1.0),
		"pulse_color": Color(1.0, 0.34, 0.18, 1.0) if seal_pressure else Color(1.0, 0.48, 0.24, 1.0),
		"pulse_accent": Color(0.62, 1.0, 0.86, 1.0),
		"pulse_count": 5 if seal_pressure else 3,
		"pulse_alpha": 0.20 if seal_pressure else 0.14,
		"pulse_lane_echo": true,
	}


static func phase_pressure_visual_profile(level_index: int, phase_triggered: bool, hp_ratio: float, rune_count: int = 0, has_slam_windup: bool = false) -> Dictionary:
	var clamped_hp := clampf(hp_ratio, 0.0, 1.0)
	var deep_phase := phase_triggered and level_index >= 3
	var seal_pressure := rune_count > 0
	var low_hp := clamped_hp <= 0.32
	var critical_hp := clamped_hp <= 0.16
	var active := phase_triggered or has_slam_windup or low_hp
	if not active:
		return {}

	var color := Color(1.0, 0.48, 0.24, 1.0)
	var accent := Color(0.62, 1.0, 0.86, 1.0)
	var label := "Phase pressure"
	if deep_phase:
		color = Color(1.0, 0.34, 0.16, 1.0)
		accent = Color(1.0, 0.82, 0.30, 1.0)
		label = "Deep phase"
	if seal_pressure:
		accent = Color(0.64, 1.0, 0.88, 1.0)
		label = "Seal phase" if phase_triggered else "Seal pressure"
	if has_slam_windup:
		color = color.lerp(Color(1.0, 0.22, 0.12, 1.0), 0.42)
		label = "Slam pressure"
	if critical_hp:
		accent = Color(1.0, 0.92, 0.42, 1.0)
		label = "Last break"
	elif low_hp and phase_triggered:
		label = "Boss exposed"

	var intensity := 0.72
	if phase_triggered:
		intensity += 0.22
	if deep_phase:
		intensity += 0.18
	if seal_pressure:
		intensity += 0.12
	if has_slam_windup:
		intensity += 0.20
	if low_hp:
		intensity += 0.12
	if critical_hp:
		intensity += 0.12
	intensity = clampf(intensity, 0.55, 1.35)

	return {
		"active": active,
		"label": label,
		"color": color,
		"accent": accent,
		"danger_color": Color(color.r, color.g, color.b, 1.0),
		"danger_alpha": 0.15 + intensity * 0.10,
		"danger_width": 4.2 + intensity * 1.6,
		"safe_lane_color": Color(accent.r, accent.g, accent.b, 1.0),
		"safe_lane_label": "Counter lane" if deep_phase or seal_pressure else "Safe lane",
		"safe_lane_width": 4.0 + intensity * 1.2,
		"safe_lane_burst": Color(accent.r, accent.g, accent.b, 0.12 + intensity * 0.08),
		"pulse_color": color,
		"pulse_accent": accent,
		"pulse_count": 5 if deep_phase or seal_pressure else 4,
		"pulse_alpha": 0.13 + intensity * 0.045,
		"pulse_lane_echo": true,
		"floor_alpha": 0.06 + intensity * 0.035,
		"edge_alpha": 0.05 + intensity * 0.025,
		"body_marks": _phase_pressure_body_marks(color, accent, intensity, deep_phase, seal_pressure, has_slam_windup),
		"arena_marks": _phase_pressure_arena_marks(color, accent, intensity, deep_phase, seal_pressure, has_slam_windup),
	}


static func _phase_pressure_body_marks(color: Color, accent: Color, intensity: float, deep_phase: bool, seal_pressure: bool, has_slam_windup: bool) -> Array[Dictionary]:
	var marks: Array[Dictionary] = [
		_phase_pressure_mark(Vector2(-17, -14), Vector2(34, 4), color, 0.30 + intensity * 0.12, -0.18),
		_phase_pressure_mark(Vector2(-16, 13), Vector2(32, 4), accent, 0.24 + intensity * 0.10, 0.18),
	]
	if deep_phase:
		marks.append(_phase_pressure_mark(Vector2(-4, -19), Vector2(8, 38), color, 0.22 + intensity * 0.08))
	if seal_pressure:
		marks.append(_phase_pressure_mark(Vector2(-20, -3), Vector2(40, 3), accent, 0.20 + intensity * 0.08))
	if has_slam_windup:
		marks.append(_phase_pressure_mark(Vector2(-21, -9), Vector2(42, 5), color, 0.34 + intensity * 0.10, 0.30))
		marks.append(_phase_pressure_mark(Vector2(-21, 5), Vector2(42, 5), color, 0.26 + intensity * 0.08, -0.30))
	return marks


static func _phase_pressure_arena_marks(color: Color, accent: Color, intensity: float, deep_phase: bool, seal_pressure: bool, has_slam_windup: bool) -> Array[Dictionary]:
	var reach := 44.0 + intensity * 16.0
	var marks: Array[Dictionary] = [
		_phase_pressure_mark(Vector2(-reach, -5), Vector2(reach * 2.0, 5), color, 0.08 + intensity * 0.035, -0.10),
		_phase_pressure_mark(Vector2(-reach, 3), Vector2(reach * 2.0, 4), accent, 0.055 + intensity * 0.025, 0.10),
		_phase_pressure_mark(Vector2(-4, -reach), Vector2(8, reach * 2.0), color, 0.055 + intensity * 0.025),
	]
	if deep_phase or seal_pressure:
		marks.append(_phase_pressure_mark(Vector2(-reach * 0.65, -reach * 0.65), Vector2(reach * 1.3, 4), accent, 0.052 + intensity * 0.024, 0.72))
		marks.append(_phase_pressure_mark(Vector2(-reach * 0.65, reach * 0.65), Vector2(reach * 1.3, 4), accent, 0.048 + intensity * 0.022, -0.72))
	if has_slam_windup:
		marks.append(_phase_pressure_mark(Vector2(-reach * 0.75, -9), Vector2(reach * 1.5, 7), color, 0.10 + intensity * 0.045, -0.24))
	return marks


static func _phase_pressure_mark(offset: Vector2, size: Vector2, color: Color, alpha: float, rotation: float = 0.0) -> Dictionary:
	return {
		"offset": offset,
		"size": size,
		"color": color,
		"alpha": alpha,
		"rotation": rotation,
	}


static func counter_lane_profile(room: Rect2i, boss_cell: Vector2i, player_cell: Vector2i, is_floor_cell: Callable) -> Dictionary:
	for direction in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		var safe_cell := safe_lane_cell(room, boss_cell, direction, is_floor_cell)
		if safe_cell == INVALID_CELL:
			continue
		var offset := player_cell - boss_cell
		var distance := 0
		if direction.x != 0 and offset.y == 0 and offset.x * direction.x > 0:
			distance = abs(offset.x)
		elif direction.y != 0 and offset.x == 0 and offset.y * direction.y > 0:
			distance = abs(offset.y)
		else:
			continue
		if not room.has_point(player_cell) or not bool(is_floor_cell.call(player_cell)):
			continue
		if not _is_lane_path_open(room, boss_cell, direction, distance, is_floor_cell):
			continue
		var active := distance >= SAFE_LANE_MIN_DISTANCE
		var quality := ""
		if active:
			quality = "deep" if distance >= SAFE_LANE_MIN_DISTANCE + 2 or player_cell == safe_cell else "edge"
		return {
			"active": active,
			"near": distance > SLAM_RADIUS and distance < SAFE_LANE_MIN_DISTANCE,
			"quality": quality,
			"direction": direction,
			"safe_cell": safe_cell,
			"distance": distance,
		}
	return {
		"active": false,
		"near": false,
		"quality": "",
		"direction": Vector2i.ZERO,
		"safe_cell": INVALID_CELL,
		"distance": 0,
	}


static func manhattan_cells(room: Rect2i, center_cell: Vector2i, radius: int, is_floor_cell: Callable) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(center_cell.y - radius, center_cell.y + radius + 1):
		for x in range(center_cell.x - radius, center_cell.x + radius + 1):
			var cell := Vector2i(x, y)
			if cell == center_cell:
				continue
			if not room.has_point(cell) or not bool(is_floor_cell.call(cell)):
				continue
			if abs(cell.x - center_cell.x) + abs(cell.y - center_cell.y) <= radius:
				cells.append(cell)
	return cells


static func phase_danger_cells(room: Rect2i, boss_cell: Vector2i, is_floor_cell: Callable) -> Array[Vector2i]:
	return manhattan_cells(room, boss_cell, PHASE_DANGER_RADIUS, is_floor_cell)


static func phase_rune_candidates(room: Rect2i, boss_cell: Vector2i, is_floor_cell: Callable) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(room.position.y, room.position.y + room.size.y):
		for x in range(room.position.x, room.position.x + room.size.x):
			var cell := Vector2i(x, y)
			if not bool(is_floor_cell.call(cell)):
				continue
			var distance: int = abs(cell.x - boss_cell.x) + abs(cell.y - boss_cell.y)
			if distance < PHASE_RUNE_MIN_DISTANCE:
				continue
			if _is_room_edge_cell(room, cell) or distance >= SAFE_LANE_MIN_DISTANCE + 2:
				cells.append(cell)
	return cells


static func _is_room_edge_cell(room: Rect2i, cell: Vector2i) -> bool:
	return cell.x <= room.position.x + 1 or cell.y <= room.position.y + 1 or cell.x >= room.position.x + room.size.x - 2 or cell.y >= room.position.y + room.size.y - 2


static func _is_lane_path_open(room: Rect2i, boss_cell: Vector2i, direction: Vector2i, distance: int, is_floor_cell: Callable) -> bool:
	for step in range(1, distance + 1):
		var cell := boss_cell + direction * step
		if not room.has_point(cell) or not bool(is_floor_cell.call(cell)):
			return false
	return true


static func slam_cells(room: Rect2i, boss_cell: Vector2i, is_floor_cell: Callable) -> Array[Vector2i]:
	return manhattan_cells(room, boss_cell, SLAM_RADIUS, is_floor_cell)


static func safe_lane_cell(room: Rect2i, boss_cell: Vector2i, direction: Vector2i, is_floor_cell: Callable) -> Vector2i:
	var best_cell := INVALID_CELL
	for distance in range(1, 9):
		var candidate := boss_cell + direction * distance
		if not room.has_point(candidate) or not bool(is_floor_cell.call(candidate)):
			break
		best_cell = candidate
	if best_cell != INVALID_CELL and abs(best_cell.x - boss_cell.x) + abs(best_cell.y - boss_cell.y) >= SAFE_LANE_MIN_DISTANCE:
		return best_cell
	return INVALID_CELL
