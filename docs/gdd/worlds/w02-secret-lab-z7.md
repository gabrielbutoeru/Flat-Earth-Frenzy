# World 2 – Secret Lab Z-7

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w02` |
| Act | I – The Awakening (world 2 of 5) |
| Previous / next | [World 1 – Home Sweet Home](w01-home-sweet-home.md) / [World 3 – The Moon](w03-the-moon.md) |
| Conspiracy | Reptilian scientists run secret experiments. |
| Keeper (boss) | Dr. Scales, inside the Reptilian Exosuit Mk II |
| Mechanics introduced | Reflector, Lizard Lens, wall jump; one rocket part per level |
| Abilities available | World 1 set + Reflector, Lizard Lens, wall jump |
| Tileset | `lab_z7` (globe factory, vents, sterile labs, laser rooms) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** following the photo from world 1, Tim reaches a globe factory on the edge of town. Insider404: "The lab is under the globes. Bring a rocket home."
- **During the world:** each level hides one rocket part. Scientists in lab coats look human until the Lizard Lens shows their tails.
- **Reveal (level 5):** Dr. Scales drops a badge: "Globe Society – Science Department". First time Tim reads the Society's name.
- **Closing:** in the hub, Tim assembles the rocket from gas cylinders, a washing machine and a dumpster. Mom calls: "Are you building something? The neighbors say there's noise."
- **Mom clue planted:** a tray of Mom's lasagna in the lab's staff fridge, with her handwriting on the foil ("For the department – D.").
- **Ad-free offer:** the end of this world is one of the three places where the ad-free version is offered (see 00-general.md, Monetization).

## Mechanics

### Reflector (hat power)

- Button press opens a **0.3 s** parry window. A laser, ray or flash that hits Tim in that window bounces back along its path.
- Cooldown **0.8 s**. Holding the button does nothing more (no permanent shield).
- Bounced lasers can hit switches, generators and the enemy that fired them.
- Tunables: `reflector_window_s = 0.3`, `reflector_cooldown_s = 0.8`.

### Lizard Lens (hat power)

- Toggle. While on, disguised reptilians show their tails and scales, invisible platforms appear as green outlines, and camera cones are drawn on the floor.
- Drains the **Clarity** meter: full meter lasts **6 s**, refills in **4 s** when off.
- Tunables: `lens_duration_s = 6`, `lens_refill_s = 4`.

### Wall jump

- Touching a wall in the air grabs it automatically; Tim slides down slowly (**40%** of fall speed). Jump pushes him off the wall at 45°.
- Marked walls only in this world (metal panels with grip strips); every wall from world 3 on.

### Rocket parts

- One per level, always on the main path at the start of Ketsu, so the player never misses it.
- Collected parts show up in the hub next to the rocket blueprint.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Hopping Test Tube | Hops toward Tim; splits into two small tubes when stomped | Squashes down for 0.4 s before a hop | Stomp twice (big, then the small ones) | 1 + 1 each half |
| Laser turret | Fixed; fires a straight laser every 2.5 s | Red aiming line for 0.8 s | Reflector sends the laser back and destroys it | 1 reflected laser |
| Conveyor belt with globes | Moves Tim and drops globes at the end | Globes visible at the belt's start | Run against the belt or use globes as steps | — |
| Faulty clone | Copies Tim's moves with a 1 s delay; touching it hurts | Flickers before it starts copying | Lead it into a pit or a laser | Falls or gets hit once |

### Recurring enemies used

- **Lab-Coat Lizard:** first appearance; disguised as human scientists in level 3.
- **Scaled Guard:** first appearance in level 2.
- **Surveillance Camera:** first appearance in level 2.
- **Mind-Control Mast:** first appearance in level 4.
- **Agent in Black:** as lab security, in white coats over the suit.

## Levels

### 2-1 The Globe Factory (world role: Ki)

Mechanic: **conveyor belts and rolling globes**, with Level It to stop them. Rocket part: **Nozzle**.

| Segment | Content |
| --- | --- |
| Ki | The factory floor: slow belts, a few globes rolling off. Tim rides a belt to a ledge. |
| Shō | Faster belts going opposite ways, globes falling from hoppers, Hopping Test Tubes leaking from a cracked pipe. |
| Ten | A tilted belt sends globes down in a stream: leveling the belt makes them pile up into a staircase. |
| Ketsu | The packing room: belts and globes together, gentler. The Nozzle sits on a pallet. Exit down a freight lift. |

- **Evidence:** inside a globe on display (main path), on top of a hopper, behind a crooked safety poster (Measure).
- **Classified File:** ride the long belt to the end without touching the floor.

### 2-2 The Vents (world role: Shō)

Mechanic: **wall jump**. Rocket part: **Fuel tank**.

| Segment | Content |
| --- | --- |
| Ki | A vertical vent shaft with grip strips: wall jump taught with no hazards. |
| Shō | Fans that push Tim sideways mid-jump, a surveillance camera looking down the shaft, the first Scaled Guard on a catwalk. |
| Ten | A shaft with no floor: the fans are switched on in sequence and Tim wall-jumps between the air currents to go up. |
| Ketsu | A short horizontal vent over the labs, peeking through grilles at scientists below. The Fuel tank is in a storage nook. |

- **Evidence:** in a dead-end vent (main path), behind a fan, on a ledge above the shaft's top.
- **Classified File:** climb the floorless shaft without touching any fan current.

### 2-3 Cloning Wing (world role: Ten)

Mechanic: **Lizard Lens**. Rocket part: **1980s flight computer**.

| Segment | Content |
| --- | --- |
| Ki | A lobby with three scientists: the Lens shows which one has a tail. Only the reptilian attacks. |
| Shō | Labs with mixed human and reptilian scientists, invisible platforms over vats, Clarity management. |
| Ten | The cloning room: faulty clones copy Tim's moves. Tim leads them into the vats while the Lens shows the safe route. |
| Ketsu | The archive room: a calm walk among filing cabinets with the flight computer on a desk. |

- **Evidence:** behind a scientist's desk (main path), on an invisible platform, inside a clone pod.
- **Classified File:** clear the cloning room without any clone touching Tim.
- **Extras:** Red-String Clue (a test tube labeled "Moon cheese sample") in the cloning room. Mom's lasagna and Recipe Card in the staff fridge.

### 2-4 Laser Room (world role: Ten)

Mechanic: **Reflector**. Rocket part: **Nose cone**.

| Segment | Content |
| --- | --- |
| Ki | One laser turret firing at a wall: Tim learns the parry window by bouncing a shot back. |
| Shō | Turrets that guard doors, Mind-Control Masts, moving mirrors. |
| Ten | Doors open only when a laser hits their switch: Tim stands in the beam's path and bounces it onto the switch at the right angle. |
| Ketsu | A corridor where every turret Tim reflects destroys the next one, like dominoes. The Nose cone waits at the end. |

- **Evidence:** behind a laser door (main path), above a turret, in a mirror room.
- **Classified File:** cross the domino corridor without a single missed parry.
- **Extras:** Crumbs sits on top of a server rack.

### 2-5 Central Lab (world role: Ketsu, boss)

- **Approach:** a short segment of belts, vents and lasers together, ending at a huge door.
- **Boss:** Dr. Scales.
- **Classified File:** beat the boss without being hit.

## Boss: Dr. Scales, inside the Reptilian Exosuit Mk II

Arena: a round lab with a raised walkway, a generator glowing on the suit's back.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Ground punch sends a shockwave along the floor | Raises both fists for 0.7 s | Jump the wave; after 3 punches the suit kneels and the generator is exposed to a stomp |
| 2 | Eye lasers in short bursts | Eyes glow red for 0.8 s | Reflect a burst onto the generator |
| 3 | Human mask falls off; tail whip sweeps the floor and sticks into it | Tail rises and quivers for 0.6 s | While the tail is stuck, Truth Slam on it |

Health: 3 hits per phase. Beaten, Dr. Scales escapes through a trapdoor (he returns in crossover levels).

## PC/console extension

- A full stealth floor between the vents and the cloning wing, with cameras and Scaled Guards (inside Shō of 2-2).

## Data skeleton

```yaml
world:
  id: w02
  name: "Secret Lab Z-7"
  act: 1
  mechanics_introduced: [reflector, lizard_lens, wall_jump]
  tileset: lab_z7
  enemies: [hopping_test_tube, laser_turret, conveyor_globes, faulty_clone, lab_coat_lizard, scaled_guard, surveillance_camera, mind_control_mast, agent_black]
  boss: dr_scales
  levels:
    - { id: w02_l1, name: "The Globe Factory", world_role: ki,    type: standard, mechanic: conveyor_globes, rocket_part: nozzle }
    - { id: w02_l2, name: "The Vents",         world_role: sho,   type: standard, mechanic: wall_jump, rocket_part: fuel_tank }
    - { id: w02_l3, name: "Cloning Wing",      world_role: ten,   type: standard, mechanic: lizard_lens, rocket_part: flight_computer, red_string_clue: true }
    - { id: w02_l4, name: "Laser Room",        world_role: ten,   type: standard, mechanic: reflector, rocket_part: nose_cone }
    - { id: w02_l5, name: "Central Lab",       world_role: ketsu, type: boss, boss: dr_scales }
