# World 9 – Alien Pyramids

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w09` |
| Act | II – Beneath the Surface (world 4 of 5) |
| Previous / next | [World 8 – Hollow Earth](w08-hollow-earth.md) / [World 10 – Finland Doesn't Exist](w10-finland-doesnt-exist.md) |
| Conspiracy | Aliens built the pyramids as power plants. |
| Keeper (boss) | The Mechanical Sphinx |
| Mechanics introduced | Laser Level, rotating mirrors, pushable blocks, flowing sand |
| Abilities available | Worlds 1–8 set + Laser Level |
| Tileset | `pyramids` (dunes, trap corridors, generator halls, sand-filled chambers) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** the tunnel from the Hollow Earth opens under a great pyramid. Insider404: "Follow the power lines. Yes, in a pyramid."
- **During the world:** the pyramid hums. Its chambers are generator halls full of crystals and beams. Hooded acolytes chant in a side room (first light appearance).
- **Reveal (level 5):** the Sphinx guards the third piece of the Edge Map. One area is still blank, up north: where Finland should be.
- **Tim's take:** "A blank space on a secret map. That's where the REAL secret is. Obviously."
- **Closing call:** Mom: "Timmy, are you somewhere hot? Wear a hat. A real one."

## Mechanics

### Laser Level (spirit level)

- Context action: the level projects a perfectly horizontal beam from Tim's position, in the direction he faces, for as long as the button is held (up to **4 s**, then **2 s** cooldown).
- The beam powers crystals, triggers switches, and bounces off mirrors at their angle.
- Tunables: `laser_max_s = 4`, `laser_cooldown_s = 2`.

### Rotating mirrors

- Mirrors on pivots; Level Swing turns them **45°** per hit. Each mirror has 4 positions.

### Pushable blocks

- Stone blocks that Tim pushes by running into them; they slide one tile and stop. Blocks can carry mirrors.

### Flowing sand

- Sand streams that drag Tim at **3 m/s** in their direction. Sand pouring from above fills chambers over time.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Battery mummy | Walks slowly toward Tim; recharges at the nearest crystal when hit | Bandages glow when charged | Hit it, then unplug its cable from the crystal (Level Swing) before it recharges | 2 + unplug |
| Robot scarab | Walks on walls and ceilings, drops onto Tim | Clicks before dropping | Stomp on the floor; Reflector its eye beam | 1 |
| Guardian statue | Moves only when Tim isn't facing it | Stone grinding sound | Keep facing it while backing past; Truth Slam when it's close | 1 Truth Slam |
| Sand snake | Swims in sand, jumps out in an arc | Sand ripples for 0.6 s | Dodge the arc, stomp it when it lands | 1 |

### Recurring enemies used

- **Hooded Acolyte:** first light version; ignores Tim unless he runs inside its room.
- **Know-It-All:** as an "archaeologist" whose pages float over sand pits.

## Levels

### 9-1 Shifting Dunes (world role: Ki)

Mechanic: **flowing sand** (wind-driven dunes).

| Segment | Content |
| --- | --- |
| Ki | Low dunes and gentle sand streams that carry Tim forward. |
| Shō | Streams in both directions, sand snakes, dunes that move with gusts. |
| Ten | A sandstorm reverses the wind: the streams Tim used to go forward now push him back, and he must use the dunes' new shape. |
| Ketsu | A calm walk to the base of the pyramid as the storm clears. |

- **Evidence:** on a dune top (main path), in a half-buried obelisk, behind a sand waterfall.
- **Classified File:** cross the storm without being pushed back past a marker.

### 9-2 Inside the Great Pyramid (world role: Shō)

Mechanic: **pushable blocks** and **guardian statues**.

| Segment | Content |
| --- | --- |
| Ki | A corridor with one block and a pressure plate. |
| Shō | Trap corridors (dart walls, falling ceilings), guardian statues, scarabs on walls. |
| Ten | Tim pushes a block in front of a statue so it can't see him moving, and sneaks past. |
| Ketsu | A quiet chamber with hieroglyphs of flying saucers. The Laser Level attachment is on an altar. |

- **Evidence:** behind a false wall (Measure, main path), on a trap ledge, in the acolytes' side room.
- **Classified File:** cross the trap corridors without triggering a trap.
- **Extras:** Crumbs inside a cat statue (of course).

### 9-3 The Generator Hall (world role: Ten)

Mechanic: **Laser Level** and **mirrors**.

| Segment | Content |
| --- | --- |
| Ki | One crystal, one beam: Tim learns to fire the Laser Level. |
| Shō | Mirrors to rotate, mummies that recharge at the crystals Tim powers. |
| Ten | Tim fires the beam onto a block-mounted mirror and pushes the block while the beam is on, sweeping the reflection across crystals. |
| Ketsu | A last hall where all mirrors align with one shot; the pyramid powers up. |

- **Evidence:** inside a powered crystal (main path), on a mirror platform, behind the generator.
- **Classified File:** power the hall's 5 crystals with 5 shots or fewer.
- **Extras:** Red-String Clue (an alien work order: "Pyramid #3 – deadline yesterday").

### 9-4 Escape from the Pyramid (world role: Ten)

Mechanic: **runner** while sand fills the pyramid.

| Segment | Content |
| --- | --- |
| Ki | Powering the pyramid opens a sand chute: the floor starts to fill slowly. |
| Shō | A run toward the camera through corridors filling with sand, scarabs dropping from above. |
| Ten | The sand reaches the ceiling: Tim rides the sand stream upward through a shaft, like a geyser. |
| Ketsu | Out of the pyramid's top into the evening; a calm slide down its side to the Sphinx. |

- **Evidence:** in a side room during the run (main path), on the shaft's walls, at the pyramid's tip.
- **Classified File:** finish the run without being slowed by sand.
- **Extras:** Mom's Recipe Card in an excavation team's cooler.

### 9-5 The Sphinx (world role: Ketsu, boss)

- **Approach:** a short walk between statues to the Sphinx's paws.
- **Boss:** The Mechanical Sphinx.
- **Classified File:** beat the boss without being hit.

## Boss: The Mechanical Sphinx

Arena: a stone courtyard between the Sphinx's paws, with three mirrors on pedestals.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Riddles in conspiracy logic, multiple choice (3 answers shown as floor tiles) | The Sphinx asks aloud; tiles light up | Stand on the most absurd answer. A wrong answer drops part of the floor (not a death unless Tim falls). 3 right answers end the phase |
| 2 | Rises and fires eye beams across the courtyard | Eyes glow for 0.8 s | Reflect the beams back at its face |
| 3 | Closes its eyes and shields them | Its mouth opens to roar | Rotate the 3 mirrors and fire the Laser Level into its open mouth |

Example riddle: "What has a dome, a wall of ice, and is definitely not round?" Answers: "A snow globe", "A stadium", "THE EARTH" (correct).

## PC/console extension

- A larger pyramid with an optional puzzle wing of mirror rooms (inside Shō of 9-3).

## Data skeleton

```yaml
world:
  id: w09
  name: "Alien Pyramids"
  act: 2
  mechanics_introduced: [laser_level, rotating_mirrors, pushable_blocks, flowing_sand]
  tileset: pyramids
  enemies: [battery_mummy, robot_scarab, guardian_statue, sand_snake, hooded_acolyte_light, know_it_all]
  boss: mechanical_sphinx
  levels:
    - { id: w09_l1, name: "Shifting Dunes",           world_role: ki,    type: standard, mechanic: flowing_sand }
    - { id: w09_l2, name: "Inside the Great Pyramid", world_role: sho,   type: standard, mechanic: pushable_blocks }
    - { id: w09_l3, name: "The Generator Hall",       world_role: ten,   type: standard, mechanic: laser_level, red_string_clue: true }
    - { id: w09_l4, name: "Escape from the Pyramid",  world_role: ten,   type: standard, mechanic: sand_runner }
    - { id: w09_l5, name: "The Sphinx",               world_role: ketsu, type: boss, boss: mechanical_sphinx }
```

## Done when

- The Laser Level is unlocked at the end of 9-2 and used in every later world that needs beams.
- Riddle text fits on a phone screen and is localizable (no answer depends on English wordplay alone).
- A wrong riddle answer is never an instant death.
