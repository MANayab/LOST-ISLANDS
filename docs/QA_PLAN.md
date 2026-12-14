# QA Plan — Phase 1 baseline

## Verification principles

A test is passing only when its command has actually run and its output is captured. Do not infer success from code review or a workflow file. Mark unavailable checks NOT VERIFIED.

## Phase 1 automated unit coverage

The GdUnit4 suite in `tests/unit/test_foundation.gd` covers:

1. Save/load round-trip.
2. Corrupt main save falls back to the backup.
3. Corrupt main and backup create a fresh profile while preserving the corrupt main file.
4. v0-to-v1 save migration.
5. Settings persistence.
6. Economy transaction idempotency.
7. Rejection of a transaction that would create a negative balance.
8. GameManager defaults to NullAdService and NullBillingService.

Command:

```sh
GODOT_REAL_BIN=/path/to/godot GODOT_BIN=scripts/dev/godot-headless bash addons/gdUnit4/runtest.sh -a tests/unit -rd artifacts
```

Verified 2026-12-14 in GitHub Actions: 8 test cases, 0 errors, 0 failures, 0 flaky, 0 skipped and 0 orphans. Headless import and boot/menu smoke test also passed. PR run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49184474784. Test report: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49184474784/artifacts/16705617320.

## Headless project validation

```sh
godot --headless --editor --path . --import
```

Then run the project with Godot to inspect boot and menu behavior. Neither import nor interactive startup has been executed in this environment.

## Android validation

The manual/CI export target is a debug APK. The Android workflow installs JDK 17 and the SDK packages recorded in DECISIONS.md, imports the project, installs the Gradle build template and runs Godot's Android debug export. Export is NOT VERIFIED until the workflow produces an artifact.

No physical-device test is claimed.

## Manual acceptance checks

- Portrait orientation and layout at representative phone aspect ratios.
- Android system bars/cutouts and safe content insets.
- Continue, New Game, Settings, persistence after process restart.
- Android Back behavior.
- Save corruption and backup recovery on-device.
- Low/Medium/High graphics settings are persisted; actual rendering effects are not yet implemented.
- Reduced-motion preference is persisted; animation behavior is not yet implemented.

## Later QA

Performance budgets, device matrix, accessibility, gameplay balance, purchase flows, ad behavior, privacy review, security testing and release regression coverage are TO BE DEFINED by the research lead before their respective roadmap phases.
