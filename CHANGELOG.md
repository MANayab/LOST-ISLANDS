# Changelog

All notable project changes are recorded here. The project has not made a public gameplay release.

## Unreleased — Phase 2A save schema

- Added a pure typed save schema v2 with section/type/range validation and ordered v0 → v1 → v2 migrations.
- Preserved Phase 1 schema-v1 player data during migration by mapping Heartlight and retaining the complete original payload under `legacy_phase1`.
- Integrated schema validation and corrupt-main/backup recovery into SaveManager; stale temporary writes are ignored and invalid save files are preserved.
- Added a Phase 1-format fixture and load/rewrite regression test, plus malformed/missing/wrong-type envelopes, empty-file, blocked-write, transaction-ID structure, recovery and numeric-bound tests.
- CI on final PR #8 head `596b3d82a83d41d78195e740e1f2e637b593a026`: 20 GdUnit4 test cases, 0 errors/failures; headless import and boot/menu smoke test passed. PR #8 was merged by regular merge commit `3b40fc5c9cece14240d2054937b824a8c8b41832`. PR run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202797391; push run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202792568; test artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202517981/artifacts/16713167444.

## Unreleased — Phase 2B economy and autosave

- Made EconomyManager the sole mutation path for Heartlight, materials, artifacts and XP.
- Added validated idempotent transactions with `ok` / `duplicate` / `insufficient` / `invalid` results; persisted balances and transaction IDs together in one schema-v2 save write.
- Added a 1,024-success FIFO transaction-ID retention window, preserving recent duplicate protection across restarts.
- Added 750 ms debounced autosave, scene-change requests, forced flushes on application pause/focus loss/quit and failure logging with retry retention. Added scene-change scheduling and transaction persistence-failure rollback tests.
- Godot CI on final 2B code head `037afe2ae09fa34517dc7a2db33c8871a65a887f`: 33 GdUnit4 tests, 0 errors/failures; push https://github.com/MANayab/LOST-ISLANDS/actions/runs/49273798211 and PR https://github.com/MANayab/LOST-ISLANDS/actions/runs/49273809046.
- Android debug APK PR workflow passed on retry attempt 2: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49273809047; artifact https://github.com/MANayab/LOST-ISLANDS/actions/runs/49273809047/artifacts/16743996812.
- Official Godot 4.8 lifecycle references are recorded in `docs/TECHNICAL_ARCHITECTURE.md`.

## Unreleased — Phase 1 foundation

- Established Godot 4.8 project configuration with portrait orientation and Mobile renderer.
- Added boot flow, minimal menu, settings persistence, local save/backup/migration implementation and economy transaction guard.
- Added development/offline ad and billing adapters; no provider SDKs.
- Added GdUnit4 test suite and GitHub Actions workflows for headless tests and Android debug APK export.
- Added project, technical, design, QA, monetization, roadmap and release documentation.

GitHub Actions verified Godot 4.8 headless import, boot/menu startup and all eight GdUnit4 tests (0 errors/failures). The Gradle debug APK export and debug AAB output check passed; the APK manifest reports min API 29 and target API 36. The AAB check used an ephemeral debug key only; no release signing workflow is included.

## Phase 2B verification closeout (2026-12-14)

- Re-ran the complete suite on PR #9 head `92a9227e4dcc6a60e78d52bf92024b02fc4d24e5`: 33 GdUnit4 cases, 0 errors, 0 failures, 0 flaky, 0 skipped, 0 orphans.
- Push CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49275563432; PR CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49275574262.
- Android debug APK PR run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49275574219; artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49275574219/artifacts/16745310906.
- PR #9 remains open for owner review. No merge, 2C or Phase 3+ work has been started.


## Unreleased — Phase 2C-1 navigation foundation

