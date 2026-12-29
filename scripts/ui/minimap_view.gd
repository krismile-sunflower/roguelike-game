extends Control

# Crisp 32-color dark-fantasy pixel minimap palette
const COL_BACKING := Color("#0d0b16")
const COL_FLOOR := Color("#252238")
const COL_ROOM := Color("#3a3654")
const COL_BORDER := Color("#6a668c")
const COL_PLAYER := Color("#38b764")
const COL_PLAYER_RIM := Color("#fff6c9")
const COL_ENEMY := Color("#e43b44")
const COL_ENEMY_ELITE := Color("#f47e1b")
const COL_ENEMY_BOSS := Color("#a864fd")
const COL_EXIT_OPEN := Color("#ffe787")
const COL_EXIT_CLOSED := Color("#6a668c")
const COL_CHEST := Color("#f4b41b")
const COL_FOUNTAIN := Color("#2ce8f5")
const COL_TRAP := Color("#e43b44")
const COL_HAZARD := Color("#f47e1b")
const COL_ITEM := Color("#a7f070")

var _snapshot: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func update_snapshot(snapshot: Dictionary) -> void:
	_snapshot = snapshot
	queue_redraw()


func _draw() -> void:
	var w := floorf(size.x)
	var h := floorf(size.y)
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), COL_BACKING, true)
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), COL_BORDER, false, 1.0)

	if _snapshot.is_empty():
		return

	var grid_w := maxi(int(_snapshot.get("grid_width", 30)), 1)
	var grid_h := maxi(int(_snapshot.get("grid_height", 18)), 1)
	var tile_px := minf((w - 8.0) / float(grid_w), (h - 8.0) / float(grid_h))
	tile_px = maxf(floorf(tile_px), 3.0)
	var map_px := Vector2(float(grid_w) * tile_px, float(grid_h) * tile_px)
	var offset := Vector2(floorf((w - map_px.x) * 0.5), floorf((h - map_px.y) * 0.5))

	# Recessed dungeon silhouette backing
	draw_rect(Rect2(offset - Vector2(1.0, 1.0), map_px + Vector2(2.0, 2.0)), COL_BACKING, true)

	var floors: Array = _snapshot.get("floors", [])
	for raw_cell in floors:
		var cell: Vector2i = raw_cell
		_draw_cell(cell, COL_FLOOR, tile_px, offset, 0)

	var rooms: Array = _snapshot.get("rooms", [])
	for raw_room in rooms:
		var room: Dictionary = raw_room
		var center: Vector2i = room.get("center", Vector2i.ZERO)
		var r_col := COL_ROOM
		if bool(room.get("cleared", false)):
			r_col = Color("#1f5940")
		_draw_cell(center, r_col, tile_px, offset, 0)

	var traps: Array = _snapshot.get("traps", [])
	for raw_cell in traps:
		_draw_cell(raw_cell, COL_TRAP, tile_px, offset, 0)

	var hazards: Array = _snapshot.get("hazards", [])
	for raw_h in hazards:
		var h_entry: Dictionary = raw_h
		_draw_cell(h_entry.get("cell", Vector2i.ZERO), h_entry.get("color", COL_HAZARD), tile_px, offset, 0)

	var chests: Array = _snapshot.get("chests", [])
	for raw_cell in chests:
		_draw_cell(raw_cell, COL_CHEST, tile_px, offset, 0)

	var fountains: Array = _snapshot.get("fountains", [])
	for raw_cell in fountains:
		_draw_cell(raw_cell, COL_FOUNTAIN, tile_px, offset, 0)

	var interactables: Array = _snapshot.get("interactables", [])
	for raw_inter in interactables:
		var inter: Dictionary = raw_inter
		_draw_cell(inter.get("cell", Vector2i.ZERO), inter.get("color", COL_EXIT_OPEN), tile_px, offset, 0)

	var items: Array = _snapshot.get("items", [])
	for raw_item in items:
		var item: Dictionary = raw_item
		_draw_cell(item.get("cell", Vector2i.ZERO), item.get("color", COL_ITEM), tile_px, offset, 0)

	var exit_cell: Vector2i = _snapshot.get("exit_cell", Vector2i(-1, -1))
	if exit_cell.x >= 0:
		var exit_open := bool(_snapshot.get("exit_open", false))
		var exit_col := COL_EXIT_OPEN if exit_open else COL_EXIT_CLOSED
		_draw_cell(exit_cell, exit_col, tile_px, offset, 1 if exit_open else 0)
		if exit_open:
			var ex_rect := _cell_rect(exit_cell, tile_px, offset, 1)
			draw_rect(ex_rect, COL_PLAYER_RIM, false, 1.0)

	var enemies: Array = _snapshot.get("enemies", [])
	for raw_enemy in enemies:
		var en: Dictionary = raw_enemy
		var cell: Vector2i = en.get("cell", Vector2i.ZERO)
		var is_boss := bool(en.get("is_boss", false))
		var is_elite := bool(en.get("is_elite", false))
		var has_intent := bool(en.get("has_intent", false))
		var en_col := COL_ENEMY
		var pad := 0
		if is_boss:
			en_col = COL_ENEMY_BOSS
			pad = 1
		elif is_elite:
			en_col = COL_ENEMY_ELITE
			pad = 1
		_draw_cell(cell, en_col, tile_px, offset, pad)
		if is_boss or is_elite or has_intent:
			var ring_col := COL_EXIT_OPEN if has_intent else COL_CHEST
			draw_rect(_cell_rect(cell, tile_px, offset, pad), ring_col, false, 1.0)

	var player_cell: Vector2i = _snapshot.get("player_cell", Vector2i(-1, -1))
	if player_cell.x >= 0:
		_draw_cell(player_cell, COL_PLAYER, tile_px, offset, 1)
		draw_rect(_cell_rect(player_cell, tile_px, offset, 1), COL_PLAYER_RIM, false, 1.0)
		var facing: Vector2i = _snapshot.get("player_facing", Vector2i.RIGHT)
		if facing != Vector2i.ZERO:
			var center_px := Vector2(
				floorf(offset.x + (float(player_cell.x) + 0.5) * tile_px),
				floorf(offset.y + (float(player_cell.y) + 0.5) * tile_px)
			)
			var tip_px := center_px + Vector2(float(facing.x), float(facing.y)) * floorf(maxf(tile_px * 0.75, 2.0))
			draw_line(center_px, tip_px, COL_EXIT_OPEN, 1.0)


func _cell_rect(cell: Vector2i, tile_px: float, offset: Vector2, expand_px: int) -> Rect2:
	var pad := float(expand_px)
	return Rect2(
		floorf(offset.x + float(cell.x) * tile_px - pad),
		floorf(offset.y + float(cell.y) * tile_px - pad),
		floorf(tile_px + pad * 2.0),
		floorf(tile_px + pad * 2.0)
	)


func _draw_cell(cell: Vector2i, color: Color, tile_px: float, offset: Vector2, expand_px: int) -> void:
	draw_rect(_cell_rect(cell, tile_px, offset, expand_px), color, true)
