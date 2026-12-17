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
| Abilities available | Run, jump, double jump, roll, Truth Slam, climb, Level Swing, Level It, Measure |
| Tileset | `home_suburb` (basement, house interior, yard, town streets, countryside road, storage unit) |
| Death target per level | 1–3 (Act I) |

## Story

- **Opening:** night, Tim's basement. The router blinks in Morse: Insider404 writes "They know about you. They're coming. Run." Headlights in the driveway.
- **During the world:** Mom is home, offscreen. Her book club has been infiltrated. Agents in black surround the house.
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

### Exploration, grates and the wardrobe

- On foot, return across checkpoints in either direction. A raised flag remains the respawn point. The car run is a separate sequence. Retreat from Bowles pauses the encounter and preserves the phase. The chase ends permanently for this attempt once Tim reaches the hay.
- Ki: a locked service partition in the basement forces a first grate traversal. Use Action at the slats, move through the playable cutaway, take the coins and use Action at the outlet. This opens the partition both ways. Shō: recognize matching floor grates on side paths. Ten: discover dead ends with a cache and return via the entrance. Ketsu: find a two-way shortcut without the gate. Grates use the same action throughout. Only the first crossing is required.
- Set 3D jumps away from the through route. Provide distinct gold rewards at successive heights, a goal above a single double jump, and a way down. Falling boxes protect optional side prizes. The first is a generous solo lesson, then a quicker release and finally combinations with patrols. Show danger at rest, pulse during the warning, and commit before falling.
- Campaign wardrobe exception to the workbench economy: gold coins earned from exploration unlock full outfits. Foil keeps its existing uses. Coins are permanent per unique find, banked immediately and never sold for cash. The wardrobe on the board previews Tim in 3D and permits purchase, equipping and switching back to the original for free. Outfits never change movement, health or hitboxes.

### Light stealth (book club)

- Every upstairs patrol is an undercover agent, including by the noisy floorboards. Use the same telegraph, charge, damage and counters as the basement guests.
- Hiding spots: curtains, behind the couch, inside the laundry basket. A nearby Action prompt lets Tim hide from guests, then emerge with Action or movement. The curtains part when approached and close around him.
- Noise: running on the creaky floorboards (marked with a different wood color) makes the nearest patrolling guest turn toward the sound.

### Roundsville in motion

- On both platforms, outdoor free-camera routes (1-3, 1-4, 1-5) cross two-way streets. Give pedestrians a clear view of oncoming cars, a zebra crossing and gaps in traffic. A direct hit on foot costs one account and returns Tim to the checkpoint. The three-hit rule applies only while driving.
- Neighbors watch Tim, play catch and walk a dog. Mom's car is an unbranded, awkward, high-backed family crossover with mismatched trim and camping gear, split tail glass, a high rear spoiler and chunky wheel arches.
- During transitions swing from the side to a trailing or three-quarter shot, with a clear view ahead. Let the player take over the orbit. Restore side view gradually.

### First runner section ("The Truth")

- Camera behind the car, toward the horizon. Two broad lanes, one broken center stripe. Swipe between left, center (straddling both lanes) and right. Tap jump to hop over low obstacles. Traffic turns at junctions. The one-minute chase covers 1,200 m. Ordinary traffic travels away on the right and towards Tim on the left. Amber signals precede a detour and the return to lane. Right works divert cars to the center, inner-left works push oncoming cars further left and center works leave both lanes clear.
- First teach passing and roadworks, then loose cargo from open moving trucks (rolling ball, furniture, piano). A sports car fishtails into opposing traffic and recovers before the final combinations. Keep a safe line through each encounter and a clear midpoint restart.
- Vehicles have rounded painted shells, blue glazing and thick tires. Tim trails black exhaust, banks onto two wheels during swipes and stretches then squashes on a jump. Pedestrians walk on the sidewalks. The board offers a separate driving practice run with no campaign progress or account cost.
- The black van follows; if Tim hits **3** obstacles, the van catches him (death).
- Length: about 60 s, ending at a tunnel where the on-foot chase starts.

## Enemies

### World enemies

