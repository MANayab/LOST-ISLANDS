# Development Roadmap — locked

The phase sequence and titles below are owner-approved and must not be reordered or changed. Phase 0 is complete as recorded by the owner. Phase 1 is complete. Phase 2 is owner-authorized and in progress, delivered as separate reviewed sub-milestones 2A, 2B and 2C. Phase 3 and later remain out of scope until Phase 2 acceptance.

## Phase 0 Research and product specification (done).

- **Objectives:** Establish the approved game concept, platform and commercial constraints.
- **Tasks:** Define the five island identities, Lumi, Heartlight, The Great Silence, approved gameplay systems, offline-first approach and monetization guardrails.
- **Deliverables:** Owner-approved concept baseline and locked roadmap.
- **Dependencies:** Owner/research-lead specification.
- **Acceptance criteria:** Concept and phase order are explicitly approved; original IP and player-respecting monetization constraints are recorded.
- **Tests:** Specification review against owner-approved concept; no software tests.
- **Completion evidence:** Owner supplied the approved concept and locked phase list in the project instructions.
- **Risks:** Unspecified content detail may be incorrectly inferred.
- **Exit conditions:** Owner/research lead confirms the concept baseline and roadmap. **DONE** per owner.

## Phase 1 GitHub repository foundation and Godot project setup.

- **Objectives:** Establish a safe, reproducible Godot Android project foundation on a feature branch, with boot/menu, persistence baseline, economy guard, service boundaries, tests, CI and documentation.
- **Tasks:** Inspect and preserve repository history; verify Godot/Android/Play/test-framework toolchain; configure portrait Mobile-renderer project; add ignore/attribute/export configuration; create boot and minimal functional menu; add thin GameManager, SceneManager, SettingsManager and SaveManager; implement versioned JSON save with checksum, temp-file promotion, backup, corrupt-file preservation and ordered migrations; add settings persistence; add EconomyManager idempotency and non-negative-balance checks; add Null ad/billing adapters; install and licence-record GdUnit4; add unit tests and headless CI; add Android debug APK workflow; write required project documentation.
- **Deliverables:** `project.godot`, scenes/scripts, export preset, GdUnit4 submodule, unit tests, two GitHub Actions workflows, documentation baseline and a reviewable PR.
- **Dependencies:** Phase 0 approval; Godot 4.8 stable and official Android toolchain; owner package/licence decisions (package placeholder approved, no project licence yet).
- **Acceptance criteria:** Repository history preserved; project imports headless; boot reaches functional menu; all eight unit tests pass; CI test report uploaded; Android debug APK exports; no secrets or unlicensed third-party assets; required documents exist; PR targets main with commit list.
- **Tests:** Headless import; eight GdUnit4 unit tests; CI run; Android debug export; manual phone-layout and Back-navigation checks. Physical-device testing is owner-run and must not be claimed otherwise.
- **Completion evidence:** Feature branch `feature/phase1-foundation` was created from the inspected `main` and merged by PR #1 using a regular merge commit `4e838881ee1479c182c427fbdf3d16d3b2b05f66`. Implementation PR CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438 (success; Godot 4.8 checksum, headless import, boot/menu smoke test and 8 GdUnit4 tests passed: 0 errors, 0 failures, 0 skipped). Test report: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189544438/artifacts/16707702141. Android Gradle debug APK export and temporary debug AAB output check passed: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180; APK artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189539180/artifacts/16707596792. Documentation closeout PR #2 merged using regular merge commit `6e0f3c5b9720348e34856b9036e3f890271be0c3`. Final current-main CI: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661 (success; 8 tests, 0 errors, 0 failures, 0 skipped). Final main test report: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49190187661/artifacts/16708280858. APK manifest: minSdk 29, targetSdk 36, compileSdk 36, package placeholder and arm64-v8a. Physical-device checks remain NOT VERIFIED.
- **Risks:** Godot 4.8 is newly released; GdUnit4 compatibility and Android Gradle APK/AAB debug output are verified in CI; Android safe-area behavior still needs device validation; no performance claim is made.
- **Exit conditions:** All acceptance criteria are evidenced, CI is green, and the PR is reviewed and merged using a regular merge commit. **COMPLETE** on 2026-12-14: PR #1 merged as `4e838881ee1479c182c427fbdf3d16d3b2b05f66`; post-merge CI passed at https://github.com/MANayab/LOST-ISLANDS/actions/runs/49189911459.

## Phase 2 Game architecture, navigation, save system and settings.

