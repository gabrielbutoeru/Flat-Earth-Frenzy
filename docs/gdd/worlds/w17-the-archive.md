# World 17 – The Archive

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w17` |
| Act | IV – The Truth (world 2 of 5) |
| Previous / next | [World 16 – The Lodge](w16-the-lodge.md) / [World 18 – The Made-Up Middle Ages](w18-made-up-middle-ages.md) |
| Conspiracy | Men in black wipe the memories of anyone who sees too much. |
| Keeper (boss) | Special Agent Bowles (third fight), who switches sides |
| Mechanics introduced | Memory-wipe flashes, recovering lost abilities, pneumatic tubes, hostile photocopies |
| Abilities available | All abilities (temporarily removed and recovered in this world) |
| Tileset | `the_archive` (mail room, pneumatic tubes, endless shelves, offices) |
| Death target per level | 5–10 (Act IV) |

## Story

- **Opening:** the Lodge's members list points to the Society's central Archive. Insider404: "Bring your own memory."
- **During the world:** every flash wipes something: a control, part of the interface, an ability. Tim keeps finding notes he doesn't remember writing.
- **Reveal (level 5):** midway through the fight, a letter from the Society arrives: Bowles is laid off in a "restructuring". He switches sides, gives Tim the pass for the Ice Wall and says: "The way through is in the year that never happened." From now on Bowles appears in the hub and comments on Tim's progress.
- **Tim's take:** "My nemesis is my friend now? I didn't see that coming. Which is suspicious."
- **Closing call:** Mom: "Timmy, a nice man called Bowles asked for a job reference. I said you were a good boy."

## Mechanics

### Memory-wipe flashes

- Elite Flash Agents and wall-mounted flash traps. A wipe applies one effect for **5 s**, shown by an icon:
  - **Reversed controls** (left is right).
  - **No interface** (hat layers and meters hidden).
  - **Forgotten platforms:** platforms Tim has already crossed in this segment fade away.
- Tunables: `wipe_duration_s = 5`.

### Lost abilities (exception to global rules)

- In 17-1 a scripted wipe removes the wall jump; in 17-3 another removes the glide. Each ability comes back when Tim picks up its **memory** (a glowing photo) later in the same level.
- This is the only world where abilities are removed. Clearly flagged in the level's Ki.

### Pneumatic tubes

- Tubes that shoot Tim along their path at **10 m/s**. Junctions let him choose a branch with left/right while inside.

### Photocopiers

- A photocopier scanning Tim creates a hostile copy that repeats his last **3 s** of moves on a loop. Copies hurt on contact and vanish after **10 s**.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Biting filing cabinet | Drawers snap open when Tim passes | Drawer rattles for 0.5 s | Pass right after a snap; Truth Slam closes it | 1 Truth Slam |
| Hopping rubber stamp | Hops and stamps; a stamp mark sticks Tim in place for 1 s | Rises high before stamping | Dodge the mark; stomp it after it lands | 1 |
| Photocopier | Scans a strip of floor; creates a hostile copy of Tim | Green scan light sweeps | Avoid the scan, or lead the copy into a hazard | Can't be woken |

### Recurring enemies used

- **Flash Agent:** elite version (memory wipes instead of reversed controls only).
- **Agent in Black:** as archivists.
- **Special Agent Bowles:** boss.

## Levels

### 17-1 The Mail Room (world role: Ki)

Mechanic: **lost ability** (wall jump).

| Segment | Content |
| --- | --- |
| Ki | Tim enters; a flash wipes his wall jump. A wall he can't climb, a sign: "Lost something? Check the mail." |
| Shō | Sorting belts and mail slots, archivists, stamps. Tim finds his way without the wall jump. |
| Ten | The wall jump's memory is in a parcel on a belt heading for the shredder: Tim chases it along the belts. |
| Ketsu | With the wall jump back, a calm climb up the mail chute. |

- **Evidence:** in a dead-letter box (main path), on a sorting belt, in the shredder room.
- **Classified File:** recover the memory before the parcel reaches the second belt.

### 17-2 Pneumatic Post (world role: Shō)

Mechanic: **pneumatic tubes**.

| Segment | Content |
| --- | --- |
| Ki | One tube, one junction: Tim learns to choose a branch. |
| Shō | A network of tubes with flash traps at exits and stamps waiting at landings. |
| Ten | A tube runs through a flash trap on purpose: Tim's controls reverse inside the tube, so he must pick junction branches backwards. |
| Ketsu | A calm ride to the Forgetting Department. |

- **Evidence:** at a hidden tube exit (main path), in a jammed capsule, on a tube's roof.
- **Classified File:** reach the end taking the shortest route.
- **Extras:** Crumbs inside a pneumatic capsule (she came out fine).

### 17-3 The Forgetting Department (world role: Ten)

Mechanic: **memory-wipe flashes**.

| Segment | Content |
| --- | --- |
| Ki | A single flash trap: reversed controls on a safe floor. |
| Shō | Offices with elite Flash Agents: no-interface and forgotten-platform wipes. A wipe removes the glide. |
| Ten | Tim uses a forgotten-platform wipe on purpose: the platforms behind him fade, revealing a hidden room where the glide's memory waits. |
| Ketsu | A calm corridor of filing cabinets with the glide back. |

- **Evidence:** in an office drawer (main path), in the hidden room, on a desk lamp.
- **Classified File:** cross the offices without being wiped.
- **Extras:** Red-String Clue (a compass spinning in a filing drawer, labeled "Bermuda – misfiled").

### 17-4 The Endless Files (world role: Ten)

Mechanic: **photocopiers**, in a vertical climb.

| Segment | Content |
| --- | --- |
| Ki | A shaft of shelves with one photocopier: Tim sees his copy loop and dodges it. |
| Shō | Cabinets opening and closing as steps, biting cabinets, photocopiers on several floors. |
| Ten | Tim lets a copy of himself press a switch that he can't reach at the same time, then climbs past it. |
| Ketsu | A calm climb to Bowles's office door. |

- **Evidence:** on a high shelf (main path), behind a photocopier, inside a cabinet.
- **Classified File:** climb without creating any copy.
- **Extras:** Mom's Recipe Card in the archive's coffee room.

### 17-5 Bowles's Office (world role: Ketsu, boss)

- **Approach:** a short corridor of flash traps.
- **Boss:** Special Agent Bowles (third fight).
- **Classified File:** beat the boss without being hit.

## Boss: Special Agent Bowles (third fight)

Arena: Bowles's office, with desks, filing cabinets and two photocopiers.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | All his earlier moves: boxes, flash, backup agents | Same telegraphs as worlds 1 and 10 | Same openings: hit him while he's dazzled |
| 2 | Uses the photocopiers to create two copies of Tim | Copier lights sweep | Lead the copies into Bowles: they hurt him too |
| 3 | Midway, a letter arrives: Bowles is laid off. The fight stops | Pneumatic capsule arrives with a bell | No hit: Tim reads the letter with him. Scripted end |

Health: 3 hits in phases 1–2; phase 3 is a scene.

## PC/console extension

- A longer, branching climb through the files with optional archive rooms (inside Shō of 17-4).

## Data skeleton

```yaml
world:
  id: w17
  name: "The Archive"
  act: 4
  mechanics_introduced: [memory_wipe, lost_abilities, pneumatic_tubes, photocopier]
  tileset: the_archive
  enemies: [biting_cabinet, rubber_stamp, photocopier, flash_agent_elite, agent_black]
  boss: bowles_3
  levels:
    - { id: w17_l1, name: "The Mail Room",              world_role: ki,    type: standard, mechanic: lost_wall_jump }
    - { id: w17_l2, name: "Pneumatic Post",             world_role: sho,   type: standard, mechanic: pneumatic_tubes }
    - { id: w17_l3, name: "The Forgetting Department",  world_role: ten,   type: standard, mechanic: memory_wipe, red_string_clue: true }
    - { id: w17_l4, name: "The Endless Files",          world_role: ten,   type: standard, mechanic: photocopier }
    - { id: w17_l5, name: "Bowles's Office",            world_role: ketsu, type: boss, boss: bowles_3 }
```

## Done when

- Removed abilities always come back within the same level, and the player is told so.
- Wipe effects are always shown with an icon and a countdown; the icon stays visible even during the no-interface wipe.
- After 17-5, Bowles appears in the hub.
