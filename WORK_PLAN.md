# Memory Arena — Work Plan

Living checklist. Rules: [GAME_DESIGN.md](GAME_DESIGN.md). Structure: [ARCHITECTURE.md](ARCHITECTURE.md). Run/map: [GAME_PROGRESSION_ELEMENTS_DESIGN.md](GAME_PROGRESSION_ELEMENTS_DESIGN.md). Enemy numbers: [ENEMIES.md](ENEMIES.md). Balance tools: [BALANCE_TOOLS.md](BALANCE_TOOLS.md).

**Godot project:** `memory-game/`  
**MVP 1 archive:** [archive/MVP_1/](archive/MVP_1/)

**Last updated:** Balance Tools milestone **Done** (BT-0…BT-3). Next: Step 10 tuning (use hand baseline in BALANCE_TOOLS.md).

---

## Milestone order

| Milestone | Focus | Status |
| --------- | ----- | ------ |
| **MVP 1** | Single-enemy 4×4 match battle | **Done** (archived) |
| **Balance Tools** | Debug Log + Dummy Player for data-driven tuning | **Done** |
| **MVP 2** | 6×6, colors, mana, multi-enemy, money, specials | Steps 1–9 **Done**; Step 10 pending |
| **Run / playmat** | See Game Progression Elements Design | After battle loop feels good |

---

## Balance Tools ✅

Goal: measure the current fight with logs and a rule-based bot so Step 10 tuning is driven by data, not vibes.

**How to run / baseline:** [BALANCE_TOOLS.md](BALANCE_TOOLS.md).

| Step | Focus | Status |
| ---- | ----- | ------ |
| BT-0 | Docs — insert this milestone into Architecture / Work Plan | **Done** |
| BT-1 | **Debug Log** (Autoload) — structured events + battle/session summary + version | **Done** |
| BT-2 | **Dummy Player** — memory bot via `try_reveal_at`; 10× time scale; batch reload | **Done** |
| BT-3 | First balance read (bot batch + hand sample) | **Done** |

### BT-3 — First balance read ✅

Bot batch: 15W / 0L (ceiling). Hand sample (n=4): 3W / 1L, ~90–120 s, ~41 flips, ~27 dmg_taken. Assassin pressure shows up in hand losses/damage; bot `dmg_taken` is not trustworthy for Step 10. Snapshot lives in BALANCE_TOOLS.md.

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
- [x] Balance Tools implemented (Debug Log + Dummy Player) for Step 10  
- [x] BT-3 first batch read recorded before major number changes  

---

*Update status as steps complete. Prefer small playable PR-sized slices.*
