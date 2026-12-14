# LOST ISLANDS: THE AWAKENING

**SAYANJALI GAMES**

LOST ISLANDS: THE AWAKENING is an original hybrid 2D+3D Android adventure, puzzle and world-restoration game. Players explore five distinct islands—Verdant Haven, Whispering Woods, Frostfall Peaks, Ember Kingdom and Celestial Crown—with Lumi, a Heartlight spirit, while uncovering the mystery of The Great Silence. Version 1.0 is planned to ship two islands. Its approved systems include original match-and-connect puzzles, 3D island restoration, creature collection, exploration, story progression and daily challenges. The game is designed offline-first, with optional rewarded ads and optional purchases; no forced ads or pay-to-win mechanics.

## Project status

Phase 1 foundation has been merged to `main`. This repository is not a playable content release. The current build is limited to boot, a minimal functional menu, settings persistence, save infrastructure and economy primitives. Puzzle, island, story and collection gameplay are scheduled for later roadmap phases.

## Technology

- Godot Engine 4.8 stable; Mobile renderer selected, device performance not yet measured.
- GDScript and native Godot scenes/resources.
- Android export through Gradle; Android target API 36, minimum API 29 (verified APK manifest).
- OpenJDK 17 and Android SDK command-line tools.
- GdUnit4 test framework (MIT), pinned under `vendor/gdUnit4-source` and materialized into `addons/gdUnit4` for Godot.
- JSON local save data with schema versioning, SHA-256 corruption detection and backup recovery.

All engine, framework and Android toolchain decisions are recorded in [docs/DECISIONS.md](docs/DECISIONS.md).

## Run locally

1. Install Godot 4.8 stable and its matching export templates.
2. Clone with the test framework submodule:
   `git clone --recurse-submodules https://github.com/MANayab/LOST-ISLANDS.git`
3. Open the repository folder in Godot, or run:
   `godot --path .`
4. Android Gradle export additionally requires OpenJDK 17 and the Android SDK packages listed in [docs/DECISIONS.md](docs/DECISIONS.md).

## Run tests

After installing Godot 4.8 and initializing submodules:

```sh
git submodule update --init --recursive
bash scripts/dev/install_test_framework.sh
godot --headless --editor --path . --import
GODOT_REAL_BIN=/path/to/godot GODOT_BIN=scripts/dev/godot-headless bash addons/gdUnit4/runtest.sh -a tests/unit -rd artifacts
```

GitHub Actions has verified Godot 4.8 headless import, boot/menu startup and all eight GdUnit4 tests (0 errors/failures). The Android Gradle debug APK and a debug AAB output check also passed; the APK manifest was inspected (package ID placeholder, min API 29, target API 36, arm64-v8a). The AAB check used only an ephemeral debug key and is not a release-signed AAB. Local GUI/device execution remains NOT VERIFIED; see [docs/CONTINUITY.md](docs/CONTINUITY.md).

## Roadmap and project documents

- [Development roadmap](docs/DEVELOPMENT_ROADMAP.md)
- [Game design](docs/GAME_DESIGN.md)
- [Technical architecture](docs/TECHNICAL_ARCHITECTURE.md)
- [Art direction](docs/ART_DIRECTION.md)
- [Monetization](docs/MONETIZATION.md)
- [QA plan](docs/QA_PLAN.md)
- [Release checklist](docs/RELEASE_CHECKLIST.md)
- [Decision records](docs/DECISIONS.md)
- [Asset licence register](docs/ASSET_LICENSES.md)

## Rights notice

Copyright (c) 2026 SAYANJALI GAMES. All rights reserved.

No open-source project licence has been granted. The repository is public for project collaboration and review, but public visibility does not grant permission to copy, modify, distribute or commercially use its contents. Revisit the licence and contribution policy before accepting external contributions or making a release.
