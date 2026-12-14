# Continuity — LOST ISLANDS: THE AWAKENING

## Project identity
- Title: LOST ISLANDS: THE AWAKENING
- Studio/publisher: NAYAB GAMES
- Rights notice: `Copyright (c) 2026 NAYAB GAMES. All rights reserved.`
- Android package ID placeholder: `com.nayabgames.lostislands` (pending owner confirmation; permanent after first Play upload).
- Repository: https://github.com/MANayab/LOST-ISLANDS
- Default branch: main
- Phase 1 implementation branch: `feature/phase1-foundation` (merged; retained for audit).
- Latest documentation closeout branch: `docs/phase1-closeout` (merged). Studio identity correction and the tracked-file follow-up sweep are recorded in merged/pending identity PRs; no Phase 2 implementation is active.

## Business objective
Create sustainable Google Play revenue from an original Android game using free/open-source development tools. The only planned mandatory cost is Play Console registration. No paid engine, asset, API, backend or subscription is approved.

## Approved concept
Hybrid 2D+3D adventure/puzzle/world-restoration game. Five islands: Verdant Haven, Whispering Woods, Frostfall Peaks, Ember Kingdom and Celestial Crown; v1.0 ships two. Companion Lumi is a Heartlight spirit. Energy is Heartlight. Central event is The Great Silence. Approved systems: original match-and-connect puzzles, 3D island restoration, creature collection, exploration, story, daily challenges, rewarded ads and optional purchases, offline-first. No forced ads or pay-to-win. Original IP only.

## Technical stack and verified versions
- Godot Engine 4.8 stable (official release 2026-12-10); headless import, boot/menu smoke test and GdUnit4 execution verified in GitHub Actions.
- Mobile renderer selected; performance NOT VERIFIED.
- Android target API 36, minimum API 29; verified from the exported APK manifest. Gradle debug APK and temporary debug AAB export passed in CI.
- Android toolchain baseline from Godot 4.8 docs: OpenJDK 17, command-line tools latest, platform-tools, build-tools 36.1.0, android-36, NDK 29.0.14206865, CMake 3.22.1.
- GdUnit4 v7.0.0 development line pinned at upstream commit 74af94006ed0adb2acc199031469f0b76801c851; MIT; verified running against Godot 4.8 stable in CI.
- GDScript, Godot scenes, JSON save envelope, ConfigFile settings.
- Current Play requirements researched 2026-12-14: target API 36+ and Billing Library 8+ for new submissions/updates.

## Repository structure
- `project.godot`, `export_presets.cfg`, `.gitignore`, `.gitattributes`, `.gitmodules`
- `scenes/boot/Boot.tscn`, `scenes/ui/main_menu.tscn`
- `scripts/core/boot.gd`
- `scripts/dev/install_test_framework.sh`, `scripts/dev/godot-headless`
- `scripts/managers/game_manager.gd`, `scripts/managers/scene_manager.gd`, `scripts/managers/settings_manager.gd`, `scripts/managers/save_manager.gd` (dedicated autoload scripts)
- `scripts/ui/main_menu.gd`
- `scripts/services/ad_service.gd`, `scripts/services/null_ad_service.gd`
- `scripts/services/billing_service.gd`, `scripts/services/null_billing_service.gd`
- `scripts/economy/economy_manager.gd`
- `tests/unit/test_foundation.gd`
- `vendor/gdUnit4-source` (pinned GdUnit4 Git submodule), copied to `addons/gdUnit4` by `scripts/dev/install_test_framework.sh`
- `.github/workflows/ci.yml`, `.github/workflows/android-debug.yml`
- `docs/` project baseline documents
- Empty target directories are intentionally not committed. Puzzle, islands, creatures, quests, assets and integration-test folders will be added only when real approved files exist.

## Current phase
**Phase 1 — GitHub repository foundation and Godot project setup: COMPLETE.** PR #1 was merged to `main` using a regular merge commit `4e838881ee1479c182c427fbdf3d16d3b2b05f66`. Phase 2+ implementation has not started.

## Completed work with evidence

