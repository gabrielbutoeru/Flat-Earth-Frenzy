# World 19 – The Ice Wall

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w19` |
| Act | IV – The Truth (world 4 of 5) |
| Previous / next | [World 18 – The Made-Up Middle Ages](w18-made-up-middle-ages.md) / [World 20 – The Dome](w20-the-dome.md) |
| Conspiracy | Flat-earth belief: the disc is ringed by a guarded wall of ice. |
| Keeper (boss) | General Waddle, in a walking mech |
| Mechanics introduced | Warmth meter (with Mom's thermos), slippery ice, blizzards, Ice Pick, sled runner |
| Abilities available | All abilities from worlds 1–18 + Ice Pick |
| Tileset | `ice_wall` (pack ice, penguin base, sled slopes, the Wall's face, the summit) |
| Death target per level | 5–10 (Act IV) |

## Story

- **Opening:** through the gate in the year that never happened, Tim steps onto pack ice. Bowles's pass gets him past the first checkpoint.
- **During the world:** penguins in sunglasses run a military base. The cold drains Tim's warmth; only the thermos of tea Mom packed keeps him going.
- **Reveal (level 5):** from the top of the Wall, Tim sees the Edge. Beyond it, the sea pours into the void in endless waterfalls, and the Dome rises into the sky.
- **Tim's take:** "It's... exactly what I said. Why do I feel weird about being right?"
- **Closing call:** Mom: "Timmy, did you drink the tea? Good. Mommy's always looking out for you." (She has never been this specific.)
- **Mom clue planted:** the thermos (see 00-general.md, Endings).

## Mechanics

### Warmth meter

- Visible only in this world. Drains over **45 s** in the open; refills near heat sources (campfires, base heaters) and fully with the thermos.
- The thermos has **3 uses** per level (refilled at each checkpoint). Using it is a context action with a 1 s animation.
- Warmth at zero: Tim freezes (death).
- Tunables: `warmth_drain_s = 45`, `thermos_uses = 3`.

### Slippery ice

- On ice Tim's braking is at **30%** and turning takes longer. Truth Slam cracks thin ice (marked with lines).

### Blizzards

- Blizzards blow in from one side for **6 s**: they push Tim, cut visibility to about **5 m** and double the warmth drain.
- A wind sound and snow streaks warn **1.5 s** before each blizzard.

### Ice Pick (spirit level)

- On ice walls, the level sticks in as an ice pick: Tim can climb up and sideways at **1.5 m/s** and jump off. Each pick hold lasts until Tim moves away.

### Sled runner

- A sled ride toward the camera down a slope: lane changes by swipe, jumps over crevasses.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Penguin agent | Belly-slides at Tim, then stands up | Dives forward with a squawk | Jump the slide, stomp it standing | 1 |
| Sentry seal | Lies on ice floes; spotting Tim, it claps to sound an alarm | Raises its head | Sneak behind it; can't be woken (it's a seal) | — |
| Polar bear mercenary | A big bear "in the wrong hemisphere", hired by the Society; charges | Rears up for 0.8 s | Dodge the charge; it slides on the ice and crashes: hit it | 3 |
| Society snowplow | Pushes snow walls along tracks | Blade lowers | Jump over, or let it push you over a gap onto a ledge | 2 |
| Falling icicle | Drops from overhangs | Shakes for 0.6 s | Move away; it leaves a small platform | — |

### Recurring enemies used

- **Agent in Black:** in white parkas, at the checkpoints.
- **Globe Ball:** as giant snowballs.

## Levels

### 19-1 Pack Ice (world role: Ki)

Mechanic: **Warmth meter** and thermos.

| Segment | Content |
| --- | --- |
| Ki | Flat pack ice with a campfire: Tim learns the warmth meter and the thermos. |
| Shō | Floating ice sheets, slippery surfaces, sentry seals, blizzards. |
| Ten | Tim uses a campfire's heat to melt a path through an ice ridge, trading warmth for a shortcut. |
| Ketsu | A calm walk to the base's perimeter fence. |

- **Evidence:** by the campfire (main path), on an ice floe, inside a snow drift.
- **Classified File:** finish without using the thermos.

### 19-2 Penguin Base (world role: Shō)

Mechanic: **stealth on ice**.

| Segment | Content |
| --- | --- |
| Ki | The base's yard: penguin agents on patrol, slippery paths. |
| Shō | Barracks with heaters (warmth stations), seals at the windows, the polar bear in a pen. |
| Ten | Tim opens the bear's pen: it charges after Tim and smashes through a locked gate. |
| Ketsu | A calm walk past snoring penguins to the sled slope. |

- **Evidence:** in the barracks (main path), in the bear's pen, on a radar dish.
- **Classified File:** cross the base without any alarm.
- **Extras:** Crumbs curled up by a heater. Mom's Recipe Card in the mess fridge.

### 19-3 Sled Run (world role: Ten)

Mechanic: **sled runner**.

| Segment | Content |
| --- | --- |
| Ki | A gentle slope toward the camera, wide lanes. |
| Shō | Crevasses, snowplows on side tracks, falling icicles. |
| Ten | The slope ends at a cliff: Tim glides off the sled over a crevasse field and lands back on it below. |
| Ketsu | A calm slide to the foot of the Wall. |

- **Evidence:** in a side lane (main path), over a crevasse, at the bottom of the cliff.
- **Classified File:** finish the run without hitting anything.
- **Extras:** Red-String Clue (a plywood penguin cut-out stamped "Made in Finland – the fake one").

### 19-4 Scaling the Wall (world role: Ten)

Mechanic: **Ice Pick**, in a blizzard.

| Segment | Content |
| --- | --- |
| Ki | The Wall's base: a short ice face with the Ice Pick, no wind. |
| Shō | Taller faces, falling icicles, ledges with heaters. |
| Ten | A blizzard hits: Tim must hold on with the pick during each gust and climb in the calm between them. |
| Ketsu | A calm final pitch to the summit as the blizzard clears. |

- **Evidence:** on a ledge (main path), in an ice cave, behind a frozen waterfall.
- **Classified File:** climb the Wall without stopping at any heater.

### 19-5 The Summit (world role: Ketsu, boss)

- **Approach:** a short walk along the top of the Wall, the Edge visible beyond.
- **Boss:** General Waddle.
- **Classified File:** beat the boss without being hit.

## Boss: General Waddle

Arena: a flat stretch on top of the Wall, with heaters at each end.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Fires giant snowballs that roll like Globe Balls | The mech's cannon rocks back | Level the ice to stop the snowballs; climb them to hit the cockpit |
| 2 | Calls in penguins sliding in formation | A whistle | Jump the formation; stomp the last penguin to make them pile up as steps |
| 3 | The mech freezes up | Ice crackles over its joints | Use the thermos on a joint to thaw it, then Level Swing the exposed joint (3 joints) |

Health: 3 hits per phase.

## PC/console extension

- One continuous climb from the base to the summit (inside Shō of 19-4).

## Data skeleton

```yaml
world:
  id: w19
  name: "The Ice Wall"
  act: 4
  mechanics_introduced: [warmth_meter, thermos, slippery_ice, blizzard, ice_pick, sled_runner]
  tileset: ice_wall
  enemies: [penguin_agent, sentry_seal, polar_bear_mercenary, society_snowplow, falling_icicle, agent_black_parka, globe_ball_snowball]
  boss: general_waddle
  levels:
    - { id: w19_l1, name: "Pack Ice",         world_role: ki,    type: standard, mechanic: warmth_meter }
    - { id: w19_l2, name: "Penguin Base",     world_role: sho,   type: standard, mechanic: ice_stealth }
    - { id: w19_l3, name: "Sled Run",         world_role: ten,   type: standard, mechanic: sled_runner, red_string_clue: true }
    - { id: w19_l4, name: "Scaling the Wall", world_role: ten,   type: standard, mechanic: ice_pick }
    - { id: w19_l5, name: "The Summit",       world_role: ketsu, type: boss, boss: general_waddle }
```

## Done when

- The warmth meter is always readable and its drain speeds up visibly in blizzards.
- The thermos is shown as Mom's (her handwriting on it) without any dialogue explaining why.
- Blizzards always give their warning before they push.
