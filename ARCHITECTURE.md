# Memory Arena — Architecture (MVP 2)

Technical blueprint for Godot 4. Battle rules: [GAME_DESIGN.md](GAME_DESIGN.md). Run/map: [GAME_PROGRESSION_ELEMENTS_DESIGN.md](GAME_PROGRESSION_ELEMENTS_DESIGN.md). Build order: [WORK_PLAN.md](WORK_PLAN.md).

**Godot project root:** `memory-game/`  
**MVP 1 reference:** [archive/MVP_1/](archive/MVP_1/)

---

## Design shifts from MVP 1

| MVP 1 | MVP 2 |
|-------|-------|
| 4×4, match by unique `pair_id` | 6×6, match by **effect + affiliation**; duplicates allowed |
| One enemy on `Combat` | `Combat` owns a roster of `Enemy` (`RefCounted`) |
| Mismatch only | Four resolve outcomes |
| Shared SVG icons + tinted faces | Per-(effect, color) PNG tile art |

---

## Godot concepts (short)

- **Scene tree** — nodes and ownership
- **States** — what am I allowed to do now? (`enum` + `match`)
- **Signals** — what just happened? (decouple Board from Combat)
- Prefer composition: `Enemy` data managed by `Combat`, not one giant script

---

## Scene tree (battle)

```
Main (Node2D)                  ← wires systems; later instanced by Run
├── Board (Node2D)             ← 6×6 grid, deal, reveal FSM, resolve
│   └── Tile (×36)             ← effect + affiliation art + visual states
├── Selector (Node2D)          ← grid cursor, move cooldown, speed stacks
├── Combat (Node)              ← player HP, mana, enemy roster, money, win/lose
├── EffectResolver (Node)      ← Tile.Effect → apply to Combat / Selector
└── HUD (CanvasLayer)          ← right paper rail: player vitals, Threats (EnemyHudRow), mana, buffs, log, end overlay
```

### Responsibilities

| Node | Owns | Does not own |
|------|------|----------------|
| **Board** | Grid, deal pool, selection FSM, resolve outcome, tile lockouts | Player HP, mana, enemy timers |
| **Tile** | Visual state, `pair_effect_id`, `pair_color_id`, fade tweens | Global match rules |
| **Selector** | Grid position, move CD, speed stacks | Reveal rules |
| **Combat** | Player HP, mana, bonus attack, enemy roster, money | Pair meanings |
| **Enemy** | Own HP, cooldown, damage, special | Board |
| **EffectResolver** | Map effect → calls on Combat / Selector | Stack storage |
| **HUD** | Display + combat log | Game rules |
| **Run** (later) | Map, loadout, shop | Tile matching |

---

## Tile & match data

Shared enums live on `Tile`:

```gdscript
Tile.Effect { ATTACK, HEAL, SLOW, SPEED, UPGRADE }
Tile.Affiliation { BLUE, YELLOW, PURPLE, ORANGE }
```

Deal entries are `Vector2i(effect, affiliation)`. True pair = same effect **and** same affiliation. Duplicates of a signature are allowed.

`Board.STARTING_PAIRS` is the locked 18-pair composition. Composition table: [GAME_DESIGN.md](GAME_DESIGN.md).

Art lookup: `Tile.TILE_ART[Vector2i(effect, affiliation)]` → `assets/tiles/{color}-{effect}.png` (256×256, mipmaps on).

---

## Board selection states

```
IDLE → ONE_SELECTED → resolve → IDLE
```

### Resolve signals

| Outcome | Board emits | Listeners today |
|---------|-------------|-----------------|
| True pair | `pair_matched(effect_id)` | EffectResolver |
| Color match | `color_matched(color_id)` | Main → hurry + mana |
| Icon-only | `icon_only_matched` | DebugLog |
| Full miss | `pair_mismatched` | DebugLog |
| Board empty / redealt | `board_cleared` / `board_dealt` | None yet |

Board owns the classification. Non-pairs call `grey_and_fade` with the matching duration.

---

## Combat & enemies

### Player

- HP / max HP
- Mana 0..100 → on full, **autofire** bonus attack at **default target**, reset to 0
- Attack bonus from Upgrade pairs

### Default target (MVP 2)

**First living enemy** in `Combat.enemies`. Explicit targeting is a later milestone.

### Enemy unit (`RefCounted`)

