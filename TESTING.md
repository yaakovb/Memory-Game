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

Living plan: project store `plans/battle-ui.plan.md` (Milestone 1 acceptance table + Milestone 2 playtest prep).

Use the project checklists (aligned to that plan):

- Battle UI / enemy sidebar: `docs/battle-ui-test-plan.md` (Milestone 1 · `test-sidebar-coverage`)
- Friends send-out: `docs/playtest-brief.md` (Milestone 2 · `friends-playtest-prep`)

Keep this test-tooling work on its own PR — do not fold into the main UI redesign PR.

Before sending a build to friends: Milestone 1 checklist signed off on the **UI** build, DummyPlayer off, `RANDOM_TWO` unless demoing a fixed matchup, and the five feedback prompts from the playtest brief.
