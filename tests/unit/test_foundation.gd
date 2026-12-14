extends GdUnitTestSuite

func before_test() -> void:
	for path in ["user://save.json", "user://save.bak", "user://save.tmp", "user://save.corrupt.json", "user://save.backup.corrupt.json", "user://settings.cfg"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var temp_directory := ProjectSettings.globalize_path("user://save.tmp")
	if DirAccess.dir_exists_absolute(temp_directory):
		DirAccess.remove_absolute(temp_directory)
	SaveManager.current_data = {}
	SaveManager.revision = 0
	SaveManager.main_save_invalid = false
	SaveManager.main_save_preserved = false
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.profile_loaded = false
	SaveManager._autosave_pending = false
	SaveManager._autosave_deadline_msec = 0
	SaveManager._autosave_clock_override = Callable()
	SettingsManager.load_settings()

func test_save_load_round_trip() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.current_data.economy.balances.heartlight = 12
	SaveManager.current_data.legacy_phase1 = {"inventory": ["mossling"], "progress": {"verdant": 1}}
	assert_bool(SaveManager.save_game()).is_true()
	var loaded := SaveManager.load_game()
	assert_int(int(loaded.economy.balances.heartlight)).is_equal(12)
	assert_array(loaded.legacy_phase1.inventory).contains("mossling")

func test_corrupt_main_falls_back_to_backup() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.current_data.economy.balances.heartlight = 4
	assert_bool(SaveManager.save_game()).is_true()
	SaveManager.current_data.economy.balances.heartlight = 9
	assert_bool(SaveManager.save_game()).is_true()
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string("{corrupt")
	file.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(4)
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()

func test_both_corrupt_create_fresh_profile_and_preserve_main() -> void:
	var main := FileAccess.open("user://save.json", FileAccess.WRITE)
	main.store_string("broken-main")
	main.close()
	var backup := FileAccess.open("user://save.bak", FileAccess.WRITE)
	backup.store_string("broken-backup")
	backup.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(0)
	assert_bool(FileAccess.file_exists("user://save.backup.corrupt.json")).is_true()
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()
	var preserved := FileAccess.open("user://save.corrupt.json", FileAccess.READ)
	assert_str(preserved.get_as_text()).is_equal("broken-main")
	preserved.close()

func test_migration_v0_to_v2() -> void:
	var migrated: Dictionary = SaveSchema.migrate_payload({"schema_version": 0, "revision": 3, "checksum": "legacy", "data": {"heartlight": 7}})
	assert_int(migrated.schema_version).is_equal(2)
	assert_int(int(migrated.data.economy.balances.heartlight)).is_equal(7)
	assert_int(int(migrated.data.legacy_phase1.heartlight)).is_equal(7)

func test_settings_defaults_are_loaded_without_config() -> void:
	SettingsManager.load_settings()
	assert_float(SettingsManager.settings.master_volume).is_equal(1.0)
	assert_float(SettingsManager.settings.music_volume).is_equal_approx(0.8, 0.001)
	assert_float(SettingsManager.settings.sfx_volume).is_equal(1.0)
	assert_bool(SettingsManager.settings.muted).is_false()
	assert_str(SettingsManager.settings.graphics_profile).is_equal("Medium")
	assert_bool(SettingsManager.settings.reduced_motion).is_false()
	assert_bool(SettingsManager.settings.screen_shake).is_true()
	assert_bool(SettingsManager.settings.haptics).is_true()
	assert_str(SettingsManager.settings.text_scale).is_equal("Medium")
	assert_bool(SettingsManager.settings.colour_blind_symbols).is_false()
	assert_str(SettingsManager.settings.language).is_equal("English")

func test_corrupt_settings_config_falls_back_to_defaults() -> void:
	var file := FileAccess.open("user://settings.cfg", FileAccess.WRITE)
	file.store_string("[settings\ninvalid")
	file.close()
	SettingsManager.load_settings()
	assert_float(SettingsManager.settings.master_volume).is_equal(1.0)
	assert_str(SettingsManager.settings.graphics_profile).is_equal("Medium")
	assert_bool(SettingsManager.settings.reduced_motion).is_false()
	assert_float(get_viewport().scaling_3d_scale).is_equal_approx(0.85, 0.001)
	assert_int(get_viewport().msaa_3d).is_equal(Viewport.MSAA_2X)

func test_settings_persistence() -> void:
	assert_bool(SettingsManager.set_setting("master_volume", 0.35)).is_true()
	assert_bool(SettingsManager.set_setting("graphics_profile", "High")).is_true()
	assert_bool(SettingsManager.set_setting("reduced_motion", true)).is_true()
	assert_bool(SettingsManager.set_setting("screen_shake", false)).is_true()
	assert_bool(SettingsManager.set_setting("haptics", false)).is_true()
	assert_bool(SettingsManager.set_setting("text_scale", "Large")).is_true()
	assert_bool(SettingsManager.set_setting("colour_blind_symbols", true)).is_true()
	SettingsManager.settings = SettingsManager.DEFAULT_SETTINGS.duplicate(true)
	SettingsManager.load_settings()
	assert_float(SettingsManager.settings.master_volume).is_equal_approx(0.35, 0.001)
	assert_str(SettingsManager.settings.graphics_profile).is_equal("High")
	assert_bool(SettingsManager.settings.reduced_motion).is_true()
	assert_bool(SettingsManager.settings.screen_shake).is_false()
	assert_bool(SettingsManager.settings.haptics).is_false()
	assert_str(SettingsManager.settings.text_scale).is_equal("Large")
	assert_bool(SettingsManager.settings.colour_blind_symbols).is_true()

func test_settings_reject_unknown_values_and_clamp_volume() -> void:
	assert_bool(SettingsManager.set_setting("master_volume", 1.5)).is_true()
	assert_float(SettingsManager.settings.master_volume).is_equal(1.0)
	assert_bool(SettingsManager.set_setting("graphics_profile", "Ultra")).is_true()
	assert_str(SettingsManager.settings.graphics_profile).is_equal("Medium")
	assert_bool(SettingsManager.set_setting("not_a_setting", true)).is_false()

func test_settings_reset_restores_all_defaults() -> void:
	assert_bool(SettingsManager.set_setting("muted", true)).is_true()
	assert_bool(SettingsManager.set_setting("text_scale", "Large")).is_true()
	assert_bool(SettingsManager.reset_to_defaults()).is_true()
	assert_bool(SettingsManager.settings.muted).is_false()
	assert_str(SettingsManager.settings.text_scale).is_equal("Medium")

func test_audio_manager_creates_and_applies_named_buses() -> void:
	assert_bool(AudioServer.get_bus_index("Music") >= 0).is_true()
	assert_bool(AudioServer.get_bus_index("SFX") >= 0).is_true()
	SettingsManager.set_setting("music_volume", 0.5)
	SettingsManager.set_setting("sfx_volume", 0.25)
	assert_float(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))).is_equal_approx(linear_to_db(0.5), 0.01)
	assert_float(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))).is_equal_approx(linear_to_db(0.25), 0.01)
	SettingsManager.set_setting("muted", true)
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master"))).is_true()
	SettingsManager.set_setting("muted", false)
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master"))).is_false()

