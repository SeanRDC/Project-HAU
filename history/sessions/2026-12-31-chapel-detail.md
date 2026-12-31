# 2026-12-31: the chapel, much more detail

**Who:** Sean, with Claude Code. On branch `polish-chapel`, not pushed: waiting for Sean's review.

## What was asked

After seeing the first version (`2026-12-31-chapel.md`): "polish the chapel more more detail grave details". Taken as: far more
detail, close up, outside and in.

## What changed

- **Front:** clamps, rails and handles on the glass, PGN across the road mirrored in it by day, the tall panel under its red cloth,
  potted plants, the brass plate, cameras and spot lamps, a readable NO PARKING board, rain's black runs on the roof's edges.
- **Parking:** stones of many sizes, oil spots, two grey street lamps on the grass by the ring's mouths.
- **Sides:** ribbed double pillars with capitals, cloudy gold panels, streaked boxes with the air conditioners' fans and pipes in
  them, stained copings, ledges and wings.
- **Grounds:** the generator's louvres, doors and signs, fire pumps with valves, mouldy chipped kerbs, round hedges, better
  picnic sheds, stumps, a manhole's lid, stones, twigs, leaves, plastic chairs.
- **Statues** (`areas/chapel_figures.gd`, new): saints with faces, habits stitched with gold and gilt suns, the Guardian Angel's
  feathers and armour, the crucifix, flowers.
- **Altar:** tracery cut in relief, capitals, leaves up the gables, the tabernacle, painted angels, the beaten gold table and
  its cloth, buttoned chairs, candles, the sanctuary lamp.
- **Hall:** carved pew ends, hymn books, kneelers, the aisle's tiles and polish, a pierced frieze, leaded lamps, two-tone ribs, stars
  in rows, the round tracery from its photo, loudspeakers, gilt angels on the pillars, crossing arches and cane chairs in the side
  rooms.
- Kit: `stains` (with a shader), `picture`, `SMALL` letters, `spot_lamp`, a richer `picnic_shed`. World: `by_day`, texture
  `gilded`, `slates` redrawn.

## Decisions

- **Statues are built in code, coloured at their corners**, not modelled in Blender: they are 20 to 100 pixels tall.
- **No Stations of the Cross** in the side rooms: no photo shows any.
- **Tried and left out:** baking all plain colours into one mesh a square. A quarter fewer draws, but not faster: the graphics
  chip is the limit here, not the number of draws.

## Checked

- All 207 headless checks true, `npm run check` and `npm run build` pass, on the last state.
- Before and after pictures from the same spots, inside and out, by day, dusk and night (`builds/aps-godot-review/tools/`, not in
  git).
- Milliseconds a frame on this PC, before this pass (`678cd73`) and after it. At 16:30 the two versions ran in turn (two rounds, their
  middle); at 21:00 one run each, the new one before the last trim of the statues:

  | View | 16:30 before | 16:30 now | 21:00 before | 21:00 now |
  | --- | --- | --- | --- | --- |
  | Front, 84 m wide | 34.5 | 37.0 | 38.6 | 40.8 |
  | Front, 40 m | 28.7 | 32.3 | 30.4 | 34.5 |
  | Front, 20 m | 12.0 | 13.9 | 11.4 | 13.5 |
  | South walk | 28.8 | 31.2 | 29.9 | 32.8 |
  | North side | 28.8 | 30.6 | 31.1 | 33.6 |
  | Inside, up the aisle | 23.8 | 26.7 | 24.5 | 28.2 |
  | Main Building front (not changed) | 31.1 | 31.2 | 33.5 | 33.3 |

## Left unfinished / known problems

- **The detail costs 2 to 4 ms a frame.** The widest front view is now the slowest there, 37 ms by day and 41 at night, a little
  slower than the Main Building's front. No single part stands out; the lawns' trees and bamboo cost the most, as before.
- **Still guesses:** which saint stands where, the side rooms' chairs, the chapel's back behind the altar.
- Not made: lichen on the trunks, the hedges' rusty wire, the yellow cross that stands behind the south glass.

## Next session: start here

Sean reviews the chapel. Four questions are still open (see `2026-12-31-chapel.md`, Decisions). Push and merge only on Sean's word;
then Sean picks the next area.
