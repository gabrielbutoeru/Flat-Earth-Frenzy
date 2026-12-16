# World 12 – Weather Control

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w12` |
| Act | III – Eyes in the Sky (world 2 of 5) |
| Previous / next | [World 11 – Birds Are Drones](w11-birds-are-drones.md) / [World 13 – Crop Circles](w13-crop-circles.md) |
| Conspiracy | The weather is manipulated by a secret base full of antennas. |
| Keeper (boss) | The Weatherman, a TV host whose arena is his animated weather map |
| Mechanics introduced | The weather panel: rain, frost, wind, sun |
| Abilities available | Worlds 1–11 set |
| Tileset | `weather_base` (northern forest with giant antennas, lake, control room, TV studio) |
| Death target per level | 3–6 (Acts II–III) |

## Story

- **Opening:** a forest of giant antennas in the north. Insider404: "Second fragment: where they decide if you need an umbrella."
- **During the world:** weather stations let anyone change the weather, and the Society staff seem bored by the job.
- **Reveal (level 5):** the second Dome Remote fragment, inside the Weatherman's pointer.
- **Tim's take:** "So when it rained on my birthday... it was PERSONAL."
- **Closing call:** Mom: "Timmy, the forecast said sun and it's snowing. Did you do something?"

## Mechanics

### The weather panel

- Weather stations are panels placed in the level. Interacting with one opens a 4-button picker; the chosen weather applies to the station's zone (marked by a tinted sky) until another station changes it.
- Only one weather per zone at a time.

| Weather | Effect in the zone |
| --- | --- |
| Rain | Fills basins (water rises over 3 s); light objects float |
| Frost | Water surfaces turn into ice platforms; ice is slippery (Tim's braking reduced to 30%) |
| Wind | Constant push in one direction (shown by leaves); glides go 2× farther downwind |
| Sun | Dries mud (mud slows Tim to 50%); melts ice back into water |

- Tunables: `rain_fill_s = 3`, `ice_brake_scale = 0.3`, `wind_glide_mult = 2`, `mud_speed_scale = 0.5`.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Angry cloud | Floats above Tim and drops lightning | Darkens and rumbles for 0.8 s | Keep moving; sun weather dissolves it | 1 Level Swing, or sun |
| Robot snowplow | Pushes snow walls along the ground | Blade lowers | Jump over; frost makes it slide off ledges | 2 |
| Forecast host | Points at a spot; lightning strikes it 1 s later | A pointer marks the spot | Step out of the marked spot; hit the host from behind | 1 |
| Sentry snowman | Throws snowballs; can't be hit from the front | Leans back | Sun weather melts it; Truth Slam from above | 1 |

### Recurring enemies used

- **Agent in Black:** in parkas, as base staff.
- **Mind-Control Mast:** disguised as small weather antennas.

## Levels

### 12-1 The Antenna Woods (world role: Ki)

Mechanic: **rain and sun**.

| Segment | Content |
| --- | --- |
| Ki | A station by a dry basin: rain fills it so Tim can float across on a log. |
| Shō | Muddy paths (sun dries them), angry clouds, snowplows. |
| Ten | Rain fills a basin under a high ledge, sun then evaporates it while Tim stands on a floating crate that settles on a new, higher shelf. |
| Ketsu | A calm walk under the giant antennas. |

- **Evidence:** on a floating log (main path), in a mud pit (sun), on an antenna base.
- **Classified File:** finish using each station only once.

### 12-2 The Freezing Lake (world role: Shō)

Mechanic: **frost**.

| Segment | Content |
| --- | --- |
| Ki | A small pond: frost turns it into a walkway. |
| Shō | A wide lake: frost and sun alternated to make and break paths, snowmen on the shore. |
| Ten | Tim freezes a waterfall mid-fall, climbs it, then melts it to drop a snowplow into the lake. |
| Ketsu | A calm slide across the frozen lake to the base. |

- **Evidence:** on the frozen waterfall (main path), under the ice (melt to reach), on an island.
- **Classified File:** cross the lake without melting anything.
- **Extras:** Crumbs on an ice floe, looking unimpressed.

### 12-3 The Perfect Storm (world role: Ten)

Mechanic: **wind**.

| Segment | Content |
| --- | --- |
| Ki | A ridge with steady wind: long glides downwind. |
| Shō | Gusts that change direction, angry clouds, forecast hosts marking lightning spots. |
| Ten | Tim flips the wind direction mid-glide to fly back over a gap he can't cross the other way. |
| Ketsu | A calm glide down to the control-room entrance. |

- **Evidence:** on a cliff reached only upwind (main path), inside a cloud bank, on an antenna tip.
- **Classified File:** cross the storm without landing.
- **Extras:** Red-String Clue (a hail cannon labeled "Agricultural – crop pattern support").

### 12-4 Control Room (world role: Ten)

Mechanic: **all four weathers combined**.

| Segment | Content |
| --- | --- |
| Ki | A room with four stations around a single puzzle: rain, then frost, to make a step. |
| Shō | Rooms where each weather solves one part and breaks another; base staff patrolling. |
| Ten | A master console changes the weather of the whole room in a cycle: Tim plans his route through the cycle instead of choosing. |
| Ketsu | A calm corridor of monitors showing "forecasts" for every city, to the TV studio. |

- **Evidence:** behind the master console (main path), in a frozen locker, in a wind tunnel.
- **Classified File:** solve the master-console room without waiting for a full cycle.
- **Extras:** Mom's Recipe Card in the staff room fridge.

### 12-5 The Forecast Studio (world role: Ketsu, boss)

- **Approach:** a short run through the studio's backstage, with cameras and spotlights.
- **Boss:** The Weatherman.
- **Classified File:** beat the boss without being hit.

## Boss: The Weatherman

Arena: a giant animated weather map on the studio floor; each region has its own weather.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Points at a map region; hail falls there | The pointer taps the region and it flashes | Stay out of the flashing region; hit him while he poses for the camera (2 s) |
| 2 | Changes the arena's season: ice, then mud, then wind | Jingle plays before each change | Use each season (slide on ice, glide on wind) to reach him |
| 3 | Summons a storm over the whole map | Studio lights turn red | Use the studio's own weather panel to send his lightning back onto his pointer |

Health: 3 hits per phase.

## PC/console extension

- A longer control-room puzzle chain with optional rooms (inside Shō of 12-4).

## Data skeleton

```yaml
world:
  id: w12
  name: "Weather Control"
  act: 3
  mechanics_introduced: [weather_panel_rain, weather_panel_sun, weather_panel_frost, weather_panel_wind]
  tileset: weather_base
  enemies: [angry_cloud, robot_snowplow, forecast_host, sentry_snowman, agent_black, mind_control_mast]
  boss: the_weatherman
  levels:
    - { id: w12_l1, name: "The Antenna Woods",   world_role: ki,    type: standard, mechanic: weather_rain_sun }
    - { id: w12_l2, name: "The Freezing Lake",   world_role: sho,   type: standard, mechanic: weather_frost }
    - { id: w12_l3, name: "The Perfect Storm",   world_role: ten,   type: standard, mechanic: weather_wind, red_string_clue: true }
    - { id: w12_l4, name: "Control Room",        world_role: ten,   type: standard, mechanic: weather_all }
    - { id: w12_l5, name: "The Forecast Studio", world_role: ketsu, type: boss, boss: the_weatherman }
```

## Done when

- Each weather has a distinct sky tint, sound and particle effect, readable on a phone.
- A zone's weather never traps Tim with no station in reach.
- The second Dome Remote fragment appears in the hub after 12-5.
