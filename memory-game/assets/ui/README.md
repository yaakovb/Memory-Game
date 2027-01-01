# Battle UI assets (art pack)

Imported for the enemy sidebar redesign. Art direction lives in the Project store:
`docs/battle-ui-art-direction.md` (Memory Arena Project Library).

| Folder | Contents |
|--------|----------|
| `enemies/` | Portraits (idle / hurt / dead) + special badges for Tank, Cleric, Assassin |
| `hud/` | Panels, bar fills/track, target/armor badges, gold icon, optional sidebar rail |

**Godot:** enable mipmaps on import (same as `assets/tiles/`). Display portraits ~48–64 px.

**Do not** treat store `mockup-sidebar-ref.png` as a runtime texture — reference only in the Project `media/battle-ui/` folder.
