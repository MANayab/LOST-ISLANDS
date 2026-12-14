extends RefCounted
class_name ServiceAdapters

# Safe development/offline adapters. No third-party SDKs are integrated in Phase 1.
class AdService:
	extends RefCounted
	func is_rewarded_ad_available() -> bool:
		return false
	func show_rewarded_ad(_placement_id: String) -> void:
		push_warning("Ad service interface only; no ad provider is configured.")

class NullAdService:
	extends AdService
	func show_rewarded_ad(_placement_id: String) -> void:
		push_warning("NullAdService: unavailable in development/offline mode.")

class BillingService:
	extends RefCounted
	func is_available() -> bool:
		return false
	func purchase(_product_id: String) -> void:
		push_warning("Billing service interface only; no billing provider is configured.")

class NullBillingService:
	extends BillingService
	func purchase(_product_id: String) -> void:
		push_warning("NullBillingService: unavailable in development/offline mode.")
