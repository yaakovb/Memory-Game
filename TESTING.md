# Testing

Manual battle-UI checklists and the friends playtest brief live in the Memory Arena project docs (not this repo). In-repo tooling below stays small so it does not block UI work.

Battle rules: [GAME_DESIGN.md](GAME_DESIGN.md). Enemy numbers: [ENEMIES.md](ENEMIES.md). Balance bots/logs: [BALANCE_TOOLS.md](BALANCE_TOOLS.md).

---

## What exists today

| Tool | Role | Blocks UI redesign? |
|------|------|---------------------|
| **DebugLog** (autoload) | Always-on Output battle/session stats | No |
| **DummyPlayer** | Perfect-memory bot batches at 10× | No — leave **off** for shipped/playtest builds |
| **Combat roster exports** | `FIXED` / `RANDOM_TWO` for matchup smoke | No |
| **`enemy_hud_regression.gd`** | Headless Enemy API checks the sidebar depends on | No — pure logic, no scenes |

There is **no** GUT/WAT suite and **no** CI test job yet. Prefer DummyPlayer + DebugLog for fight smoke, and the headless script for Enemy/special regressions tied to HUD labels and bars.

---

## Headless Enemy / HUD-facing regression

From the Godot project folder (`memory-game/`):

```bash
godot --headless --path . --script res://scripts/debug/enemy_hud_regression.gd
```

Exit **0** = pass, **1** = fail. Covers special names/countdowns, charge vs normal swing, armor halving, Strike damage, Cleric heal action, attack-bar progress, and dead-enemy silence.

Run this after combat/enemy logic changes. Sidebar **art** changes do not require it unless they also change `Enemy` / `Combat` behavior.

---

## DummyPlayer smoke (battle loop)

See [BALANCE_TOOLS.md](BALANCE_TOOLS.md). Short path:

1. `Combat`: set `roster_mode` / `fixed_roster` for the matchup.
2. `Main`: `dummy_player_enabled = true`, `dummy_max_battles` ≥ 5.
3. Run (F5); read Output for `BATTLE END` lines and session W/L.
4. Turn dummy **off** before playtesting with humans.

Bot `dmg_taken` is optimistic (no cursor time). Use hand play for feel; use the bot as a ceiling / soft-lock smoke test.

---

## Manual battle UI / friends playtest

Use the project checklists:

- Battle UI / enemy sidebar: `docs/battle-ui-test-plan.md` (project store)
- Friends send-out: `docs/playtest-brief.md` (project store)

Before sending a build to friends: dummy off, `RANDOM_TWO` unless demoing a fixed matchup, and at least sections 1–7 of the battle UI plan on that build.
