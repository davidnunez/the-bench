# Measurement Worksheet

Fill once; values transcribed into `params.scad` in plan 04-03. Furniture X/Y positions are approximate (nearest ~50 mm) per D-08; sizes must be accurate.

---

## Group A — Room envelope

Tape across the full room interior.

| Param | Description | Measured Value |
|-------|-------------|----------------|
| ROOM_W | Room width, east wall to west wall interior (mm) | |
| ROOM_D | Room depth, north wall to south wall interior (mm) | |
| ROOM_H | Ceiling height above finished floor (mm) | |
| WALL_T | Wall thickness (measure at door jamb reveal or window reveal) | |

---

## Group B — Door (west wall)

Stand at the west wall door opening.

| Param | Description | Measured Value |
|-------|-------------|----------------|
| DOOR_W | Door clear opening width (mm) | |
| DOOR_H | Door clear opening height (mm) | |
| DOOR_X | Distance from south end of west wall to south (bottom) edge of door opening (mm) | |

---

## Group C — Window (east wall)

Stand at the east wall window.

| Param | Description | Measured Value |
|-------|-------------|----------------|
| WINDOW_W | Window clear opening width (mm) | |
| WINDOW_H | Window clear opening height (mm) | |
| WINDOW_SILL | Window sill height above finished floor (mm) | |
| WINDOW_X | Distance from south end of east wall to south edge of window opening (mm) | |

---

## Group D — Closet box (SW corner — stand in closet doorway)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| CLOSET_W | Closet width: east-west extent from west wall inner face (mm) | |
| CLOSET_D | Closet depth: north-south extent from south wall inner face (mm) | |
| CLOSET_H | Closet height (mm) — likely = ROOM_H or slightly less | |
| CLOSET_X | Distance from west wall inner face to west edge of closet box (likely = WALL_T ≈ 0 gap) | |
| CLOSET_Y | Distance from south wall inner face to south edge of closet box (likely = WALL_T ≈ 0 gap) | |

---

## Group E — Air vent (south wall, floor-level)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| VENT_W | Vent cover width (mm) | |
| VENT_H | Vent cover height (mm) | |
| VENT_X | Distance from west wall inner face to left edge of vent cover (mm) | |

---

## Group F — Electrical outlet (south wall)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| OUTLET_W | Outlet plate width (mm) — likely standard 70 mm, confirm | |
| OUTLET_H | Outlet plate height (mm) — likely standard 100 mm, confirm | |
| OUTLET_X | Distance from west wall inner face to left edge of outlet (mm) | |

---

## Group G — Standing desk (south side, center-ish)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| DESK_W | Desk frame width (mm) | |
| DESK_D | Desk frame depth (mm) | |
| DESK_H | Desk work-surface height (mm) | |
| DESK_X | Approximate desk left edge x-position from west wall inner face (mm) | |
| DESK_Y | Approximate desk front edge y-position from south wall inner face (mm) | |

---

## Group H — IKEA Alex units (north wall)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| ALEX_W | Alex unit width — confirm against IKEA spec (360 mm) | |
| ALEX_D | Alex unit depth — confirm against IKEA spec (580 mm) | |
| ALEX_H | Alex unit height — confirm against IKEA spec (700 mm) | |
| ALEX_X | Approximate west-most Alex unit left edge x from west wall (mm) | |
| ALEX_Y | Approximate Alex units front edge y from south wall (mm) | |
| ALEX_GAP | Gap between the two Alex units (mm) | |

---

## Group I — Maker / electronics bench (center island)

| Param | Description | Measured Value |
|-------|-------------|----------------|
| MAKER_W | Maker bench width (mm) | |
| MAKER_D | Maker bench depth (mm) | |
| MAKER_H | Maker bench surface height (mm) | |
| MAKER_X | Approximate bench left edge x from west wall (mm) | |
| MAKER_Y | Approximate bench front edge y from south wall (mm) | |

---

## Group J — Shelving

| Param | Description | Measured Value |
|-------|-------------|----------------|
| SHELF_W | Shelving unit width (mm) | |
| SHELF_D | Shelving unit depth (mm) | |
| SHELF_H | Shelving unit height (mm) | |
| SHELF_X | Approximate shelving left edge x from west wall (mm) | |
| SHELF_Y | Approximate shelving front edge y from south wall (mm) | |

---

## Orientation cross-check

Reconcile against `04-room-sketch.jpeg` before transcribing values into `params.scad` (D-12):

- [ ] Door is on the WEST wall (left side when facing the desk)
- [ ] Window is on the EAST wall (right side)
- [ ] Vent is on the SOUTH wall (behind the desk), floor-level
- [ ] Alex units are against the NORTH wall
- [ ] Closet box is in the SOUTHWEST corner
