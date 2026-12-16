# Tinfoil Tim — Design Documents

These files are the game design documents for *Tinfoil Tim*, a 2.5D mobile platformer built in Godot. They are written to be read by people and by coding agents (Codex, Claude Code).

## Files

| File | What it covers | Read it when |
| --- | --- | --- |
| [00-general.md](00-general.md) | Vision, story, characters, core mechanics, level design rules (kishōtenketsu), progression, monetization (lives, ads, ad-free purchase), recurring enemies, endings, post-game, expansions, tone, production | Always, before any task |
| [worlds/w01-home-sweet-home.md](worlds/w01-home-sweet-home.md) | World 1 | Working on world 1 |
| [worlds/w02-secret-lab-z7.md](worlds/w02-secret-lab-z7.md) | World 2 | Working on world 2 |
| [worlds/w03-the-moon.md](worlds/w03-the-moon.md) | World 3 | Working on world 3 |
| [worlds/w04-area-51.md](worlds/w04-area-51.md) | World 4 | Working on world 4 |
| [worlds/w05-chemtrails.md](worlds/w05-chemtrails.md) | World 5 | Working on world 5 |
| [worlds/w06-bermuda-triangle.md](worlds/w06-bermuda-triangle.md) | World 6 | Working on world 6 |
| [worlds/w07-atlantis.md](worlds/w07-atlantis.md) | World 7 | Working on world 7 |
| [worlds/w08-hollow-earth.md](worlds/w08-hollow-earth.md) | World 8 | Working on world 8 |
| [worlds/w09-alien-pyramids.md](worlds/w09-alien-pyramids.md) | World 9 | Working on world 9 |
| [worlds/w10-finland-doesnt-exist.md](worlds/w10-finland-doesnt-exist.md) | World 10 | Working on world 10 |
| [worlds/w11-birds-are-drones.md](worlds/w11-birds-are-drones.md) | World 11 | Working on world 11 |
| [worlds/w12-weather-control.md](worlds/w12-weather-control.md) | World 12 | Working on world 12 |
| [worlds/w13-crop-circles.md](worlds/w13-crop-circles.md) | World 13 | Working on world 13 |
| [worlds/w14-sun-is-a-spotlight.md](worlds/w14-sun-is-a-spotlight.md) | World 14 | Working on world 14 |
| [worlds/w15-nibiru.md](worlds/w15-nibiru.md) | World 15 | Working on world 15 |
| [worlds/w16-the-lodge.md](worlds/w16-the-lodge.md) | World 16 | Working on world 16 |
| [worlds/w17-the-archive.md](worlds/w17-the-archive.md) | World 17 | Working on world 17 |
| [worlds/w18-made-up-middle-ages.md](worlds/w18-made-up-middle-ages.md) | World 18 | Working on world 18 |
| [worlds/w19-ice-wall.md](worlds/w19-ice-wall.md) | World 19 | Working on world 19 |
| [worlds/w20-the-dome.md](worlds/w20-the-dome.md) | World 20 | Working on world 20 |
| [worlds/w21-source-code.md](worlds/w21-source-code.md) | World 21 (secret) | Working on world 21 |

## How every world file is organized

1. **At a glance:** ID, act, conspiracy, Keeper, mechanics introduced, abilities available, tileset.
2. **Story:** how the world opens, what Tim learns, how it closes, which Mom clue it plants.
3. **Mechanics:** a spec for each new mechanic, with rules and starting values for tunable parameters.
4. **Enemies:** world enemies (behavior, telegraph, counter, hits to wake up) and the recurring enemies used, with their costume.
5. **Levels:** for each of the 5 levels, its role in the world and its four segments (Ki, Shō, Ten, Ketsu), plus Evidence, Classified File and extras.
6. **Boss:** arena, phases, telegraphs and openings.
7. **PC/console extension:** what the expanded version adds.
8. **Data skeleton:** the YAML starting point for the level data files.
9. **Done when:** what must be true for the world to count as finished.

## Rules for anyone working on the game (people and AIs)

- **Read `00-general.md` first, then the file of the world you're touching.** Don't load all 21 world files for a task that concerns one world.
- **Global systems live in `00-general.md`; world content lives in its world file.** A world file never changes a global rule. An exception is written in the world file and flagged as an exception.
- **Design changes go into these documents first, then into the code.** If the code and the documents disagree, the documents win until they're updated.
- **Level data files in the Godot project are the source of truth for placed content** (positions, counts, timings). The documents describe intent; the data decides the details.
- **Numbers marked as starting values** (timers, speeds, lives, costs) belong in config or data files, never hard-coded.
- **One bounded task per session.** For example: "Implement Level It as specified in 00-general.md, Core mechanics" or "Build level 3-3 as specified in worlds/w03-the-moon.md".
- **Report conflicts.** If a request contradicts these documents, point it out instead of picking one silently.

## Example prompts

- "Read docs/gdd/00-general.md and docs/gdd/worlds/w01-home-sweet-home.md. Implement the sentient router enemy in Godot as specified, with its tunables exposed in a resource file."
- "Read docs/gdd/00-general.md, Monetization. Implement the forum accounts system (lives) with the starting values in remote config. Don't integrate a real ad SDK yet: use a mock that grants the reward."
- "Read docs/gdd/worlds/w03-the-moon.md. Create the level data file for 3-3 Fondue Sea from the Data skeleton and the level breakdown."
