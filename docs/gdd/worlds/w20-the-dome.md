# World 20 – The Dome

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w20` |
| Act | IV – The Truth (world 5 of 5, end of the story) |
| Previous / next | [World 19 – The Ice Wall](w19-ice-wall.md) / [World 21 – Source Code](w21-source-code.md) (secret) |
| Conspiracy | Flat-earth belief: the disc is sealed under a huge transparent dome. |
| Keeper (boss) | The Grand Geodesist, a giant suit of armor shaped like a bowling ball. Inside: Mom |
| Mechanics introduced | Climbing the Dome's curved surface (rotating camera), opening panels with the Dome Remote |
| Abilities available | Every ability in the game |
| Tileset | `the_dome` (the Edge's waterfalls, the Dome's glass surface, the control room) |
| Death target per level | 5–10 (Act IV) |

## Story

- **Opening:** at the Edge of the world, water pours into the void. The Dome rises above. Insider404: "Last stop."
- **During the world:** Tim climbs the Dome with the complete, activated remote. The Keepers he beat come back in a final gauntlet.
- **Reveal (level 5):** the Grand Geodesist's armor opens: it's Mom. The full ending scene, the key exchange about Insider404 and the post-credits scene are in 00-general.md, Endings (Ending A).
- **Tim's take (before the reveal):** "Whoever you are, I've done my research!"
- **No closing call:** for the first time in the game, Mom doesn't call. She's already there.

## Mechanics

### Climbing the Dome

- The Dome's surface curves away from the camera; climbing it rotates the camera gradually so "up" follows the surface, at most **90°/s**.
- Glass is slippery unless Tim is on a maintenance strip (marked rails); the Ice Pick grips the glass too.

### The Dome Remote

- Context action at panel sockets: opens or closes a panel of the Dome for **6 s**, creating a ledge (open) or a sealed surface (closed).
- Some panels are on timers that the remote can only delay.
- Tunables: `dome_panel_open_s = 6`.

## Enemies

### World enemies

- **Elite versions of every recurring enemy** (Agent in Black, Flash Agent, Sheeple, Lab-Coat Lizard, Scaled Guard, Pigeon Drone, Hooded Acolyte): faster telegraphs (at least 0.4 s, never less), one extra hit to wake up.
- **Giant Globe Balls:** roll down the Dome's curve; leveling a section of glass stops them.

### Recurring enemies used

- All of them, as listed above. No new world enemies: this world is the final exam.

## Levels

### 20-1 The Edge of the World (world role: Ki)

Mechanic: **waterfalls at the Edge**, combined with glide and wall jump.

| Segment | Content |
| --- | --- |
| Ki | Rocks along the Edge, with the waterfalls pouring into the void beside them. |
| Shō | Jumps between waterfall streams (they push Tim down), elite agents on the rocks. |
| Ten | A waterfall reverses (water flowing up into the Dome's vents): Tim rides it upward. |
| Ketsu | A calm walk to the base of the Dome. |

- **Evidence:** behind a waterfall (main path), on a rock in the void, at the base of the Dome.
- **Classified File:** reach the Dome without being pushed down by any waterfall.

### 20-2 Climbing the Dome (world role: Shō)

Mechanic: **Dome climbing** and **the remote's panels**.

| Segment | Content |
| --- | --- |
| Ki | A maintenance strip up the glass, one panel to open as a ledge. |
| Shō | Panels on timers, giant Globe Balls rolling down, pigeon drones patrolling. |
| Ten | Tim closes a panel under a rolling Globe Ball so it rolls over the sealed surface and off the side, clearing the path. |
| Ketsu | A calm climb as the stars appear outside the glass. |

- **Evidence:** on a maintenance strip (main path), inside an open panel, on the Dome's outer rim.
- **Classified File:** climb with at most 5 panel openings.
- **Extras:** Crumbs sitting on the glass, looking out at the stars. Mom's Recipe Card in a maintenance locker (its margin note: "For Timmy, when he finally gets here").

### 20-3 Hall of Keepers (world role: Ten)

Mechanic: **boss rush**.

| Segment | Content |
| --- | --- |
| Ki | A gallery of portraits of the 19 Keepers beaten so far; the player picks 4 of them. |
| Shō | Short versions of the first 2 chosen Keepers (one phase each). |
| Ten | Short versions of the other 2 chosen Keepers, fought at the same time. |
| Ketsu | A calm corridor where Bowles (now an ally) waves Tim through. |

- **Evidence:** one after each pair of Keepers (main path), one in the portrait gallery.
- **Classified File:** win the boss rush without being hit.
- **Extras:** Red-String Clue (a key to Mom's basement on a Society keyring).
- **Note:** each Keeper's short version reuses its own phase 2 from its world file.

### 20-4 Control Room (world role: Ten)

Mechanic: **the remote** in a final puzzle.

| Segment | Content |
| --- | --- |
| Ki | The control room's entrance: one console, one panel. |
| Shō | Consoles that open panels across the room, elite guards, a ceiling Eye like the Lodge's. |
| Ten | The room itself is a panel: Tim opens the floor and drops onto the Dome's very top, from outside. |
| Ketsu | A calm walk to the throne at the top of the Dome. |

- **Evidence:** behind a console (main path), on a ceiling beam, on the Dome's top.
- **Classified File:** solve the room without the Eye seeing Tim.

### 20-5 The Grand Geodesist (world role: Ketsu, boss)

- **Approach:** a short walk across the top of the Dome to the throne.
- **Boss:** The Grand Geodesist.
- **After the boss:** Ending A (see 00-general.md, Endings).
- **Classified File:** beat the boss without being hit.

## Boss: The Grand Geodesist

Arena: the top of the Dome, a circular glass floor over the whole disc.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | The bowling-ball armor rolls around the arena | It tucks in with a heavy clunk | Level the floor to stop it, then hit the finger holes (3) |
| 2 | Uses the Keepers' techniques in sequence: eye lasers, gravity flip, weather change, camera flash | Each technique is introduced by its Keeper's sound | The same counter as in the Keeper's world |
| 3 | The armor opens and Mom steps out. Not a fight: she throws slippers and spoonfuls of lasagna | She says "Timmy!" before each throw | Dodge for 30 s until she runs out of steam. Getting hit doesn't hurt (exception: no damage in this phase) |

Health: 3 hits in phases 1–2; phase 3 ends on a timer.

## PC/console extension

- A fourth boss phase (the Grand Geodesist uses all four techniques at once before the armor opens).
- A longer climb up the Dome, with a fully outside section (inside Shō of 20-2).

## Data skeleton

```yaml
world:
  id: w20
  name: "The Dome"
  act: 4
  mechanics_introduced: [dome_climb, dome_remote_panels]
  tileset: the_dome
  enemies: [elite_agent_black, elite_flash_agent, elite_sheeple, elite_lab_coat_lizard, elite_scaled_guard, elite_pigeon_drone, elite_hooded_acolyte, giant_globe_ball]
  boss: grand_geodesist
  levels:
    - { id: w20_l1, name: "The Edge of the World", world_role: ki,    type: standard, mechanic: edge_waterfalls }
    - { id: w20_l2, name: "Climbing the Dome",     world_role: sho,   type: standard, mechanic: dome_climb }
    - { id: w20_l3, name: "Hall of Keepers",       world_role: ten,   type: boss_rush, mechanic: boss_rush, red_string_clue: true }
    - { id: w20_l4, name: "Control Room",          world_role: ten,   type: standard, mechanic: dome_remote_panels }
    - { id: w20_l5, name: "The Grand Geodesist",   world_role: ketsu, type: boss, boss: grand_geodesist }
```

## Done when

- Phase 3 of the final boss can't be lost.
- Ending A plays after 20-5, followed by the post-credits forum post.
- The flickering pixel (access to world 21) appears in the Dome's sky after Ending A.