func test_graphics_profile_applies_viewport_quality_mapping() -> void:
	SettingsManager.set_setting("graphics_profile", "Low")
	assert_float(get_viewport().scaling_3d_scale).is_equal_approx(0.67, 0.001)
	assert_int(get_viewport().msaa_3d).is_equal(Viewport.MSAA_DISABLED)
	SettingsManager.set_setting("graphics_profile", "High")
	assert_float(get_viewport().scaling_3d_scale).is_equal_approx(1.0, 0.001)
	assert_int(get_viewport().msaa_3d).is_equal(Viewport.MSAA_4X)

func test_text_scale_updates_shared_theme() -> void:
	SettingsManager.set_setting("text_scale", "Large")
	assert_int(get_tree().root.theme.default_font_size).is_equal(22)
	assert_int(get_tree().root.theme.get_font_size("font_size", "Button")).is_equal(22)
	assert_int(get_tree().root.theme.get_font_size("font_size", "CheckButton")).is_equal(22)

func test_economy_transaction_is_idempotent() -> void:
	var first := EconomyManager.apply_transaction("txn-1", "quest:reward", {"heartlight": 10})
	var duplicate := EconomyManager.apply_transaction("txn-1", "quest:reward", {"heartlight": 10})
	assert_str(first.status).is_equal("ok")
	assert_str(duplicate.status).is_equal("duplicate")
	assert_int(EconomyManager.get_balance("heartlight")).is_equal(10)

