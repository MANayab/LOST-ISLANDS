# Release Checklist — not a release authorization

This document is a planning checklist only. Phase 1 does not produce a signed release bundle and does not authorize Play publication.

## Before release work

- [ ] Owner confirms final package ID. Current placeholder: `com.nayabgames.lostislands`.
- [ ] Owner selects project licence and contribution/IP policy.
- [ ] Review current Google Play target API policy; API 36+ is the verified baseline as of 2026-12-14.
- [ ] Create and approve the original Android launcher/app icon; Godot currently logs a non-blocking missing-project-icon message during debug export.
- [ ] Review current Google Play Billing Library support; v8 is the minimum supported baseline on 2026-12-14 because v7's new-app/update deadline passed on 2026-08-31. Re-check before Phase 10.
- [ ] Complete privacy/data-safety, content rating, ads declaration and purchase disclosures.
- [ ] Confirm all assets have commercial-use rights and entries in ASSET_LICENSES.md.
- [ ] Complete QA, security, performance and device compatibility phases.
- [ ] Confirm offline behavior and graceful network failure.
- [ ] Verify restore/refund/revocation behavior before enabling purchases.

## Signed AAB workflow plan (deferred)

A signed-AAB GitHub Actions workflow is explicitly NOT part of Phase 1. A temporary debug-signed AAB export was exercised only to verify Gradle AAB output; it was not uploaded as a release artifact and was deleted after the check.

When authorized in the release-preparation phase:

1. Use the verified Godot stable version and matching export templates.
2. Build the Android App Bundle through Godot's Gradle export path.
3. Keep keystore and passwords outside the repository in owner-managed GitHub Actions secrets or protected environment secrets.
4. Never write signing material to logs, artifacts, source files or export preset files.
5. Use least-privilege access and protected environments for signing.
6. Verify the AAB signature and inspect package ID, version code, min/target SDK and native ABI.
7. Upload only to the intended Play testing track after explicit owner approval.

No secrets or keystores are created or requested in this phase.

## Current Phase 1 evidence

- Android debug APK workflow exists at `.github/workflows/android-debug.yml`.
- Gradle debug APK workflow passed on implementation head `e153d8519f7c65fd5de1ed24a21f76277e20ef88`: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180.
- Debug APK artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180/artifacts/16707596792.
- Historical APK manifest inspection: minSdk 29, targetSdk 36, compileSdk 36, arm64-v8a. The APK predates the identity correction; rerun Android export to verify the corrected placeholder.
- Temporary debug AAB export-format check passed in the same run; run details: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180. No release-signing workflow exists by design.
- No physical-device or Play Console test is claimed.

## Merge and final main verification

- Phase 1 implementation PR #1 merged by regular merge commit `4e838881ee1479c182c427fbdf3d16d3b2b05f66`.
- Documentation closeout PR #2 merged by regular merge commit `6e0f3c5b9720348e34856b9036e3f890271be0c3`.
- Final main-branch Godot CI passed on `6e0f3c5b9720348e34856b9036e3f890271be0c3`: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661.
