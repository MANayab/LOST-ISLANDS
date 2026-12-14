class_name BackButtonPolicy
extends RefCounted

const IGNORE := "ignore"
const CONFIRM_QUIT := "confirm_quit"
const POP_SCREEN := "pop_screen"
const CLOSE_MODAL := "close_modal"

static func route(screen_id: String, stack_depth: int, modal_open: bool) -> String:
	if screen_id == "boot":
		return IGNORE
	if modal_open:
		return CLOSE_MODAL
	if stack_depth > 1:
		return POP_SCREEN
	if screen_id == "main_menu":
		return CONFIRM_QUIT
	return IGNORE
