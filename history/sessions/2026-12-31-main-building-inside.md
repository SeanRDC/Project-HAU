# 2026-12-31: the Main Building's inside brought to the campus standard

**Who:** Sean, with Claude Code. On the branch `polish-main-building-inside`, waiting for Sean's before/after review.

## What was asked

- "Continue working on the main building's inside": step 6 of the graphics polish.

## Decisions

- **The courtyard is shown as it was before the construction works**, from the two older photos: no blue tarps, no
  scaffolding. The west end follows the walk's photos.
- **Four stairs instead of three.** The photos show two mirrored stairs in the lobby and one either side of the
  stage. The old one by the lobby, at the courtyard's north-west corner, is gone.
- **A guess, no photo of it:** a short gallery behind each lobby stair joins the mezzanine to the upper corridor. The
  second stair stands where the mezzanine's south arm used to run.
- **Two yellow columns, not six.** Only the wide middle opening of the arcade has them; past it are cream piers
  with arches.
- **The camera inside is a little closer and lower** (`INSIDE_WIDTH` 16 m from 18, `BELOW_FLOOR` 1.7 m from 2.86):
  less black under the floor, more of the building.
- **Left out:** the 2026 white canopies and tiled ramp at the courtyard's west corners, and the stair behind the
  south one (152900 to 152902). The bust's face and the boards' text are only suggested at this size.

## What changed

- `areas/djdn.gd`: everything inside is new, built from the kit. New fade groups, all in `Djdn.FADES`.
- `campus_kit.gd`: `arch`, `letters`, `garland`, `patterned_rail`, `hung_lantern`, `form`, `ivy`. `djdn` is off
  `BEFORE_STANDARD`.
- `world.gd`: the `travertine`, `cotto` and `marble` textures.
- `aps.gd`: rain stays out of the building (`Djdn.roofed()`); `roofs_dry_in_rain` covers it. `gallery_upstairs` climbs
  all four stairs and looks for every fade group; `gallery_no_drop` follows the new plan.
- Older faults fixed on the way: lawn showing under the floors where the cut slices them, and doors, skirting and
  floor edges showing through the dark of the sliced rooms (they lay on one plane with the wall: `OFF_WALL`).
- An older fault outside, already on `main`: once the student had been in the lobby, the front block's roofs stayed
  paler until the game was started again. Their merged mesh lost its material when the dark fill was taken off;
  `aps.gd` now puts it back. `walk_out_of_lobby` checks it (and fails on the old code).

## Checked

- All 188 headless checks true, `npm run check` and `npm run build` pass.
- 21 views before and after at 8:00, 12:00, 16:30 and 21:00
  (`builds/aps-godot-review/main-building-inside/pairs/`, not in git), four views in rain, three at dawn and dusk,
  and the front by day and night, which is unchanged but for more ivy in the gap over the pavilion. "mi lobby south" is
  taken 0.7 m further north than its before picture: a display board stands on the old spot.
- Milliseconds a frame on this PC, `main` and this branch run in turn, twice each (the two runs' mean):

  | View | 16:30 `main` | 16:30 now | 21:00 `main` | 21:00 now |
  | --- | --- | --- | --- | --- |
  | Lobby | 10.3 | 11.3 | 10.0 | 11.3 |
  | Courtyard, middle | 24.5 | 27.9 | 22.8 | 25.8 |
  | Courtyard, west end | 25.0 | 29.0 | 24.2 | 27.8 |
  | Upper north gallery | 25.1 | 25.9 | 23.8 | 24.7 |
  | Main Building front | 30.3 | 31.0 | 32.6 | 33.2 |

  The courtyard costs 3 to 4 ms more; every view inside stays under the front's.

## Left unfinished / known problems

- A faint dotted hairline can show on the dark wall at either end of the corridor, where the cut crosses it.
- Not looked at: the other roofs in rain (see the last session).
- PGN and MGN still have their old look.

## Next session: start here

If Sean has approved this step, push it to `main` as he asks, then **ask which area is next** (PGN and MGN are the old
ones beside the finished areas). If he has changes, make them on this branch first. The same way as before: a branch,
photos, before pictures, part by part from the kit, after pictures, frame rates, then stop for review.
