# World 1 – Home Sweet Home

Part of the Tinfoil Tim design documents. Global rules (moveset, level anatomy, kishōtenketsu, lives, readability) are in [../00-general.md](../00-general.md) and apply here unless this file flags an exception.

## At a glance

| Field | Value |
| --- | --- |
| ID | `w01` |
| Act | I – The Awakening (world 1 of 5) |
| Previous / next | — / [World 2 – Secret Lab Z-7](w02-secret-lab-z7.md) |
| Conspiracy | "My router is spying on me." |
| Keeper (boss) | Special Agent Bowles (first fight) |
| Mechanics introduced | Basic moveset, Level It, Measure, light stealth, first runner section |
| Abilities available | Run, jump, double jump, slide, Truth Slam, climb, Level Swing, Level It, Measure |
| Tileset | `home_suburb` (basement, house interior, yard, town streets, countryside road, storage unit) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** night, Tim's basement. The router blinks in Morse: Insider404 writes "They know about you. They're coming. Run." Headlights in the driveway.
- **During the world:** Mom is home and must not see him leave (she'd send him to bed). Agents in black surround the house.
- **Reveal (level 5):** in his storage unit Tim finds a post from Insider404, a photo of a secret lab and a rocket blueprint: "If you want proof, look from above." The hub unlocks.
- **Closing call:** Mom calls: "Timmy, did you take a jacket? It's cold out." He never told her he went out.
- **Mom clue planted:** a bowling trophy on the living-room shelf with the Society's face on the ball (level 2, background).
- **Tutorial role:** this world teaches the whole basic moveset. Every new action gets a safe Ki beat before it's tested.

## Mechanics

### Level It

- Context action when Tim is within 3 m of a tilted platform. The level snaps flat, holds for **5 s**, then eases back over **0.5 s**.
- Only one platform can be leveled at a time; leveling a second releases the first.
- A bubble icon above the platform shows the remaining time.
- Globe Balls stop on a leveled slope and resume rolling when it tilts back.
- Tunables: `level_it_range_m = 3`, `level_it_duration_s = 5`, `level_it_return_s = 0.5`.

### Measure

- Context action near a surface marked with a subtle crooked outline (paintings, shelves, loose wall panels).
- Measuring straightens the object and reveals what it hides: a passage, an Evidence, foil.
- No timer and no cost. Measure is the world's exploration tool.

### Light stealth (Mom)

- Mom walks fixed routes between rooms with a vision cone (**60°, 6 m**). Being seen for **0.5 s** sends Tim to bed: back to the last checkpoint. Exception: this is **not a death** and costs no account.
- Hiding spots: curtains, behind the couch, inside the laundry basket. Inside a hiding spot Tim is invisible.
- Noise: running on the creaky floorboards (marked with a different wood color) makes Mom turn toward the sound.

### Roundsville in motion

- On both platforms, outdoor free-camera routes (1-3, 1-4, 1-5) cross two-way streets. Give pedestrians a clear view of oncoming cars, a zebra crossing and gaps in traffic. A direct hit on foot costs one account and returns Tim to the checkpoint. The three-hit rule applies only while driving.
- Neighbors watch Tim, play catch and walk a dog. Mom's car is an unbranded, awkward, high-backed family crossover with mismatched trim and camping gear, split tail glass, a high rear spoiler and chunky wheel arches.
- During transitions swing from the side to a trailing or three-quarter shot, with a clear view ahead. Let the player take over the orbit. Restore side view gradually.

### First runner section ("The Truth")

- Camera behind the car, toward the horizon. Two broad lanes, one broken center stripe. Swipe between left, center (straddling both lanes) and right. Tap jump to hop over low obstacles. Traffic turns at junctions. Pedestrians walk on the sidewalks. The board offers a separate driving practice run with no campaign progress or account cost.
- The black van follows; if Tim hits **3** obstacles, the van catches him (death).
- Length: about 60 s, ending at a tunnel where the on-foot chase starts.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Mom | Patrols rooms with a vision cone; harmless | Turns her head 0.5 s before changing direction | Hide, or move when she looks away | Can't be woken (she's Mom) |

### Recurring enemies used

