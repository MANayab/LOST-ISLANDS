extends Node

var consent_granted := false

func track_event(_event_name: String, _properties: Dictionary = {}) -> bool:
	if not consent_granted:
		return false
	# Phase 2C-2 deliberately has no analytics provider or event persistence.
	return false
