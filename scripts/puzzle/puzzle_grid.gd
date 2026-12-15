class_name PuzzleGrid
extends RefCounted
const MIN_SIZE := 6
const MAX_SIZE := 9
const SPECIAL_NONE := 0
const SPECIAL_BURST := 1
const SPECIAL_BLOOM := 2
const SPECIAL_PRISM := 3
const SPECIAL_SPARK := 4
var rows: int
var columns: int
var cells: Array = []
func _init(row_count: int = 6, column_count: int = 6) -> void:
	rows = row_count
	columns = column_count
	if row_count < MIN_SIZE or row_count > MAX_SIZE or column_count < MIN_SIZE or column_count > MAX_SIZE:
		rows = 0
		columns = 0
	cells.resize(rows * columns)
	cells.fill(null)
func is_valid() -> bool:
	return rows >= MIN_SIZE and rows <= MAX_SIZE and columns >= MIN_SIZE and columns <= MAX_SIZE and cells.size() == rows * columns
func in_bounds(row: int, column: int) -> bool:
	return row >= 0 and row < rows and column >= 0 and column < columns
func index_of(row: int, column: int) -> int:
	return row * columns + column if in_bounds(row, column) else -1
func row_of(index: int) -> int:
	return int(index / columns) if index >= 0 and index < cells.size() else -1
func column_of(index: int) -> int:
	return index % columns if index >= 0 and index < cells.size() else -1
func get_tile(index: int) -> Dictionary:
	return {} if index < 0 or index >= cells.size() or cells[index] == null else cells[index].duplicate(true)
func set_tile(index: int, tile: Dictionary) -> bool:
	if index < 0 or index >= cells.size():
		return false
	cells[index] = tile.duplicate(true)
	return true
func clear_tile(index: int) -> bool:
	if index < 0 or index >= cells.size():
		return false
	cells[index] = null
	return true
func is_empty(index: int) -> bool:
	return index < 0 or index >= cells.size() or cells[index] == null
func clone() -> PuzzleGrid:
	var copy := PuzzleGrid.new(rows, columns)
	copy.cells = cells.duplicate(true)
	return copy
func neighbors8(index: int) -> Array[int]:
	var result: Array[int] = []
	if index < 0 or index >= cells.size():
		return result
	for dr in range(-1, 2):
		for dc in range(-1, 2):
			if dr == 0 and dc == 0:
				continue
			var neighbor := index_of(row_of(index) + dr, column_of(index) + dc)
			if neighbor >= 0:
				result.append(neighbor)
	return result