- Added a screen ID registry, isolated navigation stack and pure BackButtonPolicy.
- Added threaded scene loading, persistent fade overlay and reduced-motion fade shortening (default false: 0.22 s normal, 0.08 s reduced).
- Added explicit boot/menu/playing/paused GameManager state transitions and a typed EventBus for screen/state changes.
- Routed Boot, Main Menu, Settings stub and World Map through SceneManager. World Map is labelled **content pending Phase 4**; Settings controls remain Phase 2C-2.
- Preserved forced autosave flushing before scene changes and confirmed exit. Disabled automatic Android quit-on-Back so the explicit policy handles it.
- Added Phase 2C-1 navigation and lifecycle tests. Final counts and CI evidence are recorded in docs/QA_PLAN.md and docs/CONTINUITY.md after exact-head verification.
- No save schema change; remains v2. No Phase 3+ implementation.


## Phase 2C-1 navigation foundation — verification addendum

- Corrected SceneManager pop-target resolution to use the NavigationStack API and added a regression test.
- Exact code-head `fa23460d919feffe2df2098dc5e8e0a904c44e55`: push Godot CI [49318064221](https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318064221) and PR Godot CI [49318080308](https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318080308) passed 44/44 GdUnit4 cases. PR Android debug APK [49318080336](https://github.com/MANayab/LOST-ISLANDS/actions/runs/49318080336) passed; artifact ID `16768802658`; debug AAB output verification passed.
- Phase 2B's 33 existing tests remain green; Phase 2C-1 adds 11 tests. No coverage percentage is claimed.
- No physical-device test, local Godot run, release signing, schema migration or Phase 3+ work is claimed.


## Unreleased — Phase 2C-2 settings controls

- Replaced the Settings navigation stub with safe-area-aware, scrollable audio, display/accessibility, language and privacy settings controls.
- Added settings validation, persistence, reset-to-default confirmation, AudioManager bus application, shared text-size theme, reduced-motion integration, and provisional graphics runtime mapping (D-011).
- Added dedicated GameEventBus signal tests and SceneManager navigation/modal/quit-confirmation integration coverage. Added consent-gated default-off no-op analytics; settings corruption/default and boot-to-settings restart persistence regression tests.
- No save schema migration, external SDK, paid service, gameplay feature or Phase 3+ implementation.


## Unreleased — Phase 3A pure puzzle core

- Added a pure RefCounted puzzle model, seeded RNG, deterministic generator, chain validator, level schema validator and event-driven puzzle engine.
- Added chain resolution, Burst/Bloom/Prism creation, authored Spark bonus tiles, gravity/refill, deterministic straight-line cascades, move/score/star accounting and shuffle when no valid connected chain remains.
- Implemented collect-energy objective progress. Other objective types remain explicitly marked `logic in Phase 3C`; no rewards are granted by the engine.
- Added five schema-validated JSON level fixtures, 1,000-seed generator invariant testing, deterministic event testing, special-area edge/corner tests and a standalone MainLoop probe.
- Added CI enforcement for zero Node/SceneTree dependencies in puzzle scripts. Save schema remains v2; no new dependencies or Android workflow changes.
- Exact-head CI evidence and per-module counts are recorded in `docs/QA_PLAN.md` and `docs/CONTINUITY.md`.


## Unreleased — Phase 3B puzzle view and touch input

- Added the puzzle screen scene and procedural colour-plus-symbol board rendering, including distinct Burst, Bloom, Prism and Spark markers.
- Added inner-region cell hit testing, single-pointer chain input, diagonal adjacency, live preview, one-step drag-back undo, short-chain cancellation, touch-cancel and focus-loss handling.
- Added ordered engine-event playback using one animation-duration table and the existing reduced-motion setting; input is locked during playback.
- Added moves/score/stars/objective HUD, safe-area-aware layout, pause/result panels, World Map “Play level 1” navigation and D-010 Back routing.
- Added view/input unit coverage, UI load/instantiate guards and a headless scene smoke test through the real engine. No engine logic, workflow, level data, save schema, dependency or reward integration was changed.
- Physical-device touch accuracy, Android Back, safe-area behavior, animation feel and frame rate remain NOT VERIFIED.