```

## Art direction

Carry the rounded silhouettes, warm bounce light and readable materials of Tim’s house into Z-7. The public factory feels like a vintage map workshop with honey oak floors, cream and petrol enamel machines, brass meridian rings, folded charts, packing crates and high windows. Deeper levels exchange the wood floor for glazed ceramic tile. Retain the same rolled edges, colored contact shadows and hand-sized details on vents, clone tanks, switchgear and the exosuit. Reserve strong saturated light for interactive parts. Decorative sets stay outside the playable lane and cut away on the camera side.

## Playable blockout

Use short routes for the first pass, with four beats and three flags per route. Tim can backtrack. A raised freight shutter, floor chevrons and the red flags guide the way. The nozzle, tank, computer and nose cone use automatic pickup at the start of the final beat. The four named parts belong to levels 1–4. The boss awards the Society badge instead of a fifth rocket part.

In the blockout, use Action as a shortcut for the local power alongside its dedicated input. The first vent climb and the first laser barrier are mandatory teaching gates. Dr. Scales tests the three counters in a compact arena. Full enemy rosters, optional rooms, cinematics and the offer remain production milestones. The board may open locked lab routes for testing in debug mode only, without campaign rewards or checkpoint writes.

## Done when

- Reflector, Lizard Lens and wall jump each have a safe Ki beat and are used in the boss.
- All four rocket parts are on the main path and appear in the hub.
- The ad-free offer appears once at the end of the world, without countdowns.
