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

Verified 2026-12-14 in GitHub Actions on feature head `1c190b0b7053c964dd927938e758bb075bf26334`: 8 test cases, 0 errors, 0 failures, 0 flaky, 0 skipped and 0 orphans. Headless import and boot/menu smoke test also passed. PR run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49188936078. Test report artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49188936078/artifacts/16707033623.

## Headless project validation

```sh
godot --headless --editor --path . --import
```

Then run the project with Godot to inspect boot and menu behavior. Headless import and boot/menu startup were executed in CI; interactive UI inspection and physical-device startup are NOT VERIFIED.

## Android validation

Verified 2026-12-14 in GitHub Actions on feature head `1c190b0b7053c964dd927938e758bb075bf26334`: Gradle debug APK export passed and uploaded artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49188929903/artifacts/16707477217. A second Gradle export-format check switched the preset to AAB, ran Godot's debug export, and passed a non-empty-file check; the temporary debug AAB was deleted after verification. This is not a release-signed AAB. The historical APK manifest predates the studio identity correction and does not verify the current package placeholder. The Android debug APK and temporary debug AAB export were re-run successfully on corrected main in workflow run 49191782226; a separate manifest inspection is not recorded. Run: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49188929903.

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
