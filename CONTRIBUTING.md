# Contributing

**Project:** LOST ISLANDS: THE AWAKENING  
**Studio:** SAYANJALI GAMES

## Current contribution status

The repository is public, but the owner has not granted an open-source licence. All rights are reserved. Do not assume that public access grants permission to reuse, redistribute or create derivative works. External contributions are not currently invited; the owner must establish a contribution and intellectual-property policy before accepting them.

## Engineering workflow

When contribution is authorized:

1. Start from the latest `main`.
2. Create a focused feature branch.
3. Keep changes within the approved roadmap phase and task scope.
4. Use small, reviewable commits with conventional commit messages.
5. Add or update GdUnit4 tests for behavior changes.
6. Run headless import and relevant tests; report exact commands and output.
7. Open a pull request to `main` with scope, evidence, limitations and risks.
8. Do not merge without the owner's approval or a specific self-merge authorization.

## Public repository security

Never commit passwords, API keys, signing keys, keystores, certificates, private user data, real analytics identifiers or secrets. Do not put signing credentials in `export_presets.cfg`. Use local ignored files and owner-managed CI secrets only when a future approved workflow requires them.

## Scope and originality

The approved concept and phase sequence in [DEVELOPMENT_ROADMAP.md](docs/DEVELOPMENT_ROADMAP.md) are locked. Do not implement later-phase features early. Create original IP; do not copy another game's art, interface, story, assets or branding.

## Code expectations

- Prefer clear, small GDScript units and explicit data contracts.
- Keep persistence schema changes versioned and migration-tested.
- Preserve offline-first behavior.
- Never allow economy operations to create negative balances or apply the same transaction twice.
- Treat all user-visible purchase/ad integrations as future approved work; no SDK is part of Phase 1.

## Licence

No project licence file is present. Copyright (c) 2026 SAYANJALI GAMES. All rights reserved.
