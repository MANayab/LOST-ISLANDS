extends Node

var current_profile: Dictionary = {}
var has_loaded_profile := false
var ad_service: AdService
var billing_service: BillingService

func _ready() -> void:
	ad_service = NullAdService.new()
	billing_service = NullBillingService.new()

func set_profile(profile: Dictionary) -> void:
	current_profile = profile.duplicate(true)
	has_loaded_profile = true
