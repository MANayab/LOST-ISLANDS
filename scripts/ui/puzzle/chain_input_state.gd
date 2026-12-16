class_name PuzzleChainInputState
extends RefCounted

var _grid: PuzzleGrid
var _chain: Array[int] = []
var _pointer_id := -1

func begin(pointer_id: int, cell_index: int, grid: PuzzleGrid) -> bool:
	if _pointer_id != -1 or grid == null or not grid.is_valid():
		return false
	if cell_index < 0 or cell_index >= grid.cells.size() or grid.is_empty(cell_index):
		return false
	_grid = grid
	_pointer_id = pointer_id
	_chain = [cell_index]
	return true

func add_cell(pointer_id: int, cell_index: int) -> bool:
	if not owns_pointer(pointer_id) or _grid == null:
		return false
	if cell_index < 0 or cell_index >= _grid.cells.size() or _grid.is_empty(cell_index):
		return false
	if _chain.size() >= 2 and cell_index == _chain[_chain.size() - 2]:
		_chain.pop_back()
		return true
	if _chain.has(cell_index) or _chain.is_empty():
		return false
	if not _grid.neighbors8(_chain.back()).has(cell_index):
		return false
	_chain.append(cell_index)
	return true

func owns_pointer(pointer_id: int) -> bool:
	return _pointer_id != -1 and pointer_id == _pointer_id

func chain() -> Array[int]:
	return _chain.duplicate()

func is_active() -> bool:
	return _pointer_id != -1

func release(pointer_id: int) -> Array[int]:
	if not owns_pointer(pointer_id):
		return []
	var result: Array[int] = []
	if _chain.size() >= 3 and ChainValidator.validate(_grid, _chain).valid:
		result = _chain.duplicate()
	cancel(pointer_id)
	return result

func cancel(pointer_id: int = -1) -> bool:
	if _pointer_id == -1 or (pointer_id != -1 and pointer_id != _pointer_id):
		return false
	_pointer_id = -1
	_chain.clear()
	_grid = null
	return true
