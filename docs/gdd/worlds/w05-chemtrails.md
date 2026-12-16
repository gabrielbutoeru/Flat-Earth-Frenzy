# World 5 – Chemtrails

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w05` |
| Act | I – The Awakening (world 5 of 5, end of act) |
| Previous / next | [World 4 – Area 51](w04-area-51.md) / [World 6 – The Bermuda Triangle](w06-bermuda-triangle.md) |
| Conspiracy | Planes spray chemicals across the sky. |
| Keeper (boss) | Captain Cirrus, pilot of the tanker plane "The Nebulizer" |
| Mechanics introduced | Antenna Copter (glide), colored trails, solid and fake clouds |
| Abilities available | Worlds 1–4 set + Antenna Copter |
| Tileset | `air_globe` (runway, cloudscape, plane interiors, wings) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** following the flight plan from world 4, Tim sneaks onto the Area 51 runway and steals a cargo plane of the "Air Globe" fleet.
- **During the world:** the fleet sprays colored trails over the clouds. Each color does something different to physics, which Tim takes as proof of mind control.
- **End-of-act reveal (level 5):** the Nebulizer goes down into the Bermuda Triangle. In its flight manual Tim finds a piece of the Edge Map with a note: "The rest is under the sea."
- **Tim's take:** "A map of the EDGE. Of the WORLD. Which is FLAT. Case closed. Well, case opened."
- **Closing call:** Mom: "Timmy, the radio says a plane fell in the ocean. You're not on a plane, are you?"

## Mechanics

### Antenna Copter (hat power)

- Hold jump in the air to glide: fall speed capped at **1.5 m/s**, horizontal speed unchanged.
- Glide works anywhere from now on. Unlocked at the start of level 5-2.
- Tunables: `glide_fall_speed = 1.5 m/s`.

### Colored trails

Trails hang in the air for a few seconds after a plane passes. Touching one applies its effect for **3 s** (shown by Tim's tint).

| Color | Effect |
| --- | --- |
| Green | Slow fall (half of glide speed) |
| Pink | Every landing bounces Tim to full jump height |
| Blue | Gravity flips for 2 s (exception: shorter than the standard 3 s) |
| Yellow | Run speed ×1.6 |

- Effects don't stack: the last trail touched replaces the previous one.
- Tunables: `trail_effect_s = 3`, `blue_flip_s = 2`, `yellow_speed_mult = 1.6`.

### Clouds

- White clouds are solid platforms. Grey clouds look similar but Tim falls through them. The Lizard Lens outlines grey clouds in red.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Society flight attendant | Pushes a drink cart along the aisle or wing at speed | Rings a bell before the push | Jump over the cart; stomp her after it passes | 1 |
| Sprayer steward | Walks with a backpack sprayer, leaving a harmful mist behind | Sprayer nozzle puffs for 0.5 s | Hit from the front (the mist trails behind) | 2 |
| Spy weather balloon | Drifts with a camera; spotting Tim calls a pigeon drone | Camera lens flashes | Pop it with a Level Swing | 1 |
| Jet turbine | Fixed; pulls Tim in when active | Spins up for 1 s | Stay out of range while it's on, glide past when it's off | — |

### Recurring enemies used

- **Pigeon Drone:** first cameo, called by weather balloons.
- **Agent in Black:** runway security (level 1) and plane crew.

## Levels

### 5-1 Take-off (world role: Ki)

Mechanic: **runway runner**, then boarding a moving plane. The glide isn't unlocked yet.

| Segment | Content |
| --- | --- |
| Ki | The runway at dawn: agents patrolling, crates, a parked cargo plane. Stealth to the stairs. |
| Shō | The plane starts rolling: Tim runs toward the camera along the runway, dodging baggage carts, agents chasing. |
| Ten | The plane is taking off: Tim jumps on the landing gear as it lifts and climbs into the hold while the ground falls away. |
| Ketsu | Inside the hold, among crates: a calm climb to the cockpit. The Antenna Copter attachment is in a crate. |

- **Evidence:** in a baggage cart (main path), on the control tower stairs, inside the landing-gear bay.
- **Classified File:** finish the runway run without any agent catching up.

### 5-2 Above the Clouds (world role: Shō)

Mechanic: **glide** and **clouds**.

| Segment | Content |
| --- | --- |
| Ki | Tim jumps out of the cargo plane onto white clouds and learns to glide between them. |
| Shō | Grey clouds mixed in, weather balloons, pigeon drones. The Lens shows which clouds are fake. |
| Ten | A storm front: wind pushes the glide sideways, and Tim rides updrafts to climb. |
| Ketsu | A long, calm glide toward the Air Globe fleet. |

- **Evidence:** on the highest white cloud (main path), inside a grey cloud's hidden pocket, on a weather balloon.
- **Classified File:** cross the grey-cloud field without the Lens.

### 5-3 The Trail Factory (world role: Ten)

Mechanic: **colored trails** (inside the tanker plane).

| Segment | Content |
| --- | --- |
| Ki | A tank room with green and pink tanks: Tim learns slow fall and bounce. |
| Shō | Sprayer stewards, mixed tanks, flight attendants with carts in the aisles. |
| Ten | Pipes that mix colors: Tim chooses which tank feeds the corridor, turning it into a bounce corridor or a slow-fall shaft. |
| Ketsu | The cargo door: Tim uses a yellow trail to sprint and leap out onto the next plane. |

- **Evidence:** behind a mixing valve (main path), on top of the blue tank, in the crew rest area.
- **Classified File:** cross the mixing room using only one trail color.
- **Extras:** Red-String Clue (a crate stamped "Atlantis – all inclusive"). Crumbs in a pet carrier in the hold.

### 5-4 Wing Walk (world role: Ten)

Mechanic: **jumping between planes in flight**.

| Segment | Content |
| --- | --- |
| Ki | One wing, steady wind, a turbine that switches on and off. |
| Shō | Planes flying side by side at different heights; trails in between to bounce or float across. |
| Ten | A stretch toward the camera: planes cross in front of Tim, and blue trails flip him onto the underside of a wing. |
| Ketsu | A calm glide toward the giant Nebulizer on the horizon. |

- **Evidence:** on a tail fin (main path), under a wing (blue trail), on top of a cockpit.
- **Classified File:** reach the Nebulizer without touching any trail.
- **Extras:** Mom's Recipe Card in a galley trolley.

### 5-5 The Nebulizer (world role: Ketsu, boss)

- **Approach:** a short glide across the Nebulizer's escort planes.
- **Boss:** Captain Cirrus.
- **Classified File:** beat the boss without being hit.

## Boss: Captain Cirrus

Arena: the outside of the giant tanker plane, in flight.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Fires colored clouds that change the arena's physics | The nozzles change color for 1 s | Use each color's effect to reach the cockpit window and Level Swing it |
| 2 | Tim must destroy 3 nozzles on the fuselage while turbines pull | Turbines spin up for 1 s | Truth Slam each nozzle while its turbine is off |
| 3 | The plane nosedives; debris flies up | Warning lights flash | Glide down through the debris to the cockpit and hit Cirrus |

Health: phase 1 has 3 hits; phase 2 ends when the 3 nozzles are destroyed; phase 3 has 1 hit.

## PC/console extension

- A longer flight section between the planes, with a full fleet to cross (inside Shō of 5-4).

## Data skeleton

```yaml
world:
  id: w05
  name: "Chemtrails"
  act: 1
  mechanics_introduced: [antenna_copter, colored_trails, fake_clouds]
  tileset: air_globe
  enemies: [flight_attendant, sprayer_steward, spy_balloon, jet_turbine, pigeon_drone, agent_black]
  boss: captain_cirrus
  levels:
    - { id: w05_l1, name: "Take-off",          world_role: ki,    type: standard, mechanic: runway_runner }
    - { id: w05_l2, name: "Above the Clouds",  world_role: sho,   type: standard, mechanic: glide }
    - { id: w05_l3, name: "The Trail Factory", world_role: ten,   type: standard, mechanic: colored_trails, red_string_clue: true }
    - { id: w05_l4, name: "Wing Walk",         world_role: ten,   type: standard, mechanic: plane_hopping }
    - { id: w05_l5, name: "The Nebulizer",     world_role: ketsu, type: boss, boss: captain_cirrus }
```

## Done when

- The glide is unlocked at the start of 5-2 and works in every later world.
- Each trail color has a distinct tint on Tim and a distinct sound.
- The act gate for Act II (30 Evidence) is checked after 5-5.
