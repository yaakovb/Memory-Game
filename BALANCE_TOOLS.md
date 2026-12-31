# Balance Tools

Measure the current fight with structured logs and a rule-based bot so Step 10 tuning is driven by data.

Full checklist: [WORK_PLAN.md](WORK_PLAN.md). Architecture notes: [ARCHITECTURE.md](ARCHITECTURE.md).

**Status:** **Done** (BT-0…BT-3). Bot pace/memory proxy tuning is optional follow-up, not part of this milestone.

---

## Goals

- Always-on **DebugLog** (human and bot) with **game version** on every summary
- **DummyPlayer** with perfect memory: finish known true pairs, else explore; never seek color matches
- When the dummy is on, `Engine.time_scale` is **10×** so a ~1 minute fight takes ~6 s wall-clock (~10 fights per real minute)
- Bot and human share `Board.try_reveal_at` (same resolve path as Space)

Bot win rate is a **ceiling** (perfect memory). Confirm number changes by hand at 1×.

---

## Game version

Set in `memory-game/project.godot`:

```
config/version="0.2.0"
```

DebugLog reads `application/config/version`. Bump this when **player-facing balance or rules** change (enemy stats, lockouts, mana, pair table, damage, etc.) so Output batches stay comparable.

**Do not bump the version for DummyPlayer / bot-only tuning** (think delay, memory rules, batch exports, log formatting). That is fine-tuning the measurement tool, not the game. Hand and bot rows under the same version stay comparable; note bot settings in the snapshot text instead.

---

## DebugLog (always on)

Autoload: `DebugLog` → `scripts/debug/debug_log.gd`.

Survives `reload_current_scene()` so session totals accumulate across a dummy batch.

### Per-battle counters

| Event | Source |
|-------|--------|
| True pair | `Board.pair_matched` |
| Color match | `Board.color_matched` |
| Icon-only | `Board.icon_only_matched` |
| Full miss | `Board.pair_mismatched` |
| **flips** | `pairs + color + icon_only + miss` (one completed two-tile resolve) |
| Damage dealt | `Combat` after enemy hit |
| Damage taken | `Combat.damage_player` |
| Heals (`heals=`) | **Player** heals only (`Combat.heal_player`). Cleric ally heals are not counted here. |
| Bonus attacks | `Combat.bonus_attack_fired` |
| Roster | Printed at battle start/end (`enemies=Tank,Assassin`) |
| Kills | `Combat.enemy_defeated` (names listed as `killed=…`) |
| Win / lose | Main battle end |
| Duration | `engine_s` = game time (scales with `time_scale`); `wall_s` = real clock |

### Where to read logs

DebugLog uses `print()`. It does **not** appear in the in-game HUD combat log.

- **Editor:** bottom **Output** panel (not the Debugger “Errors” tab alone).
- **File:** `%APPDATA%\Godot\app_userdata\Memory-Game\logs\godot.log` (and timestamped copies next to it).

On each battle, Output prints blocks like:

```
[MemoryArena 0.2.0] BATTLE START — enemies=Tank,Assassin
[MemoryArena 0.2.0] BATTLE END — WIN
  enemies=Tank,Assassin
  killed=Assassin,Tank
  pairs=12 color=3 icon_only=1 miss=4 flips=20
  dmg_dealt=40 dmg_taken=18 heals=8 bonus=2 kills=2
  engine_s=52.1 wall_s=5.3
[MemoryArena 0.2.0] SESSION 3W / 1L (4 battles)
```

When a dummy batch finishes, a final session summary is printed and `time_scale` returns to 1.

---

## Bot vs human (how to read the numbers)

The bot **does not move the selector**. It calls `try_reveal_at` on grid cells directly. That is intentional.

What bot `engine_s` **does** include: reveal hold + grey/fade lockouts, enemy timers, combat — all at `time_scale`.

What it **skips**: walking the cursor (move cooldown ~0.25 s per step). So bot fights finish with fewer enemy swings than a human with the same flip count → **`dmg_taken` is optimistic** (lower than you would take).

### Baseline snapshot (BT-3)

**Game version:** `0.2.0` (`application/config/version` in `project.godot`). Every DebugLog line is prefixed `[MemoryArena 0.2.0]`.

| | You (hand, n=4) | Bot (dummy, n=15, first batch) |
|--|----------------:|-------------------------------:|
| Win rate | 3W / 1L (75%) | 15W / 0L (100%) |
| Duration (`engine_s`) | **~90–120 s** typical (avg **106 s**, range 78–143) | avg **~9 s** game-time (~1 s wall at 10×) |
| `flips` | avg **~41** (31–54) | avg **~25** (16–32) |
| sec / flip | **~2.6** | ~0.37 (no cursor; lockouts only) |
| `dmg_taken` | avg **~27** (19–34) | avg **~2** |
| Est. human time from bot flips | — | 25 × 2.6 ≈ **~65 s** (still under your real fights because you also flip more) |

