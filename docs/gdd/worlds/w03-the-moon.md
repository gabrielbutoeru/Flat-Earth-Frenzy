# World 3 – The Moon (Made of Cheese)

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w03` |
| Act | I – The Awakening (world 3 of 5) |
| Previous / next | [World 2 – Secret Lab Z-7](w02-secret-lab-z7.md) / [World 4 – Area 51](w04-area-51.md) |
| Conspiracy | The Moon is made of cheese. Then: the Moon landing was faked. |
| Keeper (boss) | The Director |
| Mechanics introduced | Low gravity, cheese tunnels, soft cheese, crater trampolines, rising fondue, first Flat Reveal |
| Abilities available | Worlds 1–2 set |
| Tileset | `moon_cheese` (Swiss-cheese surface, caves, fondue sea) and `film_studio` (backstage, soundstage) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** the junk rocket lands on the Moon. Tim sees the flat Earth under a dome in the sky and celebrates: "I KNEW IT!"
- **During the world:** the Moon is made of cheese, which Tim takes as further proof. Something is off: some astronauts freeze when he gets close, as if waiting for a cue.
- **Reveal (level 4):** Tim jumps higher than ever and hits the sky: it's a painted backdrop. He tears it and steps into a film studio's backstage. First Flat Reveal.
- **Boss reveal (level 5):** The Director: "I shot every Moon landing in history. Yours too." The set's sign reads "Area 51 – Soundstage 3".
- **Tim's take (twist rule):** "They put the flat Earth in the fake backdrop too. Double bluff!"
- **Closing call:** Mom: "Timmy, are you on TV? Mrs. Pratt says she saw you on the Moon."

## Mechanics

### Low gravity

- Gravity at **40%** of normal; jumps last longer, horizontal air control stays at 100%.
- Glide doesn't exist yet (world 5); low gravity is this world's air time.
- Tunables: `moon_gravity_scale = 0.4`.

### Cheese tunnels

- Holes in the cheese are portals: entering one pops Tim out of its paired hole (pairs share a color rim).
- Some holes are one-way (rim with an arrow).

### Soft cheese

- Soft cheese (yellower, glossy) sinks under Tim: **1.5 s** to sink fully, then he falls through. Jumping off resets it after **2 s**.

### Crater trampolines

- Craters launch Tim to **3×** jump height when he lands in the center; Truth Slam into a crater launches **4×**.

### Rising fondue

- A melted-cheese surface that rises at a set speed; touching it is a death. Speeds per segment are in the level breakdown.
- Tunables: `fondue_speed_slow = 0.6 m/s`, `fondue_speed_fast = 1.1 m/s`.

### Flat Reveal

- A scripted transition: the camera swings 90° around the scene, showing that the 3D world is flat cardboard on wooden stands, then settles into strict 2D. Gameplay is paused during the swing (about 3 s).

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Moon Mouse (space suit) | Runs to the nearest cheese platform and nibbles it; the platform shrinks over 3 s | Sniffs the air for 0.5 s | Stomp before the platform is gone | 1 |
| Parmesan meteor | Falls from above at set points | Shadow on the ground for 1 s | Avoid; it leaves a small platform for 4 s | — |
| Extra-astronaut | Follows a scripted path; freezes in a pose when Tim is within 2 m | Looks at a script page | Stand on it while it's frozen; it can't hurt Tim | Can't be woken (an actor) |
| Boom mic | Swings on a pole in backstage areas | Pole creaks before each swing | Time the jump, or ride it | — |
| Stage spotlight | Sweeps a light cone that burns (1 hit) | Cone brightens for 0.5 s before moving | Stay in the dark | — |

### Recurring enemies used

- **Propaganda Speaker:** first appearance, as studio PA horns ("Round is reassuring. Quiet on set.").
- **Agent in Black:** as film crew in black T-shirts, backstage.

## Levels

### 3-1 Moon Landing (world role: Ki)

Mechanic: **low gravity**.

| Segment | Content |
| --- | --- |
| Ki | The landing site: wide floating jumps, the flat Earth and the dome in the sky. No enemies. |
| Shō | Gaps that need full air time, parmesan meteors, the first Moon Mice. |
| Ten | Crater trampolines: a chain of craters takes Tim to a ridge high above the surface. |
| Ketsu | A calm floating descent to the cave entrance, with a view of the dome. |

- **Evidence:** at the landing flag (main path), on a meteor platform, at the top of the highest crater chain.
- **Classified File:** cross the gap field without touching the ground.

### 3-2 Swiss Cheese Caves (world role: Shō)

Mechanic: **cheese tunnels** (paired holes).

| Segment | Content |
| --- | --- |
| Ki | A cave wall with three pairs of holes: Tim learns how pairs work. |
| Shō | Holes guarded by Moon Mice, soft cheese floors, one-way holes. |
| Ten | A maze where Tim must drop a Moon Mouse into a hole so it nibbles open a wall on the other side. |
| Ketsu | A long tunnel ride through linked holes, ending at the edge of the fondue sea. |

- **Evidence:** behind the first pair (main path), in a one-way loop, inside a soft-cheese pit.
- **Classified File:** reach the end using no more than 6 holes.
- **Extras:** Crumbs inside a cheese hole, wearing a tiny space helmet.

### 3-3 Fondue Sea (world role: Ten)

Mechanic: **rising fondue**. This is the worked example in 00-general.md.

| Segment | Content |
| --- | --- |
| Ki | The cheese rises slowly past wide ledges. |
| Shō | Moon Mice nibble the ledges while the cheese rises faster. |
| Ten | The fondue cools and hardens: the sea Tim was fleeing becomes the floor, and he runs across it toward the camera while it cracks. |
| Ketsu | A last climb with rising cheese and mice together, at a calmer pace, ending at the exit. |

- **Evidence:** on a ledge reached by a crater jump (main path), two on side ledges in Shō.
- **Classified File:** finish the Ten run without stepping on a cracked tile.
- **Extras:** Red-String Clue (a lizard-scale footprint in the hardened cheese) in Ten.

### 3-4 The Edge of the Sky (world role: Ten)

Mechanic: **Flat Reveal**.

| Segment | Content |
| --- | --- |
| Ki | A climb toward the sky on floating rocks; the stars look slightly painted. |
| Shō | Higher jumps, meteors, astronauts freezing in poses. Tim uses them as steps. |
| Ten | Tim hits the sky: it's a backdrop. He tears it and the Flat Reveal turns the world into 2D cardboard on stands. |
| Ketsu | The backstage in strict 2D: crew in black, cables, spotlights. A calm walk to the soundstage doors. |

- **Evidence:** on a frozen astronaut's helmet (main path), behind a painted rock (Measure), on a lighting rig.
- **Classified File:** reach the sky without touching any astronaut.
- **Extras:** Mom's Recipe Card in the crew's catering fridge.

### 3-5 Soundstage 3 (world role: Ketsu, boss)

- **Approach:** a short backstage run past spotlights and boom mics.
- **Boss:** The Director.
- **Classified File:** beat the boss without being hit.

## Boss: The Director

Arena: the full Moon set, with sliding scenery, a camera crane and the Director in a folding chair on it.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 "Action!" | Orders extras to charge; slides scenery flats across the floor | Shouts into the megaphone for 0.8 s | Ride the scenery flats up to the crane's base and hit the control box |
| 2 "Special effects!" | Smoke machine hides the floor; hanging wires swing | Smoke hisses for 1 s | Swing on the wires to reach the crane arm, stomp the arm |
| 3 "Final take!" | The crane chases Tim across the set, sweeping low | The crane's red tally light turns on | Lead the crane under a spotlight rig; Level Swing the rig's rope to drop it |

Health: 3 hits per phase.

## PC/console extension

- An explorable lunar base before the reveal (inside Shō of 3-4).
- A longer chase across the studio lot (inside Shō of 3-5's approach).

## Data skeleton

```yaml
world:
  id: w03
  name: "The Moon (Made of Cheese)"
  act: 1
  mechanics_introduced: [low_gravity, cheese_tunnels, soft_cheese, crater_trampoline, rising_fondue, flat_reveal]
  tileset: [moon_cheese, film_studio]
  enemies: [moon_mouse, parmesan_meteor, extra_astronaut, boom_mic, stage_spotlight, propaganda_speaker, agent_black]
  boss: the_director
  levels:
    - { id: w03_l1, name: "Moon Landing",        world_role: ki,    type: standard, mechanic: low_gravity }
    - { id: w03_l2, name: "Swiss Cheese Caves",  world_role: sho,   type: standard, mechanic: cheese_tunnels }
    - { id: w03_l3, name: "Fondue Sea",          world_role: ten,   type: standard, mechanic: rising_fondue, red_string_clue: true }
    - { id: w03_l4, name: "The Edge of the Sky", world_role: ten,   type: standard, mechanic: flat_reveal }
    - { id: w03_l5, name: "Soundstage 3",        world_role: ketsu, type: boss, boss: the_director }
```

## Done when

- The Flat Reveal reads clearly on a phone screen and pauses gameplay while it plays.
- Level 3-3 matches the worked example in 00-general.md.
- After 3-4 the world stays in strict 2D until the end of world 3.
