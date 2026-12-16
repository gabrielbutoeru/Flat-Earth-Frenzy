# World 4 – Area 51

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w04` |
| Act | I – The Awakening (world 4 of 5) |
| Previous / next | [World 3 – The Moon](w03-the-moon.md) / [World 5 – Chemtrails](w05-chemtrails.md) |
| Conspiracy | The government hides aliens in a desert base. |
| Keeper (boss) | The Grey Manager |
| Mechanics introduced | Tractor-beam saucers, zero-gravity rooms, quicksand, colored forms as keys |
| Abilities available | Worlds 1–3 set |
| Tileset | `area51` (hangars, desert, open-plan offices, test chambers) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** Tim walks out of Soundstage 3 into the desert sun. It's Area 51, and the aliens are real: they work in offices and clock in.
- **During the world:** hangars full of fake-history props (rubber dinosaurs, papier-mâché sphinxes) hint at worlds 8 and 9. Agent Bowles is back and chases Tim through the offices.
- **Reveal (level 5):** the Grey Manager: "We're subcontractors. The client is the Globe Society." Tim finds a flight plan: "Delivery: substances – Sky".
- **Tim's take:** "Aliens AND the government AND a secret society? It's worse than I thought. I love it."
- **Closing call:** Mom: "Timmy, you're not eating desert food, are you?"
- **Mom clue planted:** a lasagna tray in the alien break room, labeled "For the Grey team – D."

## Mechanics

### Tractor-beam saucers

- Small saucers hover on fixed routes with a vertical beam under them. Inside the beam Tim floats upward at **2 m/s** and can drift sideways.
- Leaving the beam returns normal gravity. Some saucers move, turning the beam into a moving lift.

### Zero-gravity rooms

- Inside a test chamber gravity is off. Tim drifts in the direction of his last push; touching a wall and pressing jump pushes him off it at full speed.
- No air control in zero gravity: every move is a push from a surface.
- Tunables: `zero_g_push_speed = 6 m/s`.

### Quicksand

- Sand pools where Tim sinks over **2 s**. Jumping repeatedly slows the sinking; fully sunk is a death.

### Form keys

- Doors are color-coded (blue, pink, yellow). The matching form is somewhere in the level and is carried automatically.
- Carrying a form has no cost; Tim can hold one of each color.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Grey Clerk | Throws staples in a straight line; takes a coffee break every 8 s | Adjusts glasses for 0.5 s before throwing | Hit during the coffee break (it ignores Tim for 2 s) | 1 |
| Jetpack agent | Hovers and swoops in an arc | Jetpack flares for 0.6 s | Stomp at the bottom of the swoop | 1 |
| Radioactive scorpion | Patrols the desert floor; tail strike at close range | Tail glows green for 0.5 s | Stomp from above (the tail only strikes forward) | 1 |
| Surveillance rover | Drives along corridors, scanning a cone | Antenna spins faster | Hide behind desks; Truth Slam flips it | 1 Truth Slam |
| Sentry saucer | Fires a stun beam downward on a timer | Beam flickers before firing | Reflector sends it back up | 1 reflected beam |

### Recurring enemies used

- **Know-It-All:** first appearance, as alien interns with encyclopedias; the floating pages are temporary platforms.
- **Agent in Black** and **Flash Agent:** base security.
- **Special Agent Bowles:** chase in level 3 (not a fight).

## Levels

### 4-1 Escape from the Studio (world role: Ki)

Mechanic: **tractor-beam saucers**.

| Segment | Content |
| --- | --- |
| Ki | A hangar with one stationary saucer: Tim floats up to a catwalk. |
| Shō | Moving saucers between prop racks (rubber dinosaurs, papier-mâché sphinxes), sentry saucers firing down. |
| Ten | A saucer carries a giant prop dinosaur: Tim rides the dinosaur's back while the saucer moves across the hangar. |
| Ketsu | A calm float out of the hangar doors into the desert. |

- **Evidence:** on top of the sphinx prop (main path), inside the dinosaur's mouth, on the highest catwalk.
- **Classified File:** cross the hangar without touching the floor.

### 4-2 The Desert (world role: Shō)

Mechanic: **quicksand**, combined with saucers.

| Segment | Content |
| --- | --- |
| Ki | Dunes with small quicksand pools: Tim learns the sinking timer. |
| Shō | Wide quicksand fields, scorpions, saucer beams as the only way across. |
| Ten | A saucer's beam lifts sand out of a pool, revealing a buried path Tim can run along while the beam passes. |
| Ketsu | A gentle run toward the office complex, with a sunset over the dunes. |

- **Evidence:** on a cactus top (main path), inside a half-buried crashed saucer, on a dune reached by beam.
- **Classified File:** cross the big quicksand field in one go without a beam.
- **Extras:** Crumbs basks on a warm rock.

### 4-3 The Alien Offices (world role: Ten)

Mechanic: **form keys**, plus a chase.

| Segment | Content |
| --- | --- |
| Ki | A reception area: Tim finds a blue form and opens the blue door. |
| Shō | Open-plan offices: Grey Clerks on coffee breaks, rovers, forms behind counters with lines of aliens. |
| Ten | Bowles bursts in: a side-scrolling chase between desks, where the right form opens the right door while he gains ground. |
| Ketsu | Tim slams the last door on Bowles. A quiet corridor to the hangar. |

- **Evidence:** in the in-tray of the reception desk (main path), in the break room, on top of a filing cabinet.
- **Classified File:** finish the chase without Bowles getting within arm's reach.
- **Extras:** Red-String Clue (a building permit for "pyramid, decorative, 3 units"). Mom's lasagna and Recipe Card in the break room.

### 4-4 Hangar 18 (world role: Ten)

Mechanic: **zero gravity**.

| Segment | Content |
| --- | --- |
| Ki | A small test chamber: Tim pushes from wall to wall. |
| Shō | Bigger chambers with spinning hazards and jetpack agents. |
| Ten | Gravity switches on and off every 4 s: Tim must be near a floor when it turns on. |
| Ketsu | A last chamber with slow drifting debris to push off, ending at the manager's office. |

- **Evidence:** in a floating locker (main path), behind a spinning fan, at the top of the last chamber.
- **Classified File:** cross the switching chamber without landing in a hazard.

### 4-5 Management (world role: Ketsu, boss)

- **Approach:** a corridor of form doors and saucers, ending at a frosted-glass door: "MANAGER".
- **Boss:** The Grey Manager.
- **Classified File:** beat the boss without being hit.

## Boss: The Grey Manager

Arena: a large office with a desk that flies.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Throws stacks of forms that stay on the floor as obstacles | Licks his thumb for 0.6 s | Climb the form stacks to reach the desk and stomp it |
| 2 | Tractor beam pulls Tim toward the desk | Beam lens glows for 0.8 s | Reflector sends it back and stuns him for 3 s |
| 3 | Calls a small support saucer and fires both beams | Rings a desk bell | Ride the support saucer up and Truth Slam the desk |

Health: 3 hits per phase.

## PC/console extension

- An open desert section with saucer platforms and hidden crashed ships (inside Shō of 4-2).

## Data skeleton

```yaml
world:
  id: w04
  name: "Area 51"
  act: 1
  mechanics_introduced: [tractor_beam_saucer, zero_gravity, quicksand, form_keys]
  tileset: area51
  enemies: [grey_clerk, jetpack_agent, radioactive_scorpion, surveillance_rover, sentry_saucer, know_it_all, agent_black, flash_agent]
  boss: grey_manager
  levels:
    - { id: w04_l1, name: "Escape from the Studio", world_role: ki,    type: standard, mechanic: tractor_beam_saucer }
    - { id: w04_l2, name: "The Desert",             world_role: sho,   type: standard, mechanic: quicksand }
    - { id: w04_l3, name: "The Alien Offices",      world_role: ten,   type: standard, mechanic: form_keys, red_string_clue: true }
    - { id: w04_l4, name: "Hangar 18",              world_role: ten,   type: standard, mechanic: zero_gravity }
    - { id: w04_l5, name: "Management",             world_role: ketsu, type: boss, boss: grey_manager }
```

## Done when

- The Bowles chase in 4-3 is a chase only, with no fight, and leaves clear room for errors.
- Fake-history props in 4-1 visibly foreshadow worlds 8 and 9.
- Zero-gravity rooms never trap Tim out of reach of a wall.
