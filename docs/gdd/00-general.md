# Tinfoil Tim — General Design

Part of the Tinfoil Tim game design documents (`docs/gdd/`). This file covers everything that applies to the whole game. Each world's content is in its own file in `worlds/` (see Worlds). Index and usage: [README.md](README.md).

## Vision

*Tinfoil Tim* (working title) is a comedic 3D mobile platformer with side-view passages for the international market. A conspiracy theorist escapes his mom's basement and crosses 20 worlds, one per conspiracy, and every "truth" he uncovers is more absurd than the last.

**Format.** Fully navigable 3D routes are the default. Short 2D passages frame precision jumps and focused encounters. Scripted runs and arena shots keep their own framing. Switching from 3D to 2D is also a story device. When a world turns out to be fake, the camera swings around and shows it's flat cardboard.

**Platform.** Mobile first (iOS and Android), landscape, playable offline. A PC/console version comes later, with each level expanded for longer sessions (see Mobile level design).

**Session.** A level takes about 5 minutes on a first clear, with a checkpoint every 60–90 seconds and an automatic save at each one. One level fits a coffee break; the 100 story levels add up to roughly 10 hours.

**Language.** English is the source language for all names, jokes and UI. Other languages are localizations of the English text.

**Tone.** Affectionate satire. The game laughs at Tim and his theories, never at real people or groups. Tim is always wrong, but the game world is even more absurd than he is.

### Design pillars

1. **One idea per world.** Every world introduces a new mechanic, develops it, twists it and tests it in the boss fight, following kishōtenketsu (see Mobile level design).
2. **The twisted reveal.** Every world ends with a discovery that proves Tim wrong. He always reads it as proof that he was right.
3. **Everything is connected.** Collectibles feed the conspiracy board, and links on the board unlock new content.
4. **Demanding, not punishing.** Five-minute levels with frequent checkpoints and instant restarts. Deaths always feel fair, and they're what drives the lives and ads economy.
5. **Sustainable production.** Modular, reusable assets, text-based storytelling (forum posts, documents), levels described in data files.

### Audience and platforms

- **Players:** teens and adults (13+) who like platformers and internet humor. Cartoon violence only.
- **Launch:** iOS and Android, with gamepad support.
- **Later:** PC (Steam) and consoles, with expanded levels and no ads.
- **Languages at launch:** English, with localization planned for the largest mobile markets (to be decided).

### What makes it stand out

- A recognizable hero, born from an original drawing.
- A double twist: a comedic ending and a meta ending, which is also the natural hook for expansions.
- A structure built to grow, in "Case Files" of 5 worlds each.

## Story and lore

Tim runs away from home to prove the Earth is flat, and makes it all the way to the dome that covers it, where he finds out that his mom runs everything. Then, in the secret ending, he finds out he lives in a video game.

### Premise

Tim is 38 and lives in his mom's basement in **Roundsville**, a name he hates. He runs *Flat Truth*, a video channel with 12 subscribers. One night his router blinks in Morse code: a message from **Insider404**, an anonymous user on his forum. "They know about you. They're coming. Run." The black van is already in the driveway.

### The Globe Society

A secret organization that has spent centuries convincing humanity that the Earth is a sphere.

- **Symbol:** a bowling ball whose three holes form two eyes and a mouth.
- **Motto:** "Round is reassuring."
- **Structure:** 20 Keepers, one per world (the bosses), led by the **Grand Geodesist**, whose face nobody has ever seen.
- **Tools:** agents in black, reptilian scientists, pigeon drones, hypnotized citizens, and an enormous amount of paperwork.

The Society is deliberately absurd and bureaucratic. It must never resemble a real group.

### The twist rule

Every world ends with a discovery that partly proves Tim wrong. He always reads it as confirmation: "That's *exactly* what they want you to think!" Example: on the Moon Tim sees the flat Earth under a dome, then finds out the Moon is a film set. His conclusion: "They put the flat Earth in the fake backdrop too. Double bluff!"

### Four acts

| Act | Worlds | Theme | Tim's goal | End-of-act reveal |
| --- | --- | --- | --- | --- |
| I – The Awakening | 1–5 | Escape and first evidence | Reach the Moon to see the Earth from above | The Moon is a set inside Area 51, and the Globe Society is real |
| II – Beneath the Surface | 6–10 | Seas, depths, the underground | Rebuild the Edge Map, torn into pieces | The disc has an ice wall and a dome; opening it takes a remote split into 3 fragments |
| III – Eyes in the Sky | 11–15 | The systems that control the sky | Recover the 3 fragments and the activation code | The Grand Geodesist "has known Tim all his life" |
| IV – The Truth | 16–20 | The top of the Society | Reach the Edge and climb the Dome | The Grand Geodesist is Mom |
| Secret | 21 | Outside the game | Follow the glitch in the sky | Tim lives in a video game |

### The Hollow Flat Earth

In Act II Tim learns the disc is also hollow: "It's flat *and* hollow. Like a pita pocket!" The running joke ties two incompatible conspiracies together.

## Characters

The cast rests on four figures: Tim, his mom, the mysterious user Insider404, and Agent Bowles, a rival who becomes an ally. Each one carries clues for one of the two endings.

### Tim (hero)