| Enemy | Behavior | Telegraph | Counter | Hits to wake up |
| --- | --- | --- | --- | --- |
| Book club guest | Undercover agent on a fixed patrol | Turns to noise, then adjusts glasses | Hide or jump the charge | Stomp or Level Swing |

### Recurring enemies used

- **Agent in Black:** use the original Agent Redact throughout. Outdoors and at the storage unit use the black suit. Throughout the basement and upstairs the same agent wears a book club outfit and carries a novel. He patrols, spots Tim in a clear cone, adjusts his glasses, rushes in a straight line, then rests. Stomp or Level Swing defeats him. Hiding also breaks detection. In side view guards pace along X. In deep spaces they follow a fixed loop across the floor with a pause at each corner. They commit to the direction of their rush before moving.
- **Router (1-1, 1-2)** warns with a light, then sends a low expanding shockwave. Jump over it or smash the router. A hit reverses movement for five seconds. Three birds circle Tim's hat, dropping to two and then one over equal thirds of the effect.
- **Globe Ball:** in the yard (level 3) and the tunnel chase (level 4, giant version).
- **Flash Agent:** only as Bowles's move in the boss.

## Art direction reference for production

Use 1-1 as the lighting and material benchmark for Roundsville. Shapes should read like hand-finished toys with broad, soft highlights and rounded edges. Keep strong local colour on Tim and the foil pickups. Use quieter contrast in the scenery and warm reflected light on downward faces. Keep the same colour hierarchy on Performance with baked contact and window light.

- Basement. Keep the opening at night. Warm headlights through the high windows cast soft-edged shafts onto satin honey oak. Use cream plaster above sage beadboard, matte walnut trim and furniture, red corduroy, checked cushions and convex CRT glass. Reserve teal for the wall accents and the cream washer. Keep the desk and red thread legible on entry.
- Follow the continuous red runner with gold diamonds to the exit. Break it at the jump pads and resume at the landing. Small woven kilims mark side areas. Suspended platforms have a thick rounded maple top, a graphite base, a narrow cyan inset and a soft shadow below. Alternating ochre and brown slats identify pivoting shelves. Keep the spirit level and the gold edging visible.
- Garden. Use blue clapboard, raised cream window frames, red painted doors and blue-grey glazing. Shape the maples as overlapping rounded crowns with embossed leaves and the firs as scalloped tiers. Leave a quiet band of lawn behind Tim.
- Town. Echo the garage trim on store windows. Use sun-warmed pavement, contrasting road markings, muted reflections on car glass and atmospheric depth. Preserve the visibility of signals, pedestrians and traffic.
- Review the desk, first shelves, garage and avenue at playing distance in both graphics profiles. Avoid noisy highlights, aliasing on narrow edges and repetitive micro-detail.

## Set dressing

World 1 presentation exception to the general checkpoint sign: a red flag starts low and rises on activation. Restore raised flags on resume. House exits are open thresholds in a continuous end wall. Walk through the opening to leave. Platforms block Tim from above, below and the sides, even while tilted. Keep a clear takeoff beside each step. Offset the launch pads, foil routes, hazards and checkpoint posts along the full depth of the room. Float the small platforms without posts. In the house, branch sideways onto dining tables, full bookcases and wardrobes. Their tops are playable and the furniture is solid where the model fills space. Follow the furniture with suspended shelves. Close wall seams and locally cut away foreground scenery between the camera and Tim, including the apron below each room. Use a steady chase lens and rigid streets without camera-driven bends.

Introduce each hazard in isolation before pairing it with a familiar one. Leave a safe approach and a calm finish. Show a floor ring before each falling box commits and teach its meaning on the first solo drop.

Vary the positions and angles of ten woven rug patterns and ten cartons of keepsakes across both home levels. Scatter forgotten musical instruments among them. Smash cartons to uncover some of the existing foil budget. Billiard balls jump and settle when Tim lands on the felt or hits the table. Use rounded appliances with recessed doors and warm timber cabinetry. Carry the satin finishes, honey trim, muted teal, and dark blue accents through the garage, streets and loading bays. Keep hill silhouettes outside the playable camera corridor.

