# Memory Arena — Work Plan

Living checklist. Rules: [GAME_DESIGN.md](GAME_DESIGN.md). Structure: [ARCHITECTURE.md](ARCHITECTURE.md). Run/map: [GAME_PROGRESSION_ELEMENTS_DESIGN.md](GAME_PROGRESSION_ELEMENTS_DESIGN.md). Enemy numbers: [ENEMIES.md](ENEMIES.md).

**Godot project:** `memory-game/`  
**MVP 1 archive:** [archive/MVP_1/](archive/MVP_1/)

**Last updated:** Steps 1–9 done. Cleanup pass (enums, combat log, art size, docs). Next: Step 10 tuning (Balance Tools still planned for measurement).

---

## Milestone order

| Milestone | Focus | Status |
| --------- | ----- | ------ |
| **MVP 1** | Single-enemy 4×4 match battle | **Done** (archived) |
| **Balance Tools** | Debug Log + Dummy Player for data-driven tuning | **Planned** (docs only) |
| **MVP 2** | 6×6, colors, mana, multi-enemy, money, specials | Steps 1–9 **Done**; Step 10 pending |
| **Run / playmat** | See Game Progression Elements Design | After battle loop feels good |

---

## Balance Tools (planned)

Goal: measure the current fight with logs and a rule-based bot so Step 10 tuning is driven by data, not vibes.

**Do not implement until this milestone is explicitly started.** Spec only for now.

| Step | Focus | Status |
| ---- | ----- | ------ |
| BT-0 | Docs — insert this milestone into Architecture / Work Plan | **Done** |
| BT-1 | **Debug Log** (Autoload) — structured events + battle/session summary | **Planned** |
| BT-2 | **Dummy Player** — memory bot via Board APIs; optional batch restart | **Planned** |
| BT-3 | Run a short batch; note win rate / death causes; decide next tune | Pending (after BT-1/2) |

### BT-1 — Debug Log (planned)

- Autoload `DebugLog` so counters survive `reload_current_scene()` during batch runs.
- Record: true pair / color match / icon-only / miss, damage dealt/taken, heals, bonus attacks, kills, win/lose.
- Print to Godot Output; keep a per-battle dict + session win/loss totals.
- Board already emits `icon_only_matched` separately from `pair_mismatched` for telemetry.

**Intended files:** `scripts/debug/debug_log.gd`, wiring in `main.gd` / `combat.gd`.

### BT-2 — Dummy Player (planned)

- Rule bot with **perfect memory** of revealed tiles: finish known true pairs, else explore.
- Call a public `Board.try_reveal_at` (same resolve path as Space) — no fake InputEvents.
- Off by default. Enable via Main export or ProjectSettings (e.g. `memory_arena/dummy_player`).
- Auto-restart until a configurable `max_matches` for batch runs.

**Intended files:** `scripts/debug/dummy_player.gd`, `Board.try_reveal_at`, `main.gd`.

### BT-3 — First balance read

Play (or batch) and capture: session win %, common loss pattern, color-match frequency vs true pairs. Feed Step 10.

---

## MVP 2 progress overview

| Step | Focus                                                    | Status |
| ---- | -------------------------------------------------------- | ------ |
| 0    | Docs (GDD / Architecture / Work plan / Progression)      | **Done** |
| 1    | 6×6 grid + selector clamp                                | **Done** |
| 2    | Tile effect + affiliation visuals                        | **Done** |
| 3    | Deal 18 pairs with **duplicate** signatures allowed      | **Done** |
| 4    | Resolve: true pair / color match / icon-only / full miss | **Done** |
| 5    | Color-match longer fade + enemy hurry                    | **Done** |
| 6    | Mana bar + autofire bonus attack (default target)        | **Done** |
| 7    | Combat roster + **2 enemies** (own HP/timer/damage)      | **Done** |
| 8    | Money on kill (HUD)                                      | **Done** |
| 9    | Enemy specials (armor / heal ally / strike)              | **Done** |
| 10   | Pair composition + number tuning pass                    | Pending (use Balance Tools when ready) |
| —    | Playmat map stub                                         | **After** battle steps feel good |

---

## Step details

### Step 0 — Docs ✅

Root docs describe MVP 2; MVP 1 frozen under `archive/MVP_1/`.

### Step 1 — 6×6 grid + selector ✅

`GRID_SIZE := 6`; HUD clear of board; selector clamps to new bounds.

### Step 2 — Effect + affiliation on tiles ✅

Each tile stores `pair_effect_id` + `pair_color_id`. Shared enums: `Tile.Effect`, `Tile.Affiliation`. Reveal uses per-(effect, color) PNG art.

### Step 3 — Deal with duplicates ✅

`STARTING_PAIRS` composition table (10 Attack / 3 Heal / 2 Slow / 2 Speed / 1 Upgrade; color totals 6B / 5P / 4O / 3Y). Deal duplicates each signature then shuffle. True-pair match on effect + affiliation.

### Step 4 — Four-way resolve ✅

Board classifies by effect/color; true pair pops; non-pairs grey+fade. Emits `pair_matched`, `color_matched`, `icon_only_matched`, `pair_mismatched`.

### Step 5 — Color-match cost ✅

Reveal hold 0.35 s, then grey+fade. Miss/icon-only total lockout **2.0 s**; color-match total **3.5 s**. Hurry on color match.

### Step 6 — Mana + bonus attack ✅

Mana on `Combat` (max 100, +25 per color match). At full, autofire bonus damage (= player attack) at default target and reset mana. HUD listens to `mana_changed`.

### Step 7 — Two enemies ✅

`Enemy` RefCounted; `Combat` roster. Default target = first living. HUD `EnemyList` + `EnemyHudRow` spawned from `enemies` (N enemies / duplicate types OK).

### Step 8 — Money stub ✅

`Combat.money` +10 per kill; HUD Gold label; combat log records the kill.

### Step 9 — Enemy specials ✅

Each battle shuffles Tank, Cleric, Assassin and keeps two. Specials start after a fixed swing count, then the special timer fills like an attack. See [ENEMIES.md](ENEMIES.md).

### Step 10 — Tuning

Lock numbers in GDD Values. **Use Balance Tools as the measurement loop once implemented.**

Note from review: armored Tank turns base attack 3 → 1 (integer halve). Tune with eyes open.

---

## After battle MVP 2

Follow [GAME_PROGRESSION_ELEMENTS_DESIGN.md](GAME_PROGRESSION_ELEMENTS_DESIGN.md):

1. `BattleConfig` in / out  
2. Small always-visible playmat stub (battle / shop / rest)  
3. Equipment + pair pool  
4. Explicit forget visual on spots  

---

## Definition of done (battle MVP 2)

- [x] 6×6 playable with 18 pairs and 4 colors  
- [x] Duplicates can true-pair  
- [x] Color match fills mana and hurts (long lockout + hurry)  
- [x] Bonus attack autofires  
- [x] At least two simultaneous enemies with distinct timings  
- [x] Win/lose + restart still work  
- [x] Money visible after a kill  
- [x] Enemy specials (armor / heal / strike)  
- [ ] Balance Tools implemented (Debug Log + Dummy Player) for Step 10  

---

*Update status as steps complete. Prefer small playable PR-sized slices.*
