# The Neighborhood

A cozy 3D exploration game set in a warm, hand-painted anime Japanese neighbourhood inspired by *Doraemon* and classic Fujiko F. Fujio stories. Built in **Godot 4.7.2** (Forward+) with custom toon shading, post-process outlines, procedural PCM audio, 10 neighbourhood quests, 7 gadgets, and Anywhere Door fast travel.

## Playable Features

### Neighbourhood Areas
- **Residential Block:** Nobita's House, Shizuka's House, Gian's House, Suneo's House, Kenichi's House, and Mitsuo's House, complete with fenced yards, mailboxes, bicycles, laundry poles, and Suneo's car.
- **Shopping Street:** Bakery, Bookstore, and Ramen Shop along the promenade, framed by utility poles with overhead power lines, street lamps, benches, vending machines, and potted plants.
- **Elementary School:** Two-wing school campus with a climbable/flyable West Wing rooftop.
- **Cherry Blossom Park:** Green lawn, dirt path, playground, flower beds, festival lantern stand, and hanami picnic mat.
- **The Open Lot:** Classic stacked concrete pipes, wooden sign, fence, and Gian's recital microphone stage.
- **River Channel & Bridge:** Wooden bridge with ramped approaches spanning the neighbourhood river.
- **Ura-yama Hilltop:** Scenic overlook north of the river featuring trees and a ninja training target.