- **Look:** the tinfoil hat and the spirit level from the original drawing. A hoodie that says "WAKE UP!", slippers, a backpack full of photocopies.
- **Personality:** enthusiastic, paranoid, brave by accident, never mean. He believes everything except the obvious.
- **Catchphrases:** "Coincidence? I think not." · "Do your own research!" · "That's exactly what they want you to think." · "I knew it!" (said when he didn't).
- **Arc:** he sets out to prove he's right and ends up actually leaving home, the one thing nobody thought he could do.

### Mom (Doreen)

- **Apparent role:** an anxious mom who calls at the worst moments: "Timmy, did you eat?" Her calls are short scenes at the start and end of each world.
- **Real role:** she is the Grand Geodesist (revealed in world 20).
- **Clues planted through the game:**
  - she plays in a bowling league, and the Society's symbol is a bowling ball;
  - she's the only one who calls him "Timmy", until a boss does it in world 15;
  - her lasagna turns up in the fridges of secret labs and bases;
  - she calls right after every boss, before Tim has told her anything;
  - the thermos of tea she gave him is the only thing that keeps him warm at the Ice Wall.

### Insider404

- **Apparent role:** an anonymous forum user who guides Tim with cryptic posts.
- **Gameplay role:** the hint system. Tim reads the forum on his phone or the hub computer; posts give hints, secrets and lore.
- **Real role:** the game's Developer (revealed in world 21). The "404" is the first clue. In the normal ending Mom says: "That's not me. I thought it was you."

### Special Agent Bowles

- **Role:** a Globe Society agent in black who chases Tim through the whole game. Rigid, bureaucratic, unlucky.
- **Encounters:** boss in world 1, chase in world 4, boss in world 10, boss in world 17.
- **Arc:** after world 17 the Society fires him in a "restructuring". He switches sides and hands Tim the pass for the Ice Wall.

### Crumbs (Mom's cat)

- Follows Tim and hides somewhere in every world. Finding her gives a bonus piece of Evidence.
- Her collar holds a tiny camera: that's how Mom always knows where Tim is.

### Supporting cast

- **The Keepers:** the 20 bosses, described world by world.
- **Madame Orbit:** the Society's second in command and boss of world 15. A red herring: players will take her for the Grand Geodesist.
- **Dr. Scales:** reptilian scientist, boss of world 2. Returns in the crossover levels.
- **The Woke Ones:** other conspiracy theorists Tim meets along the way, who give side challenges. Each has a different theory and contradicts the others.

## Core mechanics

Tim has a classic platformer moveset, built for touch, plus two tools that grow with the story: the spirit level (puzzle tool and weapon) and the tinfoil hat (health and powers). On mobile, no action needs more than two thumbs at once.

### Movement

| Action | Description | Technical notes |
| --- | --- | --- |
| Run | Fast acceleration, short braking | Top speed in about 0.2 s |
| Jump | Hold for height. Press again in midair for one extra jump from world 1 onward. Landing restores it. Vehicle hops are separate. | Coyote time 0.1 s, jump buffer 0.1 s (generous on touch) |
| Roll | Hold Down / Roll and steer at running speed. Tim tucks into a ball to fit under furniture. | Release on the ground for the full height of a double jump. Wait for headroom under obstacles. This uses the air jump. |
| Wall jump | Unlocked in world 2 | Automatic wall grab when Tim touches a wall in the air |
| Truth Slam | Swipe down in the air (ground pound) | Breaks crates, presses switches, stuns |
| Climb | On nets, ladders and marked walls | Automatic when Tim touches them |
| Swim | World 7 and some later sections | Uses oxygen (see spirit level) |

### Combat

Tim doesn't kill anyone. Defeated enemies get "woken up": they look around, confused, put on a tinfoil hat and walk off. This sets the tone and keeps the game suitable for a wide audience.

- **Stomp:** stuns or wakes up basic enemies.
- **Level Swing:** close-range attack, a 3-hit combo.
- **Truth Slam:** hits from above; required against enemies with a front shield.
- **Connect the Dots:** available when the Paranoia meter is full. Time slows for 4 seconds and red strings link nearby enemies; tapping one hits them all in a chain.

### The spirit level

The level gains functions as the story goes on. On mobile its abilities share one context button, which does the right thing based on what's nearby.

| Ability | World | Effect |
| --- | --- | --- |
| Level It | 1 | Aimed at a tilted platform, makes it flat for 5 seconds. The bubble in the middle shows it's active |
| Measure | 1 | Reveals "non-flat" surfaces: secret passages, crooked paintings that hide doors |
| Air Bubble | 7 | The bubble becomes an oxygen supply underwater and refills at geysers |
| Laser Level | 9 | Projects a perfectly horizontal beam that powers crystals and switches |
| Ice Pick | 19 | Sticks into ice for climbing |

Key synergy: the Society's bowling balls roll down slopes, and leveling the slope stops them.

### The tinfoil hat

**HUD.** Show foil as a silver roll with an unfurled sheet and a localized currency label. Distinguish the hat layers, collected evidence and Paranoia charge from the currency.

**Health.** The hat has 3 layers of foil. Each hit removes one; when they run out, Tim goes back to the last checkpoint. Big foil rolls restore a layer. The shop sells up to 3 extra layers, for a maximum of 6.

**Hat powers:**

| Power | World | Effect |
| --- | --- | --- |
| Reflector | 2 | A parry that bounces lasers and mind-control rays back |
| Lizard Lens | 2 | Shows disguised enemies and invisible platforms. Drains the Clarity meter |
| Antenna Copter | 5 | Glide (hold jump in the air) |
| Satellite Dish | 11 | Intercepts signals and lets Tim pilot enemy drones for a short time |

### Meters and resources

- **Paranoia:** fills by collecting foil and defeating enemies; spent on Connect the Dots.
- **Clarity:** powers the Lizard Lens and refills on its own when the lens is off.
- **Oxygen and Warmth:** meters that appear only in worlds 7 and 19.

### Death and checkpoints

Each death sends Tim back to the last checkpoint, a hand-written "WAKE UP!" sign, and costs one of his forum accounts (lives). The forum shows "User banned" and Tim comes back as Tim_2, Tim_3 and so on. Restart takes under a second. Accounts, revives and waiting times are covered in Monetization.

### Camera

- **Side-scrolling 2.5D:** short, clearly framed passages inside a primarily 3D course. Ease the player onto the jumping plane before a precision obstacle.
- **Toward the camera:** escapes and chases in runner style.
- **3D exploration:** give players room to explore on foot. Use camera-relative movement, free orbit with pitch limits, and a smooth return to side view. Drag in the right-hand look area, use the right stick, Q/E or drag with the right mouse button. Keep the main route playable without rotating.
- **Flat Reveal:** a story transition in which a 3D place turns out to be a cardboard set and the camera rotates until it looks flat.
- **Top-down:** only in some sequences, like the crop circles in world 13.

### Vehicles

| Vehicle | World | Use |
| --- | --- | --- |
| "The Truth" (Tim's station wagon, covered in antennas) | 1 | Runner-style escape from town |
| Stolen cargo plane | 5 | Take-off and flying sections |
| Inflatable boat | 10 | Free sailing |
| Hacked pigeon drone | 11 | Short flying stretches |
| Combine harvester | 13 | Drawing crop circles |
| Jousting horse | 18 | Runner-style joust |
| Sled | 19 | Runner-style descent |

### Controls

| Action | Touch (landscape) | Gamepad | PC (later) |
| --- | --- | --- | --- |
| Move | Left and right buttons, left thumb | Left stick | A/D |
| Jump and glide | Big jump button, right thumb (hold = higher, hold in air = glide) | A | Space |
| Context action (Level It, Measure, Laser, Level Swing) | Action button, right thumb | X / Y | J / K |
| Reflector or Satellite Dish | Small button above the action button | RB | L |
| Lizard Lens | Toggle in the top-right corner | LB | Q |
| Slide and Truth Slam | Swipe down | B | S / Shift |
| Connect the Dots | Tap the full Paranoia meter | LT + RT | E |

Touch buttons are large, semi-transparent and movable in the settings. An alternative "assist" layout with auto-run is worth prototyping, but it isn't the default because it removes much of the precision the game sells.

## Mobile level design

Every level takes about 5 minutes on a first clear and is split by 3 checkpoints into 4 segments, so a death never costs more than a minute or two of play. The PC/console version keeps each level and adds extension segments.

### Level anatomy (mobile)

| Element | Standard level | Boss level |
| --- | --- | --- |
| Typical first clear, deaths included | 5–7 min | 4–6 min |
| Target time (skilled player) | 3–4 min | 2–3 min |
| Length | 25–40 screen widths, in 4 segments | A short approach segment, then an arena with 3 phases |
| Checkpoints | 3, one between each segment | 1 before the arena, then 1 per phase |
| Evidence | 3: one on the main path, two on side routes | 0 |
| Classified File | 1, behind a hard optional challenge | 1, for a no-hit clear |
| Gold time | Par time for the time-trial medal | Par time |

### The four segments: kishōtenketsu

Every level follows kishōtenketsu, the four-part structure from Chinese and Japanese poetry that Koichi Hayashida used to teach a new mechanic in each level of Super Mario 3D Land ([Wikipedia](https://en.wikipedia.org/wiki/Koichi_Hayashida), [Game Developer](https://gamedeveloper.com/design/lessons-from-suzy-cube-level-design-breakdown)). It fits this game well: 3D Land was Nintendo's answer to short handheld sessions that still had to be memorable ([Nintendo Life](https://www.nintendolife.com/news/2012/04/super_mario_3d_land_director_shares_level_design_inspirations)). Each level is built around one mechanic, which the four segments introduce, develop, twist and conclude.

| Segment | Kishōtenketsu | What happens | Example: 3-3 Fondue Sea (rising melted cheese) |
| --- | --- | --- | --- |
| 1 | **Ki** – introduction | The mechanic appears in a safe space; experimenting costs nothing | The cheese rises slowly past wide ledges |
| 2 | **Shō** – development | The mechanic combines with enemies and hazards; difficulty grows | Moon Mice nibble the ledges while the cheese rises faster |
| 3 | **Ten** – twist | The mechanic is used in an unexpected way. The special section (runner, vehicle, chase, Flat Reveal) lives here | The fondue cools and hardens: the sea Tim was fleeing becomes the floor, and he runs across it toward the camera while it cracks |
| 4 | **Ketsu** – conclusion | A short finale that combines what came before at a calmer pace, then the exit | A last climb with rising cheese and mice together, ending at the exit |

### Kishōtenketsu rules

- **One mechanic per level.** If a level needs two new ideas, it becomes two levels.
- **The twist is shown before it's dangerous.** Ten opens with a safe beat that reveals the new use, so the surprise never feels like a cheap death.
- **Ketsu is shorter and easier than Ten.** The level ends on a high, not on a frustration spike. Deaths concentrate in Shō and Ten, which is where the lives economy is tuned.
- **Checkpoints sit on the boundaries:** Ki | Shō, Shō | Ten, Ten | Ketsu.
- **PC/console extensions go inside Shō or Ten,** never after Ketsu, so the four-beat shape survives.
- **The same shape scales up to worlds.** Level 1 is the world's Ki, level 2 its Shō, levels 3–4 its Ten (the special level and the reveal), and the boss in level 5 its Ketsu, testing everything the world taught.

### Built for interruptions

- The game saves automatically at every checkpoint. If the app closes (a call, a notification, a dead battery), the level resumes from the last checkpoint.
- Pausing is instant and available everywhere, including during boss fights.
- Restarting from a checkpoint takes under a second.

### Three goals per level

1. **Clear:** reach the exit.
2. **Collect:** find the 3 Evidence. Needed for act gates and the conspiracy board.
3. **Master:** get the Classified File and the gold time.

### Difficulty: demanding, not punishing

The game should never be easy, but deaths must always feel like the player's fault, never the game's. Deaths are also what drives the lives economy and ad views (see Monetization), so they're tuned with targets, not by instinct.

| Stage | Average deaths per level on a first clear (target) | Optional goals |
| --- | --- | --- |
| Act I | 1–3 | Gentle |
| Acts II–III | 3–6 | Real challenge |
| Act IV | 5–10 | Demanding |
| World 21 and [REDACTED] | 10+ | Built for skilled players |

Every level logs attempts, deaths by position and quits. A level whose deaths spike well above its neighbors gets fixed: an unfair spot drives players away, not toward ads.

### Mobile readability rules

- On foot, neutral input must not initiate movement. When enabled, landing assistance can trim a near miss on the descent toward a walkable surface in the requested direction. Release cancels the correction. Keep joystick drags separate from slide gestures.

- The camera is zoomed so Tim fills about 1/10 of screen height, and hazards are big and high-contrast.
- No jumps that need pixel precision: platforms have generous edges and the jump buffer forgives late taps.
- Every enemy telegraphs attacks for at least 0.4 s.
- No text during action; dialogue happens before and after levels or at checkpoints.
- The touch buttons never cover a hazard: level layouts keep the bottom corners clear.
- Fully playable offline, with a cloud save. Ads are simply skipped when there's no connection (see Monetization).

### Expanding levels for PC and console

The PC/console version is a premium release with no ads and no lives. Each level keeps its mobile segments and adds one or two extension segments built in the same tileset.

| Aspect | Mobile | PC / console |
| --- | --- | --- |
| Level length | About 5 min, 4 segments | 8–12 min, 5–6 segments |
| Extension segments | None | 1–2 per level: extra platforming, a secret room, a combat challenge |
| Checkpoints | 3 per level | 4–5 per level |
| Moveset | Simplified context button | Full moveset on separate buttons, combos, earlier wall jump |
| Bosses | 3 phases | 4 phases (one extra phase per boss) |
| Hub | Small, menu-based | Fully explorable 3D storage unit |
| Lives and ads | Lives, rewarded ads, ad-free purchase | None: one-off price, unlimited retries |

In the level data each segment carries platform tags (see Production notes), so the same files build both versions. Extensions are designed after the mobile launch, using the mobile analytics to see which levels players loved and which mechanics deserve more room.

## Progression, collectibles and economy

Evidence moves the story forward, Classified Files unlock the true ending, and foil is the in-game currency, earned only by playing. Everything comes together on the conspiracy board in the hub.

### Collectibles

| Item | How many | Where | Used for |
| --- | --- | --- | --- |
| Evidence (blurry photos, documents) | 3 per level, 300 in total | One on the main path, two off it | Unlocks the next acts and fills the board |
| Classified File | 1 per level, 100 in total | Hard optional challenges | 80 needed for world 21 (the true ending) |
| Red-String Clue | 1 per world, 20 in total | Usually in level 3 or 4 | Linked on the board to open crossover levels |
| Foil rolls | 250–400 per level | Everywhere | Currency for the shop, charges the Paranoia meter |
| Mom's Recipe Cards | 1 per world, 20 in total | Hidden fridges and kitchens | Lore; the notes in the margins foreshadow the world 20 twist |
| Crumbs the cat | 1 per world | Hidden in the scenery | Bonus Evidence and a gag |

### Act gates

Each new act needs a minimum amount of Evidence. It's a soft gate: a normal player gets there without hunting. Players who fall short can replay levels, or use the Evidence Detector (see Monetization).

| Act | Evidence required |
| --- | --- |
| II | 30 of 75 available |
| III | 80 of 150 |
| IV | 140 of 225 |

### The hub: Tim's storage unit

Unlocks at the end of world 1 and fills up with junk as the game goes on. On mobile it's a single screen with tappable objects; on PC/console it's fully explorable.

- **Conspiracy board:** the game's map. Each world is a pinned photo and each level a pin. Clearing levels adds red strings; dragging a string between two Red-String Clues opens a crossover level. Empty pins with a "?" are future expansions.
- **Workbench:** the foil shop.
- **Computer:** the forum, with hints from Insider404, achievements, leaderboards and the death counter ("banned users").
- **Couch and TV:** replay cutscenes and watch unlocked VHS "documentaries".
- **Closet:** hat and outfit skins.
- **Garage:** time trials and extra modes.

### Foil shop (workbench)

| Item | Cost in foil | Effect |
| --- | --- | --- |
| 4th hat layer | 500 | One more health point |
| 5th layer | 1,500 | One more health point |
| 6th layer | 4,000 | One more health point |
| Fridge Magnet | 800 | Pulls in nearby foil |
| Evidence Compass | 1,200 | Vibrates when Evidence is near |
| Pendulum | 2,000 | Points toward the level's Classified File |
| Clarity+ | 1,000 | The Lizard Lens drains 30% slower |
| Cosmetic hats | 300–3,000 | Looks only |

Costs assume about 300 foil collected per 5-minute level, around 30,000 over the story; prices will be scaled in playtesting. Foil can't be bought: the only purchase in the game is the ad-free version.

### Difficulty curve

- **Act I:** introductory, forgiving.
- **Acts II and III:** two mechanics combined per level.
- **Act IV:** all mechanics combined.
- **World 21 and [REDACTED] levels:** for players who want a real challenge.
- Main-path Evidence is always on the safe route; Classified Files need skill or exploration.

## Monetization

Ads are the main revenue source, and the only in-app purchase is the ad-free version. Everything else, such as reviving after a death or getting lives back, costs either an ad or some waiting time. Since the difficulty is demanding but fair, an ad is a way to save time, not a toll.

### Lives: Tim's forum accounts

Lives are themed as Tim's forum accounts.

- Tim has **5 accounts**. Each death bans one: the forum shows "User banned" and Tim respawns at the last checkpoint as Tim_2, Tim_3 and so on.
- **Second Opinion:** at the moment of death the player can watch an ad to revive on the spot with a full hat, without losing an account. Up to 3 per level.
- **All accounts banned:** the level stays paused at the last checkpoint. The player can watch an ad to create a new account (+1 life) or wait for the ban to expire: one account comes back every 20 minutes, a full refill takes 100 minutes.
- Starting, quitting or restarting a level costs nothing; only deaths do.
- On [REDACTED] levels Second Opinion is off, so clearing them still means something.

All numbers are starting values, held in remote config and tuned with live data.

### Rewarded ads

| Ad | When it's offered | What the player gets | Free alternative |
| --- | --- | --- | --- |
| Second Opinion | At the moment of death | Revive on the spot, no account lost | Lose an account, restart from the checkpoint |
| New Account | When all accounts are banned | +1 account | Wait 20 minutes per account |
| Double Foil | End of level | Doubles the foil earned | Play more levels |
| Insider Tip | From the pause menu | Insider404 shows the route to the level's hidden Evidence for one attempt | Explore, or buy the Evidence Compass with foil |
| Evidence Detector | On the act gate screen | Highlights all Evidence in one level | Replay and explore |

Without an internet connection ads can't load: the buttons that need one are hidden and the game falls back to the waiting timer.

### Interstitial ads

- Never in the first 10 levels.
- Only after a cleared level, never after a death or a quit.
- At most one every 3 levels and every 5 minutes.
- No banner ads during play.

### The ad-free version (the only purchase)

- One-time purchase, around $5.99–$7.99 (to test in soft launch).
- Removes interstitial ads.
- Every "watch an ad" button becomes a free tap, with the same limits per level.
- When all accounts are banned, one tap restores them all: no waiting.
- Restorable on every device of the same store account.
- Offered in the settings, at the end of world 2, and as a third option on the out-of-lives screen. Never with countdowns or pressure.

### Everything else is earned

Hats, outfits and foil items are earned by playing, with foil and achievements. No cosmetics for sale, no season pass, no premium currency, no loot boxes.

### Lives and difficulty

Lives turn deaths into ad views, so the death targets in Mobile level design are also economy targets. As a starting point:

| Stage | How often a player should run out of accounts |
| --- | --- |
| Act I | Rarely |
| Acts II–III | About once per long session |
| Act IV, world 21, [REDACTED] | Often, for players who push the optional goals |

If players run out of accounts much more often than this, the fix is in the levels, not in the lives count.

### Rules that stay

- No fake urgency (countdown offers that reset) and no guilt-tripping buttons. A "No thanks, I'll stay a sheeple" button would be funny, but it's exactly the kind of dark pattern regulators are targeting.
- Waiting timers are shown honestly. Debug builds have a session-only board switch to bypass account waiting and consumption. It preserves the refill deadline and progression gates. A notification when accounts are back is sent only to players who opt in.

### Regulation to check

- **Brazil:** Law 15.211, in force since March 2026, bans loot boxes in games aimed at or likely to be accessed by minors ([Digital Policy Alert](https://digitalpolicyalert.org/event/33580-bill-on-protection-of-children-and-adolescents-in-digital-environments-including-obligations-for-electronic-games-law-no-15211-enters-into-force)). The game has none.
- **European Union:** the Digital Fairness Act proposal of November 2026 covers paid virtual currencies, loot boxes, pay-to-win and pay-to-progress, and a blacklist of dark patterns ([Gaming.net](https://www.gaming.net/european-commission-proposes-loot-box-and-virtual-currency-rules/), [Pinsent Masons](https://www.pinsentmasons.com/out-law/analysis/digital-fairness-act-proposal-puts-video-game-monetisation-models-in-focus)). This game sells no currency and no loot boxes. The point to check when the text is final is the lives timer combined with a purchase that removes it, if the game counts as aimed at minors. Both free paths (ads and waiting) always stay available.
- **Children:** the target is 13+. A younger audience brings stricter rules on ads on both app stores; check the Google Play Families policy and Apple's Kids rules before deciding the age rating.

### Why this model

- One product to sell, simple to build and explain.
- It ports cleanly: the PC/console version is essentially the ad-free version with expanded levels.
- The trade-off: revenue depends mostly on ad volume, since only 1–3% of daily players typically buy anything in mobile games ([Unity](https://unity.com/en/blog/iap-to-hybrid-monetization)). Retention is what makes the model work.

### What to measure

- Retention on day 1, 7 and 30.
- Rewarded ads watched per daily player, split by type (Second Opinion, New Account, and so on).
- How often players run out of accounts, and whether they then watch an ad, wait, buy or quit.
- Share of players who buy the ad-free version, and when.
- For each level: clear rate, deaths by position, quit rate.

Plan a soft launch in a few English-speaking countries to set real targets before the global launch.

## Bestiary: recurring enemies

Thirteen recurring enemies appear throughout the game and change costume to match each world (for example, the agent in black wears a diving suit in Atlantis). Each world then adds 3–5 enemies of its own, specified in that world's file (see Worlds).

| Enemy | Look | Behavior | How to beat it | First appears |
| --- | --- | --- | --- | --- |
| Agent in Black | Dark suit, sunglasses, earpiece | Patrols with a flashlight cone; chases Tim when he's spotted | Stomp or Level Swing | World 1 |
| Flash Agent | Same, with a camera flash | A flash that reverses controls for 3 seconds | Approach from behind, or bounce the flash with the Reflector | World 1 (boss), then world 4 |
| Sheeple | Hypnotized citizen with a sheep's head | Walks in herds; doesn't hurt, but pushes and blocks the way | A Truth Slam wakes it up, and once awake it can be used as a platform | World 1 |
| Globe Ball | Bowling ball with the Society's face | Rolls down slopes, bounces off walls | Stops when the slope is leveled; avoid by jumping | World 1 |
| Lab-Coat Lizard | Scientist with a tail sticking out of the coat | Lobs test tubes; can disguise itself as a human | Spotted with the Lizard Lens; beaten with a stomp or the level | World 2 |
| Scaled Guard | Armored reptilian with a riot shield | Blocks frontal hits and charges | Truth Slam, or hit from behind | World 2 |
| Surveillance Camera | Camera on a rotating arm | Sweeps a vision cone; if it sees Tim, the alarm brings agents | Avoid; the Lizard Lens shows its cone | World 2 |
| Mind-Control Mast | Small pulsing antenna | Fires a mind-control ray that removes a hat layer | Bounce the ray back with the Reflector to destroy it | World 2 |
| Propaganda Speaker | Loudspeaker on a pole | Sound waves ("Round is reassuring") that push Tim back | Turn it off by hitting the switch at its base | World 3 |
| Know-It-All | Thick glasses, arms full of encyclopedias | Throws encyclopedia pages that hang in the air for 2 seconds | The pages are temporary platforms: an enemy to exploit | World 4 |
| Pigeon Drone | Pigeon with propellers and a red LED | Wavy flight, then a dive | Stomp; can be piloted with the Satellite Dish | World 5 (cameo), world 11 (lead) |
| Hooded Acolyte | Hooded robe and ritual torch | Fixed routes; ignores Tim while he walks, notices him when he runs | Stealth, or hit from behind | World 16 (light version in world 9) |
| Special Agent Bowles | A bigger agent in black with a crooked tie | Recurring mini-boss who chases Tim | See worlds 1, 4, 10 and 17 | World 1 |

### Shared rules

- Woken-up enemies don't come back. They leave confused, wearing a tinfoil hat.
- Every enemy has a readable warning animation before attacking (at least 0.4 s, see Mobile level design).
- Recurring enemies reuse the same base model; each world only changes a costume or an accessory. This keeps asset costs under control.

## Worlds

Every world has its own file in `worlds/`, with its mechanics, enemies, levels (segment by segment), boss and a data skeleton. This table is the index.

| # | World | Act | Conspiracy | New mechanic | Keeper (boss) | File |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Home Sweet Home | I | The router is spying | Level It, Measure, light stealth | Special Agent Bowles | [w01](worlds/w01-home-sweet-home.md) |
| 2 | Secret Lab Z-7 | I | Reptilian scientists | Reflector, Lizard Lens, wall jump | Dr. Scales | [w02](worlds/w02-secret-lab-z7.md) |
| 3 | The Moon (Made of Cheese) | I | Cheese Moon, faked landing | Low gravity, Flat Reveal | The Director | [w03](worlds/w03-the-moon.md) |
| 4 | Area 51 | I | Hidden aliens | Tractor beams, zero gravity, form keys | The Grey Manager | [w04](worlds/w04-area-51.md) |
| 5 | Chemtrails | I | Planes spray chemicals | Antenna Copter, colored trails | Captain Cirrus | [w05](worlds/w05-chemtrails.md) |
| 6 | The Bermuda Triangle | II | Vanishing ships | Spiral gravity, time bubbles | Admiral Compass | [w06](worlds/w06-bermuda-triangle.md) |
| 7 | Atlantis | II | Sunken super-civilization | Swimming, Air Bubble, currents | King Atlas XXIII | [w07](worlds/w07-atlantis.md) |
| 8 | Hollow Earth | II | A world under the crust | Flipped and radial gravity | T-Rex 3000 | [w08](worlds/w08-hollow-earth.md) |
| 9 | Alien Pyramids | II | Pyramids as power plants | Laser Level, mirrors | The Mechanical Sphinx | [w09](worlds/w09-alien-pyramids.md) |
| 10 | Finland Doesn't Exist | II | Finland is just sea | Boat sailing, flat cardboard enemies | Special Agent Bowles | [w10](worlds/w10-finland-doesnt-exist.md) |
| 11 | Birds Are Drones | III | Birds are surveillance drones | Satellite Dish, rail grinding | Mother Pigeon | [w11](worlds/w11-birds-are-drones.md) |
| 12 | Weather Control | III | Manipulated weather | Weather panel | The Weatherman | [w12](worlds/w12-weather-control.md) |
| 13 | Crop Circles | III | Alien messages in fields | Combine harvester, cow platforms | The Alien Combine | [w13](worlds/w13-crop-circles.md) |
| 14 | The Sun Is a Spotlight | III | The sun is a spotlight | Solid shadows | Master Watt | [w14](worlds/w14-sun-is-a-spotlight.md) |
| 15 | Nibiru | III | A hidden planet | Spherical gravity, beat platforms | Madame Orbit | [w15](worlds/w15-nibiru.md) |
| 16 | The Lodge | IV | A secret society | The Eye, disguise, handshakes | The Grand Master | [w16](worlds/w16-the-lodge.md) |
| 17 | The Archive | IV | Memory-wiping agents | Memory wipes, pneumatic tubes | Special Agent Bowles | [w17](worlds/w17-the-archive.md) |
| 18 | The Made-Up Middle Ages | IV | 300 invented years | The Calendar (two eras) | The Chancellor of Calendars | [w18](worlds/w18-made-up-middle-ages.md) |
| 19 | The Ice Wall | IV | A guarded wall of ice | Warmth, Ice Pick, blizzards | General Waddle | [w19](worlds/w19-ice-wall.md) |
| 20 | The Dome | IV | The disc under a dome | Dome climbing, the remote | The Grand Geodesist | [w20](worlds/w20-the-dome.md) |
| 21 | Source Code (secret) | — | It's all a simulation | Glitches, loading, debug console | The Developer | [w21](worlds/w21-source-code.md) |

### How world files relate to this file

- **This file owns the systems:** moveset, combat, hat and spirit level, level anatomy and kishōtenketsu rules, lives and ads, collectibles, recurring enemies, tone.
- **Each world file owns its content:** its mechanics' specs, world enemies, the four segments of each level, the boss, the story beats of that world.
- A world file never changes a global rule. If a world needs an exception, the exception is written in the world file and flagged as such.

## Endings

The game has two endings in sequence. The first, "Mom", closes the story after world 20. The second, "Source Code", is the secret world 21 and reveals that Tim lives in a video game. The second doesn't cancel the first: it adds one last layer, and it's the doorway to the expansions.

### Ending A – Mom (after world 20)

**The scene.** Mom takes off her helmet: "Timmy, I've been trying to get you out of the house for thirty years." She explains that being Grand Geodesist runs in the family: Grandma held the title before her. When Insider404 warned Tim, she seized the moment. She let the Keepers test him, because for the first time her son was really leaving the basement.

**Key exchange.**

- Tim: "So Insider404 was you?"
- Mom: "That's not me. I thought it was you."

**Resolution.** Tim opens the Dome with the remote. Outside there's a real starry sky, and he's speechless. Mom offers him the title of Grand Geodesist; he turns it down, but takes the lasagna. Final scene: Tim in his first studio apartment, furnished with the conspiracy board, looking at the stars from the window.

**Post-credits scene.** A pixel flickers in the sky. A new forum post from Insider404: "Good job, Tim. But the truth is bigger than this. Find the Files."

**Where the Mom clues are.**

| Clue | Where |
| --- | --- |
| Society symbol is a bowling ball; Mom bowls | Whole game; the note in world 11 |
| Mom's lasagna in secret bases | Worlds 2, 4, 16 |
| Calls right after bosses, before Tim says anything | Whole game |
| "Timmy" said by Madame Orbit | World 15 |
| The thermos of tea that saves Tim from the cold | World 19 |
| Crumbs's camera collar | Whole game |
| Margin notes on Mom's Recipe Cards | Collectibles |
| The giant drawing in the wheat field | World 13 |

### Ending B – Source Code (world 21)

- **Unlock:** Ending A completed and at least 80 of 100 Classified Files.
- **Access:** through the flickering pixel in the Dome's sky, reached from the conspiracy board in the hub.
- **Reveal:** Insider404 was the Developer all along. Tim breaks the fourth wall; the Developer promises more conspiracies "in the next patch".
- **Rewards:** credits with bloopers and errors, the Developer's Cap (skin), and Woke Mode.

Levels, mechanics, enemies and the boss are specified in [worlds/w21-source-code.md](worlds/w21-source-code.md).

## Post-game and endgame

After the endings the game offers about 35 more levels at launch and three replay modes, almost all built from existing assets. On mobile the daily challenge is also the main reason to open the game every day.

### Crossover levels (Red-String Links)

On the board, the player drags a red string between the Red-String Clues of two different worlds. Each valid link opens a level that mixes the two worlds' settings and mechanics. 10 are enough at launch; the rest arrive with updates.

| Link | Level | Idea |
| --- | --- | --- |
| World 2 + World 3 | Lizards on the Moon | Low gravity and the Lizard Lens: Dr. Scales has opened a lunar lab |
| World 5 + World 7 | Chemical Rain over Atlantis | Colored trails fall into the sea and change the currents |
| World 4 + World 9 | Pyramid Construction Site | Alien clerks building pyramids with forms |
| World 11 + World 18 | Drone Falconry | Pigeon drones in a castle that switches years |
| World 10 + World 19 | The Plywood Pole | Fake ice that collapses |
| World 12 + World 13 | Hail on the Wheat | The weather changes the fields while Tim drives the harvester |
| World 8 + World 14 | Two Suns | Radial gravity meets solid shadows |
| World 6 + World 17 | The Bureaucratic Triangle | Time anomalies between filing cabinets |
| World 15 + World 16 | The Lodge Ball | Stealth to the beat |
| World 1 + World 20 | Home Under the Dome | Mom's basement, but huge and packed with every enemy |

### [REDACTED] levels

- One per world (20 in total), unlocked after Ending A.
- Very hard remix versions of each world.
- Black redaction bars cover parts of the screen and move around: a visual hazard and, in places, platforms.
- No paid help of any kind. Clearing all of them unlocks the Gold Foil Hat.

### Woke Mode (New Game+)

- Unlocks after world 21.
- Tim starts with every ability; enemies hit harder.
- The world is mirrored.
- Disguised reptilians mix with the extras in normal levels, and Gold Files are a new collectible (one per world).

### Daily Conspiracy and leaderboards

- **Daily Conspiracy:** one level a day with a rotating modifier (for example, low gravity in the Archive). Small foil reward, a global leaderboard, a streak counter. Available from launch.
- **Time trials:** for every level, with a ghost of the best run and bronze, silver and gold medals.
- **Leaderboards:** through Game Center and Google Play Games, per level and for the full run.

### Achievements (examples)

- "Do Your Own Research": find every piece of Evidence in a world.
- "Banned 100 Times": die 100 times.
- "Sheeple Shepherd": wake up 500 Sheeple.
- "Mama's Boy": answer every call from Mom.
- "Flat Out": use Level It 1,000 times.
- "Game Over?": finish world 21.

### Launch content

| Type | Levels |
| --- | --- |
| Story (worlds 1–20) | 100 |
| World 21 | 5 |
| Crossover levels | 10 at launch, 20 in total |
| [REDACTED] levels | 20 |
| **Total at launch** | **135**, plus the Daily Conspiracy |

## Expansions and live ops

The game grows in "Case Files": each one adds 5 worlds and 25 levels, plus their [REDACTED] and crossover levels. In the story, each Case File is a "patch" the Developer writes after world 21, so the main plot stays closed but can keep going. On mobile, Case Files are free updates: they bring players back, and returning players watch ads. Players who bought the ad-free version get them too.

### What a Case File contains

- 5 worlds × 5 levels, with the same kishōtenketsu structure as the main worlds, at world and level scale.
- 5 [REDACTED] levels and at least 5 new crossover links with existing worlds.
- New pins on the board: the "?" pins turn into photos.
- One new power or function for the spirit level or the hat.
- New cosmetics to earn with foil and achievements.

### Proposed Case Files

| Case File | Worlds | New ability |
| --- | --- | --- |
| 2 – Gravity Is a Lie | Gravity Is a Lie (the disc is accelerating upward), Bigfoot's Forest, The Lake Monster (it's a submarine), Australia Doesn't Exist, Clouds Are Holograms | Gravity Level: flips gravity for a single object |
| 3 – The Museum | Plaster Dinosaurs, The Spy Cat, The Stone Circle (built as a film prop), Statue Island, The Wrong Memories (details change every time you look) | Camera Hat: snapshots that change the environment |

### Seasonal events

- **Christmas – "He Sees You When You're Sleeping":** Santa as a mass-surveillance system, with drone reindeer.
- **Halloween – "Everyone's in Costume":** a party where everyone is a disguised reptilian, or maybe nobody is.
- **Summer – "Round Beach":** a Society beach club with rolling beach balls.

Each event is a special level with a cosmetic reward earned by playing. Event cosmetics come back in later years, so there's no fear-of-missing-out pressure.

### Cadence

- A seasonal event three times a year.
- A Case File every 6–9 months, depending on what the first months of data show.
- New crossover levels between Case Files, to keep the board growing.

### PC/console

The PC/console version launches with the expanded levels of the main game (see Mobile level design). It has no ads and no lives, so Case Files arrive there as paid DLC.

### Community

A Discord with a "Tim's Forum" channel, where the community votes on the next conspiracy. The best posts can appear in the in-game forum.

## Tone, content and localization

The game makes fun of conspiracy theories and the people who believe them, with affection, and never targets real people or groups. English is the source language, and every name and joke is written to work in English first. These rules apply to anyone writing content, human or AI.

### Do

- Every conspiracy is true in the game, but more absurd and more bureaucratic than Tim imagines.
- Tim can be ridiculous but never mean. Players should love him.
- Enemies are "woken up", not killed. Cartoon violence only.
- Every reveal ends with Tim's reinterpretation.
- Use internet conspiracy slang that international players recognize: "sheeple", "wake up", "do your own research", "source?".

### Don't

- **Real people:** no politicians, business figures, directors or celebrities, not even as caricatures. The Director and the Developer are generic figures (the Developer is the author's self-portrait).
- **Trademarks and protected works:** no real logos, no recognizable elements from films or franchises, and no existing meme brands as names (for example, "Birds Aren't Real" is an existing satirical brand, so the world is called Birds Are Drones). Indiana Jones-style chases stay genre homages (a rolling ball), with no costumes, music or props from the original.
- **Conspiracies with real-world harm:** vaccines and health, real tragedies and attacks, elections and current politics, religions.
- **Stereotypes about real groups:** no "elites" or "bankers" controlling the world, no ethnic or religious conspiracies. That's why the Globe Society has an absurd symbol (the bowling ball) and the villains are reptilians, Spherists and office clerks.
- **Coded or loaded names:** no number codes linked to hate groups (such as 88) and no names with adult connotations ("Deep Throat"). Check every handle and username against this.
- **Real countries and places:** Finland and Area 51 are used for well-known, harmless memes; no real people are mocked. For every new real place, check whether the joke is on the conspiracy or on the locals: it must always be on the conspiracy.

### Tim's voice

- Short, exclamatory lines full of forum slang.
- Totally sure when he's wrong, full of doubt when he's right.
- Text-only dialogue in speech bubbles or forum posts, with short voice barks ("Huh?!", "I knew it!"). No full voice acting needed.

### Localization

- English is the master text; other languages translate from it, never from an earlier translation.
- Puns get a note for translators explaining the joke, so they can replace it with a local one (for example, the "pita pocket" line).
- Character and place names stay in English in every language, unless a translation is clearly funnier.
- UI leaves about 30% extra room for longer languages and works on small phone screens.
- Which languages come after English will be decided from soft-launch data.

## Production notes

The game is being built in Godot. To reach 100 five-minute levels as a solo developer with AI-generated assets, three things matter: levels described in data files, modular assets reused across the game, and a staged release that starts from a vertical slice and a soft launch.

### Levels as data

Worlds and levels are described in data files (YAML, JSON or Godot resources), not in code. The code implements each mechanic once; the files say which mechanics, enemies, collectibles and segments each level uses. Platform tags on segments let the same files build the mobile and the PC/console versions. Example:

```yaml
world:
  id: w03
  name: "The Moon (Made of Cheese)"
  act: 1
  mechanics_introduced: [low_gravity, cheese_tunnels, flat_reveal]
  tileset: moon_cheese
  enemies: [moon_mouse, extra_astronaut, boom_mic, stage_spotlight]
  boss: the_director
  levels:
    - id: w03_l3
      name: "Fondue Sea"
      world_role: ten         # ki | sho | ten | ketsu (role of the level in its world)
      type: standard          # standard | boss | boss_rush | hub
      mechanic: rising_cheese # one mechanic per level
      par_time_s: 210
      collectibles: { evidence: 3, classified_file: 1, red_string_clue: true }
      segments:               # a checkpoint sits between segments
        - { id: ki,     role: ki,        camera: side_2_5d,     platforms: [mobile, pc] }
        - { id: sho,    role: sho,       camera: side_2_5d,     platforms: [mobile, pc] }
        - { id: sho_x,  role: extension, camera: side_2_5d,     platforms: [pc] }  # inside Sho, never after Ketsu
        - { id: ten,    role: ten,       camera: toward_camera, platforms: [mobile, pc] }
        - { id: ketsu,  role: ketsu,     camera: side_2_5d,     platforms: [mobile, pc] }
      economy:
        second_opinion_max: 3   # rewarded revives per level
        foil_target: 300
```

### Fixed level structure

Every world and every level follows kishōtenketsu (see Mobile level design): at world scale, level 1 introduces the mechanic, level 2 develops it, levels 3–4 twist it and the boss concludes; at level scale, the four segments Ki, Shō, Ten and Ketsu do the same. The pattern cuts design work and makes the game predictable in the right way.

### Asset budget per world

- 1 modular tileset and 1 background (parallax layers).
- 3–5 world enemies, plus the recurring ones in a themed costume.
- 1 boss.
- 1 music theme with a boss variant.
- Storytelling through the forum and speech bubbles, so no expensive animated cutscenes.
- A mobile performance budget defined before production (draw calls, texture sizes, target frame rate on a mid-range phone).

### Art consistency with AI-generated assets

- A style sheet built from the original drawing of Tim: palette, outline thickness, proportions, materials. Every image or model request references it.
- One pipeline for 3D: Blender, then export to glTF, then import into Godot, with fixed naming, scale and pivot rules.
- Every new asset is checked next to Tim in-engine before it's accepted.

### Tech stack

- **Engine:** Godot (existing project), with Android and iOS export.
- **Ads:** rewarded and interstitial ads through an ad network with a maintained Godot plugin. Check which plugins support the project's Godot version and the target networks before committing.
- **Purchase:** one non-consumable product (the ad-free version) through Google Play Billing and Apple StoreKit, via their Godot plugins.
- **Analytics:** per-level events (start, death with position, out of accounts, ad watched, quit, clear) from the first build.
- **Remote config:** to tune lives, waiting times, ad frequency and difficulty without shipping an update.

### Milestones

1. **Vertical slice:** world 1 complete (5 levels of about 5 minutes), the basic hub and the Bowles boss, on a real phone. Validates touch controls, level length, tone and the asset pipeline.
2. **Closed test:** Act I (25 levels) with friends and testers, analytics switched on.
3. **Soft launch:** Acts I–II (50 levels) in a few English-speaking countries, with lives, ads and the ad-free purchase live. Sets retention and revenue targets.
4. **Global launch:** all 100 story levels, world 21, the post-game and the Daily Conspiracy.
5. **After launch:** seasonal events, Case Files, then the PC/console version with expanded levels.

### Working with several AIs

- **ChatGPT Astra 6.3** is the current main developer: it works on the Godot project, drives Blender and generates images.
- **Claude** worked on the Godot project earlier and maintains these design documents.
- The files in `docs/gdd/` are the single source of truth for design: this general file for systems and rules, one file per world for that world's content. Every AI works from the same text.
- The level data files are the source of truth for content. The document describes; the data decides.
- Every design change goes into the document first, then into the code, so the AIs don't drift apart.
- Give each AI one bounded task at a time (for example "implement the forum accounts system as described in 00-general.md, Monetization" or "build level 3-3 as specified in worlds/w03-the-moon.md") rather than open-ended sessions on the same code.

### Open questions

- Final title: is *Tinfoil Tim* the one?
- Starting values for lives: 5 accounts, 20 minutes per account, 3 Second Opinions per level?
- Price of the ad-free version.
- Age rating and target age, after checking the app store family policies.
- Soft-launch countries and timing.
- Are Roundsville, Doreen, Insider404 and Agent Bowles the right names?

### Sources

- [Unity – From IAP to hybrid monetization](https://unity.com/en/blog/iap-to-hybrid-monetization)
- [Digital Policy Alert – Brazil Law No. 15,211 enters into force](https://digitalpolicyalert.org/event/33580-bill-on-protection-of-children-and-adolescents-in-digital-environments-including-obligations-for-electronic-games-law-no-15211-enters-into-force)
- [Gaming.net – European Commission proposes loot box and virtual currency rules](https://www.gaming.net/european-commission-proposes-loot-box-and-virtual-currency-rules/)
- [Pinsent Masons – Digital Fairness Act proposal and video game monetisation](https://www.pinsentmasons.com/out-law/analysis/digital-fairness-act-proposal-puts-video-game-monetisation-models-in-focus)
- [Wikipedia – Koichi Hayashida](https://en.wikipedia.org/wiki/Koichi_Hayashida)
- [Game Developer – Lessons from Suzy Cube: Level Design Breakdown](https://gamedeveloper.com/design/lessons-from-suzy-cube-level-design-breakdown)
- [Nintendo Life – Super Mario 3D Land director shares level design inspirations](https://www.nintendolife.com/news/2012/04/super_mario_3d_land_director_shares_level_design_inspirations)
