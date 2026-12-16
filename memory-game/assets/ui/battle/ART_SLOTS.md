# Battle UI art slots

Wired for Milestone 1 enemy sidebar. Visual direction: store `docs/battle-ui-art-direction.md`.

**Install path:** `res://assets/ui/battle/`

## Shipped (placeholders / first pass)

| File | Used by | Notes |
|------|---------|-------|
| `portrait-tank.png` | `EnemyHudRow` via `display_name` → `portrait-tank.png` | 256² from art JPG |
| `portrait-cleric.png` | same | 256² from art JPG |
| `portrait-assassin.png` | same | 256² from art JPG |
| `badge-armor.png` | Shown while `enemy.is_armored()` | Placeholder shield; swap for final crayon badge |
| `badge-target.png` | Shown on default target row | Placeholder ring; swap for final yellow target mark |

Portrait lookup: `portrait-{display_name.to_lower()}.png`.

## Expected next (not required to run)

| File | Intended use |
|------|----------------|
| `panel-enemy-ninepatch.png` | Replace flat paper `StyleBoxFlat` on enemy cards |
| `panel-player-ninepatch.png` | Player block chrome |
| `sidebar-rail.png` | Optional cork/shelf backdrop behind sidebar |
| `bar-hp-fill.png` / `bar-attack-fill.png` / `bar-special-fill.png` / `bar-mana-fill.png` | Crayon ProgressBar fills |
| `bar-track.png` | Empty trough under bars |
| `badge-special-tank.png` / `…-cleric.png` / `…-assassin.png` | Optional special icons |
| `icon-gold.png` | Beside gold label |

Godot import: enable mipmaps for portraits (match tiles). Prefer nearest or soft linear at 64 px display size.
