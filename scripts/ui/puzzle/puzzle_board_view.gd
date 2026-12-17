class_name PuzzleBoardView
extends Control
signal chain_submitted(chain: Array)
const HIT := preload("res://scripts/ui/puzzle/grid_hit_test.gd")
const INPUT := preload("res://scripts/ui/puzzle/chain_input_state.gd")
const TIMING := preload("res://scripts/ui/puzzle/animation_timing.gd")
const COLORS := [Color("#38B7A5"),Color("#E6A23C"),Color("#648CE8"),Color("#D66FA7"),Color("#8FC65A"),Color("#A58BE8")]
const SYMBOLS := ["●","◆","▲","✦","⬟","✚"]
const SPECIALS := {1:"B",2:"✿",3:"✧",4:"⚡"}
var grid: PuzzleGrid
var input_state := INPUT.new()
var active_chain: Array[int] = []
var board_rect := Rect2()
var playing_back := false
var reduced_motion := false
var event_cells: Dictionary = {}
var event_color := Color.WHITE
func configure(value: PuzzleGrid, reduced: bool) -> void:
	grid=value
	reduced_motion=reduced
	queue_redraw()
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	focus_mode=Control.FOCUS_ALL
	resized.connect(queue_redraw)
func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		cancel_active_input()
func cancel_active_input() -> void:
	input_state.cancel()
	active_chain.clear()
	queue_redraw()
func effective_reduced_motion() -> bool:
	return bool(SettingsManager.settings.get("reduced_motion", reduced_motion))
func event_duration(kind: String) -> float:
	return TIMING.duration_for(kind, effective_reduced_motion())
func _draw() -> void:
	board_rect = Rect2()
	if grid == null or not grid.is_valid() or size.x <= 0.0 or size.y <= 0.0:
		return
	var side := minf(size.x / float(grid.columns), size.y / float(grid.rows))
	if side <= 0.0:
		return
	var board_size:=Vector2(side*grid.columns,side*grid.rows)
	board_rect=Rect2((size-board_size)*0.5,board_size)
	draw_rect(board_rect.grow(8),Color("#102B37"),true,true,14)
	var gap:=maxf(3,side*0.055)
	for index in range(grid.cells.size()):
		var cell:=Rect2(board_rect.position+Vector2(grid.column_of(index)*side,grid.row_of(index)*side),Vector2.ONE*side)
		var tile:=grid.get_tile(index)
		if tile.is_empty():
			draw_rect(cell.grow(-gap*0.5),Color("#183541"),true,true,8)
			continue
		var color:Color=COLORS[posmod(int(tile.get("kind",0)),COLORS.size())]
		var rect:=cell.grow(-gap*0.5)
		draw_rect(rect.grow(-2),color.darkened(0.22),true,true,9)
		draw_rect(rect.grow(-4),color,true,true,8)
		_draw_symbol(tile,rect.grow(-2))
		if active_chain.has(index): draw_rect(rect.grow(-1.5),Color("#FFF4B8"),false,true,4)
		if event_cells.has(index): draw_rect(rect.grow(-2),event_color,false,true,3)
	for i in range(1,active_chain.size()):
		draw_line(_center(active_chain[i-1],side),_center(active_chain[i],side),Color("#FFF4B8"),maxf(4,side*0.09),true)
func _draw_symbol(tile: Dictionary, rect: Rect2) -> void:
	var font:=ThemeDB.fallback_font
	var symbol: String = SYMBOLS[posmod(int(tile.get("kind",0)),SYMBOLS.size())]
	var fs:=int(rect.size.y*0.43)
	var ts:=font.get_string_size(symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,fs)
	draw_string(font,rect.position+(rect.size-ts)*0.5+Vector2(0,ts.y*0.78),symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#102B37"))
	var special:=int(tile.get("special",0))
	if special!=0:
		var p:=rect.position+Vector2(rect.size.x*0.12,rect.size.y*0.12)
		draw_circle(p,rect.size.y*0.14,Color("#142E3A"))
		draw_string(font,p+Vector2(-rect.size.y*0.07,rect.size.y*0.07),str(SPECIALS.get(special,"?")),HORIZONTAL_ALIGNMENT_LEFT,-1,int(rect.size.y*0.19),Color.WHITE)
func _center(index:int,side:float)->Vector2:
	return board_rect.position+Vector2((grid.column_of(index)+0.5)*side,(grid.row_of(index)+0.5)*side)
func _gui_input(event:InputEvent)->void:
	if playing_back or grid==null:return
	if event is InputEventScreenTouch:
		handle_screen_touch(event)
		accept_event()
	elif event is InputEventScreenDrag:
		_update(event.index,event.position);accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:_begin(0,event.position)
		else:_release(0)
		accept_event()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update(0,event.position);accept_event()
func handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.canceled:
		if input_state.owns_pointer(event.index):
			cancel_active_input()
		return
	if event.pressed:_begin(event.index,event.position)
	else:_release(event.index)
func _begin(pointer:int,point:Vector2)->void:
	var cell:=HIT.cell_at(point,board_rect,grid.rows,grid.columns)
	if input_state.begin(pointer,cell,grid):
		active_chain=input_state.chain();grab_focus();queue_redraw()
func _update(pointer:int,point:Vector2)->void:
	var cell:=HIT.cell_at(point,board_rect,grid.rows,grid.columns)
	if cell>=0 and input_state.add_cell(pointer,cell):
		active_chain=input_state.chain();queue_redraw()
func _release(pointer:int)->void:
	if not input_state.owns_pointer(pointer):return
	var submitted:=input_state.release(pointer)
	active_chain.clear();queue_redraw()
	if submitted.size()>=3:chain_submitted.emit(submitted)
func play_events(events:Array[Dictionary])->void:
	playing_back=true
	active_chain.clear()
	for event in events:
		var kind:=str(event.get("type",""))
		var data:Dictionary=event.get("data",{})
		event_cells.clear();event_color=Color.WHITE
		match kind:
			"tile_cleared":event_cells[int(data.get("index",-1))]=true
			"special_created","special_triggered":
				event_cells[int(data.get("index",-1))]=true;event_color=Color("#FFD166")
			"gravity":
				for i in range(grid.cells.size()):event_cells[i]=true
				event_color=Color("#70D6FF")
			"refill":
				for tile in data.get("tiles",[]):event_cells[int(tile.get("index",-1))]=true
				event_color=Color("#A7E8A1")
			"shuffle":
				for i in range(grid.cells.size()):event_cells[i]=true
				event_color=Color("#C7B8FF")
			_:continue
		event_cells.erase(-1);queue_redraw()
		var duration:=event_duration(kind)
		if duration>0:await get_tree().create_timer(duration).timeout
	event_cells.clear();queue_redraw();playing_back=false
func is_playback_active()->bool:return playing_back
