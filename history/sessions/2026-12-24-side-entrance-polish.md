# 2026-12-24: The side entrance in the Epiphany's style, and the campus standard

**Who:** Sean, with Claude Code. Branch `polish-side-entrance`, from `polish-epiphany`.

## What was asked

- The Epiphany is good; its sculptures are fine for now.
- Next: the side entrance, the fountain and flag circles and the walkways between them, in the same
  style as the Epiphany.
- "Stamp that to the system so that further changes or updates will inherit that design."

## Decisions

- **The Epiphany's style is the campus standard.** Written down as "The campus standard" in
  `docs/godot-art-style.md`, named in `CLAUDE.md` and in the prompt for AI assistants, and held by a
  check: every file in `areas/` must build from `campus_kit.gd` and may not plant the old `_tree`,
  `_shrub` or `_cards`. The 17 areas from before are listed in `BEFORE_STANDARD`; take one off when it
  is redone, never add one.
- **The Epiphany's light, clouds and haze are the whole campus's now** (they were local on trial). Dawn,
  morning, noon, afternoon, golden hour, dusk and night all have cloud colours.
- **The walkable shapes and levels did not change**, but for the hedge along the parking, which now blocks.
- **The bronze angel by the parking is a stand-in:** one of the Epiphany's figures in bronze, until there
  are photos of the real one.
- Views that end in the haze use a 4096 shadow map (see "Shadows" in the style guide): Godot spreads an
  orthographic view's shadows to its far plane, so 8192 there was finer than the pixels and cost 5 ms.

## What changed

- `campus_kit.gd` (new): paving, cobbles, steps, pillars, roofs, iron, piers, lamps, benches, bollards,
  chains, hedges, clipped trees, royal palms, ground cover, water, jets, flags. The Epiphany uses it too
  and looks the same.
- `areas/rotonda.gd` and `areas/side_gate.gd` rebuilt from the kit, from the photos in
  `assets/images/buildings/`. New shaders: `water`, `spray`, `flag`.
- The gate view stands at least 46 m back, so close-ups no longer cut the circle's palms in half. New fade
  groups: the palms another view would slice, and the colonnade's inner row while you walk under it.
- Rain: a grey sky of closed clouds (it kept its fair-weather clouds), and no bright band at the haze.
- The outline pass is a little cheaper; contact shading at medium quality (no visible difference).

## Checked

- All 185 headless checks true, `npm run check` and `npm run build` pass.
- Nine views before and after at four hours (`builds/aps-godot-review/side-entrance/`, not in git), plus
  dawn, golden hour, dusk, rain and storm.
- Frames a second on a Vega 8, before and after: fountain 42 to 57, APS entrance 38 to 40, Main Building
  front 28 to 29; **flag circle 36 to 35, walk 37 to 35, gatehouse 37 to 34** (about twice the scenery).

## Left unfinished / known problems

- Sean's review of the side entrance.
- Photos or scans of the eight angels, and photos of the bronze angel.
- The other 17 areas still have their old look; the boulevard and the Main Building's grounds border the
  side entrance and now stand out.
- SFJ and St. Martha stay reserved plots, so the ground behind Rotonda 2 is bare up to
  the haze.
