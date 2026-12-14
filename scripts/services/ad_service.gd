extends RefCounted
class_name AdService

func is_rewarded_ad_available() -> bool:
	return false

func show_rewarded_ad(_placement_id: String) -> void:
	push_warning("AdService interface only; no provider is configured.")
