# World 15 – Nibiru

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w15` |
| Act | III – Eyes in the Sky (world 5 of 5, end of act) |
| Previous / next | [World 14 – The Sun Is a Spotlight](w14-sun-is-a-spotlight.md) / [World 16 – The Lodge](w16-the-lodge.md) |
| Conspiracy | A hidden planet is about to collide with Earth. |
| Keeper (boss) | Madame Orbit, the Society's second in command, at a DJ console |
| Mechanics introduced | Spherical gravity on tiny planets, orbital jumps, gravity slingshots, beat-synced platforms, mirror beams |
| Abilities available | Worlds 1–14 set |
| Tileset | `nibiru` (asteroid field, tiny planets, mirrored surface, nightclub core) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** Tim slingshots from the sun's rig to Nibiru: a disco ball the size of a planet, the Society's orbital headquarters.
- **During the world:** Tim has to walk on spheres, which he hates ("It's all staged!"). Inside, the Society's staff party in a nightclub.
- **End-of-act reveal (level 5):** Tim gets the activation code. Madame Orbit, defeated: "The Grand Geodesist has known you all your life, Timmy." Tim freezes: only his mom calls him Timmy. Then he decides it's a coincidence: "Coincidence? I think n… OK, this one is."
- **Red herring:** players should suspect Madame Orbit is the Grand Geodesist until she says this line.
- **Closing call:** Mom: "Timmy, you sound like you're at a party. Are you making friends?"
- **Mom clue planted:** the "Timmy" line (see 00-general.md, Endings).

## Mechanics

### Spherical gravity

- On a tiny planet, gravity points to its center. Tim can walk all the way around; the camera keeps Tim's feet at the bottom of the screen, rotating at most **90°/s**.
- Jumping hard enough leaves a planet's gravity and enters the next one's when Tim is within its field (shown as a faint ring).

### Gravity slingshots

- Small black orbs: touching one swings Tim around it and launches him in the direction he was facing at release (tap jump to release).
- Tunables: `slingshot_speed = 12 m/s`.

### Beat-synced platforms

- In the nightclub core, platforms appear, move and vanish on the music's beat (**120 BPM** default). Visual pulse on every beat; a stronger pulse one beat before a change.
- Tunables: `core_bpm = 120`.

### Mirror beams

- On the mirrored surface, Laser Level beams bounce off the ball's facets at fixed angles to reach switches.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Spherist | Acolyte in a round suit; rolls around planets toward Tim | Tucks in before rolling | Jump over; Truth Slam unrolls it | 1 Truth Slam |
| Spy satellite | Orbits a planet with a scanning beam; spotting Tim calls Spherists | Beam turns from blue to red | Stay out of the beam; stomp it when it passes low | 1 |
| Stray asteroid | Drifts across gravity fields | Visible from far away, glowing trail | Avoid, or ride it as a moving platform | — |
| Society bouncer | Blocks club doors; pushes Tim back | Cracks knuckles | Hit from behind while he checks the list (every 4 s) | 2 |

### Recurring enemies used

- **Hooded Acolyte:** as club regulars who ignore Tim unless he runs (preview of world 16).
- **Propaganda Speaker:** club speakers that push Tim with bass waves.

## Levels

### 15-1 Asteroid Field (world role: Ki)

Mechanic: **floating in space between asteroids** (low gravity, no planets yet).

| Segment | Content |
| --- | --- |
| Ki | Slow asteroids close together: low-gravity jumps between them. |
| Shō | Faster asteroids, spy satellites, stray asteroids crossing. |
| Ten | A large asteroid has weak gravity of its own: Tim runs around it for the first time, a preview of the tiny planets. |
| Ketsu | A calm jump onto Nibiru's outer ring. |

- **Evidence:** on a slow asteroid (main path), behind the large asteroid, on a satellite.
- **Classified File:** cross the field touching at most 8 asteroids.

### 15-2 Tiny Planets (world role: Shō)

Mechanic: **spherical gravity** and **slingshots**.

| Segment | Content |
| --- | --- |
| Ki | Two tiny planets close together: walk around one, jump to the other. |
| Shō | Planets of different sizes, slingshots between them, Spherists rolling. |
| Ten | A chain of slingshots whose launch direction depends on which side of the planet Tim left from. |
| Ketsu | A calm hop across small planets to the mirrored surface. |

- **Evidence:** on the far side of a planet (main path), on a tiny moon, at the end of a slingshot chain.
- **Classified File:** cross the slingshot chain without touching a planet.

### 15-3 The Mirrored Surface (world role: Ten)

Mechanic: **mirror beams**.

| Segment | Content |
| --- | --- |
| Ki | A flat stretch of mirror facets: one beam, one switch. |
| Shō | Facets at angles, satellites scanning, bouncers at service doors. |
| Ten | The ball rotates: the facets change angle over time, so the beam's path changes while Tim holds it. |
| Ketsu | A calm walk down a service hatch into the core. |

- **Evidence:** at a beam's end (main path), on a rotating facet, in a service room.
- **Classified File:** hit all switches with a single continuous beam.
- **Extras:** Red-String Clue (a membership card: "The Lodge – Nibiru chapter, dress code: robes"). Crumbs reflected in a mirror facet (she's behind Tim).

### 15-4 The Core (world role: Ten)

Mechanic: **beat-synced platforms**.

| Segment | Content |
| --- | --- |
| Ki | A slow song: platforms appear on the beat over a short gap. |
| Shō | Faster tracks, bouncers, Spherists rolling on the dance floor. |
| Ten | The DJ drops the beat: the music cuts out for 4 bars, and Tim must keep the rhythm from memory. |
| Ketsu | A calm, slow song as Tim crosses the dance floor to the DJ booth stairs. |

- **Evidence:** on a beat platform (main path), behind the bar, in the VIP area.
- **Classified File:** cross the core with no missed beats.
- **Extras:** Mom's Recipe Card in the club's kitchen (next to a lasagna tray for "the boss").

### 15-5 The Console (world role: Ketsu, boss)

- **Approach:** a short climb up the speaker stacks.
- **Boss:** Madame Orbit.
- **Classified File:** beat the boss without being hit.

## Boss: Madame Orbit

Arena: the dance floor around the DJ console, inside the disco ball.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Laser beams in time with the music | The beam's path lights on the beat before | Move between beams; reflect one back at her console |
| 2 | Changes the dance floor's gravity with each track change | The track title appears on the screens | Adapt to each gravity; stomp her when she's on the same side |
| 3 | The ball opens in segments that rotate | Segments light up in order | Jump from segment to segment up to the console and Level Swing it |

Health: 3 hits per phase.

## PC/console extension

- An explorable nightclub with a rhythm challenge mode (inside Shō of 15-4).

## Data skeleton

```yaml
world:
  id: w15
  name: "Nibiru"
  act: 3
  mechanics_introduced: [spherical_gravity, slingshot, beat_platforms, mirror_beams]
  tileset: nibiru
  enemies: [spherist, spy_satellite, stray_asteroid, society_bouncer, hooded_acolyte, propaganda_speaker]
  boss: madame_orbit
  levels:
    - { id: w15_l1, name: "Asteroid Field",       world_role: ki,    type: standard, mechanic: asteroid_hopping }
    - { id: w15_l2, name: "Tiny Planets",         world_role: sho,   type: standard, mechanic: spherical_gravity }
    - { id: w15_l3, name: "The Mirrored Surface", world_role: ten,   type: standard, mechanic: mirror_beams, red_string_clue: true }
    - { id: w15_l4, name: "The Core",             world_role: ten,   type: standard, mechanic: beat_platforms }
    - { id: w15_l5, name: "The Console",          world_role: ketsu, type: boss, boss: madame_orbit }
```

## Done when

- The camera on tiny planets never rotates faster than the limit and keeps Tim upright on screen.
- Beat-synced platforms have a visual cue that works with the sound off.
- The act gate for Act IV (140 Evidence) is checked after 15-5.
