# Tile filenames ↔ game effects

| Filename stem | `pair_effect_id` | Effect |
|---------------|------------------|--------|
| `attack` | 0 | Attack |
| `heal` | 1 | Heal |
| `slow` | 2 | Slow (snail) |
| `speed` | 3 | Speed (winged shoe) |
| `upgrade` | 4 | Upgrade (hammer) |

Lookup pattern: `res://assets/tiles/{blue,yellow,purple,orange}-{stem}.png`

Each affiliation uses a **unique drawing** of that effect, not a recolor.