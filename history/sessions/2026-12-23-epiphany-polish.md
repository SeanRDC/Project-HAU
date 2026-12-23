# 2026-12-23: Graphics polish, step 1: the Epiphany of Angels

**Who:** Sean, with Claude Code. Branch `polish-epiphany`.

## What was asked

- Fix the small details of the game's graphics everywhere (roads, buildings, trees), cross-checked
  against every photo. First a plan to approve, then **one small area as a before and after**, then
  tweaks; the rest only after that. The area is the Epiphany of Angels.
- Every feature its own commit, under Sean's name, no AI co-author line.

## Decisions (Sean)

- **No background scenery** past the fence: no shopfronts, no neighbourhood.
- The reserved plots' names and outlines are **hidden in play**; a dev key (F3) shows them.
- The 4:30 PM light gets clearer; golden hour stays warm.
- The angels are sculpted in Blender. Sean will send photos of all eight later; refine them then.
- The new trees, light, haze and clouds stay **at the Epiphany only** until he approves them. Then:
  the shared parts, and the campus area by area, stopping after each one for a before and after.

## What changed

- **Angels:** `tools/blender/epiphany_angels.py`, `models/epiphany_angels.glb`, on panelled pedestals.
  Seven poses are read from the photos; S4 is made up.
- **Ground:** octagon pavers, diamonds in pairs, the seal redrawn, pebble-wash curb walks, brushed
  worn concrete, the planted gutter; `worn()` and `ground_wear.gdshader` for stains.
- **Furniture:** carved benches, crook lamps, fluted urns.
- **Gate:** the piers' carving as one relief surface (`_carving`), sweeping leaves, wings and
  pedestrian gates (`_curved_iron`), hung flags. The swing gate now rises to its free end, as in 153045.
- **Plants:** `_spreading_tree`, `_bush`, `_strap_bed`, `_blades`, `_litter` in `world.gd`.
- **Covered walks:** pillars with carved plaques, low red-brown sheet roofs (the north pavilion's
  terracotta hip was wrong), beams that stay when the roof fades. `_hip_roof` was inside out (its near
  slope never showed); fixed.
- **Light and sky:** `LOCAL_LIGHT`, the haze that turns the bare ground behind into sky, clouds.
- **Speed:** tree shade from a few large cards, edge-on leaf cards not drawn, SSAO at half resolution.

Frames a second on Sean's PC (Vega 8, 1600x900), before and after: APS entrance 34.0 / 38.4, canteen
31.2 / 34.8, gym front 26.1 / 28.3, SJH 27.5 / 30.0, boulevard 28.1 / 29.9, Main Building 25.3 / 28.4,
Epiphany 33.6 / 39.6, **Sto. Rosario Gate 34.4 / 32.2 (slower)**, Rotonda 2 36.3 / 42.2.

## Left unfinished / to check with Sean

- His review of the before and after pictures.
- The gate view is about 2 fps slower than before; the ironwork and the trees cost the most there.
- The seal's top is turned to the gate so it reads upright in the gate view. The real one faces people
  coming in from the street.
- The angel S4 and the plaques' words need photos.
- The haze lines (`Epiphany.HAZE_NORTH`, `HAZE_WEST`) must move out when St. Martha Hall is built.
