# World 7 – Atlantis

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w07` |
| Act | II – Beneath the Surface (world 2 of 5) |
| Previous / next | [World 6 – The Bermuda Triangle](w06-bermuda-triangle.md) / [World 8 – Hollow Earth](w08-hollow-earth.md) |
| Conspiracy | A super-advanced civilization lives under the sea. |
| Keeper (boss) | King Atlas XXIII, riding a mechanical seahorse |
| Mechanics introduced | Swimming, Air Bubble (oxygen), carrying currents, bubble elevators, rising and falling water |
| Abilities available | Worlds 1–6 set + swimming, Air Bubble |
| Tileset | `atlantis` (retro-futuristic city, dry domes, crystal plant, flooded library) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** the elevator from the whirlpool opens onto a gleaming underwater city. A welcome banner: "Atlantis – Relax, you're under."
- **During the world:** Atlanteans sell "alien technology" in a market. Everything looks ancient and advanced, but the price tags are in Society foil.
- **Reveal (level 5):** "Atlantis? It's a Society resort. All inclusive." The second piece of the Edge Map (found in 7-4) shows a hollow world under the disc.
- **Tim's take:** "It's flat AND hollow. Like a pita pocket!"
- **Closing call:** Mom: "Timmy, are you near water? Don't swim right after eating."

## Mechanics

### Swimming

- In water Tim moves freely in 2D. Jump = swim stroke upward; holding a direction swims that way. Speed **3 m/s**, stroke burst **5 m/s**.
- Stomp and Level Swing work underwater at reduced speed; Truth Slam becomes a fast dive.

### Air Bubble (spirit level)

- Underwater, the level's bubble becomes the Oxygen meter: **20 s** of air.
- Refills fully at geysers (columns of bubbles) and inside dry domes. Running out of oxygen is a death.
- Tunables: `oxygen_s = 20`.

### Carrying currents

- Visible streams that carry Tim along at **4 m/s**. Swimming against a current is possible but slow.

### Bubble elevators

- Large bubbles rise from vents; Tim can ride inside one (it carries oxygen too). A hit pops it.

### Rising and falling water

- In the Flooded Library the water level moves on a set cycle (**8 s** up, **8 s** down). Some routes only exist when it's high (swim) or low (run).

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Atlantean guard | Swims patrols; fires a laser trident in a straight line | Trident tip glows for 0.6 s | Reflector sends the laser back; hit from behind | 2 |
| Light-bulb jellyfish | Drifts slowly; discharges electricity every 3 s | Bulb flickers for 0.5 s | Pass between discharges; can't be woken | — |
| Puffer-sub | Inflates to block a passage when Tim is near | Shakes for 0.5 s | Wait for it to deflate (3 s), or stomp it to deflate early | 1 |
| Security eel | Lunges out of wall holes as Tim passes | Eyes glow in the hole | Pass right after a lunge (2 s cooldown) | — |
| Electric sea urchin | Fixed hazard on floors and walls | Constant glow | Avoid | — |

### Recurring enemies used

- **Agent in Black:** in diving suits, as resort staff.
- **Know-It-All:** as an Atlantean tour guide; the floating pages work underwater too.

## Levels

### 7-1 The Gates of Atlantis (world role: Ki)

Mechanic: **swimming** and **Air Bubble**.

| Segment | Content |
| --- | --- |
| Ki | A calm entrance pool with geysers everywhere: Tim learns to swim and watch the oxygen bubble. |
| Shō | Longer swims between geysers, jellyfish, the first eels in the gate walls. |
| Ten | The great gate is closed: Tim swims into a geyser that launches him out of the water to a dry ledge above it. |
| Ketsu | A gentle swim through the open gate into the city. |

- **Evidence:** in a geyser's base (main path), behind a statue, on the gate's top ledge.
- **Classified File:** reach the gate using at most 2 geysers.

### 7-2 The Sunken Market (world role: Shō)

Mechanic: **dry domes and swimming** combined, in a crowded city.

| Segment | Content |
| --- | --- |
| Ki | Market stalls inside a dry dome: platforming with Atlantean shoppers. A themed shop sells foil items. |
| Shō | Swims between domes with guards, puffer-subs blocking alleys. |
| Ten | A dome springs a leak and floods: the platforming level turns into a swimming level as the water rises. |
| Ketsu | A calm swim along the market's canal to the crystal plant. |

- **Evidence:** on a stall's roof (main path), inside a flooded dome, behind a puffer-sub.
- **Classified File:** finish the flooding dome without touching the water.
- **Extras:** Crumbs in a fishbowl on a stall (she's fine).

### 7-3 The Crystal Plant (world role: Ten)

Mechanic: **carrying currents**.

| Segment | Content |
| --- | --- |
| Ki | A single current carries Tim past a crystal; he learns to ride and leave it. |
| Shō | Currents with jellyfish and eels along their path; guards in the plant. |
| Ten | Valves redirect the currents: Tim opens and closes them to route the flow onto unpowered crystals, lighting the plant. |
| Ketsu | The powered plant opens a calm current ride to the library. |

- **Evidence:** at a valve wheel (main path), in a current's dead end, on top of a crystal.
- **Classified File:** power all crystals in one try (no valve undone).
- **Extras:** Red-String Clue (a barrel of colored chemtrail dye leaking into the water).

### 7-4 The Flooded Library (world role: Ten)

Mechanic: **rising and falling water**.

| Segment | Content |
| --- | --- |
| Ki | A reading room where the water rises and falls slowly: Tim learns the cycle. |
| Shō | Shelves that are swim routes when high and climbing routes when low, with eels in the shelves. |
| Ten | Tim rides a bubble elevator during the low cycle, keeping air while he runs along the dry floor. |
| Ketsu | The map room: a calm swim to the second piece of the Edge Map. |

- **Evidence:** on top of the tallest shelf (main path), in a dry reading nook, inside a flooded globe (ironic).
- **Classified File:** finish without refilling oxygen at any geyser.
- **Extras:** Mom's Recipe Card in a resort mini-fridge.

### 7-5 The Royal Palace (world role: Ketsu, boss)

- **Approach:** a short swim through the palace gardens with currents and geysers.
- **Boss:** King Atlas XXIII.
- **Classified File:** beat the boss without being hit.

## Boss: King Atlas XXIII

Arena: the flooded throne room, with geysers in the corners.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Straight-line charges on the seahorse | Seahorse lowers its head for 0.8 s | Dodge; after each charge it hits the wall and is stunned for 2 s: hit the King |
| 2 | Spins up whirlpools that drain oxygen 2× faster | Water swirls around him | Stay near geysers; hit him when the whirlpools fade |
| 3 | The seahorse jams; the King fires his trident | Gears grind | Swim on top of the seahorse and Level Swing the King |

Health: 3 hits per phase.

## PC/console extension

- An explorable city district with side challenges for the Woke Ones (inside Shō of 7-2).

## Data skeleton

```yaml
world:
  id: w07
  name: "Atlantis"
  act: 2
  mechanics_introduced: [swimming, air_bubble, currents, bubble_elevator, water_cycle]
  tileset: atlantis
  enemies: [atlantean_guard, bulb_jellyfish, puffer_sub, security_eel, sea_urchin, agent_black_diver, know_it_all]
  boss: king_atlas
  levels:
    - { id: w07_l1, name: "The Gates of Atlantis", world_role: ki,    type: standard, mechanic: swimming }
    - { id: w07_l2, name: "The Sunken Market",     world_role: sho,   type: standard, mechanic: dry_domes }
    - { id: w07_l3, name: "The Crystal Plant",     world_role: ten,   type: standard, mechanic: currents, red_string_clue: true }
    - { id: w07_l4, name: "The Flooded Library",   world_role: ten,   type: standard, mechanic: water_cycle }
    - { id: w07_l5, name: "The Royal Palace",      world_role: ketsu, type: boss, boss: king_atlas }
```

## Done when

- The oxygen meter is always visible underwater and refill points are easy to spot.
- Swimming controls work with the same touch buttons as on land.
- The second Edge Map piece is collected in 7-4 and shown in the hub.