func test_economy_rejects_spend_that_would_make_balance_negative() -> void:
	var result := EconomyManager.apply_transaction("txn-negative", "shop:purchase", {"heartlight": -1})
	assert_str(result.status).is_equal("insufficient")
	assert_int(EconomyManager.get_balance("heartlight")).is_equal(0)

func test_economy_allows_valid_negative_delta_when_funded() -> void:
	assert_str(EconomyManager.apply_transaction("txn-credit", "quest:reward", {"heartlight": 5}).status).is_equal("ok")
	assert_str(EconomyManager.apply_transaction("txn-spend", "shop:purchase", {"heartlight": -3}).status).is_equal("ok")
	assert_int(EconomyManager.get_balance("heartlight")).is_equal(2)

func test_economy_rejects_empty_or_malformed_transaction_ids() -> void:
	assert_str(EconomyManager.apply_transaction("", "quest:reward", {"heartlight": 1}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("contains spaces", "quest:reward", {"heartlight": 1}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("valid-id", "", {"heartlight": 1}).status).is_equal("invalid")

func test_economy_rejects_empty_unknown_and_non_finite_deltas() -> void:
	assert_str(EconomyManager.apply_transaction("empty-delta", "quest:reward", {}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("unknown-resource", "quest:reward", {"gems": 1}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("nan-delta", "quest:reward", {"heartlight": NAN}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("infinite-delta", "quest:reward", {"heartlight": INF}).status).is_equal("invalid")
	assert_str(EconomyManager.apply_transaction("oversized-delta", "quest:reward", {"heartlight": 1.0e100}).status).is_equal("invalid")

func test_economy_persists_balance_and_id_in_same_save_write() -> void:
	var result := EconomyManager.apply_transaction("atomic-reward-1", "quest:reward", {"heartlight": 23, "materials": 2, "artifacts": 1, "xp": 7})
	assert_str(result.status).is_equal("ok")
	var persisted_file := FileAccess.open("user://save.json", FileAccess.READ)
	var persisted = JSON.parse_string(persisted_file.get_as_text())
	persisted_file.close()
	assert_int(int(persisted.data.economy.balances.heartlight)).is_equal(23)
	assert_int(int(persisted.data.economy.balances.materials)).is_equal(2)
	assert_int(int(persisted.data.economy.balances.artifacts)).is_equal(1)
	assert_int(int(persisted.data.progression.xp)).is_equal(7)
	assert_array(persisted.data.economy.applied_transaction_ids).contains("atomic-reward-1")

func test_economy_transaction_survives_simulated_restart() -> void:
	assert_str(EconomyManager.apply_transaction("restart-reward", "daily:claim", {"heartlight": 31, "xp": 4}).status).is_equal("ok")
	SaveManager.current_data = {}
	var loaded := SaveManager.load_game()
	assert_int(int(loaded.economy.balances.heartlight)).is_equal(31)
	assert_int(int(loaded.progression.xp)).is_equal(4)
	assert_array(loaded.economy.applied_transaction_ids).contains("restart-reward")
	assert_str(EconomyManager.apply_transaction("restart-reward", "daily:claim", {"heartlight": 31, "xp": 4}).status).is_equal("duplicate")

func test_economy_prunes_only_oldest_id_and_keeps_recent_duplicate_guard() -> void:
	var ids: Array = []
	for index in range(EconomyManager.MAX_APPLIED_TRANSACTION_IDS):
		ids.append("old-%04d" % index)
	SaveManager.current_data.economy.applied_transaction_ids = ids
	assert_str(EconomyManager.apply_transaction("newest-id", "quest:reward", {"heartlight": 1}).status).is_equal("ok")
	var retained: Array = SaveManager.current_data.economy.applied_transaction_ids
	assert_int(retained.size()).is_equal(EconomyManager.MAX_APPLIED_TRANSACTION_IDS)
	assert_bool(retained.has("old-0000")).is_false()
	assert_bool(retained.has("old-0001")).is_true()
	assert_bool(retained.has("newest-id")).is_true()
	assert_str(EconomyManager.apply_transaction("newest-id", "quest:reward", {"heartlight": 1}).status).is_equal("duplicate")

func test_null_services_are_default_adapters() -> void:
	assert_bool(GameManager.ad_service is NullAdService).is_true()
	assert_bool(GameManager.billing_service is NullBillingService).is_true()

func test_save_schema_defaults_and_validation() -> void:
	var defaults := SaveSchema.default_data()
	assert_bool(SaveSchema.validate_data(defaults)).is_true()
	assert_array(defaults.economy.applied_transaction_ids).is_empty()

func test_save_schema_rejects_malformed_sections() -> void:
	var malformed := SaveSchema.default_data()
	malformed.economy.applied_transaction_ids = "not-an-array"
	assert_bool(SaveSchema.validate_data(malformed)).is_false()
	malformed = SaveSchema.default_data()
	malformed.profile.play_time = -1
	assert_bool(SaveSchema.validate_data(malformed)).is_false()

func test_phase1_fixture_migrates_without_losing_original_player_data() -> void:
	var fixture_text := FileAccess.get_file_as_string("res://tests/fixtures/phase1_save_v1.json")
	var fixture_value = JSON.parse_string(fixture_text)
	assert_bool(typeof(fixture_value) == TYPE_DICTIONARY).is_true()
	var fixture: Dictionary = fixture_value
	fixture["checksum"] = SaveManager._checksum(1, int(fixture.revision), fixture.data)
	var migrated: Dictionary = SaveSchema.migrate_payload(fixture)
	assert_int(int(migrated.schema_version)).is_equal(2)
	assert_bool(SaveSchema.validate_data(migrated.data)).is_true()
	assert_int(int(migrated.data.economy.balances.heartlight)).is_equal(17)
	assert_array(migrated.data.legacy_phase1.inventory).contains("mossling")
	assert_int(int(migrated.data.legacy_phase1.progress.verdant)).is_equal(2)

func test_phase1_save_is_loaded_and_rewritten_as_v2_without_data_loss() -> void:
	var fixture_value = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/phase1_save_v1.json"))
	var fixture: Dictionary = fixture_value
	fixture["checksum"] = SaveManager._checksum(1, int(fixture.revision), fixture.data)
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(fixture))
	file.close()

	var loaded := SaveManager.load_game()
	assert_int(int(loaded.economy.balances.heartlight)).is_equal(17)
	assert_array(loaded.legacy_phase1.inventory).contains("mossling")
	assert_int(int(loaded.legacy_phase1.progress.verdant)).is_equal(2)
	assert_bool(SaveManager.save_game()).is_true()

	var rewritten_file := FileAccess.open("user://save.json", FileAccess.READ)
	var rewritten = JSON.parse_string(rewritten_file.get_as_text())
	rewritten_file.close()
	assert_int(int(rewritten.schema_version)).is_equal(2)
	assert_bool(SaveSchema.validate_data(rewritten.data)).is_true()
	assert_array(rewritten.data.legacy_phase1.inventory).contains("sunpetal")
	assert_int(int(rewritten.data.economy.balances.heartlight)).is_equal(17)

func test_stale_temp_file_is_ignored_during_load() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.current_data.economy.balances.heartlight = 23
	assert_bool(SaveManager.save_game()).is_true()
	var temp := FileAccess.open("user://save.tmp", FileAccess.WRITE)
	temp.store_string("interrupted-write")
	temp.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(23)

func test_checksum_failure_recovers_backup_and_preserves_corrupt_main() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.current_data.economy.balances.heartlight = 4
	assert_bool(SaveManager.save_game()).is_true()
	SaveManager.current_data.economy.balances.heartlight = 9
	assert_bool(SaveManager.save_game()).is_true()
	var file := FileAccess.open("user://save.json", FileAccess.READ)
	var tampered = JSON.parse_string(file.get_as_text())
	file.close()
	tampered.data.economy.balances.heartlight = 99
	file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(tampered))
	file.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(4)
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()

func test_schema_rejects_non_finite_and_unsafe_large_numbers() -> void:
	var malformed := SaveSchema.default_data()
	malformed.profile.play_time = INF
	assert_bool(SaveSchema.validate_data(malformed)).is_false()
	malformed.profile.play_time = 1.0e100
	assert_bool(SaveSchema.validate_data(malformed)).is_false()

func test_missing_envelope_key_is_rejected_and_preserved() -> void:
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema_version": 2, "checksum": "invalid", "data": {}}))
	file.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(0)
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()

func test_wrong_envelope_field_types_are_rejected() -> void:
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema_version": "2", "revision": 0, "checksum": "invalid", "data": {}}))
	file.close()
	assert_int(int(SaveManager.load_game().economy.balances.heartlight)).is_equal(0)
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()

func test_empty_save_file_falls_back_without_crashing() -> void:
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.close()
	assert_bool(SaveManager.load_game().has("profile")).is_true()
	assert_bool(FileAccess.file_exists("user://save.corrupt.json")).is_true()

func test_applied_transaction_id_schema_field_round_trips() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.current_data.economy.applied_transaction_ids.append("phase2a-schema-fixture-id")
	assert_bool(SaveManager.save_game()).is_true()
	var loaded := SaveManager.load_game()
	assert_array(loaded.economy.applied_transaction_ids).contains("phase2a-schema-fixture-id")

func test_blocked_temp_path_returns_write_failure_without_crashing() -> void:
	var temp_directory := ProjectSettings.globalize_path("user://save.tmp")
	assert_int(DirAccess.make_dir_absolute(temp_directory)).is_equal(OK)
	SaveManager.current_data = SaveSchema.default_data()
	assert_bool(SaveManager.save_game()).is_false()
	assert_bool(DirAccess.dir_exists_absolute(temp_directory)).is_true()
	assert_int(DirAccess.remove_absolute(temp_directory)).is_equal(OK)

func test_autosave_debounces_and_resets_deadline_with_controllable_clock() -> void:
	var fake_now := [1000]
	SaveManager._autosave_clock_override = func() -> int: return fake_now[0]
	SaveManager.current_data.economy.balances.heartlight = 12
	SaveManager.request_autosave()
	fake_now[0] += 500
	SaveManager.request_autosave()
	fake_now[0] += SaveManager.AUTOSAVE_DEBOUNCE_MSEC - 1
	SaveManager.process_autosave()
	assert_bool(FileAccess.file_exists("user://save.json")).is_false()
	fake_now[0] += 1
	SaveManager.process_autosave()
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()
	SaveManager._autosave_clock_override = Callable()

func test_application_pause_forces_pending_autosave() -> void:
	SaveManager.current_data.economy.balances.heartlight = 18
	SaveManager.request_autosave()
	SaveManager._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()

func test_focus_loss_forces_pending_autosave() -> void:
	SaveManager.current_data.economy.balances.heartlight = 19
	SaveManager.request_autosave()
	SaveManager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()

func test_quit_notifications_force_pending_autosave() -> void:
	SaveManager.current_data.economy.balances.heartlight = 20
	SaveManager.request_autosave()
	SaveManager._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()
	SaveManager.current_data.economy.balances.heartlight = 21
	SaveManager.request_autosave()
	SaveManager._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_bool(SaveManager._autosave_pending).is_false()
	var file := FileAccess.open("user://save.json", FileAccess.READ)
	var persisted = JSON.parse_string(file.get_as_text())
	file.close()
	assert_int(int(persisted.data.economy.balances.heartlight)).is_equal(21)

func test_autosave_failure_is_logged_and_retained_without_crash() -> void:
	var temp_directory := ProjectSettings.globalize_path("user://save.tmp")
	assert_int(DirAccess.make_dir_absolute(temp_directory)).is_equal(OK)
	SaveManager.request_autosave()
	assert_bool(SaveManager.flush_autosave(true)).is_false()
	assert_bool(SaveManager._autosave_pending).is_true()
	assert_int(DirAccess.remove_absolute(temp_directory)).is_equal(OK)
	SaveManager._autosave_pending = false

func test_economy_save_failure_rolls_back_balance_and_transaction_id() -> void:
	var temp_directory := ProjectSettings.globalize_path("user://save.tmp")
	assert_int(DirAccess.make_dir_absolute(temp_directory)).is_equal(OK)
	var result := EconomyManager.apply_transaction("persist-failure", "quest:reward", {"heartlight": 9})
	assert_str(result.status).is_equal("invalid")
	assert_int(EconomyManager.get_balance("heartlight")).is_equal(0)
	assert_bool(SaveManager.current_data.economy.applied_transaction_ids.has("persist-failure")).is_false()
	assert_int(DirAccess.remove_absolute(temp_directory)).is_equal(OK)

func test_valid_scene_change_requests_debounced_autosave() -> void:
	assert_bool(SceneManager._prepare_scene_change("res://scenes/ui/main_menu.tscn")).is_true()
	assert_bool(SaveManager._autosave_pending).is_true()
	assert_bool(SceneManager._prepare_scene_change("res://scenes/missing_scene.tscn")).is_false()


func test_navigation_stack_push_pop_replace_and_clear_to_root() -> void:
	var stack := NavigationStack.new()
	stack.clear_to_root("main_menu", {"origin": "boot"})
	assert_int(stack.depth()).is_equal(1)
	stack.push("settings", {"tab": "audio"})
	assert_int(stack.depth()).is_equal(2)
	assert_str(stack.current().screen_id).is_equal("settings")
	assert_str(str(stack.pop().get("screen_id", ""))).is_equal("settings")
	assert_str(stack.current().screen_id).is_equal("main_menu")
	stack.replace("world_map")
	assert_int(stack.depth()).is_equal(1)
	assert_str(stack.current().screen_id).is_equal("world_map")
	stack.push("settings")
	stack.clear_to_root("main_menu")
	assert_int(stack.depth()).is_equal(1)
	assert_str(stack.current().screen_id).is_equal("main_menu")
	assert_bool(stack.pop().is_empty()).is_true()

func test_screen_registry_resolves_known_and_unknown_ids() -> void:
	assert_bool(ScreenRegistry.has_screen("main_menu")).is_true()
	assert_str(ScreenRegistry.scene_path("main_menu")).is_equal("res://scenes/ui/main_menu.tscn")
	assert_bool(ScreenRegistry.has_screen("world_map")).is_true()
	assert_bool(ScreenRegistry.has_screen("missing_screen")).is_false()
	assert_bool(ScreenRegistry.scene_path("missing_screen").is_empty()).is_true()

func test_back_policy_ignores_boot() -> void:
	assert_str(BackButtonPolicy.route("boot", 1, false)).is_equal(BackButtonPolicy.IGNORE)

func test_back_policy_main_menu_requests_quit_confirmation() -> void:
	assert_str(BackButtonPolicy.route("main_menu", 1, false)).is_equal(BackButtonPolicy.CONFIRM_QUIT)

func test_back_policy_sub_screen_pops_previous_screen() -> void:
	assert_str(BackButtonPolicy.route("settings", 2, false)).is_equal(BackButtonPolicy.POP_SCREEN)

func test_back_policy_modal_closes_before_screen_navigation() -> void:
	assert_str(BackButtonPolicy.route("settings", 2, true)).is_equal(BackButtonPolicy.CLOSE_MODAL)

func test_reduced_motion_uses_shorter_transition_duration() -> void:
	assert_bool(SceneManager.transition_duration(true) < SceneManager.transition_duration(false)).is_true()
	assert_bool(SceneManager.transition_duration(true) > 0.0).is_true()

func test_game_manager_state_machine_allows_only_navigation_transitions() -> void:
	GameManager.state = GameManager.State.BOOT
	assert_bool(GameManager.transition_to(GameManager.State.MENU)).is_true()
	assert_bool(GameManager.transition_to(GameManager.State.PLAYING)).is_true()
	assert_bool(GameManager.transition_to(GameManager.State.PAUSED)).is_true()
	assert_bool(GameManager.transition_to(GameManager.State.PLAYING)).is_true()
	assert_bool(GameManager.transition_to(GameManager.State.MENU)).is_true()
	assert_bool(GameManager.transition_to(GameManager.State.PAUSED)).is_false()
	assert_int(GameManager.state).is_equal(GameManager.State.MENU)

func test_scene_change_forces_pending_autosave_flush() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.request_autosave()
	assert_bool(SceneManager.flush_for_scene_change()).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()

func test_exit_forces_pending_autosave_flush() -> void:
	SaveManager.current_data = SaveSchema.default_data()
	SaveManager.request_autosave()
	assert_bool(SceneManager.flush_for_exit()).is_true()
	assert_bool(SaveManager._autosave_pending).is_false()
	assert_bool(FileAccess.file_exists("user://save.json")).is_true()

func test_scene_manager_pop_target_uses_previous_entry() -> void:
	var stack := NavigationStack.new()
	stack.clear_to_root("main_menu", {"origin": "boot"})
	stack.push("settings", {"tab": "audio"})
	var target := SceneManager.pop_target(stack)
	assert_str(str(target.get("screen_id", ""))).is_equal("main_menu")
	assert_str(str(target.get("data", {}).get("origin", ""))).is_equal("boot")
	assert_str(stack.current().screen_id).is_equal("settings")


func test_analytics_is_default_off_and_no_op() -> void:
	assert_bool(AnalyticsManager.consent_granted).is_false()
	assert_bool(AnalyticsManager.track_event("settings_changed", {"key": "graphics_profile"})).is_false()

func test_game_event_bus_publishes_screen_changed_signal() -> void:
	var received: Array[String] = []
	var callback := func(screen_id: String) -> void: received.append(screen_id)
	GameEventBus.screen_changed.connect(callback)
	GameEventBus.publish_screen_changed("settings")
	assert_array(received).contains("settings")
	GameEventBus.screen_changed.disconnect(callback)

func test_game_event_bus_publishes_game_state_changed_signal() -> void:
	var received := []
	var callback := func(previous_state: int, next_state: int) -> void: received.append([previous_state, next_state])
	GameEventBus.game_state_changed.connect(callback)
	GameEventBus.publish_game_state_changed(GameManager.State.MENU, GameManager.State.PLAYING)
	assert_int(received.size()).is_equal(1)
	assert_int(received[0][0]).is_equal(GameManager.State.MENU)
	assert_int(received[0][1]).is_equal(GameManager.State.PLAYING)
	GameEventBus.game_state_changed.disconnect(callback)

func test_scene_manager_navigate_boot_menu_settings_change_and_restart_persistence() -> void:
	var to_menu := await SceneManager.navigate("main_menu", SceneManager.NavigationOperation.CLEAR_TO_ROOT)
	assert_bool(to_menu).is_true()
	assert_str(SceneManager.current_screen_id()).is_equal("main_menu")
	assert_str(get_tree().current_scene.scene_file_path).is_equal("res://scenes/ui/main_menu.tscn")
	var to_settings := await SceneManager.navigate("settings", SceneManager.NavigationOperation.PUSH, {"source": "integration_test"})
	assert_bool(to_settings).is_true()
	assert_str(SceneManager.current_screen_id()).is_equal("settings")
	assert_int(SceneManager.stack_depth()).is_equal(2)
	assert_str(get_tree().current_scene.scene_file_path).is_equal("res://scenes/ui/settings.tscn")
	assert_str(str(SceneManager.navigation_stack.current().data.source)).is_equal("integration_test")
	assert_bool(SettingsManager.set_setting("text_scale", "Large")).is_true()
	SettingsManager.settings = SettingsManager.DEFAULT_SETTINGS.duplicate(true)
	SettingsManager.load_settings()
	assert_str(SettingsManager.settings.text_scale).is_equal("Large")
	var back_to_menu := await SceneManager.pop()
	assert_bool(back_to_menu).is_true()
	assert_str(SceneManager.current_screen_id()).is_equal("main_menu")
	assert_str(get_tree().current_scene.scene_file_path).is_equal("res://scenes/ui/main_menu.tscn")

func test_modal_close_is_handled_without_popping_navigation_stack() -> void:
	var previous_scene := get_tree().current_scene
	var probe := Node.new()
	probe.set_script(load("res://tests/unit/modal_close_probe.gd"))
	get_tree().root.add_child(probe)
	get_tree().current_scene = probe
	SceneManager.navigation_stack.clear_to_root("main_menu")
	SceneManager.navigation_stack.push("settings")
	SceneManager.modal_open = true
	var depth_before := SceneManager.stack_depth()
	assert_str(await SceneManager.handle_back()).is_equal(BackButtonPolicy.CLOSE_MODAL)
	assert_bool(probe.get("was_closed")).is_true()
	assert_bool(SceneManager.modal_open).is_false()
	assert_int(SceneManager.stack_depth()).is_equal(depth_before)
	get_tree().current_scene = previous_scene
	probe.queue_free()

func test_main_menu_back_opens_quit_confirmation_dialog() -> void:
	var previous_scene := get_tree().current_scene
	var menu: Control = load("res://scenes/ui/main_menu.tscn").instantiate() as Control
	get_tree().root.add_child(menu)
	get_tree().current_scene = menu
	SceneManager.navigation_stack.clear_to_root("main_menu")
	SceneManager.modal_open = false
	await get_tree().process_frame
	assert_str(await SceneManager.handle_back()).is_equal(BackButtonPolicy.CONFIRM_QUIT)
	assert_bool(menu.quit_dialog.visible).is_true()
	menu.close_back_modal()
	get_tree().current_scene = previous_scene
	menu.queue_free()
