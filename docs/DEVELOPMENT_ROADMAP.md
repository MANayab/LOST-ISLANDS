# Development Roadmap — locked

The phase sequence and titles below are owner-approved and must not be reordered or changed. Phase 0 is complete as recorded by the owner. Only Phase 1 is in scope for the current implementation session.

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
- **Completion evidence:** Feature branch `feature/phase1-foundation`; current CI run for commit `1818a9a1f570a6ffd5af68037b13bcd08309e165`: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49184555134. Godot 4.8 archive checksum, headless import, boot/menu smoke test and eight GdUnit4 tests passed (0 errors, 0 failures, 0 skipped); report artifact: https://github.com/MANayab/LOST-ISLANDS/actions/runs/49184555134/artifacts/16704888520. Android debug APK export remains NOT VERIFIED. PR #1: https://github.com/MANayab/LOST-ISLANDS/pull/1.
- **Risks:** Godot 4.8 is newly released; Android Gradle export is not yet empirically verified; test-framework compatibility needs CI confirmation; Android safe-area behavior needs device validation; current shared autoload script is intentionally minimal and may need modularization.
- **Exit conditions:** All acceptance criteria are evidenced, CI is green, the PR is reviewed and merged using a regular merge commit. Until then Phase 1 is **INCOMPLETE**.

## Phase 2 Game architecture, navigation, save system and settings.

- **Objectives:** Refine the foundation into stable, documented runtime architecture before gameplay systems begin.
- **Tasks:** Define module boundaries and ownership; formalize scene/navigation graph and transition lifecycle; define save-data contracts and migration policy; harden backup/restore and failure handling; define settings semantics and connect persisted settings to audio, rendering and reduced-motion behavior; define application lifecycle handling for suspend/resume and Android Back; establish architecture-level test fixtures.
- **Deliverables:** Approved architecture diagrams/contracts, modular managers, navigation implementation, full save-system specification and implementation, complete settings UI and automated regression tests.
- **Dependencies:** Phase 1 accepted and merged; research-lead clarification where product behavior is not specified.
- **Acceptance criteria:** TO BE DEFINED by research lead before Phase 2.
- **Tests:** TO BE DEFINED by research lead before Phase 2.
- **Completion evidence:** TO BE DEFINED by research lead before Phase 2.
- **Risks:** TO BE DEFINED by research lead before Phase 2.
- **Exit conditions:** TO BE DEFINED by research lead before Phase 2.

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
