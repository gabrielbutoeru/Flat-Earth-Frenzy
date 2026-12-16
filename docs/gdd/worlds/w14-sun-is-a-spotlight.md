# World 14 – The Sun Is a Spotlight

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w14` |
| Act | III – Eyes in the Sky (world 4 of 5) |
| Previous / next | [World 13 – Crop Circles](w13-crop-circles.md) / [World 15 – Nibiru](w15-nibiru.md) |
| Conspiracy | Flat-earth belief: the sun is a spotlight that circles above the disc. |
| Keeper (boss) | Master Watt, the chief electrician |
| Mechanics introduced | Solid shadows, burning light, a moving sun, switchable spotlights |
| Abilities available | Worlds 1–13 set |
| Tileset | `sun_rig` (circular track in the sky, scaffolding, cables, bulb room, spare-moon depot) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** Tim climbs a service ladder hidden in a cloud and reaches the sun's rig: a giant spotlight running on a circular track. "I KNEW the sun was a lamp!"
- **During the world:** electricians in Society overalls maintain the sun. A warehouse stores spare moons, each a different cheese.
- **Reveal (level 5):** from the top of the spotlight Tim sees a huge mirrored sphere approaching: Nibiru, the Society's headquarters. The activation code must be there.
- **Tim's take:** "Above the sun there's a disco ball. Of course there is."
- **Closing call:** Mom: "Timmy, the sun went out for a minute. Was that you? Put on your sunglasses."

## Mechanics

### Solid shadows and burning light

- Shadows cast by objects in the sun's light are solid platforms (dark blue outline). Lit surfaces are normal.
- Standing in the sun's direct beam burns: one hat layer every **1.5 s**.
- Tunables: `sun_burn_interval_s = 1.5`.

### The moving sun

- The sun moves along its circular track at a set speed, so every shadow moves and stretches. Speed per level is a data value.
- Tunables: `sun_track_speed_deg_s = 6` (default).

### Switchable spotlights

- Smaller spotlights with on/off switches cast their own shadows. Turning one on creates a shadow platform in a fixed direction.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Society electrician | Fires sparks along cables | Rubs his gloves, sparks crackle | Jump the sparks; hit him from behind | 1 |
| Giant moth | Follows Tim when he's lit; harmless in shadow | Wings flutter faster when close | Stay in shadow; stomp it | 1 |
| Jumping fuse | Hops along the floor and explodes on contact | Fizzes for 0.5 s before hopping | Avoid; Level Swing knocks it away | 1 |
| Live wire | Fixed hazard that sparks on a cycle | Crackle before sparking | Cross between sparks | — |

### Recurring enemies used

- **Agent in Black:** in electrician overalls.
- **Propaganda Speaker:** rig PA horns ("Mind the light. Round is reassuring.").

## Levels

### 14-1 The Sun Track (world role: Ki)

Mechanic: **the moving sun** (light and shadow basics).

| Segment | Content |
| --- | --- |
| Ki | The rig's edge: Tim learns that shadows are solid and the light burns, with the sun moving slowly. |
| Shō | Scaffolding where shadows sweep as the sun passes, electricians on catwalks. |
| Ten | Tim runs along the track just behind the sun, inside its moving shadow, to cross a stretch of open light. |
| Ketsu | A calm climb into the rig's maintenance tower. |

- **Evidence:** on a shadow ledge (main path), on a catwalk, under the track.
- **Classified File:** cross the open stretch without losing a hat layer.

### 14-2 Solid Shadows (world role: Shō)

Mechanic: **switchable spotlights**.

| Segment | Content |
| --- | --- |
| Ki | One spotlight and a crate: turning it on casts a shadow bridge. |
| Shō | Several spotlights whose shadows overlap and cancel each other's light, moths drawn to lit areas. |
| Ten | Tim stands in front of a spotlight himself: his own shadow becomes the platform he needs to reach another switch (with a hat layer at risk). |
| Ketsu | A calm row of spotlights switching on in sequence, making a staircase. |

- **Evidence:** at the end of a shadow bridge (main path), inside a lamp housing, on a moth's favorite light.
- **Classified File:** solve the level turning on at most 5 spotlights.
- **Extras:** Crumbs in a patch of shadow, naturally.

### 14-3 The Spare Moon Depot (world role: Ten)

Mechanic: **moons as shadow casters** (callback to world 3).

| Segment | Content |
| --- | --- |
| Ki | The depot: spare moons on racks, each a different cheese, casting round shadows. |
| Shō | Moons moving on overhead rails, fuses, electricians. |
| Ten | Tim pushes a moon off its rail into the sun's path: an eclipse turns the whole area into one huge solid shadow for a few seconds. |
| Ketsu | A calm walk through the dim depot to the bulb room. |

- **Evidence:** inside a hollow moon (main path), on a rail, in the depot's catalog office.
- **Classified File:** use the eclipse to reach the depot's ceiling.
- **Extras:** Red-String Clue (a crate of "Sun bulbs – Hollow Earth spare"). Mom's Recipe Card in the depot's fridge, next to a moon of mozzarella.

### 14-4 The Bulb Room (world role: Ten)

Mechanic: **darkness**: the sun's bulb is blown and the level is dim.

| Segment | Content |
| --- | --- |
| Ki | A dim room: Tim's Lizard Lens shows outlines; small lamps cast short shadows. |
| Shō | Moths, live wires and fuses in near-darkness. |
| Ten | Tim carries the new bulb: wherever he goes, he's the light source, so the shadows move with him. |
| Ketsu | The bulb clicks into place; the sun turns back on. A calm walk to the fuse box. |

- **Evidence:** in a dark corner (main path, Lens), behind a live wire, in the bulb crate.
- **Classified File:** finish without using the Lizard Lens.

### 14-5 The Fuse Box (world role: Ketsu, boss)

- **Approach:** a short run along the track as the sun passes.
- **Boss:** Master Watt.
- **Classified File:** beat the boss without being hit.

## Boss: Master Watt

Arena: the rig's control platform, with cables across the floor, spotlights and a giant fuse box.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Electric surges along the arena's cables | Cables glow from one end | Jump the surges; hit him while he resets the switch |
| 2 | Blackout: the arena goes dark | Lights flicker twice | Use the Lizard Lens to see him; hit him before the Clarity runs out |
| 3 | Hides behind the fuse box, firing sparks | The box hums | Turn spotlights on to cast shadow platforms up to the box, then pull the main switch |

Health: 3 hits in phases 1–2; phase 3 ends when the switch is pulled.

## PC/console extension

- The full circular track as one continuous level (inside Shō of 14-1).

## Data skeleton

```yaml
world:
  id: w14
  name: "The Sun Is a Spotlight"
  act: 3
  mechanics_introduced: [solid_shadows, burning_light, moving_sun, switch_spotlights]
  tileset: sun_rig
  enemies: [society_electrician, giant_moth, jumping_fuse, live_wire, agent_black, propaganda_speaker]
  boss: master_watt
  levels:
    - { id: w14_l1, name: "The Sun Track",        world_role: ki,    type: standard, mechanic: moving_sun }
    - { id: w14_l2, name: "Solid Shadows",        world_role: sho,   type: standard, mechanic: switch_spotlights }
    - { id: w14_l3, name: "The Spare Moon Depot", world_role: ten,   type: standard, mechanic: moon_eclipse, red_string_clue: true }
    - { id: w14_l4, name: "The Bulb Room",        world_role: ten,   type: standard, mechanic: carried_light }
    - { id: w14_l5, name: "The Fuse Box",         world_role: ketsu, type: boss, boss: master_watt }
```

## Done when

- Solid shadows are clearly distinguishable from normal dark areas on a phone screen.
- Shadow geometry is computed from the light sources in real time and matches what the player sees.
- Burning light always gives the player time to react (first layer lost only after 1.5 s).