- **Agent in Black:** use the original Agent Redact throughout. Basement and outdoors use the black suit. Upstairs the same agent wears a book club outfit and carries a novel. He patrols, spots Tim in a clear cone, adjusts his glasses, rushes in a straight line, then rests. Stomp or Level Swing defeats him. Hiding also breaks detection. Mom remains a separate stealth encounter.
- **Globe Ball:** in the yard (level 3) and the tunnel chase (level 4, giant version).
- **Flash Agent:** only as Bowles's move in the boss.

## Set dressing

Add rectangular woven rugs, a pocket billiards table and open cartons of keepsakes beside the basement route. Use rounded appliances with recessed doors and warm timber cabinetry. Carry the satin finishes, honey trim, muted teal, and dark blue accents through the garage, streets and loading bays. Keep hill silhouettes outside the playable camera corridor.

## Levels

In World 1, the pause menu (Esc or the touch pause button) offers Auto, Performance and Quality. Save the choice locally and apply it in place. Auto defaults to Performance on mobile and Quality on desktop. Keep the same gameplay, camera reach and hazard visibility in every profile.

Keep foreground scenery and horizon hills out of side-view shots, including the warehouse chase. Use continuous tree silhouettes, textured masonry, weathered metal and contact shadows. Preserve distant landmarks on mobile with simplified distant meshes.

On all platforms, start from navigable 3D spaces with a trailing camera. Keep the introductory desk visible, then open out into the basement. Use foil lines and elevated shortcuts to lead players off the central path. On foot the main challenge in each area is:
- 1-1: weave between the furniture and laundry islands, swing to the side at tall shelves and ironing boards, then climb out.
- 1-2: choose a hiding spot or a high route around patrols. Frame the panel and low tunnel lessons from the side.
- 1-3: explore both sides of the street, then line up the rolling loads in profile. Reopen the garden for the approach to the garage.
- 1-4: keep the chase car camera, use a wide three-quarter view for the central loading bays between two side-view sprints, and explore the country crossing.
- 1-5: approach the storage yard in depth. Read the crooked shelf from the side, then cross the yard in 3D before the directed arena encounter.

Art direction: quiet broad floor surfaces with fine grain, rounded indigo edges, warm honey interactive tops, mint inlays, readable silhouettes. Keep dynamic props above the floor, with a matching collision plane.

### 1-1 The Basement (world role: Ki)

Mechanic: **Level It**.

| Segment | Content |
| --- | --- |
| Ki | Start at Tim’s PC and conspiracy board. Pass a secondhand couch, old television and bookshelves. Practice the second jump, then reach a crooked shelf that can only be climbed once leveled. No enemies. |
| Shō | Taller bookcases, a boiler and old basement furniture, a falling box hazard, a first agent patrol. Level It needed twice in a row. |
| Ten | A tilted ironing board turns out to be a seesaw: leveling it at the right moment launches Tim up to a high window. |
| Ketsu | A calm climb up the boiler pipes to the hatch. Exit through the hatch. |

- **Evidence:** behind a poster (main path), on top of the boiler, inside a laundry basket.
- **Classified File:** a timed climb to the top shelf while a shelf tilts back.
- **Extras:** Mom's Recipe Card in the old basement fridge.

### 1-2 Upstairs (world role: Shō)

Mechanic: **Measure** plus Mom stealth.

| Segment | Content |
| --- | --- |
| Ki | The hallway: Tim learns Measure on a crooked painting that hides a crawl space. Mom is heard but not seen. |
| Shō | Kitchen and living room: Mom's route, curtains to hide behind, creaky floorboards, a disguised agent. |
| Ten | Mom sits down to watch TV: the living room becomes a stealth puzzle where Measure opens a path through the walls, behind her back. |
| Ketsu | The stairs to the front door, with Mom humming in the kitchen. Exit by the door. |

- **Evidence:** behind a crooked painting (main path), on top of the fridge, under the couch.
- **Classified File:** cross the living room without using any hiding spot.
- **Extras:** the bowling trophy (Mom clue) is visible in the living room.

### 1-3 Yard and Garage (world role: Ten)

Mechanic: **combat basics** (stomp, Level Swing, Truth Slam).

