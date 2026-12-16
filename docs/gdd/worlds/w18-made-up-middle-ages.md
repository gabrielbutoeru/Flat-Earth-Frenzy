# World 18 – The Made-Up Middle Ages

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w18` |
| Act | IV – The Truth (world 3 of 5) |
| Previous / next | [World 17 – The Archive](w17-the-archive.md) / [World 19 – The Ice Wall](w19-ice-wall.md) |
| Conspiracy | About 300 years of medieval history were invented on paper. |
| Keeper (boss) | The Chancellor of Calendars |
| Mechanics introduced | The Calendar: switching between the Real Year and the Made-Up Year |
| Abilities available | All abilities from worlds 1–17 |
| Tileset | `made_up_middle_ages` in two versions: `real_year` (building site, scaffolding, plasterboard) and `made_up_year` (finished castle, banners, guards) |
| Death target per level | 5–10 (Act IV) |

## Story

- **Opening:** following Bowles's hint, Tim finds a castle that exists only in some years. Insider404: "Check the date."
- **During the world:** costumed extras play villagers; scribes write history as it happens and erase what doesn't fit.
- **Reveal (level 5):** the gate to Antarctica is in the year that never happened.
- **Tim's take:** "Three hundred years, made up. I KNEW history homework was a scam."
- **Closing call:** Mom: "Timmy, what year is it where you are? Never mind. Wear a scarf."
- **Tone note:** this is about a fringe theory of invented history, played for absurdity. No real historical figures, peoples or religions appear.

## Mechanics

### The Calendar

- An item Tim picks up in 18-1. A context action flips the whole level between two versions:
  - **Real Year:** a building site. Scaffolding, plasterboard walls with gaps, workers on break, fewer enemies.
  - **Made-Up Year:** the finished castle. Solid walls, banners, guards, traps.
- Each version has different platforms and hazards; positions in the world stay the same.
- Switching has a **1 s** cooldown and a short page-flip effect. If Tim would end up inside a solid object, the switch is refused with a buzz.
- Tunables: `calendar_cooldown_s = 1`.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Papier-mâché knight | Charges with a lance; exists only in the Made-Up Year | Lowers the lance for 0.7 s | Switch to the Real Year (he disappears) or hit him 3 times | 3 |
| Archer | Shoots arrows in an arc from battlements | Draws the bow for 0.8 s | Reflector bounces arrows; hit from behind | 1 |
| Minstrel | Plays a lute; sound waves push Tim | Strums before each wave | Hit between songs | 1 |
| Animatronic dragon | Breathes a fire cone; in the Real Year it's just scaffolding | Jaw opens, gears whir | Switch years to turn it into a platform | Can't be woken |
| Scribe | Writes platforms into existence and erases existing ones | Quill glows | Hit him to stop his writing; his last platform stays | 1 |

### Recurring enemies used

- **Agent in Black:** as "knights" in armor over the suit.
- **Sheeple:** as villager extras.

## Levels

### 18-1 The Village of Extras (world role: Ki)

Mechanic: **the Calendar**.

| Segment | Content |
| --- | --- |
| Ki | A village square: Tim picks up the Calendar and flips between a market (Made-Up) and a building site (Real). |
| Shō | Houses that exist in one year only, extras walking in both, minstrels. |
| Ten | A well is a pit in the Real Year and a ladder-filled tower in the Made-Up Year: Tim flips while falling to land inside the tower. |
| Ketsu | A calm walk up the road to the castle. |

- **Evidence:** in a house that exists only in the Made-Up Year (main path), on scaffolding (Real), in the tavern.
- **Classified File:** cross the village flipping the Calendar at most 6 times.

### 18-2 The Castle Site (world role: Shō)

Mechanic: **the Calendar**, combined with climbing and wall jumps.

| Segment | Content |
| --- | --- |
| Ki | Scaffolding in the Real Year, walls in the Made-Up Year: one climb that needs both. |
| Shō | Archers on finished battlements, workers' cranes in the building site, knights in the courtyard. |
| Ten | A crane's load in the Real Year becomes a drawbridge in the Made-Up Year: Tim rides the load and flips when it's level with the gate. |
| Ketsu | A calm climb to the scribes' tower. |

- **Evidence:** on a crane hook (main path), in the armory, on a battlement.
- **Classified File:** climb the castle without being hit by an arrow.
- **Extras:** Crumbs sleeping in a knight's empty helmet.

### 18-3 The Scribes' Tower (world role: Ten)

Mechanic: **scribes writing platforms**.

| Segment | Content |
| --- | --- |
| Ki | One scribe writes a staircase; Tim climbs it before he erases it. |
| Shō | Several scribes writing and erasing at once, in both years. |
| Ten | Tim hits a scribe at the right moment so that his last written platform stays, building a route the scribes didn't plan. |
| Ketsu | A calm library at the top, full of history books with blank pages. |

- **Evidence:** on a written platform (main path), in a blank book, at the tower's top.
- **Classified File:** reach the top without standing on any written platform.
- **Extras:** Red-String Clue (a pigeon drone with a falconer's hood). Mom's Recipe Card in the scribes' pantry.

### 18-4 The Tournament (world role: Ten)

Mechanic: **jousting runner** on horseback.

| Segment | Content |
| --- | --- |
| Ki | A practice lane: Tim rides toward the camera, lance down, hitting targets. |
| Shō | The tournament lists: knights charging, archers in the stands. |
| Ten | Mid-joust Tim flips to the Real Year: the opponent's horse is a wooden prop on wheels, and Tim jumps over it. |
| Ketsu | A victory lap at a calm pace, ending at the chancellery. |

- **Evidence:** on a target (main path), in the stands, at the end of the lists.
- **Classified File:** win the joust without being knocked off.

### 18-5 The Chancellery (world role: Ketsu, boss)

- **Approach:** a short corridor that alternates years.
- **Boss:** The Chancellor of Calendars.
- **Classified File:** beat the boss without being hit.

## Boss: The Chancellor of Calendars

Arena: the chancellery hall, with a giant calendar on the wall.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Switches the year every time he's hit; the arena changes with him | The wall calendar's pages flutter | Adapt to each year; hit him again before he flips back |
| 2 | Summons an animatronic dragon in the Made-Up Year | Dragon gears whir | Flip to the Real Year: the dragon becomes scaffolding to climb to the Chancellor |
| 3 | Locks the Calendar; Tim can't flip | His seal glows | Hit the seal 3 times to unlock it, then flip at the right moment to bring the dragon down on him |

Health: 3 hits per phase.

## PC/console extension

- The whole castle as one two-era level with optional rooms (inside Shō of 18-2).

## Data skeleton

```yaml
world:
  id: w18
  name: "The Made-Up Middle Ages"
  act: 4
  mechanics_introduced: [calendar_switch]
  tileset: [real_year, made_up_year]
  enemies: [papier_mache_knight, archer, minstrel, animatronic_dragon, scribe, agent_black_knight, sheeple_villager]
  boss: chancellor_of_calendars
  levels:
    - { id: w18_l1, name: "The Village of Extras", world_role: ki,    type: standard, mechanic: calendar_switch }
    - { id: w18_l2, name: "The Castle Site",       world_role: sho,   type: standard, mechanic: calendar_climb }
    - { id: w18_l3, name: "The Scribes' Tower",    world_role: ten,   type: standard, mechanic: scribes, red_string_clue: true }
    - { id: w18_l4, name: "The Tournament",        world_role: ten,   type: standard, mechanic: joust_runner }
    - { id: w18_l5, name: "The Chancellery",       world_role: ketsu, type: boss, boss: chancellor_of_calendars }
```

## Done when

- Both versions of each level are built on the same grid and switching never puts Tim inside a solid object.
- The two years are instantly distinguishable on a phone (palette, lighting, sound).
- No real historical figures, peoples or religious elements appear.
