# Tile filenames ↔ game effects

Enums live on `Tile`:

| Filename stem | `Tile.Effect` | Int |
|---------------|---------------|----:|
| `attack` | `ATTACK` | 0 |
| `heal` | `HEAL` | 1 |
| `slow` | `SLOW` | 2 |
| `speed` | `SPEED` | 3 |
| `upgrade` | `UPGRADE` | 4 |

| Color prefix | `Tile.Affiliation` | Int |
|--------------|--------------------|----:|
| `blue` | `BLUE` | 0 |
| `yellow` | `YELLOW` | 1 |
| `purple` | `PURPLE` | 2 |
| `orange` | `ORANGE` | 3 |

Lookup pattern: `res://assets/tiles/{color}-{stem}.png`  
Art size in repo: **256×256** PNG, mipmaps on, drawn at 128 px.

Each affiliation uses a **unique drawing** of that effect, not a recolor.
