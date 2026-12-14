# Changelog

All notable project changes are recorded here. The project has not made a public gameplay release.

## Unreleased — Phase 2A save schema

- Added a pure typed save schema v2 with section/type/range validation and ordered v0 → v1 → v2 migrations.
- Preserved Phase 1 schema-v1 player data during migration by mapping Heartlight and retaining the complete original payload under `legacy_phase1`.
- Integrated schema validation and corrupt-main/backup recovery into SaveManager; stale temporary writes are ignored and invalid save files are preserved.
- Added a Phase 1-format fixture and load/rewrite regression test, plus malformed/missing/wrong-type envelopes, empty-file, blocked-write, transaction-ID structure, recovery and numeric-bound tests.
- CI on PR #8 current head `072a253fcb97e72203c87c0bf6e80e9dd35039a0`: 20 GdUnit4 test cases, 0 errors/failures; headless import and boot/menu smoke test passed. PR remains open for owner review. PR run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202656672; push run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202651554; test artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49202651554/artifacts/16713172750.

## Unreleased — Phase 2B economy and autosave

- Made EconomyManager the sole mutation path for Heartlight, materials, artifacts and XP.
- Added validated idempotent transactions with `ok` / `duplicate` / `insufficient` / `invalid` results; persisted balances and transaction IDs together in one schema-v2 save write.
- Added a 1,024-success FIFO transaction-ID retention window, preserving recent duplicate protection across restarts.
- Added 750 ms debounced autosave, scene-change requests, forced flushes on application pause/focus loss/quit and failure logging with retry retention.
- Godot CI on current code head `2ee093be38dffda8b96bc909be503f45eee931ff`: 31 GdUnit4 tests, 0 errors/failures; push https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271856906 and PR https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271869623.
- Android debug APK PR workflow passed: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271869666; artifact https://github.com/MANayab/LOST-ISLANDS/actions/runs/49271869666/artifacts/16742958574.
- Official Godot 4.8 lifecycle references are recorded in `docs/TECHNICAL_ARCHITECTURE.md`.

## Unreleased — Phase 1 foundation

- Established Godot 4.8 project configuration with portrait orientation and Mobile renderer.
- Added boot flow, minimal menu, settings persistence, local save/backup/migration implementation and economy transaction guard.
- Added development/offline ad and billing adapters; no provider SDKs.
- Added GdUnit4 test suite and GitHub Actions workflows for headless tests and Android debug APK export.
- Added project, technical, design, QA, monetization, roadmap and release documentation.

GitHub Actions verified Godot 4.8 headless import, boot/menu startup and all eight GdUnit4 tests (0 errors/failures). The Gradle debug APK export and debug AAB output check passed; the APK manifest reports min API 29 and target API 36. The AAB check used an ephemeral debug key only; no release signing workflow is included.