**Sources (all version 0.2.0):**
- Hand: `%APPDATA%\Godot\app_userdata\Memory-Game\logs\godot.log` (session after dummy off, 2026-12-06) — Cleric/Tank WIN 31 flips / 80 s / 19 dmg; Cleric/Assassin LOSE 32 / 78 s / 34 dmg; Assassin/Cleric WIN 48 / 123 s / 21 dmg; Tank/Cleric WIN 54 / 143 s / 33 dmg.
- Bot: `godot2026-12-06T16.58.45.log` batch 1 (15 fights, `DummyPlayer on`, `time_scale=10`).

**BT-3 read (done):** fight is **solvable** under perfect memory (bot 100%). Hand play is much longer and takes far more damage; Assassin matchups hurt. Do **not** tune Step 10 off bot `dmg_taken≈2`. Use hand `~90–120 s` / `~27 dmg` as the human target; treat bot as a ceiling / smoke test until pace/memory proxy work (optional).

Bot under-shoots your fights on **three** axes at once: fewer flips (perfect memory), no cursor time, much less damage taken.

### Optional later: make the bot a better human proxy

Not required to close this milestone. When changing DummyPlayer:

1. **Pace** — think/move delay so bot `engine_s` lands near **90–120**.
2. **Flip count** — imperfect memory / forced explores so avg `flips` rises toward **~40**.
3. **Damage** — should rise once duration is human-like; re-check vs hand baseline.

Re-measure after changes; update this snapshot. Still **do not** bump game version for bot-only edits.

---

## Choosing enemies (Combat node)

Select the **Combat** child of Main in the Inspector.

| Export | Default | Meaning |
|--------|---------|---------|
| `roster_mode` | `RANDOM_TWO` | Shuffle Tank/Cleric/Assassin, keep two different |
| `fixed_roster` | `[TANK, ASSASSIN]` | Used when mode is `FIXED` — exact list, duplicates OK |

Examples:

- Balance Assassin only with Tank: `FIXED` → `[TANK, ASSASSIN]`
- Two Tanks: `FIXED` → `[TANK, TANK]`
- Three enemies: `FIXED` → `[TANK, CLERIC, ASSASSIN]`
- Normal play / mixed pool: leave `RANDOM_TWO`

Scene exports are saved on `main.tscn`, so a fixed roster survives dummy scene reloads for the whole batch.

---

## DummyPlayer

Script: `scripts/debug/dummy_player.gd`. Wired from Main.

### Inspector exports (Main node)

| Export | Default | Meaning |
|--------|---------|---------|
| `dummy_player_enabled` | `false` | Turn the bot on |
| `dummy_max_battles` | `10` | How many fights to play in the batch (reload after each until this count), then stop |
| `dummy_time_scale` | `10.0` | `Engine.time_scale` while the batch runs |
| `dummy_think_interval` | `0.05` | Delay between bot reveal attempts (game seconds) |

After a batch finishes, pressing R will **not** start another batch while `dummy_player_enabled` is still on. Turn it **off** (run once), then **on** again for a new batch.

### Bot rules

1. If memory knows two hidden cells with the same `(effect, color)` → reveal that pair.
2. Else reveal a random **unknown** hidden cell (never seen this battle / this board deal).
3. Do not open a second tile that would only color-match when a true-pair finish or unknown explore exists.
4. After true pair, those cells are empty — drop them from memory.
5. On `board_dealt` (including mid-battle redeal), clear memory for the new layout.

### Input

While the dummy is enabled, player reveal and selector move are blocked. The bot calls `Board.try_reveal_at` directly.

---

## How to run a batch

1. Open `main.tscn`.
2. Select **Combat**: set `roster_mode` / `fixed_roster` for the matchup you want.
3. Select **Main**: enable `dummy_player_enabled`, set `dummy_max_battles` (e.g. 10).
4. Run the project (F5). Watch **Output** for `enemies=` / `killed=` / `flips=` and session W/L.
5. When the batch stops, compare to the baseline snapshot above.
6. Turn `dummy_player_enabled` back **off** (and restore `RANDOM_TWO` if you want normal play).

---

## Related testing

Manual battle-UI / playtest checklists and a headless Enemy regression script are documented in [TESTING.md](TESTING.md). That suite is intentionally separate from DummyPlayer balance batches so UI redesign work is not blocked.

---

## Files

| Path | Role |
|------|------|
| `scripts/debug/debug_log.gd` | Autoload counters + Output |
| `scripts/debug/dummy_player.gd` | Perfect-memory bot |
| `scripts/debug/enemy_hud_regression.gd` | Headless Enemy API checks (sidebar-facing) |
| `scripts/board/board.gd` | `try_reveal_at` |
| `scripts/combat/combat.gd` | Roster mode + damage hooks for DebugLog |
| `scripts/main/main.gd` | Exports, bind log, spawn/stop dummy |
| `project.godot` | Autoload + `config/version` |
| `TESTING.md` | How to run regression + pointers to manual plans |
