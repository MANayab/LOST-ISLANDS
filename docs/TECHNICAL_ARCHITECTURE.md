# Technical Architecture — Phase 1 baseline

## Runtime stack

- Godot Engine 4.8 stable.
- GDScript, Godot scenes and resources.
- Mobile renderer selected as the initial renderer; performance suitability is not yet measured.
- Android export uses Gradle. Target API 36; minimum API 29 (verified from the exported APK manifest; satisfies the owner's minimum API 24+ guidance).
- OpenJDK 17; Android SDK command-line tools, platform-tools, build-tools 36.1.0, platform android-36, NDK 29.0.14206865 and CMake 3.22.1.
- GdUnit4 source pinned as a Git submodule in `vendor/gdUnit4-source`; `scripts/dev/install_test_framework.sh` copies the plugin payload into the ignored runtime directory `addons/gdUnit4` before Godot import and tests.

Exact source URLs and access dates are in [DECISIONS.md](DECISIONS.md). Git LFS is not configured; binary art/audio/model assets are not yet introduced.

## Startup, safe area and navigation

The main menu reads `DisplayServer.get_display_safe_area()`, scales safe insets into viewport margins and applies minimum content padding. Android edge-to-edge is disabled in the export preset where supported. Hardware cutout behavior still requires physical-device validation. The debug APK export passed on GitHub Actions; a non-blocking missing-project-icon diagnostic remains because no placeholder icon was added.

## Startup and navigation

`project.godot` launches `scenes/boot/Boot.tscn`. The boot script loads settings and the local profile, then asks SceneManager to open the main menu. SceneManager owns scene transitions and handles Android Back by returning to the main menu or exiting from the menu.

GameManager, SceneManager, SettingsManager and SaveManager are separate autoloads with dedicated scripts under `scripts/managers/`. GameManager owns the active profile and constructs the development/offline service adapters; SceneManager owns scene transitions and Android Back; SettingsManager owns persisted preferences; SaveManager owns versioned local save I/O, recovery and migrations. Their public APIs are intentionally small, while the save implementation remains in SaveManager rather than being duplicated across autoloads.

## Persistence

SaveManager stores JSON in `user://save.json` using an envelope:

- `schema_version`
- `revision`
- `checksum`
- `data`

Writes stage a temporary file and promote it by rename, retaining the prior main save as `user://save.bak`. Loading validates envelope shape, schema and checksum; it preserves an invalid main file before trying the backup. If both are invalid, it returns a fresh in-memory profile without destroying the corrupt files. Ordered migration currently includes a v0-to-v1 migration stub and test case.

The SHA-256 checksum detects accidental corruption only. It is not encryption, authentication or tamper protection.

Settings are persisted independently in `user://settings.cfg`: master/music/SFX volumes, Low/Medium/High graphics profile and reduced-motion preference.

## Economy

EconomyManager exposes `apply_transaction(transaction_id, deltas)`. It rejects empty or previously applied IDs and preflights all deltas to prevent any balance from becoming negative. The Phase 1 implementation is an in-memory foundation; durable transaction history and integration with progression are TO BE DEFINED in Phase 2 or the relevant economy phase.

## External services

AdService and BillingService are separate interfaces. GameManager instantiates NullAdService and NullBillingService as development/offline adapters. They never show an ad, start a purchase or grant a reward. No real SDK or network integration is included.

## Repository layout

Only directories containing tracked files are created. Puzzle, island, creature, quest, data, asset and integration-test directories are intentionally absent until approved work adds real content. See the actual repository tree for the authoritative structure.

## Security and privacy

The public repository must contain no secrets, signing material or private data. No backend, analytics provider, ad SDK or billing SDK is integrated in Phase 1. The Gradle APK and debug AAB build paths were exercised in CI; the AAB was only a temporary debug-signed verification output and was deleted after the existence check. The package ID is a placeholder pending owner confirmation; it becomes permanent after the first Play upload.

## Future architecture

Navigation expansion, domain boundaries, full save contracts, content loading, economy persistence and settings UI refinement are TO BE DEFINED and implemented in Phase 2 or later—not in this Phase 1 scope.
