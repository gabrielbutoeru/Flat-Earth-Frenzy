# World 16 – The Lodge

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w16` |
| Act | IV – The Truth (world 1 of 5) |
| Previous / next | [World 15 – Nibiru](w15-nibiru.md) / [World 17 – The Archive](w17-the-archive.md) |
| Conspiracy | A secret society decides everything in candle-lit halls. |
| Keeper (boss) | The Grand Master, an accountant under the robe |
| Mechanics introduced | The Eye (moving surveillance cone), disguise robe, secret handshakes (swipe sequences) |
| Abilities available | All abilities from worlds 1–15 |
| Tileset | `the_lodge` (ceremonial palace, portrait gallery, ritual halls, council chamber) |
| Death target per level | 5–10 (Act IV) |

## Story

- **Opening:** with the activation code, Tim needs to know who the Grand Geodesist is. Insider404: "The Lodge keeps the members list."
- **During the world:** a silly club with robes, candles and ridiculous passwords. Nothing resembles real-world societies or symbols (see 00-general.md, Tone).
- **Reveal (level 5):** the Grand Master is only the treasurer. "The Grand Geodesist never comes to meetings. Just sends lasagna."
- **Tim's take:** "Lasagna. A coded message. I'll crack it."
- **Closing call:** Mom: "Timmy, I made too much lasagna again. I sent it to my club."
- **Mom clue planted:** the lasagna line, and a tray of lasagna on the council table.
- **Act IV rule:** every world combines all earlier mechanics with one new one.

## Mechanics

### The Eye

- A huge mechanical eye on the ceiling sweeps a surveillance cone along a set path. Being in the cone for **0.5 s** triggers an alarm: acolytes and guards converge on Tim.
- The Lizard Lens shows the Eye's next sweep path for 2 s.

### Disguise robe

- Robes hang on hooks in the level. Wearing one, acolytes ignore Tim while he **walks**; running, jumping or attacking reveals him (the robe falls off).
- The Eye sees through the robe.

### Secret handshakes

- Doors with a handshake panel show a short sequence of swipes (3–6). Entering it correctly opens the door; a mistake rings a bell that alerts nearby guards.
- Gamepad: stick directions; PC: arrow keys.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Ceremonial guard | Patrols with a staff; sweeping attack | Raises the staff for 0.6 s | Jump the sweep, hit from behind | 2 |
| Watching portrait | Its eyes follow Tim; staring for 2 s rings the alarm | Eyes glow brighter | Break line of sight (pillars, curtains); Measure straightens it and it looks away | — |
| Animated candelabra | Hops and throws candle flames in an arc | Flames flare | Dodge; Level Swing knocks it over | 1 |

### Recurring enemies used

- **Hooded Acolyte:** full version, the world's main enemy.
- **Surveillance Camera:** disguised as gargoyles.
- **Know-It-All:** as the Lodge's librarian.

## Levels

### 16-1 The Secret Entrance (world role: Ki)

Mechanic: **disguise robe**.

| Segment | Content |
| --- | --- |
| Ki | The lobby: Tim puts on a robe and walks past acolytes who nod at him. |
| Shō | Corridors with acolytes and guards; passwords (like "round1234") written on notes hidden around the level. |
| Ten | The robe is too long: Tim must walk across a moving floor (a conveyor) without running, timing his steps to stay in disguise. |
| Ketsu | A calm walk to the portrait gallery's doors. |

- **Evidence:** in a coat-check pocket (main path), behind a password note, in the acolytes' locker room.
- **Classified File:** finish the level without losing the robe.

### 16-2 The Portrait Gallery (world role: Shō)

Mechanic: **watching portraits**, combined with the disguise.

| Segment | Content |
| --- | --- |
| Ki | A short hall with one portrait: Tim learns to break line of sight. |
| Shō | Long galleries with portraits on both sides, guards, candelabras. |
| Ten | Measure straightens a crooked portrait and it looks away, so Tim makes his own blind spots, one portrait at a time. |
| Ketsu | A calm walk through a gallery of portraits that are all asleep. |

- **Evidence:** behind a portrait (main path), on a chandelier, in a curator's office.
- **Classified File:** cross the gallery without any portrait reaching half alarm.
- **Extras:** Crumbs on a velvet cushion in a display case.

### 16-3 The Initiation (world role: Ten)

Mechanic: **the Eye**.

| Segment | Content |
| --- | --- |
| Ki | Trial of Balance: a hall under the Eye's slow sweep, with Level It keeping a tilted beam steady. |
| Shō | Trial of Memory: the Eye sweeps faster while Tim memorizes symbols on the walls. |
| Ten | Trial of the Leap: Tim jumps into darkness and the Eye's own cone lights the platforms below as it searches for him. |
| Ketsu | A calm ceremony: acolytes applaud Tim, believing he passed. |

- **Evidence:** at the end of the balance beam (main path), behind a memory symbol, on a platform lit only by the Eye.
- **Classified File:** complete all three trials without being seen by the Eye.
- **Extras:** Red-String Clue (a dance-floor schedule: "Lodge Ball – Nibiru, monthly").

### 16-4 The Handshake Archive (world role: Ten)

Mechanic: **secret handshakes**.

| Segment | Content |
| --- | --- |
| Ki | One door, a 3-swipe handshake shown clearly. |
| Shō | Longer handshakes, doors guarded by acolytes who get suspicious if Tim hesitates. |
| Ten | The handshake is only shown in a mirror (reversed): Tim must enter it mirrored. |
| Ketsu | A calm hall of open doors leading to the council chamber. |

- **Evidence:** behind a 6-swipe door (main path), in a mirror room, in the archive's reading room.
- **Classified File:** enter every handshake without a mistake.
- **Extras:** Mom's Recipe Card in the Lodge's kitchen, next to the lasagna.

### 16-5 The Council Chamber (world role: Ketsu, boss)

- **Approach:** a short walk in robes past the council's guards.
- **Boss:** The Grand Master.
- **Classified File:** beat the boss without being hit.

## Boss: The Grand Master

Arena: the council chamber, with a long table, a ceiling Eye and the Grand Master's raised seat.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Throws ledgers and receipts that stick to Tim and slow him | Licks his finger, flips a page | Dodge; when he stops to count, hit him |
| 2 | Uses a giant calculator: typed numbers fall as platforms or projectiles | The display shows the number for 1 s | Even numbers become platforms, odd ones projectiles: climb the even ones to reach him |
| 3 | The ceiling Eye protects him: anyone in its cone takes damage | The Eye opens wide | Blind the Eye with the Laser Level, then hit the Grand Master |

Health: 3 hits per phase.

## PC/console extension

- An explorable palace wing with optional rituals and secret rooms (inside Shō of 16-2).

## Data skeleton

```yaml
world:
  id: w16
  name: "The Lodge"
  act: 4
  mechanics_introduced: [the_eye, disguise_robe, secret_handshake]
  tileset: the_lodge
  enemies: [ceremonial_guard, watching_portrait, animated_candelabra, hooded_acolyte, surveillance_camera_gargoyle, know_it_all]
  boss: grand_master
  levels:
    - { id: w16_l1, name: "The Secret Entrance",   world_role: ki,    type: standard, mechanic: disguise_robe }
    - { id: w16_l2, name: "The Portrait Gallery",  world_role: sho,   type: standard, mechanic: watching_portraits }
    - { id: w16_l3, name: "The Initiation",        world_role: ten,   type: standard, mechanic: the_eye, red_string_clue: true }
    - { id: w16_l4, name: "The Handshake Archive", world_role: ten,   type: standard, mechanic: secret_handshake }
    - { id: w16_l5, name: "The Council Chamber",   world_role: ketsu, type: boss, boss: grand_master }
```

## Done when

- No symbol, ritual or name in the world refers to a real society or religion.
- Handshake input works with swipes on touch, the stick on gamepad and arrows on PC.
- Being spotted triggers a clear, fair response (alarm, guards converge) rather than an instant death.