| Segment | Content |
| --- | --- |
| Ki | The backyard: one agent in black, patrolling with a flashlight. First stomp. |
| Shō | Agents in pairs, agents on the porch and sidewalk. The route from the tree house to the garden opens into a wide free-camera garden with an optional foil refill at the flower beds. Tim can keep moving right on the main path. The camera returns to side view before the slope. |
| Ten | An open moving van at each rise signals before dropping its Globe Ball. Time the jump, recover with a second tap in midair or use Level It to turn the ball into a safe step. No instant respawns on the slope. |
| Ketsu | The garage: a short fight against two agents, then Tim jumps into "The Truth". |

- **Evidence:** in the tool shed (main path), up the tree house, inside a garbage can.
- **Classified File:** reach the garage without being spotted by any flashlight.
- **Extras:** Red-String Clue (a dented hubcap with the Society's symbol) in the garage. Crumbs hides in the tree house.

### 1-4 Escape from Roundsville (world role: Ten)

Mechanic: **runner** (car, then on foot).

| Segment | Content |
| --- | --- |
| Ki | Toward the camera in "The Truth": downtown avenues, signals, cross streets, lane changes and a few traffic cones. |
| Shō | The black van behind, moving cars, roadworks and crossing traffic. Shops give way to homes, open fields and the storage district at the tunnel. |
| Ten | The car runs out of gas at a tunnel. On foot, side-scrolling: a giant Globe Ball rolls in behind Tim (genre homage to the rolling-boulder chase). |
| Ketsu | Out of the tunnel into the countryside at dawn; the ball crashes into a haystack. A calm run to the storage units. |

- **Evidence:** on a billboard reached from the car roof (Ten), two on side lanes in the car section.
- **Classified File:** finish the car section without hitting any obstacle.

### 1-5 The Storage Unit (world role: Ketsu, boss)

- **Approach:** the storage-unit yard; agents carry boxes out of Tim's unit. A short segment that reuses everything the world taught.
- **Boss:** Special Agent Bowles (below).
- **Classified File:** beat Bowles without being hit.

## Boss: Special Agent Bowles (first fight)

Arena: inside Tim's storage unit, crates as cover, conspiracy junk everywhere.

| Phase | Attack | Telegraph | Opening |
| --- | --- | --- | --- |
| 1 | Throws filing boxes in arcs (3 per volley) | Lifts the box over his head for 0.6 s | After each volley he pants for 2 s: stomp or Level Swing |
| 2 | Camera flash: reverses controls for 3 s if Tim faces him | Raises the camera and says "Smile!" | Turn away or hide behind a crate; after the flash he's dazzled for 3 s |
| 3 | Calls 2 agents and alternates boxes and flashes | Talks into his earpiece | Wake the agents first, then hit Bowles while he's dazzled |

Health: 3 hits per phase. Beaten, Bowles flees in the van, swearing revenge.

## PC/console extension

- Extended side streets beyond the playable neighborhood in Shō of 1-3.
- A longer car chase with a shortcut through the town park (inside Shō of 1-4).

## Data skeleton

```yaml
world:
  id: w01
  name: "Home Sweet Home"
  act: 1
  mechanics_introduced: [level_it, measure, stealth_light, runner_car]
  tileset: home_suburb
  enemies: [mom_patrol, book_club_agent, agent_black, globe_ball]
  boss: bowles_1
  levels:
    - { id: w01_l1, name: "The Basement",            world_role: ki,    type: standard, mechanic: level_it }
    - { id: w01_l2, name: "Upstairs",                world_role: sho,   type: standard, mechanic: measure }
    - { id: w01_l3, name: "Yard and Garage",         world_role: ten,   type: standard, mechanic: combat_basics, red_string_clue: true }
    - { id: w01_l4, name: "Escape from Roundsville", world_role: ten,   type: standard, mechanic: runner_car }
    - { id: w01_l5, name: "The Storage Unit",        world_role: ketsu, type: boss,     boss: bowles_1 }
```

## Done when

- Every action in the basic moveset has a safe Ki beat before it's tested.
- Being spotted by Mom sends Tim back to the checkpoint without costing an account.
- The runner section works with lane swipes and has a clear catch condition.
- The hub unlocks after 1-5.
