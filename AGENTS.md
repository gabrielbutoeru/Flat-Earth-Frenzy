# Agent instructions — Tinfoil Tim

Tinfoil Tim is a 2.5D mobile platformer built in Godot. The design lives in `docs/gdd/`.

## Before any task

1. Read `docs/gdd/README.md` (index and rules).
2. Read `docs/gdd/00-general.md` (global systems).
3. If the task concerns a world, read only that world's file in `docs/gdd/worlds/`.

## Rules

- Global systems are defined in `00-general.md`; each world file defines that world's content. Don't change a global rule from a world-specific task.
- Design changes go into the documents first, then into the code. If code and documents disagree, follow the documents and point out the mismatch.
- Values described as starting values (timers, speeds, lives, costs, ad limits) go into config or data files, never hard-coded.
- Level content (positions, counts, timings) lives in the level data files; keep them consistent with the world file's breakdown.
- English is the source language for all in-game text.
- Follow the tone rules in `00-general.md` (Tone, content and localization): no real people, brands or real-world groups as targets.
- If a request contradicts the documents, say so instead of choosing silently.
