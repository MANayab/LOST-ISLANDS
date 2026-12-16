class_name PuzzleGridHitTest
extends RefCounted

static func cell_at(point: Vector2, board_rect: Rect2, rows: int, columns: int, inner_inset_ratio: float = 0.12) -> int:
	if rows <= 0 or columns <= 0 or not board_rect.has_point(point):
		return -1
	var cell_size := Vector2(board_rect.size.x / columns, board_rect.size.y / rows)
	if cell_size.x <= 0.0 or cell_size.y <= 0.0:
		return -1
	var local := point - board_rect.position
	var column := clampi(int(floor(local.x / cell_size.x)), 0, columns - 1)
	var row := clampi(int(floor(local.y / cell_size.y)), 0, rows - 1)
	var cell_origin := board_rect.position + Vector2(column * cell_size.x, row * cell_size.y)
	var inset := Vector2(cell_size.x * clampf(inner_inset_ratio, 0.0, 0.45), cell_size.y * clampf(inner_inset_ratio, 0.0, 0.45))
	var inner := Rect2(cell_origin + inset, cell_size - inset * 2.0)
	if not inner.has_point(point):
		return -1
	return row * columns + column