- Owner identity correction (2026-12-14): sole studio/publisher is NAYAB GAMES; README, contribution, art direction and game design studio references and rights notices corrected; Android package ID placeholder changed to `com.nayabgames.lostislands`; D-007 recorded. QA evidence distinguishes the historical APK from the corrected-config export. Superseded studio identity is not associated with this project.
Repository inspection:
- main HEAD at start: `a00934c8328a6efec94e1abe5f0e3f58a9f4c440`.
- Original README was read verbatim: `# LOST-ISLANDS\nTHE AWAKENING\n`.
- Original commit/history preserved; feature branch created from main.

Implementation commits on feature branch:
- `1dfeb2844dc2f37108aa9be855e487bf80456852` — initial project foundation and CI.
- `f46d7a555ca5bd26954eec373498303be728f2e6`, `6efd6fbbf8dc9b3593077308905666befad6075b`, `1dd6075968f69866fa4fe9e949d317b686e64919`, `2049ee5087c43c92dab322e72a9e7430cb9f94b0` — split GameManager, SceneManager, SettingsManager and SaveManager into dedicated autoload scripts.
- `1adf54549d04c5c889d57fa3d22dd6cfeebea387`, `310645ff7d1233c5e6443455dde45704bdf0e343` — update autoload registration and remove the combined script.
- `21ba6aa35c81e40b1858ebfd1d9ec1f677ef9e80` — relocate the upstream test source submodule and materialize the addon under `addons/`.
- `5d2c6b7d5d84f50973f908483dc9b0916da243ff` — normalize JSON numeric values for stable checksum validation.
- `22b7064b99cd11f20ff177f4c50791a0ea3e9422` — align round-trip assertions with Godot JSON numeric decoding.
- `227c8908f77401591b8bdab34006e968e7589132` — add a CI boot/menu smoke test.
- `68a440be8f85c40d88003f76e28dfa2e5f07c62e` — strengthen Android debug workflow setup (export templates, SDK and ephemeral debug signing).
- `8ba4bf77d67bb1765196e4f8a45c27cb8096c4af` — split ad/billing interfaces and development Null adapters into the requested service files.
- `3f22da2c0e7e4c191d31d0ee5d17bab13035e77c` — add a unit test verifying the default Null adapters.
- `41dcf702d8d57935b1cca35636894befecd93e3d` — compute Android display safe-area insets for the menu.
- `7a02f6b624da9f0d601749f5f2e55a15f99224d8` — disable edge-to-edge in the Android preset where supported.
- `a56670dc3ed6dff6c0d4ebd5eeaf429950ed4f5c` — generate an ephemeral random debug-signing password in the Android workflow.

Latest verified implementation head: `e153d8519f7c65fd5de1ed24a21f76277e20ef88`. PR CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438 (success); push CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539207 (success). The PR run verified the Godot 4.8 archive checksum, headless import, boot/menu smoke test and all eight unit tests: 8 test cases, 0 errors, 0 failures, 0 flaky, 0 skipped, 0 orphans. Test report artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438/artifacts/16707702141. Android Gradle debug APK and debug AAB output verification: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180 (success). APK artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180/artifacts/16707596792.

PR #1 merged to main using a regular merge commit `4e838881ee1479c182c427fbdf3d16d3b2b05f66`. Documentation closeout PR #2 merged using regular merge commit `6e0f3c5b9720348e34856b9036e3f890271be0c3`. Final post-merge main CI on current HEAD passed: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661. That run re-verified Godot 4.8 checksum, headless import, boot/menu smoke test and all eight tests: 8 test cases, 0 errors, 0 failures, 0 flaky, 0 skipped, 0 orphans. Test report: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661/artifacts/16708280858.

## Work in progress
- Phase 1 implementation and automated validation are complete on the feature branch.
- PR #1 is merged; `main` head is `4e838881ee1479c182c427fbdf3d16d3b2b05f66` and post-merge CI passed.
- Physical-device validation remains outside this CI evidence and has not been performed.

## Remaining tasks
1. Phase 1 is merged and its post-merge CI is green; no Phase 1 implementation tasks remain.
2. Begin Phase 2 only after the owner explicitly authorizes it.

