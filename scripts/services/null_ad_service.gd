extends AdService
class_name NullAdService

# Development/offline adapter. It never displays ads or grants rewards.
func is_rewarded_ad_available() -> bool:
	return false

func show_rewarded_ad(_placement_id: String) -> void:
	push_warning("NullAdService: unavailable in development/offline mode.")