- **Objectives:** Turn the Phase 1 foundation into a cohesive, maintainable runtime architecture and finish the player-facing navigation, persistence and settings behavior before gameplay systems begin.
- **Tasks:** Confirm module boundaries and manager responsibilities; document the scene graph, navigation routes and transition lifecycle; define the canonical save-data contract, revision policy and ordered migration rules; harden atomic save/backup recovery and failure handling; complete settings semantics and connect persisted master/music/SFX volumes, Low/Medium/High graphics profile and reduced-motion preference to actual runtime behavior; define suspend/resume and Android Back behavior; add architecture-level integration tests and a supported-device validation plan. Exact product-specific values and UX details remain TO BE DEFINED by the research lead in Phase 2.
- **Deliverables:** Architecture and navigation diagrams; modular manager/API contracts; tested full save/load/recovery/migration implementation; functional settings UI wired to audio/rendering/reduced-motion behavior; integration and regression test coverage; updated technical architecture and continuity documentation.
- **Dependencies:** Phase 1 foundation accepted and merged; approved game-design clarifications from the research lead before any unspecified behavior is implemented.
- **Acceptance criteria:** Manager responsibilities and scene routes are documented; all intended navigation paths work without dead ends; save/load preserves profile data across process restarts; interrupted or corrupt writes recover from a valid backup without silently destroying recoverable data; supported migrations preserve compatible progress; settings persist after restart and affect their documented runtime controls; Android Back and suspend/resume return the player to a safe state; automated unit/integration tests pass on the supported Godot version; research lead and owner accept the phase deliverables.
- **Tests:** Unit tests for save envelope validation, checksum, revision, backup rotation, corruption recovery and every migration; settings default/load/save/application tests; scene-navigation tests for each route and Android Back behavior; lifecycle tests for pause/resume; regression run of all Phase 1 tests; manual Android device checks for orientation, safe areas, storage and process restart. Exact fixtures, device matrix and performance budgets are TO BE DEFINED by the research lead in Phase 2.
- **Completion evidence:** TO BE DEFINED during Phase 2; record merged commit SHA, CI run URLs, test counts/artifacts and owner/research-lead acceptance.
- **Risks:** Save migration or backup bugs could lose player progress; Android process termination and storage behavior vary by device; settings that persist but are not applied can mislead players; navigation/back handling can strand or unexpectedly exit the player; expanding architecture prematurely can slow later gameplay work.
- **Exit conditions:** Architecture contracts are approved; navigation, save and settings behavior meet the acceptance criteria; automated regression and manual device checks are documented; no unresolved critical data-loss or navigation defects remain; Phase 2 is accepted before Phase 3 begins.

## Phase 3 Original puzzle engine.

- **Approved scope:** Original match-and-connect puzzle engine.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 3.

## Phase 4 Verdant Haven 3D environment.

- **Approved scope:** Verdant Haven 3D environment.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 4.

## Phase 5 Restoration mechanics.

- **Approved scope:** Island/world restoration mechanics.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 5.

## Phase 6 Lumi companion and creature collection.

- **Approved scope:** Lumi companion and creature collection.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 6.

## Phase 7 Story, quests and progression.

- **Approved scope:** Story, quests and progression.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 7.

## Phase 8 Second island and content expansion.

- **Approved scope:** Second island and content expansion; v1.0 is planned to ship two islands from the approved five-island set.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 8.

## Phase 9 Daily challenges and retention systems.

- **Approved scope:** Daily challenges and retention systems.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 9.

## Phase 10 Monetization and privacy integrations.

- **Approved scope:** Optional rewarded-ad and optional-purchase monetization, privacy integrations; no forced ads or pay-to-win.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 10.

## Phase 11 Android optimization and compatibility.

- **Approved scope:** Android optimization and compatibility.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 11.

## Phase 12 Full QA, security and regression testing.

- **Approved scope:** Full QA, security and regression testing.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 12.

## Phase 13 Production release preparation.

- **Approved scope:** Production release preparation.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 13.

## Phase 14 Google Play closed testing and compliance.

- **Approved scope:** Google Play closed testing and compliance.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 14.

## Phase 15 Production publication.

- **Approved scope:** Production publication.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 15.

## Phase 16 Post-launch monitoring and future island expansions.

- **Approved scope:** Post-launch monitoring and future island expansions.
- **Objectives, tasks, deliverables, dependencies, acceptance criteria, tests, completion evidence, risks and exit conditions:** TO BE DEFINED by research lead before Phase 16.