## Levels

In World 1, the pause menu (Esc or the touch pause button) offers Auto, Performance and Quality. Save the choice locally and apply it in place. Auto defaults to Performance on mobile and Quality on desktop. Keep the same gameplay, camera reach and hazard visibility in every profile.

Keep foreground scenery and horizon hills out of side-view shots, including the warehouse chase. Use continuous tree silhouettes, textured masonry, weathered metal and contact shadows. Preserve distant landmarks on mobile with simplified distant meshes.

On all platforms, start from navigable 3D spaces with a trailing camera. Keep the introductory desk visible, then open out into the basement. Use foil lines and elevated shortcuts to lead players off the central path. On foot the main challenge in each area is:
- 1-1: weave between the furniture and laundry islands, swing to the side at tall shelves and ironing boards, then climb out.
- 1-2: choose a hiding spot or a high route around patrols. Teach a hinged screen that opens with Action and a padded bench for rolling underneath. Put separate rewards beyond each.
- 1-3: explore both sides of the street, then line up the rolling loads in profile. Reopen the garden for the approach to the garage.
- 1-4: keep the chase car camera, use a wide three-quarter view for the central loading bays between two side-view sprints, and explore the country crossing.
- 1-5: approach the storage yard in depth. Read the crooked shelf from the side, then cross the yard in 3D before the directed arena encounter.

Art direction: quiet broad floor surfaces with fine grain, rounded indigo edges, warm honey interactive tops, mint inlays, readable silhouettes. Keep dynamic props above the floor, with a matching collision plane.

### 1-1 The Basement (world role: Ki)

Mechanic: **Level It**.

| Segment | Content |
| --- | --- |
| Ki | Start at Tim’s PC and conspiracy board. Pass a secondhand couch, old television and bookshelves. Practice the second jump, cross the service duct, then reach a crooked shelf that can only be climbed once leveled. No enemies. |
| Shō | Taller bookcases, a boiler and old basement furniture, first a lone router, then one undercover patrol, then a falling box in its own space. Level It needed twice in a row. |
| Ten | A tilted ironing board turns out to be a seesaw: leveling it at the right moment launches Tim up to a high window. Combine a router with a patrol, then a falling box with another guest. |
| Ketsu | A calm climb up the boiler pipes to the open doorway at the end of the room. |

- **Evidence:** behind a poster (main path), on top of the boiler, inside a laundry basket.
- **Classified File:** a timed climb to the top shelf while a shelf tilts back.
- **Extras:** Mom's Recipe Card in the old basement fridge.

### 1-2 Upstairs (world role: Shō)

Mechanic: **Measure** plus undercover patrols.

| Segment | Content |
| --- | --- |
| Ki | The hallway: Tim learns Measure on a crooked painting that hides a crawl space. Mom is heard but not seen. |
| Shō | Kitchen and living room: one guest near the noisy floor, then a patrol with a router. Hide behind the curtains. |
| Ten | Guests patrol near falling boxes and shockwaves. Measure opens a path while the patrol looks away. |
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
| Ten | An open moving van at each rise signals before dropping its Globe Ball. Time the jump, recover with a second tap in midair or use Level It to turn the ball into a safe step. The first ball rolls alone. On the last approach, a marked falling box precedes the roll. No instant respawns on the slope. |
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
| 1 | Straight charge toward Tim | Adjusts glasses and leans forward | Jump, then hit him while he catches his breath |
| 2 | Three filing boxes in arcs | Lifts each box overhead and swings forward | Dodge the marked landings and strike after the volley |
| 3 | Shoots low pulses of light from his camera | Raises it, lens lights up, recoil on each shot | Each crate absorbs one pulse and breaks. Jump the rest and strike while he recovers |

Health: one hit per phase, three hits in total. Checkpoint each new phase. Beaten, Bowles flees in the van, swearing revenge.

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
  enemies: [book_club_agent, agent_black, router, falling_box, globe_ball]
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
- All house patrols are book club agents. Hiding breaks detection.
- The runner section works with lane swipes and has a clear catch condition.
- The hub unlocks after 1-5.