| Field | Role |
|-------|------|
| `hp` / `max_hp` | |
| `interval` / `timer` | Baseline seconds; timer counts up |
| `damage` | Normal swing |
| `special` | `NONE` / `ARMOR` / `HEAL` / `STRIKE` |
| `attacks_until_special` | Swings before the special bar starts |

`Enemy.advance(delta, slow_multiplier) -> Enemy.Action` returns a typed result (`attack`, `armor`, `heal`, `special_damage`). Combat applies it.

Slow applies to **all living enemies**. Color-match hurry advances every living enemy's active timer.

On death: +money, `enemy_defeated`, and if none left → `all_enemies_defeated`.

Profiles: [ENEMIES.md](ENEMIES.md).

---

## Mana

| Event | Mana |
|-------|------|
| Color match | += 25 |
| Bar full | Autofire bonus attack (= player attack damage); reset to 0 |

HUD listens to `mana_changed`.

---

## Signals (battle, current)

| Signal | Emitter | Listeners |
|--------|---------|-----------|
| `pair_matched(effect_id)` | Board | EffectResolver |
| `color_matched(color_id)` | Board | Main |
| `icon_only_matched` / `pair_mismatched` | Board | DebugLog |
| `board_cleared` / `board_dealt` | Board | DummyPlayer (board_dealt clears memory) |
| `hp_changed` | Combat | HUD |
| `mana_changed` | Combat | HUD |
| `money_changed` | Combat | HUD |
| `combat_log(description)` | Combat / EffectResolver path | HUD (last 4 lines) |
| `player_damaged` / `player_healed` | Combat | DebugLog |
| `enemy_damaged` | Combat | DebugLog (`dmg_dealt`) |
| `enemy_defeated` / `bonus_attack_fired` | Combat | DebugLog |
| `player_defeated` / `all_enemies_defeated` | Combat | Main end overlay + DebugLog via Main |

---

## Combat log

HUD keeps the last **4** lines. Same-frame events (hit + kill gold, bonus attack + hit) all stay readable. Hit lines report **damage that got through armor**.

---

## Run layer (later)

```
Run (Node)
├── MapView
├── Loadout / PairPool
└── Battle instance (packed scene) with BattleConfig
```

Battle receives a config (player stats, enemy roster, pair pool). Do not entangle map UI into Board.

---

## Balance tools

**Milestone done.** How to run + BT-3 baseline: [BALANCE_TOOLS.md](BALANCE_TOOLS.md). Checklist: [WORK_PLAN.md](WORK_PLAN.md).

| Piece | Role |
|-------|------|
| **`DebugLog` (Autoload)** | Always-on counters + session win/loss; versioned Output; survives scene reload |
| **`DummyPlayer`** | Perfect-memory bot via `Board.try_reveal_at`; batch at `Engine.time_scale` 10× |
| **`Board.try_reveal_at`** | Public reveal API for human Space and bot |
| **Roster exports** | `Combat.roster_mode` / `fixed_roster` for fixed matchups |

Dummy off by default (Main Inspector). Bot win rate is a ceiling — confirm Step 10 tunes by hand at 1×. Bot-only edits do not bump `config/version`.

---

## Folder structure

```
Memory-Game/
├── GAME_DESIGN.md
├── ARCHITECTURE.md
├── WORK_PLAN.md
├── BALANCE_TOOLS.md
├── ENEMIES.md
├── GAME_PROGRESSION_ELEMENTS_DESIGN.md
├── archive/MVP_1/
└── memory-game/
    ├── assets/tiles/          ← PNG art + EFFECT_MAP.md
    ├── scenes/
    │   ├── main/
    │   ├── board/
    │   ├── selector/
    │   └── ui/
    └── scripts/
        ├── board/
        ├── tile/
        ├── combat/            ← Combat + Enemy
        ├── effects/
        ├── selector/
        ├── ui/
        └── debug/             ← DebugLog (autoload) + DummyPlayer
```

---

## Open choices (decide when coding)

| Topic | Lean |
|-------|------|
| Enemy representation | `RefCounted` list in Combat (done) |
| Color-match hurry | All living (done) |
| Icon-only / miss hurry | None until playtest says otherwise |
| Deal algorithm | `STARTING_PAIRS` table (done); may become a Resource later |

---

*Update with structure changes. Rules changes go in GAME_DESIGN.md / GAME_PROGRESSION_ELEMENTS_DESIGN.md.*
