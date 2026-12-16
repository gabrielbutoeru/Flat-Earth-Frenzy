# World 8 – Hollow Earth

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w08` |
| Act | II – Beneath the Surface (world 3 of 5) |
| Previous / next | [World 7 – Atlantis](w07-atlantis.md) / [World 9 – Alien Pyramids](w09-alien-pyramids.md) |
| Conspiracy | There's an inhabited world under the crust, with its own sun. |
| Keeper (boss) | T-Rex 3000, a robot dinosaur piloted by a tiny reptilian |
| Mechanics introduced | Gravity crystals (flipped gravity), radial gravity around the inner sun, vines, mine carts |
| Abilities available | Worlds 1–7 set |
| Tileset | `hollow_earth` (vertical shaft, prehistoric jungle, inner sun, mines) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** from Atlantis's lowest level, a shaft drops into the hollow inside of the disc. A tiny sun hangs in the middle.
- **During the world:** a prehistoric jungle with dinosaurs that move a little too smoothly. Friendly underground people wave from their villages and sell foil items.
- **Reveal (level 5):** the defeated T-Rex has a label on its belly: "Made in Area 51". A tunnel leads toward the Egyptian desert.
- **Tim's take:** "Dinosaurs never existed! Wait, I always believed in dinosaurs. Do I still? Yes. No. Research needed."
- **Closing call:** Mom: "Timmy, you sound like you're in a cave. Are you eating enough vegetables?"

## Mechanics

### Gravity crystals

- Hitting a crystal (Level Swing) flips gravity for Tim and loose objects in its zone: floor becomes ceiling.
- The flip lasts until another crystal is hit; there's no timer. Crystal zones are marked by a purple tint.
- Camera flips with a **0.4 s** rotation.

### Radial gravity (inner sun)

- Around the inner sun, gravity points toward the sun's center. Platforms orbit at different speeds.
- The sun's surface is a death; Tim jumps from orbit to orbit.
- Tunables: `inner_sun_orbit_speeds = [10, 15, 22] deg/s`.

### Vines

- Grabbed automatically on contact; Tim swings with left/right and lets go with jump.

### Mine carts

- Carts on rails that run along floors, walls and ceilings (rails force gravity toward the track). Jump to hop between tracks.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Mechanical velociraptor | Hunts in packs of 2–3; jumps at Tim | Crouches and hisses for 0.5 s | Dodge the jump, stomp when it lands | 1 |
| Robot triceratops | Charges in a straight line, breaks walls | Scrapes the ground 3 times | Sidestep; it gets stuck in a wall for 3 s: Truth Slam | 2 |
| Giant mole | Bursts out of the ground where Tim stands | Dirt cracks for 0.7 s | Move away; stomp its head while it's out | 1 |
| Spore mushroom | Releases a cloud that slows Tim to 50% for 2 s | Cap swells | Avoid the cloud; Level Swing bursts it safely | 1 |
| Pterodactyl drone | Flies in, grabs Tim and drops him | Shadow on the ground, screech | Stomp it in flight; it can also carry Tim across gaps if he holds on | 1 |

### Recurring enemies used

- **Lab-Coat Lizard:** as "paleontologists" maintaining the robots.
- **Globe Ball:** as rolling boulders with the Society's face.

## Levels

### 8-1 The Descent (world role: Ki)

Mechanic: **gravity crystals**.

| Segment | Content |
| --- | --- |
| Ki | A vertical shaft: one crystal flips Tim onto the opposite wall's ledges. No enemies. |
| Shō | Crystals placed so Tim must flip mid-fall, moles in the walls, falling rocks. |
| Ten | A boulder rolls down the shaft: flipping gravity makes it roll back up while Tim slips past. |
| Ketsu | A gentle descent into the jungle's canopy, with the inner sun rising. |

- **Evidence:** on a ceiling ledge (main path), inside a mole tunnel, at the shaft's top after the boulder.
- **Classified File:** reach the bottom using at most 4 flips.

### 8-2 Prehistoric Jungle (world role: Shō)

Mechanic: **vines**, combined with gravity crystals.

| Segment | Content |
| --- | --- |
| Ki | The canopy: a chain of vines over a river, no enemies. |
| Shō | Raptor packs on the ground, pterodactyl drones in the air, spore mushrooms on branches. |
| Ten | A triceratops charges through the jungle: Tim swings on vines above it, then rides on its back through a wall. |
| Ketsu | A friendly village: a calm walk among huts, with a foil shop run by the underground people. |

- **Evidence:** on the highest vine (main path), inside a broken wall, in the village chief's hut.
- **Classified File:** cross the canopy without touching the ground.
- **Extras:** Crumbs sitting on a raptor's head (it doesn't notice).

### 8-3 The Inner Sun (world role: Ten)

Mechanic: **radial gravity**.

| Segment | Content |
| --- | --- |
| Ki | A single slow orbit of rocks around the sun: Tim learns to walk around it. |
| Shō | Several orbits at different speeds, pterodactyl drones crossing between them. |
| Ten | A gravity crystal on an orbit flips Tim outward, so he falls away from the sun onto the jungle ceiling. |
| Ketsu | A calm jump back to the outermost orbit and a path down to the mines. |

- **Evidence:** on the fastest orbit (main path), on the jungle ceiling, behind the sun (visible only from one orbit).
- **Classified File:** cross all orbits without standing still for more than 2 s.
- **Extras:** Red-String Clue (a second, smaller sun bulb in a crate marked "Sun – spare").

### 8-4 Upside-Down Mines (world role: Ten)

Mechanic: **mine carts** on wall and ceiling rails.

| Segment | Content |
| --- | --- |
| Ki | A cart ride along the floor; jumps over gaps in the track. |
| Shō | Rails that climb walls and go upside down, moles popping up next to the track. |
| Ten | Two parallel tracks, one on the floor and one on the ceiling: Tim jumps between them as obstacles appear on each. |
| Ketsu | A slow ride out of the mines to the T-Rex's lair. |

- **Evidence:** on a side track (main path), in a mine's dead end, on the ceiling track.
- **Classified File:** finish the double-track section without changing tracks more than 6 times.
- **Extras:** Mom's Recipe Card in the miners' cooler.

### 8-5 The King's Lair (world role: Ketsu, boss)

- **Approach:** a short canyon run with raptors.
- **Boss:** T-Rex 3000.
- **Classified File:** beat the boss without being hit.

## Boss: T-Rex 3000

Arena: a canyon floor with high ledges and a gravity crystal on each side.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Charges and bites along the floor | Lowers its head, roars | Stay on high ledges; when it bites a ledge it gets stuck for 2 s: stomp its snout |
| 2 | Its roar flips the arena's gravity; it walks on the ceiling | Chest lights pulse | Hit the gravity crystals to match its side, then stomp its back |
| 3 | The cockpit opens on its back; the tiny reptilian pilot throws wrenches | The hatch hisses open | Climb its tail and Truth Slam the cockpit |

Health: 3 hits per phase.

## PC/console extension

- A hub village with the underground people, side quests and a larger foil shop (inside Shō of 8-2).

## Data skeleton

```yaml
world:
  id: w08
  name: "Hollow Earth"
  act: 2
  mechanics_introduced: [gravity_crystal, radial_gravity, vines, mine_carts]
  tileset: hollow_earth
  enemies: [mech_raptor, robot_triceratops, giant_mole, spore_mushroom, pterodactyl_drone, lab_coat_lizard, globe_ball]
  boss: trex_3000
  levels:
    - { id: w08_l1, name: "The Descent",        world_role: ki,    type: standard, mechanic: gravity_crystal }
    - { id: w08_l2, name: "Prehistoric Jungle", world_role: sho,   type: standard, mechanic: vines }
    - { id: w08_l3, name: "The Inner Sun",      world_role: ten,   type: standard, mechanic: radial_gravity, red_string_clue: true }
    - { id: w08_l4, name: "Upside-Down Mines",  world_role: ten,   type: standard, mechanic: mine_carts }
    - { id: w08_l5, name: "The King's Lair",    world_role: ketsu, type: boss, boss: trex_3000 }
```

## Done when

- Gravity flips always rotate the camera smoothly and keep Tim readable on screen.
- Radial gravity orbits never put Tim in a position he can't jump out of.
- The "Made in Area 51" label is visible in the boss's defeat scene.
