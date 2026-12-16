# World 13 – Crop Circles

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w13` |
| Act | III – Eyes in the Sky (world 3 of 5) |
| Previous / next | [World 12 – Weather Control](w12-weather-control.md) / [World 14 – The Sun Is a Spotlight](w14-sun-is-a-spotlight.md) |
| Conspiracy | Aliens draw messages in the fields. |
| Keeper (boss) | The Alien Combine |
| Mechanics introduced | Combine harvester (cutting paths and circles), abducted cows as platforms, top-down drawing |
| Abilities available | Worlds 1–12 set |
| Tileset | `farmland` (wheat fields, farms, barns, night sky with UFOs) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** endless wheat fields. Insider404: "Third fragment: read the fields."
- **During the world:** alien farmers in overalls tend the fields by night. Cows float up into the sky and come back down confused.
- **Mom clue planted (level 4):** the giant drawing Tim completes from above is a bowling ball with three holes, the Society's symbol. Tim thinks it's "a cosmic bowling invitation".
- **Reveal (level 5):** the third Dome Remote fragment. The remote is complete, but its screen says "Enter activation code". Insider404: "The code is above the sun."
- **Tim's take:** "Above the SUN? Fine. I'll need sunscreen."
- **Closing call:** Mom: "Timmy, did you see the fields on the news? Somebody drew a bowling ball. Lovely."

## Mechanics

### Combine harvester

- A vehicle Tim drives in side view (and top-down in some sequences). It cuts wheat in its path, leaving a flat trail.
- Closing a loop of cut wheat around a marker completes a **circle**: the marker lights a beam of light (a platform column) or raises a stone platform.
- The harvester can't jump; Tim exits it to platform and re-enters at any time.

### Abducted cows

- Cows float upward in UFO tractor beams at **1.5 m/s**, then drop when the beam moves on. Tim can stand on a cow while it floats.

### Top-down drawing

- In marked sequences the camera goes top-down: the harvester's trail draws a shape; completing the outline shown on a farmer's sketch triggers the reveal.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Alien farmer | Throws pitchforks in an arc | Raises the pitchfork for 0.6 s | Dodge the arc; stomp him | 1 |
| Sentry scarecrow | Turns its head on a cycle; seeing Tim calls UFOs | Head creaks before turning | Move while it looks away; hide in tall wheat | Can't be woken |
| Possessed tractor | Drives straight lines through the wheat at speed | Headlights flash | Get out of its lane; it stalls against a cut circle | 2 |
| Radar chicken | Pecks around; clucks loudly if Tim runs nearby, alerting scarecrows | Stops pecking and stares | Walk, don't run | 1 |

### Recurring enemies used

- **Pigeon Drone:** as "crows" over the fields.
- **Know-It-All:** as an alien agronomist whose pages float over the wheat.

## Levels

### 13-1 The Countryside (world role: Ki)

Mechanic: **combine harvester**.

| Segment | Content |
| --- | --- |
| Ki | A small field and a harvester: Tim cuts a path to the farmhouse. |
| Shō | Bigger fields, farmers, a possessed tractor crossing lanes. |
| Ten | Tim cuts a circle around a marker for the first time: a beam of light rises and becomes a column he climbs. |
| Ketsu | A calm drive along a field road to the maze. |

- **Evidence:** in the farmhouse porch (main path), inside the first circle, on top of a hay barn.
- **Classified File:** complete the level without stopping the harvester.

### 13-2 The Wheat Maze (world role: Shō)

Mechanic: **stealth in tall wheat**, combined with the harvester.

| Segment | Content |
| --- | --- |
| Ki | Tall wheat that hides Tim from a single scarecrow. |
| Shō | A maze of wheat walls, scarecrows on posts, radar chickens. |
| Ten | Tim cuts a new path through the maze walls with the harvester, but every cut removes cover: he must plan which walls to keep. |
| Ketsu | A calm exit into an open field at dusk. |

- **Evidence:** in a maze dead end (main path), on a scarecrow's post, in the chicken coop.
- **Classified File:** cross the maze without any scarecrow seeing Tim.
- **Extras:** Crumbs asleep on a hay bale.

### 13-3 Night of Lights (world role: Ten)

Mechanic: **abducted cows**.

| Segment | Content |
| --- | --- |
| Ki | One UFO, one cow rising slowly: Tim rides it to a roof. |
| Shō | Several UFOs moving, cows rising and dropping, farmers below. |
| Ten | Tim cuts a circle under a UFO's path: the beam stops over the circle, keeping a cow floating there as a permanent platform. |
| Ketsu | A calm ride on a cow up to a hill overlooking the fields. |

- **Evidence:** on a barn roof (main path), on a cow at the top of its rise, inside a UFO's landing ring.
- **Classified File:** cross the level without touching the ground after the first cow.
- **Extras:** Red-String Clue (a weather-control remote dropped by a UFO: "Hail on demand").

### 13-4 The Big Picture (world role: Ten)

Mechanic: **top-down drawing**.

| Segment | Content |
| --- | --- |
| Ki | Top-down camera: Tim draws a simple circle in a small field. |
| Shō | Larger shapes, tractors and farmers crossing the field, wheat that regrows slowly. |
| Ten | The final drawing is huge: the camera zooms out as Tim completes it, revealing a bowling ball with three holes. |
| Ketsu | Back to side view: a calm drive to the farm where the Alien Combine waits. |

- **Evidence:** at the center of the first shape (main path), at the edge of the big drawing, in a farmer's shed.
- **Classified File:** draw the big picture without crossing your own trail.
- **Extras:** Mom's Recipe Card in the farm kitchen.

### 13-5 Harvest (world role: Ketsu, boss)

- **Approach:** a short field drive with farmers and a tractor.
- **Boss:** The Alien Combine.
- **Classified File:** beat the boss without being hit.

## Boss: The Alien Combine

Arena: a large field with uneven ground, seen from the side, with Tim in his own harvester.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Chases Tim along the furrows | Its blades spin up | Lead it into a stone; it stalls for 2 s: get out and stomp its cab |
| 2 | Launches hay bales that roll like Globe Balls | Its chute aims for 0.8 s | Level the ground to stop the bales, then climb them to its cab |
| 3 | Tries to escape across the field | Engines roar | Cut a full circle around it with your harvester: the circle lights up and lifts it into the air |

Health: 3 hits in phases 1–2; phase 3 ends when the circle closes.

## PC/console extension

- A full open field where players can draw custom circles for foil rewards (inside Shō of 13-4).

## Data skeleton

```yaml
world:
  id: w13
  name: "Crop Circles"
  act: 3
  mechanics_introduced: [combine_harvester, crop_circle, abducted_cows, topdown_drawing]
  tileset: farmland
  enemies: [alien_farmer, sentry_scarecrow, possessed_tractor, radar_chicken, pigeon_drone_crow, know_it_all]
  boss: alien_combine
  levels:
    - { id: w13_l1, name: "The Countryside",  world_role: ki,    type: standard, mechanic: combine_harvester }
    - { id: w13_l2, name: "The Wheat Maze",   world_role: sho,   type: standard, mechanic: wheat_stealth }
    - { id: w13_l3, name: "Night of Lights",  world_role: ten,   type: standard, mechanic: abducted_cows, red_string_clue: true }
    - { id: w13_l4, name: "The Big Picture",  world_role: ten,   type: standard, mechanic: topdown_drawing }
    - { id: w13_l5, name: "Harvest",          world_role: ketsu, type: boss, boss: alien_combine }
```

## Done when

- The bowling-ball drawing in 13-4 is clearly readable when the camera zooms out.
- Top-down sequences work with the same touch buttons (left/right steers, no extra controls).
- The complete Dome Remote (3 fragments) appears in the hub after 13-5, showing "Enter activation code".