## Known bugs and limitations
- No local Godot executable was available to the implementation session; validation was performed on GitHub-hosted CI using Godot 4.8 stable.
- Save backup rotation and recovery passed their GdUnit4 tests in CI; physical-device storage behavior remains unverified.
- Android debug APK export passed in CI; APK artifact is available from the run. The debug AAB output check also passed. No release-signed AAB was created.
- Godot logs a non-blocking `No project icon specified` message during Android export; APK/AAB exports still complete. A final original app icon must be designed and approved before release.
- The graphics profile and reduced-motion setting are persisted, but do not yet alter rendering or animation.
- The menu scales DisplayServer safe-area insets into viewport margins and the Android preset disables edge-to-edge where supported; notch/cutout behavior is NOT VERIFIED on a device.
- Null ad/billing adapters intentionally do not provide real integrations.
- Economy transaction history is in-memory only.
- No puzzle, island, creature, quest or gameplay demo feature has been created.

## Test results
- Eight GdUnit4 test cases are authored: save/load round-trip; corrupt-main backup fallback; both-corrupt fresh profile/preservation; v0-to-v1 migration; settings persistence; economy idempotency; negative-balance rejection; default Null service adapters.
- Exact CI test command: `GODOT_REAL_BIN=/tmp/godot/Godot_v4.8-stable_linux.x86_64 GODOT_BIN=scripts/dev/godot-headless bash addons/gdUnit4/runtest.sh -a tests/unit -rd artifacts`.
- Actual result: **8 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans**.
- Headless import: PASSED.
- Boot/menu smoke command: `Godot_v4.8-stable_linux.x86_64 --headless --path . --quit-after 30`; PASSED.
- Latest implementation PR CI run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438 (feature head `e153d8519f7c65fd5de1ed24a21f76277e20ef88`). Latest main-branch verification: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661 (main HEAD `6e0f3c5b9720348e34856b9036e3f890271be0c3`).
- Uploaded test report: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438/artifacts/16707702141.
- Android debug APK Gradle export: PASSED; artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180/artifacts/16707596792.
- Gradle debug AAB output check: PASSED; the temporary debug-signed AAB was deleted after the non-empty-file check.
- Historical Phase 1 APK manifest: minSdk 29, targetSdk 36, compileSdk 36; APK contains arm64-v8a native libraries. Its package metadata predates the identity correction; a fresh Android export is required to verify the corrected placeholder.
- Android workflow run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180 (success).
- Post-merge main CI after PR #1: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189911459 (success, SHA `4e838881ee1479c182c427fbdf3d16d3b2b05f66`).
- Latest main CI after documentation PR #2: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661 (success, main SHA `6e0f3c5b9720348e34856b9036e3f890271be0c3`); 8 tests passed, 0 errors/failures.
- Physical device test: NOT RUN / NOT VERIFIED.

## Architecture decisions
See [DECISIONS.md](DECISIONS.md): D-001 engine; D-002 test framework; D-003 renderer; D-004 package ID; D-005 licence; D-006 save format. Package placeholder is `com.nayabgames.lostislands`, pending owner confirmation and permanent after first Play upload. No project LICENSE file is added; all rights reserved.

## Risks
- Godot 4.8 is newly released; official archive/template checksums and actual Gradle debug APK plus debug AAB output have now been verified in CI.
- The export reports a missing project icon; a final original icon remains a release-preparation task.
- GdUnit4's published compatibility list reaches 4.8.dev7; the pinned framework also passed the actual Godot 4.8 stable CI run.
- Debug export passed with the selected Android SDK packages; physical-device installation, runtime compatibility and safe-area behavior remain unverified.
- Performance cannot be judged without representative-device profiling.
- No project licence has been granted; external contributions are not authorized.
- The repository is public: every committed file is world-readable. No credentials or private data may be committed. Git LFS is not configured; binary assets are not yet present.

## NEXT EXACT TASK
Phase 2 — Game architecture, navigation, save system and settings. Wait for explicit owner authorization before starting any Phase 2 implementation.

## Instructions for the next session
1. Fetch latest `main`; Phase 1 branch `feature/phase1-foundation` is merged and must not be treated as an active work branch.
2. Inspect workflow run status for the latest feature-branch SHA before editing.
3. If tests fail, reproduce with Godot 4.8 stable and pinned GdUnit4 submodule; report exact failure output.
4. Do not claim a test, import, APK export or device test passed without evidence.
5. Phase 1 PR #1 and documentation closeout PR #2 are merged; create a new focused feature branch from current `main` for future authorized work.
6. Do not add a project licence, paid service, real ad/billing SDK, secret, keystore or Phase 2+ gameplay.
7. After Phase 1 CI and acceptance are green and the PR is merged, the next roadmap phase is Phase 2: Game architecture, navigation, save system and settings.
