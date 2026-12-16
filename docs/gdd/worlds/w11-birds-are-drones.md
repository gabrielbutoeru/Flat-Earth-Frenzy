# World 11 – Birds Are Drones

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w11` |
| Act | III – Eyes in the Sky (world 1 of 5) |
| Previous / next | [World 10 – Finland Doesn't Exist](w10-finland-doesnt-exist.md) / [World 12 – Weather Control](w12-weather-control.md) |
| Conspiracy | Birds are surveillance drones. |
| Keeper (boss) | Mother Pigeon, a pigeon-shaped airship that spawns drones |
| Mechanics introduced | Satellite Dish (pilot a drone), grinding on power lines |
| Abilities available | Worlds 1–10 set + Satellite Dish |
| Tileset | `roundsville_day` (streets, park, power pylons, charging tower) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** back in Roundsville, overrun by pigeon drones. Insider404: "First fragment: where the birds sleep."
- **During the world:** Tim passes his own house in 11-1. Mom isn't home; a note on the door says "At the bowling tournament". The Woke Ones hang around the park arguing about whose theory is right.
- **Reveal (level 5):** the first Dome Remote fragment is inside Mother Pigeon's core.
- **Tim's take:** "I always said birds weren't real. Well, I said it once. Now I'm saying it a lot."
- **Closing call:** Mom: "Timmy, did you stop by the house? The door was open and there were feathers. Metal ones."
- **Mom clue planted:** the bowling-tournament note (see 00-general.md, Endings).
- **Naming note:** the world is called Birds Are Drones, not after the existing satirical brand (see 00-general.md, Tone).

## Mechanics

### Satellite Dish (hat power)

- Aim at a pigeon drone within **6 m** and press the button: Tim's body freezes in place and the player flies the drone for **8 s**.
- The hacked drone can press switches, pick up Evidence, carry light objects and ram enemies. When the time ends or the drone is hit, control returns to Tim.
- While Tim's body is frozen, enemies ignore him; hazards he was already touching still hurt.
- Tunables: `dish_range_m = 6`, `drone_control_s = 8`.

### Grinding on power lines

- Landing on a cable snaps Tim onto it; he slides at **7 m/s** in his facing direction and can jump between cables.
- Sparks along a cable mark a hazard ahead; jump over them.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Scout pigeon | Hovers and flags Tim; flagged Tim is targeted by the next bombers | Red LED blinks fast | Stomp it, or hack it with the Dish | 1 |
| Bomber pigeon | Flies over and drops white "projectiles" in a line | Wings flap faster above Tim | Move sideways; shelter under awnings | 1 |
| Kamikaze pigeon | Dives straight at Tim | Stops mid-air and beeps for 0.6 s | Sidestep; it crashes and is out | — |
| Armored seagull | Steals foil and Evidence-adjacent items, flies off | Squawks before swooping | Stomp mid-swoop to get the item back | 2 |
| Society traffic warden | Whistles: Tim freezes for 1 s if he's within 5 m | Raises the whistle for 0.6 s | Stay out of range or hit from behind | 1 |

### Recurring enemies used

- **Pigeon Drone:** the world's lead enemy (all the variants above are pigeon drones).
- **Sheeple:** the townspeople again, hypnotized by the drones.
- **Mind-Control Mast:** on rooftops, recharging drones.

## Levels

### 11-1 Back in Roundsville (world role: Ki)

Mechanic: **Satellite Dish**.

| Segment | Content |
| --- | --- |
| Ki | Tim's street: one slow pigeon drone. Tim hacks it and flies it to a switch that opens a garage door. |
| Shō | More drones, scouts flagging Tim, Sheeple on the sidewalks. Tim passes his house: the bowling note on the door. |
| Ten | A drone carries an Evidence high above the street: Tim hacks another drone and rams the first to make it drop. |
| Ketsu | A calm walk to the edge of town, with pylons on the horizon. |

- **Evidence:** at Tim's house mailbox (main path), on a rooftop reached by drone, the one carried by the drone in Ten.
- **Classified File:** finish the level using the Dish only twice.

### 11-2 High-Voltage Lines (world role: Shō)

Mechanic: **grinding**, combined with the Dish.

| Segment | Content |
| --- | --- |
| Ki | A long cable between two pylons, no hazards. |
| Shō | Parallel cables at different heights, sparks, bomber pigeons above. |
| Ten | A broken cable: Tim hacks a drone to carry the cable's end to the next pylon and reconnect it, then grinds across. |
| Ketsu | A calm grind down into the town park. |

- **Evidence:** on a pylon top (main path), on a low cable, on a cable reached only by drone.
- **Classified File:** grind the whole level without touching the ground.

### 11-3 The Park (world role: Ten)

Mechanic: **flocks** (many drones at once).

| Segment | Content |
| --- | --- |
| Ki | Benches and a few pigeons pecking: Tim learns that hacking one drone makes the flock scatter. |
| Shō | Flocks, armored seagulls stealing items, traffic wardens on the paths, the Woke Ones arguing. |
| Ten | Tim hacks a drone and flies it into the flock's leader: the whole flock follows the hacked drone, forming a moving platform line. |
| Ketsu | A calm fountain area, then the path to the charging tower. |

- **Evidence:** in the fountain (main path), on the bandstand roof, stolen by a seagull.
- **Classified File:** cross the park without any scout flagging Tim.
- **Extras:** Red-String Clue (a drone's blueprint with a castle crest: "Falconry unit – medieval division"). Crumbs chasing a pigeon drone (she's winning).

### 11-4 The Charging Tower (world role: Ten)

Mechanic: **stealth with hacking**.

| Segment | Content |
| --- | --- |
| Ki | The tower base: drones charging on racks. Hacking a charging drone is silent. |
| Shō | Floors with Mind-Control Masts, wardens, scouts on patrol. |
| Ten | Tim hacks a drone to unplug the tower's charger: all drones on the floor drop and become platforms for a few seconds. |
| Ketsu | A calm climb to the roof, where the Nest waits. |

- **Evidence:** in a charging rack (main path), in the control booth, on the tower's antenna.
- **Classified File:** reach the roof without triggering an alarm.
- **Extras:** Mom's Recipe Card in the tower's break-room fridge.

### 11-5 The Nest (world role: Ketsu, boss)

- **Approach:** a short grind along cables up to the airship's mooring line.
- **Boss:** Mother Pigeon.
- **Classified File:** beat the boss without being hit.

## Boss: Mother Pigeon

Arena: rooftops under the airship, with awnings and a mooring cable.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Releases waves of drones | Hatch opens with a coo | Hack a drone and fly it up to a weak point under the belly (3 weak points) |
| 2 | Bursts of white "projectiles" across the arena | Belly bulges for 1 s | Shelter under awnings; grind the mooring cable up to hit the beak |
| 3 | Opens the main hatch; the core is exposed but guarded by kamikaze drones | Core lights up | Fly a hacked drone through the hatch into the core |

Health: 3 hits per phase.

## PC/console extension

- An explorable town square with side challenges for the Woke Ones (inside Shō of 11-3).

## Data skeleton

```yaml
world:
  id: w11
  name: "Birds Are Drones"
  act: 3
  mechanics_introduced: [satellite_dish, cable_grind, flocks]
  tileset: roundsville_day
  enemies: [scout_pigeon, bomber_pigeon, kamikaze_pigeon, armored_seagull, traffic_warden, sheeple, mind_control_mast]
  boss: mother_pigeon
  levels:
    - { id: w11_l1, name: "Back in Roundsville", world_role: ki,    type: standard, mechanic: satellite_dish }
    - { id: w11_l2, name: "High-Voltage Lines",  world_role: sho,   type: standard, mechanic: cable_grind }
    - { id: w11_l3, name: "The Park",            world_role: ten,   type: standard, mechanic: flocks, red_string_clue: true }
    - { id: w11_l4, name: "The Charging Tower",  world_role: ten,   type: standard, mechanic: stealth_hacking }
    - { id: w11_l5, name: "The Nest",            world_role: ketsu, type: boss, boss: mother_pigeon }
```

## Done when

- Flying a hacked drone uses the same touch layout as moving Tim.
- Tim is safe from damage while frozen during drone control, except from hazards he was already touching.
- The first Dome Remote fragment appears in the hub after 11-5.
