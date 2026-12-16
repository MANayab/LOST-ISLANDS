class_name PuzzleAnimationTiming
extends RefCounted

const DURATIONS := {
	"clear": 0.16,
	"special": 0.24,
	"gravity": 0.22,
	"refill": 0.14,
	"cascade": 0.12,
	"shuffle": 0.28
}
const REDUCED_SCALE := 0.2

static func duration_for(event_type: String, reduced_motion: bool) -> float:
	var normal := float(DURATIONS.get(event_type, 0.0))
	return normal * REDUCED_SCALE if reduced_motion else normal

static func is_instant(event_type: String, reduced_motion: bool) -> bool:
	return reduced_motion and duration_for(event_type, true) <= 0.0
