# World 6 – The Bermuda Triangle

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w06` |
| Act | II – Beneath the Surface (world 1 of 5) |
| Previous / next | [World 5 – Chemtrails](w05-chemtrails.md) / [World 7 – Atlantis](w07-atlantis.md) |
| Conspiracy | Ships and planes vanish without a trace. |
| Keeper (boss) | Admiral Compass |
| Mechanics introduced | Spiral gravity, sinking wrecks, time bubbles |
| Abilities available | Act I set (Level It, Measure, Reflector, Lizard Lens, wall jump, glide) |
| Tileset | `bermuda` (wreck beach, galleons, seaplanes, oil rig, whirlpool walls) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** Tim washes up on a beach of wrecks from every era. Insider404: "Follow the water down."
- **During the world:** compasses spin, clocks run at different speeds, and everything is slowly pulled toward a giant whirlpool.
- **Reveal (level 5):** at the bottom of the whirlpool there's an elevator with a brass sign: "Atlantis – Guest Entrance".
- **Tim's take:** "Nobody vanished. They just went on holiday. Underwater. Suspicious."
- **Closing call:** Mom: "Timmy, did you pack a swimsuit? You'll catch a cold."
- **Act II rule:** from this world on, levels combine the world's mechanic with one earlier mechanic (see 00-general.md, Difficulty curve).

## Mechanics

### Spiral gravity

- Near the whirlpool, gravity points toward its center instead of straight down. "Down" rotates smoothly as Tim moves around the spiral.
- The camera rotates with gravity, at most **90°/s**, so the screen never spins too fast on a phone.
- Tunables: `spiral_camera_max_deg_s = 90`.

### Sinking wrecks

- Wreck platforms start sinking **1 s** after Tim lands and are under water after **3 s**. They rise again after **4 s**.
- Water is a death in this world (Tim can't swim until world 7).

### Time bubbles

- Spherical zones where time runs at a different speed for everything except Tim: **slow bubbles** (0.4×) and **fast bubbles** (1.8×).
- Inside a slow bubble, falling debris becomes platforms and enemies are easy to hit. Inside a fast bubble, moving platforms cycle quickly.
- Tunables: `slow_bubble_scale = 0.4`, `fast_bubble_scale = 1.8`.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Ghost pirate | Fades in and out on a 2 s rhythm; only hurts while solid | Outline sharpens 0.4 s before becoming solid | Hit while solid; pass through while faded | 1 |
| Armored crab | Walks sideways with a shielded front | Claws snap twice | Hit from behind or Truth Slam | 2 |
| Flying fish | Crosses the screen in waves of 3–5 | Splash on the water surface | Duck, or stomp to bounce | 1 |
| Haywire compass | Spins and pushes Tim with a magnetic field | Needle spins faster | Level It on a nearby platform keeps Tim steady; Level Swing stops it | 1 |

### Recurring enemies used

- **Agent in Black:** in diving suits, on the oil rig.
- **Globe Ball:** as barnacle-covered cannonballs rolling down galleon decks.

## Levels

### 6-1 Shipwrecked (world role: Ki)

Mechanic: **haywire compasses** and **sinking wrecks** on a beach.

| Segment | Content |
| --- | --- |
| Ki | A beach of wrecks at low tide: one compass, solid ground, sinking crates in shallow pools. |
| Shō | Compasses pushing Tim toward the water, crabs, ghost pirates on a stranded galleon. |
| Ten | The tide comes in: the beach becomes a chain of sinking wrecks, and the compasses push Tim from one to the next. |
| Ketsu | A calm walk along the galleon's deck to the open sea. |

- **Evidence:** in the galleon's captain's cabin (main path), on top of a seaplane wing, inside a sunken chest in a pool.
- **Classified File:** cross the high-tide chain without touching the water once.

### 6-2 Ship Graveyard (world role: Shō)

Mechanic: **sinking wrecks** combined with **glide**.

| Segment | Content |
| --- | --- |
| Ki | Galleons in a row: Tim learns the sinking rhythm and glides between masts. |
| Shō | Ghost pirates on the decks, flying fish waves, cannonballs rolling down tilted decks. |
| Ten | A galleon breaks in half: its two halves sink at different times, and Tim must read which one rises next. |
| Ketsu | A gentle glide over the last wrecks to an oil rig. |

- **Evidence:** in a crow's nest (main path), under a capsized hull, on a rising half-galleon.
- **Classified File:** cross the graveyard without gliding.
- **Extras:** Crumbs on a floating barrel.

### 6-3 Time Anomaly (world role: Ten)

Mechanic: **time bubbles**.

| Segment | Content |
| --- | --- |
| Ki | The oil rig: one slow bubble around a falling crane hook, which becomes a platform. |
| Shō | Slow and fast bubbles together, pirates fading in and out at different speeds. |
| Ten | Tim carries a small slow bubble with a crate (exception: the only portable bubble in the game) and places it to freeze a spinning hazard. |
| Ketsu | A walkway where all clocks have stopped. A calm route to the whirlpool's rim. |

- **Evidence:** inside a fast bubble's rotating platform (main path), on the crane, in the rig's control room.
- **Classified File:** cross the anomaly without entering any slow bubble.
- **Extras:** Red-String Clue (a filing cabinet floating out of time, labeled "Archive – misplaced"). Mom's Recipe Card in the rig's galley.

### 6-4 Into the Whirlpool (world role: Ten)

Mechanic: **spiral gravity**.

| Segment | Content |
| --- | --- |
| Ki | The whirlpool's outer rim: gravity starts bending, with wide walkways. |
| Shō | Wrecks circling the spiral, crabs, cannonballs rolling around the curve. |
| Ten | The camera turns upside down as Tim walks around the inside of the funnel; Level It keeps a tilted wreck steady. |
| Ketsu | A slow spiral descent to the bottom, where a giant ship waits. |

- **Evidence:** on a circling seaplane (main path), in a wreck's hold, at the very center of the spiral.
- **Classified File:** reach the bottom with no damage.

### 6-5 Eye of the Storm (world role: Ketsu, boss)

- **Approach:** a short run across wrecks circling the bottom of the whirlpool.
- **Boss:** Admiral Compass.
- **Classified File:** beat the boss without being hit.

## Boss: Admiral Compass

Arena: the deck of his ship, at the bottom of the whirlpool, with masts and a giant wheel.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Cannon broadsides in a fan across the deck | Cannons roll out for 0.8 s | Hide behind masts; after each broadside he reloads for 3 s: hit him |
| 2 | Water tentacles sweep the deck low and high | Water bulges at the deck's edge for 0.6 s | Jump onto the masts for low sweeps, drop for high ones; hit him when tentacles retreat |
| 3 | He spins the whirlpool faster, spiral gravity tightens | The wheel glows | Turn the wheel the other way (3 Level Swings) to reverse the whirlpool, then hit the stunned Admiral |

Health: 3 hits per phase.

## PC/console extension

- A free-roaming sea between wrecks, sailing on a raft (inside Shō of 6-2).

## Data skeleton

```yaml
world:
  id: w06
  name: "The Bermuda Triangle"
  act: 2
  mechanics_introduced: [spiral_gravity, sinking_wrecks, time_bubbles]
  tileset: bermuda
  enemies: [ghost_pirate, armored_crab, flying_fish, haywire_compass, agent_black_diver, globe_ball_cannonball]
  boss: admiral_compass
  levels:
    - { id: w06_l1, name: "Shipwrecked",        world_role: ki,    type: standard, mechanic: haywire_compass }
    - { id: w06_l2, name: "Ship Graveyard",     world_role: sho,   type: standard, mechanic: sinking_wrecks }
    - { id: w06_l3, name: "Time Anomaly",       world_role: ten,   type: standard, mechanic: time_bubbles, red_string_clue: true }
    - { id: w06_l4, name: "Into the Whirlpool", world_role: ten,   type: standard, mechanic: spiral_gravity }
    - { id: w06_l5, name: "Eye of the Storm",   world_role: ketsu, type: boss, boss: admiral_compass }
```

## Done when

- The spiral camera never rotates faster than the tunable limit.
- Water is a death in this world and the player is told so in 6-1's Ki.
- The portable slow bubble in 6-3 is the only one in the game.
