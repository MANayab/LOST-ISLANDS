# Architecture Decision Records

**Date basis:** 14 December 2026. Sources below were checked on this date unless the source itself gives a release/deadline date. Re-check live requirements before release.

## D-001 — Engine version

- **Date:** 2026-12-14
- **Status:** Accepted; Gradle debug APK and debug AAB output verified
- **Context:** The project is a 2D+3D Android game. Godot 4.8 stable was released 10 December 2026. The owner requires Gradle Android export, AAB capability and target API 36, with fallback to latest 4.7.x only if 4.8 is blocked.
- **Decision:** Select **Godot 4.8 stable**. Official 4.8 documentation describes Gradle Android builds and explicitly lists AAB export as a Gradle use case. Android export documentation specifies OpenJDK 17 and SDK components. No documented blocker was found that justifies falling back to 4.7.x. GitHub Actions verified the official editor archive checksum, headless project import, boot/menu smoke test and GdUnit4 suite on Godot 4.8 stable. On 2026-12-14 the Gradle debug APK export passed and uploaded an artifact; a second Gradle export-format run produced a non-empty debug AAB and deleted it after verification. The original APK manifest was inspected before the identity correction; its package metadata does not verify the new placeholder. Re-run the Android export after this correction. The debug outputs are not release-signed and no Play upload was produced.
- **Android toolchain baseline:** OpenJDK 17; Android SDK command-line tools latest; platform-tools; build-tools 36.1.0; platform android-36; NDK 29.0.14206865; CMake 3.22.1. Godot 4.8 Android export documentation gives this SDK package command. Minimum API is set to 29 (the verified APK manifest value; this exceeds the owner's minimum API 24+ guidance); target API is 36 to meet Play submission policy.
- **Alternatives:** Latest Godot 4.7.x if a reproducible 4.8 Android Gradle export blocker is found. Do not downgrade based solely on the fact that 4.8 is new.
- **Consequences:** Pin 4.8 stable and verify its official release archive SHA-256 in CI. Project-specific Gradle APK and debug AAB output have been verified in CI. Release-signed AAB generation remains deferred to release preparation.
- **Sources (accessed 2026-12-14):**
  - Godot 4.8 stable release, published 2026-12-10: https://godotengine.org/download/archive/4.8-stable/
  - Official Godot 4.8 Android export guide: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
  - Official Godot 4.8 Gradle Android build guide (AAB use case): https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
  - Official Godot 4.8 release asset/checksum (Linux x86_64 editor ZIP SHA-256: `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`; Android export templates SHA-256: `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78`): https://github.com/godotengine/godot-builds/releases/tag/4.8-stable

## D-002 — Test framework

- **Date:** 2026-12-14
- **Status:** Accepted; CI compatibility verified
- **Context:** The selected engine is Godot 4.8 stable. The test framework must support GDScript, headless execution and an acceptable licence.
- **Decision:** Use **GdUnit4 v7.0.0 development line**, pinned as a Git submodule at `vendor/gdUnit4-source` and materialized into `addons/gdUnit4` by the setup script, pinned to upstream commit `74af94006ed0adb2acc199031469f0b76801c851`. Upstream compatibility information lists the v7.0.0 line as compatible with Godot 4.7, 4.7.1 and 4.8.dev7. This is the closest published compatibility evidence for the newly released 4.8 stable; GitHub Actions successfully ran the pinned framework on Godot 4.8 stable on 2026-12-14.
- **Licence:** MIT, included by the pinned source submodule at `vendor/gdUnit4-source/LICENSE`; the runtime copy is materialized under `addons/gdUnit4`.
- **Alternatives:** GUT 9.x supports Godot 4.x, but the surfaced version table specifically lists 9.7.1 for Godot 4.7.x; it is a less direct match for Godot 4.8 at this time.
- **Consequences:** The framework is pinned to a specific upstream commit and fetched recursively by CI. If the 4.8 stable test run fails due to framework incompatibility, stop and assess the latest compatible framework or engine patch; do not silently change engine versions.
- **Sources (accessed 2026-12-14):**
  - GdUnit4 compatibility overview: https://github.com/godot-gdunit-labs/gdUnit4
  - Pinned upstream commit: https://github.com/godot-gdunit-labs/gdUnit4/commit/74af94006ed0adb2acc199031469f0b76801c851
  - GdUnit4 MIT licence: https://github.com/godot-gdunit-labs/gdUnit4/blob/master/LICENSE
  - GUT compatibility and MIT licence: https://github.com/bitwes/Gut

## D-003 — Renderer

- **Date:** 2026-12-14
- **Status:** Accepted
- **Context:** The game combines 2D and 3D content and targets Android phones.
- **Decision:** Start with Godot's **Mobile renderer**.
- **Alternatives:** Compatibility renderer; Forward+ renderer.
- **Consequences:** No low-end device suitability or frame-rate claim is made. Profile representative Android devices before setting minimum hardware requirements or changing renderer.
- **Sources (accessed 2026-12-14):**
  - Godot renderer documentation: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
  - Godot Android requirements: https://godotengine.org/download/android/

## D-004 — Android package ID

- **Date:** 2026-12-14
- **Status:** Owner-approved placeholder; pending confirmation
- **Context:** Android package identity must be selected before first Play upload and should not change after publication.
- **Decision:** Use `com.nayabgames.lostislands` as a placeholder, marked **pending owner confirmation; permanent after first Play upload**. This replaces the earlier placeholder by owner correction recorded in D-007.
- **Alternatives:** A different owner-approved reverse-domain identifier before first Play upload.
- **Consequences:** Do not publish or upload to Play until the owner confirms the final ID. Changing it after first upload would create a different app identity.
- **Sources:** Owner decision in the project instructions, 2026-12-14.

## D-005 — Project licence

- **Date:** 2026-12-14
- **Status:** Owner decision accepted
- **Context:** The repository is public. The owner has not granted an open-source licence.
- **Decision:** Do not add a project `LICENSE` file yet. The README states: **Copyright (c) 2026 NAYAB GAMES. All rights reserved.**
- **Alternatives:** A future owner-selected open-source or proprietary licence, after legal and business review.
- **Consequences:** Public visibility does not grant reuse rights. External contributions are not invited until the owner defines contribution and IP terms. Revisit before release.
- **Sources:** Owner decision in the project instructions, 2026-12-14.

## D-006 — Save format

- **Date:** 2026-12-14
- **Status:** Accepted for foundation; full contract evolves in Phase 2
- **Context:** The game is offline-first and needs resilient local saves and ordered schema migrations.
- **Decision:** Store a JSON envelope in `user://save.json` with `schema_version`, `revision`, `checksum` and `data`. Compute SHA-256 over the canonical envelope fields excluding checksum. Stage writes in `user://save.tmp`, retain the previous main file as `user://save.bak`, and promote the staged file using a same-directory rename. Validate schema and checksum on load; preserve an invalid main file, attempt backup recovery, then use a fresh profile if neither is valid. Use ordered migration functions; the v0-to-v1 stub is included.
- **Alternatives:** ConfigFile for all save data; binary serialization; remote/cloud saves.
- **Consequences:** JSON is inspectable and migration-friendly. Godot decodes JSON numbers as floats, so checksum inputs are normalized through a JSON round-trip before hashing. SHA-256 detects accidental corruption only; it is not encryption or tamper protection. The Phase 1 save/load, backup recovery and migration tests passed in GitHub Actions. Full save contract is refined in Phase 2.
- **Sources (accessed 2026-12-14):**
  - Godot FileAccess: https://docs.godotengine.org/en/stable/classes/class_fileaccess.html
  - Godot JSON: https://docs.godotengine.org/en/stable/classes/class_json.html
  - Godot DirAccess: https://docs.godotengine.org/en/stable/classes/class_diraccess.html

## Google Play policy and billing baseline (supporting research)

- Google Play requires new apps and app updates to target Android 16 / API 36 or higher from 31 August 2026.
- The Billing Library v7 submission deadline is 31 August 2026; therefore v8 or later is the applicable baseline on 14 December 2026. The v8 deadline shown by Google is 31 August 2027.
- No billing library is integrated in Phase 1.
- Sources (accessed 2026-12-14):
  - https://support.google.com/googleplay/android-developer/answer/11926878
  - https://developer.android.com/google/play/billing/deprecation-faq

## D-007 — Studio identity

- **Date:** 2026-12-14
- **Status:** Owner correction accepted
- **Context:** The owner clarified the sole studio/publisher identity for this project.
- **Decision:** The sole studio/publisher identity is **NAYAB GAMES**. No former studio or corporate identity is associated with this project.
- **Consequences:** Update the rights notice to `Copyright (c) 2026 NAYAB GAMES. All rights reserved.` and replace the Android package ID placeholder with `com.nayabgames.lostislands`, pending owner confirmation and permanent after first Play upload. Do not use the superseded identity again.
- **Source:** Owner correction, 2026-12-14.

## D-008 — Typed save schema and Phase 1 compatibility

- **Date:** 2026-12-14
- **Status:** Accepted for Phase 2A
- **Context:** Phase 1 already shipped a schema-version-1 JSON envelope whose `data` object is flat: `heartlight`, `inventory` and `progress`. The Phase 2 typed save contract cannot reuse version 1 without silently changing the meaning of existing v1 saves.
- **Decision:** Keep the actual Phase 1 format as schema v1 and introduce the typed-section contract as schema v2. Use ordered migrations v0 → v1 → v2. Map the Phase 1 Heartlight value into `economy.balances.heartlight` and retain the entire original Phase 1 data dictionary under `legacy_phase1` so inventory, progress and unrecognized legacy fields survive load/rewrite. The v2 sections are `profile`, `settings` reference, `economy` (balances and `applied_transaction_ids`), `progression`, `islands`, `creatures`, `quests`, `daily`, `stats`, `flags` and `legacy_phase1`.
- **Validation:** A pure `SaveSchema` RefCounted class validates section types and numeric bounds. SaveManager verifies the envelope checksum before migration, validates the migrated data, and writes the new v2 envelope. Invalid main/backup saves are preserved before fallback. The checksum remains accidental-corruption detection only.
- **Scope boundary:** Persisting the transaction-ID array is part of the schema only. Transaction application/idempotency lifecycle, atomic transaction behavior and debounced lifecycle autosave remain Phase 2B. Navigation and settings UI/runtime effects remain Phase 2C.
- **Evidence:** GitHub Actions PR run https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202525457 and push run https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202517981 passed on commit `840e4fb4c07d87a298c184449adf7d09b015dfdf`; 20 GdUnit4 test cases, 0 errors, 0 failures, 0 flaky, 0 skipped, 0 orphans. The Phase 1 fixture test verifies load and rewrite to v2 while retaining the original inventory/progress payload.
- **Sources (Godot 4.8 APIs checked 2026-12-14):**
  - JSON: https://docs.godotengine.org/en/4.8/classes/class_json.html
  - FileAccess: https://docs.godotengine.org/en/4.8/classes/class_fileaccess.html
  - DirAccess: https://docs.godotengine.org/en/4.8/classes/class_diraccess.html
  - RefCounted: https://docs.godotengine.org/en/4.8/classes/class_refcounted.html

## D-009 — Durable economy transactions and idempotency window

- **Date:** 2026-12-14
- **Status:** Accepted for Phase 2B
- **Context:** Economy rewards and spends must be idempotent across process restarts. A balance update must never persist without its corresponding transaction ID, or a reward could be granted twice after a crash.
- **Decision:** `EconomyManager.apply_transaction(transaction_id, source, deltas)` is the only currency mutation API. It accepts only non-empty, well-formed transaction/source identifiers and finite safe-integer deltas for Heartlight, materials, artifacts and XP. XP is stored in `progression.xp`; the other balances are stored under `economy.balances`. It returns `ok`, `duplicate`, `insufficient` or `invalid` with a reason.
- **Atomicity:** Apply all validated deltas and append the transaction ID to one candidate schema-v2 snapshot, then persist that snapshot with one `SaveManager.save_game()` write. If persistence fails, restore the prior in-memory snapshot. The balance and ID therefore cross the save-file replacement boundary together.
- **Pruning rule:** Retain the most recent **1,024 successful transaction IDs** in insertion order. When a new successful transaction is committed, remove oldest IDs until one slot is available, then append the new ID. Any duplicate within the retained rolling window is rejected. An ID can only become eligible again after it has fallen outside the most recent 1,024 successful transactions. Duplicate or rejected transactions do not advance the window.
- **Compatibility:** The existing schema-v2 `economy.applied_transaction_ids` field is sufficient. No schema-version change or migration is required.
- **Evidence:** GitHub Actions push run https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271856906 and PR run https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271869623 passed on `2ee093be38dffda8b96bc909be503f45eee931ff` with 31 GdUnit4 cases, 0 errors, 0 failures, 0 flaky, 0 skipped and 0 orphans. The Android PR export also passed: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271869666.


## D-010 — Navigation and back-button policy

- **Date:** 2026-12-14
- **Status:** Accepted for Phase 2C-1; exact-head CI verified, owner review pending
- **Context:** Navigation must be deterministic across Android system Back, modal UI, root menu and boot, and must not bypass the Phase 2B autosave guarantees.
- **Decision:** Use a data-driven screen registry and an explicit navigation stack. Back routing is a pure policy: Boot ignores Back; an open modal closes first; a non-root screen pops to its previous screen; the root Main Menu requests explicit quit confirmation. The application disables Godot's automatic quit-on-Back setting so SceneManager owns the route. Confirmed quit force-flushes pending autosave. Every valid scene transition requests and force-flushes pending autosave before loading the destination. No Back route directly quits without confirmation.

- **Exact code-head evidence:** `fa23460d919feffe2df2098dc5e8e0a904c44e55` passed push Godot CI https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318064221 and PR Godot CI https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318080308 (44/44 tests); PR Android debug APK https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318080336 passed with artifact ID `16768802658` and debug AAB output verification. The documentation-head checks are tracked separately in the final PR report.
- **Reduced motion:** The current persisted setting default is `false` (existing SettingsManager default). Normal fade duration is 0.22 seconds; when reduced motion is enabled the fade is shortened to 0.08 seconds. This transition-only behavior is part of 2C-1; settings controls are deferred to 2C-2.
- **Consequences:** Back routing can be unit-tested without instantiating scenes. Stack operations are isolated in NavigationStack. World Map is only a navigation placeholder and is explicitly content-pending Phase 4.
- **Godot 4.8 references:** ResourceLoader threaded loading: https://docs.godotengine.org/en/4.8/classes/class_resourceloader.html and https://docs.godotengine.org/en/4.8/tutorials/io/background_loading.html. Scene changes: https://docs.godotengine.org/en/4.8/tutorials/scripting/scene_tree.html. Android Back and quit lifecycle: https://docs.godotengine.org/en/4.8/classes/class_node.html and https://docs.godotengine.org/en/4.8/tutorials/inputs/handling_quit_requests.html. `application/config/quit_on_go_back` and `application/config/auto_accept_quit`: https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html. Fade overlay APIs: ColorRect `color` https://docs.godotengine.org/en/4.8/classes/class_colorrect.html; Tween property animation and completion https://docs.godotengine.org/en/4.8/classes/class_tween.html.


## D-011 — Provisional graphics-profile runtime mapping

- **Date:** 2026-12-14
- **Status:** Accepted provisionally for Phase 2C-2; re-evaluate in Phase 11 after representative Android profiling.
- **Context:** The player-facing Low / Medium / High graphics selector must change actual engine rendering behavior, not merely persist a label. Final device-specific budgets and performance targets are not yet approved.
- **Decision:** Apply the selected profile to the root Viewport's 3D scaling and MSAA settings:
  - **Low:** 3D scaling 0.67; MSAA disabled.
  - **Medium:** 3D scaling 0.85; MSAA 2x.
  - **High:** 3D scaling 1.0; MSAA 4x.
  The profile is applied immediately at runtime and persisted in the existing settings.cfg settings file. The 2D UI remains at native viewport scale.
- **Consequences:** These are provisional quality/performance trade-offs, not device-certified recommendations. Phase 11 must profile representative supported devices and may revise the mapping with evidence. No frame-rate or low-end-device performance claim is made.
- **Schema:** No save-schema field or migration is added; settings remain in ConfigFile.


## D-012 — Phase 3A pure puzzle engine contract

- **Date:** 2026-12-16
- **Status:** Accepted for Phase 3A; implementation and CI verified on the PR head recorded in `docs/CONTINUITY.md`.
- **Context:** The connect-chain mechanic must be deterministic and independently testable before Phase 3B adds rendering, animation and UI. Gameplay must not grant rewards directly.
- **Decision:** Implement the puzzle core as six GDScript `RefCounted` classes under `scripts/puzzle/`: `PuzzleRng`, `PuzzleGrid`, `ChainValidator`, `LevelDataValidator`, `PuzzleGenerator` and `PuzzleEngine`. None inherits from Node or references a scene, SceneTree, UI, rendering or animation API.
- **Grid/generation:** Dimensions are 6–9 in each axis; tile types are 6–8. A deterministic 32-bit LCG (multiplier 1,664,525; increment 1,013,904,223; zero seed normalized to one) supplies generation, refill and shuffle values. Initial generation contains a bent same-type chain of three and no automatic horizontal/vertical run of three or more.
- **Chain contract:** At least three unique, in-bounds, non-empty, equal-type tiles; every consecutive pair must be 8-neighbor adjacent. Diagonal adjacency is valid.
- **Resolution contract:** 4 → Burst, 5 → Bloom, 6+ → Prism, placed at the final selected cell unless it already contains a special. Selected existing specials activate. Collateral-cleared specials do not chain-react. Spark is an authored seeded bonus tile that contributes 5 energy when selected and cleared.
- **Event contract:** `submit_chain()` returns an ordered array of `{type, data}` events. Event kinds include `move_accepted`, `special_created`, `special_triggered`, `tile_cleared`, `objective_progress`, `gravity`, `refill`, `cascade_started`, `cascade_completed`, `cascade_limit_reached`, `shuffle`, `score_changed` and `move_limit_reached`. Events are data only; the view layer owns presentation and timing.
- **Level contract:** JSON schema v1; validator checks dimensions, tile types, seed, move limit, three ascending star thresholds, objective types/targets/status markers and Spark indices. Five sample levels are fixtures only.
- **Objective/reward boundary:** collect energy is the only implemented objective. The other five objective types remain explicitly deferred to Phase 3C. PuzzleEngine never grants rewards or calls EconomyManager; a later caller must use a unique transaction ID with the existing EconomyManager transaction API.
- **No SceneTree enforcement:** `scripts/ci/puzzle_no_node_check.sh` statically scans all tracked puzzle GDScript files for Node/SceneTree dependencies. Godot CI also launches a standalone `MainLoop` probe that instantiates and uses the engine without a SceneTree. This complements, rather than replaces, the GdUnit tests.
- **Consequences:** The engine can be tested and balanced independently. Phase 3B must consume the ordered event contract without adding presentation dependencies to these classes. Phase 3C owns the deferred objective logic, real level set and reward integration. Save schema remains v2; no migration is required.


## D-013 — Phase 3B puzzle view and touch-input contract

- **Date:** 2026-12-17
- **Status:** Accepted for Phase 3B implementation; automated validation is recorded in `docs/CONTINUITY.md`. Physical-device acceptance remains NOT VERIFIED.
- **Context:** Phase 3A provides a deterministic, scene-independent puzzle engine. Phase 3B adds a presentation and input layer without moving rendering, animation, navigation or economy dependencies into the engine.
- **Decision:**
  - Keep all Phase 3A engine scripts unchanged and isolate view/input code under `scripts/ui/puzzle/`, with the puzzle scene at `scenes/puzzle/puzzle_screen.tscn`.
  - Render tiles procedurally and pair colour with a symbol. Give Burst, Bloom, Prism and Spark distinct markers.
  - Use inner-cell hit testing. A single owning pointer draws a chain through eight-neighbour cells; dragging to the immediately previous cell undoes one step. Ignore other pointers, invalid jumps and repeated cells.
  - Submit only valid chains of at least three on release. A short/invalid release, touch cancellation or focus loss cancels the preview without a move.
  - Consume engine events in their emitted order. Use one animation-duration table and shorten timings under the existing reduced-motion setting. Lock input during playback.
  - Show moves, score, star progress, objective progress and pause controls; respect safe-area insets and a 48 dp minimum touch-target baseline.
  - Route Android Back according to D-010: close a modal first, otherwise pop to World Map. Results expose Retry and World Map.
  - Do not award rewards or call EconomyManager from the puzzle view. No engine, workflow, level-data or save-schema change is part of this decision.
- **Consequences:** View/input behavior can be tested separately from the pure engine. CI smoke tests do not establish physical touch accuracy, animation feel, frame rate, safe-area behavior or Android hardware Back behavior. Those remain owner device checks with device model, Android version and test date.
