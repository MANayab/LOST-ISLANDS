extends BillingService
class_name NullBillingService

# Development/offline adapter. It never initiates a purchase.
func is_available() -> bool:
	return false

func purchase(_product_id: String) -> void:
	push_warning("NullBillingService: unavailable in development/offline mode.")
