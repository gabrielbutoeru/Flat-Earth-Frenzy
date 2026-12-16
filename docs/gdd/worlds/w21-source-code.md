# World 21 – Source Code (secret)

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w21` |
| Act | Secret (after the story) |
| Previous / next | [World 20 – The Dome](w20-the-dome.md) / — (the doorway to the Case Files, see 00-general.md, Expansions) |
| Unlock | Ending A completed and at least 80 of 100 Classified Files |
| Access | The flickering pixel in the Dome's sky, reached from the conspiracy board in the hub |
| Conspiracy | The ultimate one: the world is a simulation, and it's true. |
| Keeper (boss) | The Developer, a cameo of the game's author |
| Mechanics introduced | Glitches (clipping, duplicates), loading platforms with the Lizard Lens, the debug console |
| Abilities available | Every ability in the game |
| Tileset | `source_code` (wireframe grids, visible hitboxes, pink-and-black missing textures, floating debug menus) |
| Death target per level | 10+ |

## Story

- **Opening:** Tim taps the flickering pixel and falls out of the world. Everything is grey, unfinished, labeled. Insider404's last post before the level: "Welcome backstage. For real this time."
- **During the world:** Tim walks through the game's own unfinished parts: missing textures, placeholder boxes, a level that was cut, and the original hand drawing of himself pinned to a wall.
- **Reveal (level 5):** Insider404 was the Developer all along. He set everything in motion so Tim would find the bug in the sky, the only way to reach him. Tim breaks the fourth wall and talks to the player.
- **The Developer's last line:** "Want more conspiracies? I still have to write them. Wait for the next patch."
- **Tim's take:** "I KNEW it. I didn't know it. But I KNEW it."
- **Rewards:** credits with bloopers and errors, the Developer's Cap (skin), and Woke Mode.

## Mechanics

### Glitches

- **Clipping walls:** walls with a flickering outline can be walked through. Others look identical except for the flicker.
- **Duplicates:** some platforms exist twice, offset by a few meters; only one is solid at a time, swapping every **2 s**.
- Tunables: `duplicate_swap_s = 2`.

### Loading platforms

- Wireframe platforms are intangible until Tim looks at them with the Lizard Lens for **0.5 s**: they "load" textures and become solid for **5 s**.
- Lens Clarity drains normally, so loading is a resource decision.
- Tunables: `load_look_s = 0.5`, `loaded_duration_s = 5`.

### Debug console

- A console item with three commands, one active at a time, each on its own cooldown:
  - **gravity off** for 2 s (cooldown 8 s);
  - **slow motion** (0.5×) for 3 s (cooldown 8 s);
  - **noclip** for 3 s, passing through any wall (cooldown 12 s).
- Opened by the context action near a console prompt (a blinking cursor in the air).

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Bug | A pixel insect that walks along edges; duplicates when hit (max 4) | Glitches in place before moving | Truth Slam squashes it without duplicating | 1 Truth Slam |
| Unhandled Exception | An error window that falls from above; once landed, it becomes a platform for 4 s | A shadow with "ERROR" text | Dodge it, then use it | — |
| The Garbage Collector | A giant janitor that deletes everything left behind him (chase only) | Mop squeaks | Keep moving; never stop | Can't be woken |

### Recurring enemies used

- Grey, untextured placeholder versions of every recurring enemy, labeled with their internal IDs (`agent_black`, `globe_ball`, and so on).

## Levels

### 21-1 Out of Bounds (world role: Ki)

Mechanic: **clipping walls**.

| Segment | Content |
| --- | --- |
| Ki | Tim falls out of the map: a grey void with a grid floor. One flickering wall to walk through. |
| Shō | Clipping walls mixed with solid ones, bugs on the edges, placeholder enemies. |
| Ten | The level's collision is visible: Tim walks on hitboxes that have no art, following green outlines in the void. |
| Ketsu | A calm walk to a door labeled "level_21_02.tscn". |

- **Evidence:** behind a clipping wall (main path), on a hitbox with no art, in a corner of the grid.
- **Classified File:** cross the level without touching a solid wall.

### 21-2 Assets Not Loaded (world role: Shō)

Mechanic: **loading platforms**.

| Segment | Content |
| --- | --- |
| Ki | One wireframe platform: Tim looks at it with the Lens and it loads. |
| Shō | Chains of wireframe platforms, Clarity management, Unhandled Exceptions falling. |
| Ten | Tim loads a platform, then stops looking: it stays loaded only 5 s, so he loads the next one mid-jump. |
| Ketsu | A calm walk over fully textured ground, the first in this world. |

- **Evidence:** on a platform that loads only from far away (main path), in an error window, on a duplicate platform.
- **Classified File:** cross without running out of Clarity.

### 21-3 The Cut Level (world role: Ten)

Mechanic: **the debug console**.

| Segment | Content |
| --- | --- |
| Ki | A grey prototype level with "TODO" notes on the walls. Tim finds the console and tries gravity off. |
| Shō | Prototype rooms with placeholder enemies, duplicates, bugs; slow motion and noclip needed. |
| Ten | A room that was never finished: no floor at all. Tim chains the three commands to cross it. |
| Ketsu | A calm room with the original hand drawing of Tim pinned to the wall. He looks at it for a long moment. |

- **Evidence:** in a TODO note (main path), behind a noclip wall, next to the hand drawing.
- **Classified File:** cross the unfinished room using each command once.

### 21-4 Garbage Collector (world role: Ten)

Mechanic: **runner chase**.

| Segment | Content |
| --- | --- |
| Ki | The janitor appears, mopping slowly; Tim walks ahead of him. |
| Shō | A run toward the camera: everything behind the janitor disappears; bugs and errors in the way. |
| Ten | The janitor deletes the floor under Tim: noclip and gravity off keep him running on nothing. |
| Ketsu | The janitor stops at a door: "Authorized personnel only". A calm walk to the Developer's desk. |

- **Evidence:** in a side lane (main path), on a falling error window, behind the janitor (only with slow motion).
- **Classified File:** finish without using any debug command.

### 21-5 The Developer (world role: Ketsu, boss)

- **Approach:** a short walk across a giant desk among sticky notes and coffee rings.
- **Boss:** The Developer.
- **Classified File:** none (exception: world 21 has 4 Classified Files).

## Boss: The Developer

Arena: a giant desk with a keyboard, a coffee mug and a monitor showing the game.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Ships "patches": reverses controls, lowers gravity, changes game speed | A patch-notes window slides in with the change | Adapt; hit the Enter key when he leans back to read the notes |
| 2 | Switches genre for 20 s at a time: side-scrolling shooter, block puzzle, rhythm game | A loading bar with the genre's name | Survive each genre; hit him at each switch |
| 3 | Tim turns the debug console on him and gives himself an extra hat layer: "Hey, that's cheating!" | The console opens on Tim's side | Use the console's commands to reach his mug and knock it over the keyboard |

Health: 3 hits per phase.

## PC/console extension

- A longer cut-content museum with every prototype of the game (inside Shō of 21-3).

## Data skeleton

```yaml
world:
  id: w21
  name: "Source Code"
  act: secret
  unlock: { ending_a: true, classified_files_min: 80 }
  mechanics_introduced: [clipping_walls, duplicate_platforms, loading_platforms, debug_console]
  tileset: source_code
  enemies: [bug, unhandled_exception, garbage_collector, placeholder_enemies]
  boss: the_developer
  levels:
    - { id: w21_l1, name: "Out of Bounds",     world_role: ki,    type: standard, mechanic: clipping_walls }
    - { id: w21_l2, name: "Assets Not Loaded", world_role: sho,   type: standard, mechanic: loading_platforms }
    - { id: w21_l3, name: "The Cut Level",     world_role: ten,   type: standard, mechanic: debug_console }
    - { id: w21_l4, name: "Garbage Collector", world_role: ten,   type: standard, mechanic: runner_chase }
    - { id: w21_l5, name: "The Developer",     world_role: ketsu, type: boss, boss: the_developer }
```

## Done when

- The world's look is clearly intentional (a stylized "broken game"), never mistakable for real bugs.
- The hand drawing in 21-3 is the actual original drawing of Tim, scanned.
- After 21-5, Woke Mode unlocks and the Developer's Cap is in the closet.
