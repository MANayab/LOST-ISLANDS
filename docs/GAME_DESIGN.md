# Game Design — approved concept baseline

## Product identity

- Title: LOST ISLANDS: THE AWAKENING
- Studio: NAYAB GAMES
- Genre: hybrid 2D+3D adventure, puzzle and world-restoration game.
- Platform: Android first.
- Business objective: sustainable revenue from a Google Play release using free/open-source development tools and optional, player-respecting monetization.

## Premise

The world has been affected by **The Great Silence**. The player explores and restores five islands with Lumi, a Heartlight spirit. The approved island names are:

1. Verdant Haven
2. Whispering Woods
3. Frostfall Peaks
4. Ember Kingdom
5. Celestial Crown

The v1.0 release is planned to contain two islands. Which second island is selected and its full content scope are TO BE DEFINED by the research lead before the relevant content phase.

## Approved systems

- Original match-and-connect puzzles.
- 3D island exploration and restoration.
- Lumi as the Heartlight companion.
- Creature collection.
- Story, quests and progression.
- Daily challenges.
- Heartlight as the energy resource.
- Offline-first play.
- Rewarded-ad opportunities and optional purchases, without forced ads or pay-to-win design.

## Player experience principles

- Exploration and restoration should be meaningful rather than decorative.
- Puzzle rules, creature behavior, progression balance and narrative delivery must be original.
- The game should remain useful when offline; any future online-dependent feature must degrade gracefully.
- Purchases are optional. No forced advertisements and no pay-to-win advantage.

## Not yet specified

Detailed puzzle rules, island level layouts, creature roster, character dialogue, quest writing, economy rates, session lengths, accessibility requirements and the v1.0 island pair are TO BE DEFINED by the research lead before their respective implementation phases. This baseline did not itself authorize later implementation; the Phase 3A mechanics below are owner-authorized.


## Phase 3A — Heartlight connect-chain puzzle rules

### Board and tile model
- Boards are rectangular, from 6×6 through 9×9.
- Each generated level uses 6–8 Heartlight tile types. Tiles have a stable per-board ID, a type, a special kind and an energy value.
- A move is a player-drawn chain, not a swap. Consecutive selected tiles must be adjacent in any of the eight directions, including diagonals.
- A valid chain contains at least three tiles, all of one type, with no repeated tile and no out-of-bounds or empty cell.
- The seeded generator guarantees at least one available drag chain: a bent three-tile shape. It also prevents automatic horizontal or vertical runs of three or more at initial generation. “Pre-resolved chain” in this engine means an automatic straight-line match; a connected drag chain remains a player action and is not auto-cleared at board creation.

### Chain scoring and special creation
- Each accepted selected tile adds 10 base points. Each energy unit collected from a cleared tile adds another 10 points.
- A normal tile contributes 1 energy. A Spark contributes 5 energy when it is cleared.
- A chain of 3 clears every selected tile.
- A chain of 4 creates a Burst at the final selected tile; the other selected tiles clear.
- A chain of 5 creates a Bloom at the final selected tile; the other selected tiles clear.
- A chain of 6 or more creates a Prism at the final selected tile; the other selected tiles clear.
- If the final selected tile already contains a special, that existing special is preserved and activated; a second special is not placed over it. Newly created specials do not activate during the move that creates them.

### Special tile trigger and clear rules
- A special activates only when it is included in the player's selected chain. A special removed as collateral by another special's clear area does not chain-react.
- **Burst:** clears the full row or full column containing it. Orientation is selected from the first-to-last chain displacement: horizontal when the absolute column displacement is greater than or equal to the absolute row displacement; otherwise vertical.
- **Bloom:** clears every tile on the board whose type matches the Bloom tile's type, including the Bloom tile itself.
- **Prism:** clears the 3×3 square centered on the Prism, clipped to the board edges.
- **Spark:** a seeded bonus tile authored by its cell index in level data. When selected in a valid chain, it clears only itself and contributes 5 energy. It has no area effect.

### Gravity, refill and cascades
- After each clear batch, surviving tiles fall toward the bottom of their column while preserving their relative order. Empty cells are refilled from the top using the level's deterministic seeded random stream.
- After a refill, horizontal and vertical runs of three or more equal tile types resolve automatically as cascades. Diagonal connected groups are not automatic cascades; they require a player-drawn chain.
- Cascade steps are resolved in a fixed scan order (rows first, then columns; tile indices sorted before clear), with a 100-step safety limit. The engine emits an ordered event list for the view layer; it does not animate or render those events.

### Moves, score, stars and shuffle
- Only an accepted chain consumes one move. Invalid chains and attempts after the move limit do not consume moves.
- Each level supplies its move limit and three strictly ascending score thresholds. Reaching the first, second or third threshold awards 1, 2 or 3 stars respectively.
- If the board has no connected same-type chain of three or more, the engine deterministically regenerates a valid board from the next RNG value and emits a shuffle event.

### Objective and reward boundaries
- **Collect energy** is implemented: each cleared normal tile contributes 1; each cleared Spark contributes 5; progress is capped only by the level target for completion reporting.
- **Break crystals**, **clear vines**, **match runes**, **free creatures** and **connect water** are accepted objective data types, each explicitly marked `logic in Phase 3C`. Their gameplay logic is not implemented in Phase 3A; a level containing any deferred objective is never reported complete by this engine.
- The engine does not grant Heartlight, inventory, purchases, drops or any other reward. A later progression/reward caller must validate level completion and pass a unique transaction ID to `EconomyManager.apply_transaction(transaction_id, source, deltas)`. The puzzle engine does not call EconomyManager.

### Level data and sample fixtures
- JSON schema version 1 stores the level ID, board dimensions, tile-type count, seed, move limit, three star thresholds, objective entries and optional Spark cell indices.
- `LevelDataValidator` validates the structure, ranges and objective implementation markers before a `PuzzleEngine` instance is initialized.
- Five authored JSON examples live in `data/levels/level_001.json` through `level_005.json`. They are fixtures, not the first 20 production levels; the first 20 real levels remain Phase 3C work.
