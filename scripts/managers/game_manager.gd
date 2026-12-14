extends Node

enum State {
	BOOT,
	MENU,
	PLAYING,
	PAUSED
}

var state: State = State.BOOT
var current_profile: Dictionary = {}
var has_loaded_profile := false
var ad_service: AdService
var billing_service: BillingService

const ALLOWED_TRANSITIONS := {
	State.BOOT: [State.MENU],
	State.MENU: [State.PLAYING, State.BOOT],
	State.PLAYING: [State.PAUSED, State.MENU],
	State.PAUSED: [State.PLAYING, State.MENU]
}

func _ready() -> void:
	ad_service = NullAdService.new()
	billing_service = NullBillingService.new()

func transition_to(next_state: State) -> bool:
	if next_state == state:
		return true
	if not ALLOWED_TRANSITIONS.get(state, []).has(next_state):
		return false
	var previous := state
	state = next_state
	GameEventBus.publish_game_state_changed(previous, next_state)
	return true

func set_profile(profile: Dictionary) -> void:
	current_profile = profile.duplicate(true)
	has_loaded_profile = true
