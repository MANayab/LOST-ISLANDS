extends RefCounted
class_name BillingService

func is_available() -> bool:
	return false

func purchase(_product_id: String) -> void:
	push_warning("BillingService interface only; no provider is configured.")