### Cast of Characters
- **Player:** Nobita
- **Friends & Neighbours:** Doraemon, Shizuka, Gian, Suneo, Kenichi, Shinzo, Hattori (keeping watch on Kenichi's roof), Kemumaki (in Cherry Blossom Park), Perman 1 (Mitsuo), Pako (Perman 2), Booby (Perman 3), and Copy Robot (Nobita #2, summonable via gadget)
- **Animals:** Mii-chan (calico cat by the river), Shishimaru (ninja dog outside Kenichi's house), Kagechiyo (Koga ninja cat in Cherry Blossom Park), and Kuro (black cat perched on the Open Lot pipes)

### Quests (10)
All quests are defined in `data/quests/neighborhood_quests.json` and tracked live on the HUD:
1. **The Lost Cat by the River** — Find Mii-chan near the river bridge and report back to Shizuka.
2. **Dorayaki Run for Doraemon** — Pick up fresh dorayaki from the Bakery and deliver it to Doraemon.
3. **Shizuka's Lost Sheet Music** — Recover Shizuka's violin sheet music in Cherry Blossom Park and return it to Shizuka.
4. **Hattori's Hilltop Ninja Scroll** — Collect Hattori's golden ninja scroll on Ura-yama Hilltop and fly up to Kenichi's roof to return it.
5. **Chikuwa Treat for Shishimaru** — Pick up hot toasted chikuwa at the Ramen Shop and bring it to Shishimaru outside Kenichi's house.
6. **Gian's Open Lot Recital** — Grab a front-row VIP ticket from the Open Lot mic stage and talk to Gian.
7. **Perman Rooftop Patrol Badge** — Fly up to the Elementary School West Wing rooftop for the Perman Star Badge and deliver it to Pako.
8. **After-School Homework Help** — Pick up the math homework workbook outside the Bookstore and bring it to Kenichi.
9. **Suneo's Bragging Challenge** — Collect the custom Doraemon Super Jet model near Suneo's House and show it to Suneo.
10. **Cherry Blossom Festival Picnic** — Pick up tri-colored hanami dango on the Shopping Street and bring it to Kemumaki in Cherry Blossom Park.

### Gadgets (7)
Defined in `data/gadgets/doraemon_gadgets.json`. Press `Q` to cycle gadgets and `G` to use the active gadget (plus direct keys `F`/`Space` and `T`):

| Gadget | ID | Key / Hint |
| --- | --- | --- |
| **Bamboo Copter** | `bamboo_copter` | `[F]` Fly in the Sky (`Space` rises, `Ctrl` descends, `F` lands) |
| **Anywhere Door** | `anywhere_door` | `[E]` Pink Doors / `[G]` Portable Door Menu |
| **Small Light** | `small_light` | `[G]` Shrink / Restore Nearby Object (`0.45x` scale) |
| **Time Cloth** | `time_cloth` | `[T]` Cycle Time of Day (Golden Hour / Sunset / Evening) — also works with `[G]` when equipped |
| **Copy Robot** | `copy_robot` | `[G]` Place / Recall Nobita Copy Robot |
| **Perman Mask & Cape** | `perman_mask` | `[G]` Toggle Perman Disguise & Super Speed |
| **Practice Shuriken** | `ninja_shuriken` | `[G]` Throw Decorative Shuriken at Target |

### Anywhere Doors
Six pink Anywhere Doors (`data/gadgets/anywhere_doors.json`) connect key landmarks across the map:
1. Nobita's House
2. The Open Lot
3. Elementary School
4. Cherry Blossom Park
5. River Bridge
6. Ura-yama Hilltop

Walk up to any pink door and press `E` (or press `G` with the Anywhere Door gadget equipped) to open the teleport menu, then click a destination or press `1`–`6`.

### Atmosphere, Time of Day & Wildlife
- **Time of Day:** Cycle between **Golden Hour**, **Sunset**, and **Evening** (`T`, or `G` with Time Cloth equipped) with warm lighting and illuminated street lamps.
- **Birds (`SkyBirds`):** Three perched songbirds around town and five soaring birds circling high above the neighbourhood.
- **Cherry Blossoms (`SakuraPetalDrift`):** 24 drifting sakura petals circling Cherry Blossom Park and Ura-yama Hilltop.
- **Procedural Audio (`NeighborhoodAudio`):** Synthesized 16-bit PCM background music, zone-aware ambience, footsteps, Bamboo Copter hum, and UI chimes.

## Controls

| Input | Action |
| --- | --- |
| `W` `A` `S` `D` | Move / steer in flight |
| `Shift` | Jog |
| `Mouse` | Orbit camera |
| `Mouse Wheel` | Zoom camera in / out |
| `E` | Interact (talk, pick up quest items, open Anywhere Doors) |
| `F` | Toggle Bamboo Copter flight / request landing |
| `Space` | Take off / rise while flying |
| `Ctrl` | Descend while flying |
| `Q` | Cycle active gadget |
| `G` | Use currently equipped gadget |
| `T` | Cycle time of day (`Golden Hour` / `Sunset` / `Evening`) |
| `1`–`6` | Quick-select destination in the Anywhere Door menu |
| `Esc` | Toggle mouse capture / close Anywhere Door menu |

## Running in Godot 4.7.2

1. Open Godot **4.7.2** (Forward+ renderer, 1280×720 default window).
2. Import and open `project.godot`.
3. Press **Play (`F5`)** to launch the main scene (`res://scenes/world/neighborhood.tscn`).

Or launch directly from a terminal:

```bash
godot --path . res://scenes/world/neighborhood.tscn
```

## Folder Layout

```text
.
├── project.godot              # Godot 4.7.2 Forward+ config, autoloads, and input map
├── autoloads/                 # Global EventBus, GameState, and InteractionManager
├── assets/
│   ├── shaders/               # Toon lighting (toon_lit.gdshader) & outline (outline_post.gdshader)
│   └── textures/              # Hand-painted asphalt, grass, plaster, roof tile, and wood textures
├── data/
│   ├── dialogue/              # Character dialogue JSON (neighborhood_dialogue.json)
│   ├── gadgets/               # Gadget & Anywhere Door definitions JSON
│   └── quests/                # Quest definitions JSON (neighborhood_quests.json)
├── scenes/
│   ├── characters/            # Doraemon, chibi/friend NPCs, ninja dog, and stray cats
│   ├── gadgets/               # Anywhere Door and Bamboo Copter scenes/scripts
│   ├── player/                # Player scene, ground movement, and flight controller
│   ├── ui/                    # HUD (quest tracker, gadget status, dialogue, door menu, toasts)
│   └── world/                 # Main neighbourhood scene, builder, kits, props, audio, birds, sakura
└── addons/                    # Reserved for editor plugins
```
