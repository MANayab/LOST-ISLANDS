class_name PuzzleAnimationTiming
extends RefCounted

const DURATIONS := {
	"clear": 0.32,
	"special": 0.38,
	"gravity": 0.42,
	"refill": 0.32,
	"cascade": 0.28,
	"shuffle": 0.48
}
const REDUCED_SCALE := 0.25
const REDUCED_MAX_DURATION := 0.12

static func category_for(event_type: String) -> String:
	match event_type:
		"tile_cleared":
			return "clear"
		"special_created","special_triggered":
			return "special"
		"gravity":
			return "gravity"
		"refill":
			return "refill"
		"cascade_started","cascade_completed":
			return "cascade"
		"shuffle":
			return "shuffle"
	return event_type if DURATIONS.has(event_type) else ""

static func duration_for(event_type: String, reduced_motion: bool) -> float:
	var category := category_for(event_type)
	if category.is_empty():
		return 0.0
	var normal := float(DURATIONS[category])
	if not reduced_motion:
		return normal
	return minf(normal*REDUCED_SCALE,REDUCED_MAX_DURATION)

static func is_instant(event_type: String, reduced_motion: bool) -> bool:
	return reduced_motion and duration_for(event_type, true) <= 0.0
