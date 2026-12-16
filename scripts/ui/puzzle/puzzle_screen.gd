extends Control
const LEVEL_PATH:="res://data/levels/level_001.json"
const BOARD_SCRIPT:=preload("res://scripts/ui/puzzle/puzzle_board_view.gd")
var engine:PuzzleEngine
var board_view:PuzzleBoardView
func _ready()->void:
	var file:=FileAccess.open(LEVEL_PATH,FileAccess.READ)
	if file==null:return
	var parsed=JSON.parse_string(file.get_as_text())
	if typeof(parsed)!=TYPE_DICTIONARY:return
	engine=PuzzleEngine.new(parsed)
	if not engine.is_ready():return
	board_view=BOARD_SCRIPT.new()
	board_view.name="PuzzleBoard"
	board_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_view.offset_left=18
	board_view.offset_top=110
	board_view.offset_right=-18
	board_view.offset_bottom=-110
	board_view.chain_submitted.connect(_on_chain_submitted)
	add_child(board_view)
	board_view.configure(engine.grid,bool(SettingsManager.settings.get("reduced_motion",false)))
func _on_chain_submitted(chain:Array)->void:
	if engine==null or board_view==null or board_view.is_playback_active():return
	var result:=engine.submit_chain(chain)
	if not bool(result.get("accepted",false)):return
	var events:Array[Dictionary]=result.get("events",[])
	board_view.configure(engine.grid,bool(SettingsManager.settings.get("reduced_motion",false)))
	await board_view.play_events(events)
func close_back_modal()->void:
	pass
